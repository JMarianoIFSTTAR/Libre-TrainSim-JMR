class_name ChunkLoaderInteractive
extends Node

# This class will become obsolete with Godot 4.0
# https://github.com/godotengine/godot/pull/36640

const MAX_LOAD_TIME_STEP = 1.0  # control for how long we block main thread
const chunk_prefab := preload("res://Data/Modules/chunk_prefab.tscn")

var _loaded_chunks := []  # Array[String]
var _chunks_to_load := []  # Array[String] ; Queue

var chunk_manager = null

var _loader: String
var _currently_loading_chunk: String

var _dir: DirAccess


func load_chunks(new_chunks: Array):
	for chunk in new_chunks:
		# load the chunk only if it is not yet loaded
		if (not chunk in _loaded_chunks) \
			and (not chunk in _chunks_to_load) \
			and chunk != _currently_loading_chunk:
			_chunks_to_load.push_back(chunk)

	if not _chunks_to_load.is_empty():
		set_process(true)


func unload_chunks(old_chunks: Array):
	for rail in chunk_manager.world.get_node("Rails").get_children():
		var chunk_pos = chunk_manager.position_to_chunk(rail.global_transform.origin)
		var chunk_name = chunk_manager.chunk_to_string(chunk_pos)
		if chunk_pos in old_chunks:
			rail.unload_visible_instance()

	for chunk_name in old_chunks:
		var chunk = chunk_manager.world.get_node("Chunks").get_node_or_null(chunk_name)
		if is_instance_valid(chunk):
			if Root.Editor:
				chunk.free() # necessary for saving
			else:
				chunk.queue_free()
		_loaded_chunks.erase(chunk_name)
		_chunks_to_load.erase(chunk_name)


func _ready() -> void:
	_dir = DirAccess.open("res://")
	if _dir == null:
		Log.err("Cannot open resource directory.", self)
		return


func _process(delta: float) -> void:
	if _chunks_to_load.is_empty():
		set_process(false)
		return

	if _loader == "" and not _chunks_to_load.is_empty():
		_currently_loading_chunk = _chunks_to_load.pop_front()
		var file = _get_chunk_file_path(_currently_loading_chunk)
		if _dir.file_exists(file):
			_loader = file
			ResourceLoader.load_threaded_request(_loader)
		else:
			_spawn_empty_chunk()
			_currently_loading_chunk = ""
			return

	assert(_loader != "")

	var status = ResourceLoader.load_threaded_get_status(_loader)
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		_spawn_chunk_from_res(ResourceLoader.load_threaded_get(_loader))
		_loader = ""
		_currently_loading_chunk = ""
	elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		Log.err("Cannot load chunk %s" % _currently_loading_chunk, self)
		_loader = ""
		chunk_manager._send_message("Chunk could not be loaded, please check your logs!")


func _spawn_chunk_from_res(resource):
	if not resource is PackedScene:
		Log.warn("What? Your chunk is not a packed scene! %s" % _currently_loading_chunk, self)
		return

	var chunk = resource.instantiate()
	chunk.generate_grass = chunk_manager.world.current_world_config.generate_grass

	_add_chunk_to_scene_tree(chunk)

	return chunk


func _spawn_empty_chunk():
	var chunk = chunk_prefab.instantiate()
	chunk.name = _currently_loading_chunk
	chunk.chunk_position = chunk_manager.string_to_chunk(_currently_loading_chunk)
	chunk.generate_grass = chunk_manager.world.current_world_config.generate_grass

	_add_chunk_to_scene_tree(chunk)

	return chunk


func _add_chunk_to_scene_tree(chunk):
	# This should never happen! If it does, we're hiding a bug.
	if chunk_manager.world.get_node("Chunks").has_node(NodePath(chunk.name)):
		Log.warn("Chunk already loaded: %s" % chunk.name, self)
		_loaded_chunks.push_back(chunk.name)
		chunk.free()
		return

	chunk_manager.world.get_node("Chunks").add_child(chunk)
	chunk.owner = chunk_manager.world
	chunk._on_world_origin_shifted(chunk_manager.world_origin)
	chunk.update()

	if chunk_manager.rails_by_chunk.has(chunk.name):
		for rail in chunk_manager.rails_by_chunk[chunk.name]:
			rail._update()

	_loaded_chunks.push_back(_currently_loading_chunk)


func _get_chunk_file_path(chunk: String):
	var chunk_path := ""
	if Root.Editor:
		chunk_path = chunk_manager.editor.current_track_path.path_join("chunks")
	else:
		chunk_path = Root.current_track.get_base_dir().path_join("chunks")
	var chunk_file = chunk_path.path_join(chunk) + ".tscn"

	if Root.Editor:
		var temp_file = chunk_path.path_join(chunk) + "_temp.tscn"
		if _dir.file_exists(temp_file):
			chunk_file = temp_file

	return chunk_file


func _force_load_chunk_immediately(chunk_name):
	assert(Root.Editor)

	var file = _get_chunk_file_path(chunk_name)
	var chunk = null
	_currently_loading_chunk = chunk_name
	if _dir.file_exists(file):
		var resource = load(file)
		chunk = _spawn_chunk_from_res(resource)
	else:
		chunk = _spawn_empty_chunk()
	return chunk

