extends Node3D


var updateTimer: float = 0
func _process(delta: float) -> void:
	if Root.Editor:
		set_process(false)
		return
	updateTimer += delta
	if updateTimer > 0.5:
		updateTimer = 0
		var world: Node = get_parent()
		var corrected: int = 0
		for child in get_children():
			if child.get_children().size() != 0 and child.is_class("MeshInstance3D"):
				for child2 in child.get_children():
					child.remove_child(child2)
					add_child(child2)
					child2.owner = world
					child2.position = child.position + child2.global_transform.origin
					corrected += 1
		# Log once per tick (not per mesh) to avoid flooding the log while running.
		if corrected > 0:
			Log.verbose("Corrected %d MeshInstance Position(s) in Scene Tree..." % corrected)
