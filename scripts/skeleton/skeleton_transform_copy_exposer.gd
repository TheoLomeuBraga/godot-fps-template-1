@tool
extends Node3D
class_name SkeletonCopyExposer


@export var skeleton_copy : SkeletonCopy
@export var target : Skeleton3D : 
	set(value):
		target = value
		if skeleton_copy:
			skeleton_copy.target = value

func _ready() -> void:
	target = target
