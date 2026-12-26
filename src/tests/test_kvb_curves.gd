class_name TestKvbCurves
extends GdUnitTestSuite

## Unit tests for the KVB parabola deceleration model
## (KVB-REQ-SUP-002/003/004, docs/Kvb/spec-kvb.md section 5.1).

func test_required_distance_zero_when_at_target() -> void:
	assert_float(KvbCurves.required_distance_m(20.0, 20.0, 0.8, 1.0)).is_zero()
	assert_float(KvbCurves.required_distance_m(15.0, 20.0, 0.8, 1.0)).is_zero()


func test_required_distance_is_a_parabola_in_speed() -> void:
	## d(v) = v*tr + (v² - vt²)/(2a) — quadratic in v, so doubling the speed
	## more than doubles the distance (plus the linear reaction term).
	var vt := 0.0
	var d10 := KvbCurves.required_distance_m(10.0, vt, 1.0, 0.0)
	var d20 := KvbCurves.required_distance_m(20.0, vt, 1.0, 0.0)
	assert_float(d10).is_equal_approx(50.0, 1e-4)
	assert_float(d20).is_equal_approx(200.0, 1e-4)
	assert_float(d20).is_greater(2.0 * d10)


func test_alert_curve_above_control_curve() -> void:
	## Control has a shorter reaction time: at any speed the control curve
	## requires less distance than the alert curve.
	var vt := 0.0
	for v in [10.0, 25.0, 40.0]:
		var alert := KvbCurves.alert_curve_m(v, vt, 0.8)
		var control := KvbCurves.control_curve_m(v, vt, 0.8)
		assert_float(control).is_less(alert)


func test_remaining_distance_clamps_at_zero() -> void:
	assert_float(KvbCurves.remaining_distance_m(100.0, 120.0)).is_zero()
	assert_float(KvbCurves.remaining_distance_m(100.0, 40.0)).is_equal_approx(60.0, 1e-4)


func test_control_speed_inverts_the_curve() -> void:
	## The speed that exactly consumes `remaining` distance must be the one
	## whose control curve equals `remaining`.
	var decel := 0.8
	var vt := 0.0
	var remaining := 300.0
	var speed := KvbCurves.control_speed_kmh(remaining, vt, decel)
	var speed_mps := KvbCurves.kmh_to_mps(speed)
	var back := KvbCurves.control_curve_m(speed_mps, vt, decel)
	assert_float(back).is_equal_approx(remaining, 1e-1)


func test_control_speed_never_below_target() -> void:
	assert_float(KvbCurves.control_speed_kmh(500.0, 20.0, 0.8)).is_greater_equal(20.0)


func test_most_restrictive_keeps_minimum() -> void:
	assert_float(KvbCurves.most_restrictive_remaining(100.0, 40.0)).is_equal_approx(40.0, 1e-4)


func test_unit_conversions() -> void:
	assert_float(KvbCurves.kmh_to_mps(36.0)).is_equal_approx(10.0, 1e-4)
	assert_float(KvbCurves.mps_to_kmh(10.0)).is_equal_approx(36.0, 1e-4)
