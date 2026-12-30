extends Node3D
class_name Weapon

signal gun_stored()

var on_hands : bool = false

func _store_gun() -> void:
	on_hands = false
	visible = on_hands
	gun_stored.emit()

signal gun_unstored()

func _unstore_gun() -> void:
	on_hands = true
	visible = on_hands
	gun_unstored.emit()

func _backpack_state(delta:float) -> void:
	pass

func _hand_state(delta:float) -> void:
	pass

func _process(delta: float) -> void:
	
	if not Player.player.stats.health > 0:
		on_hands = false
		return
	
	if on_hands:
		_hand_state(delta)
	else:
		_backpack_state(delta)
