extends "res://scripts/depths.gd"

# The culvert under the woods. Two levels, a grapple gap, and the sluice that opens the timber yard.

const CulvertMap := preload("res://scripts/culvert_map.gd")

const CULV_SPAWNS := [
	["CulvertAmmo", "smg", 16040.0, 2040.0, 60],
	["CulvertMedkit", "medkit", 18080.0, 2040.0, 0],
	["RootArmor", "armor", 15920.0, 2800.0, 4],
	["SluiceAmmo", "scatter", 19120.0, 2800.0, 16],
]

const CULV_GUARDS := [
	["DrainRifle", "rifleman", 16880.0, 2040.0, 80.0],
	["CulvertShield", "shield", 18140.0, 2040.0, 50.0],
	["ApproachRifle", "rifleman", 18940.0, 2040.0, 70.0],
	["SluiceShield", "shield", 18240.0, 2800.0, 40.0],
	["SluiceRifle", "rifleman", 19040.0, 2800.0, 60.0],
]


func _ready() -> void:
	_rng.seed = 6142
	_build_shell()
	_build_upper()
	_build_lower()


func _build_shell() -> void:
	_fill(Rect2(CulvertMap.WEST - 80, 1440, CulvertMap.EAST - CulvertMap.WEST + 200, CulvertMap.BOTTOM - 1440 + 80), Color(0.06, 0.07, 0.06), -26)
	_tex(Rect2(CulvertMap.WEST, 1440, CulvertMap.EAST - CulvertMap.WEST, CulvertMap.BOTTOM - 1440), ROCK, Color(0.38, 0.40, 0.34), -25, 0.8)
	_mass(Rect2(CulvertMap.WEST - 80, CulvertMap.C1, 80, CulvertMap.BOTTOM - CulvertMap.C1))
	_mass(Rect2(CulvertMap.EAST, CulvertMap.C1, 80, CulvertMap.BOTTOM - CulvertMap.C1))
	_slab(CulvertMap.WEST, CulvertMap.EAST, CulvertMap.F1, CulvertMap.C2, [
		[CulvertMap.GAP0, CulvertMap.GAP1],
		[CulvertMap.SHAFT_X - 100, CulvertMap.SHAFT_X + 100],
	])
	_mass(Rect2(CulvertMap.WEST, CulvertMap.F2, CulvertMap.EAST - CulvertMap.WEST, CulvertMap.BOTTOM - CulvertMap.F2))
	for room in CulvertMap.ROOMS:
		_backdrop(room)


func _build_upper() -> void:
	_shaft(CulvertMap.ENTRY_X, 1280, CulvertMap.C1, CulvertMap.F1)
	_shaft(CulvertMap.EXIT_X, 1280, CulvertMap.C1, CulvertMap.F1)
	_sign(CulvertMap.ENTRY_X, 1110, "CULVERT")
	_sign(CulvertMap.EXIT_X, 1110, "LADDER UP")
	_sign(CulvertMap.ENTRY_X + 40, CulvertMap.F1 - 250, "The sluice wheel is further down. It opens the timber yard.")
	_doorway(17000, CulvertMap.C1, CulvertMap.F1)
	_doorway(18200, CulvertMap.C1, CulvertMap.F1)
	_cover(16240, CulvertMap.F1)
	_cover(18340, CulvertMap.F1)
	_water(15640, 16960, CulvertMap.F1)
	_edge_ring("CulvW", CulvertMap.GAP0, CulvertMap.F1, 1.0, 560.0)
	_edge_ring("CulvE", CulvertMap.GAP1, CulvertMap.F1, -1.0, 560.0)
	_shaft(CulvertMap.SHAFT_X, CulvertMap.F1, CulvertMap.C2, CulvertMap.F2)
	_sign(CulvertMap.SHAFT_X, CulvertMap.F1 - 230, "DOWN TO THE SLUICE")


func _build_lower() -> void:
	_doorway(17600, CulvertMap.C2, CulvertMap.F2)
	_cover(18040, CulvertMap.F2)
	_water(17640, 19340, CulvertMap.F2)
	_sign(18840, CulvertMap.F2 - 250, "SLUICE WHEEL")
	# The wheel itself, drawn behind the pickup.
	_disc_big(Vector2(18840, CulvertMap.F2 - 160), 70, Color(0.28, 0.30, 0.32), -16)
	_disc_big(Vector2(18840, CulvertMap.F2 - 160), 18, Color(0.7, 0.28, 0.18), -15)
