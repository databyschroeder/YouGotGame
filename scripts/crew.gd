extends Node2D

const TARGET_HEIGHT := 96.0

@export var slot := 0

var walk_phase := 0.0
var following := false
var floor_y := 1240.0
var frames: Array[Texture2D] = []

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group("crew")
	floor_y = global_position.y
	z_index = 2
	var stand: Texture2D = Art.texture("res://assets/crew_%d.png" % slot)
	var walk: Texture2D = Art.texture("res://assets/crew_%d_walk.png" % slot)
	if stand:
		frames.append(stand)
	if walk:
		frames.append(walk)
	_show_frame(0)
	_place_sprite()
	var shadow := Polygon2D.new()
	shadow.color = Color(0.02, 0.02, 0.02, 0.38)
	shadow.polygon = PackedVector2Array([
		Vector2(-14, 38),
		Vector2(14, 38),
		Vector2(10, 43),
		Vector2(-10, 43),
	])
	shadow.z_index = -1
	add_child(shadow)
	move_child(shadow, 0)


func _process(delta: float) -> void:
	var main := get_tree().current_scene
	if main == null:
		return
	var player := main.get_node_or_null("Player") as CharacterBody2D
	if player == null:
		return

	# They stay in holding. Walking them through a firefight would get them killed.
	following = false
	var moving := false
	var speed := 0.0
	if main.get("crew_found") == true:
		scale.x = 1.0 if player.global_position.x >= global_position.x else -1.0
		if slot == 0:
			var label := get_parent().get_node_or_null("CrewLabel") as Label
			if label:
				label.text = "CREW HOLDING HERE"
	else:
		# Face the door they came through, so the rescue reads before they are found.
		scale.x = -1.0

	var bob := 0.0
	if moving and frames.size() > 1:
		walk_phase += delta * speed * float(frames.size()) / 46.0
		_show_frame(int(walk_phase) % frames.size())
		bob = absf(sin(walk_phase * PI / float(frames.size()))) * 1.4
	else:
		walk_phase = 0.0
		_show_frame(0)
		bob = sin(Time.get_ticks_msec() * 0.002 + float(slot)) * 0.5
	global_position.y = floor_y
	_place_sprite()
	if sprite:
		sprite.position.y -= bob


func _show_frame(index: int) -> void:
	if frames.is_empty() or sprite == null:
		return
	sprite.texture = frames[clampi(index, 0, frames.size() - 1)]
	sprite.centered = true


func _place_sprite() -> void:
	if sprite == null or sprite.texture == null:
		return
	var scale_factor := TARGET_HEIGHT / float(sprite.texture.get_height())
	sprite.scale = Vector2(scale_factor, scale_factor)
	sprite.position = Vector2(0, 40.0 - TARGET_HEIGHT * 0.5)
