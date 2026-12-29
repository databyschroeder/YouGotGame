extends Node2D

var shown := false
var points := PackedVector2Array()
var goal := Vector2.ZERO


func _ready() -> void:
	z_index = 12
	add_to_group("guide_line")


func set_path(path: PackedVector2Array, target: Vector2) -> void:
	points = path
	goal = target
	visible = shown and points.size() >= 2
	queue_redraw()


func toggle() -> void:
	shown = not shown
	visible = shown and points.size() >= 2
	queue_redraw()


func _draw() -> void:
	if not shown or points.size() < 2:
		return
	draw_polyline(points, Color(0.22, 0.62, 1.0, 0.88), 5.0, true)
	var tip := points[points.size() - 1]
	var prev := points[points.size() - 2]
	var dir := (tip - prev).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT
	var side := Vector2(-dir.y, dir.x)
	draw_colored_polygon(PackedVector2Array([
		tip + dir * 16.0,
		tip - dir * 8.0 + side * 9.0,
		tip - dir * 8.0 - side * 9.0,
	]), Color(0.35, 0.78, 1.0, 0.95))
	draw_circle(goal, 10.0, Color(0.25, 0.7, 1.0, 0.55))
