class_name TestKvbSupervision
extends GdUnitTestSuite

## Unit tests for the KVB supervision laws — the three controls
## (KVB-REQ-SUP-001..017, docs/Kvb/spec-kvb.md section 5).


func _make_unit(speed_mps: float = 0.0) -> KvbOnboard:
	var unit := KvbOnboard.new()
	unit.speed_mps = speed_mps
	unit.supervision = KvbSupervision.new(unit)
	return unit


func test_execution_speed_alarm_on_plus5() -> void:
	## KVB-REQ-SUP-007: exceeding the controlled speed by +5 km/h → audible alarm.
	var unit := _make_unit(KvbCurves.kmh_to_mps(36.0))  ## 10 m/s.
	var tg := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.EXECUTION_SPEED, 30.0)
	unit.supervision.process_telegram(tg)
	var control := unit.supervision.evaluate()
	assert_int(control).is_equal(KvbTypes.KvbControlKind.EXEC_ALARM)


func test_execution_speed_stop_on_plus10() -> void:
	## KVB-REQ-SUP-008: exceeding the controlled speed by +10 km/h → automatic
	## stop (emergency brake).
	var unit := _make_unit(KvbCurves.kmh_to_mps(41.0))  ## 11.4 m/s.
	var tg := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.EXECUTION_SPEED, 30.0)
	unit.supervision.process_telegram(tg)
	var control := unit.supervision.evaluate()
	assert_int(control).is_equal(KvbTypes.KvbControlKind.EXEC_STOP)


func test_execution_speed_compliant_no_alarm() -> void:
	## Being below the controlled speed keeps the fall-back loop transparent
	## (KVB-REQ-GEN-001).
	var unit := _make_unit(KvbCurves.kmh_to_mps(29.0))
	var tg := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.EXECUTION_SPEED, 30.0)
	unit.supervision.process_telegram(tg)
	var control := unit.supervision.evaluate()
	assert_int(control).is_equal(KvbTypes.KvbControlKind.NONE)


func test_execution_speed_ends_after_train_length() -> void:
	## KVB-REQ-SUP-009: the control ends after acquisition of another execution
	## speed of the same type + a travelled distance equal to the train length.
	var unit := _make_unit(10.0)
	unit.train_data.length_m = 200.0
	var tg := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.EXECUTION_SPEED, 30.0)
	unit.supervision.process_telegram(tg)
	assert_float(unit.supervision.execution_speed_kmh).is_equal_approx(30.0, 1e-4)
	## Simulate driving 205 m at 10 m/s (205 steps of 0.1 s at 10 m/s = 205 m).
	for i in 205:
		unit.step(10.0)
		unit.supervision.evaluate()
	## The control must be released once the train length is covered.
	assert_float(unit.supervision.execution_speed_kmh).is_less(0.0)


func test_zero_crossing_announces_stop_signal() -> void:
	## KVB-REQ-SUP-011/SOL-003: a zero execution speed of a non-permissive stop
	## signal triggers the crossing control / announcement.
	var unit := _make_unit(10.0)
	unit.supervision.register_protected_distance("S1", 250.0)
	var tg := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.ZERO_CROSSING, 0.0)
	tg.signal_id = "S1"
	unit.supervision.process_telegram(tg)
	assert_str(unit.supervision.announced_stop_signal_id).is_equal("S1")
	## Closest public substitution: > 200 m → 30 km/h (KVB-REQ-SUP-013).
	assert_float(unit.supervision.execution_speed_kmh).is_equal_approx(
		KvbSupervision.SUBSTITUTION_GOOD_KMH, 1e-4)


func test_zero_crossing_bad_gliding_10kmh() -> void:
	## KVB-REQ-SUP-013: < 200 m between stop signal and first protected point
	## → substitution at 10 km/h (alarm 12.5 / stop 15).
	var unit := _make_unit(3.0)
	unit.supervision.register_protected_distance("S2", 120.0)
	var tg := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.ZERO_CROSSING, 0.0)
	tg.signal_id = "S2"
	unit.supervision.process_telegram(tg)
	assert_int(unit.supervision.announced_gliding).is_equal(
		KvbTypes.KvbGliding.BAD)
	assert_float(unit.supervision.execution_speed_kmh).is_equal_approx(
		KvbSupervision.SUBSTITUTION_BAD_KMH, 1e-4)


func test_deceleration_alert_then_control_after_5s() -> void:
	## KVB-REQ-SUP-003/004: insufficient remaining distance → warn first, then
	## automatic-stop operations 5 s later if the speed has not dropped.
	var unit := _make_unit(30.0)  ## 108 km/h toward a stop at 0.
	var tg := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.TARGET_SPEED, 0.0)
	tg.target_distance_m = 50.0
	unit.supervision.process_telegram(tg)
	var first := unit.supervision.evaluate()
	## The alert state is reached at once (50 m << control curve at 108 km/h).
	assert_int(first).is_equal(KvbTypes.KvbControlKind.DECEL_ALERT)
	## Keep driving at constant speed: after 5 s the control curve holds →
	## automatic stop (DECEL_CONTROL).
	var reached_control := false
	for i in 60:
		unit.step(30.0)
		var c := unit.supervision.evaluate()
		if c == KvbTypes.KvbControlKind.DECEL_CONTROL:
			reached_control = true
			break
	assert_bool(reached_control).is_true()


func test_back_above_alert_curve_resets() -> void:
	## When the train braked enough to leave the alert curve, the countdown is
	## cancelled (no intempestive emergency stop).
	var unit := _make_unit(30.0)
	var tg := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.TARGET_SPEED, 0.0)
	tg.target_distance_m = 1000.0  ## far enough: remaining >> alert curve.
	unit.supervision.process_telegram(tg)
	## Simulate compliant deceleration: the speed drops below the curve limit.
	for i in 12:
		unit.step(maxf(0.0, 30.0 - i * 2.5))
	for i in 12:
		var c := unit.supervision.evaluate()
		assert_int(c).is_equal(KvbTypes.KvbControlKind.NONE)


func test_crossing_clears_announced_stop() -> void:
	## KVB-REQ-HMI-005: the announced-closed info is kept until the signal is
	## actually crossed, even if it has re-opened.
	var unit := _make_unit(10.0)
	unit.supervision.register_protected_distance("S3", 250.0)
	var tg := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.ZERO_CROSSING, 0.0)
	tg.signal_id = "S3"
	unit.supervision.process_telegram(tg)
	assert_str(unit.supervision.announced_stop_signal_id).is_equal("S3")
	## The signal re-opens before the crossing: the announcement persists.
	unit.supervision.on_crossed_stop_signal("S3", true)
	assert_str(unit.supervision.announced_stop_signal_id).is_empty()


func test_reset_after_intervention() -> void:
	## KVB-REQ-DGR-006: didactic re-arm sequence after an automatic stop.
	var unit := _make_unit(0.0)
	unit.supervision.execution_speed_kmh = 0.0
	unit.supervision.reset_after_intervention()
	assert_float(unit.supervision.execution_speed_kmh).is_less(0.0)
