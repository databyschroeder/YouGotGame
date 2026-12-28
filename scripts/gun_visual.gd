extends Node2D

const WEAPONS := {
	"pistol": {
		"path": "res://assets/weapon_pistol.png",
		"width": 24.0,
		"grip": Vector2(0.30, 0.42),
	},
	"smg": {
		"path": "res://assets/pickup_smg.png",
		"width": 34.0,
		"grip": Vector2(0.40, 0.48),
	},
	"scatter": {
		"path": "res://assets/pickup_scatter.png",
		"width": 42.0,
		"grip": Vector2(0.34, 0.46),
	},
}

var weapon_id := "pistol"
var muzzle_distance := 16.0
var aim_dir := Vector2.RIGHT
var _shown_weapon := ""
var _rest := Vector2.ZERO
var _kick := 0.0

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	_apply_weapon()


func kick() -> void:
	_kick = 1.0


func _process(delta: float) -> void:
	if weapon_id != _shown_weapon:
		_apply_weapon()
	_kick = max(_kick - delta * 8.0, 0.0)
	# Keep the overlay on the hands. The body already kicks back with the shot.
	sprite.position = _rest + Vector2(-_kick * 1.2, 0)
	queue_redraw()


func _draw() -> void:
	var laser := Color(1.0, 0.82, 0.28, 0.7)
	match weapon_id:
		"smg":
			laser = Color(0.45, 0.92, 1.0, 0.7)
		"scatter":
			laser = Color(1.0, 0.48, 0.22, 0.7)
	var muzzle_local := Vector2(muzzle_distance + 2.0, 0.0)
	var tip_local := to_local(global_position + aim_dir.normalized() * 72.0)
	draw_line(muzzle_local, tip_local, laser, 1.2)
	draw_circle(tip_local, 1.6, laser)


func _apply_weapon() -> void:
	_shown_weapon = weapon_id
	var data: Dictionary = WEAPONS.get(weapon_id, WEAPONS["pistol"])
	var texture: Texture2D = Art.texture(data["path"])
	sprite.texture = texture
	sprite.centered = true
	# The walk frames already hold the pistol. Other guns cover that painted pistol.
	sprite.visible = weapon_id != "pistol"
	if texture == null:
		return
	var scale_factor: float = float(data["width"]) / float(texture.get_width())
	sprite.scale = Vector2(scale_factor, scale_factor)
	var grip: Vector2 = data["grip"]
	_rest = Vector2(
		(0.5 - grip.x) * float(texture.get_width()) * scale_factor,
		(0.5 - grip.y) * float(texture.get_height()) * scale_factor
	)
	sprite.position = _rest
	muzzle_distance = float(data["width"]) * (1.0 - grip.x)
