extends ShapeCast3D
class_name ShapecastProjectile

@export var damage : int = 1
@export var damage_type : GlobalEnums.DamageTypes = GlobalEnums.DamageTypes.NORMAL
@export var is_explosion : bool = false

@export var faction : GlobalEnums.Faction = GlobalEnums.Faction.NONE
@export var speed : float = 3.0
@export var max_distance : float = 10.0

@export var penetrations : int = 0

func _ready() -> void:
	target_position = Vector3.ZERO

func get_stats(obj:Object) -> Stats:
	var n : Node = obj
	for c:Node in n.get_children():
		if c is Stats:
			return c
	return null

func _physics_process(delta: float) -> void:
	global_position += global_basis.z * speed * delta
	
	for i : int in range(0,get_collision_count()):
		
		if not get_collider(i) is Node:
			return
		
		var stats : Stats = get_stats(get_collider(i))
		if stats:
			var target : CollisionObject3D = get_collider(i)
			var shape_id : int = get_collider_shape(i)
			var owner_id : int = target.shape_find_owner(shape_id)
			var col_shape : CollisionShape3D = target.shape_owner_get_owner(owner_id)
			
			stats.damage(damage,damage_type,col_shape,is_explosion)
			
			if penetrations > 0:
				penetrations-=1
				add_exception(get_collider(i))
			else:
				queue_free()
				return
			
		else:
			print(get_collider(i).get_parent().name)
			queue_free()
			return
	
	max_distance -= speed * delta
	if max_distance <= 0:
		queue_free()
