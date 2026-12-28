extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	var main := get_tree().current_scene
	if main and main.has_method("take_release"):
		main.take_release()
		Sfx.play("pickup")
	queue_free()
