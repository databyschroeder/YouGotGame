extends Area2D

@export var weapon_id := "smg"

@onready var label: Label = $Label
@onready var glow: Polygon2D = $Glow
@onready var sprite: Sprite2D = $Sprite

var bob_time := 0.0
var base_y := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	base_y = position.y
	label.text = WeaponDB.get_weapon(weapon_id)["name"]
	var path := "res://assets/pickup_scatter.png" if weapon_id == "scatter" else "res://assets/pickup_smg.png"
	var texture: Texture2D = Art.texture(path)
	sprite.texture = texture
	sprite.centered = true
	if texture:
		var scale_factor := 54.0 / float(texture.get_width())
		sprite.scale = Vector2(scale_factor, scale_factor)
	if weapon_id == "scatter":
		glow.color = Color(1.0, 0.48, 0.22, 0.35)
	else:
		glow.color = Color(0.45, 0.92, 1.0, 0.35)


func _process(delta: float) -> void:
	bob_time += delta
	position.y = base_y + sin(bob_time * 3.0) * 4.0


func _on_body_entered(body: Node) -> void:
	if body.has_method("unlock_weapon"):
		body.unlock_weapon(weapon_id)
		Sfx.play("pickup")
		queue_free()
