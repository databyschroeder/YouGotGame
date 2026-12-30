extends "res://scripts/route.gd"

# The three levels under the mountain, the grapple rings, and the high nooks the grapple opens.

const Map := preload("res://scripts/depths_map.gd")
const AnchorScript := preload("res://scripts/grapple_anchor.gd")

const F1 := Map.F1
const F2 := Map.F2
const F3 := Map.F3
const C1 := Map.C1
const C2 := Map.C2
const C3 := Map.C3
const EAST := 9600.0
const CHASM_W := 6500.0
const CHASM_E := 7700.0
const LIFT_W := 9240.0

const FLOOR_TEX := "res://assets/tile_metal_floor.png"
const STONE := Color(0.20, 0.20, 0.19)
const STEEL := Color(0.22, 0.24, 0.27)

# [node name, kind, x, floor y, extra]
const DEEP_SPAWNS := [
	["Grapple", "grapple", 2350.0, 3600.0, 0],
	# First level
	["LockupAmmo", "smg", 7000.0, 2040.0, 60],
	["ShopMedkit", "medkit", 4800.0, 2040.0, 0],
	["FloodAmmo", "scatter", 3900.0, 2040.0, 12],
	["ArchiveCharge", "charge", 8150.0, 2040.0, 0],
	["ArchiveAmmo", "smg", 7950.0, 2040.0, 60],
	["SumpMedkit", "medkit", 1420.0, 1700.0, 0],
	["SumpAmmo", "scatter", 1600.0, 1700.0, 16],
	["DeepSeal", "seal", 960.0, 2040.0, 0],
	["DeepAmmo", "scatter", 700.0, 2040.0, 16],
	["DeepArmor", "armor", 480.0, 2040.0, 4],
	["ControlMedkit", "medkit", 8450.0, 2040.0, 0],
	# Second level
	["TurbineAmmo", "smg", 3300.0, 2800.0, 60],
	["PumpMedkit", "medkit", 5100.0, 2800.0, 0],
	["WorksAmmo", "scatter", 2000.0, 2800.0, 12],
	["BunkerAmmo", "smg", 1150.0, 2800.0, 100],
	["BunkerMedkit", "medkit", 950.0, 2800.0, 0],
	["SpillAmmo", "scatter", 6200.0, 2800.0, 12],
	["LiftMedkit", "medkit", 8400.0, 2800.0, 0],
	# Bottom level
	["CisternAmmo", "smg", 5100.0, 3600.0, 60],
	["OreMedkit", "medkit", 3200.0, 3600.0, 0],
	["OreAmmo", "scatter", 3900.0, 3240.0, 16],
	["DenMedkit", "medkit", 2700.0, 3600.0, 0],
	["GrottoAmmo", "smg", 1450.0, 3240.0, 80],
	["GrottoArmor", "armor", 1200.0, 3240.0, 4],
	["ChasmMedkit", "medkit", 7200.0, 3600.0, 0],
	["BoilerAmmo", "scatter", 9300.0, 3600.0, 16],
	["BoilerAmmo2", "smg", 9400.0, 3600.0, 100],
	# High nooks over the old route
	["LoftArmor", "armor", 1150.0, 860.0, 4],
	["LoftAmmo2", "smg", 1040.0, 860.0, 60],
	["FallsMedkit", "medkit", 2300.0, 720.0, 0],
	["FallsAmmo", "scatter", 2420.0, 720.0, 16],
	["WatchAmmo", "smg", 5480.0, 440.0, 80],
	["WardenAmmo", "scatter", 7100.0, 330.0, 16],
	["WardenArmor", "armor", 7280.0, 330.0, 4],
]

# [node name, kind, x, floor y, patrol]
const DEEP_GUARDS := [
	["LockupRifle", "rifleman", 6700.0, 2040.0, 120.0],
	["LockupRifle2", "rifleman", 6300.0, 2040.0, 80.0],
	["ShopShield", "shield", 5600.0, 2040.0, 80.0],
	["ShopRifle", "rifleman", 5050.0, 2040.0, 100.0],
	["ShopDrone", "drone", 5300.0, 1820.0, 120.0],
	["FloodSentry", "turret", 4100.0, 2040.0, 0.0],
	["DrainRifle", "rifleman", 3400.0, 2040.0, 100.0],
	["SumpRifle", "rifleman", 2000.0, 2040.0, 120.0],
	["SumpDrone", "drone", 1900.0, 1800.0, 100.0],
	["TurbineRifle", "rifleman", 3500.0, 2800.0, 100.0],
	["TurbineShield", "shield", 3900.0, 2800.0, 60.0],
	["WorksRifle", "rifleman", 2250.0, 2800.0, 100.0],
	["BunkerShield", "shield", 1300.0, 2800.0, 40.0],
	["PumpRifle", "rifleman", 4500.0, 2800.0, 100.0],
	["PumpDrone", "drone", 4800.0, 2560.0, 140.0],
	["PumpRifle2", "rifleman", 4950.0, 2800.0, 80.0],
	["CisternRifle", "rifleman", 4900.0, 3600.0, 80.0],
	["OreShield", "shield", 4300.0, 3600.0, 80.0],
	["OreRifle", "rifleman", 3700.0, 3600.0, 120.0],
	["OreDrone", "drone", 3500.0, 3400.0, 100.0],
	["ChasmRifle", "rifleman", 7500.0, 3600.0, 100.0],
	["BoilerShield", "shield", 8600.0, 3600.0, 80.0],
	["BoilerSentry", "turret", 9100.0, 3600.0, 0.0],
	["SpillDrone", "drone", 7100.0, 2480.0, 160.0],
	["LiftRifle", "rifleman", 8700.0, 2800.0, 100.0],
	["LiftShield", "shield", 9050.0, 2800.0, 50.0],
	["ControlRifle", "rifleman", 8800.0, 2040.0, 60.0],
]

var exit_lock: StaticBody2D
var exit_anchor: Node2D
var bulkhead: StaticBody2D
var exit_grate: StaticBody2D


func _ready() -> void:
	_rng.seed = 9031
	_build_shell()
	_build_first()
	_build_second()
	_build_bottom()
	_build_climb_out()
	_build_nooks()


# Called once the gate release is taken. Opens the way out of Gate Control.
func open_control() -> void:
	for body in [exit_lock, bulkhead]:
		if is_instance_valid(body):
			body.queue_free()
	exit_lock = null
	bulkhead = null
	exit_grate.add_to_group("hatch")
	exit_anchor.enabled = true


# ---------- Shell ----------

func _build_shell() -> void:
	_fill(Rect2(-200, 1440, 11400, Map.BOTTOM - 1440 + 200), Color(0.07, 0.07, 0.07), -26)
	_tex(Rect2(0, 1440, 11000, Map.BOTTOM - 1440), ROCK, Color(0.32, 0.32, 0.32), -25, 0.8)
	# Outer masses.
	_mass(Rect2(0, C1, 300, F1 - C1))
	_mass(Rect2(0, C2, 700, F2 - C2))
	_mass(Rect2(0, C3, 1000, F3 - C3))
	_mass(Rect2(EAST, C1, 400, F3 - C1))
	# Floors between levels, with gaps for shafts.
	_slab(0, EAST + 400, F1, C2, [[Map.DRAIN_X - 100, Map.DRAIN_X + 100], [LIFT_W, EAST]])
	_slab(0, EAST + 400, F2, C3, [[Map.PUMP_X - 100, Map.PUMP_X + 100], [CHASM_W, CHASM_E]])
	_mass(Rect2(0, F3, EAST + 400, Map.BOTTOM - F3))
	for room in Map.ROOMS:
		if room["row"] >= 4:
			_backdrop(room)


func _backdrop(room: Dictionary) -> void:
	var r: Rect2 = room["rect"]
	var tops := {4: [C1, F1], 5: [C2, F2], 6: [C3, F3]}
	var top: float = tops[room["row"]][0]
	var bottom: float = tops[room["row"]][1]
	var steel: bool = room["sound"] == "station"
	var area := Rect2(r.position.x, top, r.size.x, bottom - top)
	var tint := Color.from_hsv(float(hash(room["id"]) % 100) / 100.0, 0.18, 0.62)
	if steel:
		_fill(area, STEEL, -22)
		_tex(area, METAL, Color(0.75, 0.8, 0.88) * tint.lightened(0.3), -22, 0.6)
		_fill(area, Color(0.05, 0.06, 0.08, 0.45), -22)
		var x := area.position.x + 40.0
		while x < area.end.x - 40.0:
			_fill(Rect2(x, top, 22, bottom - top), Color(0, 0, 0, 0.22), -21)
			x += 320.0
		_pipe(area.position.x, area.end.x, top + 60.0, 18.0, Color(0.30, 0.33, 0.36))
		_pipe(area.position.x, area.end.x, top + 96.0, 10.0, Color(0.42, 0.28, 0.18))
	else:
		_fill(area, STONE, -22)
		_tex(area, ROCK, Color(0.85, 0.85, 0.8) * tint.lightened(0.35), -22, 0.9)
		_fill(area, Color(0.04, 0.05, 0.06, 0.42), -22)
		var x := area.position.x + 20.0
		while x < area.end.x - 60.0:
			var w := _rng.randf_range(30, 70)
			_poly([Vector2(x, top), Vector2(x + w, top), Vector2(x + w * 0.5, top + _rng.randf_range(30, 90))], Color(0.10, 0.10, 0.10, 0.8), -21)
			x += _rng.randf_range(90, 200)
	_fill(Rect2(area.position.x, top, area.size.x, 26), Color(0, 0, 0, 0.35), -21)
	if room.get("cache", false):
		return
	var lx := area.position.x + area.size.x * 0.5 - (260.0 if area.size.x > 1000.0 else 0.0)
	while lx < area.end.x - 100.0:
		_lamp(lx, top, bottom, Color(1.0, 0.86, 0.6) if steel else Color(1.0, 0.72, 0.42))
		lx += 560.0


func _lamp(x: float, top: float, bottom: float, tone: Color) -> void:
	var y := top + 180.0
	_fill(Rect2(x - 2, top, 4, 180), Color(0.08, 0.08, 0.08), -20)
	_poly([Vector2(x - 10, y - 12), Vector2(x + 10, y - 12), Vector2(x + 24, y + 4), Vector2(x - 24, y + 4)], Color(0.14, 0.14, 0.15), -20)
	_fill(Rect2(x - 14, y + 4, 28, 5), tone, -20)
	for spread in [1.0, 0.7, 0.42]:
		var glow := _poly([Vector2(x - 16 * spread, y + 8), Vector2(x + 16 * spread, y + 8), Vector2(x + 240 * spread, bottom), Vector2(x - 240 * spread, bottom)], Color.WHITE, -20)
		var a := Color(tone, 0.07)
		var b := Color(tone, 0.012)
		glow.vertex_colors = PackedColorArray([a, a, b, b])


func _pipe(x0: float, x1: float, y: float, h: float, tone: Color) -> void:
	_fill(Rect2(x0, y, x1 - x0, h), tone, -19)
	_fill(Rect2(x0, y + 2, x1 - x0, maxf(h * 0.2, 2)), tone.lightened(0.25), -19)
	var x := x0 + 60.0
	while x < x1 - 20.0:
		_fill(Rect2(x, y - 4, 10, h + 8), tone.darkened(0.3), -19)
		x += 240.0


func _mass(r: Rect2) -> StaticBody2D:
	var body := _body(r, false)
	_fill(r, Color(0.13, 0.13, 0.13), 0)
	_tex(r, ROCK, Color(0.62, 0.62, 0.6), 0, 0.6)
	_fill(Rect2(r.position, Vector2(r.size.x, 8)), Color(0.50, 0.50, 0.47), 0)
	_fill(Rect2(r.position.x, r.end.y - 8, r.size.x, 8), Color(0.05, 0.05, 0.05), 0)
	return body


func _slab(x0: float, x1: float, top: float, bottom: float, gaps: Array) -> void:
	var x := x0
	for gap in gaps:
		_mass(Rect2(x, top, gap[0] - x, bottom - top))
		x = gap[1]
	if x1 > x:
		_mass(Rect2(x, top, x1 - x, bottom - top))


func _block(r: Rect2) -> StaticBody2D:
	var body := _body(r, false)
	_face(r, "metal", 0)
	return body


# A wall between rooms with a doorway at the floor.
func _doorway(x: float, top: float, bottom: float, gap: float = 260.0) -> void:
	_block(Rect2(x - 18, top, 36, bottom - top - gap))
	_fill(Rect2(x - 30, bottom - gap - 14, 60, 14), Color(0.6, 0.6, 0.56), 1)


func _cover(x: float, y: float) -> void:
	var body := _block(Rect2(x, y - 52, 84, 52))
	body.add_to_group("cover")
	_fill(Rect2(x, y - 52, 84, 8), Color(0.75, 0.6, 0.2), 1)


func _water(x0: float, x1: float, y: float) -> void:
	_fill(Rect2(x0, y - 16, x1 - x0, 16), Color(0.20, 0.42, 0.52, 0.45), 3)
	_fill(Rect2(x0, y - 16, x1 - x0, 3), Color(0.55, 0.8, 0.9, 0.6), 3)


# A grate in a floor with a ladder under it.
func _shaft(x: float, top: float, under: float, bottom: float) -> void:
	var half := Map.HATCH_HALF
	_fill(Rect2(x - half, top, half * 2, under - top), Color(0.06, 0.06, 0.07), -2 if top <= 1280.0 else -10)
	var grate := _grate(Rect2(x - half, top, half * 2, 16))
	var rungs: Array = []
	grate.set_meta("rungs", rungs)
	grate.set_meta("bottom", bottom)
	var tone := Color(0.40, 0.42, 0.45)
	_fill(Rect2(x - 40, top + 16, 9, bottom - top - 16), tone, -1)
	_fill(Rect2(x + 31, top + 16, 9, bottom - top - 16), tone, -1)
	var count := int(ceil((bottom - top) / 120.0))
	var step := (bottom - top) / count
	for i in range(0, count):
		var y := bottom - step * i
		for k in range(1, 4):
			_fill(Rect2(x - 34, y - step * k / 4.0, 68, 5), tone, -1)
		if i > 0:
			rungs.append(_body(Rect2(x - 70, y, 140, 24), true))
			_fill(Rect2(x - 60, y, 120, 9), Color(0.62, 0.52, 0.28), -1)


func _grate(r: Rect2) -> StaticBody2D:
	var body := _body(r, true)
	body.add_to_group("hatch")
	body.set_meta("rect", r)
	_fill(r, Color(0.12, 0.12, 0.12), 2)
	var x := r.position.x + 4.0
	while x < r.end.x - 8.0:
		_fill(Rect2(x, r.position.y + 2, 10, r.size.y - 4), Color(0.85, 0.66, 0.22), 2)
		x += 20.0
	for side in [r.position.x - 10, r.end.x]:
		_fill(Rect2(side, r.position.y - 4, 10, 24), Color(0.85, 0.66, 0.22), 2)
	return body


func _arrow(x: float, y: float, dir: float) -> void:
	var c := Color(0.92, 0.92, 0.85, 0.75)
	_beam(Vector2(x - 26 * dir, y), Vector2(x + 22 * dir, y), 5, c, -15)
	_beam(Vector2(x + 24 * dir, y), Vector2(x + 6 * dir, y - 14), 5, c, -15)
	_beam(Vector2(x + 24 * dir, y), Vector2(x + 6 * dir, y + 14), 5, c, -15)


# ---------- Rings ----------

func _anchor(id: String, ring: Vector2, via: Vector2, land: Vector2, reach: float = 600.0, mount: Vector2 = Vector2.ZERO) -> Node2D:
	var a := Node2D.new()
	a.set_script(AnchorScript)
	a.name = "Ring" + id
	a.position = ring
	a.via = via
	a.land = land
	a.reach = reach
	a.mount = mount
	add_child(a)
	return a


# Ring beside the edge of a ledge. `side` is -1 when the open air is left of the edge.
func _edge_ring(id: String, edge: float, top: float, side: float, reach: float = 600.0) -> Node2D:
	var via := Vector2(edge + side * 44.0, top - 50.0)
	var ring := via + Vector2(0, -70)
	var foot := Vector2(edge - side * 14.0, top)
	_fill(Rect2(foot.x - 5, ring.y - 20, 10, top - ring.y + 20), Color(0.30, 0.32, 0.34), -3)
	_fill(Rect2(minf(foot.x, ring.x) - 5, ring.y - 24, absf(foot.x - ring.x) + 10, 9), Color(0.30, 0.32, 0.34), -3)
	return _anchor(id, ring, via, Vector2(edge - side * 70.0, top - 40.0), reach, ring + Vector2(0, -16))


# Ring over a one-way deck. The hero comes straight up through it.
func _over_ring(id: String, x: float, top: float, ceiling: float, reach: float = 600.0) -> Node2D:
	var ring := Vector2(x, top - 120.0)
	return _anchor(id, ring, Vector2(x, top - 46.0), Vector2(x, top - 40.0), reach, Vector2(x, ceiling))


# Same pull as _over_ring, with the ring hung low on a chain where it can be seen from below.
func _chain_ring(id: String, x: float, top: float, ceiling: float, reach: float, ring_y: float) -> Node2D:
	return _anchor(id, Vector2(x, ring_y), Vector2(x, top - 46.0), Vector2(x, top - 40.0), reach, Vector2(x, ceiling))


func _hang_ring(id: String, via: Vector2, ceiling: float, reach: float = 520.0) -> Node2D:
	var ring := via + Vector2(0, -64)
	var a := _anchor(id, ring, via, via, reach, Vector2(via.x, ceiling))
	a.hangs = true
	return a


# A tall wall crossed only by grappling onto its top.
func _high_wall(id: String, x: float, floor_y: float) -> void:
	var top := floor_y - 340.0
	_block(Rect2(x - 70, top, 140, 340))
	for i in 6:
		_fill(Rect2(x - 70, top + 30 + i * 52, 140, 10), Color(0.75, 0.6, 0.2, 0.5), 1)
	_edge_ring(id + "W", x - 70, top, -1.0, 520.0)
	_edge_ring(id + "E", x + 70, top, 1.0, 520.0)


# ---------- First level ----------

func _build_first() -> void:
	_shaft(Map.ENTRY_X, 1280, C1, F1)
	_sign(Map.ENTRY_X, 1110, "LOWER LEVELS")
	_poly([Vector2(Map.ENTRY_X - 14, 1140), Vector2(Map.ENTRY_X + 14, 1140), Vector2(Map.ENTRY_X, 1158)], Color(0.95, 0.75, 0.3), 6)

	# Lockup cells.
	for i in 5:
		var cx := 6120.0 + i * 220.0
		_fill(Rect2(cx, F1 - 190, 170, 190), Color(0.07, 0.07, 0.08), -18)
		_fill(Rect2(cx - 8, F1 - 200, 186, 12), Color(0.4, 0.41, 0.43), -17)
		for b in 8:
			if i == 2 and b > 2 and b < 6:
				_beam(Vector2(cx + 12 + b * 21, F1 - 188), Vector2(cx + 40 + b * 21, F1 - 110), 5, Color(0.5, 0.52, 0.55), -17)
				continue
			_fill(Rect2(cx + 10 + b * 21, F1 - 188, 5, 188), Color(0.5, 0.52, 0.55), -17)
	_sign(6645, F1 - 240, "Forced open from inside.")
	_arrow(6060, F1 - 230, -1)
	_doorway(6000, C1, F1)
	_doorway(7700, C1, F1)

	# Lower archive and the sealed bulkhead.
	for i in 4:
		var sx := 7760.0 + i * 120.0
		_fill(Rect2(sx, F1 - 200, 96, 200), Color(0.16, 0.15, 0.14), -18)
		for s in 5:
			_fill(Rect2(sx + 6, F1 - 190 + s * 38, 84, 26), Color(0.42, 0.38, 0.30).darkened(0.1 * (s % 2)), -17)
	_block(Rect2(8300, C1, 44, F1 - C1 - 200))
	bulkhead = _locked(Rect2(8300, F1 - 200, 44, 200), "Bulkhead")
	_sign(8150, F1 - 250, "GATE CONTROL. Sealed from inside.")

	# Machine shop.
	for i in 4:
		var mx := 4720.0 + i * 320.0
		_fill(Rect2(mx, F1 - 70, 180, 14), Color(0.45, 0.36, 0.26), -17)
		_fill(Rect2(mx + 10, F1 - 56, 12, 56), Color(0.25, 0.25, 0.27), -17)
		_fill(Rect2(mx + 158, F1 - 56, 12, 56), Color(0.25, 0.25, 0.27), -17)
		_fill(Rect2(mx + 20, F1 - 230, 140, 110), Color(0.30, 0.27, 0.22), -18)
		for t in 6:
			_fill(Rect2(mx + 32 + t * 21, F1 - 215, 6, 30 + (t * 13) % 40), Color(0.62, 0.64, 0.66), -17)
		_fill(Rect2(mx + 110, F1 - 110, 50, 40), Color(0.28, 0.36, 0.40), -17)
	_cover(5300, F1)
	_doorway(4600, C1, F1)

	# Flood lock.
	_disc_big(Vector2(4150, F1 - 200), 150, Color(0.18, 0.20, 0.22), -18)
	_disc_big(Vector2(4150, F1 - 200), 120, Color(0.30, 0.33, 0.35), -18)
	for i in 8:
		var d := Vector2.from_angle(TAU * i / 8.0)
		_beam(Vector2(4150, F1 - 200), Vector2(4150, F1 - 200) + d * 120, 10, Color(0.18, 0.20, 0.22), -17)
	_disc_big(Vector2(4150, F1 - 200), 30, Color(0.6, 0.25, 0.18), -17)
	_doorway(3700, C1, F1)

	# Drain and sump.
	_shaft(Map.DRAIN_X, F1, C2, F2)
	_arrow(3150, F1 - 150, -1)
	_water(1004, 2780, F1)
	_water(3020, 3680, F1)
	for x in [2500.0, 3350.0, 2100.0]:
		_fill(Rect2(x, C1, 40, 300), Color(0.26, 0.30, 0.30), -18)
		_fill(Rect2(x + 8, C1 + 300, 24, F1 - C1 - 300), Color(0.45, 0.7, 0.85, 0.22), -18)
	_deck(1300, 1720, 1700, "metal")
	_hangers(1300, 1720, 1700, C1)
	_over_ring("Sump", 1510, 1700, C1, 520)

	# Deep cache behind a breach seal.
	_mass(Rect2(300, C1, 704, F1 - 160 - C1))
	_fill(Rect2(300, F1 - 160, 660, 160), Color(0.16, 0.13, 0.10), -18)
	_cache("DeepCache", Rect2(300, F1 - 160, 660, 160), "rock")


func _locked(r: Rect2, id: String) -> StaticBody2D:
	var body := _body(r, false)
	body.name = id
	var face := Polygon2D.new()
	face.polygon = PackedVector2Array([Vector2.ZERO, Vector2(r.size.x, 0), r.size, Vector2(0, r.size.y)])
	face.color = Color(0.45, 0.16, 0.13)
	face.z_index = 3
	body.add_child(face)
	var long_side := maxf(r.size.x, r.size.y)
	var k := 12.0
	while k < long_side - 10:
		var stripe := Polygon2D.new()
		var s := Rect2(4, k, r.size.x - 8, 8) if r.size.y > r.size.x else Rect2(k, 4, 10, r.size.y - 8)
		stripe.polygon = PackedVector2Array([s.position, Vector2(s.end.x, s.position.y), s.end, Vector2(s.position.x, s.end.y)])
		stripe.color = Color(0.9, 0.7, 0.25)
		stripe.z_index = 3
		body.add_child(stripe)
		k += 36.0
	return body


func _hangers(x0: float, x1: float, y: float, ceiling: float) -> void:
	for x in [x0 + 16, x1 - 22]:
		_fill(Rect2(x, ceiling, 6, y - ceiling), Color(0.28, 0.29, 0.31), -4)


func _disc_big(c: Vector2, r: float, color: Color, z: int) -> void:
	var pts := []
	for i in 32:
		pts.append(c + Vector2.from_angle(TAU * i / 32.0) * r)
	_poly(pts, color, z)


# ---------- Second level ----------

func _build_second() -> void:
	_high_wall("Bunker", 1570, F2)
	_sign(1850, F2 - 200, "Flood wall. A ring hangs at the top.")
	for i in 3:
		_crate(760 + i * 70, F2, 64)
	_crate(795, F2 - 64, 64)

	for i in 3:
		var c := Vector2(3250 + i * 300, F2 - 170)
		_fill(Rect2(c.x - 110, c.y, 220, 170), Color(0.17, 0.19, 0.21), -18)
		_disc_big(c, 120, Color(0.20, 0.23, 0.26), -18)
		_disc_big(c, 96, Color(0.10, 0.11, 0.12), -18)
		for b in 10:
			var d := Vector2.from_angle(TAU * b / 10.0)
			_poly([c + d * 20, c + d.rotated(0.2) * 92, c + d.rotated(0.6) * 88], Color(0.42, 0.46, 0.5), -17)
		_disc_big(c, 22, Color(0.7, 0.55, 0.25), -17)
	_arrow(3100, F2 - 330, 1)
	_doorway(4100, C2, F2)

	for i in 4:
		var px := 4250.0 + i * 260.0
		_fill(Rect2(px + 50, C2, 30, F2 - C2 - 150), Color(0.25, 0.34, 0.38), -18)
		_fill(Rect2(px, F2 - 160, 130, 160), Color(0.22, 0.32, 0.36), -17)
		_fill(Rect2(px, F2 - 160, 130, 12), Color(0.36, 0.48, 0.52), -17)
		_disc_big(Vector2(px + 65, F2 - 90), 22, Color(0.85, 0.85, 0.8), -16)
		_beam(Vector2(px + 65, F2 - 90), Vector2(px + 78, F2 - 104), 3, Color(0.8, 0.2, 0.15), -16)
	_cover(4700, F2)
	_shaft(Map.PUMP_X, F2, C3, F3)
	_high_wall("Wall", 5960, F2)


func _crate(x: float, y: float, s: float) -> void:
	_fill(Rect2(x, y - s, s, s), Color(0.22, 0.24, 0.17), -17)
	_fill(Rect2(x + 5, y - s + 5, s - 10, s - 10), Color(0.32, 0.34, 0.23), -17)
	_beam(Vector2(x + 6, y - 6), Vector2(x + s - 6, y - s + 6), 6, Color(0.22, 0.24, 0.17), -17)


# ---------- Bottom level ----------

func _build_bottom() -> void:
	# Grotto up on a rock shelf.
	_mass(Rect2(1000, 3240, 720, F3 - 3240))
	_mass(Rect2(1000, C3, 720, 160))
	_fill(Rect2(1000, 3040, 720, 200), Color(0.08, 0.13, 0.16), -18)
	for i in 9:
		var gx := 1040.0 + i * 75.0
		_poly([Vector2(gx, 3240), Vector2(gx + 14, 3240 - 30 - (i * 17) % 40), Vector2(gx + 28, 3240)], Color(0.35, 0.75, 0.85, 0.7), -17)
	_cache("Grotto", Rect2(1000, 3040, 640, 200), "rock")
	_edge_ring("Grotto", 1720, 3240, 1.0, 520)

	# Engineer's den.
	_fill(Rect2(2050, F3 - 170, 520, 170), Color(0.34, 0.27, 0.20), -18)
	_poly([Vector2(2020, F3 - 170), Vector2(2310, F3 - 260), Vector2(2600, F3 - 170)], Color(0.30, 0.27, 0.20), -17)
	_fill(Rect2(2080, F3 - 30, 130, 30), Color(0.40, 0.22, 0.18), -17)
	_fill(Rect2(2085, F3 - 40, 36, 12), Color(0.8, 0.78, 0.7), -17)
	for r in [110, 80, 55, 34]:
		_disc_big(Vector2(2480, F3 - 130), r, Color(1.0, 0.75, 0.4, 0.05), -17)
	_disc_big(Vector2(2480, F3 - 130), 12, Color(1.0, 0.85, 0.5), -16)
	_fill(Rect2(2320, F3 - 20, 60, 20), Color(0.35, 0.28, 0.2), -5)
	var eng: Node2D = load("res://scenes/crew.tscn").instantiate()
	eng.name = "Engineer"
	eng.slot = 2
	eng.position = Vector2(2250, F3 - 40)
	add_child(eng)
	_sign(2250, F3 - 140, "ENGINEER")

	# Ore gallery timbers and rails.
	var x := 3000.0
	while x < 4750.0:
		_fill(Rect2(x, F3 - 300, 22, 300), Color(0.30, 0.22, 0.15), -18)
		_fill(Rect2(x + 280, F3 - 300, 22, 300), Color(0.30, 0.22, 0.15), -18)
		_fill(Rect2(x - 20, F3 - 320, 342, 24), Color(0.34, 0.25, 0.17), -18)
		x += 460.0
	_fill(Rect2(2900, F3 - 6, 1900, 6), Color(0.45, 0.45, 0.48), -5)
	for cx in [3450.0, 4550.0]:
		_poly([Vector2(cx, F3 - 80), Vector2(cx + 120, F3 - 80), Vector2(cx + 104, F3 - 20), Vector2(cx + 16, F3 - 20)], Color(0.36, 0.26, 0.2), -16)
		_disc(Vector2(cx + 30, F3 - 14), 12, Color(0.1, 0.1, 0.1), -16)
		_disc(Vector2(cx + 90, F3 - 14), 12, Color(0.1, 0.1, 0.1), -16)
	_cover(4000, F3)
	_arrow(4650, F3 - 150, -1)
	_deck(3300, 4500, 3240, "metal")
	_hangers(3300, 4500, 3240, C3)
	_over_ring("OreW", 3380, 3240, C3, 520)
	_over_ring("OreE", 4420, 3240, C3, 520)

	# Cistern.
	for i in 4:
		var cx := 4900.0 + i * 360.0
		_fill(Rect2(cx, C3, 60, F3 - C3), Color(0.24, 0.26, 0.27, 0.8), -18)
	_water(4800, 8000, F3)

	# Boiler room.
	_doorway(8000, C3, F3)
	for i in 3:
		var bx := 8250.0 + i * 420.0
		_fill(Rect2(bx + 80, C3, 40, 400), Color(0.25, 0.22, 0.2), -18)
		_fill(Rect2(bx, F3 - 320, 200, 320), Color(0.36, 0.22, 0.16), -17)
		_disc_big(Vector2(bx + 100, F3 - 320), 100, Color(0.36, 0.22, 0.16), -17)
		for b in 4:
			_fill(Rect2(bx, F3 - 300 + b * 70, 200, 8), Color(0.22, 0.14, 0.1), -17)
		_fill(Rect2(bx + 60, F3 - 90, 80, 50), Color(1.0, 0.5, 0.15), -16)
		for r in [100, 75, 55]:
			_disc_big(Vector2(bx + 100, F3 - 65), r, Color(1.0, 0.5, 0.15, 0.06), -16)


# ---------- The way back up ----------

func _build_climb_out() -> void:
	# The spillway is one tall space through both lower levels.
	var gap := Rect2(CHASM_W, F2, CHASM_E - CHASM_W, C3 - F2)
	_fill(gap, STONE, -22)
	_tex(gap, ROCK, Color(0.6, 0.62, 0.62), -22, 0.9)
	_fill(gap, Color(0.04, 0.05, 0.06, 0.42), -22)
	for i in 5:
		_fill(Rect2(6700 + i * 210, C2 + 40, 50 + (i % 2) * 30, F3 - C2 - 40), Color(0.45, 0.7, 0.85, 0.10), -18)
	_fill(Rect2(CHASM_W, C2 + 20, CHASM_E - CHASM_W, 30), Color(0.3, 0.32, 0.34), -17)

	# Climb the west wall of the chasm.
	_mass(Rect2(CHASM_W - 60, C3, 60, 480))
	_block(Rect2(CHASM_W, 3200, 200, 40))
	_beam(Vector2(CHASM_W, 3340), Vector2(CHASM_W + 150, 3240), 14, Color(0.25, 0.26, 0.28), -3)
	_edge_ring("Climb", CHASM_W + 200, 3200, 1.0, 560)
	_edge_ring("SpillW", CHASM_W, F2, 1.0, 560)
	_hang_ring("Hang1", Map.NODES["hang1"], C2 + 40, 640)
	_hang_ring("Hang2", Map.NODES["hang2"], C2 + 40, 640)
	_edge_ring("SpillE", CHASM_E, F2, -1.0, 560)
	_sign(7000, F3 - 200, "Too high to jump. Rings run up the west wall.")

	# Lift shaft.
	_doorway(8200, C2, F2)
	_fill(Rect2(LIFT_W, F1, EAST - LIFT_W, C2 - F1), Color(0.10, 0.11, 0.12), -22)
	_fill(Rect2(LIFT_W, C1, EAST - LIFT_W, F2 - C1), Color(0.10, 0.11, 0.12, 0.6), -16)
	for rx in [LIFT_W + 20, EAST - 30]:
		_fill(Rect2(rx, C1, 10, F2 - C1), Color(0.35, 0.36, 0.38), -15)
	_fill(Rect2(9400, C1, 4, 700), Color(0.5, 0.5, 0.5), -15)
	_block(Rect2(9420, 2420, 180, 40))
	_edge_ring("LiftMid", 9420, 2420, -1.0, 560)
	_edge_ring("LiftTop", LIFT_W, F1, 1.0, 560)

	# Gate Control.
	_fill(Rect2(8860, F1 - 260, 240, 150), Color(0.08, 0.10, 0.12), -17)
	for i in 6:
		_fill(Rect2(8872 + (i % 3) * 74, F1 - 248 + floorf(i / 3.0) * 66, 66, 56), Color(0.2, 0.55, 0.4) if i != 4 else Color(0.75, 0.3, 0.2), -16)
	_poly([Vector2(8880, F1), Vector2(8900, F1 - 70), Vector2(9060, F1 - 70), Vector2(9080, F1)], Color(0.30, 0.32, 0.35), -5)
	_fill(Rect2(8900, F1 - 76, 160, 8), Color(0.6, 0.62, 0.64), -5)

	# Exit hatch up to Records. Locked until the release is taken.
	var h: Array = Map.HATCHES[1]
	_fill(Rect2(h[0], 1280, h[1] - h[0], C1 - 1280), Color(0.06, 0.06, 0.07), -2)
	exit_grate = _grate(Rect2(h[0], 1280, h[1] - h[0], 16))
	exit_grate.remove_from_group("hatch")
	exit_lock = _locked(Rect2(h[0], 1280, h[1] - h[0], 24), "ExitLock")
	exit_anchor = _chain_ring("Exit", Map.EXIT_X, 1280, 1140, 900, 1700)
	_fill(Rect2(h[0] - 10, 1130, h[1] - h[0] + 20, 12), Color(0.30, 0.32, 0.34), -3)
	_fill(Rect2(h[0] - 10, 1130, 10, 150), Color(0.30, 0.32, 0.34), -3)
	_fill(Rect2(h[1], 1130, 10, 150), Color(0.30, 0.32, 0.34), -3)
	exit_anchor.enabled = false
	_sign(Map.EXIT_X, 1736, "Hatch up to Records")


# ---------- High nooks over the old route ----------

func _build_nooks() -> void:
	_nook("Loft", 700, 1260, 860, 40, 860, "rock", 980)
	_cache("Smugglers", Rect2(960, 700, 300, 160), "rock")
	_nook("Falls", 1980, 2540, 720, 40, 2080, "rock", 830)
	_nook("Watch", 5180, 5590, 440, 40, 5270, "metal", 560)
	_nook("Warden", 6440, 7400, 330, 40, 6600, "metal", 450)
	_cache("Warden", Rect2(6900, 170, 500, 160), "steel")


func _nook(id: String, x0: float, x1: float, y: float, ceiling: float, ring_x: float, style: String, ring_y: float) -> void:
	_fill(Rect2(x0, y - 160, x1 - x0, 160), Color(0.12, 0.13, 0.14, 0.85), -12)
	_fill(Rect2(x0 - 10, y - 176, x1 - x0 + 20, 16), Color(0.36, 0.37, 0.38), -11)
	if style == "rock":
		_body(Rect2(x0, y, x1 - x0, 24), true)
		var slab := _poly([Vector2(x0, y), Vector2(x1, y), Vector2(x1 - 30, y + 44), Vector2((x0 + x1) * 0.5, y + 70), Vector2(x0 + 40, y + 42)], Color(0.95, 0.95, 0.85), 0)
		slab.texture = Art.texture(ROCK)
		slab.texture_repeat = CanvasItem.TEXTURE_REPEAT_MIRROR
		_fill(Rect2(x0, y, x1 - x0, 8), Color(0.50, 0.54, 0.36), 0)
	else:
		_deck(x0, x1, y, "metal")
		_hangers(x0, x1, y, ceiling)
	_chain_ring(id, ring_x, y, y + 20, 640, ring_y)
