extends Node
class_name HideOnStart

func _ready() -> void:
	var parent : Node = get_parent()
	if parent is Node3D:
		parent.visible = false
