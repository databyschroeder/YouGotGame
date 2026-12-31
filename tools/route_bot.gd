extends RefCounted

# Drives the hero with the same inputs a player uses. No teleporting.

var tree: SceneTree
var main: Node
var player: CharacterBody2D
var controls: Node
var fight := false
var error := ""
var frames := 0
var damage_taken := 0
var _last_health := 20
var _jump_cool := 0


func _init(t: SceneTree, m: Node) -> void:
	tree = t
	main = m
	player = m.get_node("Player")
	controls = t.root.get_node("Controls")
	controls.scripted = true


func tick() -> void:
	if fight:
		_fight()
	await tree.physics_frame
	frames += 1
	_jump_cool -= 1


func _fight() -> void:
	if player.health < _last_health:
		damage_taken += _last_health - player.health
	if player.health < 8:
		player.heal()
	_last_health = player.health
	var best: Node2D = null
	var best_d := 480.0
	for enemy in tree.get_nodes_in_group("enemy"):
		if enemy.is_queued_for_deletion():
			continue
		var d: float = enemy.global_position.distance_to(player.global_position)
		if d < best_d and absf(enemy.global_position.y - player.global_position.y) < 260.0:
			var q := PhysicsRayQueryParameters2D.create(player.global_position + Vector2(0, -23), enemy.global_position, 1)
			if player.get_world_2d().direct_space_state.intersect_ray(q).is_empty():
				best = enemy
				best_d = d
	if best:
		# Save scatter shells for the blast door.
		if player.weapon_id == "scatter":
			player.weapon_id = "pistol"
		aim_at(best.global_position)
		Input.action_press("shoot")
	else:
		stop_aim()


func aim_at(point: Vector2) -> void:
	controls.touch_aiming = true
	controls.touch_aim = (point - (player.global_position + Vector2(0, -23))).normalized()


func stop_aim() -> void:
	controls.touch_aiming = false
	Input.action_release("shoot")


func move(dir: float) -> void:
	if dir > 0.0:
		Input.action_release("move_left")
		Input.action_press("move_right")
	elif dir < 0.0:
		Input.action_release("move_right")
		Input.action_press("move_left")
	else:
		Input.action_release("move_left")
		Input.action_release("move_right")


func jump() -> void:
	if _jump_cool > 0:
		return
	_jump_cool = 6
	Input.action_press("jump")
	await tick()
	await tick()
	Input.action_release("jump")


func fail(what: String) -> bool:
	move(0)
	stop_aim()
	error = "%s at %s" % [what, player.global_position.round()]
	return false


func settle() -> void:
	move(0)
	for i in 120:
		await tick()
		if player.hanging:
			await jump()
		elif player.is_on_floor() and i > 3:
			return


# Walk to x, hopping over anything in the way.
func walk(x: float) -> bool:
	var stuck := 0
	var last := player.global_position.x
	for i in 4000:
		var dx := x - player.global_position.x
		if absf(dx) < 10.0 or main.won:
			move(0)
			return true
		move(signf(dx))
		if player.hanging:
			await jump()
			continue
		if absf(player.global_position.x - last) < 0.5:
			stuck += 1
		else:
			stuck = 0
		last = player.global_position.x
		if player.is_on_floor() and (stuck > 2 or _wall_ahead(signf(dx))):
			await jump()
		if stuck > 240:
			return fail("Stuck walking to %d" % x)
		await tick()
	return fail("Timed out walking to %d" % x)


func _wall_ahead(dir: float) -> bool:
	var from := player.global_position + Vector2(0, 30)
	var q := PhysicsRayQueryParameters2D.create(from, from + Vector2(dir * 50.0, 0), 5, [player.get_rid()])
	return not player.get_world_2d().direct_space_state.intersect_ray(q).is_empty()


# Jump up onto a surface whose top is `top`, steering toward x.
func hop(x: float, top: float) -> bool:
	await settle()
	for i in 600:
		var feet := player.global_position.y + 40.0
		var dx := x - player.global_position.x
		if player.hanging:
			move(0)
			await jump()
			continue
		if player.is_on_floor() and absf(feet - top) < 6.0:
			return await walk(x)
		move(signf(dx) if absf(dx) > 8.0 else 0.0)
		if player.is_on_floor():
			await jump()
		await tick()
	return fail("Could not hop to (%d, %d)" % [x, top])


# Climb a column of rungs by jumping straight up.
func climb(x: float, top: float) -> bool:
	if not await walk(x):
		return false
	await settle()
	for i in 1500:
		var feet := player.global_position.y + 40.0
		if player.hanging:
			await jump()
			continue
		if player.is_on_floor():
			if feet <= top + 6.0:
				move(0)
				return true
			await jump()
		var dx := x - player.global_position.x
		move(signf(dx) if absf(dx) > 10.0 else 0.0)
		await tick()
	return fail("Could not climb at %d to %d" % [x, top])


func drop() -> bool:
	await settle()
	var start := player.global_position.y
	Input.action_press("crouch")
	await tick()
	await tick()
	_jump_cool = 0
	await jump()
	Input.action_release("crouch")
	for i in 10:
		await tick()
	await settle()
	if player.global_position.y < start + 40.0:
		return fail("Could not drop through")
	return true


func press(action: String) -> void:
	Input.action_press(action)
	await tick()
	await tick()
	Input.action_release(action)
	await tick()


# Descend through a floor grate.
func descend(x: float) -> bool:
	if not await walk(x):
		return false
	await settle()
	if not player.on_hatch():
		return fail("No grate at %d" % x)
	await press("takedown")
	for i in 20:
		await tick()
	await settle()
	return true


# Fire the grapple at a named ring, steering toward it like a player would.
func grapple(id: String) -> bool:
	var ring: Node2D = main.get_node_or_null("Level/Geometry/Depths/Ring" + id)
	if ring == null:
		ring = main.get_node_or_null("Level/Geometry/Culvert/Ring" + id)
	if ring == null:
		ring = main.get_node_or_null("Level/Geometry/Drain/Ring" + id)
	if ring == null:
		ring = main.get_node("Level/Geometry/Basement/Ring" + id)
	var g = player.grapple
	if not g.hanging:
		await settle()
	var dx: float = ring.via.x - player.global_position.x
	move(signf(dx) if absf(dx) > 60.0 else 0.0)
	aim_at(ring.via)
	var picked = g.find_target()
	if picked != ring:
		return fail("Grapple picked %s instead of %s" % [picked.name if picked else "nothing", id])
	var was_fighting := fight
	fight = false
	await press("grapple")
	move(0)
	controls.touch_aiming = false
	fight = was_fighting
	for i in 240:
		if not g.busy() or g.hanging:
			break
		await tick()
	if ring.hangs:
		return true if g.active == ring and g.hanging else fail("Did not hang on " + id)
	await settle()
	if player.global_position.distance_to(ring.land) > 30.0:
		return fail("Grapple did not land at " + id)
	return true


# Down the logging-road hatch, across the culvert, and back up with the sluice wheel.
func culvert_route() -> bool:
	if player.global_position.y < 1180.0:
		if not await drop():
			return false
		if player.global_position.y < 1180.0 and not await drop():
			return false
	var steps := [
		["descend", 16440.0], ["walk", 17420.0], ["grapple", "CulvE"],
		["descend", 18600.0], ["walk", 18840.0], ["climb", 18600.0, 2040.0],
		["walk", 17940.0], ["grapple", "CulvW"],
		["walk", 17120.0], ["climb", 17120.0, 1280.0],
	]
	for s in steps:
		var ok := false
		match s[0]:
			"descend":
				ok = await descend(s[1])
			"walk":
				ok = await walk(s[1])
			"grapple":
				ok = await grapple(s[1])
			"climb":
				ok = await climb(s[1], s[2])
		if not ok:
			return false
		print("  ok  culvert ", s[0], " ", s[1])
	return true


# Down the city-street hatch, across the storm drain, and up into the alley with the valve.
func drain_route() -> bool:
	if player.global_position.y < 1180.0:
		if not await drop():
			return false
		if player.global_position.y < 1180.0 and not await drop():
			return false
	var steps := [
		["descend", 20720.0], ["walk", 21580.0], ["grapple", "DrainE"],
		["descend", 22680.0], ["walk", 23240.0], ["climb", 22680.0, 2040.0],
		["walk", 23480.0], ["climb", 23480.0, 1280.0],
	]
	for s in steps:
		var ok := false
		match s[0]:
			"descend":
				ok = await descend(s[1])
			"walk":
				ok = await walk(s[1])
			"grapple":
				ok = await grapple(s[1])
			"climb":
				ok = await climb(s[1], s[2])
		if not ok:
			return false
		print("  ok  drain ", s[0], " ", s[1])
	return true


# Down the lobby hatch, across the basement, and up into the offices with the breaker.
func basement_route() -> bool:
	if player.global_position.y < 1180.0:
		if not await drop():
			return false
		if player.global_position.y < 1180.0 and not await drop():
			return false
	var steps := [
		["descend", 24560.0], ["walk", 25260.0], ["grapple", "BaseE"],
		["descend", 26420.0], ["walk", 27240.0], ["climb", 26420.0, 2040.0],
		["walk", 27080.0], ["climb", 27080.0, 1280.0],
	]
	for s in steps:
		var ok := false
		match s[0]:
			"descend":
				ok = await descend(s[1])
			"walk":
				ok = await walk(s[1])
			"grapple":
				ok = await grapple(s[1])
			"climb":
				ok = await climb(s[1], s[2])
		if not ok:
			return false
		print("  ok  basement ", s[0], " ", s[1])
	return true


# The whole trip under the mountain, from the holding room to Records.
func depths_route() -> bool:
	var steps := [
		["descend", 7400.0], ["descend", 2900.0], ["descend", 5400.0], ["walk", 2350.0],
		["walk", 6800.0], ["grapple", "Climb"], ["grapple", "SpillW"], ["grapple", "Hang1"], ["grapple", "Hang2"],
		["grapple", "SpillE"], ["walk", 9300.0], ["grapple", "LiftMid"], ["grapple", "LiftTop"],
		["walk", 8980.0], ["walk", 8660.0], ["grapple", "Exit"],
	]
	for s in steps:
		var ok := false
		match s[0]:
			"descend":
				ok = await descend(s[1])
			"walk":
				ok = await walk(s[1])
			"grapple":
				ok = await grapple(s[1])
		if not ok:
			return false
		print("  ok  ", s[0], " ", s[1])
	return true
