extends Node2D

const WEAPONS := {
	"pistol": {
		"path": "res://assets/weapon_pistol.png",
		"width": 36.0,
		"grip": Vector2(0.34, 0.50),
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
var muzzle_offset := Vector2(16.0, 0.0)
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


func _apply_weapon() -> void:
	_shown_weapon = weapon_id
	var data: Dictionary = WEAPONS.get(weapon_id, WEAPONS["pistol"])
	var texture: Texture2D = Art.texture(data["path"])
	sprite.texture = texture
	sprite.centered = true
	# The painted pistol shrinks to a stick at game height. Draw the held gun over the hands.
	sprite.visible = true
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
	var tip := _barrel_tip(texture)
	muzzle_offset = Vector2(
		(tip.x - grip.x * float(texture.get_width())) * scale_factor,
		(tip.y - grip.y * float(texture.get_height())) * scale_factor
	)
	muzzle_distance = muzzle_offset.x


func _barrel_tip(texture: Texture2D) -> Vector2:
	var image := texture.get_image()
	if image == null:
		return Vector2(float(texture.get_width() - 1), float(texture.get_height()) * 0.2)
	if image.is_compressed():
		image.decompress()
	var width := image.get_width()
	var height := image.get_height()
	var right := 0
	for y in height:
		for x in range(width - 1, -1, -1):
			if image.get_pixel(x, y).a > 0.8:
				right = maxi(right, x)
				break
	var top := height
	var bottom := 0
	var found := false
	for y in height:
		if image.get_pixel(right, y).a > 0.8:
			top = mini(top, y)
			bottom = maxi(bottom, y)
			found = true
	if not found:
		return Vector2(float(width - 1), float(height) * 0.2)
	return Vector2(float(right), float(top + bottom) * 0.5)
