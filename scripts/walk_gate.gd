extends StaticBody2D

@export var need_text := "Needs the armory release."

@onready var visual: Sprite2D = $Visual
@onready var label: Label = $Label

func _ready() -> void:
	var texture: Texture2D = Art.texture("res://assets/door_blast.png")
	visual.texture = texture
	visual.centered = false
	if texture:
		visual.scale = Vector2(44.0 / float(texture.get_width()), 200.0 / float(texture.get_height()))
	label.text = need_text
	label.z_index = 6
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("outline_size", 5)


func open_gate() -> void:
	Sfx.play("gate_open")
	queue_free()
