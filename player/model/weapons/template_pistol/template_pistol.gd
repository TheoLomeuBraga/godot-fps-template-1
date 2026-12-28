extends Weapon

@onready var animation_player : AnimationPlayer = $AnimationPlayer

@onready var muzle_particle : GPUParticles3D = $arms/Skeleton3D/Bone/Marker3D/GPUParticles3D
@onready var muzle_audio : AudioStreamPlayer = $arms/Skeleton3D/Bone/Marker3D/AudioStreamPlayer

func play_idle(name:String) -> void:
	animation_player.play("idle")

func on_visibility_change(on:bool) -> void:
	if not on:
		return
	animation_player.play("get_gun")
	animation_player.animation_finished.connect(play_idle)


func _ready() -> void:
	on_visibility_change(visible)
	visibility_changed.connect(on_visibility_change)


var cool_down : float = .0
var shot_pressed_recently : float = .0

func _physics_process(delta: float) -> void:
	
	if not visible:
		return
	
	if Input.is_action_just_pressed("shot"):
		shot_pressed_recently = .1
	
	if shot_pressed_recently > .0 and cool_down < 0:
		animation_player.play("shot",-1,3.0)
		muzle_audio.play()
		muzle_particle.emitting = true
		cool_down = .2
	
	cool_down -= delta
	shot_pressed_recently -= delta
