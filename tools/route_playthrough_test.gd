extends SceneTree

# Plays the whole rescue from the cave mouth to the extract with real movement, jumps, and shots.
# Guards stay in. The bot shoots them and is topped up when hurt, so the run checks that the route can be finished.

const Bot := preload("res://tools/route_bot.gd")

var main: Node
var bot


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	Engine.physics_ticks_per_second = 240
	Engine.time_scale = 4.0
	Engine.max_physics_steps_per_frame = 16
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	for i in 8:
		await physics_frame
	bot = Bot.new(self, main)
	bot.fight = true
	var guards: int = main.remaining
	var ok: bool = await _play()
	bot.move(0)
	bot.stop_aim()
	if not ok:
		print("ROUTE_PLAYTHROUGH_TEST_FAIL: ", bot.error)
		quit(1)
		return
	print("Played %.1f minutes of game time. Guards down: %d of %d. Damage taken: %d. Rooms mapped: %d" % [bot.frames / 60.0 / 60.0, guards - main.remaining, guards, bot.damage_taken, main.get_node("HUD/Map").visited.size()])
	print("ROUTE_PLAYTHROUGH_TEST_PASS")
	quit(0)


func _check(cond: bool, what: String) -> bool:
	if not cond:
		return bot.fail(what)
	print("  ok  ", what)
	return true


func _steps(list: Array) -> bool:
	for s in list:
		var ok := false
		match s[0]:
			"walk":
				ok = await bot.walk(s[1])
			"hop":
				ok = await bot.hop(s[1], s[2])
			"climb":
				ok = await bot.climb(s[1], s[2])
			"drop":
				ok = await bot.drop()
			"settle":
				await bot.settle()
				ok = true
		if not ok:
			return false
	return true


func _play() -> bool:
	var p = bot.player
	if not await _steps([["walk", 1300.0], ["hop", 1420.0, 1180.0], ["walk", 1520.0], ["hop", 1640.0, 1080.0], ["walk", 1730.0]]):
		return false
	if not _check(p.unlocked.get("smg", false), "SMG taken"):
		return false
	if not await _steps([["walk", 3840.0], ["hop", 3960.0, 1180.0], ["walk", 4030.0], ["hop", 4120.0, 1080.0], ["walk", 4170.0]]):
		return false
	if not _check(p.unlocked.get("scatter", false), "Scatter Gun taken"):
		return false
	bot.fight = false
	bot.stop_aim()
	if not await _steps([["drop"]]):
		return false
	p.weapon_id = "scatter"
	await bot.settle()
	for i in 600:
		if main.door_open:
			break
		bot.aim_at(Vector2(4300, 1160))
		Input.action_press("shoot")
		await bot.tick()
	bot.stop_aim()
	bot.fight = true
	if not _check(main.door_open, "Blast door broken"):
		return false
	if not await _steps([["walk", 6200.0]]):
		return false
	if not _check(main.crew_found, "Crew found"):
		return false
	if not await bot.depths_route():
		return false
	if not _check(main.release_taken, "Gate release taken"):
		return false
	if not await _steps([["walk", 10400.0]]):
		return false
	if not _check(main._goal_now().contains("winch"), "Goal points to the winch handle"):
		return false
	if not await _steps([["climb", 12530.0, 600.0], ["climb", 11330.0, 360.0], ["walk", 10960.0]]):
		return false
	if not _check(main.locks.get("winch", false), "Winch handle taken"):
		return false
	if not await _steps([["drop"], ["walk", 10900.0], ["drop"], ["walk", 14480.0], ["hop", 14600.0, 1180.0], ["walk", 14670.0], ["hop", 14800.0, 1080.0], ["hop", 14800.0, 980.0], ["walk", 14990.0]]):
		return false
	if not _check(main.key_taken, "Cabin key taken"):
		return false
	if not await bot.culvert_route():
		return false
	if not _check(main.locks.get("sluice", false), "Sluice wheel taken"):
		return false
	if not await _steps([["walk", 17120.0], ["settle"], ["climb", 16850.0, 600.0], ["climb", 19390.0, 360.0], ["walk", 19660.0]]):
		return false
	if not _check(main.locks.get("checkpoint", false), "Checkpoint pass taken"):
		return false
	if not await bot.drain_route():
		return false
	if not _check(main.locks.get("valve", false), "Drain valve taken"):
		return false
	if not await _steps([["walk", 22480.0], ["hop", 22600.0, 1180.0], ["walk", 22670.0], ["hop", 22800.0, 1080.0], ["hop", 22800.0, 980.0], ["walk", 22950.0]]):
		return false
	if not _check(main.pass_taken, "Building key taken"):
		return false
	if not await bot.basement_route():
		return false
	if not _check(main.locks.get("breaker", false), "Plant breaker taken"):
		return false
	if not await _steps([["walk", 25590.0], ["climb", 25590.0, 600.0], ["climb", 26230.0, 340.0], ["walk", 25380.0]]):
		return false
	if not _check(main.locks.get("override", false), "Security override taken"):
		return false
	if not await _steps([["drop"], ["drop"], ["walk", 29000.0]]):
		return false
	for i in 10:
		await bot.tick()
	return _check(main.won, "Crew called out at the extract")
