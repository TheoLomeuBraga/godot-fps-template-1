extends RayCast3D
class_name RayCastProjectile

@export var damage : int = 10
@export var damage_type : GlobalEnums.DamageTypes = GlobalEnums.DamageTypes.NORMAL
@export var is_explosion : bool = false

@export var faction : GlobalEnums.Faction = GlobalEnums.Faction.NONE
@export var speed : float = 3.0
@export var max_distance : float = 10.0

@export var penetrations : int = 0

@export var hit_fx_scene : PackedScene = load("res://particles/hit_particle/hit_particle.tscn")
@export var hit_low_damage_fx_scene : PackedScene = load("res://particles/hit_particle/no_damage_hit_particle.tscn")
@export var hit_wall_fx_scene : PackedScene = load("res://vfx/particles/generic_bullet_hole.tscn")

func get_stats(obj:Object) -> Stats:
	var n : Node = obj
	for c:Node in n.get_children():
		if c is Stats:
			return c
	return null

func _ready() -> void:
	target_position = Vector3(.0,.0,1.0) * max_distance

func _hit_wall() -> void:
	queue_free()

func _hit_target(stats:Stats,col_shape:CollisionShape3D) -> void:
	if stats.faction != faction:
		stats.damage(damage,global_position,damage_type,col_shape)
		stats.last_damage_origen = global_position

func _physics_process(delta: float) -> void:
	
	
	if not get_collider() is Node:
		queue_free()
		return
	
	var target : CollisionObject3D = get_collider()
	var stats : Stats = get_stats(target)
	if stats:
		
		var shape_id : int = get_collider_shape()
		var owner_id : int = target.shape_find_owner(shape_id)
		var col_shape : CollisionShape3D = target.shape_owner_get_owner(owner_id)
		
		_hit_target(stats,col_shape)
		
		var fx : PackedScene
		var damage_mult : float = stats.calculate_damage_multplyer(damage_type,col_shape)
		if damage_mult > .9:
			fx = hit_fx_scene
		else:
			fx = hit_low_damage_fx_scene
		
		if not target is Player and fx:
			var fx_particle : Node3D = fx.instantiate()
			get_parent().add_child(fx_particle)
			fx_particle.global_position = get_collision_point() + (get_collision_normal()*.05)
			fx_particle.look_at(fx_particle.global_position - get_collision_normal())
		
		
		if penetrations > 0:
			penetrations-=1
			add_exception(target)
		else:
			queue_free()
			return
			
	else:
		if not target is Player and hit_wall_fx_scene:
			var fx_particle : Node3D = hit_wall_fx_scene.instantiate()
			get_parent().add_child(fx_particle)
			fx_particle.global_position = get_collision_point() + (get_collision_normal()*.05)
			fx_particle.look_at(fx_particle.global_position - get_collision_normal())
		_hit_wall()
		return
	
	if not get_collider():
		queue_free()
