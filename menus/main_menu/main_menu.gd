extends Control

func new_game() -> void:
	
	SaveManager.save_name = SaveManager.get_avaliable_save_name()
	PersistenceManager.clean()
	SaveManager.clean()
	
	SaveManager.game_data["current_level"] = "res://levels/test_room/test_room.tscn"
	SceneManager.load_map("res://levels/test_room/test_room.tscn")

func open_settings() -> void:
	$Label.visible = false
	$VBoxContainer.visible = false
	
	$ColorRect.visible = true
	$ColorRect/SettingsMenu.focus()

func on_close_settings() -> void:
	$Label.visible = true
	$VBoxContainer.visible = true
	
	$ColorRect.visible = false
	$VBoxContainer/continue.grab_focus()

var save_list : Array[String]

func continue_game() -> void:
	SaveManager.save_name = save_list[0]
	SaveManager.load_game()
	
	#print(SaveManager.save_name,SaveManager.game_data.has("current_level") , SaveManager.game_data["current_level"] != "",SaveManager.game_data["current_level"])
	
	if SaveManager.game_data.has("current_level") and SaveManager.game_data["current_level"] != "":
		SceneManager.load_map(SaveManager.game_data["current_level"])
	

func load_game() -> void:
	$ColorRect2.visible = true
	
	$ColorRect2/SaveManagerMenu.reprocess_saves()
	
	await $ColorRect2/SaveManagerMenu.on_close
	
	$ColorRect2.visible = false
	
	save_list = SaveManager.get_save_list()
	if save_list.size() > 0:
		$VBoxContainer/continue.grab_focus()
	else:
		$VBoxContainer/continue.disabled = true
		$VBoxContainer/load_game.disabled = true
		$VBoxContainer/new_game.grab_focus()

func open_level_select() -> void:
	$LevelSelect.visible = true
	$LevelSelect.focus()


func _ready() -> void:
	
	save_list = SaveManager.get_save_list()
	
	$VBoxContainer/continue.pressed.connect(continue_game)
	
	if save_list.size() > 0:
		$VBoxContainer/continue.grab_focus()
	else:
		$VBoxContainer/continue.disabled = true
		$VBoxContainer/load_game.disabled = true
		$VBoxContainer/new_game.grab_focus()
	
	$VBoxContainer/new_game.pressed.connect(new_game)
	
	$VBoxContainer/load_game.pressed.connect(load_game)
	
	$VBoxContainer/settings.pressed.connect(open_settings)
	$ColorRect/SettingsMenu.on_close.connect(on_close_settings)
	
	$VBoxContainer/quit_game.pressed.connect(get_tree().quit)
	
	$VBoxContainer/credits.pressed.connect($Creditis.focus)
	$Creditis.close.connect($VBoxContainer/continue.grab_focus)
	
	$VBoxContainer/level_select.pressed.connect(open_level_select)
	$LevelSelect.close.connect($VBoxContainer/continue.grab_focus)
