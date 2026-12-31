extends Node2D

# Rooms past the mountain: the upper tiers, the three locks, the hidden caches, and the ranger cabin.

const Rooms := preload("res://scripts/rooms.gd")
const CoverScript := preload("res://scripts/cache_cover.gd")

const GROUND := 1280.0
const MID := 600.0
const TOP := 360.0
const SERVER := 340.0

const WOOD := "res://assets/ledge_wood.png"
const ROCK := "res://assets/tile_rock_wall.png"
const METAL := "res://assets/tile_metal_wall.png"
const CONCRETE := "res://assets/tile_city_ground.png"
const SLAB := "res://assets/tile_building_floor.png"
const PLASTER := "res://assets/tile_office_wall.png"

# Things placed in the new rooms. main.gd spawns them before it counts enemies.
# [node name, kind, x, floor y, extra]
const SPAWNS := [
	["TreeAmmo", "smg", 10540.0, 960.0, 60],
	["TreeMedkit", "medkit", 10620.0, 960.0, 0],
	["BlindArmor", "armor", 10700.0, 960.0, 4],
	["CanopyMedkit", "medkit", 12000.0, 600.0, 0],
	["LookoutAmmo", "scatter", 11060.0, 360.0, 12],
	["RidgeAmmo", "smg", 13800.0, 600.0, 60],
	["PoacherArmor", "armor", 12900.0, 600.0, 4],
	["PoacherAmmo", "scatter", 13000.0, 600.0, 16],
	["HoldSeal", "seal", 15970.0, 900.0, 0],
	["DeckAmmo", "scatter", 16100.0, 900.0, 16],
	["HoldArmor", "armor", 16200.0, 900.0, 4],
	["MillCharge", "charge", 18300.0, 600.0, 0],
	["MillMedkit", "medkit", 18100.0, 600.0, 0],
	["CatwalkAmmo", "smg", 17300.0, 600.0, 60],
	["GantryMedkit", "medkit", 19000.0, 600.0, 0],
	["TowerArmor", "armor", 20140.0, 600.0, 4],
	["TowerAmmo", "smg", 20040.0, 600.0, 80],
	["RoofAmmo", "smg", 21300.0, 600.0, 60],
	["RoofMedkit", "medkit", 21400.0, 600.0, 0],
	["RoofCharge", "charge", 21200.0, 600.0, 0],
	["StashSeal", "seal", 23400.0, 640.0, 0],
	["StashArmor", "armor", 23700.0, 640.0, 4],
	["StashAmmo", "scatter", 23600.0, 640.0, 16],
	["SecurityMedkit", "medkit", 24700.0, 600.0, 0],
	["SecurityAmmo", "scatter", 24820.0, 600.0, 16],
	["VaultAmmo", "smg", 27400.0, 600.0, 80],
	["ServerMedkit", "medkit", 25700.0, 340.0, 0],
	["LoftAmmo", "scatter", 27180.0, 340.0, 16],
	["ClosetArmor", "armor", 27280.0, 340.0, 4],
]

# [node name, kind, x, floor y, patrol]
const GUARDS := [
	["CanopyRifle", "rifleman", 12150.0, 600.0, 120.0],
	["CanopyShield", "shield", 11750.0, 600.0, 80.0],
	["LookoutRifle", "rifleman", 11120.0, 360.0, 50.0],
	["RidgeRifle", "rifleman", 13950.0, 600.0, 80.0],
	["CatwalkRifle", "rifleman", 17450.0, 600.0, 120.0],
	["MillShield", "shield", 18450.0, 600.0, 60.0],
	["MillRifle", "rifleman", 17950.0, 600.0, 80.0],
	["GantrySentry", "turret", 19150.0, 600.0, 0.0],
	["SignalRifle", "rifleman", 19580.0, 360.0, 40.0],
	["RoofRifle", "rifleman", 22100.0, 600.0, 100.0],
	["RoofShield", "shield", 21550.0, 600.0, 60.0],
	["SecurityRifle", "rifleman", 25100.0, 600.0, 100.0],
	["BriefingRifle", "rifleman", 25950.0, 600.0, 100.0],
	["VaultShield", "shield", 27200.0, 600.0, 80.0],
	["ServerRifle", "rifleman", 25900.0, 340.0, 80.0],
	["ServerSentry", "turret", 25520.0, 340.0, 0.0],
]

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 4127
	_build_cabin()
	_build_woods()
	_build_creek()
	_build_road()
	_build_city()
	_build_building()
	for lock in Rooms.LOCKS:
		var style := "wood" if lock["gate_x"] < 20000.0 else ("metal" if lock["gate_x"] < 24000.0 else "slab")
		if lock.get("low", false):
			_gate_short(lock["gate_x"], style, str(lock.get("wall", "")))
		else:
			_gate_wall(lock["gate_x"], style, str(lock.get("wall", "")))


# ---------- Woods ----------

func _build_woods() -> void:
	_climb(12530.0, GROUND, MID, "wood")
	_deck(10860.0, 12700.0, MID, "wood")
	_supports(10860.0, 12700.0, MID, GROUND, "wood")
	_rail(10860.0, 12700.0, MID, "wood")
	_sign(12150.0, MID - 190.0, "CANOPY WALK")
	_sign(12200.0, 1150.0, "Canopy walk. The fire lookout is west.")
	_climb(11330.0, MID, TOP, "wood")
	_deck(10860.0, 11480.0, TOP, "wood")
	_supports(10860.0, 11480.0, TOP, MID, "wood")
	_hut(10860.0, 11220.0, TOP, "wood", "FIRE LOOKOUT")

	_climb(10600.0, GROUND, 960.0, "wood", true)
	_deck(10440.0, 10760.0, 960.0, "wood")
	_supports(10440.0, 10760.0, 960.0, GROUND, "wood")
	_cache("Hide", Rect2(10440, 800, 320, 160), "brush")


func _build_creek() -> void:
	# Steps back onto the high trail from the creek gate side.
	_climb(13040.0, GROUND, 1000.0, "wood")
	_climb(13530.0, 800.0, MID, "wood")
	_deck(13200.0, 14140.0, MID, "wood")
	_supports(13200.0, 14140.0, MID, GROUND, "wood")
	_rail(13200.0, 14140.0, MID, "wood")
	_sign(13700.0, MID - 190.0, "RIDGE WALK")
	_deck(12820.0, 13200.0, MID, "wood")
	_supports(12820.0, 13140.0, MID, GROUND, "wood")
	_cache("Poacher", Rect2(12820, 440, 320, 160), "brush")


func _build_road() -> void:
	# Smuggler's hold: climb lands left of the seal.
	_climb(15880.0, GROUND, 900.0, "wood", true)
	_deck(15800.0, 16280.0, 900.0, "wood")
	_supports(15800.0, 16280.0, 900.0, GROUND, "wood")
	_sealed_hut(15970.0, 16280.0, 900.0, "wood")
	_cache("Deck", Rect2(16014, 740, 266, 160), "tarp")

	_climb(16850.0, GROUND, MID, "wood")
	_sign(16560.0, 1150.0, "Sawmill climb. The signal tower is east.")
	_deck(16680.0, 19800.0, MID, "wood")
	_supports(16680.0, 19800.0, MID, GROUND, "wood")
	_rail(16680.0, 17700.0, MID, "wood")
	_rail(18600.0, 19800.0, MID, "wood")
	_sign(17200.0, MID - 190.0, "SAWMILL CATWALK")
	_hut(17700.0, 18600.0, MID, "wood", "MILL LOFT", true)
	_sign(18900.0, MID - 190.0, "SIGNAL GANTRY")
	_climb(19390.0, MID, TOP, "wood")
	_deck(19240.0, 19760.0, TOP, "wood")
	_supports(19240.0, 19760.0, TOP, MID, "wood")
	_hut(19500.0, 19760.0, TOP, "wood", "SIGNAL CAB")
	_mast(19730.0, TOP - 200.0)

	_deck(19800.0, 20220.0, MID, "wood")
	_supports(19880.0, 20220.0, MID, GROUND, "wood")
	_cache("Tower", Rect2(19880, 440, 340, 160), "tarp")


func _build_city() -> void:
	_climb(21830.0, GROUND, MID, "metal")
	_roof_block(21100.0, 22400.0, MID)
	_deck(21100.0, 22400.0, MID, "metal")
	_sign(21900.0, MID - 190.0, "ROOFTOPS")
	_sign(22060.0, 1150.0, "Ladder to the rooftops.")

	_climb(23300.0, GROUND, 640.0, "metal", true)
	_deck(23220.0, 23800.0, 640.0, "metal")
	_roof_block(23380.0, 23800.0, 640.0)
	_sealed_hut(23400.0, 23800.0, 640.0, "metal")
	_cache("Stash", Rect2(23444, 480, 356, 160), "tarp")


func _build_building() -> void:
	# Front of the building around the lobby gate.
	_tex(Rect2(24060, -200, 160, 1240), CONCRETE, Color(0.55, 0.55, 0.58), -6, 0.8)
	_fill(Rect2(24060, -200, 160, 1240), Color(0, 0, 0, 0.35), -6)
	_fill(Rect2(24060, -200, 10, 1240), Color(0.42, 0.42, 0.44), -6)
	_fill(Rect2(23980, 1010, 300, 30), Color(0.16, 0.17, 0.19), -1)
	_fill(Rect2(23980, 1010, 300, 5), Color(0.6, 0.6, 0.62), -1)
	_climb(25590.0, GROUND, MID, "slab")
	_sign(25900.0, 1150.0, "Stairs up. The server room is on the top floor.")
	_storey(24500.0, 27600.0, MID)
	_deck(24500.0, 27600.0, MID, "slab")
	_partition(25300.0, MID)
	_partition(26500.0, MID)
	_sign(24900.0, MID - 200.0, "SECURITY OFFICE")
	_sign(25850.0, MID - 200.0, "BRIEFING ROOM")
	_sign(26700.0, MID - 200.0, "RECORDS VAULT")
	_prop("res://assets/prop_office_desk.png", 25000.0, MID, 124.0, 48.0)
	_prop("res://assets/prop_desk.png", 25800.0, MID, 132.0, 52.0)
	_prop("res://assets/prop_chair.png", 25950.0, MID, 36.0, 54.0)
	_prop("res://assets/prop_office_desk.png", 26650.0, MID, 124.0, 48.0)
	_prop("res://assets/prop_plant.png", 27500.0, MID, 36.0, 74.0)

	_climb(26230.0, MID, SERVER, "slab")
	_storey(25260.0, 26420.0, SERVER)
	_deck(25260.0, 26420.0, SERVER, "slab")
	_wall(25236.0, SERVER - 240.0, 24.0, 264.0, "slab")
	_wall(26420.0, SERVER - 240.0, 24.0, 264.0, "slab")
	_wall(25236.0, SERVER - 264.0, 1208.0, 24.0, "slab")
	_sign(25600.0, SERVER - 210.0, "SERVER ROOM")
	for i in 6:
		_rack(25460.0 + i * 100.0, SERVER)

	_climb(27060.0, MID, SERVER, "slab", true)
	_deck(26960.0, 27360.0, SERVER, "slab")
	_wall(27360.0, SERVER - 170.0, 24.0, 194.0, "slab")
	_wall(26960.0, SERVER - 194.0, 424.0, 24.0, "slab")
	_cache("Loft", Rect2(26960, SERVER - 170.0, 400, 170), "panel")


# ---------- Ranger cabin ----------

func _build_cabin() -> void:
	var left := 14700.0
	var right := 15276.0
	var floor_y := 980.0
	# Porch mass: a stone footing and a log undercroft from the porch down to the ground.
	_tex(Rect2(left + 20, floor_y + 30, right - left - 40, GROUND - floor_y - 30), WOOD, Color(0.62, 0.52, 0.44), -6, 0.5)
	_fill(Rect2(left + 20, floor_y + 30, right - left - 40, GROUND - floor_y - 30), Color(0.05, 0.03, 0.02, 0.35), -6)
	_tex(Rect2(left - 6, 1170, right - left + 12, 112), ROCK, Color(1.5, 1.45, 1.35), -5, 0.45)
	_fill(Rect2(left - 6, 1170, right - left + 12, 8), Color(0.42, 0.40, 0.36), -5)
	for i in 9:
		var bx := left - 6 + i * 66.0
		_fill(Rect2(bx, 1178, 3, 50), Color(0, 0, 0, 0.35), -5)
		_fill(Rect2(bx + 30, 1228, 3, 52), Color(0, 0, 0, 0.35), -5)
	_fill(Rect2(left - 6, 1227, right - left + 12, 3), Color(0, 0, 0, 0.35), -5)
	# Stacked firewood under the porch.
	for row in 4:
		for col in 7 - row % 2:
			var c := Vector2(left + 250 + col * 30 + (row % 2) * 15, 1156 - row * 26)
			_disc(c, 14.0, Color(0.30, 0.20, 0.12), -5)
			_disc(c, 10.0, Color(0.62, 0.47, 0.30), -5)
			_disc(c, 4.0, Color(0.50, 0.36, 0.22), -5)
	for px in [left + 10, left + 200, left + 470, right - 40]:
		_post(px, floor_y + 30, GROUND, 30.0, -4)

	# Cabin back wall, door, and window.
	_tex(Rect2(left + 60, 800, right - left - 60, 180), WOOD, Color(0.95, 0.78, 0.62), -6, 0.45)
	_fill(Rect2(left + 60, 800, right - left - 60, 180), Color(0.05, 0.03, 0.02, 0.30), -6)
	_fill(Rect2(left + 60, 800, right - left - 60, 26), Color(0, 0, 0, 0.35), -6)
	_fill(Rect2(14990, 846, 78, 134), Color(0.16, 0.10, 0.06), -5)
	_tex(Rect2(14998, 854, 62, 126), WOOD, Color(0.85, 0.62, 0.45), -5, 0.3)
	_disc(Vector2(15050, 920), 4.0, Color(0.85, 0.7, 0.35), -5)
	_fill(Rect2(15110, 860, 96, 70), Color(0.16, 0.10, 0.06), -5)
	_fill(Rect2(15118, 868, 80, 54), Color(0.95, 0.74, 0.40), -5)
	_fill(Rect2(15156, 868, 5, 54), Color(0.16, 0.10, 0.06), -5)
	_fill(Rect2(15118, 893, 80, 5), Color(0.16, 0.10, 0.06), -5)
	_post(left + 4, 810, floor_y, 26.0, -4)
	_post(left + 230, 810, floor_y, 22.0, -4)
	_rail(left + 30, left + 230, floor_y, "wood")

	# Climb: thick timber landings on posts.
	_cabin_step(Rect2(14520, 1180, 180, 26))
	_cabin_step(Rect2(14720, 1080, 180, 26))
	_cabin_step(Rect2(14520, 980, 180, 26))
	var porch := _body(Rect2(left, floor_y, 560, 28), true)
	_ledge(porch, Rect2(left, floor_y, 560, 28), false)
	_timber(Rect2(left - 4, floor_y, right - left + 12, 46), 0)

	# End wall and pitched roof.
	_body(Rect2(15240, 810, 36, 170), false)
	_tex(Rect2(15240, 810, 36, 170), WOOD, Color(0.9, 0.72, 0.56), 0, 0.4)
	_body(Rect2(14690, 786, 596, 28), false)
	_tex(Rect2(15150, 660, 56, 110), ROCK, Color(1.5, 1.45, 1.35), -3, 0.4)
	_poly([Vector2(14640, 800), Vector2(14990, 670), Vector2(15340, 800)], Color(0.20, 0.22, 0.18), -2)
	_poly([Vector2(14730, 790), Vector2(14990, 696), Vector2(15250, 790)], Color(0.36, 0.25, 0.16), -2)
	for i in 5:
		var gy := 710.0 + i * 18.0
		var half := (gy - 696.0) / 94.0 * 260.0
		_fill(Rect2(14990 - half, gy, half * 2, 3), Color(0.15, 0.10, 0.06, 0.7), -2)
	_beam(Vector2(14630, 802), Vector2(14990, 668), 18.0, Color(0.14, 0.15, 0.13), -1)
	_beam(Vector2(14990, 668), Vector2(15350, 802), 18.0, Color(0.14, 0.15, 0.13), -1)
	_timber(Rect2(14670, 786, 636, 28), 0)
	_sign(14990.0, 752.0, "RANGER CABIN")


func _cabin_step(rect: Rect2) -> void:
	var body := _body(rect, true)
	_ledge(body, rect, false)
	var a := rect.position.x + 14.0
	var b := rect.end.x - 40.0
	_post(a, rect.position.y + 30, GROUND, 26.0, -3)
	_post(b, rect.position.y + 30, GROUND, 26.0, -3)
	var drop := GROUND - rect.position.y
	if drop > 150.0:
		_beam(Vector2(a + 13, rect.position.y + 50), Vector2(b + 13, minf(rect.position.y + 170, GROUND - 10)), 12.0, Color(0.30, 0.21, 0.14), -3)
		_beam(Vector2(b + 13, rect.position.y + 50), Vector2(a + 13, minf(rect.position.y + 170, GROUND - 10)), 12.0, Color(0.26, 0.18, 0.12), -3)
	_timber(Rect2(rect.position.x - 6, rect.position.y, rect.size.x + 12, 42), 0)


func _timber(rect: Rect2, z: int) -> void:
	_fill(rect.grow(2), Color(0.10, 0.07, 0.04), z)
	_tex(rect, WOOD, Color(1.25, 1.0, 0.78), z, 0.35)
	_fill(Rect2(rect.position, Vector2(rect.size.x, 7)), Color(0.66, 0.50, 0.33), z)
	_fill(Rect2(rect.position.x, rect.end.y - 8, rect.size.x, 8), Color(0.12, 0.08, 0.05, 0.8), z)
	var x := rect.position.x + 24.0
	while x < rect.end.x - 10.0:
		_disc(Vector2(x, rect.position.y + rect.size.y * 0.55), 6.0, Color(0.20, 0.13, 0.08), z)
		x += 64.0


func _post(x: float, top: float, bottom: float, width: float, z: int) -> void:
	_fill(Rect2(x - 2, top, width + 4, bottom - top), Color(0.10, 0.07, 0.04), z)
	_tex(Rect2(x, top, width, bottom - top), WOOD, Color(1.05, 0.84, 0.66), z, 0.3, true)
	_fill(Rect2(x + width * 0.65, top, width * 0.35, bottom - top), Color(0, 0, 0, 0.3), z)
	if bottom >= GROUND:
		_fill(Rect2(x - 6, GROUND - 14, width + 12, 16), Color(0.36, 0.35, 0.32), z)


# ---------- Building blocks ----------

func _body(rect: Rect2, one_way: bool) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = rect.position
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.position = rect.size * 0.5
	shape.one_way_collision = one_way
	body.add_child(shape)
	add_child(body)
	return body


func _ledge(body: StaticBody2D, rect: Rect2, metal: bool) -> void:
	body.add_to_group("ledge")
	body.set_meta("ledge_rect", rect)
	body.set_meta("metal", metal)


func _deck(x0: float, x1: float, y: float, style: String, thick: float = 28.0) -> void:
	_body(Rect2(x0, y, x1 - x0, 24), true)
	_face(Rect2(x0, y, x1 - x0, thick), style, 0)


func _wall(x: float, y: float, w: float, h: float, style: String) -> void:
	_body(Rect2(x, y, w, h), false)
	_face(Rect2(x, y, w, h), style, 0)


func _face(rect: Rect2, style: String, z: int) -> void:
	match style:
		"wood":
			_timber(rect, z)
		"metal":
			_fill(rect, Color(0.16, 0.17, 0.19), z)
			_tex(rect.grow(-2), METAL, Color(1.7, 1.75, 1.85), z, 0.35)
			_fill(Rect2(rect.position, Vector2(rect.size.x, 5)), Color(0.62, 0.64, 0.66), z)
			_fill(Rect2(rect.position.x, rect.end.y - 5, rect.size.x, 5), Color(0.08, 0.08, 0.09), z)
		_:
			_fill(rect, Color(0.30, 0.30, 0.31), z)
			_tex(rect.grow(-2), SLAB, Color(0.85, 0.85, 0.88), z, 0.4)
			_fill(Rect2(rect.position, Vector2(rect.size.x, 5)), Color(0.78, 0.76, 0.72), z)
			_fill(Rect2(rect.position.x, rect.end.y - 6, rect.size.x, 6), Color(0.20, 0.20, 0.21), z)


# A column of one-way rungs. Standing at x and jumping straight up climbs it.
func _climb(x: float, bottom: float, top: float, style: String, hidden: bool = false) -> void:
	var rise := bottom - top
	var count := int(ceil(rise / 120.0))
	var step := rise / float(count)
	var tone := Color(0.28, 0.20, 0.13) if style == "wood" else Color(0.24, 0.25, 0.27)
	if hidden:
		tone.a = 0.55
	_fill(Rect2(x - 34, top + 20, 8, rise - 20), tone, -3)
	_fill(Rect2(x + 26, top + 20, 8, rise - 20), tone, -3)
	var r := top + 40.0
	while r < bottom - 10.0:
		_fill(Rect2(x - 30, r, 60, 5), tone, -3)
		r += 30.0
	for i in range(1, count):
		var y := bottom - step * i
		var shift := 18.0 if i % 2 == 0 else -18.0
		var w := 130.0 if hidden else 170.0
		_deck(x - w * 0.5 + shift, x + w * 0.5 + shift, y, style, 20.0)


func _supports(x0: float, x1: float, top: float, bottom: float, style: String) -> void:
	var count := maxi(1, int(round((x1 - x0) / 420.0)))
	var gap := (x1 - x0 - 60.0) / float(count)
	for i in count + 1:
		var px := x0 + 18.0 + gap * i
		_post(px, top + 24, bottom, 24.0, -4)
		if i < count:
			_beam(Vector2(px + 12, top + 120), Vector2(px + 110, top + 26), 12.0, Color(0.26, 0.18, 0.12), -4)
		if i > 0:
			_beam(Vector2(px + 12, top + 120), Vector2(px - 86, top + 26), 12.0, Color(0.26, 0.18, 0.12), -4)


func _rail(x0: float, x1: float, y: float, _style: String) -> void:
	var tone := Color(0.36, 0.26, 0.17)
	_fill(Rect2(x0, y - 52, x1 - x0, 7), tone, -2)
	_fill(Rect2(x0, y - 28, x1 - x0, 4), tone.darkened(0.2), -2)
	var x := x0 + 4.0
	while x < x1:
		_fill(Rect2(x, y - 52, 7, 52), tone.darkened(0.1), -2)
		x += 90.0


func _hut(x0: float, x1: float, y: float, style: String, title: String, open_both: bool = false) -> void:
	var h := 180.0
	var rect := Rect2(x0, y - h, x1 - x0, h)
	_tex(rect, WOOD, Color(0.85, 0.70, 0.56), -6, 0.45)
	_fill(rect, Color(0.04, 0.03, 0.02, 0.38), -6)
	var wx := x0 + 50.0
	while wx < x1 - 110.0:
		_fill(Rect2(wx, y - 140, 80, 60), Color(0.14, 0.10, 0.06), -5)
		_fill(Rect2(wx + 7, y - 133, 66, 46), Color(0.62, 0.70, 0.66) if open_both else Color(0.92, 0.74, 0.42), -5)
		_fill(Rect2(wx + 38, y - 133, 4, 46), Color(0.14, 0.10, 0.06), -5)
		wx += 220.0
	_post(x0, y - h, y, 20.0, -4)
	_post(x1 - 20, y - h, y, 20.0, -4)
	_wall(x0 - 16, y - h - 24, x1 - x0 + 32, 24, style)
	_poly([Vector2(x0 - 30, y - h - 22), Vector2((x0 + x1) * 0.5, y - h - 80), Vector2(x1 + 30, y - h - 22)], Color(0.22, 0.20, 0.17), -2)
	_sign((x0 + x1) * 0.5, y - h + 10, title)


func _sealed_hut(x0: float, x1: float, y: float, style: String) -> void:
	_fill(Rect2(x0, y - 160, x1 - x0, 160), Color(0.12, 0.10, 0.08), -6)
	_wall(x0, y - 184, x1 - x0 + 24, 24, style)
	_wall(x1, y - 160, 24, 184, style)
	# Solid floor under the hut so nobody jumps in from below.
	_body(Rect2(x0, y, x1 - x0, 24), false)


func _mast(x: float, y: float) -> void:
	_fill(Rect2(x, y - 120, 6, 130), Color(0.3, 0.3, 0.32), -3)
	_fill(Rect2(x - 24, y - 100, 54, 4), Color(0.3, 0.3, 0.32), -3)
	_fill(Rect2(x - 16, y - 80, 38, 4), Color(0.3, 0.3, 0.32), -3)
	_disc(Vector2(x + 3, y - 124), 7.0, Color(1.0, 0.3, 0.2), -3)


func _roof_block(x0: float, x1: float, y: float) -> void:
	var rect := Rect2(x0 + 10, y + 20, x1 - x0 - 20, GROUND - y - 20)
	_tex(rect, CONCRETE, Color(0.62, 0.46, 0.40), -7, 0.8)
	_fill(rect, Color(0.10, 0.06, 0.05, 0.55), -7)
	var by := y + 40.0
	while by < GROUND:
		_fill(Rect2(rect.position.x, by, rect.size.x, 2), Color(0, 0, 0, 0.18), -7)
		by += 18.0
	_fill(Rect2(x0, y + 26, x1 - x0, 14), Color(0.36, 0.34, 0.32), -6)
	var wy := y + 80.0
	while wy < GROUND - 160.0:
		var wx := x0 + 60.0
		while wx < x1 - 100.0:
			_fill(Rect2(wx, wy, 60, 90), Color(0.10, 0.10, 0.11), -6)
			var lit := _rng.randf() < 0.3
			_fill(Rect2(wx + 6, wy + 6, 48, 78), Color(0.78, 0.62, 0.36) if lit else Color(0.22, 0.26, 0.30), -6)
			wx += 130.0
		wy += 170.0
	_fill(Rect2(x0, y - 40, x1 - x0, 5), Color(0.25, 0.26, 0.28), -2)
	var rx := x0
	while rx <= x1:
		_fill(Rect2(rx, y - 40, 5, 40), Color(0.25, 0.26, 0.28), -2)
		rx += 100.0


func _storey(x0: float, x1: float, y: float) -> void:
	_tex(Rect2(x0, y - 240, x1 - x0, 240), PLASTER, Color(0.95, 0.95, 0.98), -7, 0.5)
	_fill(Rect2(x0, y - 80, x1 - x0, 80), Color(0.30, 0.31, 0.33), -6)
	_fill(Rect2(x0, y - 84, x1 - x0, 6), Color(0.22, 0.22, 0.24), -6)
	_fill(Rect2(x0, y - 256, x1 - x0, 16), Color(0.26, 0.26, 0.28), -6)
	var x := x0 + 120.0
	while x < x1 - 160.0:
		_fill(Rect2(x, y - 238, 90, 8), Color(1.0, 0.97, 0.86), -6)
		_poly([Vector2(x, y - 230), Vector2(x + 90, y - 230), Vector2(x + 150, y), Vector2(x - 60, y)], Color(1.0, 0.95, 0.8, 0.035), -6)
		x += 300.0


func _partition(x: float, y: float) -> void:
	_wall(x - 12, y - 256, 24, 96, "slab")


func _rack(x: float, y: float) -> void:
	_fill(Rect2(x, y - 150, 64, 150), Color(0.10, 0.11, 0.13), -5)
	for i in 8:
		_fill(Rect2(x + 8, y - 140 + i * 17, 48, 11), Color(0.20, 0.22, 0.25), -5)
		_fill(Rect2(x + 12, y - 137 + i * 17, 5, 5), Color(0.3, 0.95, 0.5) if _rng.randf() < 0.7 else Color(1.0, 0.6, 0.2), -5)


# A wall that stops a jump on the floor and leaves the rooms above it open.
func _gate_short(x: float, style: String, wall_name: String) -> void:
	var body := _body(Rect2(x, 720, 44, 560), false)
	body.name = wall_name
	var face := Polygon2D.new()
	face.polygon = PackedVector2Array([Vector2.ZERO, Vector2(44, 0), Vector2(44, 560), Vector2(0, 560)])
	face.color = Color(0.34, 0.35, 0.37) if style != "wood" else Color(0.42, 0.30, 0.18)
	body.add_child(face)
	var cap := Polygon2D.new()
	cap.polygon = PackedVector2Array([Vector2(-20, 296), Vector2(64, 296), Vector2(64, 324), Vector2(-20, 324)])
	cap.color = Color(0.22, 0.23, 0.25)
	body.add_child(cap)


func _gate_wall(x: float, style: String, wall_name: String = "") -> void:
	var body := _body(Rect2(x, -400, 44, 1480), false)
	if wall_name == "":
		_face(Rect2(x, -200, 44, 1280), style, 0)
		_face(Rect2(x - 20, 1016, 84, 28), style, 0)
		return
	# A wall that opens later keeps its picture on the body, so both leave together.
	body.name = wall_name
	var face := Rect2(0, 200, 44, 1280)
	var timber := Polygon2D.new()
	timber.polygon = PackedVector2Array([face.position, Vector2(face.end.x, face.position.y), face.end, Vector2(face.position.x, face.end.y)])
	timber.color = Color(0.42, 0.30, 0.18)
	body.add_child(timber)
	var cap := Polygon2D.new()
	cap.polygon = PackedVector2Array([Vector2(-20, 1416), Vector2(64, 1416), Vector2(64, 1444), Vector2(-20, 1444)])
	cap.color = Color(0.36, 0.26, 0.16)
	body.add_child(cap)


func _cache(id: String, rect: Rect2, kind: String) -> void:
	var cover := Node2D.new()
	cover.set_script(CoverScript)
	cover.name = "Cover" + id
	cover.room_id = id
	cover.area = rect
	cover.kind = kind
	add_child(cover)


func _sign(x: float, y: float, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.position = Vector2(x - 200, y)
	label.size = Vector2(400, 22)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.z_index = 6
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color(0.98, 0.92, 0.70))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("outline_size", 5)
	add_child(label)


func _prop(path: String, x: float, y: float, w: float, h: float) -> void:
	var texture: Texture2D = Art.texture(path)
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.scale = Vector2(w / texture.get_width(), h / texture.get_height())
	sprite.position = Vector2(x, y - h)
	sprite.z_index = -5
	add_child(sprite)


# ---------- Drawing ----------

func _fill(rect: Rect2, color: Color, z: int) -> Polygon2D:
	return _poly([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)], color, z)


func _poly(points: Array, color: Color, z: int) -> Polygon2D:
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array(points)
	poly.color = color
	poly.z_index = z
	add_child(poly)
	return poly


func _tex(rect: Rect2, path: String, tint: Color, z: int, scale_by: float, upright: bool = false) -> void:
	var poly := _fill(rect, tint, z)
	poly.texture = Art.texture(path)
	poly.texture_repeat = CanvasItem.TEXTURE_REPEAT_MIRROR
	poly.texture_scale = Vector2.ONE / scale_by
	poly.texture_offset = Vector2(_rng.randf() * 400.0, _rng.randf() * 200.0)
	if upright:
		poly.texture_rotation = PI * 0.5


func _beam(a: Vector2, b: Vector2, width: float, color: Color, z: int) -> void:
	var n := (b - a).orthogonal().normalized() * width * 0.5
	_poly([a + n, b + n, b - n, a - n], color, z)


func _disc(c: Vector2, r: float, color: Color, z: int) -> void:
	var points := []
	for i in 12:
		points.append(c + Vector2.from_angle(TAU * i / 12.0) * r)
	_poly(points, color, z)
