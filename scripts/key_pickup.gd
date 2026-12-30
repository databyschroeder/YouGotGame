extends Area2D

@export var kind := "key"
@export var caption := "CABIN KEY"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var label := get_node_or_null("Label") as Label
	if label:
		label.text = caption
		label.offset_left = -90.0
		label.offset_right = 90.0
		label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		label.add_theme_constant_override("outline_size", 4)
	var sprite := get_node_or_null("Sprite") as Sprite2D
	if sprite == null:
		return
	var texture: Texture2D = Art.texture("res://assets/pickup_key.png")
	sprite.texture = texture
	sprite.centered = true
	if texture:
		var scale_factor := 36.0 / float(texture.get_width())
		sprite.scale = Vector2(scale_factor, scale_factor)


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	var main := get_tree().current_scene
	if kind != "key" and kind != "pass":
		if main and main.has_method("take_lock"):
			main.take_lock(kind)
			Sfx.play("pickup")
	elif kind == "pass":
		if main and main.has_method("take_pass"):
			main.take_pass()
			Sfx.play("pickup")
	elif main and main.has_method("take_key"):
		main.take_key()
		Sfx.play("pickup")
	queue_free()
