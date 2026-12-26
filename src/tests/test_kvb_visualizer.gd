class_name TestKvbVisualizer
extends GdUnitTestSuite

## Unit tests for the driver visualisation / warnings
## (KVB-REQ-HMI-001..007, docs/Kvb/spec-kvb.md section 6). KvbVisualizer is a
## pure RefCounted panel, so every case runs headless.

func test_default_display_is_speed_active() -> void:
	## HMI-002: the minimal display shows "---" (speed control) by default.
	var v := KvbVisualizer.new()
	assert_str(v.main_display()).is_equal(KvbVisualizer.CHAR_SPEED_ACTIVE)
	assert_str(v.aux_display()).is_empty()


func test_no_alarms_when_driving_within_limits() -> void:
	var v := KvbVisualizer.new()
	v.update_display(KvbTypes.KvbControlKind.NONE, false, KvbTypes.KvbGliding.GOOD, 160.0)
	assert_bool(v.alarm_exec_5).is_false()
	assert_bool(v.alarm_emergency_stop).is_false()
	assert_str(v.main_display()).is_equal(KvbVisualizer.CHAR_SPEED_ACTIVE)


func test_exec_alarm_sets_audible_alarm() -> void:
	## HMI-004: +5 km/h over execution speed -> audible alarm.
	var v := KvbVisualizer.new()
	v.update_display(KvbTypes.KvbControlKind.EXEC_ALARM, false, KvbTypes.KvbGliding.GOOD, 160.0)
	assert_bool(v.alarm_exec_5).is_true()
	assert_bool(v.alarm_emergency_stop).is_false()


func test_dec_control_sets_emergency_warning() -> void:
	## HMI-004: control curve crossed -> automatic-stop warning.
	var v := KvbVisualizer.new()
	v.update_display(KvbTypes.KvbControlKind.DECEL_CONTROL, false, KvbTypes.KvbGliding.GOOD, 160.0)
	assert_bool(v.alarm_emergency_stop).is_true()
	assert_bool(v.alarm_exec_5).is_false()


func test_announced_closed_stop_good_gliding_40() -> void:
	## HMI-003/HMI-002: closed stop announced with good gliding -> "00" (40 km/h).
	var v := KvbVisualizer.new()
	v.update_display(KvbTypes.KvbControlKind.NONE, true, KvbTypes.KvbGliding.GOOD, 160.0)
	assert_str(v.main_display()).is_equal(KvbVisualizer.CHAR_STOP_40)


func test_announced_closed_stop_bad_gliding_15() -> void:
	## KVB-REQ-SUP-013/014, HMI-002: bad gliding (< 200 m) -> "000" (15 km/h).
	var v := KvbVisualizer.new()
	v.update_display(KvbTypes.KvbControlKind.NONE, true, KvbTypes.KvbGliding.BAD, 160.0)
	assert_str(v.main_display()).is_equal(KvbVisualizer.CHAR_STOP_15)


func test_high_speed_control_char() -> void:
	## HMI-002: speed limit > 160 km/h switches the minimal display to "b".
	var v := KvbVisualizer.new()
	v.update_display(KvbTypes.KvbControlKind.NONE, false, KvbTypes.KvbGliding.GOOD, 200.0)
	assert_str(v.main_display()).is_equal(KvbVisualizer.CHAR_CONTROL_HIGH)


func test_decel_alert_shows_pre_announcement() -> void:
	## HMI-002: deceleration control (alert) -> "p".
	var v := KvbVisualizer.new()
	v.update_display(KvbTypes.KvbControlKind.DECEL_ALERT, false, KvbTypes.KvbGliding.GOOD, 160.0)
	assert_str(v.main_display()).is_equal(KvbVisualizer.CHAR_PRE_ANNOUNCE)


func test_fault_reporting_and_clear() -> void:
	## HMI-004/DGR-001: ground and on-board faults are latched until cleared.
	var v := KvbVisualizer.new()
	assert_bool(v.lamp_ground_fault).is_false()
	v.report_ground_fault()
	assert_bool(v.lamp_ground_fault).is_true()
	v.report_onboard_fault()
	assert_bool(v.lamp_onboard_fault).is_true()
	v.clear_faults()
	assert_bool(v.lamp_ground_fault).is_false()
	assert_bool(v.lamp_onboard_fault).is_false()
