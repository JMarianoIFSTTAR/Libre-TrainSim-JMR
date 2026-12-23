extends PassengerPathNode
@export var side := DoorSide.UNASSIGNED

func _init() -> void:
	type = Type.DOOR
