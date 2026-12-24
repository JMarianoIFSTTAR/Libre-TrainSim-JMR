class_name Log
extends Object


## Central logging facade.
##
## Severities:
## - info()    : normal, timestamped, always printed.
## - verbose() : detailed trace, printed only while the project setting
##               "game/debug/log_verbose" is enabled (default: true, in debug
##               and release builds alike).
## - err()/warn(): pushed through push_error()/push_warning() only. This is the
##               single output channel for errors/warnings: the engine prints
##               them once (ERROR:/WARNING: + backtrace), the editor's
##               debugger surfaces them, and gdUnit4's assert_error() can
##               assert that a code path pushed them.
##
## Context: an explicit context (usually `self`, or a node name) is printed as
## the log origin. When it is omitted, the caller script's file name is
## recovered from the call stack, so no trace line is anonymous ("(null)").
##
## History note: err()/warn() used to print a timestamped line AND a custom
## stack trace on top of push_error()/push_warning(), so a single error became
## 8-10 console lines with the message twice. The timestamped format is kept
## for info()/verbose(); the engine console stamps error/warning output.


static func info(message, context = null) -> void:
	print("[%s][INFO](%s) %s" % [get_time_string(), _resolve_context(context), message])


static func verbose(message, context = null) -> void:
	if not verbose_enabled():
		return
	print("[%s][VERBOSE](%s) %s" % [get_time_string(), _resolve_context(context), message])


static func err(message, context) -> void:
	push_error("(%s) %s" % [_resolve_context(context), message])


static func warn(message, context) -> void:
	push_warning("(%s) %s" % [_resolve_context(context), message])


## Resolves the origin label of a log line. An explicit context is used as
## given: nodes print as their name, other objects via str(). When omitted,
## the caller script's file name is read from the call stack (frame 0 = this
## resolver, frame 1 = the Log level function, frame 2 = the actual caller).
## In release exports the stack may be unavailable: the label then degrades
## to "unknown" instead of "null", so no line is ever anonymous.
static func _resolve_context(context) -> String:
	if context != null:
		if context is Node:
			return str(context.name)
		return str(context)
	var stack := get_stack()
	if stack.size() > 2:
		var source: String = str(stack[2].get("source", ""))
		if source != "":
			return source.get_file()
	return "unknown"


static func get_time_string() -> String:
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	return "%s-%02d-%02d %02d:%02d:%02d" % [dt["year"], dt["month"], dt["day"], \
			dt["hour"], dt["minute"], dt["second"]]


static func verbose_enabled() -> bool:
	return bool(ProjectSettings.get_setting("game/debug/log_verbose", true))
