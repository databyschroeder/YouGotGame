extends StaticBody2D

signal destroyed

@onready var visual: Polygon2D = $Visual

var hits_left := 2
var flash_timer := 0.0


func _process(delta: float) -> void:
	if flash_timer > 0.0:
		flash_timer -= delta
		visual.color = Color(1.0, 0.85, 0.35) if flash_timer > 0.0 else Color(0.77, 0.27, 0.21)


func take_hit() -> void:
	hits_left -= 1
	flash_timer = 0.08
	if hits_left <= 0:
		destroyed.emit()
		queue_free()
