extends Node2D

var weapon_id := "pistol"


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	match weapon_id:
		"smg":
			draw_rect(Rect2(0, -3, 30, 6), Color(0.18, 0.22, 0.26))
			draw_rect(Rect2(8, 3, 6, 10), Color(0.12, 0.14, 0.16))
			draw_rect(Rect2(26, -2, 8, 4), Color(0.45, 0.92, 1.0))
		"scatter":
			draw_rect(Rect2(0, -5, 28, 10), Color(0.28, 0.18, 0.12))
			draw_rect(Rect2(24, -6, 10, 12), Color(0.55, 0.32, 0.16))
			draw_rect(Rect2(32, -4, 6, 8), Color(1.0, 0.48, 0.22))
		_:
			draw_rect(Rect2(0, -3, 20, 6), Color(0.20, 0.22, 0.25))
			draw_rect(Rect2(4, 3, 5, 8), Color(0.14, 0.15, 0.17))
			draw_rect(Rect2(16, -2, 8, 4), Color(0.93, 0.68, 0.16))
