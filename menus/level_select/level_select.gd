extends Control

signal close()

func focus() -> void:
	$Panel/ColorRect3/ScrollContainer/HBoxContainer/LevelTumbnail.get_child(0).grab_focus()



func _ready() -> void:
	
	for c : ScrollContainer in $Panel/ColorRect3.get_children():
		c.visible=false
	$Panel/ColorRect3.get_child(0).visible = true
	
	$back.pressed.connect(func():visible=false)
	$back.pressed.connect(close.emit)
	
	

func _process(delta: float) -> void:
	
	if not visible:
		return
	
	if Input.is_action_just_pressed("ui_cancel"):
		visible=false
		close.emit()
