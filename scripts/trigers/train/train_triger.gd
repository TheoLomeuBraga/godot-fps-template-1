extends Node3D
class_name TrainTriger

func look_for_node(parent:Node,name:String) -> Node:
	
	if not parent:
		return null
	
	if parent.name == name:
		return parent
	
	for c : Node in parent.get_children():
		var ret : Node = look_for_node(c,name)
		if ret:
			return ret
	
	return null

@export var target : String



@export var speed : float = 1

enum MovementMode {LINEAR,CIRCULAR,PING_PONG}
@export var moded : MovementMode = MovementMode.LINEAR

var target_progress : float = .0
@export var on : bool = true

var lenght : float = 0

var path_target:PathFollow3D
var path_node : Path3D
func _ready() -> void:
	
	
	await get_tree().process_frame
	
	path_target = PathFollow3D.new()
	path_node = look_for_node(get_parent(),target)
	path_node.add_child(path_target)
	
	
	lenght = path_node.curve.get_baked_length()
	target_progress = 0

func switch_target() -> void:
	if target_progress > 0:
		target_progress = 0
	else:
		target_progress = lenght

func triger() -> void:
	
	#print("A")
	
	if moded == MovementMode.LINEAR:
		switch_target()
	else:
		on = not on



func _physics_process(delta: float) -> void:
	
	if not path_target:
		return
	
	if not on:
		return
	
	match moded:
		MovementMode.LINEAR:
			path_target.progress = move_toward(path_target.progress,target_progress,delta*speed)
		MovementMode.CIRCULAR:
			path_target.progress += delta*speed
		MovementMode.PING_PONG:
			path_target.progress = move_toward(path_target.progress,target_progress,delta*speed)
			if path_target.progress == target_progress:
				switch_target()
	
	global_position = path_target.global_position
	
