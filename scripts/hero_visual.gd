extends Node2D

const SPRITE_PATH := "res://assets/hero_commando_unarmed.png"
const TARGET_HEIGHT := 100.0

var facing := 1.0
var weapon_id := "pistol"
var dashing := false
var hurt := false
var moving := false
var on_floor := true
var hanging := false
var anim_time := 0.0

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	var texture: Texture2D = Art.texture(SPRITE_PATH)
	sprite.texture = texture
	sprite.centered = true
	if texture:
		var scale_factor := TARGET_HEIGHT / float(texture.get_height())
		sprite.scale = Vector2(scale_factor, scale_factor)
		sprite.position = Vector2(0, 25.0 - TARGET_HEIGHT * 0.5)


func _process(delta: float) -> void:
	anim_time += delta
	scale.x = facing
	var bob := 0.0
	if moving and on_floor and not dashing and not hanging:
		bob = sin(anim_time * 14.0) * 1.5
	var hang_drop := 10.0 if hanging else 0.0
	sprite.position.y = 25.0 - TARGET_HEIGHT * 0.5 + bob + hang_drop
	sprite.rotation = 0.12 if hanging else 0.0
	sprite.modulate = Color(1.0, 0.55, 0.5) if hurt else Color.WHITE
	if dashing:
		sprite.modulate = Color(0.75, 0.95, 1.0)
