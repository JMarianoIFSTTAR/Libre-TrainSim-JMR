class_name TestScenarioMeta
extends GdUnitTestSuite

## Unit tests for scenario metadata resources:
##   - TrackScenario (src/Data/Scripts/Resources/track_scenario.gd)
##   - ScenarioRoute (src/Data/Scripts/Resources/scenario_route.gd)
## Pure data logic (routing, timetables, duplication): no tree, no world,
## no Root. Only RoutePoint/RoutePointStation resources are constructed.

var _created: Array[Resource] = []


func _new_route() -> ScenarioRoute:
	var r := ScenarioRoute.new()
	_created.append(r)
	return r


func _new_station(stop_type: int, duration: int = 0, halt: int = 0) -> RoutePointStation:
	var p := RoutePointStation.new()
	p.stop_type = stop_type
	p.station_name = "S"
	p.duration_since_last_station = duration
	p.planned_halt_time = halt
	_created.append(p)
	return p


func test_route_defaults_are_sane() -> void:
	var r := _new_route()
	assert_bool(r.is_playable).is_true()
	assert_int(r.interval).is_zero()
	assert_array(r.route_points).is_empty()
	assert_int(r.rail_logic_settings.size()).is_zero()


func test_get_start_times_single_when_interval_zero() -> void:
	var r := _new_route()
	r.interval_start = 21600  # 06:00
	r.interval = 0
	assert_array(r.get_start_times()).contains_exactly([21600])


func test_get_start_times_interval_grid() -> void:
	var r := _new_route()
	r.interval_start = 21600      # 06:00
	r.interval_end = 25200        # 07:00
	r.interval = 15               # minutes
	var times := r.get_start_times()
	# Real behavior: the while loop appends interval_end AFTER the increment,
	# so the grid is 06:00, 06:15, 06:30, 06:45, 07:00 (5 entries).
	assert_int(times.size()).is_equal(5)
	assert_int(times[0]).is_equal(21600)
	assert_int(times[1]).is_equal(22500)
	assert_int(times[3]).is_equal(24300)
	assert_int(times[4]).is_equal(25200)


func test_duplicate_is_deep_and_independent() -> void:
	var r := _new_route()
	r.is_playable = false
	r.train_name = "AI_Test"
	r.interval_start = 3600
	r.route_points.append(_new_station(StopType.REGULAR, 120, 60))
	r.interval = 30

	var copy: ScenarioRoute = r.duplicate(true)
	assert_that(copy).is_not_same(r)
	assert_bool(copy.is_playable).is_false()
	assert_str(copy.train_name).is_equal("AI_Test")
	assert_int(copy.interval).is_equal(30)
	assert_int(copy.route_points.size()).is_equal(1)
	# Deep: mutating the copy must not leak into the original.
	copy.route_points[0].planned_halt_time = 999
	assert_int(r.route_points[0].planned_halt_time).is_equal(60)


func test_add_point_marks_route_dirty() -> void:
	var r := _new_route()
	r.add_point(_new_station(StopType.BEGINNING, 0, 0))
	assert_bool(r.dirty).is_true()
	assert_int(r.size()).is_equal(1)


func test_move_point_up_exchanges_order() -> void:
	var r := _new_route()
	var a := _new_station(StopType.BEGINNING, 0, 0)
	var b := _new_station(StopType.REGULAR, 60, 0)
	r.add_point(a)
	r.add_point(b)
	r.move_point_up(1)
	assert_that(r.route_points[0]).is_same(b)
	assert_that(r.route_points[1]).is_same(a)


func test_get_calculated_station_points_accumulates_times() -> void:
	var r := _new_route()
	r.add_point(_new_station(StopType.BEGINNING, 0, 60))     # arrives 3600, waits 60
	r.add_point(_new_station(StopType.REGULAR, 300, 120))    # +300 travel, waits 120
	var table := r.get_calculated_station_points(3600)
	assert_int(table.size()).is_equal(2)
	assert_int(table[0].arrival_time).is_equal(3600)
	assert_int(table[0].departure_time).is_equal(3660)
	assert_int(table[1].arrival_time).is_equal(3960)
	assert_int(table[1].departure_time).is_equal(4080)


func test_get_station_index_counts_only_stations() -> void:
	var r := _new_route()
	var p1 := _new_station(StopType.BEGINNING, 0, 0)
	var waypoint := RoutePoint.new()
	_created.append(waypoint)
	var p2 := _new_station(StopType.REGULAR, 0, 0)
	r.add_point(p1)
	r.add_point(waypoint)
	r.add_point(p2)
	assert_int(r.get_station_index(0)).is_equal(0)
	assert_int(r.get_station_index(1)).is_equal(-1)  # not a station
	assert_int(r.get_station_index(2)).is_equal(1)


func test_get_point_description() -> void:
	var r := _new_route()
	var begin := _new_station(StopType.BEGINNING, 0, 0)
	begin.station_name = "Hauptbahnhof"
	r.add_point(begin)
	assert_str(r.get_point_description(0)).is_equal("First Station: Hauptbahnhof")


func test_scenario_is_route_playable() -> void:
	var sc := TrackScenario.new()
	_created.append(sc)
	var playable := _new_route()
	playable.is_playable = true
	var ai := _new_route()
	ai.is_playable = false
	sc.routes["Player"] = playable
	sc.routes["AI"] = ai
	assert_bool(sc.is_route_playable("Player")).is_true()
	assert_bool(sc.is_route_playable("AI")).is_false()


func test_scenario_init_initializes_collections() -> void:
	var sc := TrackScenario.new()
	_created.append(sc)
	assert_int(sc.routes.size()).is_zero()
	assert_int(sc.rail_logic_settings.size()).is_zero()
	assert_int(sc.time).is_zero()
