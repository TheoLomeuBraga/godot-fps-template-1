extends Node
class_name Stats

var enemy_hit_particle : PackedScene = preload("res://particles/hit_particle/hit_particle.tscn")
var no_damage_hit_particle : PackedScene = preload("res://particles/hit_particle/no_damage_hit_particle.tscn")
var player_hit_particle : PackedScene = preload("res://particles/hit_particle/player_hit_particle.tscn")


signal healed(int)
signal damaged()
signal overkill(int)
signal dead()

@export var use_damage_vfx : bool = true
var vfx : ApplyDamageVfx

@export var faction : GlobalEnums.Faction = GlobalEnums.Faction.ENEMY

@export var max_health : int = 100
@export var health : int = 100

@export var multplyer_areas : Dictionary[CollisionShape3D,float]
@export var damage_type_multplyer : Dictionary[GlobalEnums.DamageTypes,float]

@export var knock_back_multiplier : float = 1.0



@export var full_heal_on_ready : bool = false

@export_category("syncronization")
var sync_data : Dictionary
@export var sync_stats : bool = true


#last damage data
var last_damage_amount : int
var last_damage_origen : Vector3
var last_damage_type : GlobalEnums.DamageTypes
var last_damage_area : CollisionShape3D

func _ready() -> void:
	
	await get_tree().process_frame
	
	if use_damage_vfx:
		vfx = ApplyDamageVfx.new()
		get_parent().add_child(vfx)
	
	if sync_stats:
		
		sync_data["health"] = health
		
		if not PersistenceManager.has(self):
			PersistenceManager.register(self,sync_data)
		else:
			sync_data = PersistenceManager.get_ref(self)
		
		if full_heal_on_ready:
			health = max_health
		else:
			health = sync_data["health"]
		
		if  health <= 0:
			get_parent().queue_free()
	
	

func calculate_damage(damage:int,damage_type:GlobalEnums.DamageTypes=GlobalEnums.DamageTypes.NORMAL,area:CollisionShape3D=null) -> int:
	
	var ret : int = damage
	
	if multplyer_areas.has(area):
		ret = int(float(ret) * multplyer_areas[area])
	
	if damage_type_multplyer.has(damage_type):
		ret = int(float(ret) * damage_type_multplyer[damage_type])
	
	
	return ret

static func get_stats_from_node(node : Node) -> Stats:
	
	if not node:
		return null
	
	for n : Node in node.get_children():
		if n is Stats:
			return n
	
	return null

func damage(amount:int,origen : Vector3,damage_type:GlobalEnums.DamageTypes=GlobalEnums.DamageTypes.NORMAL,area:CollisionShape3D=null) -> void:
	var damage_mult : int = calculate_damage(100,damage_type,area)
	var _damage : int = calculate_damage(amount,damage_type,area)
	
	if _damage <= 0:
		return
	
	last_damage_amount = amount
	last_damage_origen = origen
	last_damage_type = damage_type
	last_damage_area = area
	
	if (health - _damage) <= 0:
		
		
		overkill.emit(abs(health - _damage))
		dead.emit()
		
		
		health = 0
		
		if sync_stats:
			sync_data["health"] = 0
		
		return
	
	health -= _damage
	health = max(0,health)
	
	if sync_stats:
		sync_data["health"] = health
	
	if use_damage_vfx:
		
		var damage_color:Color = Color.RED
		if damage_mult < 99:
			damage_color = Color(0.2,0.2,0.2,1.0)
		else:
			damage_color = Color.RED
		
		vfx.play_hit_fx(damage_color)
	
	damaged.emit()

func instakill() -> void:
	
	health = 0
	if sync_stats:
		sync_data["health"] = 0
	
	dead.emit()

func calculate_damage_multplyer(damage_type:GlobalEnums.DamageTypes=GlobalEnums.DamageTypes.NORMAL,area:CollisionShape3D=null) -> float:
	var ret : float = 1.0
	
	if multplyer_areas.has(area):
		ret *= multplyer_areas[area]
	
	if damage_type_multplyer.has(damage_type):
		ret *= damage_type_multplyer[damage_type]
	
	
	return ret

func heal(amount:int) -> void:
	
	if amount <= 0:
		return
	
	health += amount
	health = min(max_health,health)
	healed.emit(amount)

func is_alive() -> bool:
	return health > 0
