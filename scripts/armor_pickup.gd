extends Area2D

# Body armor from a hidden cache. Raises maximum health for the rest of the rescue.

var amount := 4


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(34, 40)
	shape.shape = box
	add_child(shape)
	var vest := Polygon2D.new()
	vest.color = Color(0.95, 0.72, 0.25)
	vest.polygon = PackedVector2Array([Vector2(-14, -14), Vector2(-6, -14), Vector2(0, -7), Vector2(6, -14), Vector2(14, -14), Vector2(14, 12), Vector2(0, 18), Vector2(-14, 12)])
	add_child(vest)
	var label := Label.new()
	label.text = "ARMOR +%d" % amount
	label.position = Vector2(-60, -40)
	label.size = Vector2(120, 20)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("outline_size", 4)
	add_child(label)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if not body.has_method("add_armor") or is_queued_for_deletion():
		return
	body.add_armor(amount)
	var main := get_tree().current_scene
	if main and main.has_method("show_note"):
		main.show_note("Body armor found. Maximum health is now %d." % body.max_health)
	Sfx.play("medkit")
	queue_free()
