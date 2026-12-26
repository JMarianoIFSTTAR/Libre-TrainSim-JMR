class_name KvbTypes
## Shared data types of the KVB simulation module (spec: docs/Kvb/spec-kvb.md).
##
## Pure data — no engine, scene-tree or game-code dependency. Every class here
## is a plain RefCounted so the module can be exercised 100 % headless.
##
## The simulation is a *didactic* translation of the French KVB (see
## KVB-REQ-GEN-004): the parabola principle and public thresholds (+5/+10,
## 30/10, 5 s) are modelled, exact SNCF coefficients are not public and are
## replaced by explicitly configured, documented values.

## Kind of telegram delivered by a point of information (KVB-REQ-SOL-002).
enum KvbTelegramKind {
	TARGET_SPEED,    ## "vitesse but": target speed + target distance (+ profile).
	EXECUTION_SPEED, ## "vitesse d'exécution": controlled immediately.
	ZERO_CROSSING,   ## zero execution speed = stop-signal crossing control.
}

## Didactic "no constraint" limit for an open signal (fall-back loop stays
## transparent). Real SNCF values are not public (KVB-REQ-GEN-004).
const OPEN_SIGNAL_LIMIT_KMH := 300.0

## Train class used to derive data-panel values (KVB-REQ-ARC-006, SUP-016).
enum KvbTrainClass {
	AUTOMOTRICE,
	MARCHANDISE,
	MESSAGERIE,
	VOYAGEUR,
	TGV_220,
	ME160,
}

## Signal discrimination as KVB does it (KVB-REQ-SOL-004).
enum KvbSignalKind {
	CARRE_AUTO,      ## automatic-block carré: crossing control + 30 km/h.
	CARRE_MANUAL,    ## manual-block carré/sémaphore: crossing control only.
	SEMAPHORE_AUTO,  ## automatic-block sémaphore: 30 km/h to next end-of-block.
	SEMAPHORE_MANUAL, ## manual-block sémaphore: crossing control only.
}

## Gliding character of the approach (KVB-REQ-SUP-013/014).
enum KvbGliding {
	GOOD, ## distance stop signal -> first protected point > 200 m.
	BAD,  ## distance < 200 m: restrictive character only via PROX balise.
}

## Result of the supervision logic at a given step.
enum KvbControlKind {
	NONE,             ## driving within the limits.
	DECEL_ALERT,      ## alert curve crossed -> warn the driver.
	DECEL_CONTROL,    ## control curve crossed -> automatic-stop operations.
	EXEC_ALARM,       ## execution speed exceeded by +5 km/h -> audible alarm.
	EXEC_STOP,        ## execution speed exceeded by +10 km/h -> automatic stop.
	CROSSING_CONTROL, ## zero execution speed at a closed non-permissive signal.
	SUBSTITUTION_30,  ## substitution at 30 km/h (35 alarm / 40 stop).
	SUBSTITUTION_10,  ## substitution at 10 km/h (12.5 alarm / 15 stop).
}

## Telegram content (KVB-REQ-SOL-002/SOL-003).
class Telegram:
	var kind: KvbTelegramKind
	var speed_kmh: float = 0.0          ## target speed or execution speed.
	var target_distance_m: float = 0.0  ## only for TARGET_SPEED ("point but").
	var has_target_profile: bool = false ## only for TARGET_SPEED, non-level.
	var signal_id: String = ""          ## associated signal (empty = pure limit).
	var poi_id: String = ""             ## emitting point of information.

	func _init(p_kind: KvbTelegramKind = KvbTelegramKind.EXECUTION_SPEED,
			p_speed_kmh: float = 0.0) -> void:
		kind = p_kind
		speed_kmh = p_speed_kmh

	func is_zero_crossing() -> bool:
		return kind == KvbTelegramKind.ZERO_CROSSING \
			or (kind == KvbTelegramKind.EXECUTION_SPEED and speed_kmh <= 0.0)

## Train data as validated on the data panel (KVB-REQ-ARC-006); EMUs know
## these values directly (no panel).
class TrainData:
	var train_class: KvbTrainClass = KvbTrainClass.VOYAGEUR
	var v_max_kmh: float = 160.0
	var length_m: float = 200.0
	## Didactic service deceleration used by the model curves (m/s²). The real
	## SNCF parametrisation is not public; this is a transparent simplification.
	var decel_mps2: float = 0.8
	var has_electropneumatic_brake: bool = false
	## Category-specific signalled limit (KVB-REQ-SUP-016).
	var category_speed_limit_kmh: float = 160.0

## Trackside signal (KVB-REQ-SOL-004/SOL-005).
class SignalData:
	var id: String = ""
	var kind: KvbSignalKind = KvbSignalKind.CARRE_MANUAL
	var aspect_open: bool = true
	var position_m: float = 0.0
	## Distance from the stop signal to its first protected point (m), used to
	## pick the 30/10 substitution (KVB-REQ-SUP-013).
	var protected_distance_m: float = 300.0

	func is_permissive() -> bool:
		return false

## Balise (KVB-REQ-SOL-005/SOL-006, ARC-003/004).
class BaliseData:
	var id: String = ""
	var position_m: float = 0.0
	var is_switchable: bool = false   ## switchable = linked to a coder (signal aspect).
	var fixed_telegram: Telegram = null ## for fixed balises.
	var coder_signal_id: String = ""  ## for switchable balises.
	var poi_id: String = ""

## Point of information: 2..5 balises (KVB-REQ-ARC-002).
class PointOfInfo:
	var id: String = ""
	var position_m: float = 0.0
	var balise_ids: Array[String] = []
	var signal_id: String = ""        ## associated signal (empty = pure limit).
	var profile_for_signal: bool = false

## Timestamped event record for the twin log (KVB-REQ-SIM-003).
class KvbEvent:
	var time_s: float = 0.0
	var entity_id: String = ""        ## emitting entity (unit id, signal id, balise id).
	var event_type: String = ""
	var detail: Dictionary = {}

	func _init(p_time_s: float, p_entity_id: String, p_type: String,
			p_detail: Dictionary = {}) -> void:
		time_s = p_time_s
		entity_id = p_entity_id
		event_type = p_type
		detail = p_detail

	func to_csv_line() -> String:
		var parts: Array[String] = []
		parts.append("%.3f" % time_s)
		parts.append(entity_id)
		parts.append(event_type)
		parts.append(",".join(Array(detail.keys())))
		parts.append(",".join(Array(detail.values())))
		return "|".join(parts)
