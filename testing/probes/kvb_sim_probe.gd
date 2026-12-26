extends SceneTree
## Headless end-to-end probe of the standalone KVB module (KVB-REQ-SIM-008).
##
## Unlike the in-game probes (which load scenes), the KVB module is 100 %
## RefCounted: this probe builds the trackside + on-board + twin entirely from
## the module classes and drives a scripted speed profile.
##
## Scenario (see traceability.md):
##   * S1 : manual carré, CLOSED, at 500 m, first protected point at 150 m
##          (< 200 m -> mauvais glissement -> substitution 10 km/h, SUP-013);
##   * P1 : point of information at 400 m announcing S1 (zero target speed);
##   * X1 : PROX balise at 480 m, restrictive character transmitted only while
##          the signal is still closed (SOL-006, SUP-015).
##   * The train runs at a constant 6.0 m/s (~21.6 km/h): after P1 the
##     10 km/h substitution is already exceeded by +10 -> automatic stop
##     (EXEC_STOP); the train then reaches the still-closed S1 -> the crossing
##     is recorded as a closed-signal violation.
##
## Verdict: PROBE OK if the event log and the counters contain exactly those
## elements, with the log exported as CSV next to the runner results.

const TARGET_SPEED_MPS := 6.0
const SEED := 20261226


func _initialize() -> void:
	var failures: Array[String] = []

	## -- Trackside -----------------------------------------------------
	var trackside := KvbTrackside.new()
	var sig := KvbTypes.SignalData.new()
	sig.id = "S1"
	sig.kind = KvbTypes.KvbSignalKind.CARRE_MANUAL
	sig.position_m = 500.0
	sig.aspect_open = false
	sig.protected_distance_m = 150.0
	trackside.add_signal(sig)
	var poi := KvbTypes.PointOfInfo.new()
	poi.id = "P1"
	poi.position_m = 400.0
	poi.signal_id = "S1"
	trackside.add_point_of_info(poi, [395.0, 400.0], null, true)
	trackside.register_prox("S1", 480.0)

	## -- Twin ----------------------------------------------------------
	var twin := KvbTwin.new(0.1)
	twin.set_seed(SEED)
	var unit := KvbOnboard.new()
	unit.antenna_position_m = 0.0
	unit.speed_mps = 0.0
	twin.add_unit(unit)
	twin.trackside = trackside

	## -- Drive: constant speed for 90 s (540 m, passes S1 at 83.3 s) ----
	twin.run_constant_speed(90.0, TARGET_SPEED_MPS)

	## -- Verdict -------------------------------------------------------
	print("== KVB SIM probe event log ==")
	print(twin.export_log())
	var snapshot := twin.counters_snapshot()
	print("== KVB SIM probe counters ==")
	print(snapshot)

	if not _has_event(twin, "P1", "TELEGRAM_READ"):
		failures.append("P1 announcement telegram missing")
	if not _has_event(twin, "", "STOP_SIGNAL_ANNOUNCED"):
		failures.append("STOP_SIGNAL_ANNOUNCED missing")
	if not _substitution_bad_gliding_10(twin):
		failures.append("substitution must be 10 km/h (bad gliding, 150 m < 200 m)")
	if not _has_event(twin, "", "EXEC_STOP"):
		failures.append("automatic stop (EXEC_STOP) missing after +10 km/h")
	if not _has_event(twin, "PROX:S1", "PROX_READ"):
		failures.append("PROX restrictive character not transmitted while closed")
	if not _has_event(twin, "", "STOP_SIGNAL_CROSSED"):
		failures.append("STOP_SIGNAL_CROSSED missing")
	if twin.closed_signal_violations < 1:
		failures.append("closed-signal violation not recorded")
	if twin.interventions_total < 1:
		failures.append("no intervention counted")

	if failures.is_empty():
		print("PROBE OK: KVB end-to-end scenario behaves as specified")
		quit(0)
	else:
		for f in failures:
			print("PROBE FAIL: " + f)
		quit(1)


func _has_event(twin: KvbTwin, entity_id: String, event_type: String) -> bool:
	for ev in twin.events:
		if ev.event_type == event_type and \
				(entity_id.is_empty() or ev.entity_id == entity_id):
			return true
	return false


## KVB-REQ-SUP-013: distance stop signal -> protected point < 200 m imposes
## the 10 km/h substitution (12.5 / 15) announced with the zero target speed.
func _substitution_bad_gliding_10(twin: KvbTwin) -> bool:
	for ev in twin.events:
		if ev.event_type == "STOP_SIGNAL_ANNOUNCED":
			if absf(ev.detail.get("substitution_kmh", -1.0) - 10.0) < 0.001:
				return true
	return false
