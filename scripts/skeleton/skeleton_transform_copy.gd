@tool

class_name SkeletonCopy
extends SkeletonModifier3D

@export var target : Skeleton3D

func _process_modification() -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if !skeleton or !target:
		return
	
	for i:int in range(0,skeleton.get_bone_count()):
		var skeleton_bone:String = skeleton.get_bone_name(i)
		
		var traget_bone_id:int = target.find_bone(skeleton_bone)
		if traget_bone_id:
			skeleton.set_bone_pose(i,target.get_bone_pose(traget_bone_id))
