extends Weapon

@onready var animation_player : AnimationPlayer = $AnimationPlayer

@onready var muzle_particle : GPUParticles3D = $arms/Skeleton3D/Bone/Marker3D/GPUParticles3D
@onready var muzle_audio : AudioStreamPlayer = $arms/Skeleton3D/Bone/Marker3D/AudioStreamPlayer

func play_idle(name:String) -> void:
	animation_player.play("idle")

func _unstore_gun() -> void:
	super()
	animation_player.play("get_gun")
	animation_player.animation_finished.connect(play_idle)

var cool_down : float = .0
var shot_pressed_recently : float = .0

func shot() -> void:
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

func _hand_state(delta: float) -> void:
	
	if not visible:
		return
	
	if Input.is_action_just_pressed("shot"):
		shot_pressed_recently = .1
	
	if shot_pressed_recently > .0 and cool_down < 0:
		shot()
		
	
	cool_down -= delta
	shot_pressed_recently -= delta

func _process(delta: float) -> void:
	visible = on_hands
	super(delta)
	
