class_name RoutePointWayPoint
extends RoutePoint

@export var rail_name := "" : set = _set_rail_name
func get_description() -> String:
	return "Waypoint: " + rail_name


@warning_ignore("native_method_override")
func duplicate(deep: bool = true):	
	var copy = super.duplicate() if deep else get_script().new()

	copy.rail_name = rail_name

	return copy


func _set_rail_name(new_name: String) -> void:
	rail_name = new_name
	emit_route_change()
