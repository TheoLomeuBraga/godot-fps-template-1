extends Node3D

@onready var projectile_model : Node3D = $MeshInstance3D3
@onready var muzle : Node3D = $Marker3D


@export var damage : int = 10
@export var damage_type : GlobalEnums.DamageTypes = GlobalEnums.DamageTypes.NORMAL
@export var faction : GlobalEnums.Faction = GlobalEnums.Faction.NONE
@export var speed : float = 1.0
@export var max_distance : float = 10.0
@export var penetrations : int = 10

func _ready() -> void:
	projectile_model.get_parent().remove_child(projectile_model)
	projectile_model.visible = true



func shot() -> void:
	
	if speed > .0:
		var projectile : ShapeCastProjectile = ShapeCastProjectile.new()
		get_parent().add_child(projectile)
		projectile.damage = damage
		projectile.damage_type = damage_type
		projectile.faction = faction
		projectile.speed = speed
		projectile.max_distance = max_distance
		projectile.penetrations = penetrations
		projectile.add_exception($StaticBody3D)
		
		projectile.add_child(projectile_model.duplicate())
		projectile.global_transform = muzle.global_transform
		projectile.shape = SphereShape3D.new()
		projectile.shape.radius = .25
	else:
		var projectile : RayCastProjectile = RayCastProjectile.new()
		get_parent().add_child(projectile)
		projectile.damage = damage
		projectile.damage_type = damage_type
		projectile.faction = faction
		projectile.speed = speed
		projectile.max_distance = max_distance
		projectile.penetrations = penetrations
		projectile.add_exception($StaticBody3D)
		
		projectile.add_child(projectile_model.duplicate())
		projectile.global_transform = muzle.global_transform
	
	
	

var time : float = 1.0

func _physics_process(delta: float) -> void:
	time -= delta
	if time <= delta:
		time = 1.0
		shot()
