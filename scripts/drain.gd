extends "res://scripts/depths.gd"

# The storm drain under the city. Two levels, a grapple gap, and the valve that opens the alley gate.

const DrainMap := preload("res://scripts/drain_map.gd")

const DRAIN_SPAWNS := [
	["DrainAmmo", "smg", 20820.0, 2040.0, 60],
	["StormMedkit", "medkit", 22340.0, 2040.0, 0],
	["SumpArmor", "armor", 20940.0, 2800.0, 4],
	["ValveAmmo", "scatter", 23540.0, 2800.0, 16],
]

const DRAIN_GUARDS := [
	["StreetRifle", "rifleman", 21320.0, 2040.0, 70.0],
	["StormShield", "shield", 22380.0, 2040.0, 40.0],
	["AlleyRifle", "rifleman", 23140.0, 2040.0, 60.0],
	["ValveShield", "shield", 22840.0, 2800.0, 40.0],
	["ValveRifle", "rifleman", 23480.0, 2800.0, 50.0],
]


func _ready() -> void:
	_rng.seed = 7721
	_build_shell()
	_build_upper()
	_build_lower()


func _build_shell() -> void:
	_fill(Rect2(DrainMap.WEST - 80, 1440, DrainMap.EAST - DrainMap.WEST + 200, DrainMap.BOTTOM - 1440 + 80), Color(0.06, 0.07, 0.08), -26)
	_tex(Rect2(DrainMap.WEST, 1440, DrainMap.EAST - DrainMap.WEST, DrainMap.BOTTOM - 1440), ROCK, Color(0.34, 0.36, 0.38), -25, 0.8)
	_mass(Rect2(DrainMap.WEST - 80, DrainMap.C1, 80, DrainMap.BOTTOM - DrainMap.C1))
	_mass(Rect2(DrainMap.EAST, DrainMap.C1, 80, DrainMap.BOTTOM - DrainMap.C1))
	_slab(DrainMap.WEST, DrainMap.EAST, DrainMap.F1, DrainMap.C2, [
		[DrainMap.GAP0, DrainMap.GAP1],
		[DrainMap.SHAFT_X - 100, DrainMap.SHAFT_X + 100],
	])
	_mass(Rect2(DrainMap.WEST, DrainMap.F2, DrainMap.EAST - DrainMap.WEST, DrainMap.BOTTOM - DrainMap.F2))
	for room in DrainMap.ROOMS:
		_backdrop(room)


func _build_upper() -> void:
	_shaft(DrainMap.ENTRY_X, 1280, DrainMap.C1, DrainMap.F1)
	_shaft(DrainMap.EXIT_X, 1280, DrainMap.C1, DrainMap.F1)
	_sign(DrainMap.ENTRY_X, 1110, "STORM DRAIN")
	_sign(DrainMap.EXIT_X, 1110, "LADDER UP")
	_sign(DrainMap.ENTRY_X + 40, DrainMap.F1 - 250, "The drain valve is further down. It opens the alley gate.")
	_doorway(21600, DrainMap.C1, DrainMap.F1)
	_doorway(22800, DrainMap.C1, DrainMap.F1)
	_cover(20880, DrainMap.F1)
	_cover(22940, DrainMap.F1)
	_water(20640, 21560, DrainMap.F1)
	_edge_ring("DrainW", DrainMap.GAP0, DrainMap.F1, 1.0, 560.0)
	_edge_ring("DrainE", DrainMap.GAP1, DrainMap.F1, -1.0, 560.0)
	_shaft(DrainMap.SHAFT_X, DrainMap.F1, DrainMap.C2, DrainMap.F2)
	_sign(DrainMap.SHAFT_X, DrainMap.F1 - 230, "DOWN TO THE VALVE")


func _build_lower() -> void:
	_doorway(22200, DrainMap.C2, DrainMap.F2)
	_cover(22440, DrainMap.F2)
	_water(22240, 23740, DrainMap.F2)
	_sign(23240, DrainMap.F2 - 250, "DRAIN VALVE")
	_disc_big(Vector2(23240, DrainMap.F2 - 160), 70, Color(0.28, 0.30, 0.32), -16)
	_disc_big(Vector2(23240, DrainMap.F2 - 160), 18, Color(0.7, 0.28, 0.18), -15)
