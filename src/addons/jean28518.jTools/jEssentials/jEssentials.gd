extends Node


var delayed_call_table := {"delay" : [], "object" : [], "method" : [], "arg_array" : [] }
var _saved_mouse_mode

func call_delayed(delay : float, object : Object, method : String, arg_array : Array = []):
	delayed_call_table.delay.append(delay)
	delayed_call_table.object.append(object)
	delayed_call_table.method.append(method)
	delayed_call_table.arg_array.append(arg_array)


func remove_all_pending_delayed_calls():
	delayed_call_table = {"delay" : [], "object" : [], "method" : [], "arg_array" : [] }


func copy_folder_recursively(from : String, to : String):
	DirAccess.make_dir_recursive_absolute(to)
	if not DirAccess.dir_exists_absolute(from):
		return
	if not from.ends_with("/"):
		from += "/"
	if not to.ends_with("/"):
		to += "/"
	_copy_folder_recursively_helper(from, to)


func create_directory(path : String):
	DirAccess.make_dir_recursive_absolute(path)


func copy_file(from : String, to : String):
	DirAccess.copy_absolute(from, to)

# Could be also used for moving files
func rename_file(from: String, to : String):
	DirAccess.rename_absolute(from, to)

func remove_folder_recursively(path: String):
	if not DirAccess.dir_exists_absolute(path):
		return
	if not path.ends_with("/"):
		path += "/"
	var dir = DirAccess.open(path)
	if dir == null: return
	for entry in dir.get_files():
		DirAccess.remove_absolute(path + entry)
	for entry in dir.get_directories():
		remove_folder_recursively(path + entry + "/")
	DirAccess.remove_absolute(path)


func remove_duplicates(array : Array):
	var return_value = []
	for item in array:
		if not return_value.has(item):
			return_value.append(item)
	return return_value


func show_message(message : String, title : String = ""):
	var message_box = AcceptDialog.new()
	message_box.dialog_text = message
	message_box.window_title = title
	get_tree().current_scene.add_child(message_box)
	message_box.anchor_left = 0.4
	message_box.anchor_right = 0.5
	message_box.anchor_top = 0.5
	message_box.anchor_bottom = 0.5
	message_box.process_mode = Node.PROCESS_MODE_ALWAYS
	_saved_mouse_mode = Input.get_mouse_mode()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	message_box.connect("confirmed", Callable(self, "_on_message_box_okay_pressed"))
	message_box.show()


func does_path_exist(path : String):
	return DirAccess.dir_exists_absolute(path) or FileAccess.file_exists(path)


## Internal Functions ##########################################################


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta):
	if get_tree().paused:
		return
	_handle_delayed_calls(delta)


func _handle_delayed_calls(delta):
	var i = 0
	while(i < delayed_call_table.delay.size()): ## We need here a while loop, because want to keep track of the (changing) table size.
		delayed_call_table.delay[i] -= delta
		if delayed_call_table.delay[i] <= 0:
			var object = delayed_call_table.object[i]
			if is_instance_valid(object):
				object.callv(delayed_call_table.method[i], delayed_call_table.arg_array[i])
			delayed_call_table.delay.remove_at(i)
			delayed_call_table.object.remove_at(i)
			delayed_call_table.method.remove_at(i)
			delayed_call_table.arg_array.remove_at(i)
			i -= 1 ## Because we remove here an entry
		i += 1


func _copy_folder_recursively_helper(from, to):
	DirAccess.make_dir_recursive_absolute(to)
	var dir = DirAccess.open(from)
	if dir == null: return
	for file in dir.get_files():
		print(from + file + "     " + to + file)
		DirAccess.copy_absolute(from + file, to + file)
	for sub in dir.get_directories():
		print(from + sub + "/" + "     " + to + sub + "/")
		_copy_folder_recursively_helper(from + sub + "/", to + sub + "/")


func _on_message_box_okay_pressed():
	Input.set_mouse_mode(_saved_mouse_mode)
