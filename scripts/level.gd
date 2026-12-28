extends Node2D

const WORLD_WIDTH := 3840.0
const WORLD_HEIGHT := 1440.0

@onready var geometry: Node2D = $Geometry


func _ready() -> void:
	_build_complex()


func _build_complex() -> void:
	_add_block(Rect2(0, 1280, WORLD_WIDTH, 160), Color(0.15, 0.20, 0.25))
	_add_block(Rect2(0, 0, 40, WORLD_HEIGHT), Color(0.11, 0.15, 0.18))
	_add_block(Rect2(WORLD_WIDTH - 40, 0, 40, WORLD_HEIGHT), Color(0.11, 0.15, 0.18))
	_add_block(Rect2(0, 0, WORLD_WIDTH, 40), Color(0.09, 0.12, 0.15))

	# Starting bay: 100px steps, reachable with the current jump.
	_add_block(Rect2(280, 1180, 220, 26), Color(0.22, 0.30, 0.36), true)
	_add_block(Rect2(540, 1080, 200, 26), Color(0.22, 0.30, 0.36), true)
	_add_block(Rect2(780, 1180, 180, 26), Color(0.22, 0.30, 0.36), true)
	_add_panel(Rect2(80, 220, 200, 280), Color(0.08, 0.12, 0.16))
	_add_panel(Rect2(360, 180, 160, 220), Color(0.09, 0.13, 0.17))

	# SMG gallery
	_add_block(Rect2(980, 1180, 200, 26), Color(0.22, 0.30, 0.36), true)
	_add_block(Rect2(1160, 1080, 200, 26), Color(0.22, 0.30, 0.36), true)
	_add_block(Rect2(1340, 980, 180, 26), Color(0.22, 0.30, 0.36), true)
	_add_panel(Rect2(980, 200, 240, 300), Color(0.08, 0.12, 0.16))
	_add_light(Vector2(1040, 240), Color(0.20, 0.55, 0.62, 0.18))

	# Mid complex
	_add_block(Rect2(1680, 1180, 220, 26), Color(0.22, 0.30, 0.36), true)
	_add_block(Rect2(1920, 1080, 200, 26), Color(0.22, 0.30, 0.36), true)
	_add_block(Rect2(2140, 1180, 200, 26), Color(0.22, 0.30, 0.36), true)
	_add_panel(Rect2(1860, 160, 260, 340), Color(0.08, 0.12, 0.16))
	_add_light(Vector2(2100, 220), Color(0.72, 0.28, 0.16, 0.14))

	# Scatter vault and reinforced gate
	_add_block(Rect2(2320, 1180, 180, 26), Color(0.22, 0.30, 0.36), true)
	_add_block(Rect2(2460, 1080, 220, 26), Color(0.22, 0.30, 0.36), true)
	_add_block(Rect2(2688, 40, 44, 1040), Color(0.18, 0.16, 0.16))
	_add_panel(Rect2(2360, 180, 220, 260), Color(0.10, 0.12, 0.15))

	# Shield hall
	_add_block(Rect2(2920, 1180, 220, 26), Color(0.22, 0.30, 0.36), true)
	_add_block(Rect2(3180, 1080, 200, 26), Color(0.22, 0.30, 0.36), true)
	_add_block(Rect2(3420, 1180, 180, 26), Color(0.22, 0.30, 0.36), true)
	_add_panel(Rect2(3000, 180, 280, 320), Color(0.08, 0.12, 0.16))
	_add_light(Vector2(3560, 240), Color(0.25, 0.70, 0.40, 0.16))


func _add_block(rect: Rect2, color: Color, one_way: bool = false) -> void:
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

	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2.ZERO,
		Vector2(rect.size.x, 0),
		rect.size,
		Vector2(0, rect.size.y),
	])
	visual.color = color
	body.add_child(visual)

	geometry.add_child(body)


func _add_panel(rect: Rect2, color: Color) -> void:
	var visual := Polygon2D.new()
	visual.position = rect.position
	visual.polygon = PackedVector2Array([
		Vector2.ZERO,
		Vector2(rect.size.x, 0),
		rect.size,
		Vector2(0, rect.size.y),
	])
	visual.color = color
	visual.z_index = -1
	geometry.add_child(visual)


func _add_light(pos: Vector2, color: Color) -> void:
	var glow := Polygon2D.new()
	glow.position = pos
	glow.polygon = PackedVector2Array([
		Vector2(-70, -20), Vector2(70, -20), Vector2(90, 80), Vector2(-90, 80)
	])
	glow.color = color
	glow.z_index = -1
	geometry.add_child(glow)
