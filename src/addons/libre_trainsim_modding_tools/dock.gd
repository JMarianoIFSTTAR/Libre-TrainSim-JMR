@tool
extends VBoxContainer

var base: Control
var dir_select_dialog: FileDialog

var IMPORTED_RESOURCE_TYPES := ["Texture2D", "Mesh"]

func _on_new_mod_pressed() -> void:
	var popup = preload("new_mod_popup.tscn").instantiate()
	popup.base_control = base
	base.add_child(popup)
	popup.popup_centered()


func _on_LinkButton_pressed() -> void:
	OS.shell_open("https://www.libretrainsim.org/contribute")


func _on_open_addons_dir_pressed() -> void:
	OS.shell_open(ProjectSettings.globalize_path("user://addons"))


func _on_export_mod_pressed() -> void:
	dir_select_dialog = FileDialog.new()
	dir_select_dialog.resizable = true
	dir_select_dialog.window_title = "Select Mod to Export"
	dir_select_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	dir_select_dialog.access = FileDialog.ACCESS_RESOURCES
	dir_select_dialog.current_dir = "res://Mods"
	Validate.ok(dir_select_dialog.connect("dir_selected", Callable(self, "_on_export_dir_selected")))
	base.add_child(dir_select_dialog)
	dir_select_dialog.popup_centered_ratio()


func _on_export_dir_selected(dir: String) -> void:
	dir_select_dialog.queue_free()

	var mod_name = dir.get_file()
	var mod_path = "user://addons/".path_join(mod_name)

	DirAccess.make_dir_recursive_absolute(mod_path)

	var packer = PCKPacker.new()
	var err = packer.pck_start(mod_path.path_join(mod_name) + ".pck")
	if err != OK:
		Log.err("Error creating %s! (Reason: %s)" % [mod_path.path_join(mod_name) + ".pck", err], self)
		return

	var import_files_to_pack = []

	var files = get_files_in_directory("res://Mods/".path_join(mod_name))
	for file in files:
		if file.ends_with(".import"):
			import_files_to_pack.append_array(_get_imported_paths(file))

		err = packer.add_file(file, file)
		if err != OK:
			Log.err("Could not add file %s to pck! (Reason: %s)" % [file, err], self)

	for file in import_files_to_pack:
		err = packer.add_file(file, file)
		if err != OK:
			Log.err("Could not add file %s to pck! (Reason: %s)" % [file, err], self)

	err = packer.flush(true)
	if err != OK:
		Log.err("Could not flush pck! (Reason: %s)" % err, self)

	err = DirAccess.copy_absolute(dir.path_join("content.tres"), mod_path.path_join("content.tres"))
	if err != OK:
		Log.err("Unable to copy content.tres to mod folder! (Reason: %s)" % err, self)

	var done_popup = AcceptDialog.new()
	done_popup.window_title = "Success!"
	done_popup.dialog_text = "Mod successfully exported to %s" % ProjectSettings.globalize_path(mod_path)
	base.add_child(done_popup)
	done_popup.popup_centered()


func _get_imported_paths(file):
	var cfg = ConfigFile.new()
	if cfg.load(file) != OK:
		Log.err("cannot open .import file", self)
	var type = cfg.get_value("remap", "type", "")

	if type in IMPORTED_RESOURCE_TYPES:
		return cfg.get_value("deps", "dest_files", [])
	return []


func get_files_in_directory(path: String) -> Array:
	var files = []
	var dir = DirAccess.open(path)
	if dir == null:
		return files
	for file_name in dir.get_files():
		files.append(path.path_join(file_name))
	for sub_dir in dir.get_directories():
		files.append_array(get_files_in_directory(path.path_join(sub_dir)))
	return files
