extends PathFollow3D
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

var lenght : float = 0
func _ready() -> void:
	
	
	
	await get_tree().process_frame
	reparent(look_for_node(get_parent(),target))
	
	lenght = get_parent().curve.get_baked_length()

func triger() -> void:
	pass

@export var speed : float = 1



func _physics_process(delta: float) -> void:
	#progress += delta*speed
	progress = move_toward(progress,lenght,delta*speed)
