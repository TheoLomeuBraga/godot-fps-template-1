extends Control

func continue_() -> void:
	
	if SaveManager.game_data.has("persistence_data"):
		PersistenceManager.state = SaveManager.game_data["persistence_data"].duplicate()
		PersistenceManager.state_backup = SaveManager.game_data["persistence_data"].duplicate()
	
	SceneManager.load_map(SaveManager.game_data["current_level"])

func open_level_select() -> void:
	$LevelSelect.visible = true
	$LevelSelect.focus()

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

func _ready() -> void:
	
	$VBoxContainer/continue.grab_focus()
	
	$VBoxContainer/continue.pressed.connect(continue_)
	
	$VBoxContainer/level_select.pressed.connect(open_level_select)
	
	$VBoxContainer/settings.pressed.connect(open_settings)
	$ColorRect/SettingsMenu.on_close.connect(on_close_settings)
	
	$VBoxContainer/main_menu.pressed.connect(SceneManager.go_to_main_menu)
	$VBoxContainer/quit_game.pressed.connect(get_tree().quit)
	
	
