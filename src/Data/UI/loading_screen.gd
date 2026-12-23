extends Control


const MAX_LOAD_TIME_STEP = 1.0


@export var descriptions = []


var loader: String
var resources := []
var scenes := []
var instance_thread := Thread.new()
var thread_done := false
var thread_done_mutex := Mutex.new()
var is_instancing := false
var editor_world_path := ""
var game_start_context := -1

func _ready() -> void:
	assert(descriptions.size() > 0)
	hide()
	set_process(false)


func load_main_menu():
	loader = "res://Data/UI/main_menu.tscn"
	ResourceLoader.load_threaded_request(loader)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = self
	set_process(true)
	jAudioManager.clear_all_sounds()
	jEssentials.remove_all_pending_delayed_calls()
	$ProgressBar/Bar.max_value = 100
	$ProgressBar/Bar.value = 0
	$ProgressBar/Description.lines_skipped = 0
	$Screenshot.texture = load("res://screenshot.png") as Texture
	show()


func load_world(world: String, bg_img: Texture, start_context: int) -> void:
	loader = world
	ResourceLoader.load_threaded_request(loader)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = self
	set_process(true)
	$ProgressBar/Bar.max_value = 100
	$ProgressBar/Bar.value = 0
	$ProgressBar/Description.text = descriptions[0]
	$Screenshot.texture = bg_img
	game_start_context = start_context
	show()


func load_editor(world_path: String, bg_img: Texture) -> void:
	loader = "res://Editor/Editor.tscn"
	ResourceLoader.load_threaded_request(loader)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = self
	set_process(true)
	$ProgressBar/Bar.max_value = 100
	$ProgressBar/Bar.value = 0
	$ProgressBar/Description.text = descriptions[0]
	$Screenshot.texture = bg_img
	editor_world_path = world_path
	show()


func _process(_delta: float) -> void:
	if is_instancing:
		thread_done_mutex.lock()
		if thread_done:
			instance_thread.wait_to_finish()
			_clean_up_and_switch()
		thread_done_mutex.unlock()
		return

	var progress := []
	var status = ResourceLoader.load_threaded_get_status(loader, progress)
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		update_progress_bar()
		resources.push_back(ResourceLoader.load_threaded_get(loader))
		loader = ""
		if instance_thread.start(Callable(self, "_instanciate_scenes")) != OK:
			Log.warn("Can't create instanciation thread. Loading in main thread", self)
			_instanciate_scenes()
			_clean_up_and_switch()
			return
		is_instancing = true
		return
	elif status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		update_progress_bar()
	elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		Log.err("An error occured during loading! (%s)" % loader, self);
		loader = ""
		var _unused = OS.shell_open(ProjectSettings.globalize_path("user://logs/"))
		_unused = get_tree().change_scene_to_file("res://Data/UI/main_menu.tscn")


func _clean_up_and_switch() -> void:
	_add_to_tree()
	set_process(false)
	_clear()
	hide()
	editor_world_path = ""
	game_start_context = -1


func _instanciate_scenes(_args = null) -> void:
	for resource in resources:
		if resource is PackedScene:
			scenes.push_back(resource.instantiate())
	thread_done_mutex.lock()
	thread_done = true
	thread_done_mutex.unlock()


func _add_to_tree() -> void:
	for i in range(1, scenes.size()):
		scenes[0].add_child(scenes[i])
	if editor_world_path != "":
		scenes[0].current_track_path = editor_world_path
	get_tree().root.add_child(scenes[0])
	get_tree().current_scene = scenes[0]
	if game_start_context != -1:
		var world = scenes[0]
		var gsc := game_start_context
		# Skip one frame so that world.player is initialized
		await get_tree().process_frame
		world.player.game_start_context = gsc


func _clear() -> void:
	for scene in scenes:
		# We would leak memory. Ensure the scenes are in the tree
		assert(scene.get_parent() != null)
	scenes.clear()
	resources.clear()
	thread_done = false
	is_instancing = false


func update_progress_bar() -> void:
	var progress := []
	var status = ResourceLoader.load_threaded_get_status(loader, progress)
	var stage = progress[0] if not progress.is_empty() else 0.0
	$ProgressBar/Bar.value = stage * $ProgressBar/Bar.max_value
	$ProgressBar/Description.text = descriptions[\
			int(round(stage * (descriptions.size() - 1)))]
