extends StaticBody2D

signal opened

@onready var visual: Sprite2D = $Visual
@onready var label: Label = $Label

var hits_left := 4
var opened_already := false


func _ready() -> void:
	var texture: Texture2D = Art.texture("res://assets/tile_rock_wall.png")
	visual.texture = texture
	visual.centered = false
	visual.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	visual.region_enabled = true
	if texture:
		var scale_factor := 44.0 / float(texture.get_width())
		visual.scale = Vector2(scale_factor, scale_factor)
		visual.region_rect = Rect2(0, 0, float(texture.get_width()), 200.0 / scale_factor)
		visual.modulate = Color(0.62, 0.64, 0.58)


func take_weapon_hit(_damage: int, weapon_id: String = "", _from_dir: Vector2 = Vector2.ZERO) -> void:
	if opened_already:
		return
	if weapon_id != "scatter":
		label.text = "Needs the Scatter Gun."
		visual.modulate = Color(1.0, 0.62, 0.48)
		Sfx.play("rock_hit", -8.0)
		return
	hits_left -= 1
	visual.modulate = Color(1.0, 0.82, 0.55)
	label.text = "Locked medkit  %d" % hits_left
	Sfx.play("rock_hit")
	if hits_left <= 0:
		opened_already = true
		Sfx.play("rock_break")
		opened.emit()
		queue_free()
