extends RemoteTransform3D
class_name RemotePathNode

@export var remote_path_node : Node3D
func _ready() -> void:
	if remote_path_node:
		remote_path = remote_path_node.get_path()
