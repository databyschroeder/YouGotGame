extends Node2D

var facing := 1.0
var weapon_id := "pistol"
var dashing := false
var hurt := false
var moving := false
var on_floor := true
var anim_time := 0.0


func _process(delta: float) -> void:
	anim_time += delta
	scale.x = facing
	queue_redraw()


func _draw() -> void:
	var bob := 0.0
	if moving and on_floor and not dashing:
		bob = sin(anim_time * 14.0) * 1.6
	var coat := Color(0.12, 0.28, 0.33) if not hurt else Color(0.85, 0.35, 0.32)
	var trim := Color(0.93, 0.68, 0.16)
	var pants := Color(0.10, 0.12, 0.15)
	var skin := Color(0.78, 0.62, 0.48)
	var visor := Color(0.35, 0.90, 0.98)
	var scarf := Color(0.72, 0.22, 0.20)

	# Scarf and coat trail.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-10, -8 + bob), Vector2(-22, -2 + bob), Vector2(-18, 10 + bob), Vector2(-8, 4 + bob)
	]), scarf)
	if dashing:
		draw_colored_polygon(PackedVector2Array([
			Vector2(-12, -6), Vector2(-34, 2), Vector2(-30, 16), Vector2(-10, 12)
		]), Color(0.35, 0.90, 0.98, 0.35))

	# Legs and boots.
	draw_rect(Rect2(-9, 8 + bob, 7, 14), pants)
	draw_rect(Rect2(2, 8 + bob, 7, 14), pants)
	draw_rect(Rect2(-10, 20 + bob, 9, 5), Color(0.08, 0.08, 0.09))
	draw_rect(Rect2(1, 20 + bob, 9, 5), Color(0.08, 0.08, 0.09))

	# Coat and chest rig.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12, -10 + bob), Vector2(11, -10 + bob), Vector2(13, 12 + bob), Vector2(-13, 12 + bob)
	]), coat)
	draw_rect(Rect2(-8, -4 + bob, 16, 3), trim)
	draw_rect(Rect2(-3, -10 + bob, 6, 18), Color(0.08, 0.18, 0.22))

	# Head, hair, visor.
	draw_circle(Vector2(0, -18 + bob), 8.0, skin)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -20 + bob), Vector2(-6, -27 + bob), Vector2(7, -26 + bob), Vector2(8, -18 + bob)
	]), Color(0.12, 0.10, 0.09))
	draw_rect(Rect2(-7, -20 + bob, 14, 4), visor)
	draw_rect(Rect2(-7, -20 + bob, 14, 1), Color(0.85, 0.98, 1.0))
