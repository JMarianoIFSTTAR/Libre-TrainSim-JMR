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
