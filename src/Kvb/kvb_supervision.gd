class_name KvbSupervision
extends RefCounted
## Supervision laws of the KVB on-board unit — "the three controls"
## (KVB-REQ-SUP-001..017, spec section 5).
##
##   1. Deceleration control  (courbes d'alerte et de contrôle)
##   2. Execution-speed control (+5 km/h alarm, +10 km/h automatic stop)
##   3. Crossing control of non-permissive stop signals (with 30/10 km/h
##      substitution near an announced-closed stop signal).
##
## The module is a deterministic state machine: it consumes telegrams from the
## trackside and the on-board state, and emits control decisions + events.

## Delay between the alert and the automatic stop if the speed has not dropped
## sufficiently (KVB-REQ-SUP-003).
const ALERT_TO_STOP_DELAY_S := 5.0
## Public thresholds (KVB-REQ-SUP-007/008).
const EXEC_ALARM_DELTA_KMH := 5.0
const EXEC_STOP_DELTA_KMH := 10.0
## Substitution speeds (KVB-REQ-SUP-013): 30/10 km/h with alarm/stop deltas.
const SUBSTITUTION_GOOD_KMH := 30.0
const SUBSTITUTION_GOOD_ALARM_KMH := 35.0
const SUBSTITUTION_GOOD_STOP_KMH := 40.0
const SUBSTITUTION_BAD_KMH := 10.0
const SUBSTITUTION_BAD_ALARM_KMH := 12.5
const SUBSTITUTION_BAD_STOP_KMH := 15.0
const GLIDE_THRESHOLD_M := 200.0  ## KVB-REQ-SUP-013 (>200 m good, <200 m bad).

## Current execution-speed control (km/h); -1 = none (KVB-REQ-SUP-006/009).
var execution_speed_kmh: float = -1.0
var execution_speed_distance_needed_m: float = 0.0  ## train length, SUP-009.
var execution_speed_kind: String = ""  ## "permanent"/"temporary"/"switch".

## Active deceleration-control target (KVB-REQ-SUP-002).
var target_speed_kmh: float = -1.0
var target_distance_m: float = 0.0

## Announced-closed stop signal state (KVB-REQ-SUP-012/014, HMI-005).
var announced_stop_signal_id: String = ""
var announced_stop_reached_m: float = -1.0
var announced_gliding: KvbTypes.KvbGliding = KvbTypes.KvbGliding.GOOD
## PROX balise state (KVB-REQ-SUP-015, SOL-006): the restrictive character is
## only transmitted if the signal is still closed when approached.
var prox_armed: bool = false

## Alert-to-stop delay timer (KVB-REQ-SUP-003).
var _alert_timer_s: float = -1.0
var _alert_started: bool = false

## Event-emission state: discrete *detections* are logged once, on the
## transition into the condition (KVB-REQ-SIM-003), not on every step.
var _prev_exec_kind: KvbTypes.KvbControlKind = KvbTypes.KvbControlKind.NONE
var _decel_control_active: bool = false

## On-board reference (data panel + odometry).
var onboard: KvbOnboard = null

var _events: Array[KvbTypes.KvbEvent] = []


func _init(p_onboard: KvbOnboard) -> void:
	onboard = p_onboard


func last_events() -> Array[KvbTypes.KvbEvent]:
	return _events


func clear_events() -> void:
	_events.clear()


func _emit(event_type: String, detail: Dictionary = {}) -> void:
	var ev := KvbTypes.KvbEvent.new(onboard.time_s, onboard.last_poi_id,
		event_type, detail)
	_events.append(ev)


## Reset the unit to a fresh run (didactic "re-arm", KVB-REQ-DGR-006: the real
## re-arming procedure is not public, modelled as a documented event sequence).
func reset() -> void:
	execution_speed_kmh = -1.0
	target_speed_kmh = -1.0
	target_distance_m = 0.0
	announced_stop_signal_id = ""
	announced_stop_reached_m = -1.0
	announced_gliding = KvbTypes.KvbGliding.GOOD
	prox_armed = false
	_alert_timer_s = -1.0
	_alert_started = false
	_prev_exec_kind = KvbTypes.KvbControlKind.NONE
	_decel_control_active = false
	_events.clear()


## ---- Telegram intake (from the twin when the antenna crosses a POI) ----

func process_telegram(tg: KvbTypes.Telegram) -> void:
	if tg == null:
		return
	match tg.kind:
		KvbTypes.KvbTelegramKind.TARGET_SPEED:
			## "point but": deceleration control toward the target (SUP-002).
			target_speed_kmh = tg.speed_kmh
			target_distance_m = tg.target_distance_m
			onboard.odometer_m = 0.0
			_alert_timer_s = -1.0
			_alert_started = false
			_emit("TARGET_SPEED", {
				"speed_kmh": tg.speed_kmh,
				"distance_m": tg.target_distance_m,
				"signal": tg.signal_id,
			})
		KvbTypes.KvbTelegramKind.EXECUTION_SPEED:
			## Immediate control (SUP-006). SUP-009: ends after acquisition of
			## another execution speed of the same type + a travelled distance
			## equal to the train length.
			if tg.speed_kmh <= 0.0:
				## Zero = stop-signal crossing control (SUP-003/SOL-003).
				_handle_zero_execution(tg)
				return
			if not _same_execution_kind(tg):
				execution_speed_kmh = tg.speed_kmh
				execution_speed_distance_needed_m = onboard.train_data.length_m
				_emit("EXECUTION_SPEED", {"speed_kmh": tg.speed_kmh})
		KvbTypes.KvbTelegramKind.ZERO_CROSSING:
			_handle_zero_execution(tg)


func _same_execution_kind(_tg: KvbTypes.Telegram) -> bool:
	## Didactic: every new execution speed of the same class replaces the
	## previous one; the train-length rule keys the *end* of the control.
	return execution_speed_kmh >= 0.0


## Zero execution speed of a non-permissive stop signal -> crossing control
## (KVB-REQ-SUP-011).
func _handle_zero_execution(tg: KvbTypes.Telegram) -> void:
	announced_stop_signal_id = tg.signal_id
	announced_stop_reached_m = -1.0
	announced_gliding = _gliding_for_signal(tg.signal_id)
	## KVB-REQ-SUP-012: near an announced-closed stop signal the deceleration
	## control is interrupted and substituted by an execution-speed control.
	target_speed_kmh = -1.0  ## interrupt the deceleration control.
	var sub := _substitution_speed_kmh()
	execution_speed_kmh = sub
	execution_speed_distance_needed_m = onboard.train_data.length_m
	_emit("STOP_SIGNAL_ANNOUNCED", {
		"signal": tg.signal_id,
		"gliding": announced_gliding,
		"substitution_kmh": sub,
	})


func _gliding_for_signal(signal_id: String) -> KvbTypes.KvbGliding:
	## Distance stop signal -> first protected point (KVB-REQ-SUP-013). The
	## twin registers the protected distance at announcement time; here we read
	## it from the trackside by convention (signal id -> protected distance).
	if _protected_distance_m.has(signal_id):
		var d: float = _protected_distance_m[signal_id]
		return KvbTypes.KvbGliding.GOOD if d > GLIDE_THRESHOLD_M \
			else KvbTypes.KvbGliding.BAD
	return KvbTypes.KvbGliding.GOOD


## Trackside map signal id -> protected distance (filled by the twin).
var _protected_distance_m: Dictionary = {}


func register_protected_distance(signal_id: String, dist_m: float) -> void:
	_protected_distance_m[signal_id] = dist_m


func _substitution_speed_kmh() -> float:
	return SUBSTITUTION_GOOD_KMH if announced_gliding == KvbTypes.KvbGliding.GOOD \
		else SUBSTITUTION_BAD_KMH


## PROX balise (KVB-REQ-SUP-015/SOL-006): only transmits the restrictive
## character if the signal is still closed when approached.
func set_prox(armed: bool, signal_id: String) -> void:
	prox_armed = armed
	if armed:
		announced_stop_signal_id = signal_id
		announced_gliding = KvbTypes.KvbGliding.BAD
		execution_speed_kmh = SUBSTITUTION_BAD_KMH
		execution_speed_distance_needed_m = onboard.train_data.length_m
		_emit("PROX_ARMED", {"signal": signal_id})


## ---- Per-step supervision ----

## Evaluate the supervision at the current on-board state. Returns the
## strongest control kind of this step (KVB-REQ-SUP-001).
func evaluate() -> KvbTypes.KvbControlKind:
	var kind := KvbTypes.KvbControlKind.NONE
	var speed_kmh: float = KvbCurves.mps_to_kmh(onboard.speed_mps)

	## 1. Deceleration control (KVB-REQ-SUP-002/003/004).
	if target_speed_kmh >= 0.0:
		var remaining := KvbCurves.remaining_distance_m(target_distance_m,
			onboard.distance_since_reading_m())
		var tgt := KvbCurves.kmh_to_mps(target_speed_kmh)
		var alert_dist := KvbCurves.alert_curve_m(onboard.speed_mps, tgt,
			onboard.train_data.decel_mps2)
		var control_dist := KvbCurves.control_curve_m(onboard.speed_mps, tgt,
			onboard.train_data.decel_mps2)
		if remaining <= alert_dist:
			## Alert curve crossed: warn the driver and start the +5 s countdown
			## (KVB-REQ-SUP-003). The countdown runs while the alert holds.
			if not _alert_started:
				_start_alert_timer()
				_emit("DECEL_ALERT", {"remaining_m": remaining,
					"speed_kmh": speed_kmh})
			kind = KvbTypes.KvbControlKind.DECEL_ALERT
			## Automatic-stop operations 5 s later if the speed has not dropped
			## sufficiently — i.e. the control curve is still crossed.
			if remaining <= control_dist:
				_tick_alert_timer()
				if _alert_timer_s <= 0.0:
					kind = KvbTypes.KvbControlKind.DECEL_CONTROL
					if not _decel_control_active:
						_decel_control_active = true
						_emit("DECEL_CONTROL", {"remaining_m": remaining,
							"speed_kmh": speed_kmh})
		else:
			## Back above the alert curve: everything is fine again.
			_alert_timer_s = -1.0
			_alert_started = false
			_decel_control_active = false

	## 2. Execution-speed control (KVB-REQ-SUP-006/007/008/009/010).
	if execution_speed_kmh >= 0.0:
		var exceeded := speed_kmh - execution_speed_kmh
		if exceeded >= EXEC_STOP_DELTA_KMH:
			kind = KvbTypes.KvbControlKind.EXEC_STOP
			if _prev_exec_kind != KvbTypes.KvbControlKind.EXEC_STOP:
				_emit("EXEC_STOP", {"speed_kmh": speed_kmh,
					"limit_kmh": execution_speed_kmh})
		elif exceeded >= EXEC_ALARM_DELTA_KMH:
			kind = KvbTypes.KvbControlKind.EXEC_ALARM
			if _prev_exec_kind != KvbTypes.KvbControlKind.EXEC_ALARM:
				_emit("EXEC_ALARM", {"speed_kmh": speed_kmh,
					"limit_kmh": execution_speed_kmh})
		_prev_exec_kind = kind if kind == KvbTypes.KvbControlKind.EXEC_STOP \
			or kind == KvbTypes.KvbControlKind.EXEC_ALARM \
			else KvbTypes.KvbControlKind.NONE
		## SUP-009: the control ends after a travelled distance equal to the
		## train length.
		if onboard.distance_since_reading_m() >= execution_speed_distance_needed_m:
			execution_speed_kmh = -1.0
			_prev_exec_kind = KvbTypes.KvbControlKind.NONE
	else:
		_prev_exec_kind = KvbTypes.KvbControlKind.NONE

	return kind


func _start_alert_timer() -> void:
	_alert_started = true
	_alert_timer_s = ALERT_TO_STOP_DELAY_S


func _tick_alert_timer() -> void:
	_alert_timer_s -= onboard.step_s


## Didactic re-arm after an automatic-stop intervention (KVB-REQ-DGR-006): the
## real SNCF procedure is not public; modelled explicitly as a documented event
## sequence (speed compliant + driver acknowledgement).
func reset_after_intervention() -> void:
	if execution_speed_kmh == 0.0:
		execution_speed_kmh = -1.0
		_emit("REARM_AFTER_INTERVENTION", {"reason": "crossing_control_cleared"})
	_alert_timer_s = -1.0
	_alert_started = false


## The announced-stop information is kept until the announced signal is
## actually crossed (KVB-REQ-HMI-005): call this when the train passes the
## signal position.
func on_crossed_stop_signal(signal_id: String, signal_open: bool) -> void:
	## "announced closed" is kept even if the signal re-opened (punctual
	## transmission: the mobile cannot know earlier). On crossing, clear it.
	if announced_stop_signal_id == signal_id:
		_emit("STOP_SIGNAL_CROSSED", {"signal": signal_id,
			"was_open_at_crossing": signal_open})
		if not signal_open:
			## Crossing control at the signal itself (SUP-011) if still closed.
			execution_speed_kmh = 0.0
		announced_stop_signal_id = ""
		announced_stop_reached_m = onboard.antenna_position_m
