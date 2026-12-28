extends Node2D

const WORLD_WIDTH := 2200.0
const WORLD_HEIGHT := 1200.0

@onready var geometry: Node2D = $Geometry


func _ready() -> void:
	_build_room()


func _build_room() -> void:
	# Dark underground complex: floor, walls, ceiling, and a few platforms.
	_add_block(Rect2(0, 1040, WORLD_WIDTH, 160), Color(0.16, 0.22, 0.27))
	_add_block(Rect2(0, 0, 40, WORLD_HEIGHT), Color(0.12, 0.16, 0.20))
	_add_block(Rect2(WORLD_WIDTH - 40, 0, 40, WORLD_HEIGHT), Color(0.12, 0.16, 0.20))
	_add_block(Rect2(0, 0, WORLD_WIDTH, 40), Color(0.10, 0.13, 0.16))

	_add_block(Rect2(280, 860, 260, 28), Color(0.22, 0.30, 0.36))
	_add_block(Rect2(640, 720, 220, 28), Color(0.22, 0.30, 0.36))
	_add_block(Rect2(980, 860, 280, 28), Color(0.22, 0.30, 0.36))
	_add_block(Rect2(1380, 680, 240, 28), Color(0.22, 0.30, 0.36))
	_add_block(Rect2(1720, 820, 260, 28), Color(0.22, 0.30, 0.36))
	_add_block(Rect2(1500, 500, 180, 28), Color(0.22, 0.30, 0.36))
	_add_block(Rect2(420, 540, 200, 28), Color(0.22, 0.30, 0.36))

	# Background panels so the room reads as a built complex, not empty space.
	_add_panel(Rect2(120, 180, 180, 260), Color(0.09, 0.13, 0.17))
	_add_panel(Rect2(860, 140, 220, 300), Color(0.09, 0.13, 0.17))
	_add_panel(Rect2(1680, 160, 200, 280), Color(0.09, 0.13, 0.17))
	_add_panel(Rect2(1180, 300, 140, 180), Color(0.11, 0.15, 0.19))


func _add_block(rect: Rect2, color: Color) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position
	body.collision_layer = 1
	body.collision_mask = 0

	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	shape.shape = rectangle
	shape.position = rect.size * 0.5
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
