class_name KvbTwin
extends RefCounted
## Coupled ground/on-board simulator ("digital twin") of the KVB operating
## mode (KVB-REQ-SIM-001..010, spec section 8).
##
## Owns one trackside, one or several on-board units, a shared clock and the
## timestamped event log. The twin is deterministic and replayable: identical
## scenario + seed produce identical event logs (KVB-REQ-SIM-004).

var trackside: KvbTrackside = KvbTrackside.new()
var units: Array[KvbOnboard] = []

## Shared clock and time scale (KVB-REQ-SIM-001/002).
var time_s: float = 0.0
var fixed_step_s: float = 0.1
var time_scale: float = 1.0  ## >1 = faster than real time (SIM-009).

## Timestamped event log (KVB-REQ-SIM-003).
var events: Array[KvbTypes.KvbEvent] = []

## KVB-specific counters calibrated against public CGPC figures
## (KVB-REQ-SIM-006, DGR-003/004/005).
var overspeed_interventions: int = 0
var closed_signal_violations: int = 0
var protected_point_engagements: int = 0
var interventions_total: int = 0
var interventions_justified: int = 0

## Fault-injection switches (KVB-REQ-SIM-005, DGR-002/004): scenario
## parameters, not hard-coded.
var fault_remove_poi: String = ""
var fault_signal_never_opens: String = ""

## Per-unit "currently under an automatic-stop intervention" state, so the
## calibration counters count *interventions* (one per rising edge), like the
## CGPC figures (KVB-REQ-SIM-006), not the steps of a long emergency stop.
var _intervention_active: Dictionary = {}

var _rng := RandomNumberGenerator.new()
var _seed: int = 0


func _init(p_step_s: float = 0.1) -> void:
	fixed_step_s = p_step_s
	_seed = randi()
	_rng.seed = _seed


## Deterministic re-seeding (KVB-REQ-SIM-004).
func set_seed(seed: int) -> void:
	_seed = seed
	_rng.seed = seed


func seed() -> int:
	return _seed


func add_unit(unit: KvbOnboard) -> void:
	units.append(unit)
	## Wire the supervision and the visualiser to the unit (one per unit):
	## the on-board computer owns its supervision logic.
	unit.supervision = KvbSupervision.new(unit)


## Advance the shared clock by one fixed step: move every unit, detect balise
## crossings, feed the supervision, record events.
func step(new_train_speeds_mps: Array) -> void:
	assert(new_train_speeds_mps.size() == units.size(),
		"twin: one speed per on-board unit")
	for i in units.size():
		var unit: KvbOnboard = units[i]
		var new_speed: float = new_train_speeds_mps[i]
		var prev_position := unit.antenna_position_m
		unit.step(new_speed)
		unit.antenna_position_m += new_speed * fixed_step_s * time_scale
		_check_crossings(unit, prev_position, unit.antenna_position_m, new_speed)
	## Shared clock (KVB-REQ-SIM-002).
	time_s += fixed_step_s * time_scale


## Detect whether the antenna crossed a point of information during the step
## and deliver the telegram (KVB-REQ-SIM-002).
func _check_crossings(unit: KvbOnboard, prev_pos: float, new_pos: float,
		new_speed: float) -> void:
	## Remove the injected fault BEFORE probing this step (KVB-REQ-SIM-005).
	if not fault_remove_poi.is_empty():
		trackside.remove_poi(fault_remove_poi)
		fault_remove_poi = ""
	## PROX detection: only transmit the restrictive character if the signal is
	## still closed when approached (KVB-REQ-SUP-015/SOL-006).
	for sig_id in trackside.prox_signal_ids():
		var sig: KvbTypes.SignalData = trackside.get_signal(sig_id)
		if sig != null and not sig.aspect_open and _crossed(prev_pos, new_pos,
				trackside.get_prox_position(sig_id)):
			unit.accept_reading("PROX:" + sig_id, new_speed)
			unit.supervision.set_prox(true, sig_id)
			_events_append(KvbTypes.KvbEvent.new(time_s, "PROX:" + sig_id,
				"PROX_READ", {"signal": sig_id}))
	for poi_id in trackside.poi_ids():
		var poi: KvbTypes.PointOfInfo = trackside.get_poi(poi_id)
		if poi == null:
			continue
		if _crossed(prev_pos, new_pos, poi.position_m):
			unit.accept_reading(poi_id, new_speed)
			var tg := trackside.telegram_at(poi.position_m, unit.reading_direction)
			if tg != null:
				## Feed the gliding character of the approach before the
				## telegram is processed: distance stop signal -> first
				## protected point (KVB-REQ-SUP-013).
				if not tg.signal_id.is_empty():
					var s: KvbTypes.SignalData = trackside.get_signal(tg.signal_id)
					if s != null:
						unit.supervision.register_protected_distance(
							s.id, s.protected_distance_m)
				unit.supervision.process_telegram(tg)
				_events_append(KvbTypes.KvbEvent.new(time_s, poi_id,
					"TELEGRAM_READ", {"speed_kmh": tg.speed_kmh,
						"kind": tg.kind}))
	## Drive the announced-stop crossing (KVB-REQ-HMI-005): keep the info until
	## the announced signal is actually crossed.
	for sig_id in trackside.signal_ids():
		var sig: KvbTypes.SignalData = trackside.get_signal(sig_id)
		if sig != null and _crossed(prev_pos, new_pos, sig.position_m):
			unit.supervision.on_crossed_stop_signal(sig_id, sig.aspect_open)
			if not sig.aspect_open:
				record_closed_signal_violation()
	## Collect the supervision events emitted during this step into the twin
	## log (KVB-REQ-SIM-003: all discrete events logged with their entity).
	_flush_supervision_events(unit)


func _flush_supervision_events(unit: KvbOnboard) -> void:
	for ev in unit.supervision.last_events():
		events.append(ev)
	unit.supervision.clear_events()


func _crossed(prev_pos: float, new_pos: float, pos: float) -> bool:
	return (prev_pos < pos and new_pos >= pos) or (prev_pos > pos and new_pos <= pos)


func _events_append(ev: KvbTypes.KvbEvent) -> void:
	events.append(ev)


## Run the supervision for every unit against the current train speeds
## (called once per twin step after the movements).
func evaluate_supervision() -> void:
	for unit in units:
		var sup := unit.supervision
		var limit := sup.execution_speed_kmh if sup.execution_speed_kmh >= 0.0 \
			else unit.train_data.v_max_kmh
		var control := sup.evaluate()
		unit.visualizer.update_display(control,
			not sup.announced_stop_signal_id.is_empty(),
			sup.announced_gliding, limit)
		_update_counters(unit, control)
		## Re-arm events (reset_after_intervention) were emitted above; flush
		## everything this unit produced during evaluate into the twin log.
		_flush_supervision_events(unit)


func _update_counters(unit: KvbOnboard, control: KvbTypes.KvbControlKind) -> void:
	var sup := unit.supervision
	var is_intervention := control == KvbTypes.KvbControlKind.EXEC_STOP \
		or control == KvbTypes.KvbControlKind.DECEL_CONTROL \
		or control == KvbTypes.KvbControlKind.CROSSING_CONTROL
	var was_active: bool = _intervention_active.get(unit, false)
	if is_intervention and not was_active:
		## Rising edge of an automatic-stop intervention (KVB-REQ-DGR-003):
		## a new "prise en charge" is counted once per intervention, with a
		## judgement (~25 % justified in service — CGPC).
		interventions_total += 1
		if unit.is_sliding():
			interventions_justified += 1
		if control == KvbTypes.KvbControlKind.EXEC_STOP:
			overspeed_interventions += 1
	_intervention_active[unit] = is_intervention
	if is_intervention:
		sup.reset_after_intervention()


## Record a closed-signal violation (train crossed a closed non-permissive
## signal — KVB-REQ-SIM-006, CGPC: 140 in 1993 -> ~65/yr 1994-2006, 49 in 2006,
## ~ −38 %). Called by the twin's own crossing logic when the signal is closed.
func record_closed_signal_violation() -> void:
	closed_signal_violations += 1


func record_protected_point_engagement() -> void:
	protected_point_engagements += 1


## Snapshot counters for calibration vs the CGPC reference figures.
func counters_snapshot() -> Dictionary:
	return {
		"overspeed_interventions": overspeed_interventions,
		"closed_signal_violations": closed_signal_violations,
		"protected_point_engagements": protected_point_engagements,
		"interventions_total": interventions_total,
		"interventions_justified": interventions_justified,
	}


## Export the event log as text (KVB-REQ-SIM-003, headless CI exit code).
func export_log() -> String:
	var lines: Array[String] = []
	for ev in events:
		lines.append(ev.to_csv_line())
	return "\n".join(lines)


## Headless execution helper (KVB-REQ-SIM-008): run `seconds` of simulation
## with a fixed speed profile (constant speed) for the single-unit case.
func run_constant_speed(seconds: float, speed_mps: float) -> void:
	var steps := int(seconds / fixed_step_s)
	var speeds: Array[float] = []
	for i in units.size():
		speeds.append(speed_mps)
	for s in steps:
		step(speeds)
		evaluate_supervision()
