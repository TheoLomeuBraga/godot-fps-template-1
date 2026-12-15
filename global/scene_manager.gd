extends Node

const first_level : String = "res://levels/test_room/test_room.tscn"

var scenes_visited_history : Array[String]
const scene_history_file_path : String = "user://scenes_visited_history/scenes_visited_history.data"

func load_visited_scene_history() -> void:
	DirAccess.make_dir_absolute("user://scenes_visited_history")
	if FileAccess.file_exists(scene_history_file_path+"0"):
		var cfg_file : FileAccess = FileAccess.open(scene_history_file_path+"0", FileAccess.READ)
		scenes_visited_history = cfg_file.get_var(true)
	elif FileAccess.file_exists(scene_history_file_path+"1"):
		var cfg_file : FileAccess = FileAccess.open(scene_history_file_path+"1", FileAccess.READ)
		scenes_visited_history = cfg_file.get_var(true)

func register_visited_scene(value:String) -> void:
	
	if not scenes_visited_history.has(value) and value != "":
		scenes_visited_history.push_back(value)
		var cfg_file : FileAccess = FileAccess.open(scene_history_file_path+"0", FileAccess.WRITE)
		cfg_file.store_var(scenes_visited_history,true)
		cfg_file = FileAccess.open(scene_history_file_path+"1", FileAccess.WRITE)
		cfg_file.store_var(scenes_visited_history,true)
		

@export var load_image : Texture

var loaded_map : Node
var load_progress : float = 0.0
var loading : bool = false
signal loaded()

func load_map(map_name:String) -> void:
	
	register_visited_scene(map_name)
	
	register_visited_scene(ResourceUID.id_to_text(ResourceLoader.get_resource_uid(map_name)))
	
	$Control/TextureRect.texture = load_image
	
	if loading:
		return
	loading = true
	$Control.visible = true
	
	if loaded_map != null:
		loaded_map.queue_free()
	
	ResourceLoader.load_threaded_request(map_name)
	
	await get_tree().process_frame
	
	while true:
		await get_tree().process_frame
		var progress : Array[float] = []
		var status : ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(map_name,progress)
		load_progress = progress[0]
		
		if status == ResourceLoader.ThreadLoadStatus.THREAD_LOAD_LOADED:
			
			loaded_map = ResourceLoader.load_threaded_get(map_name).instantiate()
			add_child(loaded_map)
			loading = false
			loaded.emit()
			$Control.visible = false
			
			break
	


const main_scene_file : String = "res://main.tscn"

func go_to_main_menu() -> void:
	get_tree().paused = false
	SceneManager.load_map("res://menus/main_menu/main_menu.tscn")
	PersistenceManager.clean()

func reload()-> void:
	load_map(loaded_map.scene_file_path)

@export_file("*.tscn") var main_scene : String
func _ready() -> void:
	load_visited_scene_history()
	
	
	var sc : ShaderCompiler = load("res://shader_compiler/shader_compiler.tscn").instantiate()
	add_child(sc)
	await sc.fineshed
	
	
	if get_tree().current_scene.scene_file_path != main_scene_file:
		main_scene = get_tree().current_scene.scene_file_path
		get_tree().change_scene_to_file(main_scene_file)
	
	load_map(main_scene)
	
	
