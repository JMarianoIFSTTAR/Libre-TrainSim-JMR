class_name TestMath
extends GdUnitTestSuite

## Unit tests for the Math autoload (src/Data/Scripts/Singletons/Math.gd).
## Pure helper functions: rail geometry, unit conversions, formatting.

func test_speed_to_kmh() -> void:
	assert_float(Math.speed_to_kmh(1.0)).is_equal_approx(3.6, 1e-4)
	assert_float(Math.speed_to_kmh(0.0)).is_zero()
	assert_float(Math.speed_to_kmh(10.0)).is_equal_approx(36.0, 1e-4)


func test_kmh_to_speed() -> void:
	assert_float(Math.kmh_to_speed(36.0)).is_equal_approx(10.0, 1e-4)
	assert_float(Math.kmh_to_speed(0.0)).is_zero()
	assert_float(Math.kmh_to_speed(165.0)).is_equal_approx(45.833333, 1e-3)


func test_roundtrip_speed() -> void:
	assert_float(Math.kmh_to_speed(Math.speed_to_kmh(23.5))).is_equal_approx(23.5, 1e-4)


## Straight track: radius == 0 keeps the heading unchanged.
func test_get_next_rad_straight() -> void:
	assert_float(Math.get_next_rad(0.0, 1.25, 100.0)).is_equal_approx(1.25, 1e-6)


func test_get_next_rad_curve() -> void:
	# rad = distance / radius + world_rot
	assert_float(Math.get_next_rad(100.0, 0.0, 10.0)).is_equal_approx(0.1, 1e-6)
	assert_float(Math.get_next_rad(50.0, 0.5, 25.0)).is_equal_approx(1.0, 1e-6)


func test_get_next_pos_straight() -> void:
	var pos := Vector3(1.0, 2.0, 3.0)
	var next := Math.get_next_pos(0.0, pos, 0.0, 10.0)
	assert_float(next.x).is_equal_approx(11.0, 1e-4)
	assert_float(next.y).is_equal_approx(2.0, 1e-4)
	assert_float(next.z).is_equal_approx(3.0, 1e-4)


func test_get_next_pos_curve_distances() -> void:
	# A full circle of radius 1 has a circumference of 2*PI; walking the
	# whole perimeter must bring the point back to its start.
	var start := Vector3(5.0, 0.0, 0.0)
	var radius := 10.0
	var travelled := TAU * radius
	var after := Math.get_next_pos(radius, start, 0.0, travelled)
	assert_float(after.distance_to(start)).is_less(1e-3)


func test_rad_to_coord_quarter_turn() -> void:
	# radius 10, world_rot 0: center is (pos.x - 0, pos.z - 10) -> (5, 0, -10)
	var pos := Vector3(5.0, 0.0, 0.0)
	var center := Vector3(5.0, 0.0, -10.0)
	# After one quarter turn (PI/2) around the center:
	var after := Math.rad_to_coord(10.0, pos, PI / 2.0, 0.0)
	var expected := center + Vector3(10.0 * sin(PI / 2.0), 0.0, 10.0 * cos(PI / 2.0))
	assert_float(after.distance_to(expected)).is_less(1e-4)


func test_norm_rad() -> void:
	assert_float(Math.norm_rad(0.0)).is_zero()
	assert_float(Math.norm_rad(PI)).is_equal_approx(0.0, 1e-6)
	assert_float(Math.norm_rad(TAU)).is_equal_approx(0.0, 1e-6)
	assert_float(Math.norm_rad(-PI)).is_equal_approx(0.0, 1e-6)


func test_angle_distance_rad() -> void:
	assert_float(Math.angle_distance_rad(0.0, 0.0)).is_zero()
	assert_float(Math.angle_distance_rad(PI, -PI)).is_equal_approx(0.0, 1e-6) # same heading
	assert_float(Math.angle_distance_rad(PI / 2.0, 0.0)).is_equal_approx(PI / 2.0, 1e-6)
	# wraps around: 350 deg vs 10 deg is 20 deg apart (40 deg is wrong)
	assert_float(Math.angle_distance_rad(TAU - TAU / 36.0, TAU / 36.0)).is_equal_approx(TAU / 18.0, 1e-6)


func test_sort_signals_forward() -> void:
	var table := {
		"name": ["B", "A", "C"],
		"position": [2.0, 1.0, 3.0],
	}
	assert_array(Math.sort_signals(table, true)).contains_exactly(["A", "B", "C"])


func test_sort_signals_reverse() -> void:
	var table := {
		"name": ["B", "A", "C"],
		"position": [2.0, 1.0, 3.0],
	}
	assert_array(Math.sort_signals(table, false)).contains_exactly(["C", "B", "A"])


func test_sort_signals_does_not_mutate_input() -> void:
	var table := {
		"name": ["B", "A"],
		"position": [2.0, 1.0],
	}
	Math.sort_signals(table, true)
	assert_array(table["name"]).contains_exactly(["B", "A"])


func test_time_to_string() -> void:
	assert_str(Math.time_to_string([0, 0, 0])).is_equal("00:00:00")
	assert_str(Math.time_to_string([1, 2, 3])).is_equal("01:02:03")
	assert_str(Math.time_to_string([12, 34, 56])).is_equal("12:34:56")


func test_seconds_to_string() -> void:
	assert_str(Math.seconds_to_string(0)).is_equal("00:00:00")
	assert_str(Math.seconds_to_string(3723)).is_equal("01:02:03")
	assert_str(Math.seconds_to_string(86399)).is_equal("23:59:59")


func test_time_seconds_roundtrip() -> void:
	assert_int(Math.time_to_seconds([1, 2, 3])).is_equal(3723)
	var back := Math.seconds_to_time(3723)
	assert_array(back).contains_exactly([1, 2, 3])


func test_distance_to_string() -> void:
	assert_str(Math.distance_to_string(50)).is_equal("40 m")
	assert_str(Math.distance_to_string(120)).is_equal("100 m")
	assert_str(Math.distance_to_string(1500)).is_equal("1.5 km")
	assert_str(Math.distance_to_string(15000)).is_equal("15 km")
