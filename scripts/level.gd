extends Node2D

const WORLD_WIDTH := 10240.0
const WORLD_HEIGHT := 1440.0
const COMMAND_X := 3840.0
const STATION_X := 4332.0
const HOLDING_X := 5600.0
const RECORDS_X := 7680.0

@onready var geometry: Node2D = $Geometry


func _ready() -> void:
	_add_backgrounds()
	_build_complex()
	_add_clues()


func _build_complex() -> void:
	# Rock until the command arch, then steel. The change is the gateway, not a faded photo.
	_add_floor(Rect2(0, 1280, COMMAND_X, 160), false)
	_add_floor(Rect2(COMMAND_X, 1280, WORLD_WIDTH - COMMAND_X, 160), true)
	_add_solid(Rect2(0, 0, 40, WORLD_HEIGHT), "res://assets/tile_rock_wall.png")
	_add_solid(Rect2(WORLD_WIDTH - 40, 0, 40, WORLD_HEIGHT), "res://assets/tile_metal_wall.png")
	_add_solid(Rect2(0, 0, COMMAND_X, 40), "res://assets/tile_rock_wall.png")
	_add_solid(Rect2(COMMAND_X, 0, WORLD_WIDTH - COMMAND_X, 40), "res://assets/tile_metal_wall.png")

	_add_arch(1000, "Waterfall Cavern", false)
	_add_arch(2520, "Deep Tunnels", false)
	_add_arch(3630, "Command Complex", true)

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
	_add_outcrop(Rect2(2780, 1180, 260, 100))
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


func _add_backgrounds() -> void:
	# One rock wall the whole way through the cave. Steel starts at the command arch.
	var cave := _make_tiled_sprite("res://assets/tile_rock_wall.png", Vector2(COMMAND_X, 1280.0))
	cave.z_index = -20
	cave.modulate = Color(0.34, 0.36, 0.34)
	geometry.add_child(cave)
	var steel := _make_tiled_sprite("res://assets/tile_metal_wall.png", Vector2(WORLD_WIDTH - COMMAND_X, 1280.0))
	steel.position = Vector2(COMMAND_X, 0)
	steel.z_index = -20
	steel.modulate = Color(0.32, 0.34, 0.38)
	geometry.add_child(steel)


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
	label.position = Vector2(x + 18, 1058)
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
	mass.color = Color(0.62, 0.64, 0.58)
	var inset := 10.0 if rooted else 6.0
	mass.polygon = PackedVector2Array([
		Vector2(4, 8),
		Vector2(size.x * 0.18, 2),
		Vector2(size.x * 0.52, 10),
		Vector2(size.x * 0.84, 0),
		Vector2(size.x - 2, 12),
		Vector2(size.x - inset, size.y),
		Vector2(inset, size.y),
		Vector2(0, size.y * 0.42),
	])
	if texture:
		mass.uv = PackedVector2Array([
			Vector2(0, 0),
			Vector2(texture.get_width() * 0.18, 0),
			Vector2(texture.get_width() * 0.52, 8),
			Vector2(texture.get_width() * 0.84, 0),
			Vector2(texture.get_width(), 10),
			Vector2(texture.get_width() - 8, texture.get_height()),
			Vector2(8, texture.get_height()),
			Vector2(0, texture.get_height() * 0.42),
		])
	body.add_child(mass)


func _add_rock_cap(body: StaticBody2D, width: float) -> void:
	var lip_h := minf(_shelf_height("res://assets/ledge_rock.png", width), 64.0)
	var lip := _make_stretch_sprite("res://assets/ledge_rock.png", Vector2(width + 16.0, lip_h))
	lip.position = Vector2(-8, -10)
	body.add_child(lip)


func _add_cave_ground() -> void:
	var ground := _make_tiled_sprite("res://assets/tile_cave_ground.png", Vector2(COMMAND_X, 160.0))
	ground.position = Vector2(0, 1280)
	ground.z_index = 0
	ground.modulate = Color(0.78, 0.80, 0.72)
	geometry.add_child(ground)
	var x := 0.0
	var i := 0
	while x < COMMAND_X:
		var width := 168.0 + float((i * 29) % 70)
		var height := 34.0 + float(i % 3) * 5.0
		var lip := _make_stretch_sprite("res://assets/ledge_rock.png", Vector2(width, height))
		lip.position = Vector2(x - 8.0, 1268.0)
		lip.z_index = 0
		lip.modulate = Color(0.86, 0.88, 0.80)
		geometry.add_child(lip)
		x += width * 0.70
		i += 1


func _add_floor(rect: Rect2, metal: bool) -> void:
	var wall := "res://assets/tile_metal_wall.png" if metal else "res://assets/tile_cave_ground.png"
	var tint := Color(0.32, 0.34, 0.38) if metal else Color(0.78, 0.80, 0.72)
	var body := _add_solid(rect, wall, false, Vector2.ZERO, false)
	if metal:
		body.add_child(_make_matched_wall(wall, rect.size, tint))
		var plate := _make_tiled_sprite("res://assets/tile_metal_floor.png", Vector2(rect.size.x, 56.0))
		plate.position = Vector2(0, -10)
		plate.modulate = Color(0.82, 0.84, 0.86)
		body.add_child(plate)
	else:
		var ground := _make_tiled_sprite(wall, rect.size)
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
	_add_clue(Vector2(2480, 1120), "Scatter Gun opens the tunnel cache.")
	_add_clue(Vector2(7720, 1120), "Records. Armory release opens the walk-out.")
	_add_clue(Vector2(8120, 820), "Armory above. Return passage right.")
	_add_clue(Vector2(8460, 900), "Armory. Take the release.")
	_add_clue(Vector2(5880, 560), "Drop to the holding floor.")
	_add_clue(Vector2(9320, 1120), "Walk-out gate. Needs the armory release.")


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
