extends "res://scripts/depths.gd"

# The basement under the building. Two levels, a grapple gap, and the breaker that opens the server stair.

const BaseMap := preload("res://scripts/basement_map.gd")

const BASE_SPAWNS := [
	["BoilerAmmo", "smg", 24840.0, 2040.0, 60],
	["PlantMedkit", "medkit", 26840.0, 2040.0, 0],
	["VaultArmor", "armor", 24520.0, 2800.0, 4],
	["BreakerAmmo", "scatter", 27480.0, 2800.0, 16],
]

const BASE_GUARDS := [
	["BoilerRifle", "rifleman", 24960.0, 2040.0, 70.0],
	["CableShield", "shield", 25940.0, 2040.0, 40.0],
	["PlantRifle", "rifleman", 26780.0, 2040.0, 60.0],
	["BreakerShield", "shield", 26680.0, 2800.0, 40.0],
	["BreakerRifle", "rifleman", 27360.0, 2800.0, 50.0],
]


func _ready() -> void:
	_rng.seed = 8834
	_build_shell()
	_build_upper()
	_build_lower()


func _build_shell() -> void:
	_fill(Rect2(BaseMap.WEST - 80, 1440, BaseMap.EAST - BaseMap.WEST + 200, BaseMap.BOTTOM - 1440 + 80), Color(0.06, 0.07, 0.08), -26)
	_tex(Rect2(BaseMap.WEST, 1440, BaseMap.EAST - BaseMap.WEST, BaseMap.BOTTOM - 1440), ROCK, Color(0.32, 0.34, 0.38), -25, 0.8)
	_mass(Rect2(BaseMap.WEST - 80, BaseMap.C1, 80, BaseMap.BOTTOM - BaseMap.C1))
	_mass(Rect2(BaseMap.EAST, BaseMap.C1, 80, BaseMap.BOTTOM - BaseMap.C1))
	_slab(BaseMap.WEST, BaseMap.EAST, BaseMap.F1, BaseMap.C2, [
		[BaseMap.GAP0, BaseMap.GAP1],
		[BaseMap.SHAFT_X - 100, BaseMap.SHAFT_X + 100],
	])
	_mass(Rect2(BaseMap.WEST, BaseMap.F2, BaseMap.EAST - BaseMap.WEST, BaseMap.BOTTOM - BaseMap.F2))
	for room in BaseMap.ROOMS:
		_backdrop(room)


func _build_upper() -> void:
	_shaft(BaseMap.ENTRY_X, 1280, BaseMap.C1, BaseMap.F1)
	_shaft(BaseMap.EXIT_X, 1280, BaseMap.C1, BaseMap.F1)
	_sign(BaseMap.ENTRY_X, 1110, "BASEMENT")
	_sign(BaseMap.EXIT_X, 1110, "LADDER UP")
	_sign(BaseMap.ENTRY_X + 40, BaseMap.F1 - 250, "The plant breaker is further down. It opens the server stair.")
	_doorway(25240, BaseMap.C1, BaseMap.F1)
	_doorway(26320, BaseMap.C1, BaseMap.F1)
	_cover(24720, BaseMap.F1)
	_cover(26880, BaseMap.F1)
	_water(24200, 25200, BaseMap.F1)
	_edge_ring("BaseW", BaseMap.GAP0, BaseMap.F1, 1.0, 560.0)
	_edge_ring("BaseE", BaseMap.GAP1, BaseMap.F1, -1.0, 560.0)
	_shaft(BaseMap.SHAFT_X, BaseMap.F1, BaseMap.C2, BaseMap.F2)
	_sign(BaseMap.SHAFT_X, BaseMap.F1 - 230, "DOWN TO THE BREAKER")


func _build_lower() -> void:
	_doorway(25840, BaseMap.C2, BaseMap.F2)
	_cover(26240, BaseMap.F2)
	_water(25900, 27540, BaseMap.F2)
	_sign(27240, BaseMap.F2 - 250, "PLANT BREAKER")
	_disc_big(Vector2(27240, BaseMap.F2 - 160), 70, Color(0.28, 0.30, 0.32), -16)
	_disc_big(Vector2(27240, BaseMap.F2 - 160), 18, Color(0.7, 0.28, 0.18), -15)
