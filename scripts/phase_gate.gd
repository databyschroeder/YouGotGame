extends StaticBody2D

signal opened

@export var gate_title := "Phase sealed"
@export var metal := false

@onready var visual: Sprite2D = $Visual
@onready var label: Label = $Label
@onready var shape: CollisionShape2D = $CollisionShape2D

var opened_already := false


func _ready() -> void:
	label.text = gate_title
	var path := "res://assets/tile_metal_wall.png" if metal else "res://assets/tile_rock_wall.png"
	var texture: Texture2D = Art.texture(path)
	visual.texture = texture
	visual.centered = false
	visual.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	visual.region_enabled = true
	if texture:
		var tile_w := float(texture.get_width())
		var tile_h := float(texture.get_height())
		var scale_factor := 36.0 / tile_w
		visual.scale = Vector2(scale_factor, scale_factor)
		visual.region_rect = Rect2(0, 0, tile_w, 1240.0 / scale_factor)
		visual.modulate = Color(0.78, 0.80, 0.84) if metal else Color(0.70, 0.72, 0.68)


func open_gate() -> void:
	if opened_already:
		return
	opened_already = true
	collision_layer = 0
	shape.set_deferred("disabled", true)
	visible = false
	opened.emit()
