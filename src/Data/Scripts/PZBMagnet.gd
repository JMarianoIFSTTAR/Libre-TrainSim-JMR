class_name PZBMagnet
extends RailLogic


func _get_type() -> String:
	return RailLogicTypes.PZB_MAGNET


enum Hz {
	Hz500 = 500,
	Hz1000 = 1000,
	Hz2000 = 2000
}
@export var hz: int


@export var attached_signal: NodePath : set = set_attached_signal
var attached_signal_node: Node3D
func set_attached_signal(val: NodePath) -> void:
	attached_signal = val
	# get_node_or_null: during scene deserialization the target is not yet
	# in the tree, the real resolution happens in _ready()
	attached_signal_node = get_node_or_null(val)


var is_active: bool = false


func _ready() -> void:
	if attached_signal_node == null:
		attached_signal_node = get_node_or_null(attached_signal)
		#print(name, ": Attached to: ", attached_signal_node.name)
		if attached_signal_node == null:
			Log.err("%s: Cannot find attached signal node (%s)! PZB magnet stays inactive." % [name, attached_signal], self)
			#queue_free()
			return

	Validate.ok(attached_signal_node.connect("signal_changed", Callable(self, "update_active")))

	set_to_rail()
	update_active(attached_signal_node)


func update_active(_signal_instance: Node3D) -> void:
	#print(name, ": Updating is_active!")
	# handle combined magnets (yes, they exist, at Ks signals)
	if attached_signal_node.signal_type == attached_signal_node.SignalType.COMBINED:
		if attached_signal_node.status == SignalStatus.RED:
			hz = 2000
		else:
			hz = 1000

	# handle activation
	if hz == 500 or hz == 2000:
		is_active = (attached_signal_node.status == SignalStatus.RED)
	elif hz == 1000:
		is_active = (attached_signal_node.status == SignalStatus.ORANGE) or (attached_signal_node.warn_speed > 0 and attached_signal_node.warn_speed < Math.kmh_to_speed(80))
		# TODO: special case: warn_speed 80 or 90 still need Ack, but limit to different speeds
		# warn speeds 100 and above are NOT checked and don't require PZB Ack
