extends Area2D

# The engineer's grapple launcher.

var _time := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(44, 70)
	shape.shape = box
	add_child(shape)
	var label := Label.new()
	label.text = "GRAPPLE"
	label.position = Vector2(-70, -58)
	label.size = Vector2(140, 20)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.z_index = 6
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color(0.6, 1.0, 0.8))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("outline_size", 5)
	add_child(label)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var o := Vector2(0, sin(_time * 3.0) * 4.0 - 6.0)
	draw_circle(o, 34.0 + sin(_time * 4.0) * 4.0, Color(0.4, 1.0, 0.7, 0.16))
	draw_rect(Rect2(o + Vector2(-18, -5), Vector2(26, 12)), Color(0.25, 0.28, 0.3))
	draw_rect(Rect2(o + Vector2(-14, 6), Vector2(8, 13)), Color(0.18, 0.2, 0.22))
	draw_circle(o + Vector2(-4, 1), 7.0, Color(0.95, 0.75, 0.3))
	var steel := Color(0.85, 0.9, 0.9)
	draw_line(o + Vector2(8, 1), o + Vector2(22, 1), steel, 4.0)
	draw_arc(o + Vector2(16, 1), 9.0, -PI * 0.6, PI * 0.6, 10, steel, 3.5, true)


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player") or is_queued_for_deletion():
		return
	var main := get_tree().current_scene
	if main and main.has_method("take_grapple"):
		main.take_grapple()
		Sfx.play("medkit")
	queue_free()
