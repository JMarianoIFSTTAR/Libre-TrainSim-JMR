extends SceneTree

var physics_frames := 0
var root_autoload: Node
var content_loader: Node


func _physics_process(_delta: float) -> bool:
	if not root_autoload:
		root_autoload = root.get_node_or_null("/root/Root")
		content_loader = root.get_node_or_null("/root/ContentLoader")
		if root_autoload == null:
			print("PROBE FAIL: /root/Root autoload missing")
			quit(1)
			return false
		root_autoload.current_track = "res://Worlds/Tutorials/Tutorials.tscn"
		root_autoload.current_scenario = "res://Worlds/Tutorials/scenarios/Free Driving.tres"
		root_autoload.selected_route = "Player Route"
		root_autoload.selected_time = 43200
		root_autoload.selected_train = "res://Trains/JFR1/JFR1_Red.tscn"
		root_autoload.Editor = false
		root_autoload.scenario_editor = false
		var world_scene: PackedScene = load(root_autoload.current_track)
		if world_scene == null:
			print("PROBE FAIL: cannot load world scene")
			quit(1)
			return false
		var world = world_scene.instantiate()
		root.add_child(world)
		print("PROBE INFO world added to tree")
	physics_frames += 1
	if physics_frames == 30:
		var world = root_autoload.world
		if world == null:
			print("PROBE FAIL: Root.world is null")
		else:
			var p = world.get_node_or_null("Players/Player")
			if p == null:
				print("PROBE FAIL: Players/Player not found")
			else:
				var grp: bool = p.is_in_group("Player")
				var spd: float = p.speed if "speed" in p else -999.0
				print("PROBE OK players/player found, in_Player_group=%s speed=%.4f m/s" % [grp, spd])
	if physics_frames >= 900:
		print("PROBE INFO survived %d physics frames" % physics_frames)
		quit(0)
	return false
