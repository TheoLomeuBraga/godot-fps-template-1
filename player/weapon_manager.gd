extends TextureRect
class_name  WeaponManager

@export_flags_3d_render var render_layer : int = 1 << 1

func set_render_layer(node:Node) -> void:
	if node is GeometryInstance3D:
		var gi : GeometryInstance3D = node
		gi.layers = render_layer
	if node is Camera3D:
		var c : Camera3D = node
		c.cull_mask = render_layer
	
	for c : Node in node.get_children():
		set_render_layer(c)

func on_settings_change(name:String,value:Variant) -> void:
	if name == "video_screen_size":
		var res_s : PackedStringArray = SettingsManager.screen_size_options[value].split("x")
		var res : Vector2i = Vector2i(int(res_s[0]),int(res_s[1]))
		$SubViewport.size = res

func _ready() -> void:
	
	on_settings_change("video_screen_size",SettingsManager.settings["video_screen_size"])
	SettingsManager.on_setting_change.connect(on_settings_change)
	
	set_render_layer(self)
	for c : Node in $SubViewport.get_children():
		if c is Weapon:
			c._unstore_gun()
