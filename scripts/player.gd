extends CharacterBody2D

const SPEED := 280.0
const JUMP_VELOCITY := -560.0
const COYOTE_TIME := 0.10
const JUMP_BUFFER := 0.12
const SHOOT_COOLDOWN := 0.16

@export var bullet_scene: PackedScene

@onready var gun: Node2D = $Visual/Gun
@onready var muzzle: Marker2D = $Visual/Gun/Muzzle
@onready var body_poly: Polygon2D = $Visual/Body
@onready var head_poly: Polygon2D = $Visual/Head
@onready var camera: Camera2D = $Camera2D

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var shoot_timer := 0.0
var facing := 1.0


func _ready() -> void:
	add_to_group("player")
	camera.make_current()


func _physics_process(delta: float) -> void:
	shoot_timer = max(shoot_timer - delta, 0.0)

	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer = max(coyote_timer - delta, 0.0)
		velocity.y += gravity * delta

	if Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		jump_buffer_timer = JUMP_BUFFER
	else:
		jump_buffer_timer = max(jump_buffer_timer - delta, 0.0)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0.0
		coyote_timer = 0.0

	var direction := 0.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		direction -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		direction += 1.0

	if direction != 0.0:
		velocity.x = direction * SPEED
		facing = direction
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)

	_aim_gun()
	move_and_slide()

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_try_shoot()


func _aim_gun() -> void:
	var aim := get_global_mouse_position() - gun.global_position
	if aim.length() < 0.001:
		return
	gun.rotation = aim.angle()
	# Keep the body facing the aim direction so shooting behind you feels natural.
	if abs(aim.x) > 8.0:
		facing = sign(aim.x)
	body_poly.scale.x = facing
	head_poly.scale.x = facing
	gun.position.x = 8.0 * facing


func _try_shoot() -> void:
	if shoot_timer > 0.0 or bullet_scene == null:
		return
	shoot_timer = SHOOT_COOLDOWN
	var bullet := bullet_scene.instantiate()
	bullet.global_position = muzzle.global_position
	bullet.direction = Vector2.RIGHT.rotated(gun.rotation)
	get_tree().current_scene.add_child(bullet)
