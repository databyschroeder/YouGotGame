extends Area2D

const SPEED := 420.0
const LIFETIME := 2.0

var direction := Vector2.RIGHT
var life := LIFETIME
var damage := 1


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	position += direction.normalized() * SPEED * delta
	life -= delta
	if life <= 0.0:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("enemy"):
		return
	if body.has_method("take_weapon_hit"):
		body.take_weapon_hit(damage, "rifle", direction)
	queue_free()
