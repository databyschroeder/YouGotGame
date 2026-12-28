extends Node2D

var facing := 1.0
var kind := "rifleman"
var hurt := false
var moving := false
var blocking := false
var anim_time := 0.0


func _process(delta: float) -> void:
	anim_time += delta
	scale.x = facing
	queue_redraw()


func _draw() -> void:
	var bob := sin(anim_time * 10.0) * 1.2 if moving else 0.0
	var armor := Color(0.34, 0.38, 0.43) if not hurt else Color(0.85, 0.40, 0.32)
	var dark := Color(0.16, 0.18, 0.20)
	var visor := Color(0.86, 0.18, 0.16)

	if kind == "shield":
		armor = Color(0.28, 0.32, 0.38) if not hurt else Color(0.85, 0.40, 0.32)
		draw_rect(Rect2(-11, 8 + bob, 8, 16), dark)
		draw_rect(Rect2(3, 8 + bob, 8, 16), dark)
		draw_colored_polygon(PackedVector2Array([
			Vector2(-14, -12 + bob), Vector2(12, -12 + bob), Vector2(14, 12 + bob), Vector2(-14, 12 + bob)
		]), armor)
		draw_rect(Rect2(-10, -22 + bob, 18, 12), dark)
		draw_rect(Rect2(-8, -18 + bob, 14, 4), visor)
		# Riot shield sits in front of the body.
		var shield_color := Color(0.55, 0.60, 0.66) if blocking else Color(0.42, 0.46, 0.52)
		draw_rect(Rect2(12, -20 + bob, 10, 40), shield_color)
		draw_rect(Rect2(14, -8 + bob, 6, 16), Color(0.72, 0.18, 0.16))
	else:
		draw_rect(Rect2(-8, 8 + bob, 6, 14), dark)
		draw_rect(Rect2(2, 8 + bob, 6, 14), dark)
		draw_colored_polygon(PackedVector2Array([
			Vector2(-11, -10 + bob), Vector2(10, -10 + bob), Vector2(11, 11 + bob), Vector2(-12, 11 + bob)
		]), armor)
		draw_rect(Rect2(-8, -4 + bob, 16, 3), Color(0.55, 0.16, 0.14))
		draw_circle(Vector2(0, -17 + bob), 7.0, Color(0.55, 0.50, 0.46))
		draw_rect(Rect2(-7, -19 + bob, 14, 4), visor)
		draw_rect(Rect2(8, -4 + bob, 20, 4), Color(0.12, 0.13, 0.14))
