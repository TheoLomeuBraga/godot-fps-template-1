extends Node3D
class_name ArmSikinSpawner

@export var skeleton : Skeleton3D

var arms : SkeletonCopyExposer

func arm_change(arm_path:String) -> void:
	if arms:
		arms.queue_free()
	arms = load(arm_path).instantiate()
	add_child(arms)
	if skeleton:
		arms.target = skeleton

func _ready() -> void:
	ArmsSkinsManager.arm_skin_changed.connect(arm_change)
	arm_change(ArmsSkinsManager.current_arm_skin)
