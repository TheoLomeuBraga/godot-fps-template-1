extends SubViewportContainer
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

func on_setting_change(name:String,value:Variant) -> void:
	if name == "3D_scale":
		if value == 0:
			$SubViewport.scaling_3d_scale = (400.0 / float($SubViewport.size.y) ) *.5
		else:
			$SubViewport.scaling_3d_scale = (float(DisplayServer.screen_get_size().y) / float($SubViewport.size.y)) * (value * .25 * .5)
		

func _ready() -> void:
	on_setting_change("3D_scale",SettingsManager.settings["3D_scale"])
	SettingsManager.on_setting_change.connect(on_setting_change)
	
	set_render_layer(self)
	for c : Node in $SubViewport/weapon_holder.get_children():
		if c is Weapon:
			c._unstore_gun()
			break
