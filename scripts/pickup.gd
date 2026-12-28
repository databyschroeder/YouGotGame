extends Area2D

@export var weapon_id := "smg"

@onready var label: Label = $Label
@onready var glow: Polygon2D = $Glow

var bob_time := 0.0
var base_y := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	base_y = position.y
	label.text = WeaponDB.get_weapon(weapon_id)["name"]
	if weapon_id == "scatter":
		glow.color = Color(1.0, 0.48, 0.22, 0.85)
	else:
		glow.color = Color(0.45, 0.92, 1.0, 0.85)


func _process(delta: float) -> void:
	bob_time += delta
	position.y = base_y + sin(bob_time * 3.0) * 4.0


func _on_body_entered(body: Node) -> void:
	if body.has_method("unlock_weapon"):
		body.unlock_weapon(weapon_id)
		queue_free()
