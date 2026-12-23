class_name ExportTrack

static func export_editor_track(track_name: String, export_path: String) -> String:
	var editor_directory = jSaveManager.get_setting("editor_directory_path", "user://editor/")
	var mod_path = editor_directory.path_join(track_name)
	export_path = export_path.path_join(track_name)

	var directory := DirAccess.open("user://")
	if directory == null:
		return "Could not open user:// directory!"
	directory.make_dir_recursive(export_path)
	directory.change_dir(export_path)

	var packer = PCKPacker.new()
	var ok = packer.pck_start(export_path.path_join(track_name) + ".pck")
	if ok != OK:
		Log.err("Error creating %s!" % export_path.path_join(track_name) + ".pck", null)
		return "Error creating %s!" % export_path.path_join(track_name) + ".pck"

	var files = get_files_in_directory(mod_path)
	var errors = ""
	for file in files:
		ok = packer.add_file(file.replace(editor_directory, "res://Mods/"), file)
		if ok != OK:
			Log.err("Could not add file %s to pck!" % file, null)
			errors += "\nCould not add file %s to pck!" % file

	ok = packer.flush(true)
	if ok != OK:
		Log.err("Could not flush pck!", null)
		return "Could not flush pck!"
	ok = directory.copy(mod_path.path_join("content.tres"), export_path.path_join("content.tres"))
	if ok != OK:
		Log.err("Unable to copy content.tres to mod folder!", "ExportTrack")
	return "Track exported to the addons folder." + errors


static func get_files_in_directory(path: String) -> Array:
	var files = []
	var dir = DirAccess.open(path)
	if dir == null:
		return []

	for file_name in dir.get_files():
		files.append(path.path_join(file_name))
	for dir_name in dir.get_directories():
		files.append_array(get_files_in_directory(path.path_join(dir_name)))
	return files
	return files
