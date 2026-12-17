extends Node3D
class_name PlayerMovement

@onready var body : CharacterBody3D = $".."

var state : Callable = air_state

var jump_recently : float = 0.0
var floor_recently : float = 0.0

@export_group("geral")
@export var camera : Camera3D

@export var forgiveness_time : float = 0.2

@export_group("jump")

signal on_jump()

@export var jump_power : float = 8.0
@export var jump_foward_impulse : float = 2.0

func try_jump(input_dir:Vector3=Vector3.ZERO) -> void:
	if jump_recently > 0.0 and floor_recently > 0.0:
		body.velocity += input_dir * jump_foward_impulse
		body.velocity.y = jump_power
		
		floor_recently = 0.0
		jump_recently = 0.0
		
		on_jump.emit()

@export_group("grapple state")

@export var grapple_length : float = 2.0
@export var grapple_range : float = 20.0
@export var grapple_stffness : float = 10.0
@export var grapple_damping : float = 1.0
@export var grapple_raycast : RayCast3D
@export var grapple_hope : Node3D
var grapple_place : Vector3

@export_group("noclip speed")

@export var noclip_speed:float = 10.0

var block_camera_rotetion : bool = false

func launch_grapple() -> void:
	if grapple_raycast.is_colliding() and grapple_raycast.get_collision_point().distance_to(body.global_position) < grapple_range:
		grapple_place = grapple_raycast.get_collision_point()
		state = grapple_state
		grapple_hope.visible = true
		
		body.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING

func grapple_state(delta : float) -> void:
	
	body.velocity.y -= gravity * delta
	
	var t_dir : Vector3 = body.global_position.direction_to(grapple_place)
	var t_dis : float = body.global_position.distance_to(grapple_place)
	
	var displacement : float = t_dis - grapple_length
	
	var force : Vector3 = Vector3.ZERO
	
	if displacement > 0.0:
		var sf_magnetude : float = grapple_stffness * displacement
		var sf : Vector3 = t_dir * sf_magnetude
		
		var vel_dot : float = body.velocity.dot(t_dir)
		var danping : Vector3 = -grapple_damping * vel_dot * t_dir
		
		force = sf + danping
	
	
	grapple_hope.global_position = camera.global_position
	grapple_hope.global_position  += (camera.global_basis.x * -0.2)
	grapple_hope.global_position  += (camera.global_basis.y * -0.2)
	grapple_hope.look_at(grapple_place)
	grapple_hope.scale.z = grapple_hope.global_position.distance_to(grapple_place)
	
	body.velocity += force * delta
	
	if not Input.is_action_pressed("interact"):
		state = air_state
		grapple_hope.visible = false
		body.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED

@export_group("air state")

@export var gravity : float = 12.0

@export var air_friction : float = 5.0

func air_state(delta : float) -> void:
	
	body.velocity.y -= gravity * delta
	
	var input_dir : Vector3 = body.basis * Vector3(Input.get_axis("left","right"),0.0,Input.get_axis("foward","back")).normalized()
	var vec_speed : Vector3 = input_dir * speed
	var velocity : Vector3 = body.velocity.move_toward(vec_speed,delta * air_friction)
	
	body.velocity.x = velocity.x
	body.velocity.z = velocity.z
	
	if body.is_on_floor():
		state = floor_state
	
	try_jump(input_dir)

@export_group("floor state")

@export var speed : float = 5.0
@export var floor_friction : float = 100.0


func floor_state(delta : float) -> void:
	
	var input_dir : Vector3 = body.basis * Vector3(Input.get_axis("left","right"),0.0,Input.get_axis("foward","back")).normalized()
	var vec_speed : Vector3 = input_dir * speed
	
	body.velocity = body.velocity.move_toward(vec_speed,delta * floor_friction)
	
	if not body.is_on_floor():
		state = air_state
	
	try_jump(input_dir)
	
@export_group("camera")

@export var mouse_sensitivity : float = 0.01
@export var joystick_sensitivity : float = 6.0

@export var sensitivity_multplyer : float = 1.0

func _input(event: InputEvent) -> void:
	
	if block_camera_rotetion:
		return
	
	if event is InputEventMouseMotion:
		var mm : InputEventMouseMotion = event
		body.rotation.y -= mouse_sensitivity * sensitivity_multplyer * mm.screen_relative.x
		camera.rotation.x -= mouse_sensitivity * sensitivity_multplyer * mm.screen_relative.y

func camera_process(delta : float) -> void:
	
	if block_camera_rotetion:
		return
	
	body.rotation.y += delta * Input.get_axis("look_right","look_left") * joystick_sensitivity * sensitivity_multplyer
	camera.rotation.x += delta * Input.get_axis("look_down","look_up") * joystick_sensitivity * sensitivity_multplyer
	
	camera.rotation_degrees.x = clamp(camera.rotation_degrees.x,-90,90)



func _ready() -> void:
	if grapple_raycast:
		grapple_raycast.add_exception(body)
	
	on_jump.connect($jump.play)
	

@export_group("rigdbody_collision")
@export var rigdbody_collision_power : float = 5.0

func process_rigdbody_collision(delta:float)->void:
	for i in body.get_slide_collision_count():
		var collision : KinematicCollision3D = body.get_slide_collision(i)
		var collider : Node3D = collision.get_collider()
		
		if collider is RigidBody3D:
			collider.apply_central_impulse(-collision.get_normal() * rigdbody_collision_power)

func death_state(delta : float) -> void:
	camera.position.y = -0.2
	camera.rotation.z= PI/2.0
	block_camera_rotetion = true
	
	if body.is_on_floor():
		body.velocity = body.velocity.move_toward(Vector3.ZERO,delta*50)
	else:
		body.velocity.y -= gravity * delta

func die() -> void:
	state = death_state

func noclip_state(delta : float) -> void:
	body.velocity = Vector3.ZERO
	var input_dir : Vector3 = camera.global_basis * Vector3(Input.get_axis("left","right"),0.0,Input.get_axis("foward","back")).normalized()
	var vec_speed : Vector3 = input_dir * noclip_speed
	
	body.global_position = body.global_position + (vec_speed*delta)
	
	
	

func toogle_noclip() -> void:
	if state == noclip_state:
		state = air_state
		$"../CollisionShape3D".disabled = false
	else:
		state = noclip_state
		$"../CollisionShape3D".disabled = true
		

@export var sway_multiplyer : float = 1.0
func sway_camera_process(delta: float) -> void:
	var sway_progress : float = -body.global_basis.x.dot(body.velocity.normalized())
	sway_progress *= sway_multiplyer / 32.0
	camera.rotation.z = move_toward(camera.rotation.z,sway_progress*sway_multiplyer,0.5*delta)


var time_next_step : float = .0
func step_sound_process(delta: float) -> void:
	
	if not body.is_on_floor():
		$steps.volume_linear = .0
		return
	
	var input_dir : Vector3 = body.basis * Vector3(Input.get_axis("left","right"),0.0,Input.get_axis("foward","back"))
	$steps.volume_linear = move_toward($steps.volume_linear,input_dir.length(),delta*5.0) 
	$steps.volume_linear/=4

func _physics_process(delta: float) -> void:
	
	if Input.is_action_just_pressed("jump"):
		jump_recently = forgiveness_time
	
	if body.is_on_floor():
		floor_recently = forgiveness_time
	
	step_sound_process(delta)
	
	camera_process(delta)
	state.call(delta)
	body.move_and_slide()
	process_rigdbody_collision(delta)
	
	sway_camera_process(delta)
	
	
	
	jump_recently -= delta
	floor_recently -= delta
	
	
