extends Node
class_name GlobalEnums

enum InputDeviceTypes {
	KEYBOARD_MOUSE = 0,
	CONTROLLER = 1
	}

enum AmmonType {
	NONE = 0,
	PISTOL = 1,
	RIFLE = 2,
	SHOTGUN = 3
	,ENERGY = 4
	,EXPLOSIVE = 5
	}

const weapons_icons : Dictionary[GlobalEnums.AmmonType,String] = {
	GlobalEnums.AmmonType.NONE: "res://icons/consumables/none.png",
	GlobalEnums.AmmonType.PISTOL: "res://icons/consumables/bullet.png",
	GlobalEnums.AmmonType.RIFLE: "res://icons/consumables/rifle.png",
	GlobalEnums.AmmonType.SHOTGUN: "res://icons/consumables/shell.png",
	GlobalEnums.AmmonType.ENERGY: "res://icons/consumables/energy.png",
	GlobalEnums.AmmonType.EXPLOSIVE: "res://icons/consumables/explosive.png",
}

enum Faction {
	FRIENDLY = 0,
	ENEMY = 1,
	NONE = 2
	}
enum DamageTypes {
	NORMAL = 0
	}
enum KeyCards {
	RED = 0,
	YELLOW = 1,
	BLUE = 2
	}
