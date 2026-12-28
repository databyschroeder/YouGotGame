extends Node2D

const TARGET_HEIGHT := 100.0
const FRAME_PATHS := [
	"res://assets/hero_walk_0.png",
	"res://assets/hero_walk_1.png",
	"res://assets/hero_walk_2.png",
	"res://assets/hero_walk_3.png",
	"res://assets/hero_walk_4.png",
	"res://assets/hero_walk_5.png",
	"res://assets/hero_walk_6.png",
	"res://assets/hero_walk_7.png",
]

var facing := 1.0
var weapon_id := "pistol"
var dashing := false
var hurt := false
var moving := false
var on_floor := true
var hanging := false
var crouching := false
var aiming := false
var speed := 0.0
var anim_time := 0.0
var walk_phase := 0.0
var recoil := 0.0
var aim_tilt := 0.0
var _hand_shift := Vector2.ZERO

var frames: Array[Texture2D] = []
var shadow: Polygon2D

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	for path in FRAME_PATHS:
		var texture: Texture2D = Art.texture(path)
		if texture:
			frames.append(texture)
	shadow = _make_shadow()
	add_child(shadow)
	move_child(shadow, 0)
	_show_frame(2)
	_place_sprite()


func kick() -> void:
	recoil = 1.0


func hand_shift() -> Vector2:
	return _hand_shift


func _process(delta: float) -> void:
	anim_time += delta
	recoil = max(recoil - delta * 7.0, 0.0)
	scale.x = facing
	scale.y = 0.72 if crouching else 1.0

	if moving and on_floor and not hanging and not crouching:
		# One step is four frames. The next step leads with the opposite boot.
		# About 52 pixels of travel keeps the planted boot from skating.
		var count := maxi(frames.size(), 1)
		walk_phase += delta * speed * 4.0 / 52.0
		var frame: int = int(walk_phase) % count
		_show_frame(frame)
		var stride := sin(walk_phase * PI / float(count))
		position.y = absf(stride) * 1.6
		rotation = stride * 0.02
	else:
		_show_frame(2)
		position.y = sin(anim_time * 2.0) * 0.7
		rotation = 0.0

	if not on_floor and not hanging:
		position.y = -3.0
		rotation = 0.06
	if hanging:
		position.y = 10.0
		rotation = 0.12
	if dashing:
		rotation = 0.14
	if crouching:
		position.y += 8.0
	if aiming and on_floor and not hanging and not dashing:
		rotation += aim_tilt * 0.28

	_place_sprite()
	_hand_shift = Vector2(-recoil * 2.0, position.y)
	if shadow:
		shadow.position.y = -position.y
		shadow.modulate.a = 0.28 if not on_floor else 0.42

	var tint := Color.WHITE
	if hurt:
		tint = Color(1.0, 0.55, 0.5)
	elif dashing:
		tint = Color(0.78, 0.94, 1.0)
	sprite.modulate = tint


func _show_frame(index: int) -> void:
	if frames.is_empty():
		return
	sprite.texture = frames[clampi(index, 0, frames.size() - 1)]
	sprite.centered = true


func _place_sprite() -> void:
	if sprite.texture == null:
		return
	var scale_factor := TARGET_HEIGHT / float(sprite.texture.get_height())
	sprite.scale = Vector2(scale_factor, scale_factor)
	# Feet sit on the collision bottom.
	sprite.position = Vector2(0, 40.0 - TARGET_HEIGHT * 0.5)


func _make_shadow() -> Polygon2D:
	var blob := Polygon2D.new()
	blob.color = Color(0.02, 0.02, 0.02, 0.42)
	blob.polygon = PackedVector2Array([
		Vector2(-18, 38),
		Vector2(18, 38),
		Vector2(13, 43),
		Vector2(-13, 43),
	])
	blob.z_index = -1
	return blob
