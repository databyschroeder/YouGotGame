extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var sprite := get_node_or_null("Sprite") as Sprite2D
	if sprite == null:
		return
	var texture: Texture2D = Art.texture("res://assets/pickup_key.png")
	sprite.texture = texture
	sprite.centered = true
	sprite.modulate = Color(1.0, 0.55, 0.28)
	if texture:
		var scale_factor := 34.0 / float(texture.get_width())
		sprite.scale = Vector2(scale_factor, scale_factor)


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	if body.has_method("add_charge"):
		body.add_charge()
	var main := get_tree().current_scene
	if main and main.has_method("show_note"):
		main.show_note("Breach charge taken. Sealed rooms can be opened.")
	Sfx.play("pickup")
	queue_free()
