extends SceneTree

# The lower levels and the grapple: the trip down and back, every side path, saving, and the controls.

const Bot := preload("res://tools/route_bot.gd")
const DepthsMap := preload("res://scripts/depths_map.gd")

var main: Node
var bot
var p: CharacterBody2D


func _initialize() -> void:
	call_deferred("_run")


func _start() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	for i in 6:
		await physics_frame
	for enemy in main.get_node("Enemies").get_children():
		enemy.queue_free()
	bot = Bot.new(self, main)
	p = bot.player


func _place(at: Vector2) -> void:
	p.grapple.release()
	p.global_position = at
	p.velocity = Vector2.ZERO
	await bot.settle()


func _run() -> void:
	Engine.physics_ticks_per_second = 240
	Engine.time_scale = 4.0
	Engine.max_physics_steps_per_frame = 16
	await _start()
	p.unlock_weapon("smg")
	p.unlock_weapon("scatter")
	main.get_node("Door").queue_free()
	main.door_open = true
	await _place(Vector2(6200, 1240))
	await process_frame
	await process_frame
	if not main.crew_found or not main._goal_now().contains("engineer"):
		return _fail("Goal after the crew is wrong: " + main._goal_now())
	main._update_guide()
	if not main.guide.points.has(DepthsMap.NODES["entry"]) or main.guide.goal != DepthsMap.GRAPPLE_AT:
		return _fail("Guide does not lead down to the engineer")

	# Without the grapple the rings do nothing and Gate Control stays shut.
	await _place(Vector2(6800, 3560))
	await bot.press("grapple")
	if p.grapple.busy() or p.global_position.y < 3500.0:
		return _fail("Grappled without owning the grapple")
	for i in 3:
		await bot.jump()
		await bot.settle()
	if p.global_position.y < 3500.0:
		return _fail("Climbed the chasm without the grapple")
	await _place(Vector2(8660, 1240))
	if p.on_hatch():
		return _fail("Exit hatch was open before the release")
	await _place(Vector2(8200, 2000))
	bot.move(1)
	for i in 60:
		await bot.tick()
	bot.move(0)
	if p.global_position.x > 8300.0:
		return _fail("Walked through the Gate Control bulkhead")

	# Side rooms open before the grapple.
	await _place(Vector2(7400, 2000))
	if not await bot.walk(8160.0):
		return _fail(bot.error)
	if p.charges != 1:
		return _fail("No breach charge in the lower archive")
	if not await bot.walk(1040.0):
		return _fail(bot.error)
	await bot.press("takedown")
	if not await bot.walk(480.0):
		return _fail(bot.error)
	if p.max_health != 24:
		return _fail("Deep Cache armor missing")
	await _place(Vector2(5400, 3560))
	if not await bot.walk(9400.0):
		return _fail(bot.error)

	# Ladders lead back up.
	await _place(Vector2(5400, 3560))
	if not await bot.climb(5400.0, 2800.0) or not await bot.climb(2900.0, 2040.0) or not await bot.climb(7400.0, 1280.0):
		return _fail(bot.error)
	print("  ok  ladders back up")

	# The full trip.
	if not await bot.depths_route():
		return _fail(bot.error)
	if not p.has_grapple or not main.release_taken or main.get_node_or_null("WalkGate") != null:
		return _fail("The trip did not open the walk-out gate")
	if p.global_position.y > 1250.0:
		return _fail("Did not come out in Records")

	# Side paths that need the grapple.
	var sides := [
		[Vector2(6800, 3560), [["g", "Climb"], ["g", "SpillW"], ["g", "Hang1"], ["g", "Hang2"], ["g", "Hang1"], ["g", "SpillW"], ["w", 6150.0], ["g", "WallE"], ["w", 5700.0], ["g", "WallW"]]],
		[Vector2(9300, 2760), [["w", 7800.0], ["g", "Hang2"], ["g", "Hang1"], ["g", "SpillW"]]],
		[Vector2(1510, 2000), [["g", "Sump"], ["w", 1600.0]]],
		[Vector2(1800, 2760), [["g", "BunkerE"], ["w", 1000.0], ["w", 1380.0], ["g", "BunkerW"]]],
		[Vector2(1880, 3560), [["g", "Grotto"], ["w", 1200.0]]],
		[Vector2(3380, 3560), [["g", "OreW"], ["w", 3900.0]]],
		[Vector2(4420, 3560), [["g", "OreE"]]],
		[Vector2(860, 1240), [["g", "Loft"], ["w", 1150.0]]],
		[Vector2(1900, 1040), [["g", "Falls"], ["w", 2420.0]]],
		[Vector2(5100, 720), [["g", "Watch"], ["w", 5480.0]]],
		[Vector2(6600, 600), [["g", "Warden"], ["w", 7280.0]]],
		[Vector2(8100, 2000), [["w", 8660.0], ["g", "Exit"]]],
	]
	for side in sides:
		await _place(side[0])
		for s in side[1]:
			var ok: bool
			if s[0] == "g":
				ok = await bot.grapple(s[1])
			else:
				ok = await bot.walk(s[1])
			if not ok:
				return _fail(bot.error)
		print("  ok  side path from ", side[0])
	if p.max_health != 36:
		return _fail("Expected four new armor pickups. max=%d" % p.max_health)

	# Letting go of a hanging ring.
	await _place(Vector2(6420, 2760))
	if not await bot.grapple("Hang1"):
		return _fail(bot.error)
	await bot.press("jump")
	await bot.settle()
	if p.grapple.busy() or p.global_position.y < 3500.0:
		return _fail("Jump did not let go of the ring")

	# Guide out from below.
	main._update_guide()
	if main.guide.points.size() < 3 or main.guide.points[main.guide.points.size() - 1] != main._guide_target():
		return _fail("Guide does not lead back to the surface")

	# Controller trigger and touch button.
	await _place(Vector2(1510, 2000))
	var pull := InputEventJoypadMotion.new()
	pull.axis = JOY_AXIS_TRIGGER_LEFT
	pull.axis_value = 1.0
	Input.parse_input_event(pull)
	for i in 4:
		await physics_frame
	if not p.grapple.busy():
		return _fail("Left trigger did not fire the grapple")
	pull = pull.duplicate()
	pull.axis_value = 0.0
	Input.parse_input_event(pull)
	for i in 90:
		await physics_frame
	await _place(Vector2(1510, 2000))
	var controls := root.get_node("Controls")
	controls.using_controller = false
	controls.using_touch = true
	for i in 3:
		await process_frame
	var touch: Control = main.get_node("HUD/TouchControls")
	if not touch.grapple_button.visible:
		return _fail("Touch grapple button is hidden")
	touch._handle_touch(0, touch.grapple_button.get_global_rect().get_center(), true)
	for i in 4:
		await physics_frame
	touch._handle_touch(0, Vector2.ZERO, false)
	if not p.grapple.busy():
		return _fail("Touch button did not fire the grapple")
	controls.using_touch = false
	for i in 90:
		await physics_frame

	# Back down the exit hatch, and the paged map.
	await _place(Vector2(8660, 1240))
	if not await bot.descend(8660.0) or p.global_position.y < 1990.0:
		return _fail("Could not go back down the exit hatch")
	var map: Control = main.get_node("HUD/Map")
	main._toggle_pause()
	main._show_full_map()
	if map.page != 0:
		return _fail("Map did not open on the mountain")
	main.menu.find_child("NextArea", true, false).pressed.emit()
	if map.page != 1:
		return _fail("Next area did not turn the map page")
	main._resume_rescue()

	# Saving.
	var data: Dictionary = main._snapshot()
	main.queue_free()
	await process_frame
	await _start()
	main.load_rescue(data)
	for i in 4:
		await process_frame
	if not p.has_grapple or not controls.has_grapple or main.get_node_or_null("Grapple") != null:
		return _fail("Grapple was lost across a save")
	if main.get_node_or_null("Level/Geometry/Depths/Bulkhead") != null or p.camera.limit_bottom != int(DepthsMap.BOTTOM):
		return _fail("Lower levels were not restored from a save")

	# A save from before the lower levels, already holding the release.
	main.queue_free()
	await process_frame
	await _start()
	main.load_rescue({"x": 9800.0, "y": 1240.0, "locks": {}, "door_open": true, "crew_found": true, "release_taken": true, "gone": ["Pickups/Release"]})
	for i in 4:
		await process_frame
	if main.get_node_or_null("WalkGate") != null or p.has_grapple or controls.has_grapple or main.get_node_or_null("Grapple") == null:
		return _fail("An older save did not carry over")
	print("DEPTHS_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	print("DEPTHS_TEST_FAIL: " + message)
	quit(1)
