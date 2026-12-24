class_name TestModContent
extends GdUnitTestSuite

## Unit tests for ModContentDefinition (src/Data/Scripts/Resources/mod_content.gd).
## Version bookkeeping and semver-string comparison used by the mod loader.
## All logic is pure string/field comparison: no tree, no world, no Root.
##
## Known flaw (documented, not endorsed): _check_semver() compares each field
## independently with `or` (e.g. ">=2.0.0" is satisfied as soon as ANY field is
## >=, so minor>=0 always makes ">=" return true). Tests below lock the ACTUAL
## behavior so a behavioural change is flagged, with the flaw visible.

var _created: Array[ModContentDefinition] = []


func _new_mod(version: Array) -> ModContentDefinition:
	var m := ModContentDefinition.new()
	m.version_major = version[0]
	m.version_minor = version[1]
	m.version_patch = version[2]
	_created.append(m)
	return m


func test_default_version_is_1_0_0() -> void:
	var m := ModContentDefinition.new()
	_created.append(m)
	assert_array(m._semver()).contains_exactly([1, 0, 0])
	assert_str(m._semver_to_string()).is_equal("1.0.0")


func test_semver_roundtrip() -> void:
	var m := _new_mod([2, 14, 3])
	assert_str(m._semver_to_string()).is_equal("2.14.3")
	assert_array(m._semver_from_string("2.14.3")).contains_exactly([2, 14, 3])


func test_equal_operator_matches_exact() -> void:
	var m := _new_mod([1, 2, 3])
	assert_bool(m._check_semver("=1.2.3")).is_true()
	assert_bool(m._check_semver("=1.2.4")).is_false()
	assert_bool(m._check_semver("=1.3.3")).is_false()


func test_greater_than_operator() -> void:
	var m := _new_mod([1, 2, 3])
	assert_bool(m._check_semver(">1.2.3")).is_false()  # strictly greater only
	assert_bool(m._check_semver(">1.2.2")).is_true()
	assert_bool(m._check_semver(">0.9.9")).is_true()


func test_less_than_operator() -> void:
	var m := _new_mod([1, 2, 3])
	assert_bool(m._check_semver("<1.2.4")).is_true()
	assert_bool(m._check_semver("<1.2.3")).is_false()
	assert_bool(m._check_semver("<1.0.0")).is_false()


func test_no_operator_defaults_to_ge_fieldwise() -> void:
	var m := _new_mod([1, 2, 3])
	assert_bool(m._check_semver("1.2.3")).is_true()
	assert_bool(m._check_semver("1.2.2")).is_true()


func test_greater_or_equal_is_satisfied_per_field() -> void:
	# Real behavior: any field >= its bound makes the check pass, so ">=2.0.0"
	# succeeds for 1.2.3 because minor 2 >= 0. Documented known flaw.
	var m := _new_mod([1, 2, 3])
	assert_bool(m._check_semver(">=2.0.0")).is_true()
	assert_bool(m._check_semver(">=1.2.3")).is_true()


func test_less_or_equal_is_satisfied_per_field() -> void:
	# Real behavior: any field <= its bound makes the check pass, so "<=1.0.0"
	# succeeds for 1.2.3 because major 1 <= 1. Documented known flaw.
	var m := _new_mod([1, 2, 3])
	assert_bool(m._check_semver("<=1.0.0")).is_true()
	assert_bool(m._check_semver("<=1.2.3")).is_true()
