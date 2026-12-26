class_name KvbTrackside
extends RefCounted
## Trackside model ("sol") of the KVB simulation (spec: docs/Kvb/spec-kvb.md).
##
## Owns the signals, the points of information (2..5 balises) and the coders
## tying switchable balises to their signal's aspect (KVB-REQ-ARC-001/002/003,
## SOL-001..008). Positions are distances along the route axis (m).

var _signals: Dictionary = {}      ## signal id -> KvbTypes.SignalData
var _pois: Dictionary = {}         ## poi id -> KvbTypes.PointOfInfo
var _balises: Dictionary = {}      ## balise id -> KvbTypes.BaliseData
var _balises_by_position: Array = [] ## sorted [(pos, id)] for crossing detection.


func add_signal(data: KvbTypes.SignalData) -> void:
	_signals[data.id] = data


## Note: `has_signal()` collides with Object.has_signal(StringName); the
## trackside lookup is deliberately named `signal_exists()`.
func signal_exists(id: String) -> bool:
	return _signals.has(id)


func get_signal(id: String) -> KvbTypes.SignalData:
	return _signals.get(id) as KvbTypes.SignalData


func set_signal_aspect(id: String, open: bool) -> void:
	var sig := get_signal(id)
	if sig != null:
		sig.aspect_open = open


## Add a point of information made of 2..5 balises (KVB-REQ-ARC-002).
## `balise_positions_m` are the balise positions along the route, sorted by
## travel direction; `poi_id` identifies the group.
func add_point_of_info(poi: KvbTypes.PointOfInfo,
		balise_positions_m: Array, fixed_telegram: KvbTypes.Telegram = null,
		switchable_for_signal: bool = false) -> void:
	assert(balise_positions_m.size() >= 2 and balise_positions_m.size() <= 5,
		"KVB-REQ-ARC-002: a point of information needs 2..5 balises")
	_pois[poi.id] = poi
	for i in balise_positions_m.size():
		var bal := KvbTypes.BaliseData.new()
		bal.id = "%s#%d" % [poi.id, i]
		bal.position_m = balise_positions_m[i]
		bal.is_switchable = switchable_for_signal
		bal.coder_signal_id = poi.signal_id if switchable_for_signal else ""
		bal.fixed_telegram = fixed_telegram if not switchable_for_signal else null
		bal.poi_id = poi.id
		_balises[bal.id] = bal
		_balises_by_position.append([bal.position_m, bal.id])
	_balises_by_position.sort_custom(
		func(a, b): return a[0] < b[0])


## Point of information lookup.
func get_poi(id: String) -> KvbTypes.PointOfInfo:
	return _pois.get(id) as KvbTypes.PointOfInfo


## Deliver the telegram(s) of the balises crossed at `position_m`: actually the
## mobile reads the whole point of information through its balise group. Here we
## return the resulting supervision-relevant telegram for the whole POI
## (KVB-REQ-SOL-002): target speed + distance, execution speed, or zero =
## non-permissive stop-signal crossing control.
func telegram_at(position_m: float, _direction: int) -> KvbTypes.Telegram:
	var poi_id := _poi_at(position_m)
	if poi_id.is_empty():
		return null
	## KVB-REQ-DGR-002: a deliberately missing/faulty point of information is
	## simply not supervised (punctual system). A removed POI -> no telegram.
	if not _pois.has(poi_id):
		return null
	var poi: KvbTypes.PointOfInfo = _pois.get(poi_id)
	if poi == null:
		return null
	## Pure speed-limit point (no associated signal): execution speed.
	if poi.signal_id.is_empty():
		var telegram := KvbTypes.Telegram.new(
			KvbTypes.KvbTelegramKind.EXECUTION_SPEED, _limit_kmh_for(poi))
		telegram.poi_id = poi_id
		return telegram
	## Point tied to a signal: the telegram reflects the current aspect
	## (KVB-REQ-SOL-005, switchable balise + coder).
	var sig: KvbTypes.SignalData = _signals.get(poi.signal_id)
	if sig == null:
		return null
	if sig.aspect_open:
		## Open signal: no restrictive supervision (fall-back loop stays
		## transparent). Didactic high limit so the unit records "no
		## constraint" without any false control.
		var open_telegram := KvbTypes.Telegram.new(
			KvbTypes.KvbTelegramKind.EXECUTION_SPEED,
			KvbTypes.OPEN_SIGNAL_LIMIT_KMH)
		open_telegram.poi_id = poi_id
		open_telegram.signal_id = poi.signal_id
		return open_telegram
	## Closed signal: discriminate the signal types (KVB-REQ-SOL-004).
	var tg := KvbTypes.Telegram.new(
		KvbTypes.KvbTelegramKind.TARGET_SPEED, 0.0)
	tg.poi_id = poi_id
	tg.signal_id = poi.signal_id
	match sig.kind:
		KvbTypes.KvbSignalKind.CARRE_AUTO:
			## Crossing control + 30 km/h to the next end-of-block signal.
			tg.kind = KvbTypes.KvbTelegramKind.ZERO_CROSSING
		KvbTypes.KvbSignalKind.CARRE_MANUAL, \
		KvbTypes.KvbSignalKind.SEMAPHORE_MANUAL:
			## Crossing control only.
			tg.kind = KvbTypes.KvbTelegramKind.ZERO_CROSSING
		KvbTypes.KvbSignalKind.SEMAPHORE_AUTO:
			## 30 km/h to the next end-of-block signal (execution control).
			tg.kind = KvbTypes.KvbTelegramKind.EXECUTION_SPEED
			tg.speed_kmh = 30.0
	return tg


## Whether a point of information is present at `position_m` (a balise group
## foot). Used by the twin to trigger the reading.
func poi_at(position_m: float) -> bool:
	return not _poi_at(position_m).is_empty()


func _poi_at(position_m: float) -> String:
	for entry in _balises_by_position:
		var bal: KvbTypes.BaliseData = _balises.get(entry[1])
		if bal != null and absf(bal.position_m - position_m) < 1.0:
			return bal.poi_id
	return ""


func _target_distance_for(poi: KvbTypes.PointOfInfo,
		sig: KvbTypes.SignalData) -> float:
	## Distance between the point of information and the signal itself.
	var dist := absf(sig.position_m - poi.position_m)
	## Store the gliding character through the profile flag (didactic): GOOD
	## gliding means the substitution stays 30 km/h, BAD means it is bounded by
	## the PROX characteristic (KVB-REQ-SUP-013).
	return dist


## Execution speed limit carried by a pure speed point (didactic data).
func _limit_kmh_for(_poi: KvbTypes.PointOfInfo) -> float:
	return 30.0


## Remove a point of information to simulate a missing/faulty balise group
## (KVB-REQ-DGR-002): after removal the stretch simply is not supervised.
func remove_poi(id: String) -> void:
	_pois.erase(id)
	var remaining: Array = []
	for entry in _balises_by_position:
		var bal: KvbTypes.BaliseData = _balises.get(entry[1])
		if bal != null and bal.poi_id != id:
			remaining.append(entry)
		else:
			_balises.erase(entry[1])
	_balises_by_position = remaining


func balise_count() -> int:
	return _balises.size()


func poi_count() -> int:
	return _pois.size()


func signal_count() -> int:
	return _signals.size()


## Registered PROX balises ("balise X", KVB-REQ-SOL-006): a PROX balise may be
## placed up to 200 m before a *mauvais-glissement* stop signal and transmits
## the restrictive character only if the signal is still closed. The twin maps
## signal id -> PROX balise position (m).
var _prox_positions: Dictionary = {}  ## signal id -> position_m.


func register_prox(signal_id: String, position_m: float) -> void:
	assert(position_m >= 0.0,
		"KVB-REQ-SOL-006: PROX balise placed before the stop signal")
	_prox_positions[signal_id] = position_m


func get_prox_position(signal_id: String) -> float:
	return _prox_positions.get(signal_id, -1.0)


func prox_signal_ids() -> Array[String]:
	return _prox_positions.keys()


func poi_ids() -> Array[String]:
	return _pois.keys()


func signal_ids() -> Array[String]:
	return _signals.keys()
