@tool 
extends EditorScenePostImport

var tree:Node
func _post_import(scene:Node):
	tree = scene
	iterate(scene)
	return scene

func light_ajust(node:Node) -> void:
	if node is Light3D:
		var l : Light3D = node
		l.light_bake_mode = Light3D.BAKE_STATIC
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

func look_for_node(parent:Node,name:String) -> Node:
	
	if not parent:
		return null
	
	if parent.name == name:
		return parent
	
	for c : Node in parent.get_children():
		var ret : Node = look_for_node(c,name)
		if ret:
			return ret
	
	return null


func get_next_rail(node:Node) -> Node:
	if node.has_meta("extras") and node.get_meta("extras").has("type") and node.get_meta("extras")["type"] == "rail" and node.get_meta("extras").has("next"):
		return look_for_node(tree,node.get_meta("extras")["next"]["name"].replace(".","_"))
	return null

var used_rail_nodes : Array[Node]

func get_rail_chain(node:Node) -> Array[Node]:
	var ret : Array[Node] = []
	
	var current : Node = node
	while true:
		
		ret.push_back(current)
		used_rail_nodes.push_back(current)
		
		var next : Node = get_next_rail(current)
		if next and not used_rail_nodes.has(next):
			current = next
		else:
			break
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
					
					add_collision_shape_3D(point,node.scale)
					add_area_visualizer(point,node.scale,Color.YELLOW)
					
					node.queue_free()
					return
				
				"scene_changer":
					
					var triger : ChangeSceneTriger = ChangeSceneTriger.new()
					triger.next_scene = node.get_meta("extras")["destination"]
					node.get_parent().add_child(triger,true)
					triger.owner = node.owner
					triger.position = node.position
					triger.rotation = node.rotation
					
					add_collision_shape_3D(triger,node.scale)
					add_area_visualizer(triger,node.scale,Color.BLACK)
					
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
				
				"area_triger":
					
					var triger : AreaTriger = AreaTriger.new()
					node.get_parent().add_child(triger,true)
					triger.owner = node.owner
					triger.position = node.position
					triger.rotation = node.rotation
					
					add_collision_shape_3D(triger,node.scale)
					add_area_visualizer(triger,node.scale,Color.AQUA)
					
					
					#node.queue_free()
					node.visible = false
					return
					
					
				"rail":
					
					
					if used_rail_nodes.has(node):
						node.queue_free()
						return
					
					
					
					var path : Path3D = Path3D.new()
					path.name = node.name
					node.get_parent().add_child(path,true)
					node.get_parent().remove_child(node)
					
					path.set_deferred("name",node.name)
					
					path.owner = node.owner
					path.curve = Curve3D.new()
					
					var chain : Array[Node] = get_rail_chain(node)
					
					for n : Node in chain:
						path.curve.add_point(n.position)
					
					if chain[chain.size()-1].get_meta("extras").has("next") and chain[chain.size()-1].get_meta("extras")["next"]["name"].replace(".","_") == chain[0].name:
						path.curve.add_point(chain[0].position)
					
					
					node.queue_free()
					return
					
				"train":
					
					var node_scale : Vector3 = node.scale
					
					var train : TrainTriger = TrainTriger.new()
					train.name = node.name + "_train"
					node.get_parent().add_child(train,true)
					train.owner = node.owner
					train.target = node.get_meta("extras")["next"]["name"].replace(".","_")
					
					train.position = node.position
					train.rotation = node.rotation
					
					train.speed = node.get_meta("extras")["speed"]
					
					node.reparent(train)
					node.mesh = null
					node.scale = node_scale
					
					var body : CharacterBody3D = CharacterBody3D.new()
					train.add_child(body,true)
					body.owner = node.owner
					
					var model : Node3D = look_for_node(tree,node.get_meta("extras")["train_model"]["name"].replace(".","_")) 
					var remote : RemotePathNode = RemotePathNode.new()
					train.add_child(remote,true)
					remote.remote_path_node = model
					remote.update_rotation = false
					remote.update_scale = false
					remote.owner = node.owner
					
					
					add_collision_shape_3D(body,node.scale)
					add_area_visualizer(body,node.scale,Color.WHITE)
					
					node.queue_free()
					return
					
				"audio_source":
					var audio_source : PlaySound3DTriger = PlaySound3DTriger.new()
					audio_source.stream = load(node.get_meta("extras")["audio_file"])
					audio_source.autoplay = node.get_meta("extras")["auto_play"]
					node.get_parent().add_child(audio_source,true)
					audio_source.owner = node.owner
					audio_source.position = node.position
					audio_source.rotation = node.rotation
					
					node.queue_free()
					return
				
				"spawn":
					
					var st : SpawnTriger = SpawnTriger.new()
					st.position = node.position
					st.rotation = node.rotation
					st.owner = node.owner
					st.name = node.name
					node.replace_by(st,true)
					
					
					'''
					print(st.get_meta("extras"))
					var parent : Node = st.get_parent()
					print(parent)
					
					parent.remove_child(st)
					st.name = "SpawnTriger"
					print(st.name)
					parent.add_child(node,true)
					print(st.name)
					'''
					
					
					
					for c : Node in st.get_children():
						print(c.name)
						iterate(c)
					
		
		
		for child in node.get_children():
			iterate(child)
