extends CharacterBody2D

signal died

@export var kind := "rifleman"
@export var patrol_distance := 160.0
@export var enemy_bullet_scene: PackedScene
@export var keep_ledge := false

@onready var visual: Node2D = $Visual

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing := -1.0
var health := 3
var origin_x := 0.0
var origin_y := 0.0
var shoot_timer := 0.6
var hurt_timer := 0.0
var speed := 70.0
var sight_range := 520.0
var note_cooldown := 0.0
var turn_lock := 0.0


func _ready() -> void:
	add_to_group("enemy")
	origin_x = global_position.x
	origin_y = global_position.y
	visual.kind = kind
	if visual.has_method("_apply_texture"):
		visual._apply_texture()
	if kind == "shield":
		health = 8
		speed = 48.0
		sight_range = 280.0
	elif kind == "turret":
		health = 8
		speed = 0.0
		sight_range = 640.0
	elif kind == "drone":
		health = 3
		speed = 90.0
		sight_range = 480.0
		_resize_hitbox(Vector2(72, 36), Vector2(0, 0))
	if kind == "turret":
		_resize_hitbox(Vector2(50, 58), Vector2(0, 8))
	shoot_timer = randf_range(0.3, 0.9)


func _resize_hitbox(box: Vector2, at: Vector2) -> void:
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		return
	var rect := RectangleShape2D.new()
	rect.size = box
	shape_node.shape = rect
	shape_node.position = at


func _physics_process(delta: float) -> void:
	hurt_timer = max(hurt_timer - delta, 0.0)
	note_cooldown = max(note_cooldown - delta, 0.0)
	turn_lock = max(turn_lock - delta, 0.0)
	visual.hurt = hurt_timer > 0.0
	visual.blocking = kind == "shield"

	if kind == "drone":
		_fly_drone(delta)
		return
	if kind == "turret":
		_run_turret(delta)
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	var player := _get_player()
	var sees_player := player != null and _can_see(player)
	if player != null and not sees_player:
		_notice_behind(player)

	if sees_player:
		facing = sign(player.global_position.x - global_position.x)
		if facing == 0.0:
			facing = 1.0
		velocity.x = 0.0
		shoot_timer -= delta
		if kind == "rifleman" and shoot_timer <= 0.0:
			_shoot_at(player)
			shoot_timer = 0.95
		elif kind == "shield":
			# Shield guards advance slowly and punish close range with a bash shot.
			velocity.x = facing * speed
			if shoot_timer <= 0.0 and global_position.distance_to(player.global_position) < 220.0:
				_shoot_at(player)
				shoot_timer = 1.25
	else:
		var offset := global_position.x - origin_x
		if abs(offset) > patrol_distance:
			facing = -sign(offset)
		velocity.x = facing * speed
		shoot_timer = max(shoot_timer - delta, 0.0)

	if keep_ledge and velocity.x != 0.0 and is_on_floor() and not _floor_ahead():
		velocity.x = 0.0
		if not sees_player:
			facing *= -1.0
	visual.facing = facing
	visual.moving = abs(velocity.x) > 8.0
	move_and_slide()

	if is_on_wall() and turn_lock <= 0.0 and get_wall_normal().x * facing < 0.0:
		facing *= -1.0
		turn_lock = 0.28


func _floor_ahead() -> bool:
	var from := global_position + Vector2(signf(velocity.x) * 26.0, 20.0)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 50), 1)
	return not get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _fly_drone(delta: float) -> void:
	var player := _get_player()
	var sees_player := player != null and _can_see(player)
	var offset := global_position.x - origin_x
	if sees_player:
		facing = sign(player.global_position.x - global_position.x)
		if facing == 0.0:
			facing = 1.0
		velocity.x = 0.0
		shoot_timer -= delta
		if shoot_timer <= 0.0:
			_shoot_at(player)
			shoot_timer = 1.15
	else:
		if abs(offset) > patrol_distance:
			facing = -sign(offset)
		velocity.x = facing * speed
	var hover := origin_y + sin((Time.get_ticks_msec() / 1000.0) + origin_x) * 16.0
	velocity.y = (hover - global_position.y) * 3.0
	visual.facing = facing
	visual.moving = true
	move_and_slide()


func _run_turret(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0
	velocity.x = 0.0
	var player := _get_player()
	if player != null and _can_see(player):
		facing = sign(player.global_position.x - global_position.x)
		if facing == 0.0:
			facing = 1.0
		shoot_timer -= delta
		if shoot_timer <= 0.0:
			_shoot_at(player)
			shoot_timer = 0.7
	visual.facing = facing
	visual.moving = false
	move_and_slide()


func can_knock_out(player: Node2D) -> bool:
	if kind == "turret" or kind == "drone" or player == null:
		return false
	if _can_see(player):
		return false
	var dx := player.global_position.x - global_position.x
	if dx * facing >= 0.0:
		return false
	return absf(dx) <= 86.0 and absf(player.global_position.y - global_position.y) <= 56.0


func knock_out() -> void:
	Sfx.play("down")
	died.emit()
	queue_free()


func _notice_behind(player: Node2D) -> void:
	var dx := player.global_position.x - global_position.x
	if dx * facing >= 0.0:
		return
	var hear := 24.0 if player.get("crouching") else 44.0
	if absf(dx) <= hear and absf(player.global_position.y - global_position.y) <= 70.0:
		facing = signf(dx)
		if facing == 0.0:
			facing = 1.0


func take_weapon_hit(damage: int, weapon_id: String = "", from_dir: Vector2 = Vector2.ZERO) -> void:
	if kind == "shield" and from_dir.x * facing < 0.0 and weapon_id != "scatter":
		# The shield is facing you. You can still bring it down, just slower.
		damage = 1
		_note("Shield up. Keep firing, get beside him, or use the Scatter Gun.")
	if is_queued_for_deletion():
		return
	health -= damage
	hurt_timer = 0.12
	if health <= 0:
		Sfx.play("down")
		died.emit()
		queue_free()
	else:
		Sfx.play("hit")


func _note(text: String) -> void:
	if note_cooldown > 0.0:
		return
	note_cooldown = 2.4
	var host := get_tree().current_scene
	if host and host.has_method("show_note"):
		host.show_note(text)


func _get_player() -> Node2D:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	return players[0]


func _can_see(player: Node2D) -> bool:
	if global_position.distance_to(player.global_position) > sight_range:
		return false
	if kind == "rifleman" or kind == "shield":
		var dx := player.global_position.x - global_position.x
		if dx * facing < -12.0:
			return false
	var space := get_world_2d().direct_space_state
	var target := player.global_position
	if player.has_method("sight_point"):
		target = player.sight_point()
	var eye := global_position + Vector2(0, -28)
	var query := PhysicsRayQueryParameters2D.create(eye, target)
	query.collision_mask = 1
	query.exclude = [self]
	var hit := space.intersect_ray(query)
	return hit.is_empty()


func _shoot_at(player: Node2D) -> void:
	if enemy_bullet_scene == null:
		return
	var bullet := enemy_bullet_scene.instantiate()
	bullet.global_position = global_position + Vector2(18.0 * facing, -8.0)
	bullet.direction = (player.global_position - bullet.global_position).normalized()
	var host := get_tree().current_scene
	if host == null:
		host = get_tree().root
	host.add_child(bullet)
	Sfx.play("shot_enemy", -6.0)
