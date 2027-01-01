extends Weapon

@onready var animation_player : AnimationPlayer = $AnimationPlayer

@onready var muzle : Node3D = $arms/Skeleton3D/Bone/Marker3D
@onready var muzle_particle : GPUParticles3D = $arms/Skeleton3D/Bone/Marker3D/GPUParticles3D
@onready var muzle_audio : AudioStreamPlayer = $arms/Skeleton3D/Bone/Marker3D/AudioStreamPlayer

@onready var max_ammon : int = 50
var ammon : int = 50

@export var bullet_model_scene : PackedScene = load("res://player/model/weapons/template_smg/projectile_model.tscn")

func play_idle(name:String) -> void:
	animation_player.play("idle")

func _store_gun() -> void:
	
	animation_player.play("put_gun_down")
	
	await animation_player.animation_finished
	
	on_hands = false
	gun_stored.emit()

func _unstore_gun() -> void:
	super()
	animation_player.play("get_gun")
	animation_player.animation_finished.connect(play_idle)


@export var reload_time : float = 1.0
@export var reload_progress : float = .0
func reload() -> void:
	muzle_particle.emitting = false
	reload_progress = reload_time
	animation_player.play("reload")

var cool_down : float = .0

var rng : RandomNumberGenerator = RandomNumberGenerator.new()
func get_rand() -> float:
	return rng.randf_range(-.5,.5)

func shot() -> void:
	
	if ammon:
		
		
		muzle_audio.play()
		cool_down = .1
		
		var ray : ShapeCastProjectile = ShapeCastProjectile.new()
		ray.shape = SphereShape3D.new()
		ray.shape.radius = .1
		ray.add_exception(Player.player)
		Player.player.get_parent().add_child(ray)
		ray.global_position = Player.player.camera.global_position
		ray.look_at(Player.player.camera.global_position+Player.player.camera.global_basis.z)
		ray.damage = 10
		ray.speed = 20.0
		ray.margin = 0.2
		ray.faction = GlobalEnums.Faction.FRIENDLY
		ray.max_distance = 20
		ray.rotation_degrees += Vector3(get_rand()*10,get_rand()*10,get_rand()*5)
		
		var effect : Node3D = bullet_model_scene.instantiate()
		ray.add_child(effect)
		effect.global_position = muzle.global_position
		
		ammon -= 1
		
	
	if not ammon:
		reload()

func _hand_state(delta: float) -> void:
	
	if not visible:
		return
	
	$ammon_count.text = str(ammon)
	
	
	if reload_progress <= .0:
		if Input.is_action_pressed("shot") and cool_down < 0:
			muzle_particle.emitting = true
			animation_player.play("shot",-1,3.0)
			shot()
		
		if Input.is_action_just_released("shot"):
			muzle_particle.emitting = false
			animation_player.play("idle")
			
		
		if Input.is_action_just_pressed("reload",.2) and ammon < max_ammon:
			
			reload()
		
	else:
		reload_progress -= delta
		if reload_progress <= .0:
			ammon = max_ammon
	
	cool_down -= delta

func _process(delta: float) -> void:
	visible = on_hands
	$cross.visible = on_hands
	$ammon_count.visible = on_hands
	super(delta)
	
