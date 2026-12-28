extends CharacterBody2D

signal died

@export var kind := "rifleman"
@export var patrol_distance := 160.0
@export var enemy_bullet_scene: PackedScene

@onready var visual: Node2D = $Visual

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing := -1.0
var health := 3
var origin_x := 0.0
var shoot_timer := 0.6
var hurt_timer := 0.0
var speed := 70.0
var sight_range := 520.0


func _ready() -> void:
	add_to_group("enemy")
	origin_x = global_position.x
	visual.kind = kind
	if visual.has_method("_apply_texture"):
		visual._apply_texture()
	if kind == "shield":
		health = 6
		speed = 48.0
		sight_range = 280.0
	shoot_timer = randf_range(0.3, 0.9)


func _physics_process(delta: float) -> void:
	hurt_timer = max(hurt_timer - delta, 0.0)
	visual.hurt = hurt_timer > 0.0
	visual.blocking = kind == "shield"

	if not is_on_floor():
		velocity.y += gravity * delta

	var player := _get_player()
	var sees_player := player != null and _can_see(player)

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

	visual.facing = facing
	visual.moving = abs(velocity.x) > 8.0
	move_and_slide()

	if is_on_wall():
		facing *= -1.0


func take_weapon_hit(damage: int, _weapon_id: String = "", from_dir: Vector2 = Vector2.ZERO) -> void:
	if kind == "shield" and from_dir.x * facing < 0.0:
		# Shot came from the front, into the shield.
		return
	health -= damage
	hurt_timer = 0.12
	if health <= 0:
		died.emit()
		queue_free()


func _get_player() -> Node2D:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	return players[0]


func _can_see(player: Node2D) -> bool:
	if global_position.distance_to(player.global_position) > sight_range:
		return false
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(global_position, player.global_position)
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
