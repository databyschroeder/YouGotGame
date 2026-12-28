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
var _shown_weapon := ""

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	_apply_weapon()


func _process(_delta: float) -> void:
	if weapon_id != _shown_weapon:
		_apply_weapon()
	queue_redraw()


func _draw() -> void:
	var laser := Color(1.0, 0.82, 0.28, 0.7)
	match weapon_id:
		"smg":
			laser = Color(0.45, 0.92, 1.0, 0.7)
		"scatter":
			laser = Color(1.0, 0.48, 0.22, 0.7)
	draw_circle(Vector2(muzzle_distance + 2.0, 0), 1.4, laser)


func _apply_weapon() -> void:
	_shown_weapon = weapon_id
	var data: Dictionary = WEAPONS.get(weapon_id, WEAPONS["pistol"])
	var texture: Texture2D = Art.texture(data["path"])
	sprite.texture = texture
	sprite.centered = true
	if texture == null:
		return
	var scale_factor: float = float(data["width"]) / float(texture.get_width())
	sprite.scale = Vector2(scale_factor, scale_factor)
	var grip: Vector2 = data["grip"]
	sprite.position = Vector2(
		(0.5 - grip.x) * float(texture.get_width()) * scale_factor,
		(0.5 - grip.y) * float(texture.get_height()) * scale_factor
	)
	muzzle_distance = float(data["width"]) * (1.0 - grip.x)
