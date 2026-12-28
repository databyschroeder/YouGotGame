extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal weapon_changed(weapon_id: String, ammo: int)
signal died

const SPEED := 290.0
const JUMP_VELOCITY := -740.0
const COYOTE_TIME := 0.10
const JUMP_BUFFER := 0.12
const DASH_SPEED := 640.0
const DASH_TIME := 0.14
const DASH_COOLDOWN := 0.55
const MAX_HEALTH := 6

@export var bullet_scene: PackedScene

@onready var gun: Node2D = $Visual/Gun
@onready var muzzle: Marker2D = $Visual/Gun/Muzzle
@onready var gun_visual: Node2D = $Visual/Gun/GunVisual
@onready var hero_visual: Node2D = $Visual/HeroVisual
@onready var camera: Camera2D = $Camera2D

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var shoot_timer := 0.0
var dash_timer := 0.0
var dash_cooldown := 0.0
var invuln_timer := 0.0
var facing := 1.0
var dash_dir := 1.0
var health := MAX_HEALTH
var unlocked := {"pistol": true}
var ammo := {"pistol": -1, "smg": 0, "scatter": 0}
var weapon_id := "pistol"
var aim_dir := Vector2.RIGHT
var dead := false


func _ready() -> void:
	add_to_group("player")
	camera.make_current()
	_emit_weapon()
	health_changed.emit(health, MAX_HEALTH)


func _physics_process(delta: float) -> void:
	if dead:
		return

	shoot_timer = max(shoot_timer - delta, 0.0)
	dash_cooldown = max(dash_cooldown - delta, 0.0)
	invuln_timer = max(invuln_timer - delta, 0.0)
	hero_visual.hurt = invuln_timer > 0.0 and int(invuln_timer * 16.0) % 2 == 0

	if dash_timer > 0.0:
		dash_timer -= delta
		velocity.x = dash_dir * DASH_SPEED
		velocity.y = 0.0
		hero_visual.dashing = true
		move_and_slide()
		_update_visual_state()
		return

	hero_visual.dashing = false

	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer = max(coyote_timer - delta, 0.0)
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER
	else:
		jump_buffer_timer = max(jump_buffer_timer - delta, 0.0)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0.0
		coyote_timer = 0.0

	var direction := Controls.move_axis()
	if direction != 0.0:
		velocity.x = direction * SPEED
		facing = sign(direction)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 1.6)

	if Input.is_action_just_pressed("dash") and dash_cooldown <= 0.0:
		dash_timer = DASH_TIME
		dash_cooldown = DASH_COOLDOWN
		if direction != 0.0:
			dash_dir = sign(direction)
		elif abs(aim_dir.x) > 0.15:
			dash_dir = sign(aim_dir.x)
		else:
			dash_dir = facing
		facing = dash_dir

	if Input.is_action_just_pressed("weapon_next"):
		_cycle_weapon(1)
	elif Input.is_action_just_pressed("weapon_prev"):
		_cycle_weapon(-1)

	_aim_gun()
	move_and_slide()
	_update_visual_state()

	if Input.is_action_pressed("shoot"):
		_try_shoot()


func unlock_weapon(new_weapon: String) -> void:
	if not WeaponDB.DATA.has(new_weapon):
		return
	unlocked[new_weapon] = true
	ammo[new_weapon] = WeaponDB.get_weapon(new_weapon)["ammo"]
	weapon_id = new_weapon
	_emit_weapon()


func take_weapon_hit(damage: int, _weapon_id: String = "", _from_dir: Vector2 = Vector2.ZERO) -> void:
	if dead or invuln_timer > 0.0 or dash_timer > 0.0:
		return
	health = max(health - damage, 0)
	invuln_timer = 0.85
	health_changed.emit(health, MAX_HEALTH)
	if health <= 0:
		dead = true
		died.emit()


func _aim_gun() -> void:
	var stick: Vector2 = Controls.stick_aim()
	if stick.length() > 0.28:
		aim_dir = stick.normalized()
	else:
		var mouse_aim := get_global_mouse_position() - gun.global_position
		if mouse_aim.length() > 0.001:
			aim_dir = mouse_aim.normalized()

	gun.rotation = aim_dir.angle()
	gun.scale.y = -1.0 if aim_dir.x < 0.0 else 1.0
	if abs(aim_dir.x) > 0.15:
		facing = sign(aim_dir.x)
	gun.position = Vector2(18.0 * facing, -36.0)
	if gun_visual:
		muzzle.position = Vector2(gun_visual.muzzle_distance, 0.0)


func _try_shoot() -> void:
	if shoot_timer > 0.0 or bullet_scene == null:
		return
	var data: Dictionary = WeaponDB.get_weapon(weapon_id)
	if ammo[weapon_id] == 0:
		weapon_id = "pistol"
		_emit_weapon()
		data = WeaponDB.get_weapon(weapon_id)
	shoot_timer = data["cooldown"]
	if ammo[weapon_id] > 0:
		ammo[weapon_id] -= 1
		_emit_weapon()

	var pellets: int = data["pellets"]
	for i in pellets:
		var spread: float = data["spread"]
		var shot_dir := aim_dir.rotated(randf_range(-spread, spread))
		var bullet := bullet_scene.instantiate()
		bullet.global_position = muzzle.global_position
		bullet.direction = shot_dir
		bullet.damage = data["damage"]
		bullet.weapon_id = weapon_id
		bullet.speed = data["speed"]
		bullet.life = data["lifetime"]
		bullet.bullet_color = data["color"]
		get_tree().current_scene.add_child(bullet)


func _cycle_weapon(step: int) -> void:
	var owned: Array[String] = []
	for id in WeaponDB.ORDER:
		if unlocked.get(id, false):
			owned.append(id)
	if owned.size() <= 1:
		return
	var index := owned.find(weapon_id)
	index = (index + step + owned.size()) % owned.size()
	weapon_id = owned[index]
	_emit_weapon()


func _emit_weapon() -> void:
	gun_visual.weapon_id = weapon_id
	hero_visual.weapon_id = weapon_id
	weapon_changed.emit(weapon_id, ammo[weapon_id])


func _update_visual_state() -> void:
	hero_visual.facing = facing
	hero_visual.moving = abs(velocity.x) > 20.0
	hero_visual.on_floor = is_on_floor()
