extends Node2D

const WORLD_WIDTH := 29440.0
const WORLD_HEIGHT := 1440.0
const COMMAND_X := 3840.0
const STATION_X := 4332.0
const HOLDING_X := 5600.0
const RECORDS_X := 7680.0
const MOUNTAIN_X := 10240.0
const CREEK_X := 12800.0
const CABIN_X := 14336.0
const ROAD_X := 15616.0
const YARD_X := 17152.0
const OUTSKIRTS_X := 18688.0
const CITY_X := 20480.0
const ALLEY_X := 22272.0
const LOBBY_X := 24064.0
const OFFICE_X := 25856.0
const EXTRACT_X := 27648.0
const ROAD_GATE_X := 15720.0
const LOBBY_GATE_X := 24120.0
const BLEND := 980.0
const FLOOR_BLEND := 740.0
const GRAYBOX_MOUNTAIN := true
const GRAYBOX_ROUTE := true
const JUMP_HEIGHT := 178.0
const TREE_X := 11520.0
const WOODS_X := 12800.0

@onready var geometry: Node2D = $Geometry


func _ready() -> void:
	_add_backgrounds()
	_build_complex()
	_add_clues()


func _build_complex() -> void:
	# Rock until the command arch, then steel. The change is the gateway, not a faded photo.
	_add_floor(Rect2(0, 1280, COMMAND_X, 160), false)
	_add_floor(Rect2(COMMAND_X, 1280, MOUNTAIN_X - COMMAND_X, 160), true)
	if GRAYBOX_MOUNTAIN:
		# Draw the gray floor under the woods so the walk-out join can fade.
		_add_gray_floor(Rect2(0, 1280, MOUNTAIN_X - FLOOR_BLEND * 0.35, 160))
	_add_woods_floor(Rect2(MOUNTAIN_X, 1280, CITY_X - MOUNTAIN_X, 160))
	_add_city_floor(Rect2(CITY_X, 1280, LOBBY_X - CITY_X, 160))
	_add_building_floor(Rect2(LOBBY_X, 1280, WORLD_WIDTH - LOBBY_X, 160))
	_add_solid(Rect2(0, 0, 40, WORLD_HEIGHT), "res://assets/tile_rock_wall.png")
	_add_solid(Rect2(WORLD_WIDTH - 40, 0, 40, WORLD_HEIGHT), "res://assets/tile_metal_wall.png")
	_add_solid(Rect2(0, 0, COMMAND_X, 40), "res://assets/tile_rock_wall.png")
	_add_solid(Rect2(COMMAND_X, 0, MOUNTAIN_X - COMMAND_X, 40), "res://assets/tile_metal_wall.png")
	_add_solid(Rect2(LOBBY_X, 0, WORLD_WIDTH - LOBBY_X, 40), "res://assets/tile_metal_wall.png")

	_add_arch(1000, "Waterfall Cavern", false)
	_add_arch(2520, "Deep Tunnels", false)
	_add_arch(3630, "Command Complex", true)

	if not GRAYBOX_MOUNTAIN:
		_add_cave_ground()
	# Rock rises out of the floor. Nothing hangs in the cave.
	_add_outcrop(Rect2(420, 1170, 380, 110))
	# Low rock. Stand and you can shoot over it. Crouch and it hides you.
	_add_cover(Rect2(900, 1228, 78, 52))
	_add_cover(Rect2(1880, 1228, 78, 52))
	_add_cover(Rect2(2680, 1228, 78, 52))
	_add_cover(Rect2(4000, 1228, 78, 52))
	_add_outcrop(Rect2(1340, 1180, 240, 100))
	_add_outcrop(Rect2(1560, 1080, 420, 200))
	# A thick balcony grown off the cache rock. The floor path stays open underneath.
	_add_balcony(Rect2(1980, 1080, 260, 90))
	_add_balcony(Rect2(2240, 1040, 140, 130))
	# Step back onto the falls balcony. It sits past the balcony so there is room to stand.
	_add_platform(Rect2(2460, 1180, 140, 26), false)
	_add_outcrop(Rect2(2830, 1180, 240, 100))
	_add_outcrop(Rect2(3340, 1170, 280, 110))
	# A high road through the tunnels. One-way, so the floor path stays open.
	_add_platform(Rect2(2860, 1120, 220, 26), false)
	_add_platform(Rect2(3320, 1000, 240, 26), false)

	# Command decks are bolted to columns, then to the blast wall.
	_add_deck(Rect2(3880, 1180, 180, 26))
	_add_deck(Rect2(4060, 1080, 228, 26))
	# The blast wall stays shut at the floor. A service passage crosses it higher up.
	_add_solid(Rect2(4288, 40, 44, 616), "res://assets/tile_metal_wall.png")
	_add_solid(Rect2(4288, 784, 44, 296), "res://assets/tile_metal_wall.png")
	_add_station()
	_add_mountain_rooms()
	_add_woods()
	_add_city()
	_add_building()
	_add_route_rooms()
	_blend_floors()


func _add_backgrounds() -> void:
	# A filled underlay so a fade never opens onto black.
	var under := Polygon2D.new()
	under.color = Color(0.08, 0.09, 0.08, 1)
	under.polygon = PackedVector2Array([
		Vector2(0, 0),
		Vector2(WORLD_WIDTH, 0),
		Vector2(WORLD_WIDTH, WORLD_HEIGHT),
		Vector2(0, WORLD_HEIGHT),
	])
	under.z_index = -28
	geometry.add_child(under)
	# Rock gives way to steel, then the mountain opens. Each wall fades across the join.
	if GRAYBOX_MOUNTAIN:
		_add_mountain_graybox()
	else:
		var cave_w := COMMAND_X + BLEND * 0.55
		var cave := _make_tiled_sprite("res://assets/tile_rock_wall.png", Vector2(cave_w, 1280.0))
		cave.z_index = -20
		cave.modulate = Color(0.62, 0.64, 0.58)
		geometry.add_child(cave)
		var steel_x := COMMAND_X - BLEND * 0.55
		var steel_w := (MOUNTAIN_X + BLEND) - steel_x
		var steel := _make_tiled_sprite("res://assets/tile_metal_wall.png", Vector2(steel_w, 1280.0))
		steel.position = Vector2(steel_x, 0)
		steel.z_index = -20
		steel.modulate = Color(0.52, 0.54, 0.58)
		_apply_edge_fade(steel, (BLEND * 0.55) / steel_w, 0.0)
		geometry.add_child(steel)
	if GRAYBOX_ROUTE:
		_add_route_graybox()
	else:
		var paintings := [
			["res://assets/bg_exit.png", MOUNTAIN_X - 720.0, TREE_X, Color(0.96, 0.97, 0.94)],
			["res://assets/bg_woods.png", TREE_X, CREEK_X, Color(0.94, 0.96, 0.92)],
			["res://assets/bg_creek_bank.png", CREEK_X, CABIN_X, Color(0.94, 0.96, 0.92)],
			["res://assets/bg_cabin.png", CABIN_X, ROAD_X, Color(0.95, 0.96, 0.93)],
			["res://assets/bg_road.png", ROAD_X, OUTSKIRTS_X, Color(0.95, 0.96, 0.92)],
			["res://assets/bg_outskirts.png", OUTSKIRTS_X, CITY_X, Color(0.96, 0.96, 0.94)],
			["res://assets/bg_city.png", CITY_X, ALLEY_X, Color(1.18, 1.16, 1.12)],
			["res://assets/bg_alley.png", ALLEY_X, LOBBY_X, Color(1.22, 1.18, 1.12)],
		]
		for i in paintings.size():
			var path: String = paintings[i][0]
			var start: float = paintings[i][1]
			var finish: float = paintings[i][2]
			var tint: Color = paintings[i][3]
			# The place behind stays solid. This painting fades in over it, then stays solid for the next join.
			var lead := BLEND
			var trail := 0.0 if i == paintings.size() - 1 else BLEND
			var draw_x := start - lead
			var draw_w := (finish - start) + lead + trail
			var fade_l := lead / draw_w
			_add_painting(path, draw_x, draw_w, 0.0, fade_l, 0.0, tint)
		_add_building_interior()
	_fill_route_ground()
	# Daylight opens as the mountain gives way to the woods, then the alley opens into the lobby.
	_add_wash(MOUNTAIN_X - 1100.0, 1500.0, Color(0.08, 0.09, 0.08, 0.18), false)
	_add_wash(CITY_X - 900.0, 1200.0, Color(0.16, 0.15, 0.13, 0.10), true)
	_add_wash(LOBBY_X - 980.0, 1200.0, Color(0.10, 0.09, 0.08, 0.16), false)


func _add_arch(x: float, title: String, metal: bool) -> void:
	var path := "res://assets/tile_metal_wall.png" if metal else "res://assets/tile_rock_wall.png"
	var tint := Color(0.48, 0.50, 0.54) if metal else Color(0.46, 0.48, 0.44)
	# Short posts and a beam, sitting on the floor, with room to walk under the beam.
	var left_post := _add_solid(Rect2(x, 1160, 34, 120), path, false, Vector2.ZERO, true, tint)
	var right_post := _add_solid(Rect2(x + 156, 1160, 34, 120), path, false, Vector2.ZERO, true, tint)
	var beam := _add_solid(Rect2(x, 1088, 190, 72), path, false, Vector2.ZERO, true, tint)
	left_post.z_index = 3
	right_post.z_index = 3
	beam.z_index = 3
	# The arch is a doorway. Posts and beam stay visible, and the hero walks and shoots through.
	left_post.collision_layer = 0
	right_post.collision_layer = 0
	beam.collision_layer = 0
	var cap_path := "res://assets/ledge_metal.png" if metal else "res://assets/ledge_rock.png"
	var cap := _make_stretch_sprite(cap_path, Vector2(210.0, _shelf_height(cap_path, 210.0)))
	cap.position = Vector2(-10.0, -6.0)
	beam.add_child(cap)
	var label := Label.new()
	label.text = title
	label.position = Vector2(x + 18, 1028)
	label.z_index = 5
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color(0.95, 0.9, 0.7))
	geometry.add_child(label)


func _add_balcony(rect: Rect2) -> void:
	var body := _add_rock_shelf(rect, false)
	body.z_index = 3
	body.add_to_group("ledge")
	body.set_meta("ledge_rect", Rect2(rect.position, Vector2(rect.size.x, 26.0)))
	body.set_meta("metal", false)
	_add_rock_backdrop(rect)


func _add_outcrop(rect: Rect2) -> void:
	var body := _add_rock_shelf(rect, true)
	body.z_index = 3
	body.add_to_group("ledge")
	body.set_meta("ledge_rect", Rect2(rect.position, Vector2(rect.size.x, 26.0)))
	body.set_meta("metal", false)


func _add_cover(rect: Rect2) -> void:
	var body := _add_solid(rect, "res://assets/ledge_rock.png", false, Vector2.ZERO, false)
	body.z_index = 3
	body.add_to_group("cover")
	_dress_rock_mass(body, rect.size, true)
	_add_rock_cap(body, rect.size.x)


func _add_ledge_body(rect: Rect2, metal: bool, one_way: bool) -> StaticBody2D:
	if not metal:
		return _add_rock_shelf(rect, not one_way and rect.size.y > 64.0, one_way)
	var path := "res://assets/ledge_metal.png"
	var body := _add_solid(rect, path, one_way, Vector2.ZERO, false)
	var lip_h := minf(_shelf_height(path, rect.size.x), 78.0)
	body.add_child(_make_stretch_sprite(path, Vector2(rect.size.x, lip_h)))
	return body


func _add_rock_shelf(rect: Rect2, rooted: bool, one_way: bool = false) -> StaticBody2D:
	var body := _add_solid(rect, "res://assets/tile_rock_wall.png", one_way, Vector2.ZERO, false)
	_dress_rock_mass(body, rect.size, rooted)
	_add_rock_cap(body, rect.size.x)
	return body


func _dress_rock_mass(body: StaticBody2D, size: Vector2, rooted: bool) -> void:
	var mass := Polygon2D.new()
	var texture: Texture2D = Art.texture("res://assets/tile_rock_wall.png")
	mass.texture = texture
	mass.color = Color(0.78, 0.80, 0.72)
	mass.polygon = PackedVector2Array([
		Vector2(18, 22),
		Vector2(size.x * 0.12, 4),
		Vector2(size.x * 0.28, 16),
		Vector2(size.x * 0.46, 2),
		Vector2(size.x * 0.63, 14),
		Vector2(size.x * 0.81, 6),
		Vector2(size.x - 8, 20),
		Vector2(size.x + 16, size.y * 0.38),
		Vector2(size.x + 4, size.y * 0.72),
		Vector2(size.x + 22, size.y),
		Vector2(-24, size.y),
		Vector2(-6, size.y * 0.70),
		Vector2(-18, size.y * 0.36),
	])
	if texture:
		var tw := float(texture.get_width())
		var th := float(texture.get_height())
		mass.uv = PackedVector2Array([
			Vector2(12, 16),
			Vector2(tw * 0.12, 2),
			Vector2(tw * 0.28, 12),
			Vector2(tw * 0.46, 0),
			Vector2(tw * 0.63, 10),
			Vector2(tw * 0.81, 4),
			Vector2(tw - 6, 14),
			Vector2(tw + 10, th * 0.38),
			Vector2(tw + 2, th * 0.72),
			Vector2(tw + 14, th),
			Vector2(-16, th),
			Vector2(-4, th * 0.70),
			Vector2(-12, th * 0.36),
		])
	body.add_child(mass)
	if rooted:
		var foot := Polygon2D.new()
		foot.texture = texture
		foot.color = Color(0.70, 0.72, 0.64)
		foot.z_index = -1
		foot.polygon = PackedVector2Array([
			Vector2(-28, size.y - 8),
			Vector2(size.x + 28, size.y - 8),
			Vector2(size.x + 36, size.y + 18),
			Vector2(-36, size.y + 18),
		])
		if texture:
			foot.uv = PackedVector2Array([
				Vector2(0, texture.get_height() * 0.7),
				Vector2(texture.get_width(), texture.get_height() * 0.7),
				Vector2(texture.get_width(), texture.get_height()),
				Vector2(0, texture.get_height()),
			])
		body.add_child(foot)


func _add_rock_backdrop(rect: Rect2) -> void:
	var drop := 1280.0 - rect.end.y
	if drop < 12.0:
		return
	var wall := _make_tiled_sprite("res://assets/tile_rock_wall.png", Vector2(rect.size.x + 36.0, drop + 8.0))
	wall.position = Vector2(rect.position.x - 18.0, rect.end.y - 4.0)
	wall.z_index = -4
	wall.modulate = Color(0.58, 0.60, 0.54)
	geometry.add_child(wall)


func _add_rock_cap(body: StaticBody2D, width: float) -> void:
	var lip_h := 46.0 if width < 280.0 else 52.0
	var lip := _make_stretch_sprite("res://assets/ledge_ridge.png", Vector2(width + 22.0, lip_h))
	lip.position = Vector2(-11, -18)
	body.add_child(lip)
	var shade := Polygon2D.new()
	shade.color = Color(0.04, 0.05, 0.04, 0.45)
	shade.polygon = PackedVector2Array([
		Vector2(6, 8),
		Vector2(width - 4, 8),
		Vector2(width + 2, 20),
		Vector2(0, 20),
	])
	shade.z_index = -1
	body.add_child(shade)


func _add_cave_ground() -> void:
	var cave_ground_w := COMMAND_X + FLOOR_BLEND
	var ground := _make_tiled_sprite("res://assets/tile_cave_ground.png", Vector2(cave_ground_w, 160.0))
	ground.position = Vector2(0, 1280)
	ground.z_index = 0
	ground.modulate = Color(0.78, 0.80, 0.72)
	geometry.add_child(ground)
	var x := 0.0
	var i := 0
	while x < COMMAND_X - 80.0:
		var width := 168.0 + float((i * 29) % 70)
		var height := 34.0 + float(i % 3) * 5.0
		var lip := _make_stretch_sprite("res://assets/ledge_ridge.png", Vector2(width, height))
		lip.position = Vector2(x - 8.0, 1268.0)
		lip.z_index = 0
		lip.modulate = Color(0.86, 0.88, 0.80)
		geometry.add_child(lip)
		x += width * 0.70
		i += 1


func _add_woods() -> void:
	_add_arch(10320, "Tree Line", false)
	_add_arch(12840, "Creek", false)
	_add_arch(14380, "Ranger Cabin", false)
	_add_arch(15420, "Logging Road", false)
	_add_arch(18720, "Outskirts", false)

	_add_woods_ground()
	_add_log_cover(Rect2(10740, 1228, 120, 52))
	_add_log_cover(Rect2(11980, 1228, 120, 52))
	_add_log_cover(Rect2(13340, 1228, 120, 52))
	_add_log_cover(Rect2(14120, 1228, 120, 52))
	_add_log_cover(Rect2(16240, 1228, 120, 52))
	_add_log_cover(Rect2(17680, 1228, 120, 52))
	_add_log_cover(Rect2(19140, 1228, 120, 52))

	# High trail through the woods and along the creek. The floor path stays open.
	_add_earth_deck(Rect2(11620, 1180, 180, 26))
	_add_earth_deck(Rect2(11840, 1080, 200, 26))
	_add_earth_platform(Rect2(12120, 1000, 220, 26))
	_add_earth_platform(Rect2(12440, 1080, 200, 26))
	_add_earth_platform(Rect2(12920, 1000, 240, 26))
	_add_earth_platform(Rect2(13300, 1080, 220, 26))
	_add_earth_platform(Rect2(13680, 1000, 240, 26))
	_add_earth_platform(Rect2(14040, 1080, 200, 26))
	# Creek overlook, off the floor path.
	_add_earth_platform(Rect2(13140, 880, 200, 26))
	_add_earth_platform(Rect2(13420, 800, 220, 26))

	# Climb to the ranger cabin. The key is on the porch.
	_add_cabin_climb()
	var cabin := Label.new()
	cabin.text = "RANGER CABIN"
	cabin.position = Vector2(14840, 930)
	cabin.z_index = 8
	cabin.add_theme_font_size_override("font_size", 14)
	cabin.add_theme_color_override("font_color", Color(0.95, 0.9, 0.7))
	geometry.add_child(cabin)

	# High trail back from the cabin climb toward the creek. The porch roof stays clear.
	_add_earth_platform(Rect2(14320, 880, 180, 26))
	_add_earth_platform(Rect2(14080, 800, 200, 26))
	_add_earth_platform(Rect2(13820, 880, 200, 26))

	# The road gate sits in a short wall. The cabin key opens it.
	_add_solid(Rect2(ROAD_GATE_X, 40, 44, 1040), "res://assets/ledge_wood.png")

	_add_earth_deck(Rect2(17320, 1180, 180, 26))
	_add_earth_deck(Rect2(17540, 1080, 200, 26))
	_add_earth_platform(Rect2(17820, 1000, 220, 26))
	# Timber yard shed. The floor path stays open.
	_add_earth_platform(Rect2(18040, 880, 200, 26))
	_add_earth_platform(Rect2(18280, 800, 220, 26))

	if not GRAYBOX_ROUTE:
		var pines := [
			[10480.0, 420.0], [10920.0, 360.0], [11340.0, 460.0],
			[11780.0, 390.0], [12260.0, 440.0], [12640.0, 350.0],
			[13180.0, 400.0], [13740.0, 470.0], [14220.0, 340.0],
			[15480.0, 380.0], [16040.0, 430.0], [16620.0, 360.0],
			[17080.0, 450.0], [17940.0, 390.0], [18420.0, 420.0],
			[19080.0, 370.0], [19640.0, 440.0], [20120.0, 400.0],
			[20420.0, 260.0], [20640.0, 180.0],
		]
		_add_mouth(MOUNTAIN_X)
		for pine in pines:
			_add_pine(pine[0], pine[1])


func _add_city() -> void:
	_add_arch(20520, "City Street", true)
	_add_arch(22320, "Alley", true)
	if not GRAYBOX_ROUTE:
		_add_door_frame(LOBBY_X - 80.0, "res://assets/tile_metal_wall.png")
	_add_city_cover(Rect2(20840, 1228, 90, 52))
	_add_city_cover(Rect2(21620, 1228, 90, 52))
	_add_city_cover(Rect2(22680, 1228, 90, 52))
	_add_city_cover(Rect2(23440, 1228, 90, 52))

	# Fire escape in the alley. The building key is on the landing.
	_add_deck(Rect2(22520, 1180, 180, 26))
	_add_deck(Rect2(22720, 1080, 180, 26))
	_add_deck(Rect2(22520, 980, 180, 26))
	_add_deck(Rect2(22700, 980, 420, 28))
	_add_solid(Rect2(23100, 820, 28, 160), "res://assets/tile_metal_wall.png")
	_add_solid(Rect2(22700, 800, 428, 24), "res://assets/tile_metal_wall.png")
	var escape := Label.new()
	escape.text = "FIRE ESCAPE"
	escape.position = Vector2(22820, 930)
	escape.z_index = 8
	escape.add_theme_font_size_override("font_size", 14)
	escape.add_theme_color_override("font_color", Color(0.95, 0.9, 0.7))
	geometry.add_child(escape)

	_add_platform(Rect2(23240, 880, 180, 26), true)
	_add_platform(Rect2(23460, 800, 200, 26), true)

	# A street-level climb. The floor path stays open.
	_add_deck(Rect2(20940, 1180, 180, 26))
	_add_deck(Rect2(21140, 1080, 200, 26))
	_add_platform(Rect2(21400, 1000, 220, 26), true)


func _add_building() -> void:
	_add_arch(24280, "Lobby", true)
	_add_arch(25900, "Offices", true)
	_add_arch(27700, "Extract", true)
	_add_building_props()
	_add_cover_metal(Rect2(24480, 1228, 78, 52))
	_add_cover_metal(Rect2(26240, 1228, 78, 52))
	_add_cover_metal(Rect2(28080, 1228, 78, 52))

	# Climb from the lobby to the offices.
	_add_interior_deck(Rect2(24640, 1180, 180, 26))
	_add_interior_deck(Rect2(24840, 1080, 180, 26))
	_add_interior_deck(Rect2(24640, 980, 180, 26))
	_add_interior_deck(Rect2(24820, 980, 560, 28))
	_add_solid(Rect2(25360, 820, 28, 160), "res://assets/tile_office_wall.png")
	_add_solid(Rect2(24820, 800, 568, 24), "res://assets/tile_office_wall.png")
	var offices := Label.new()
	offices.text = "OFFICES"
	offices.position = Vector2(25000, 930)
	offices.z_index = 8
	offices.add_theme_font_size_override("font_size", 14)
	offices.add_theme_color_override("font_color", Color(0.95, 0.9, 0.7))
	geometry.add_child(offices)

	# Stairwell back down toward the lobby, then the extract floor.
	_add_interior_deck(Rect2(26480, 1180, 180, 26))
	_add_interior_deck(Rect2(26680, 1080, 180, 26))
	_add_interior_platform(Rect2(26920, 1000, 220, 26))
	_add_interior_deck(Rect2(27180, 880, 200, 26))
	_add_interior_deck(Rect2(28320, 1180, 180, 26))
	_add_interior_deck(Rect2(28520, 1080, 200, 26))

	# The lobby gate sits in a short wall. The building key opens it.
	_add_solid(Rect2(LOBBY_GATE_X, 40, 44, 1040), "res://assets/tile_metal_wall.png")


func _add_city_floor(rect: Rect2) -> void:
	var body := _add_solid(rect, "res://assets/tile_city_walk.png", false, Vector2.ZERO, false)
	var ground := _make_tiled_sprite("res://assets/tile_city_walk.png", Vector2(rect.size.x + FLOOR_BLEND * 2.0, rect.size.y))
	ground.position = Vector2(-FLOOR_BLEND, 0)
	_apply_edge_fade(ground, (FLOOR_BLEND * 2.0) / (rect.size.x + FLOOR_BLEND * 2.0), FLOOR_BLEND / (rect.size.x + FLOOR_BLEND * 2.0))
	body.add_child(ground)


func _add_building_floor(rect: Rect2) -> void:
	var body := _add_solid(rect, "res://assets/tile_building_floor.png", false, Vector2.ZERO, false)
	var ground := _make_tiled_sprite("res://assets/tile_building_floor.png", Vector2(rect.size.x + FLOOR_BLEND, rect.size.y))
	ground.position = Vector2(-FLOOR_BLEND, 0)
	ground.modulate = Color(0.82, 0.82, 0.84)
	_apply_edge_fade(ground, (FLOOR_BLEND * 2.0) / (rect.size.x + FLOOR_BLEND), 0.0)
	body.add_child(ground)


func _add_city_cover(rect: Rect2) -> void:
	var body := _add_solid(rect, "res://assets/tile_metal_wall.png", false, Vector2.ZERO, false)
	body.z_index = 3
	body.add_to_group("cover")
	var crate := _make_tiled_sprite("res://assets/ledge_wood.png", rect.size)
	crate.modulate = Color(0.55, 0.42, 0.32)
	body.add_child(crate)


func _add_cover_metal(rect: Rect2) -> void:
	var body := _add_solid(rect, "res://assets/tile_metal_wall.png", false, Vector2.ZERO, true, Color(0.42, 0.44, 0.48))
	body.z_index = 3
	body.add_to_group("cover")
	var lip := _make_stretch_sprite("res://assets/ledge_metal.png", Vector2(rect.size.x, minf(_shelf_height("res://assets/ledge_metal.png", rect.size.x), 36.0)))
	lip.position = Vector2(0, -8)
	body.add_child(lip)


func _add_painting(path: String, x: float, width: float, y: float = 0.0, fade_left: float = 0.0, fade_right: float = 0.0, tint: Color = Color.WHITE) -> void:
	# Tile at the painting's own aspect so a place keeps its real proportions.
	var painting := _make_tiled_sprite(path, Vector2(width, 1280.0))
	painting.position = Vector2(x, y)
	painting.z_index = -20
	painting.modulate = tint
	if fade_left > 0.0 or fade_right > 0.0:
		_apply_edge_fade(painting, fade_left, fade_right)
	geometry.add_child(painting)


func _fill_route_ground() -> void:
	_fill_ground(0.0, COMMAND_X + FLOOR_BLEND, "res://assets/tile_cave_ground.png", Color(0.78, 0.80, 0.72), 0.0, 0.0)
	_fill_ground(COMMAND_X - FLOOR_BLEND, (MOUNTAIN_X - COMMAND_X) + FLOOR_BLEND * 2.0, "res://assets/tile_metal_floor.png", Color(0.82, 0.84, 0.86), (FLOOR_BLEND * 2.0) / ((MOUNTAIN_X - COMMAND_X) + FLOOR_BLEND * 2.0), FLOOR_BLEND / ((MOUNTAIN_X - COMMAND_X) + FLOOR_BLEND * 2.0))
	_fill_ground(MOUNTAIN_X - FLOOR_BLEND, (CITY_X - MOUNTAIN_X) + FLOOR_BLEND * 2.0, "res://assets/tile_woods_ground.png", Color(0.70, 0.64, 0.50), (FLOOR_BLEND * 2.0) / ((CITY_X - MOUNTAIN_X) + FLOOR_BLEND * 2.0), FLOOR_BLEND / ((CITY_X - MOUNTAIN_X) + FLOOR_BLEND * 2.0))
	_fill_ground(CITY_X - FLOOR_BLEND, (LOBBY_X - CITY_X) + FLOOR_BLEND * 2.0, "res://assets/tile_city_walk.png", Color.WHITE, (FLOOR_BLEND * 2.0) / ((LOBBY_X - CITY_X) + FLOOR_BLEND * 2.0), FLOOR_BLEND / ((LOBBY_X - CITY_X) + FLOOR_BLEND * 2.0))
	_fill_ground(LOBBY_X - FLOOR_BLEND, (WORLD_WIDTH - LOBBY_X) + FLOOR_BLEND, "res://assets/tile_building_floor.png", Color(0.88, 0.88, 0.90), (FLOOR_BLEND * 2.0) / ((WORLD_WIDTH - LOBBY_X) + FLOOR_BLEND), 0.0)


func _fill_ground(x: float, width: float, path: String, tint: Color, fade_left: float, fade_right: float) -> void:
	var ground := _make_tiled_sprite(path, Vector2(width, 160.0))
	ground.position = Vector2(x, 1280.0)
	ground.z_index = -1
	ground.modulate = tint
	if fade_left > 0.0 or fade_right > 0.0:
		_apply_edge_fade(ground, fade_left, fade_right)
	geometry.add_child(ground)


func _blend_floors() -> void:
	# Each join keeps the floor behind solid, then the next floor fades in across a long overlap.
	_fade_floor(MOUNTAIN_X - FLOOR_BLEND, FLOOR_BLEND * 2.0, "res://assets/tile_woods_ground.png", Color(0.70, 0.64, 0.50), true)
	_fade_floor(CITY_X - FLOOR_BLEND, FLOOR_BLEND * 2.0, "res://assets/tile_city_walk.png", Color.WHITE, true)
	_fade_floor(LOBBY_X - FLOOR_BLEND, FLOOR_BLEND * 2.0, "res://assets/tile_building_floor.png", Color(0.88, 0.88, 0.90), true)
	_add_floor_crossfade(MOUNTAIN_X - FLOOR_BLEND * 1.6, FLOOR_BLEND * 2.8, Color(0.28, 0.29, 0.30, 1), Color(0.42, 0.36, 0.26, 1))
	_add_floor_crossfade(CITY_X - FLOOR_BLEND * 1.6, FLOOR_BLEND * 2.8, Color(0.42, 0.36, 0.26, 1), Color(0.46, 0.46, 0.44, 1))
	_add_floor_crossfade(LOBBY_X - FLOOR_BLEND * 1.6, FLOOR_BLEND * 2.8, Color(0.46, 0.46, 0.44, 1), Color(0.40, 0.39, 0.38, 1))
	_add_wash(ROAD_X - 640.0, 1280.0, Color(0.18, 0.16, 0.12, 0.12), true)
	_add_wash(LOBBY_X - 720.0, 1440.0, Color(0.12, 0.11, 0.10, 0.14), true)


func _add_floor_crossfade(x: float, width: float, from_color: Color, to_color: Color) -> void:
	var steps := 36
	var slice := width / float(steps)
	for i in steps:
		var t := float(i) / float(steps - 1)
		t = t * t * (3.0 - 2.0 * t)
		var band := Polygon2D.new()
		band.color = from_color.lerp(to_color, t)
		band.color.a = 0.88
		var left := x + slice * float(i)
		band.polygon = PackedVector2Array([
			Vector2(left, 1280.0),
			Vector2(left + slice + 1.0, 1280.0),
			Vector2(left + slice + 1.0, 1440.0),
			Vector2(left, 1440.0),
		])
		band.z_index = 2
		geometry.add_child(band)


func _add_floor_wash(x: float, width: float, color: Color) -> void:
	var image := Image.create(96, 4, false, Image.FORMAT_RGBA8)
	for i in 96:
		var t := float(i) / 95.0
		t = t * t * (3.0 - 2.0 * t)
		var alpha := color.a * (1.0 - absf(t * 2.0 - 1.0))
		for y in 4:
			image.set_pixel(i, y, Color(color.r, color.g, color.b, alpha))
	var wash := Sprite2D.new()
	wash.texture = ImageTexture.create_from_image(image)
	wash.centered = false
	wash.scale = Vector2(width / 96.0, 160.0 / 4.0)
	wash.position = Vector2(x, 1280.0)
	wash.z_index = 2
	geometry.add_child(wash)


func _fade_floor(x: float, width: float, path: String, tint: Color, fade_in: bool) -> void:
	var plate := _make_tiled_sprite(path, Vector2(width, 160.0))
	plate.position = Vector2(x, 1280.0)
	plate.z_index = 1
	plate.modulate = tint
	_apply_edge_fade(plate, 1.0 if fade_in else 0.0, 0.0 if fade_in else 1.0)
	geometry.add_child(plate)


func _apply_edge_fade(sprite: Sprite2D, fade_left: float, fade_right: float) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/edge_fade.gdshader")
	mat.set_shader_parameter("fade_left", fade_left)
	mat.set_shader_parameter("fade_right", fade_right)
	mat.set_shader_parameter("uv_span", _uv_span(sprite))
	sprite.material = mat


func _uv_span(sprite: Sprite2D) -> float:
	# Region sprites report UV across the tiled region, not 0 to 1 across the drawn rect.
	if sprite.texture == null or sprite.texture.get_width() == 0:
		return 1.0
	if sprite.region_enabled:
		return maxf(sprite.region_rect.size.x / float(sprite.texture.get_width()), 0.0001)
	return 1.0


func _add_wash(x: float, width: float, color: Color, fade_in: bool) -> void:
	var image := Image.create(96, 4, false, Image.FORMAT_RGBA8)
	for i in 96:
		var t := float(i) / 95.0
		t = t * t * (3.0 - 2.0 * t)
		var alpha := color.a * (t if fade_in else 1.0 - t)
		for y in 4:
			image.set_pixel(i, y, Color(color.r, color.g, color.b, alpha))
	var wash := Sprite2D.new()
	wash.texture = ImageTexture.create_from_image(image)
	wash.centered = false
	wash.scale = Vector2(width / 96.0, 1280.0 / 4.0)
	wash.position = Vector2(x, 0.0)
	wash.z_index = -12
	geometry.add_child(wash)


func _add_mouth(x: float) -> void:
	var left := _make_tiled_sprite("res://assets/tile_rock_wall.png", Vector2(118.0, 640.0))
	left.position = Vector2(x - 168.0, 640.0)
	left.z_index = -1
	left.modulate = Color(0.42, 0.44, 0.40)
	_apply_edge_fade(left, 0.35, 0.18)
	geometry.add_child(left)
	var cap := _make_stretch_sprite("res://assets/ledge_rock.png", Vector2(280.0, 56.0))
	cap.position = Vector2(x - 196.0, 618.0)
	cap.z_index = -1
	geometry.add_child(cap)
	var right := _make_tiled_sprite("res://assets/tile_rock_wall.png", Vector2(72.0, 280.0))
	right.position = Vector2(x + 48.0, 1000.0)
	right.z_index = -1
	right.modulate = Color(0.40, 0.42, 0.38)
	_apply_edge_fade(right, 0.22, 0.40)
	geometry.add_child(right)
	var lip := _make_stretch_sprite("res://assets/ledge_rock.png", Vector2(240.0, 42.0))
	lip.position = Vector2(x - 40.0, 1248.0)
	lip.z_index = 0
	lip.modulate = Color(0.70, 0.66, 0.52)
	geometry.add_child(lip)


func _add_door_frame(x: float, path: String) -> void:
	var left := _make_tiled_sprite(path, Vector2(36.0, 340.0))
	left.position = Vector2(x, 940.0)
	left.z_index = -1
	left.modulate = Color(0.46, 0.48, 0.52)
	geometry.add_child(left)
	var right := _make_tiled_sprite(path, Vector2(36.0, 340.0))
	right.position = Vector2(x + 188.0, 940.0)
	right.z_index = -1
	right.modulate = Color(0.46, 0.48, 0.52)
	geometry.add_child(right)
	var beam := _make_tiled_sprite(path, Vector2(224.0, 42.0))
	beam.position = Vector2(x, 898.0)
	beam.z_index = -1
	beam.modulate = Color(0.50, 0.52, 0.56)
	geometry.add_child(beam)
	var wall := _make_tiled_sprite("res://assets/tile_metal_wall.png", Vector2(220.0, 520.0))
	wall.position = Vector2(x - 250.0, 760.0)
	wall.z_index = -2
	wall.modulate = Color(0.28, 0.29, 0.32)
	_apply_edge_fade(wall, 0.55, 0.20)
	geometry.add_child(wall)


func _add_building_interior() -> void:
	var wall_x := LOBBY_X - BLEND
	var wall_w := WORLD_WIDTH - wall_x
	var wall := _make_tiled_sprite("res://assets/tile_office_wall.png", Vector2(wall_w, 1280.0))
	wall.position = Vector2(wall_x, 0.0)
	wall.z_index = -20
	wall.modulate = Color(0.90, 0.88, 0.84)
	_apply_edge_fade(wall, BLEND / wall_w, 0.0)
	geometry.add_child(wall)
	# A continuous plaster face hides the panel seams in the wall tile.
	_add_fade_band(LOBBY_X - BLEND, WORLD_WIDTH - (LOBBY_X - BLEND), 118.0, 862.0, Color(0.70, 0.68, 0.64, 0.92), BLEND)
	_add_fade_band(LOBBY_X - BLEND, WORLD_WIDTH - (LOBBY_X - BLEND), 0.0, 118.0, Color(0.78, 0.78, 0.76, 1), BLEND)
	_add_fade_band(LOBBY_X - BLEND, WORLD_WIDTH - (LOBBY_X - BLEND), 980.0, 12.0, Color(0.42, 0.40, 0.38, 1), BLEND)
	_add_fade_band(LOBBY_X - BLEND, WORLD_WIDTH - (LOBBY_X - BLEND), 992.0, 270.0, Color(0.46, 0.44, 0.42, 1), BLEND)
	var x := LOBBY_X + 60.0
	while x < WORLD_WIDTH - 80.0:
		var lamp := Polygon2D.new()
		lamp.color = Color(0.96, 0.95, 0.88, 0.95)
		lamp.polygon = PackedVector2Array([
			Vector2(x, 36),
			Vector2(x + 72, 36),
			Vector2(x + 72, 52),
			Vector2(x, 52),
		])
		lamp.z_index = -17
		geometry.add_child(lamp)
		var seam := Polygon2D.new()
		seam.color = Color(0.62, 0.62, 0.60, 0.7)
		seam.polygon = PackedVector2Array([
			Vector2(x + 108, 0),
			Vector2(x + 112, 0),
			Vector2(x + 112, 118),
			Vector2(x + 108, 118),
		])
		seam.z_index = -17
		geometry.add_child(seam)
		x += 220.0
	_add_fade_band(LOBBY_X - BLEND, WORLD_WIDTH - (LOBBY_X - BLEND), 1254.0, 26.0, Color(0.28, 0.27, 0.26, 1), BLEND)


func _add_building_props() -> void:
	# A soldier is 100 pixels tall. Doors stand taller than that. Desks sit at the waist.
	_add_window(24320.0)
	_add_prop("res://assets/prop_desk.png", 24640.0, 132.0, 52.0)
	_add_prop("res://assets/prop_chair.png", 24770.0, 36.0, 54.0)
	_add_prop("res://assets/prop_plant.png", 24840.0, 36.0, 74.0)
	_add_prop("res://assets/prop_door.png", 25120.0, 72.0, 168.0)
	_add_window(25480.0)
	_add_window(25740.0)
	_add_prop("res://assets/prop_office_desk.png", 26020.0, 124.0, 48.0)
	_add_prop("res://assets/prop_chair.png", 26150.0, 36.0, 54.0)
	_add_prop("res://assets/prop_door.png", 26480.0, 72.0, 168.0)
	_add_window(26880.0)
	_add_prop("res://assets/prop_office_desk.png", 27280.0, 124.0, 48.0)
	_add_prop("res://assets/prop_chair.png", 27410.0, 36.0, 54.0)
	_add_prop("res://assets/prop_plant.png", 27840.0, 36.0, 74.0)
	_add_prop("res://assets/prop_door.png", 28320.0, 72.0, 168.0)
	_add_window(28680.0)
	_add_prop("res://assets/prop_desk.png", 28940.0, 132.0, 52.0)


func _add_window(x: float) -> void:
	var frame := Polygon2D.new()
	frame.color = Color(0.22, 0.23, 0.25, 1)
	frame.polygon = PackedVector2Array([
		Vector2(x, 1048),
		Vector2(x + 92, 1048),
		Vector2(x + 92, 1168),
		Vector2(x, 1168),
	])
	frame.z_index = -8
	geometry.add_child(frame)
	var glass := Polygon2D.new()
	glass.color = Color(0.55, 0.64, 0.70, 1)
	glass.polygon = PackedVector2Array([
		Vector2(x + 8, 1056),
		Vector2(x + 84, 1056),
		Vector2(x + 84, 1160),
		Vector2(x + 8, 1160),
	])
	glass.z_index = -7
	geometry.add_child(glass)
	var mullion := Polygon2D.new()
	mullion.color = Color(0.22, 0.23, 0.25, 1)
	mullion.polygon = PackedVector2Array([
		Vector2(x + 44, 1056),
		Vector2(x + 48, 1056),
		Vector2(x + 48, 1160),
		Vector2(x + 44, 1160),
	])
	mullion.z_index = -6
	geometry.add_child(mullion)


func _add_prop(path: String, x: float, width: float, height: float) -> void:
	var prop := _make_stretch_sprite(path, Vector2(width, height))
	prop.position = Vector2(x, 1280.0 - height)
	prop.z_index = -7
	geometry.add_child(prop)


func _add_woods_floor(rect: Rect2) -> void:
	var body := _add_solid(rect, "res://assets/tile_woods_ground.png", false, Vector2.ZERO, false)
	var ground := _make_tiled_sprite("res://assets/tile_woods_ground.png", Vector2(rect.size.x + FLOOR_BLEND * 2.0, rect.size.y))
	ground.position = Vector2(-FLOOR_BLEND, 0)
	ground.modulate = Color(0.70, 0.64, 0.50)
	_apply_edge_fade(ground, (FLOOR_BLEND * 2.0) / (rect.size.x + FLOOR_BLEND * 2.0), FLOOR_BLEND / (rect.size.x + FLOOR_BLEND * 2.0))
	body.add_child(ground)


func _add_woods_ground() -> void:
	var x := MOUNTAIN_X + 180.0
	var i := 0
	while x < CITY_X - FLOOR_BLEND * 0.55:
		var width := 150.0 + float((i * 23) % 60)
		var lip := _make_stretch_sprite("res://assets/tile_woods_ground.png", Vector2(width, 22.0 + float(i % 3) * 3.0))
		lip.position = Vector2(x - 6.0, 1270.0)
		lip.z_index = 0
		lip.modulate = Color(0.72, 0.66, 0.50)
		geometry.add_child(lip)
		x += width * 0.72
		i += 1


func _add_log_cover(rect: Rect2) -> void:
	var body := _add_solid(rect, "res://assets/cover_log.png", false, Vector2.ZERO, false)
	body.z_index = 3
	body.add_to_group("cover")
	var log := _make_stretch_sprite("res://assets/cover_log.png", Vector2(rect.size.x + 18.0, rect.size.y + 10.0))
	log.position = Vector2(-9, -8)
	body.add_child(log)


func _add_pine(x: float, height: float) -> void:
	var texture: Texture2D = Art.texture("res://assets/tree_pine.png")
	if texture == null:
		return
	var tree := Sprite2D.new()
	tree.texture = texture
	tree.centered = false
	var scale_factor := height / float(texture.get_height())
	tree.scale = Vector2(scale_factor, scale_factor)
	tree.position = Vector2(x, 1280.0 - height)
	tree.z_index = -8
	tree.modulate = Color(0.82, 0.86, 0.78)
	geometry.add_child(tree)


func _add_wood_deck(rect: Rect2) -> void:
	_add_wood_platform(rect)


func _add_wood_post(x: float, top: float, bottom: float) -> void:
	var post := _make_tiled_sprite("res://assets/ledge_wood.png", Vector2(28.0, bottom - top))
	post.position = Vector2(x, top)
	post.z_index = -2
	post.modulate = Color(0.62, 0.52, 0.40)
	geometry.add_child(post)


func _add_wood_platform(rect: Rect2, one_way: bool = true) -> void:
	var body := _add_solid(rect, "res://assets/ledge_wood.png", one_way, Vector2.ZERO, false)
	var lip_h := minf(_shelf_height("res://assets/ledge_wood.png", rect.size.x), 72.0)
	body.add_child(_make_stretch_sprite("res://assets/ledge_wood.png", Vector2(rect.size.x, lip_h)))
	var beam := _make_tiled_sprite("res://assets/ledge_wood.png", Vector2(rect.size.x + 8.0, 40.0))
	beam.position = Vector2(-4.0, 16.0)
	beam.modulate = Color(0.48, 0.38, 0.28)
	beam.z_index = -1
	body.add_child(beam)
	if rect.size.x >= 400.0:
		var mass := _make_tiled_sprite("res://assets/ledge_wood.png", Vector2(rect.size.x, 88.0))
		mass.position = Vector2(0.0, 28.0)
		mass.modulate = Color(0.42, 0.34, 0.26)
		mass.z_index = -2
		body.add_child(mass)
	if rect.position.y < 1200.0:
		_add_wood_post(rect.position.x + 18.0, rect.position.y + rect.size.y, 1280.0)
		_add_wood_post(rect.end.x - 40.0, rect.position.y + rect.size.y, 1280.0)
		if rect.size.x >= 400.0:
			_add_wood_post(rect.position.x + rect.size.x * 0.5 - 14.0, rect.position.y + rect.size.y, 1280.0)
	body.add_to_group("ledge")
	body.set_meta("ledge_rect", rect)
	body.set_meta("metal", false)


func _add_cabin_climb() -> void:
	_add_wood_deck(Rect2(14520, 1180, 180, 36))
	_add_wood_deck(Rect2(14720, 1080, 180, 36))
	_add_wood_deck(Rect2(14520, 980, 180, 36))
	_add_wood_deck(Rect2(14700, 980, 560, 40))
	_add_solid(Rect2(15240, 820, 36, 160), "res://assets/ledge_wood.png")
	_add_solid(Rect2(14700, 792, 576, 32), "res://assets/ledge_wood.png")
	var porch := Polygon2D.new()
	porch.color = Color(0.40, 0.32, 0.24, 1)
	porch.polygon = PackedVector2Array([
		Vector2(14700, 1020),
		Vector2(15260, 1020),
		Vector2(15260, 1188),
		Vector2(14700, 1188),
	])
	porch.z_index = -3
	geometry.add_child(porch)
	_add_wood_post(14718.0, 1020.0, 1280.0)
	_add_wood_post(14960.0, 1020.0, 1280.0)
	_add_wood_post(15210.0, 1020.0, 1280.0)


func _add_earth_deck(rect: Rect2) -> void:
	_add_earth_platform(rect, true)
	var drop := 1280.0 - rect.end.y
	if drop > 8.0:
		var bank := _make_tiled_sprite("res://assets/tile_rock_wall.png", Vector2(rect.size.x + 28.0, drop + 10.0))
		bank.position = Vector2(rect.position.x - 14.0, rect.end.y - 4.0)
		bank.z_index = -3
		bank.modulate = Color(0.52, 0.48, 0.38)
		geometry.add_child(bank)


func _add_earth_platform(rect: Rect2, one_way: bool = true) -> void:
	var body := _add_solid(rect, "res://assets/tile_rock_wall.png", one_way, Vector2.ZERO, false)
	var mass := _make_tiled_sprite("res://assets/tile_rock_wall.png", Vector2(rect.size.x + 24.0, 58.0))
	mass.position = Vector2(-12.0, 4.0)
	mass.modulate = Color(0.58, 0.54, 0.42)
	mass.z_index = -1
	body.add_child(mass)
	var dirt := _make_tiled_sprite("res://assets/tile_woods_ground.png", Vector2(rect.size.x + 16.0, 22.0))
	dirt.position = Vector2(-8.0, -2.0)
	dirt.modulate = Color(0.70, 0.64, 0.48)
	body.add_child(dirt)
	var cap := _make_stretch_sprite("res://assets/ledge_ridge.png", Vector2(rect.size.x + 20.0, 34.0))
	cap.position = Vector2(-10.0, -16.0)
	cap.modulate = Color(0.78, 0.76, 0.62)
	body.add_child(cap)
	body.add_to_group("ledge")
	body.set_meta("ledge_rect", rect)
	body.set_meta("metal", false)


func _add_interior_deck(rect: Rect2) -> void:
	_add_interior_platform(rect)
	if rect.position.y < 1200.0:
		_add_column(rect.position.x + 18.0, rect.position.y + rect.size.y, 1280.0)
		_add_column(rect.end.x - 30.0, rect.position.y + rect.size.y, 1280.0)


func _add_interior_platform(rect: Rect2) -> void:
	var body := _add_solid(rect, "res://assets/tile_building_floor.png", true, Vector2.ZERO, false)
	var slab := _make_tiled_sprite("res://assets/tile_building_floor.png", Vector2(rect.size.x, 36.0))
	slab.modulate = Color(0.86, 0.86, 0.88)
	body.add_child(slab)
	var lip := Polygon2D.new()
	lip.color = Color(0.32, 0.31, 0.30, 1)
	lip.polygon = PackedVector2Array([
		Vector2(0, 28),
		Vector2(rect.size.x, 28),
		Vector2(rect.size.x, 40),
		Vector2(0, 40),
	])
	body.add_child(lip)
	body.add_to_group("ledge")
	body.set_meta("ledge_rect", rect)
	body.set_meta("metal", true)


func _add_fade_band(x: float, width: float, y: float, height: float, color: Color, fade_left: float) -> void:
	var steps := 10
	var slice := fade_left / float(steps)
	for i in steps:
		var band := Polygon2D.new()
		var alpha := color.a * float(i + 1) / float(steps)
		band.color = Color(color.r, color.g, color.b, alpha)
		var left := x + slice * float(i)
		band.polygon = PackedVector2Array([
			Vector2(left, y),
			Vector2(left + slice + 1.0, y),
			Vector2(left + slice + 1.0, y + height),
			Vector2(left, y + height),
		])
		band.z_index = -17
		geometry.add_child(band)
	var solid := Polygon2D.new()
	solid.color = color
	solid.polygon = PackedVector2Array([
		Vector2(x + fade_left, y),
		Vector2(x + width, y),
		Vector2(x + width, y + height),
		Vector2(x + fade_left, y + height),
	])
	solid.z_index = -17
	geometry.add_child(solid)


func _add_floor(rect: Rect2, metal: bool) -> void:
	var wall := "res://assets/tile_metal_wall.png" if metal else "res://assets/tile_cave_ground.png"
	var tint := Color(0.32, 0.34, 0.38) if metal else Color(0.78, 0.80, 0.72)
	var body := _add_solid(rect, wall, false, Vector2.ZERO, false)
	if metal:
		body.add_child(_make_matched_wall(wall, rect.size, tint))
		var plate := _make_tiled_sprite("res://assets/tile_metal_floor.png", Vector2(rect.size.x + FLOOR_BLEND * 2.0, 160.0))
		plate.position = Vector2(-FLOOR_BLEND, 0)
		plate.modulate = Color(0.82, 0.84, 0.86)
		_apply_edge_fade(plate, (FLOOR_BLEND * 2.0) / (rect.size.x + FLOOR_BLEND * 2.0), FLOOR_BLEND / (rect.size.x + FLOOR_BLEND * 2.0))
		body.add_child(plate)
	else:
		var ground := _make_tiled_sprite(wall, Vector2(rect.size.x + FLOOR_BLEND, rect.size.y))
		ground.modulate = tint
		body.add_child(ground)


func _add_clues() -> void:
	_add_clue(Vector2(70, 1120), "Locked medkit. Scatter Gun opens it.")
	_add_clue(Vector2(860, 1120), "SMG is up the falls")
	_add_clue(Vector2(1120, 1068), "Crew beacon. They called from here.")
	_add_clue(Vector2(1680, 1008), "SMG")
	_add_clue(Vector2(3920, 1120), "Scatter Gun breaks the blast door")
	_add_clue(Vector2(4180, 1120), "Crew is held past this door")
	_add_clue(Vector2(2920, 1076), "High road. Scout drone, any gun.")
	_add_clue(Vector2(3000, 1204), "Sentry gun. Any weapon brings it down.")
	_add_clue(Vector2(4380, 1120), "Station hall. Crew held deeper.")
	_add_clue(Vector2(4860, 820), "Stores above. Service passage left.")
	_add_clue(Vector2(5160, 900), "Stores. Medkit and scatter ammo.")
	_add_clue(Vector2(3180, 700), "Drop to the Deep Tunnels.")
	_add_clue(Vector2(5720, 1120), "Holding. The crew is here.")
	_add_clue(Vector2(2460, 980), "Scatter Gun opens the tunnel cache.")
	_add_clue(Vector2(7720, 1120), "Records. Armory release opens the walk-out.")
	_add_clue(Vector2(8120, 820), "Armory above. Return passage right.")
	_add_clue(Vector2(8460, 900), "Armory. Take the release.")
	_add_clue(Vector2(5880, 560), "Drop to the holding floor.")
	_add_clue(Vector2(9320, 1120), "Walk-out gate. Needs the armory release.")
	_add_clue(Vector2(10340, 1120), "The mountain opens into the woods.")
	_add_clue(Vector2(11640, 1120), "High trail. SMG ammo is up here.")
	_add_clue(Vector2(12920, 1120), "Creek bank. The ranger cabin is ahead.")
	_add_clue(Vector2(13640, 960), "High trail cache. Scatter ammo.")
	_add_clue(Vector2(14440, 1120), "Ranger cabin. The key opens the road gate.")
	_add_clue(Vector2(14880, 900), "Cabin key")
	_add_clue(Vector2(15540, 1120), "Road gate. Needs the cabin key.")
	_add_clue(Vector2(17240, 1120), "Timber yard. The town is further on.")
	_add_clue(Vector2(17780, 960), "Yard cache. SMG ammo.")
	_add_clue(Vector2(18840, 1120), "Outskirts. The city street is ahead.")
	_add_clue(Vector2(20600, 1120), "City street. The building is past the alley.")
	_add_clue(Vector2(22400, 1120), "Alley. The building key is up the fire escape.")
	_add_clue(Vector2(22880, 900), "Building key")
	_add_clue(Vector2(23920, 1120), "Lobby gate. Needs the building key.")
	_add_clue(Vector2(24840, 900), "Offices above. Extract is deeper in.")
	_add_clue(Vector2(27840, 1120), "Extract. The crew comes out when the route is clear.")
	_add_clue(Vector2(13160, 840), "Creek overlook. Scatter ammo is up here.")
	_add_clue(Vector2(18060, 840), "Yard shed. SMG ammo is up here.")
	_add_clue(Vector2(27190, 840), "Office records. A cache sits above the stair.")
	_add_clue(Vector2(6180, 1120), "The crew stays here. Clear the route out.")
	_add_clue(Vector2(8680, 860), "This release opens the mountain. The road is still locked.")
	_add_clue(Vector2(14940, 860), "Cabin log. The building key was taken into the city.")
	_add_clue(Vector2(21420, 960), "Street cache. SMG ammo.")
	_add_clue(Vector2(24740, 1120), "Lobby. The crew is still in the mountain.")


func _add_clue(at: Vector2, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.position = at
	label.z_index = 6
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color(0.96, 0.9, 0.62))
	geometry.add_child(label)


func _add_station() -> void:
	_add_arch(4380, "Station Hall", true)
	_add_arch(5680, "Holding", true)
	_add_cover(Rect2(5000, 1228, 78, 52))
	_add_cover(Rect2(5900, 1228, 78, 52))

	# Climb from the station hall to the stores and the service passage.
	# Keep the climb clear of the Station Hall arch beam.
	_add_deck(Rect2(4640, 1180, 180, 26))
	_add_deck(Rect2(4840, 1080, 180, 26))
	_add_deck(Rect2(4640, 980, 180, 26))
	_add_deck(Rect2(4840, 880, 200, 26))
	_add_deck(Rect2(5060, 980, 160, 26))

	# Stores sit off the climb, with a floor, a back wall, and a low roof.
	_add_deck(Rect2(5140, 980, 400, 28))
	_add_solid(Rect2(5520, 820, 28, 160), "res://assets/tile_metal_wall.png")
	_add_solid(Rect2(5140, 800, 408, 24), "res://assets/tile_metal_wall.png")
	var stores := Label.new()
	stores.text = "STORES"
	stores.position = Vector2(5280, 930)
	stores.z_index = 8
	stores.add_theme_font_size_override("font_size", 14)
	stores.add_theme_color_override("font_color", Color(0.95, 0.9, 0.7))
	geometry.add_child(stores)

	# High passage back to the tunnels. The left end drops. The right end meets the climb.
	_add_solid(Rect2(2980, 760, 2140, 24), "res://assets/tile_metal_platform.png", true, Vector2.ZERO, true, Color(0.72, 0.74, 0.78))
	_add_solid(Rect2(2980, 632, 2140, 24), "res://assets/tile_metal_wall.png", false, Vector2.ZERO, true, Color(0.42, 0.44, 0.48))
	_add_platform(Rect2(5000, 760, 160, 24), true)

	# Holding room decks, then the walk-out floor.
	_add_deck(Rect2(6040, 1180, 200, 26))
	_add_deck(Rect2(6280, 1080, 200, 26))
	_add_deck(Rect2(7000, 1180, 180, 26))
	_add_records()


func _add_records() -> void:
	_add_arch(7760, "Records", true)
	_add_arch(9280, "Walk-out", true)
	_add_cover(Rect2(7920, 1228, 78, 52))
	_add_cover(Rect2(9000, 1228, 78, 52))

	# Climb to the armory, clear of the Records arch.
	_add_deck(Rect2(8040, 1180, 180, 26))
	_add_deck(Rect2(8240, 1080, 180, 26))
	_add_deck(Rect2(8040, 980, 180, 26))
	_add_deck(Rect2(8220, 980, 620, 28))
	_add_solid(Rect2(8820, 820, 28, 160), "res://assets/tile_metal_wall.png")
	_add_solid(Rect2(8220, 800, 628, 24), "res://assets/tile_metal_wall.png")
	var armory := Label.new()
	armory.text = "ARMORY"
	armory.position = Vector2(8560, 930)
	armory.z_index = 8
	armory.add_theme_font_size_override("font_size", 14)
	armory.add_theme_color_override("font_color", Color(0.95, 0.9, 0.7))
	geometry.add_child(armory)

	# Return passage back to the station hall. The left end drops.
	_add_solid(Rect2(5820, 640, 3380, 24), "res://assets/tile_metal_platform.png", true, Vector2.ZERO, true, Color(0.72, 0.74, 0.78))
	_add_solid(Rect2(5820, 512, 3380, 24), "res://assets/tile_metal_wall.png", false, Vector2.ZERO, true, Color(0.42, 0.44, 0.48))
	# Climb to the return passage, clear of the armory roof and the Records floor climb.
	_add_deck(Rect2(9000, 1180, 180, 26))
	_add_deck(Rect2(9000, 1080, 180, 26))
	_add_deck(Rect2(9000, 980, 180, 26))
	_add_deck(Rect2(9000, 880, 180, 26))
	_add_platform(Rect2(9000, 760, 160, 24), true)
	_add_platform(Rect2(9000, 640, 160, 24), true)

	# The walk-out gate sits in a short wall. The release opens it.
	_add_solid(Rect2(9480, 40, 44, 1040), "res://assets/tile_metal_wall.png")


func _add_deck(rect: Rect2) -> void:
	_add_platform(rect, true)
	_add_column(rect.position.x + 16.0, rect.position.y + rect.size.y, 1280.0)
	_add_column(rect.end.x - 28.0, rect.position.y + rect.size.y, 1280.0)


func _add_column(x: float, top: float, bottom: float) -> void:
	var column := _make_tiled_sprite("res://assets/tile_metal_wall.png", Vector2(18.0, bottom - top))
	column.position = Vector2(x, top)
	column.z_index = -2
	column.modulate = Color(0.72, 0.74, 0.78)
	geometry.add_child(column)


func _add_platform(rect: Rect2, metal: bool) -> void:
	var body := _add_ledge_body(rect, metal, true)
	if not metal:
		var under := _make_tiled_sprite("res://assets/tile_rock_wall.png", Vector2(rect.size.x * 0.86, 28.0))
		under.position = Vector2(rect.size.x * 0.07, rect.size.y - 4.0)
		under.modulate = Color(0.50, 0.52, 0.46)
		under.z_index = -1
		body.add_child(under)
	body.add_to_group("ledge")
	body.set_meta("ledge_rect", rect)
	body.set_meta("metal", metal)


func _add_solid(rect: Rect2, texture_path: String, one_way: bool = false, visual_size: Vector2 = Vector2.ZERO, add_visual: bool = true, tint: Color = Color.WHITE) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = rect.position
	body.collision_layer = 1
	body.collision_mask = 0

	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	shape.shape = rectangle
	shape.position = rect.size * 0.5
	shape.one_way_collision = one_way
	body.add_child(shape)

	if add_visual:
		var draw_size := visual_size if visual_size != Vector2.ZERO else rect.size
		var sprite := _make_tiled_sprite(texture_path, draw_size)
		sprite.modulate = tint
		body.add_child(sprite)
	geometry.add_child(body)
	return body


func _dress_ledge(body: StaticBody2D, rect: Rect2, metal: bool) -> void:
	var path := "res://assets/tile_metal_platform.png" if metal else "res://assets/tile_cave_ledge.png"
	var visual_height := 62.0 if not metal else 56.0
	var body_sprite := _make_tiled_sprite(path, Vector2(rect.size.x, visual_height))
	body_sprite.modulate = Color(0.96, 0.97, 0.94) if not metal else Color(0.94, 0.95, 0.97)
	body.add_child(body_sprite)

	var shadow := Polygon2D.new()
	shadow.color = Color(0.01, 0.02, 0.02, 0.42)
	shadow.polygon = PackedVector2Array([
		Vector2(10, visual_height - 4),
		Vector2(rect.size.x - 6, visual_height - 4),
		Vector2(rect.size.x + 4, visual_height + 10),
		Vector2(16, visual_height + 10),
	])
	shadow.z_index = -1
	body.add_child(shadow)

	var underside := Polygon2D.new()
	underside.color = Color(0.08, 0.09, 0.08, 0.55) if not metal else Color(0.06, 0.07, 0.08, 0.6)
	underside.polygon = PackedVector2Array([
		Vector2(2, visual_height - 6),
		Vector2(rect.size.x - 2, visual_height - 6),
		Vector2(rect.size.x - 8, visual_height + 3),
		Vector2(8, visual_height + 3),
	])
	body.add_child(underside)


func _make_rock_support(path: String, size: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	var texture: Texture2D = Art.texture(path)
	sprite.texture = texture
	sprite.centered = false
	sprite.region_enabled = true
	if texture == null:
		return sprite
	var region := Rect2(texture.get_width() * 0.08, texture.get_height() * 0.30, texture.get_width() * 0.84, texture.get_height() * 0.40)
	sprite.region_rect = region
	sprite.scale = Vector2(size.x / region.size.x, size.y / region.size.y)
	return sprite


func _make_matched_wall(path: String, size: Vector2, tint: Color) -> Sprite2D:
	var sprite := Sprite2D.new()
	var texture: Texture2D = Art.texture(path)
	sprite.texture = texture
	sprite.centered = false
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.region_enabled = true
	sprite.modulate = tint
	sprite.position = Vector2(0, -24)
	if texture == null:
		return sprite
	var scale_factor := 1280.0 / float(texture.get_height())
	sprite.scale = Vector2(scale_factor, scale_factor)
	sprite.region_rect = Rect2(0, 0, size.x / scale_factor, (size.y + 24.0) / scale_factor)
	return sprite


func _shelf_height(path: String, width: float) -> float:
	var texture: Texture2D = Art.texture(path)
	if texture == null or texture.get_width() == 0:
		return 48.0
	return width * float(texture.get_height()) / float(texture.get_width())


func _make_cap_tile(path: String, size: Vector2, cap_ratio: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	var texture: Texture2D = Art.texture(path)
	sprite.texture = texture
	sprite.centered = false
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.region_enabled = true
	if texture == null:
		return sprite
	var cap_h := maxf(float(texture.get_height()) * cap_ratio, 1.0)
	var scale_factor := size.y / cap_h
	sprite.scale = Vector2(scale_factor, scale_factor)
	sprite.region_rect = Rect2(0, 0, size.x / scale_factor, cap_h)
	return sprite


func _add_route_graybox() -> void:
	var rooms := [
		[MOUNTAIN_X, TREE_X, Color(0.24, 0.28, 0.22), "TREE LINE"],
		[TREE_X, WOODS_X, Color(0.22, 0.26, 0.21), "WOODS TRAIL"],
		[WOODS_X, CABIN_X, Color(0.21, 0.25, 0.24), "CREEK"],
		[CABIN_X, ROAD_X, Color(0.26, 0.24, 0.20), "RANGER CABIN"],
		[ROAD_X, YARD_X, Color(0.25, 0.23, 0.20), "LOGGING ROAD"],
		[YARD_X, OUTSKIRTS_X, Color(0.24, 0.23, 0.21), "TIMBER YARD"],
		[OUTSKIRTS_X, CITY_X, Color(0.23, 0.24, 0.23), "OUTSKIRTS"],
		[CITY_X, ALLEY_X, Color(0.22, 0.23, 0.26), "CITY STREET"],
		[ALLEY_X, LOBBY_X, Color(0.20, 0.21, 0.24), "ALLEY"],
		[LOBBY_X, OFFICE_X, Color(0.26, 0.25, 0.24), "LOBBY"],
		[OFFICE_X, EXTRACT_X, Color(0.25, 0.25, 0.27), "OFFICES"],
		[EXTRACT_X, WORLD_WIDTH, Color(0.24, 0.26, 0.25), "EXTRACT"],
	]
	for room in rooms:
		_add_gray_room(room[0], room[1], room[2], room[3])
	_add_gray_room(10540.0, 10820.0, Color(0.28, 0.30, 0.24), "TREE CACHE", 900.0, 1006.0)
	_add_gray_room(13140.0, 13640.0, Color(0.26, 0.28, 0.24), "CREEK OVERLOOK", 740.0, 826.0)
	_add_gray_room(14700.0, 15260.0, Color(0.30, 0.26, 0.20), "CABIN PORCH", 792.0, 1020.0)
	_add_gray_room(16280.0, 16540.0, Color(0.28, 0.26, 0.22), "ROAD DECK", 900.0, 1006.0)
	_add_gray_room(18040.0, 18500.0, Color(0.27, 0.25, 0.21), "YARD SHED", 740.0, 826.0)
	_add_gray_room(21780.0, 22060.0, Color(0.24, 0.25, 0.28), "STREET ROOF", 820.0, 906.0)
	_add_gray_room(22700.0, 23140.0, Color(0.24, 0.24, 0.28), "FIRE ESCAPE", 792.0, 1020.0)
	_add_gray_room(24820.0, 25380.0, Color(0.28, 0.27, 0.26), "OFFICE FLOOR", 792.0, 1020.0)
	_add_gray_room(27180.0, 27380.0, Color(0.27, 0.26, 0.25), "OFFICE RECORDS", 820.0, 906.0)
	_add_gray_room(28680.0, 28960.0, Color(0.26, 0.28, 0.26), "EXTRACT LOFT", 900.0, 1006.0)


func _add_mountain_graybox() -> void:
	var rooms := [
		[0.0, 1280.0, Color(0.22, 0.24, 0.22), "CAVE MOUTH"],
		[1280.0, 2560.0, Color(0.20, 0.23, 0.24), "WATERFALL CAVERN"],
		[2560.0, 3840.0, Color(0.18, 0.20, 0.22), "DEEP TUNNELS"],
		[3840.0, 4332.0, Color(0.24, 0.25, 0.28), "COMMAND"],
		[4332.0, 5600.0, Color(0.26, 0.27, 0.30), "STATION HALL"],
		[5600.0, 7680.0, Color(0.25, 0.24, 0.26), "HOLDING"],
		[7680.0, 9200.0, Color(0.23, 0.24, 0.27), "RECORDS"],
		[9200.0, 10240.0, Color(0.28, 0.28, 0.26), "WALK-OUT"],
	]
	for room in rooms:
		_add_gray_room(room[0], room[1], room[2], room[3])
	_add_gray_room(3040.0, 3520.0, Color(0.30, 0.28, 0.24), "BARRACKS", 780.0, 880.0)
	_add_gray_room(6440.0, 6960.0, Color(0.30, 0.26, 0.24), "CELLS", 980.0, 1080.0)


func _add_gray_floor(rect: Rect2) -> void:
	var floor := Polygon2D.new()
	floor.color = Color(0.34, 0.35, 0.33)
	floor.polygon = PackedVector2Array([
		Vector2(rect.position.x, rect.position.y),
		Vector2(rect.end.x, rect.position.y),
		Vector2(rect.end.x, rect.end.y),
		Vector2(rect.position.x, rect.end.y),
	])
	floor.z_index = -1
	geometry.add_child(floor)


func _add_gray_room(x0: float, x1: float, color: Color, title: String, top: float = 40.0, floor_y: float = 1280.0) -> void:
	var room := Polygon2D.new()
	room.color = color
	room.polygon = PackedVector2Array([
		Vector2(x0, top),
		Vector2(x1, top),
		Vector2(x1, floor_y),
		Vector2(x0, floor_y),
	])
	room.z_index = -20
	geometry.add_child(room)
	var ceiling := Polygon2D.new()
	ceiling.color = color.darkened(0.25)
	ceiling.polygon = PackedVector2Array([
		Vector2(x0, top),
		Vector2(x1, top),
		Vector2(x1, top + 18.0),
		Vector2(x0, top + 18.0),
	])
	ceiling.z_index = -18
	geometry.add_child(ceiling)
	var floor := Polygon2D.new()
	floor.color = color.lightened(0.12)
	floor.polygon = PackedVector2Array([
		Vector2(x0, floor_y),
		Vector2(x1, floor_y),
		Vector2(x1, minf(floor_y + 80.0, WORLD_HEIGHT)),
		Vector2(x0, minf(floor_y + 80.0, WORLD_HEIGHT)),
	])
	floor.z_index = -1
	geometry.add_child(floor)
	var label := Label.new()
	label.text = title
	label.position = Vector2(x0 + 24.0, top + 28.0)
	label.z_index = 8
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color(0.86, 0.88, 0.82))
	geometry.add_child(label)


func _add_mountain_rooms() -> void:
	if not GRAYBOX_MOUNTAIN:
		return
	# Door gaps keep the floor path and the high passages open.
	# Door gaps stay taller than a jump. A 160 pixel opening catches the hero in the air.
	_add_room_divider(1280.0, [[980.0, 1280.0]])
	_add_room_divider(2560.0, [[980.0, 1280.0]])
	_add_room_divider(3840.0, [[980.0, 1280.0], [656.0, 784.0]])
	_add_room_divider(5600.0, [[980.0, 1280.0]])
	_add_room_divider(7680.0, [[980.0, 1280.0], [536.0, 664.0]])
	_add_room_divider(9200.0, [[980.0, 1280.0], [536.0, 664.0]])

	# Barracks sit above the tunnel high road. The jump from that road is inside JUMP_HEIGHT.
	_add_deck(Rect2(3080, 1180, 160, 26))
	_add_deck(Rect2(3260, 1080, 160, 26))
	_add_platform(Rect2(3080, 980, 180, 26), true)
	_add_solid(Rect2(3040, 880, 480, 24), "res://assets/tile_metal_wall.png", false, Vector2.ZERO, true, Color(0.46, 0.44, 0.40))
	_add_clue(Vector2(3120, 840), "Barracks. SMG ammo is here.")

	# Tunnel cache sits above the floor. The Scatter Gun is further on, so the floor stays open.
	_add_platform(Rect2(2588, 1120, 120, 26), false)
	_add_clue(Vector2(2592, 1068), "Tunnel cache. Scatter Gun opens it.")

	# Holding cells sit above the holding floor. The crew stays in the room below.
	_add_deck(Rect2(6480, 1180, 160, 26))
	_add_solid(Rect2(6440, 1080, 520, 24), "res://assets/tile_metal_wall.png", false, Vector2.ZERO, true, Color(0.46, 0.42, 0.38))
	_add_clue(Vector2(6520, 1040), "Holding cells. Scatter ammo is here.")
	_add_clue(Vector2(3360, 840), "Breach charge. Opens sealed rooms.")

	# Sealed side rooms. A breach charge opens them, including rooms already walked.
	_add_platform(Rect2(48, 1180, 90, 26), false)
	_add_platform(Rect2(36, 1080, 120, 26), false)
	_add_clue(Vector2(40, 1008), "Survey room. Sealed until a breach charge.")

	_add_platform(Rect2(1420, 980, 140, 26), false)
	_add_platform(Rect2(1400, 900, 300, 26), false)
	_add_clue(Vector2(1420, 860), "Falls gallery. Sealed until a breach charge.")

	_add_platform(Rect2(3920, 980, 150, 26), false)
	_add_platform(Rect2(3900, 900, 280, 26), false)
	_add_clue(Vector2(3920, 860), "Radio room. Sealed until a breach charge.")

	_add_platform(Rect2(7860, 980, 150, 26), false)
	_add_platform(Rect2(7840, 900, 280, 26), false)
	_add_clue(Vector2(7860, 860), "File room. Sealed until a breach charge.")


func _add_route_rooms() -> void:
	if not GRAYBOX_ROUTE:
		return
	# Door gaps stay taller than a jump. High gaps keep the trail, porch, and fire escape open.
	_add_room_divider(MOUNTAIN_X, [[980.0, 1280.0]])
	_add_room_divider(TREE_X, [[980.0, 1280.0]])
	_add_room_divider(WOODS_X, [[980.0, 1280.0], [840.0, 1140.0]])
	_add_room_divider(CABIN_X, [[980.0, 1280.0], [680.0, 940.0], [840.0, 1140.0]])
	_add_room_divider(ROAD_X, [[980.0, 1280.0]])
	_add_room_divider(YARD_X, [[980.0, 1280.0]])
	_add_room_divider(OUTSKIRTS_X, [[980.0, 1280.0]])
	_add_room_divider(CITY_X, [[980.0, 1280.0]])
	_add_room_divider(ALLEY_X, [[980.0, 1280.0], [840.0, 1060.0]])
	_add_room_divider(LOBBY_X, [[980.0, 1280.0]])
	_add_room_divider(OFFICE_X, [[980.0, 1280.0], [840.0, 1040.0]])
	_add_room_divider(EXTRACT_X, [[980.0, 1280.0]])

	# Hidden caches sit off the floor path.
	_add_earth_deck(Rect2(10540, 1180, 160, 26))
	_add_earth_deck(Rect2(10720, 1080, 160, 26))
	_add_earth_platform(Rect2(10560, 980, 220, 26))
	_add_clue(Vector2(10580, 940), "Tree cache. Ammo is here.")

	_add_earth_deck(Rect2(16280, 1180, 160, 26))
	_add_earth_deck(Rect2(16460, 1080, 160, 26))
	_add_earth_platform(Rect2(16300, 980, 220, 26))
	_add_clue(Vector2(16320, 940), "Road deck. Ammo is here.")

	_add_deck(Rect2(21620, 980, 180, 26))
	_add_platform(Rect2(21820, 880, 220, 26), true)
	_add_clue(Vector2(21840, 840), "Street roof. Ammo is here.")

	_add_interior_platform(Rect2(28680, 980, 240, 26))
	_add_clue(Vector2(28700, 940), "Extract loft. Ammo is here.")


func _add_room_divider(x: float, gaps: Array) -> void:
	var y := 40.0
	var ordered := gaps.duplicate()
	ordered.sort_custom(func(a, b): return a[0] < b[0])
	for gap in ordered:
		var gap_top: float = gap[0]
		var gap_bottom: float = gap[1]
		if gap_bottom <= y:
			continue
		if gap_top - y > 8.0:
			_add_solid(Rect2(x, y, 36, gap_top - y), "res://assets/tile_metal_wall.png", false, Vector2.ZERO, true, Color(0.62, 0.64, 0.66))
		y = maxf(y, gap_bottom)
	if 1280.0 - y > 8.0:
		_add_solid(Rect2(x, y, 36, 1280.0 - y), "res://assets/tile_metal_wall.png", false, Vector2.ZERO, true, Color(0.62, 0.64, 0.66))
	var lintel := Polygon2D.new()
	lintel.color = Color(0.72, 0.74, 0.70)
	lintel.polygon = PackedVector2Array([
		Vector2(x - 18.0, 964.0),
		Vector2(x + 54.0, 964.0),
		Vector2(x + 54.0, 980.0),
		Vector2(x - 18.0, 980.0),
	])
	lintel.z_index = 2
	geometry.add_child(lintel)


func _make_stretch_sprite(path: String, size: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	var texture: Texture2D = Art.texture(path)
	sprite.texture = texture
	sprite.centered = false
	if texture == null:
		return sprite
	sprite.scale = Vector2(size.x / float(texture.get_width()), size.y / float(texture.get_height()))
	return sprite


func _make_tiled_sprite(path: String, size: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	var texture: Texture2D = Art.texture(path)
	sprite.texture = texture
	sprite.centered = false
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.region_enabled = true
	if texture == null:
		return sprite
	var tile_w := float(texture.get_width())
	var tile_h := float(texture.get_height())
	if size.x >= size.y:
		var scale_factor := size.y / tile_h
		sprite.scale = Vector2(scale_factor, scale_factor)
		sprite.region_rect = Rect2(0, 0, size.x / scale_factor, tile_h)
	else:
		var scale_factor := size.x / tile_w
		sprite.scale = Vector2(scale_factor, scale_factor)
		sprite.region_rect = Rect2(0, 0, tile_w, size.y / scale_factor)
	return sprite
