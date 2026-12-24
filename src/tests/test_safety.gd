class_name TestSafety
extends GdUnitTestSuite

## Unit tests for SafetySystem (src/Data/Scripts/SafetySystem.gd).
## A 2-flag state machine: enabling forces emergency braking, releasing
## restores normal driving. No tree, no world, no Root needed.

var _created: Array[SafetySystem] = []


func _new_system() -> SafetySystem:
	var s := SafetySystem.new()
	_created.append(s)
	return s


func after_test() -> void:
	for s in _created:
		if is_instance_valid(s):
			s.free()
	_created.clear()


func test_starts_without_emergency_braking() -> void:
	var s := _new_system()
	assert_bool(s.requires_emergency_braking).is_false()


func test_enable_sets_emergency_braking() -> void:
	var s := _new_system()
	s.enable_emergency_brakes()
	assert_bool(s.requires_emergency_braking).is_true()


func test_release_clears_emergency_braking() -> void:
	var s := _new_system()
	s.enable_emergency_brakes()
	s.release_emergency_brakes()
	assert_bool(s.requires_emergency_braking).is_false()


func test_enable_is_idempotent() -> void:
	var s := _new_system()
	s.enable_emergency_brakes()
	s.enable_emergency_brakes()
	assert_bool(s.requires_emergency_braking).is_true()


func test_release_is_idempotent() -> void:
	var s := _new_system()
	s.release_emergency_brakes()
	s.release_emergency_brakes()
	assert_bool(s.requires_emergency_braking).is_false()
