@tool 
extends EditorScenePostImport

func _post_import(scene:Node):
	iterate(scene)
	return scene

func light_ajust(node:Node) -> void:
	if node is Light3D:
		var l : Light3D = node
		l.light_energy = min(16.0,l.light_energy)
		l.layers = 1 ^ (1<<1)

func add_area_visualizer(parent:Node,size:Vector3,color:Color) -> MeshInstance3D:
	var ret : MeshInstance3D = MeshInstance3D.new()
	parent.add_child(ret,true)
	ret.owner = parent.owner
	
	var mesh : BoxMesh = BoxMesh.new()
	mesh.surface_set_material(0,load("res://levels/fps_template_level_resources/debug/material/debug_area.tres"))
	mesh.size = size
	ret.mesh = mesh
	ret.set_instance_shader_parameter("albedo",color)
	
	var HOS : HideOnStart = HideOnStart.new()
	HOS.name = "HideOnStart"
	ret.add_child(HOS,true)
	HOS.owner = parent.owner
	return ret

func add_collision_shape_3D(parent:Node,size:Vector3) -> CollisionShape3D:
	var ret : CollisionShape3D = CollisionShape3D.new()
	parent.add_child(ret,true)
	ret.owner = parent.owner
	
	var box : BoxShape3D = BoxShape3D.new()
	box.size = size
	ret.shape = box
	return ret

func load_asset(base_node:Node,path:String) -> Node:
	var ret : Node = load(path).instantiate()
	base_node.get_parent().add_child(ret,true)
	ret.owner = base_node.owner
	ret.position = base_node.position
	ret.rotation = base_node.rotation
	return ret

func iterate(node:Node):
	if node != null:
		
		light_ajust(node)
		
		if node.has_meta("extras") and node.get_meta("extras").has("type"):
			match node.get_meta("extras")["type"]:
				"player_start":
					
					var player : Player = load_asset(node,"res://player/player.tscn")
					player.rotation.y += PI
					player.position.y += 1
					
					node.queue_free()
					return
				
				"test_dummy":
					var dummy : Node3D = load_asset(node,"res://enemys/test_dumy/test_dumy.tscn")
					dummy.rotation.y += PI
					dummy.position.y += 1
					
					node.queue_free()
					return
				"checkpoint":
					var point : CheckPointTriger = CheckPointTriger.new()
					node.get_parent().add_child(point,true)
					point.owner = node.owner
					point.position = node.position
					point.rotation = node.rotation
					
					add_collision_shape_3D(point,node.scale*2)
					
					add_area_visualizer(point,node.scale*2,Color.YELLOW)
					
					node.queue_free()
					return
				
				"scene_changer":
					
					var triger : ChangeSceneTriger = ChangeSceneTriger.new()
					triger.next_scene = node.get_meta("extras")["destination"]
					node.get_parent().add_child(triger,true)
					triger.owner = node.owner
					triger.position = node.position
					triger.rotation = node.rotation
					
					add_collision_shape_3D(triger,node.scale*2)
					add_area_visualizer(triger,node.scale*2,Color.BLACK)
					
					node.queue_free()
					return
				
				"end_mission_camera":
					
					var camera : EndMissionCamera = EndMissionCamera.new()
					camera.mission_name = node.get_meta("extras")["mission_name"]
					node.get_parent().add_child(camera,true)
					camera.owner = node.owner
					camera.position = node.position
					camera.rotation = node.rotation
					
					node.queue_free()
					return
		
		for child in node.get_children():
			iterate(child)
