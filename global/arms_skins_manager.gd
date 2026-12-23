extends Node

signal arm_skin_changed(String)

var current_arm_skin : String = "res://player/model/arms/template/test_arms/test_arms.tscn" :
	set(value):
		current_arm_skin = value
		arm_skin_changed.emit(value)
