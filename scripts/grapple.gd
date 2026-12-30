extends Node2D

# Picks a ring in reach, pulls the hero to it, and draws the line.

const ZIP_SPEED := 1150.0
const STEP_SPEED := 700.0

var player: CharacterBody2D
var target: Node2D
var active: Node2D
var hanging := false
var stepping := false
var heading := 1.0
var legs: Array[Vector2] = []
var _scan := 0.0
var _miss := 0.0
var _miss_at := Vector2.ZERO


func _ready() -> void:
	player = get_parent()
	top_level = true
	z_index = 6


func busy() -> bool:
	return active != null


func hand() -> Vector2:
	return player.global_position + Vector2(10.0 * player.facing, -26.0)


# Returns true while the grapple is moving or holding the hero.
func update(delta: float) -> bool:
	_miss = maxf(_miss - delta, 0.0)
	if not player.has_grapple:
		_set_target(null)
		return false
	var pressed: bool = Input.is_action_just_pressed("grapple") and player.input_lock <= 0.0
	if active and not hanging:
		_zip(delta)
		queue_redraw()
		return true
	_scan -= delta
	if _scan <= 0.0 or pressed:
		_scan = 0.05
		_set_target(find_target())
	queue_redraw()
	if pressed:
		if target:
			fire(target)
			return true
		_miss = 0.18
		_miss_at = hand() + Vector2(player.facing * 90.0, -110.0)
	if hanging:
		player.velocity = Vector2.ZERO
		if Input.is_action_just_pressed("jump"):
			release()
			player.velocity.y = player.JUMP_VELOCITY * 0.8
			return false
		var touch: bool = Controls.wants_touch_controls() and not Controls.using_controller
		# A firm push down lets go. Leaning sideways to steer does not.
		if not touch and Input.is_action_just_pressed("crouch") and absf(Controls.move_axis()) < 0.3:
			release()
			return false
		return true
	return false


func fire(anchor: Node2D) -> void:
	legs = path_to(player.global_position, anchor.via)
	active = anchor
	hanging = false
	stepping = false
	var dx: float = anchor.via.x - player.global_position.x
	if absf(dx) > 30.0:
		heading = signf(dx)
		player.facing = heading
	player._set_crouch(false)
	player.dash_timer = 0.0
	player.jump_buffer_timer = 0.0
	player.coyote_timer = 0.0
	_set_target(null)
	Sfx.play("grapple", -4.0)


func release() -> void:
	active = null
	hanging = false
	stepping = false
	player.velocity = Vector2.ZERO
	player.grab_cooldown = 0.4
	queue_redraw()


func _zip(delta: float) -> void:
	var goal: Vector2 = active.land if stepping else legs[0]
	var speed := STEP_SPEED if stepping else ZIP_SPEED
	var before := player.global_position
	player.global_position = before.move_toward(goal, speed * delta)
	player.velocity = (player.global_position - before) / maxf(delta, 0.001)
	if player.global_position.distance_to(goal) > 0.5:
		return
	if not stepping and legs.size() > 1:
		legs.pop_front()
		return
	if active.hangs:
		hanging = true
		player.velocity = Vector2.ZERO
		_scan = 0.0
	elif not stepping:
		stepping = true
		var dx: float = active.land.x - goal.x
		if absf(dx) > 4.0:
			player.facing = signf(dx)
	else:
		release()
		player.velocity = Vector2(0, 60)
		player.move_and_slide()


func _set_target(next: Node2D) -> void:
	if target and is_instance_valid(target):
		target.lit = false
	target = next
	if target:
		target.lit = true


func find_target() -> Node2D:
	var here := player.global_position
	var steer: float = Controls.move_axis()
	steer = signf(steer) if absf(steer) > 0.3 else 0.0
	var stick: Vector2 = Controls.stick_aim()
	var mouse_pick := false
	if stick.length() <= 0.5 and player.aiming and player.mouse_aim_timer > 0.0:
		stick = player.aim_dir
		mouse_pick = true
	var best: Node2D = null
	var best_score := INF
	for anchor in get_tree().get_nodes_in_group("grapple_anchor"):
		if anchor == active or not anchor.enabled:
			continue
		var to: Vector2 = anchor.via - here
		var dist := to.length()
		if dist > anchor.reach or dist < 60.0:
			continue
		var end: Vector2 = anchor.via if anchor.hangs else anchor.land
		var rise := here.y - end.y
		if not hanging:
			# Rings lead up or across. Dropping down needs no help.
			if rise < -60.0:
				continue
			if rise < 60.0 and not anchor.hangs and not _gap_between(here, end):
				continue
		elif rise < -200.0:
			continue
		var score := dist
		if anchor.hangs and not hanging and here.y > anchor.via.y and here.y < anchor.via.y + 150.0:
			score -= 150.0
		var side := signf(to.x) if absf(to.x) > 50.0 else 0.0
		if steer != 0.0 and side == -steer:
			score += 700.0
		elif steer == 0.0 and hanging and side == -heading:
			score += 700.0
		if stick.length() > 0.5:
			score += (1.0 - stick.normalized().dot(to.normalized())) * (250.0 if mouse_pick else 400.0)
		if score < best_score and not path_to(here, anchor.via).is_empty():
			best_score = score
			best = anchor
	return best


# True when there is open air under the line between two standing spots.
func _gap_between(a: Vector2, b: Vector2) -> bool:
	var space := player.get_world_2d().direct_space_state
	var mid := (a + b) * 0.5
	var q := PhysicsRayQueryParameters2D.create(mid, mid + Vector2(0, 120), 1)
	return space.intersect_ray(q).is_empty()


# Straight to the ring when nothing is in the way. Otherwise slide under it, then go up.
func path_to(from: Vector2, to: Vector2) -> Array[Vector2]:
	if clear_path(from, to):
		return [to]
	var corner := Vector2(to.x, from.y - 6.0)
	if absf(to.x - from.x) < 260.0 and to.y < from.y and clear_path(from, corner) and clear_path(corner, to):
		return [corner, to]
	return []


func clear_path(from: Vector2, to: Vector2) -> bool:
	for off in [Vector2(0, 0), Vector2(-12, -34), Vector2(12, -34), Vector2(-12, 30), Vector2(12, 30)]:
		if _blocked(from + off, to + off):
			return false
	return true


func _blocked(from: Vector2, to: Vector2) -> bool:
	var space := player.get_world_2d().direct_space_state
	var skip: Array[RID] = []
	for i in 8:
		var q := PhysicsRayQueryParameters2D.create(from, to, 1, skip)
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			return false
		if not _one_way(hit["collider"]):
			return true
		skip.append(hit["rid"])
	return false


func _one_way(body: Object) -> bool:
	for child in (body as Node).get_children():
		if child is CollisionShape2D:
			return child.one_way_collision
	return false


func _draw() -> void:
	var from := hand()
	if active and not stepping:
		var to := active.global_position
		if to.y > active.via.y and from.y < to.y + 40.0:
			# Past a low-hung ring, the line runs on up its chain.
			to = Vector2(to.x, active.via.y - 70.0)
		draw_line(from, to, Color(0.05, 0.05, 0.05, 0.8), 5.0, true)
		draw_line(from, to, Color(0.85, 0.95, 0.85), 2.5, true)
	elif _miss > 0.0:
		draw_line(from, from.lerp(_miss_at, _miss / 0.18), Color(0.8, 0.8, 0.8, 0.7), 2.0, true)
