extends Area3D
class_name ChangeSceneTriger

@export_file("*.tscn") var next_scene : String

func on_body_entered(n:Node3D) -> void:
	
	if not n is Player:
		return
	
	PersistenceManager.clean()
	
	SaveManager.game_data["current_level"] = next_scene
	SaveManager.save_game()
	
	if EndMissionCamera.current_end_camera:
		EndMissionScreen.end()
		await EndMissionScreen.ended
	
	SceneManager.load_map(next_scene)
	
	
	

func _ready() -> void:
	
	body_entered.connect(on_body_entered)
