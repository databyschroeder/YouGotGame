extends Node2D

const WORLD_WIDTH := 5120.0
const WORLD_HEIGHT := 1440.0
const COMMAND_X := 3840.0

@onready var geometry: Node2D = $Geometry


func _ready() -> void:
	_add_backgrounds()
	_add_shores()
	_build_complex()


func _build_complex() -> void:
	_add_solid(Rect2(0, 1280, COMMAND_X, 160), "res://assets/tile_cave_ground.png")
	_add_solid(Rect2(COMMAND_X, 1280, WORLD_WIDTH - COMMAND_X, 160), "res://assets/tile_metal_floor.png")
	_add_solid(Rect2(0, 0, 40, WORLD_HEIGHT), "res://assets/tile_rock_wall.png")
	_add_solid(Rect2(WORLD_WIDTH - 40, 0, 40, WORLD_HEIGHT), "res://assets/tile_metal_wall.png")
	_add_solid(Rect2(0, 0, COMMAND_X, 40), "res://assets/tile_rock_wall.png")
	_add_solid(Rect2(COMMAND_X, 0, WORLD_WIDTH - COMMAND_X, 40), "res://assets/tile_metal_wall.png")

	# Cave Mouth: 100px steps up from the entrance.
	_add_platform(Rect2(280, 1180, 220, 26), false)
	_add_platform(Rect2(540, 1080, 200, 26), false)
	_add_platform(Rect2(780, 1180, 180, 26), false)
	_add_platform(Rect2(980, 1180, 200, 26), false)
	_add_platform(Rect2(1160, 1080, 200, 26), false)

	# Waterfall Cavern and the SMG gallery.
	_add_platform(Rect2(1400, 1180, 200, 26), false)
	_add_platform(Rect2(1620, 1080, 200, 26), false)
	_add_platform(Rect2(1840, 980, 180, 26), false)
	_add_platform(Rect2(2060, 1080, 200, 26), false)
	_add_platform(Rect2(2280, 1180, 200, 26), false)

	# Deep Tunnels.
	_add_platform(Rect2(2560, 1180, 200, 26), false)
	_add_platform(Rect2(2780, 1080, 200, 26), false)
	_add_platform(Rect2(3000, 980, 180, 26), false)
	_add_platform(Rect2(3220, 1080, 200, 26), false)
	_add_platform(Rect2(3440, 1180, 200, 26), false)
	_add_platform(Rect2(3660, 1180, 180, 26), false)

	# Command Complex, scatter vault, and shield hall.
	_add_platform(Rect2(3880, 1180, 180, 26), true)
	_add_platform(Rect2(4060, 1080, 220, 26), true)
	_add_solid(Rect2(4288, 40, 44, 1040), "res://assets/tile_metal_wall.png")
	_add_platform(Rect2(4480, 1180, 220, 26), true)
	_add_platform(Rect2(4740, 1080, 200, 26), true)
	_add_platform(Rect2(4960, 1180, 120, 26), true)


func _add_shores() -> void:
	# Cover painted water so soldiers stand on rock instead of in the lake.
	_add_shore(Rect2(1280, 1188, 2560, 92), "res://assets/tile_cave_ground.png")


func _add_shore(rect: Rect2, texture_path: String) -> void:
	var sprite := _make_tiled_sprite(texture_path, rect.size)
	sprite.position = rect.position
	sprite.z_index = -8
	sprite.modulate = Color(0.82, 0.84, 0.80)
	geometry.add_child(sprite)


func _add_backgrounds() -> void:
	_add_backdrop("res://assets/bg_cave_mouth.png", 0.0)
	_add_backdrop("res://assets/bg_waterfall_cavern.png", 1280.0)
	_add_backdrop("res://assets/bg_cave_tunnel.png", 2560.0)
	_add_backdrop("res://assets/bg_command_room.png", 3840.0)


func _add_backdrop(path: String, x: float) -> void:
	var texture: Texture2D = Art.texture(path)
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.position = Vector2(x, 0)
	sprite.z_index = -20
	sprite.scale = Vector2(1280.0 / float(texture.get_width()), 1280.0 / float(texture.get_height()))
	sprite.modulate = Color(0.94, 0.95, 0.96)
	geometry.add_child(sprite)


func _add_platform(rect: Rect2, metal: bool) -> void:
	var path := "res://assets/tile_metal_platform.png" if metal else "res://assets/tile_cave_ledge.png"
	_add_solid(rect, path, true, Vector2(rect.size.x, 54.0))


func _add_solid(rect: Rect2, texture_path: String, one_way: bool = false, visual_size: Vector2 = Vector2.ZERO) -> void:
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

	var draw_size := visual_size if visual_size != Vector2.ZERO else rect.size
	body.add_child(_make_tiled_sprite(texture_path, draw_size))
	geometry.add_child(body)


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
