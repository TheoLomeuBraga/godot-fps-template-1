extends CanvasLayer

var t : Tween
func _ready() -> void:
	visible = true
	t = create_tween()
	t.tween_interval(.1)
	t.tween_property($ColorRect, "color", Color(.0,.0,.0,.0), .4)
	t.tween_callback(func():visible=false)
	
