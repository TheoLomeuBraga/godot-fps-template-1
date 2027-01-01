extends Node
class_name GoToCenter

@export var speed : float = 1.0

func _process(delta: float) -> void:
	
	if get_parent().position == Vector3.ZERO:
		return
	
	get_parent().position = get_parent().position.move_toward(Vector3.ZERO,delta*speed)
	
	if get_parent().position == Vector3.ZERO:
		queue_free()
