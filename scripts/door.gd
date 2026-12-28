extends StaticBody2D

signal opened

@onready var visual: Sprite2D = $Visual
@onready var label: Label = $Label

var hits_left := 6
var opened_already := false


func _ready() -> void:
	var texture: Texture2D = Art.texture("res://assets/door_blast.png")
	visual.texture = texture
	visual.centered = false
	if texture:
		visual.scale = Vector2(44.0 / float(texture.get_width()), 200.0 / float(texture.get_height()))


func take_weapon_hit(_damage: int, weapon_id: String = "", _from_dir: Vector2 = Vector2.ZERO) -> void:
	if opened_already:
		return
	if weapon_id != "scatter":
		label.text = "Needs the Scatter Gun."
		visual.modulate = Color(1.0, 0.55, 0.45)
		Sfx.play("door_hit", -8.0)
		return
	hits_left -= 1
	visual.modulate = Color(1.0, 0.78, 0.42)
	label.text = "Scatter hit  %d" % hits_left
	Sfx.play("door_hit")
	if hits_left <= 0:
		opened_already = true
		Sfx.play("door_open")
		opened.emit()
		queue_free()
