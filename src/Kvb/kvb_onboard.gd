class_name KvbOnboard
extends RefCounted
## On-board model ("bord") of the KVB simulation (spec: docs/Kvb/spec-kvb.md).
##
## Owns the antenna, the data panel (train characteristics), the odometry and
## the driving-state the supervision consumes (KVB-REQ-ARC-005/006/007,
## BRD-001..006). It is a deterministic, fixed-step model: `step()` advances
## the odometer and the estimated state by the configured computation step.

## Computation step of the on-board computer (KVB-REQ-ARC-007, SIM-001).
const DEFAULT_STEP_S := 0.1


## Panneau de données (KVB-REQ-ARC-006): the driver/game configures the train
## characteristics at the start of a run; EMUs know them directly.
var train_data: KvbTypes.TrainData = KvbTypes.TrainData.new()

## Antenna position along the route (m) — fed by the twin from the simulated
## train position. Only the sensor of the active direction reads (BRD-001).
var antenna_position_m: float = 0.0
var reading_direction: int = 1  ## +1 forward, -1 backward (BRD-001/002).

## Last accepted point-of-information reading (BRD-002).
var last_poi_id: String = ""
var last_read_time_s: float = -1.0

## Odometer: distance travelled since the last telegram reading (BRD-004).
var odometer_m: float = 0.0

## State snapshot used by the supervision curves.
var speed_mps: float = 0.0
var acceleration_mps2: float = 0.0

## Wheel-slide / locking / brake-application detector (BRD-005): when the
## wheels slip, |acceleration| is inconsistent with the braking command; the
## model flags it so the supervision avoids *intempestive* emergency calls.
var _slide_detected: bool = false
var slide_rejection_window_s: float = 0.0

## Deterministic clock of the on-board unit (shared with the twin).
var time_s: float = 0.0
var step_s: float = DEFAULT_STEP_S

## KVB-REQ-ARC-008: auxiliary automation messages (TVM arming, doors, WC,
## air-tightness, radio switching) are out of scope; their presence may be
## recorded in the event log without modelling any effect.
var auxiliary_messages: Array[String] = []


func _init(p_step_s: float = DEFAULT_STEP_S) -> void:
	step_s = p_step_s


## Advance the deterministic clock and the odometer by one computation step.
## `new_speed_mps` is the simulated train speed at this step (twin-provided).
func step(new_speed_mps: float) -> void:
	var prev_speed := speed_mps
	speed_mps = new_speed_mps
	acceleration_mps2 = (new_speed_mps - prev_speed) / step_s
	time_s += step_s
	odometer_m += new_speed_mps * step_s
	## Slide detection (BRD-005): a sudden, physically implausible speed change
	## during a braking phase while the train still accelerates marks a slide.
	_update_slide(new_speed_mps)
	if _slide_detected and slide_rejection_window_s > 0.0:
		slide_rejection_window_s -= step_s
		if slide_rejection_window_s <= 0.0:
			_slide_detected = false


func _update_slide(new_speed_mps: float) -> void:
	## Didactic criterion: if speed rises while the previous speed already
	## violated a braking law, or |acceleration| exceeds a plausible physical
	## bound, count as sliding. Kept simple and documented as didactic.
	if absf(acceleration_mps2) > 5.0:
		_slide_detected = true
		slide_rejection_window_s = 2.0


func is_sliding() -> bool:
	return _slide_detected


## Record a point-of-information reading (BRD-001/002): accepts the reading
## only when the point was not already consumed in this direction and resets
## the odometer used by the deceleration check.
func accept_reading(poi_id: String, new_speed_mps: float) -> void:
	if poi_id == last_poi_id and time_s - last_read_time_s < step_s * 2.0:
		return  ## duplicate reading of the same point.
	last_poi_id = poi_id
	last_read_time_s = time_s
	speed_mps = new_speed_mps
	odometer_m = 0.0


## Distance travelled since the point-of-information reading (BRD-004).
func distance_since_reading_m() -> float:
	return odometer_m


## Supervision consumed by this unit; the twin wires it (one per unit).
## Keeping the reference here (instead of only in the twin) mirrors the real
## architecture: the computer owns its supervision logic.
var supervision: KvbSupervision = null

## Visualiser (HMI) of this unit.
var visualizer: KvbVisualizer = KvbVisualizer.new()


## Estimated brake reaction time from category + length (KVB-REQ-BRD-003):
## the driver no longer enters a reaction time. Didactic mapping kept in one
## place for traceability.
func brake_reaction_time_s() -> float:
	var base := clampf(0.6 + train_data.length_m / 800.0, 0.6, 1.6)
	match train_data.train_class:
		KvbTypes.KvbTrainClass.AUTOMOTRICE:
			return base * 0.7
		KvbTypes.KvbTrainClass.MARCHANDISE:
			return base * 1.3
		_:
			return base
