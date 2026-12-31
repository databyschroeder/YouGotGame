extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal weapon_changed(weapon_id: String, ammo: int)
signal died

const SPEED := 290.0
const JUMP_VELOCITY := -800.0
const COYOTE_TIME := 0.10
const JUMP_BUFFER := 0.12
const DASH_SPEED := 640.0
const DASH_TIME := 0.14
const DASH_COOLDOWN := 0.55
const MAX_HEALTH := 20
const GRAB_COOLDOWN := 0.22
const HANG_PULL_TIME := 0.12

@export var bullet_scene: PackedScene

@onready var gun: Node2D = $Visual/Gun
@onready var muzzle: Marker2D = $Visual/Gun/Muzzle
@onready var gun_visual: Node2D = $Visual/Gun/GunVisual
@onready var hero_visual: Node2D = $Visual/HeroVisual
@onready var camera: Camera2D = $Camera2D
@onready var body_shape: CollisionShape2D = $CollisionShape2D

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
var max_health := MAX_HEALTH
var input_lock := 0.0
var unlocked := {"pistol": true}
var ammo := {"pistol": -1, "smg": 0, "scatter": 0}
var weapon_id := "pistol"
var aim_dir := Vector2.RIGHT
var dead := false
var hanging := false
var hang_ledge: StaticBody2D
var hang_side := 1.0
var grab_cooldown := 0.0
var pull_timer := 0.0
var pull_target := Vector2.ZERO
var crouching := false
var stand_shape_pos := Vector2.ZERO
var mouse_aim_timer := 0.0
var mouse_aim_latched := false
var last_mouse := Vector2.INF
var aiming := false
var charges := 0
var takedown_target: Node2D
var has_grapple := false
var grapple: Node2D
var sliding_past: Array = []
var slide_to := 0.0


func _ready() -> void:
	add_to_group("player")
	camera.make_current()
	stand_shape_pos = body_shape.position
	grapple = Node2D.new()
	grapple.set_script(preload("res://scripts/grapple.gd"))
	grapple.name = "Grapple"
	add_child(grapple)
	_emit_weapon()
	health_changed.emit(health, MAX_HEALTH)


func _physics_process(delta: float) -> void:
	if dead:
		return

	shoot_timer = max(shoot_timer - delta, 0.0)
	input_lock = max(input_lock - delta, 0.0)
	dash_cooldown = max(dash_cooldown - delta, 0.0)
	invuln_timer = max(invuln_timer - delta, 0.0)
	grab_cooldown = max(grab_cooldown - delta, 0.0)
	hero_visual.hurt = invuln_timer > 0.0 and int(invuln_timer * 16.0) % 2 == 0

	if pull_timer > 0.0:
		_update_pull_up(delta)
		_aim_gun()
		_update_visual_state()
		if _wants_shoot():
			_try_shoot()
		return

	if hanging:
		_update_hang()
		_aim_gun()
		_update_visual_state()
		if _wants_shoot():
			_try_shoot()
		return

	if grapple.update(delta):
		takedown_target = null
		hero_visual.dashing = not grapple.hanging
		_aim_gun()
		_update_visual_state()
		hero_visual.hanging = grapple.hanging
		hero_visual.on_floor = false
		if grapple.hanging and _wants_shoot():
			_try_shoot()
		return

	if dash_timer > 0.0:
		dash_timer -= delta
		velocity.x = dash_dir * DASH_SPEED
		velocity.y = 0.0
		hero_visual.dashing = true
		_sync_enemy_collision()
		move_and_slide()
		_update_visual_state()
		return

	hero_visual.dashing = false
	if not sliding_past.is_empty() and (global_position.y + 40.0 > slide_to - 60.0 or Input.is_action_just_pressed("jump")):
		for rung in sliding_past:
			remove_collision_exception_with(rung)
		sliding_past = []

	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer = max(coyote_timer - delta, 0.0)
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("jump") and input_lock <= 0.0:
		if on_hatch() and _wants_drop():
			go_below()
		elif is_on_floor() and _wants_drop() and _on_one_way():
			# Crouch and jump drops through a one-way deck.
			drop_through()
		else:
			jump_buffer_timer = JUMP_BUFFER
	else:
		jump_buffer_timer = max(jump_buffer_timer - delta, 0.0)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0.0
		coyote_timer = 0.0

	var direction := Controls.move_axis()
	var wants_crouch := is_on_floor() and _wants_drop() and not Input.is_action_just_pressed("jump")
	_set_crouch(wants_crouch)
	var move_speed := SPEED * (0.45 if crouching else 1.0)
	if direction != 0.0:
		velocity.x = direction * move_speed
		if not aiming:
			facing = sign(direction)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 1.6)

	if Input.is_action_just_pressed("dash") and input_lock <= 0.0 and dash_cooldown <= 0.0 and not crouching:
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
	_sync_enemy_collision()
	move_and_slide()
	_try_grab_ledge()
	_update_visual_state()
	_update_takedown()

	if Input.is_action_just_pressed("takedown"):
		_update_takedown()
		if takedown_target != null:
			_try_takedown()
		elif on_hatch():
			go_below()
		else:
			_try_breach()
	elif _wants_shoot():
		_try_shoot()


func drop_through() -> void:
	global_position.y += 8.0
	velocity.y = 160.0
	coyote_timer = 0.0
	grab_cooldown = 0.5


# Standing on a floor grate that leads below.
func on_hatch() -> bool:
	return _hatch() != null


func _hatch() -> Node:
	if not is_on_floor():
		return null
	for hatch in get_tree().get_nodes_in_group("hatch"):
		var r: Rect2 = hatch.get_meta("rect")
		if global_position.x > r.position.x + 16.0 and global_position.x < r.end.x - 16.0 and absf(global_position.y + 40.0 - r.position.y) < 6.0:
			return hatch
	return null


# Slide down the ladder past every rung to the floor below.
func go_below() -> void:
	var hatch := _hatch()
	sliding_past = (hatch.get_meta("rungs", []) as Array).duplicate()
	slide_to = hatch.get_meta("bottom", 0.0)
	for rung in sliding_past:
		add_collision_exception_with(rung)
	drop_through()


func _wants_shoot() -> bool:
	if Controls.wants_touch_controls() and not Controls.using_controller:
		# A touch also arrives as a mouse click. Only the Shoot button fires.
		return Controls.touch_shoot
	return Input.is_action_pressed("shoot")


func unlock_weapon(new_weapon: String) -> void:
	if not WeaponDB.DATA.has(new_weapon):
		return
	# Ammo found before the gun is kept and added now.
	var saved: int = 0 if unlocked.get(new_weapon, false) else maxi(int(ammo.get(new_weapon, 0)), 0)
	unlocked[new_weapon] = true
	ammo[new_weapon] = int(WeaponDB.get_weapon(new_weapon)["ammo"]) + saved
	weapon_id = new_weapon
	_emit_weapon()


func add_ammo(weapon_id: String, amount: int) -> bool:
	if not WeaponDB.DATA.has(weapon_id) or ammo.get(weapon_id, 0) < 0:
		return false
	ammo[weapon_id] = int(ammo[weapon_id]) + amount
	if weapon_id == self.weapon_id:
		_emit_weapon()
	return true


func heal(_amount: int = 0) -> bool:
	if dead or health >= max_health:
		return false
	health = max_health
	health_changed.emit(health, max_health)
	return true


func add_armor(amount: int) -> void:
	max_health += amount
	health = max_health
	health_changed.emit(health, max_health)


func _on_one_way() -> bool:
	var space := get_world_2d().direct_space_state
	var found := false
	for dx in [-12.0, 0.0, 12.0]:
		var from := global_position + Vector2(dx, 30.0)
		var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 24), 1))
		if hit.is_empty():
			continue
		for child in (hit["collider"] as Node).get_children():
			if child is CollisionShape2D:
				if not child.one_way_collision:
					return false
				found = true
	return found


func take_weapon_hit(damage: int, _weapon_id: String = "", _from_dir: Vector2 = Vector2.ZERO) -> void:
	if dead or invuln_timer > 0.0 or dash_timer > 0.0:
		return
	health = max(health - damage, 0)
	invuln_timer = 0.85
	Sfx.play("hurt")
	health_changed.emit(health, max_health)
	if health <= 0:
		dead = true
		grapple.release()
		died.emit()


func _aim_gun() -> void:
	var stick: Vector2 = Controls.stick_aim()
	var mouse := get_viewport().get_mouse_position()
	if last_mouse == Vector2.INF:
		last_mouse = mouse
	elif mouse.distance_to(last_mouse) > 2.0:
		mouse_aim_timer = 1.4
		mouse_aim_latched = true
		last_mouse = mouse
	else:
		mouse_aim_timer = max(mouse_aim_timer - get_physics_process_delta_time(), 0.0)

	var walking := absf(Controls.move_axis()) > 0.2
	if walking and mouse_aim_timer <= 0.0 and not Input.is_action_pressed("shoot"):
		mouse_aim_latched = false

	aiming = false
	var no_mouse: bool = Controls.using_controller or Controls.wants_touch_controls()
	if no_mouse:
		mouse_aim_timer = 0.0
		mouse_aim_latched = false
	if stick.length() > 0.28:
		aim_dir = stick.normalized()
		aiming = true
	elif no_mouse:
		aim_dir = Vector2(facing, -0.15 if crouching else 0.0).normalized()
	elif mouse_aim_timer > 0.0 or mouse_aim_latched or Input.is_action_pressed("shoot"):
		var mouse_aim := get_global_mouse_position() - gun.global_position
		if mouse_aim.length() > 0.001:
			aim_dir = mouse_aim.normalized()
		aiming = true
	else:
		aim_dir = Vector2(facing, -0.15 if crouching else 0.0).normalized()

	if aiming and abs(aim_dir.x) > 0.15:
		facing = sign(aim_dir.x)
	# Grip stays in the hands. The barrel follows the aim, including up toward a drone.
	gun.rotation = aim_dir.angle()
	gun.scale = Vector2(1.0, -1.0 if aim_dir.x < 0.0 else 1.0)
	var hand := Vector2(12.0 * facing, -17.0 if crouching else -23.0)
	if hero_visual.has_method("hand_shift"):
		var shift: Vector2 = hero_visual.hand_shift()
		hand += Vector2(shift.x * facing, shift.y)
	gun.position = hand
	hero_visual.aiming = aiming
	hero_visual.aim_tilt = clampf(aim_dir.angle() if facing > 0.0 else PI - aim_dir.angle(), -0.55, 0.55) if aiming else 0.0
	if gun_visual:
		gun_visual.aim_dir = aim_dir
	if gun_visual:
		muzzle.position = gun_visual.muzzle_offset


func _set_crouch(want: bool) -> void:
	if crouching == want:
		return
	crouching = want
	var rect := RectangleShape2D.new()
	if crouching:
		rect.size = Vector2(30, 48)
		body_shape.position = stand_shape_pos + Vector2(0, 16)
	else:
		rect.size = Vector2(30, 80)
		body_shape.position = stand_shape_pos
	body_shape.shape = rect


func add_charge() -> void:
	charges += 1


func use_charge() -> bool:
	if charges <= 0:
		return false
	charges -= 1
	return true


func _update_takedown() -> void:
	takedown_target = null
	if hanging or not is_on_floor():
		return
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if is_instance_valid(enemy) and enemy.has_method("can_knock_out") and enemy.can_knock_out(self):
			takedown_target = enemy
			return


# The sealed door close enough to open, or null. The seal's origin is its top-left corner.
func near_seal() -> Node2D:
	for seal in get_tree().get_nodes_in_group("breach_seal"):
		if not is_instance_valid(seal) or seal.is_queued_for_deletion():
			continue
		var offset: Vector2 = global_position - (seal.global_position + Vector2(22, 80))
		if absf(offset.x) <= 90.0 and absf(offset.y) <= 90.0:
			return seal
	return null


func _try_breach() -> bool:
	var seal := near_seal()
	if seal:
		if seal.has_method("try_open"):
			if seal.try_open(self):
				var host := get_tree().current_scene
				if host and host.has_method("show_note"):
					host.show_note("Breach charge opened the seal.")
				return true
			var host := get_tree().current_scene
			if host and host.has_method("show_note"):
				host.show_note("This seal needs a breach charge.")
			return true
	return false


func _try_takedown() -> void:
	if takedown_target == null or not is_instance_valid(takedown_target):
		return
	if takedown_target.has_method("knock_out"):
		takedown_target.knock_out()
		takedown_target = null
		var host := get_tree().current_scene
		if host and host.has_method("show_note"):
			host.show_note("Soldier knocked out.")


func sight_point() -> Vector2:
	if crouching:
		return global_position + Vector2(0, 2)
	return global_position + Vector2(0, -28)


func _try_shoot() -> void:
	if shoot_timer > 0.0 or bullet_scene == null or input_lock > 0.0:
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
	if hero_visual.has_method("kick"):
		hero_visual.kick()
	if gun_visual.has_method("kick"):
		gun_visual.kick()
	Sfx.play_shot(weapon_id)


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
	hero_visual.moving = abs(velocity.x) > 20.0 and not hanging and not crouching
	hero_visual.on_floor = is_on_floor()
	hero_visual.hanging = hanging or pull_timer > 0.0
	hero_visual.crouching = crouching
	hero_visual.speed = abs(velocity.x)


func _sync_enemy_collision() -> void:
	var player_feet := global_position.y + 40.0
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if not is_instance_valid(enemy):
			continue
		var enemy_head: float = enemy.global_position.y - 40.0
		var close_x: bool = absf(enemy.global_position.x - global_position.x) < 46.0
		var jumping_over: bool = close_x and (dash_timer > 0.0 or player_feet <= enemy_head + 10.0)
		if jumping_over:
			add_collision_exception_with(enemy)
		else:
			remove_collision_exception_with(enemy)


func _try_grab_ledge() -> void:
	if hanging or grab_cooldown > 0.0 or is_on_floor() or dash_timer > 0.0:
		return
	if velocity.y < 30.0:
		return

	var best: Dictionary = {}
	var best_score := 9999.0
	for ledge in get_tree().get_nodes_in_group("ledge"):
		if not is_instance_valid(ledge):
			continue
		var rect: Rect2 = ledge.get_meta("ledge_rect")
		var grab := _ledge_grab_point(rect)
		if grab.is_empty():
			continue
		var score: float = absf(global_position.x - float(grab["x"])) + absf((global_position.y - 28.0) - rect.position.y)
		if score < best_score:
			best_score = score
			best = grab
			best["ledge"] = ledge
			best["rect"] = rect

	if best.is_empty():
		return
	_begin_hang(best["ledge"], best["rect"], best["side"])


func _ledge_grab_point(rect: Rect2) -> Dictionary:
	var hands_y := global_position.y - 30.0
	var feet_y := global_position.y + 40.0
	if hands_y < rect.position.y - 18.0:
		return {}
	if hands_y > rect.position.y + 28.0:
		return {}
	if feet_y < rect.position.y + 6.0:
		return {}
	if global_position.y < rect.position.y - 8.0:
		return {}

	var left_gap := absf(global_position.x - rect.position.x)
	var right_gap := absf(global_position.x - rect.end.x)
	var near_left: bool = left_gap <= 24.0
	var near_right: bool = right_gap <= 24.0
	if not near_left and not near_right:
		return {}

	var side := -1.0 if near_left and (not near_right or left_gap <= right_gap) else 1.0
	return {"side": side, "x": rect.position.x if side < 0.0 else rect.end.x}


func _begin_hang(ledge: StaticBody2D, rect: Rect2, side: float) -> void:
	hanging = true
	hang_ledge = ledge
	hang_side = side
	facing = 1.0 if side < 0.0 else -1.0
	velocity = Vector2.ZERO
	var hang_x := rect.position.x - 10.0 if side < 0.0 else rect.end.x + 10.0
	global_position = Vector2(hang_x, rect.position.y + 34.0)
	if hang_ledge:
		add_collision_exception_with(hang_ledge)
	jump_buffer_timer = 0.0


func _update_hang() -> void:
	velocity = Vector2.ZERO
	if hang_ledge == null or not is_instance_valid(hang_ledge):
		_drop_from_ledge()
		return

	var rect: Rect2 = hang_ledge.get_meta("ledge_rect")
	var hang_x := rect.position.x - 10.0 if hang_side < 0.0 else rect.end.x + 10.0
	global_position = Vector2(hang_x, rect.position.y + 34.0)

	if Input.is_action_just_pressed("jump") or _wants_climb():
		_pull_up_from_ledge(rect)
		return
	if _wants_drop() or _wants_hang_away():
		_drop_from_ledge()


func _pull_up_from_ledge(rect: Rect2) -> void:
	var stand_x := rect.position.x + 22.0 if hang_side < 0.0 else rect.end.x - 22.0
	pull_target = Vector2(stand_x, rect.position.y - 40.0)
	pull_timer = HANG_PULL_TIME
	hanging = false


func _update_pull_up(delta: float) -> void:
	pull_timer = max(pull_timer - delta, 0.0)
	global_position = global_position.lerp(pull_target, 0.45)
	velocity = Vector2.ZERO
	if pull_timer <= 0.0:
		global_position = pull_target
		if hang_ledge and is_instance_valid(hang_ledge):
			remove_collision_exception_with(hang_ledge)
		hang_ledge = null
		move_and_slide()


func _drop_from_ledge() -> void:
	hanging = false
	grab_cooldown = GRAB_COOLDOWN
	if hang_ledge and is_instance_valid(hang_ledge):
		remove_collision_exception_with(hang_ledge)
	hang_ledge = null
	velocity = Vector2(facing * 40.0, 80.0)


func _wants_climb() -> bool:
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		return true
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		return false
	return Input.get_joy_axis(pads[0], JOY_AXIS_LEFT_Y) < -0.55


func _wants_drop() -> bool:
	if Input.is_action_pressed("crouch"):
		return true
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		return true
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		return false
	return Input.get_joy_axis(pads[0], JOY_AXIS_LEFT_Y) > 0.55


func _wants_hang_away() -> bool:
	var axis := Controls.move_axis()
	if hang_side < 0.0:
		return axis < -0.4
	return axis > 0.4
