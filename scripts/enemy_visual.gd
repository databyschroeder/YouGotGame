extends Node2D

const TARGET_HEIGHT := 98.0

var facing := 1.0
var kind := "rifleman"
var hurt := false
var moving := false
var blocking := false
var anim_time := 0.0

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	_apply_texture()


func _process(delta: float) -> void:
	anim_time += delta
	scale.x = facing
	var bob := sin(anim_time * 10.0) * 1.2 if moving else 0.0
	if sprite.texture:
		sprite.position.y = 25.0 - TARGET_HEIGHT * 0.5 + bob
	sprite.modulate = Color(1.0, 0.55, 0.5) if hurt else Color.WHITE


func _apply_texture() -> void:
	var path := "res://assets/enemy_rifleman.png"
	var height := TARGET_HEIGHT
	if kind == "shield":
		path = "res://assets/enemy_shield.png"
		height = 96.0
	elif kind == "drone":
		path = "res://assets/enemy_drone.png"
		height = 42.0
	elif kind == "turret":
		path = "res://assets/enemy_turret.png"
		height = 78.0
	var texture: Texture2D = Art.texture(path)
	sprite.texture = texture
	sprite.centered = true
	if texture:
		var scale_factor := height / float(texture.get_height())
		sprite.scale = Vector2(scale_factor, scale_factor)
		sprite.position = Vector2(0, 25.0 - height * 0.5)
