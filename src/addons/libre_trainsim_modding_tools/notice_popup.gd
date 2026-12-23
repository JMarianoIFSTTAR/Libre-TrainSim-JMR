@tool
extends AcceptDialog


func _on_Control_confirmed() -> void:
	get_tree().quit()


func _on_Control_visibility_changed() -> void:
	if not visible:
		queue_free()

