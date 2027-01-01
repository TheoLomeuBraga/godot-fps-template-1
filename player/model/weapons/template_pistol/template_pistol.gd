extends Weapon

@onready var animation_player : AnimationPlayer = $AnimationPlayer

@onready var muzle_particle : GPUParticles3D = $arms/Skeleton3D/Bone/Marker3D/GPUParticles3D
@onready var muzle_audio : AudioStreamPlayer = $arms/Skeleton3D/Bone/Marker3D/AudioStreamPlayer

@onready var max_ammon : int = 10
var ammon : int = 10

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
	reload_progress = reload_time
	animation_player.play("reload")

var cool_down : float = .0
var shot_pressed_recently : float = .0

func shot() -> void:
	
	if ammon:
		
		animation_player.play("shot",-1,3.0)
		muzle_audio.play()
		muzle_particle.emitting = true
		cool_down = .2
		
		var ray : RayCastProjectile = RayCastProjectile.new()
		ray.add_exception(Player.player)
		Player.player.get_parent().add_child(ray)
		ray.global_position = Player.player.camera.global_position
		ray.look_at(Player.player.camera.global_position+Player.player.camera.global_basis.z)
		ray.damage = 10
		ray.faction = GlobalEnums.Faction.FRIENDLY
		ray.max_distance = 20
		
		ammon -= 1
		
	
	if not ammon:
		reload()

func _hand_state(delta: float) -> void:
	
	if not visible:
		return
	
	$ammon_count.text = str(ammon)
	
	if Input.is_action_just_pressed("shot"):
		shot_pressed_recently = .1
	
	if reload_progress <= .0:
		if shot_pressed_recently > .0 and cool_down < 0:
			shot()
		
		if Input.is_action_just_pressed("reload",.2) and ammon < max_ammon:
			reload()
		
	else:
		reload_progress -= delta
		if reload_progress <= .0:
			ammon = max_ammon
	
	cool_down -= delta
	shot_pressed_recently -= delta

func _process(delta: float) -> void:
	visible = on_hands
	$cross.visible = on_hands
	$ammon_count.visible = on_hands
	super(delta)
	
