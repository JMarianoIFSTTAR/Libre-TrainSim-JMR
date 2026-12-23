class_name PassengerPathNode
extends Node3D

@export var connections: Array = []  # array of node paths
var connection_nodes := []  # array of nodes

enum Type {
	PATH_NODE = 0,
	DOOR = 1,
	SEAT = 2,
}
var type: int = Type.PATH_NODE

func _ready():
	var mesh_instance: Node = get_node_or_null("MeshInstance3D")
	if mesh_instance != null:
		mesh_instance.queue_free()
	for connection in connections:
		var conn = get_node(connection)
		if conn == null:
			Log.warn("Connection has wrong NodePath!", self)
			continue
		connection_nodes.append(conn)
		if conn.type != Type.PATH_NODE:
			conn.connection_nodes.append(self)
