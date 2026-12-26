class_name TestKvbTwin
extends GdUnitTestSuite

## Unit tests for the coupled ground/on-board simulator ("digital twin")
## (KVB-REQ-SIM-001..010, docs/Kvb/spec-kvb.md section 8).


## Build a small scenario: one signal S1 (manual carré, closed) at 500 m with
## a point of information P1 at 400 m (announcement) and a PROX balise at
## 480 m, plus a second open signal S2 further away.
func _scenario(twin: KvbTwin) -> void:
	var sig := KvbTypes.SignalData.new()
	sig.id = "S1"
	sig.kind = KvbTypes.KvbSignalKind.CARRE_MANUAL
	sig.position_m = 500.0
	sig.aspect_open = false
	sig.protected_distance_m = 250.0
	twin.trackside.add_signal(sig)
	var poi := KvbTypes.PointOfInfo.new()
	poi.id = "P1"
	poi.position_m = 400.0
	poi.signal_id = "S1"
	twin.trackside.add_point_of_info(poi, [395.0, 400.0], null, true)
	twin.trackside.register_prox("S1", 480.0)


func _make_twin(speed_mps: float = 10.0) -> KvbTwin:
	var twin := KvbTwin.new(0.1)
	_scenario(twin)
	var unit := KvbOnboard.new()
	unit.antenna_position_m = 0.0
	unit.speed_mps = speed_mps
	twin.add_unit(unit)
	return twin


func test_twin_share_clock_and_fixed_step() -> void:
	## KVB-REQ-SIM-001/002: the twin advances a shared clock by the fixed step.
	var twin := _make_twin()
	twin.run_constant_speed(2.0, 10.0)
	assert_float(twin.time_s).is_equal_approx(2.0, 1e-3)


func test_telegram_event_timestamped() -> void:
	## KVB-REQ-SIM-003: balise readings are timestamped with the entity id.
	var twin := _make_twin(10.0)
	twin.run_constant_speed(42.0, 10.0)  ## 420 m: crosses P1 (400) and PROX (480).
	var event_types: Array[String] = []
	var seen_poi := false
	for ev in twin.events:
		event_types.append(ev.event_type)
		if ev.event_type == "TELEGRAM_READ" and ev.entity_id == "P1":
			seen_poi = true
			assert_float(ev.time_s).is_greater(0.0)
	assert_bool(seen_poi).is_true()
	assert_array(event_types).contains(["TELEGRAM_READ"])


func test_determinism_same_seed() -> void:
	## KVB-REQ-SIM-004: identical scenario + seed → identical event logs.
	var a := _make_twin()
	var b := _make_twin()
	a.set_seed(1234)
	b.set_seed(1234)
	a.run_constant_speed(60.0, 10.0)
	b.run_constant_speed(60.0, 10.0)
	assert_str(a.export_log()).is_equal(b.export_log())
	assert_int(a.events.size()).is_equal(b.events.size())
	assert_float(a.time_s).is_equal_approx(b.time_s, 1e-6)


func test_different_seed_may_differ() -> void:
	## Different seeds do not have to differ in the nominal (non-random) path;
	## the guarantee is per-seed determinism. Keep the invariant cheap to check.
	var a := _make_twin()
	var b := _make_twin()
	a.set_seed(1)
	b.set_seed(2)
	a.run_constant_speed(30.0, 10.0)
	b.run_constant_speed(30.0, 10.0)
	assert_int(a.events.size()).is_equal(b.events.size())


func test_exception_speed_overspeed_counters() -> void:
	## KVB-REQ-SIM-006: counters feed the calibration vs CGPC figures. A train
	## exceeding a 30 km/h execution limit by +10 km/h counts an intervention.
	var twin := _make_twin(KvbCurves.kmh_to_mps(41.0))  ## 11.4 m/s.
	## Force an execution limit by crossing the pure limit point P2 (30 km/h).
	var p2 := KvbTypes.PointOfInfo.new()
	p2.id = "P2"
	p2.position_m = 200.0
	twin.trackside.add_point_of_info(p2, [195.0, 200.0], null, false)
	twin.run_constant_speed(30.0, KvbCurves.kmh_to_mps(41.0))
	assert_int(twin.overspeed_interventions).is_greater_equal(1)
	assert_int(twin.interventions_total).is_greater_equal(1)


func test_closed_signal_crossing_recorded() -> void:
	## A train that crosses the closed signal S1 records a violation
	## (KVB-REQ-SIM-006, CGPC closed-signal violations).
	var twin := _make_twin(10.0)
	twin.run_constant_speed(60.0, 10.0)  ## 600 m > S1 at 500 m.
	assert_int(twin.closed_signal_violations).is_greater_equal(1)


func test_missing_poi_fault_not_supervised() -> void:
	## KVB-REQ-SIM-005/DGR-002: a missing point injects no telegram.
	var twin := _make_twin()
	twin.fault_remove_poi = "P1"
	twin.run_constant_speed(42.0, 10.0)
	var hijacked := false
	for ev in twin.events:
		if ev.entity_id == "P1" and ev.event_type == "TELEGRAM_READ":
			hijacked = true
	assert_bool(hijacked).is_false()


func test_prox_only_when_closed() -> void:
	## KVB-REQ-SOL-006/SUP-015: the PROX balise transmits the restrictive
	## character only if the signal is still closed when approached.
	var twin := _make_twin(10.0)
	twin.trackside.set_signal_aspect("S1", true)  ## signal re-opened.
	twin.run_constant_speed(60.0, 10.0)  ## crosses PROX at 480 m.
	var saw_prox := false
	for ev in twin.events:
		if ev.event_type == "PROX_READ":
			saw_prox = true
	assert_bool(saw_prox).is_false()


func test_headless_export_log() -> void:
	## KVB-REQ-SIM-008/009: headless-exportable structured log.
	var twin := _make_twin()
	twin.run_constant_speed(45.0, 10.0)  ## 450 m: crosses P1 (announcement at 400 m).
	var log := twin.export_log()
	assert_bool(log.is_empty()).is_false()
	assert_int(twin.counters_snapshot().size()).is_equal(5)


func test_empty_twin_log_empty() -> void:
	var twin := KvbTwin.new(0.1)
	twin.run_constant_speed(1.0, 10.0)
	assert_str(twin.export_log()).is_empty()
