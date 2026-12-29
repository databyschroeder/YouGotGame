extends StaticBody2D

@onready var visual: Sprite2D = $Visual
@onready var label: Label = $Label

var opened := false


func _ready() -> void:
	add_to_group("breach_seal")
	var texture: Texture2D = Art.texture("res://assets/door_blast.png")
	visual.texture = texture
	visual.centered = false
	if texture:
		visual.scale = Vector2(44.0 / float(texture.get_width()), 160.0 / float(texture.get_height()))
	label.text = "Sealed. Needs a breach charge."


func try_open(player: Node) -> bool:
	if opened or player == null:
		return false
	if not player.has_method("use_charge") or not player.use_charge():
		label.text = "Sealed. Needs a breach charge."
		return false
	opened = true
	Sfx.play("gate_open")
	queue_free()
	return true
