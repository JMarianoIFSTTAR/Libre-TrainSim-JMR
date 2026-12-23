extends SceneTree

## Headless migration checker for CI: compiles every .gd of the project with
## the Godot 4 parser and reports scripts that fail, mirroring the local
## validation of the 3.x -> 4.x port (T4/T19/T20 in TODO.md).
##
## Run from the project root with the project opened against src/:
##   godot --headless --path src --script .github/ci/scan.gd
##
## res:// is then src/, so the scan covers exactly what ships. The scan is
## deferred to _initialize(): Main::start() registers the autoload named
## globals (GDScriptLanguage::add_global_constant) only after the main loop is
## created, so compiling from _init() would report "Identifier not found" for
## every autoload name.

var _ok := 0
var _failed: Array[String] = []

func _initialize() -> void:
	_collect("res://")
	_failed.sort()
	print("MIGRATION_CHECK total=", _ok + _failed.size(), " ok=", _ok, " failed=", _failed.size())
	for p in _failed:
		print("FAILED ", p)
	quit(0 if _failed.is_empty() else 1)

func _collect(path: String) -> void:
	var d := DirAccess.open(path)
	if d == null:
		return
	for entry in d.get_files():
		if entry.ends_with(".gd"):
			_check(path.path_join(entry))
	for entry in d.get_directories():
		if entry == ".godot" or entry == ".import" or entry == ".editor":
			continue
		_collect(path.path_join(entry))

func _check(path: String) -> void:
	print("SCANNING ", path.trim_prefix("res://"))
	var gds := GDScript.new()
	gds.source_code = FileAccess.get_file_as_string(path)
	gds.resource_path = path
	if gds.reload() == OK:
		_ok += 1
	else:
		_failed.append(path)
