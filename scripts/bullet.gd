extends Area2D

var direction := Vector2.RIGHT
var speed := 820.0
var life := 1.15
var damage := 1
var weapon_id := "pistol"
var bullet_color := Color(1.0, 0.82, 0.28)


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	rotation = direction.angle()
	$Visual.color = bullet_color
	if weapon_id == "scatter":
		$Visual.scale = Vector2(0.7, 1.3)


func _physics_process(delta: float) -> void:
	position += direction.normalized() * speed * delta
	life -= delta
	if life <= 0.0:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		return
	if body.has_method("take_weapon_hit"):
		body.take_weapon_hit(damage, weapon_id, direction)
	elif body.has_method("take_hit"):
		body.take_hit()
	queue_free()
