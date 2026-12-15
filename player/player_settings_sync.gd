extends Node
class_name PlayerSettingsSync

@onready var camera : Camera3D = $"../Camera3D"
@onready var gun_camera : Camera3D = $"../wepon_layer/SubViewportContainer/SubViewport/Camera3D"
@onready var player_movement : PlayerMovement = $"../PlayerMovement"

func on_settings_change(name:String,value:Variant) -> void:
	match name:
		"video_fov":
			camera.fov = value
		"video_gun_fov":
			gun_camera.fov = value
		"keyboard_sensitivity_mouse":
			player_movement.mouse_sensitivity = value / SettingsManager.mouse_sensitivity_correction
		"controller_sensitivity_controller":
			player_movement.joystick_sensitivity = value
		"video_camera_sway":
			player_movement.sway_multiplyer = value

func _ready() -> void:
	
	process_mode = Node.PROCESS_MODE_ALWAYS
	SettingsManager.on_setting_change.connect(on_settings_change)
	
	for key in SettingsManager.settings:
		on_settings_change(key,SettingsManager.settings[key])
