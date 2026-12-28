extends Area2D

@export var weapon_id := "smg"
@export var amount := 40


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body.has_method("add_ammo") and body.add_ammo(weapon_id, amount):
		Sfx.play("pickup")
		queue_free()
