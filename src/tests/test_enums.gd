class_name TestEnums
extends GdUnitTestSuite

## Locks in the numeric values of the project-wide enums. These values are
## persisted in scenarios (signal status/operation mode) and serialized into
## save data, so changing them silently would corrupt existing content.


func test_signal_status_values() -> void:
	assert_int(SignalStatus.OFF).is_equal(-1)
	assert_int(SignalStatus.RED).is_equal(0)
	assert_int(SignalStatus.GREEN).is_equal(1)
	assert_int(SignalStatus.ORANGE).is_equal(2)


func test_signal_operation_mode_values() -> void:
	assert_int(SignalOperationMode.BLOCK).is_equal(0)
	assert_int(SignalOperationMode.STATION).is_equal(1)
	assert_int(SignalOperationMode.MANUAL).is_equal(2)


func test_rail_logic_types_values() -> void:
	assert_str(RailLogicTypes.LOGIC).is_equal("Logic")
	assert_str(RailLogicTypes.STATION).is_equal("Station")
	assert_str(RailLogicTypes.SIGNAL).is_equal("Signal")
	assert_str(RailLogicTypes.SPEED_LIMIT).is_equal("Speed")
	assert_str(RailLogicTypes.SPEED_LIMIT_WARNING).is_equal("WarnSpeed")
	assert_str(RailLogicTypes.CONTACT_POINT).is_equal("ContactPoint")
	assert_str(RailLogicTypes.PZB_MAGNET).is_equal("PZBMagnet")


func test_stop_type_values() -> void:
	assert_int(StopType.DO_NOT_STOP).is_equal(0)
	assert_int(StopType.REGULAR).is_equal(1)
	assert_int(StopType.BEGINNING).is_equal(2)
	assert_int(StopType.END).is_equal(3)


func test_reverser_state_values() -> void:
	assert_int(ReverserState.REVERSE).is_equal(-1)
	assert_int(ReverserState.NEUTRAL).is_equal(0)
	assert_int(ReverserState.FORWARD).is_equal(1)


func test_control_type_values() -> void:
	assert_int(ControlType.Keyboard).is_equal(1)
	assert_int(ControlType.Joypad).is_equal(2)
	assert_int(ControlType.Touch).is_equal(4)
	assert_int(ControlType.XBox).is_equal(8 | 2)          # 10
	assert_int(ControlType.Playstation).is_equal(16 | 2)  # 18


func test_door_side_values() -> void:
	assert_int(DoorSide.UNASSIGNED).is_equal(0)
	assert_int(DoorSide.LEFT).is_equal(1)
	assert_int(DoorSide.RIGHT).is_equal(2)


func test_platform_side_values() -> void:
	assert_int(PlatformSide.NONE).is_equal(0)
	assert_int(PlatformSide.LEFT).is_equal(1)
	assert_int(PlatformSide.RIGHT).is_equal(2)
	assert_int(PlatformSide.BOTH).is_equal(3)


func test_signal_type_values() -> void:
	assert_int(RailSignal.SignalType.MAIN).is_equal(1)
	assert_int(RailSignal.SignalType.PRESIGNAL).is_equal(2)
	assert_int(RailSignal.SignalType.COMBINED).is_equal(3)


func test_door_state_values() -> void:
	assert_int(DoorState.State.HALTED).is_equal(0)
	assert_int(DoorState.State.CLOSED).is_equal(1)
	assert_int(DoorState.State.OPENED).is_equal(2)
	assert_int(DoorState.State.CLOSING).is_equal(3)
	assert_int(DoorState.State.OPENING).is_equal(4)
