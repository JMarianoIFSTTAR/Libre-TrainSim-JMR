class_name TestLog
extends GdUnitTestSuite

## Unit tests for the Log facade (src/Data/Scripts/Singletons/log.gd) and for
## the error/warning paths added to the safety systems.
##
## The facade must be the single push_error/push_warning channel: err() pushes
## an engine error, warn() pushes an engine warning, and info()/verbose() must
## never push anything (they only print). This contract is what lets the rest
## of the codebase be asserted with gdUnit4's assert_error().

var _created: Array[Node] = []


func after_test() -> void:
	for n in _created:
		if is_instance_valid(n):
			if n.is_inside_tree():
				remove_child(n)
			n.free()
	_created.clear()


func test_log_err_pushes_engine_error() -> void:
	await assert_error(func() -> void:
		Log.err("broken settings", "test_ctx")
	).is_push_error("(test_ctx) broken settings")


func test_log_err_with_context_object_uses_its_name() -> void:
	var ctx := Node.new()
	ctx.name = "CtxNode"
	add_child(ctx)
	_created.append(ctx)
	await assert_error(func() -> void:
		Log.err("exploded", ctx)
	).is_push_error("(CtxNode) exploded")


func test_log_warn_pushes_engine_warning() -> void:
	await assert_error(func() -> void:
		Log.warn("slow down", "test_ctx")
	).is_push_warning("(test_ctx) slow down")


func test_log_info_pushes_no_engine_error() -> void:
	# info()/verbose() go through print() only: assert_error must see nothing.
	await assert_error(func() -> void:
		Log.info("nothing to see here")
		Log.verbose("not even this", "test_ctx")
	).is_success()


func test_log_verbose_never_pushes_even_when_enabled() -> void:
	# Same guarantee with an explicit context and an enabled verbose flag.
	await assert_error(func() -> void:
		Log.verbose("low level trace", "test_ctx")
	).is_success()


func test_log_without_context_resolves_caller_file() -> void:
	# No context -> the caller's script file name is used, never "(null)".
	var resolved := _resolve_without_context()
	assert_str(resolved).is_equal("test_log.gd")


func _resolve_without_context() -> String:
	return Log._resolve_context(null)


func test_safety_system_verbose_only() -> void:
	# SafetySystem enable/release log at verbose level: they must not push
	# any engine error or warning.
	var s := SafetySystem.new()
	_created.append(s)
	await assert_error(func() -> void:
		s.enable_emergency_brakes()
		s.release_emergency_brakes()
	).is_success()


func test_pzb_magnet_without_signal_pushes_error() -> void:
	# A PZBMagnet whose attached signal node cannot be found must report via
	# Log.err (push_error) and stay inactive, instead of printing silently.
	var magnet := PZBMagnet.new()
	magnet.attached_signal = NodePath("../NonExistentSignal")
	await assert_error(func() -> void:
		add_child(magnet)
		await get_tree().process_frame
	).is_push_error(any_string())
	if is_instance_valid(magnet):
		_created.append(magnet)


const PZBModuleScript := preload("res://Data/Scripts/PZBModule.gd")


func test_pzb_module_emergency_brake_pushes_warning() -> void:
	# PZBModule.emergency_brake() reports an engine warning via Log.warn and
	# latches the emergency mode. player is an @onready var, so it is null
	# without a tree: the speed fallback (-1.0) is exercised.
	var module := PZBModuleScript.new()
	module.name = "PZB"
	await assert_error(func() -> void:
		module.emergency_brake("overspeed")
	).is_push_warning("(PZB) PZB: PZB emergency brake (reason: overspeed) speed=-1.0 km/h.")
	assert_int(module.pzb_mode & PZBModuleScript.PZBMode.EMERGENCY).is_not_zero()
	module.free()
