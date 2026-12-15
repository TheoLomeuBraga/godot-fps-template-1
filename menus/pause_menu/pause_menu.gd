extends Control
class_name PauseMenu

var pausable : bool = true

var change_mouse : bool = true
func _input(event: InputEvent) -> void:
	
	if not change_mouse:
		return
	change_mouse = false
	
	if visible:
		Input.mouse_mode = Input.MouseMode.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MouseMode.MOUSE_MODE_CAPTURED

func focus() -> void:
	await get_tree().process_frame
	$Panel/VBoxContainer/continue.grab_focus()

func pause_unpause() -> void:
	
	if not pausable:
		return
	
	change_mouse = true
	visible = not visible
	get_tree().paused = not get_tree().paused
	if not get_tree().paused:
		$SettingsMenu.on_close.emit()
		$SettingsMenu.change_type(SettingsMenu.SettingsTypes.MENU)
	else:
		focus()

func load_chekpoint() -> void:
	get_tree().paused = false
	
	if SaveManager.game_data.has("persistence_data"):
		PersistenceManager.state = SaveManager.game_data["persistence_data"].duplicate()
		PersistenceManager.state_backup = SaveManager.game_data["persistence_data"].duplicate()
	
	SceneManager.reload()
	PersistenceManager.load_state()




func _ready() -> void:
	visible = false
	
	$Panel/VBoxContainer/continue.pressed.connect(pause_unpause)
	$Panel/VBoxContainer/settings.pressed.connect(func():$SettingsMenu.visible=true)
	$Panel/VBoxContainer/load_chekpoint.pressed.connect(load_chekpoint)
	$Panel/VBoxContainer/settings.pressed.connect($SettingsMenu.focus)
	
	$Panel/VBoxContainer/load_save.pressed.connect(func():$SaveManagerMenu.visible=true)
	$Panel/VBoxContainer/load_save.pressed.connect($SaveManagerMenu.reprocess_saves)
	$SaveManagerMenu.on_close.connect(func():$SaveManagerMenu.visible=false)
	$SaveManagerMenu.on_close.connect(focus)
	
	$Panel/VBoxContainer/main_menu.pressed.connect(SceneManager.go_to_main_menu)
	
	$SettingsMenu.on_close.connect(func():$SettingsMenu.visible=false)
	$SettingsMenu.on_close.connect(focus)
	
	
	
	
	$Panel/VBoxContainer/quit_game.pressed.connect(get_tree().quit)
	
	$"../Stats".dead.connect(func():pausable=false)




func _process(delta: float) -> void:
	$Panel.visible = not ($SettingsMenu.visible or $SaveManagerMenu.visible)
	
	if not get_tree().paused and Input.is_action_just_pressed("pause"):
		pause_unpause()
		return
	elif $Panel.visible and get_tree().paused and Input.is_action_just_pressed("ui_cancel"):
		pause_unpause()
		return
	
