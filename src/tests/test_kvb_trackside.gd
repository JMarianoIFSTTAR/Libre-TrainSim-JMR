class_name TestKvbTrackside
extends GdUnitTestSuite

## Unit tests for the KVB trackside model ("sol")
## (KVB-REQ-ARC-002/003, SOL-001..008, docs/Kvb/spec-kvb.md sections 2-3).


func _make_poi() -> KvbTrackside:
	var ts := KvbTrackside.new()
	var sig := KvbTypes.SignalData.new()
	sig.id = "S1"
	sig.kind = KvbTypes.KvbSignalKind.CARRE_MANUAL
	sig.position_m = 500.0
	sig.aspect_open = false
	sig.protected_distance_m = 250.0
	ts.add_signal(sig)
	return ts


func test_point_of_info_uses_two_balises() -> void:
	## KVB-REQ-ARC-002: minimum 2 so the mobile determines the reading direction.
	var ts := _make_poi()
	var poi := KvbTypes.PointOfInfo.new()
	poi.id = "P1"
	poi.position_m = 400.0
	poi.signal_id = "S1"
	ts.add_point_of_info(poi, [395.0, 400.0], null, true)
	assert_int(ts.balise_count()).is_equal(2)
	assert_int(ts.poi_count()).is_equal(1)


func test_up_to_five_balises_delivered() -> void:
	## KVB-REQ-ARC-002: points of information span 2..5 balises.
	var ts := _make_poi()
	var poi := KvbTypes.PointOfInfo.new()
	poi.id = "P5"
	poi.position_m = 400.0
	poi.signal_id = "S1"
	ts.add_point_of_info(poi, [396.0, 397.0, 398.0, 399.0, 400.0], null, true)
	assert_int(ts.balise_count()).is_equal(5)


func test_closed_carre_delivers_zero_crossing() -> void:
	## KVB-REQ-SOL-003/SOL-004: a closed non-permissive stop signal (manual
	## carré) gives the crossing control (zero execution speed).
	var ts := _make_poi()
	var poi := KvbTypes.PointOfInfo.new()
	poi.id = "P1"
	poi.position_m = 400.0
	poi.signal_id = "S1"
	ts.add_point_of_info(poi, [395.0, 400.0], null, true)
	var tg := ts.telegram_at(400.0, 1)
	assert_object(tg).is_not_null()
	assert_int(tg.kind).is_equal(KvbTypes.KvbTelegramKind.ZERO_CROSSING)


func test_open_signal_delivers_no_constraint() -> void:
	## KVB-REQ-SOL-005: the telegram reflects the current aspect; an open
	## signal delivers the transparent high limit (didactic).
	var ts := _make_poi()
	ts.set_signal_aspect("S1", true)
	var poi := KvbTypes.PointOfInfo.new()
	poi.id = "P1"
	poi.position_m = 400.0
	poi.signal_id = "S1"
	ts.add_point_of_info(poi, [395.0, 400.0], null, true)
	var tg := ts.telegram_at(400.0, 1)
	assert_object(tg).is_not_null()
	assert_float(tg.speed_kmh).is_equal_approx(
		KvbTypes.OPEN_SIGNAL_LIMIT_KMH, 1e-4)


func test_pure_speed_limit_point_is_execution_speed() -> void:
	## KVB-REQ-SOL-002: a point without signal carries an execution speed.
	var ts := _make_poi()
	var poi := KvbTypes.PointOfInfo.new()
	poi.id = "P2"
	poi.position_m = 300.0
	ts.add_point_of_info(poi, [295.0, 300.0], null, false)
	var tg := ts.telegram_at(300.0, 1)
	assert_object(tg).is_not_null()
	assert_int(tg.kind).is_equal(KvbTypes.KvbTelegramKind.EXECUTION_SPEED)


func test_no_telegram_on_unequipped_stretch() -> void:
	## KVB-REQ-SOL-007 (saupoudrage): a stretch with no balises is simply not
	## supervised — telegram_at returns null.
	var ts := _make_poi()
	assert_object(ts.telegram_at(1000.0, 1)).is_null()


func test_removed_poi_drops_supervision() -> void:
	## KVB-REQ-DGR-002: a missing/faulty balise group removes the supervision
	## of that point (punctual system).
	var ts := _make_poi()
	var poi := KvbTypes.PointOfInfo.new()
	poi.id = "P1"
	poi.position_m = 400.0
	poi.signal_id = "S1"
	ts.add_point_of_info(poi, [395.0, 400.0], null, true)
	ts.remove_poi("P1")
	assert_object(ts.telegram_at(400.0, 1)).is_null()
	assert_int(ts.poi_count()).is_zero()


func test_prox_registration() -> void:
	## KVB-REQ-SOL-006: PROX balise ("balise X") placed before a stop signal.
	var ts := _make_poi()
	ts.register_prox("S1", 480.0)
	assert_float(ts.get_prox_position("S1")).is_equal_approx(480.0, 1e-4)
	assert_array(ts.prox_signal_ids()).contains("S1")


func test_signal_discrimination_kinds() -> void:
	## KVB-REQ-SOL-004: automatic-block sémaphores deliver 30 km/h, manual
	## carrés/sémaphores deliver crossing control only.
	var ts := KvbTrackside.new()
	var sig_a := KvbTypes.SignalData.new()
	sig_a.id = "SA"
	sig_a.kind = KvbTypes.KvbSignalKind.SEMAPHORE_AUTO
	sig_a.position_m = 500.0
	sig_a.aspect_open = false
	ts.add_signal(sig_a)
	var poi_a := KvbTypes.PointOfInfo.new()
	poi_a.id = "PA"
	poi_a.position_m = 400.0
	poi_a.signal_id = "SA"
	ts.add_point_of_info(poi_a, [395.0, 400.0], null, true)
	var tg := ts.telegram_at(400.0, 1)
	assert_object(tg).is_not_null()
	assert_int(tg.kind).is_equal(KvbTypes.KvbTelegramKind.EXECUTION_SPEED)
	assert_float(tg.speed_kmh).is_equal_approx(30.0, 1e-4)
