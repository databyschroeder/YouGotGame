extends Node2D

const TARGET_HEIGHT := 98.0

var facing := 1.0
var kind := "rifleman"
var hurt := false
var moving := false
var blocking := false
var anim_time := 0.0
var walk_phase := 0.0

var frames: Array[Texture2D] = []
var shadow: Polygon2D
var figure_height := TARGET_HEIGHT

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	_apply_texture()


func _process(delta: float) -> void:
	anim_time += delta
	scale.x = facing
	var body := get_parent() as CharacterBody2D
	var on_floor := true
	var speed := 0.0
	if body:
		on_floor = body.is_on_floor() or kind == "drone"
		speed = absf(body.velocity.x)
		moving = speed > 8.0

	if kind == "drone":
		position.y = sin(anim_time * 6.0) * 2.0
		rotation = sin(anim_time * 3.0) * 0.04
	elif kind == "turret":
		position.y = 0.0
		rotation = 0.0
	elif moving and not frames.is_empty():
		# Same step as the hero: rear boot lifts, feet pass, front boot reaches.
		var count := frames.size()
		walk_phase += delta * maxf(speed, 28.0) * 4.0 / 40.0
		_show_frame(int(walk_phase) % count)
		var stride := sin(walk_phase * PI / float(count))
		position.y = absf(stride) * 1.3
		rotation = stride * 0.016
	else:
		if not frames.is_empty():
			_show_frame(2 if frames.size() > 2 else 0)
		position.y = sin(anim_time * 1.8) * 0.5
		rotation = 0.0

	_place_sprite()
	if shadow:
		shadow.visible = kind != "drone"
		shadow.position.y = -position.y
		shadow.modulate.a = 0.36 if on_floor else 0.16
	sprite.modulate = Color(1.0, 0.55, 0.5) if hurt else Color.WHITE


func _apply_texture() -> void:
	frames.clear()
	figure_height = TARGET_HEIGHT
	var prefix := ""
	if kind == "shield":
		prefix = "res://assets/shield_walk"
		figure_height = 96.0
	elif kind == "rifleman":
		prefix = "res://assets/rifle_walk"
		figure_height = 98.0
	elif kind == "drone":
		figure_height = 42.0
	elif kind == "turret":
		figure_height = 78.0

	if prefix != "":
		var frame_count := 8 if kind == "rifleman" else 4
		for i in frame_count:
			var frame: Texture2D = Art.texture("%s_%d.png" % [prefix, i])
			if frame:
				frames.append(frame)
	elif kind == "drone":
		var drone: Texture2D = Art.texture("res://assets/enemy_drone.png")
		if drone:
			frames.append(drone)
	elif kind == "turret":
		var turret: Texture2D = Art.texture("res://assets/enemy_turret.png")
		if turret:
			frames.append(turret)

	if shadow == null:
		shadow = Polygon2D.new()
		shadow.color = Color(0.02, 0.02, 0.02, 0.38)
		shadow.polygon = PackedVector2Array([
			Vector2(-16, 38),
			Vector2(16, 38),
			Vector2(12, 43),
			Vector2(-12, 43),
		])
		shadow.z_index = -1
		add_child(shadow)
		move_child(shadow, 0)
	_show_frame(2 if frames.size() > 2 else 0)
	_place_sprite()


func _show_frame(index: int) -> void:
	if frames.is_empty():
		return
	sprite.texture = frames[clampi(index, 0, frames.size() - 1)]
	sprite.centered = true


func _place_sprite() -> void:
	if sprite.texture == null:
		return
	var scale_factor := figure_height / float(sprite.texture.get_height())
	sprite.scale = Vector2(scale_factor, scale_factor)
	sprite.position = Vector2(0, 40.0 - figure_height * 0.5)
