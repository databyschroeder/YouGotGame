extends Area2D

@export var amount := 4


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body.has_method("heal") and body.heal(amount):
		Sfx.play("medkit")
		queue_free()
