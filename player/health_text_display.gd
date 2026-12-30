extends Label

@onready var stats : Stats = $"../../Stats"

func _process(delta: float) -> void:
	text = str(stats.health)
