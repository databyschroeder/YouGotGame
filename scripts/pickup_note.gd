extends Label

# A short line that floats up from a pickup and fades.


static func show_at(from: Node2D, line: String, tone: Color) -> void:
	var host := from.get_tree().current_scene
	if host == null:
		host = from.get_parent()
	var at := from.global_position + Vector2(-160, -78)
	for other in from.get_tree().get_nodes_in_group("pickup_note"):
		if (other.get_meta("at") as Vector2).distance_to(at) < 120.0:
			other.queue_free()
	var note: Label = load("res://scripts/pickup_note.gd").new()
	note.add_to_group("pickup_note")
	note.set_meta("at", at)
	note.text = line
	note.size = Vector2(320, 24)
	note.position = at
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.z_index = 9
	note.add_theme_font_size_override("font_size", 17)
	note.add_theme_color_override("font_color", tone)
	note.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	note.add_theme_constant_override("outline_size", 6)
	host.add_child(note)
	var tween := note.create_tween().set_parallel()
	tween.tween_property(note, "position:y", note.position.y - 40.0, 1.6)
	tween.tween_property(note, "modulate:a", 0.0, 0.5).set_delay(1.1)
	tween.chain().tween_callback(note.queue_free)
