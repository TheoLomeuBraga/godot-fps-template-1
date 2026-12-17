extends Control
class_name PlayerWeponLayer

@onready var stats : Stats = $"../Stats"

@onready var health_display : RichTextLabel = $health_display
@onready var ammon_display : RichTextLabel = $ammon_display

func _process(delta: float) -> void:
	
	
	
	
	health_display.text = "[img height=1em]res://icons/consumables/green_cros.png[/img] "
	health_display.text += "[color=green]"
	
	if stats.health <= 25.0:
		health_display.text += "[color=red]"
	elif stats.health <= 50.0:
		health_display.text += "[color=yellow]"
	
	health_display.text += str(stats.health)
	health_display.text += "[/color]"
