extends Area2D

const SPEED := 780.0
const LIFETIME := 1.4

var direction := Vector2.RIGHT
var life := LIFETIME


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	position += direction.normalized() * SPEED * delta
	life -= delta
	if life <= 0.0:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		return
	if body.has_method("take_hit"):
		body.take_hit()
	queue_free()
