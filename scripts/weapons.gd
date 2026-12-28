extends Node

const ORDER := ["pistol", "smg", "scatter"]

const DATA := {
	"pistol": {
		"name": "Pistol",
		"cooldown": 0.18,
		"speed": 820.0,
		"damage": 1,
		"pellets": 1,
		"spread": 0.0,
		"ammo": -1,
		"lifetime": 1.15,
		"color": Color(1.0, 0.82, 0.28),
	},
	"smg": {
		"name": "SMG",
		"cooldown": 0.07,
		"speed": 880.0,
		"damage": 1,
		"pellets": 1,
		"spread": 0.05,
		"ammo": 140,
		"lifetime": 0.95,
		"color": Color(0.45, 0.92, 1.0),
	},
	"scatter": {
		"name": "Scatter Gun",
		"cooldown": 0.58,
		"speed": 740.0,
		"damage": 1,
		"pellets": 6,
		"spread": 0.30,
		"ammo": 28,
		"lifetime": 0.42,
		"color": Color(1.0, 0.48, 0.22),
	},
}


func get_weapon(weapon_id: String) -> Dictionary:
	return DATA.get(weapon_id, DATA["pistol"])
