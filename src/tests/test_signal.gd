class_name TestRailSignal
extends GdUnitTestSuite

## Unit tests for RailSignal (src/Data/Scripts/Signal.gd).
## The rules in set_status() are pure state logic: they only depend on
## signal_type, status and signal_after_node, so a signal can be tested
## without a tree, without world/Root, and without entering _ready().

var _signal_events: int = 0
# Track everything we instanciate so after_test() can free it: gdUnit4 treats
# leaked nodes (orphans) as a warning and reports a non-zero exit code.
var _created: Array[RailSignal] = []


func _on_signal_changed(_sig: Node) -> void:
	_signal_events += 1


func after_test() -> void:
	for s in _created:
		if is_instance_valid(s):
			s.free()
	_created.clear()
	_signal_events = 0


func _a_signal(type: int) -> RailSignal:
	var s := RailSignal.new()
	s.signal_type = type
	_created.append(s)
	return s


func test_presignal_cannot_be_red() -> void:
	var s := _a_signal(RailSignal.SignalType.PRESIGNAL)
	s.set_status(SignalStatus.GREEN)
	assert_int(s.status).is_equal(SignalStatus.GREEN)
	# Attempting to drive a presignal to RED must be refused and ignored.
	s.set_status(SignalStatus.RED)
	assert_int(s.status).is_equal(SignalStatus.GREEN)


func test_main_signal_cannot_be_orange() -> void:
	var s := _a_signal(RailSignal.SignalType.MAIN)
	s.set_status(SignalStatus.GREEN)
	# Attempting to drive a main signal to ORANGE must be refused.
	s.set_status(SignalStatus.ORANGE)
	assert_int(s.status).is_equal(SignalStatus.GREEN)


func test_combined_signal_can_be_orange() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	s.set_status(SignalStatus.GREEN)
	s.set_status(SignalStatus.ORANGE)
	assert_int(s.status).is_equal(SignalStatus.ORANGE)


func test_combined_signal_behind_red_forces_orange() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	var next := _a_signal(RailSignal.SignalType.COMBINED)
	next.set_status(SignalStatus.RED)
	s.signal_type = RailSignal.SignalType.COMBINED
	# Directly link signal_after_node without world lookup.
	s.set("signal_after_node", next)
	s.set_status(SignalStatus.RED)
	# Green attempt behind a red signal must be coerced to orange.
	s.set_status(SignalStatus.GREEN)
	assert_int(s.status).is_equal(SignalStatus.ORANGE)


func test_status_change_emits_signal() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	_signal_events = 0
	s.signal_changed.connect(Callable(self, "_on_signal_changed"))
	s.set_status(SignalStatus.GREEN)
	s.set_status(SignalStatus.RED)
	# Same-status assign is a no-op and must not emit.
	s.set_status(SignalStatus.RED)
	assert_int(_signal_events).is_equal(2)


func test_main_signal_behind_red_stays_red() -> void:
	var s := _a_signal(RailSignal.SignalType.MAIN)
	var next := _a_signal(RailSignal.SignalType.COMBINED)
	next.set_status(SignalStatus.RED)
	s.set("signal_after_node", next)
	s.set_status(SignalStatus.RED)
	# Main signals follow the speed/route logic; GREEN behind red must
	# NOT be downgraded to ORANGE (that rule is presignal/combined only).
	s.set_status(SignalStatus.GREEN)
	assert_int(s.status).is_equal(SignalStatus.GREEN)


func test_block_mode_operation() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	s.set_operation_mode(SignalOperationMode.BLOCK)
	assert_int(s.operation_mode).is_equal(SignalOperationMode.BLOCK)
	assert_int(s.status).is_equal(SignalStatus.GREEN) # block mode frees the signal
	assert_int(s.signal_free_time).is_equal(-1)


func test_station_mode_operation() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	s.set_operation_mode(SignalOperationMode.STATION)
	assert_int(s.operation_mode).is_equal(SignalOperationMode.STATION)
	assert_int(s.status).is_equal(SignalStatus.RED) # station mode holds red
	assert_int(s.signal_free_time).is_equal(-1)


func test_reset_delegates_to_red() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	s.set_status(SignalStatus.GREEN)
	s.speed = 42.0
	s.reset()
	assert_int(s.status).is_equal(SignalStatus.RED)
	assert_int(s.signal_free_time).is_equal(-1)
	assert_float(s.speed).is_equal(-1.0)


func test_get_type_is_signal() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	assert_str(s._get_type()).is_equal(RailLogicTypes.SIGNAL)


func test_set_speed_stores_and_emits() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	_signal_events = 0
	s.signal_changed.connect(Callable(self, "_on_signal_changed"))
	s.set_speed(42.5)
	assert_float(s.speed).is_equal_approx(42.5, 1e-4)
	assert_int(_signal_events).is_equal(1)


func test_set_warn_speed_stores_and_emits() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	_signal_events = 0
	s.signal_changed.connect(Callable(self, "_on_signal_changed"))
	s.set_warn_speed(33.0)
	assert_float(s.warn_speed).is_equal_approx(33.0, 1e-4)
	assert_int(_signal_events).is_equal(1)


func test_give_signal_free_block_mode_turns_green() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	s.set_operation_mode(SignalOperationMode.BLOCK)
	s.set_status(SignalStatus.RED)  # error path must not prevent release
	s.give_signal_free()
	assert_int(s.status).is_equal(SignalStatus.GREEN)


func test_give_signal_free_station_mode_keeps_red() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	s.set_operation_mode(SignalOperationMode.STATION)
	s.give_signal_free()
	assert_int(s.status).is_equal(SignalStatus.RED)


func test_set_data_applies_settings() -> void:
	var s := _a_signal(RailSignal.SignalType.COMBINED)
	var d := SignalSettings.new()
	d.status = SignalStatus.GREEN
	d.signal_free_time = 1234
	d.speed = 60
	d.operation_mode = SignalOperationMode.BLOCK
	s.set_status(SignalStatus.RED)
	s.set_data(d)
	assert_int(s.status).is_equal(SignalStatus.GREEN)
	assert_int(s.signal_free_time).is_equal(-1)  # BLOCK mode resets the timer
	assert_float(s.speed).is_equal_approx(60.0, 1e-4)
	assert_int(s.operation_mode).is_equal(SignalOperationMode.BLOCK)
