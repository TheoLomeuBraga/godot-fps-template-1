extends Control

func new_game() -> void:
	
	SaveManager.save_name = SaveManager.get_avaliable_save_name()
	PersistenceManager.clean()
	SaveManager.clean()
	
	get_tree().paused = false
	
	SceneManager.load_map(SceneManager.first_level)
	

func open_settings() -> void:
	$Label.visible = false
	$VBoxContainer.visible = false
	
	$ColorRect.visible = true
	$ColorRect/SettingsMenu.focus()

func on_close_settings() -> void:
	$Label.visible = true
	$VBoxContainer.visible = true
	
	$ColorRect.visible = false
	$VBoxContainer/play.grab_focus()

var save_list : Array[String]

func load_game() -> void:
	$ColorRect2.visible = true
	
	$ColorRect2/SaveManagerMenu.reprocess_saves()
	
	await $ColorRect2/SaveManagerMenu.on_close
	
	$ColorRect2.visible = false
	
	save_list = SaveManager.get_save_list()
	if save_list.size() > 0:
		$VBoxContainer/play.grab_focus()
	else:
		$VBoxContainer/play.disabled = true
		$VBoxContainer/load_game.disabled = true
		$VBoxContainer/new_game.grab_focus()


'''
func open_level_select() -> void:
	$LevelSelect.visible = true
	$LevelSelect.focus()
'''

func _ready() -> void:
	
	save_list = SaveManager.get_save_list()
	
	$VBoxContainer/play.pressed.connect(load_game)
	
	
	if save_list.size() > 0:
		$VBoxContainer/play.grab_focus()
	else:
		$VBoxContainer/play.disabled = true
		$VBoxContainer/load_game.disabled = true
		$VBoxContainer/new_game.grab_focus()
	
	$VBoxContainer/new_game.pressed.connect(new_game)
	
	#$VBoxContainer/load_game.pressed.connect(load_game)
	
	$VBoxContainer/settings.pressed.connect(open_settings)
	$ColorRect/SettingsMenu.on_close.connect(on_close_settings)
	
	$VBoxContainer/quit_game.pressed.connect(get_tree().quit)
	
	$VBoxContainer/credits.pressed.connect($Creditis.focus)
	$Creditis.close.connect($VBoxContainer/play.grab_focus)
	
