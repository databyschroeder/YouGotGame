extends SceneTree

# The woods culvert: hatches, the grapple gap, the sluice, and the timber yard gate.

const Bot := preload("res://tools/route_bot.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	Engine.physics_ticks_per_second = 240
	Engine.time_scale = 4.0
	Engine.max_physics_steps_per_frame = 16
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	for i in 8:
		await physics_frame
	for enemy in main.get_node("Enemies").get_children():
		enemy.queue_free()
	var bot := Bot.new(self, main)
	var p: CharacterBody2D = bot.player
	p.has_grapple = true
	main.locks["grapple"] = true
	main.key_taken = true
	var road := main.get_node_or_null("RoadGate")
	if road:
		road.queue_free()
	p.global_position = Vector2(15840, 1240)
	p.velocity = Vector2.ZERO
	await bot.settle()

	if main.get_node_or_null("YardGate") == null or main.get_node_or_null("YardChain") == null or main.get_node_or_null("Level/Geometry/Route/YardWall") == null:
		return _fail("Yard gate is missing")
	if not await bot.walk(17400.0):
		return _fail(bot.error)
	await bot.walk(18200.0)
	if p.global_position.x > 17720.0:
		return _fail("Walked through the shut yard gate")
	p.global_position = Vector2(16850, 1240)
	p.velocity = Vector2.ZERO
	if not await bot.climb(16850.0, 600.0):
		return _fail(bot.error)
	await bot.walk(18300.0)
	if p.global_position.x > 17720.0:
		return _fail("Walked through the shut yard chain on the catwalk")

	p.global_position = Vector2(15840, 1240)
	await bot.settle()
	if not await bot.culvert_route():
		return _fail(bot.error)
	if not main.locks.get("sluice", false):
		return _fail("Sluice wheel was not taken")
	if main.get_node_or_null("YardGate") != null or main.get_node_or_null("YardChain") != null or main.get_node_or_null("Level/Geometry/Route/YardWall") != null:
		return _fail("Yard gate stayed shut")
	if p.global_position.y > 1300.0:
		return _fail("Did not climb back to the logging road")
	if not await bot.walk(18200.0):
		return _fail(bot.error)
	if p.global_position.x < 18000.0:
		return _fail("Yard gate still blocked the road")
	p.global_position = Vector2(16850, 1240)
	p.velocity = Vector2.ZERO
	if not await bot.climb(16850.0, 600.0):
		return _fail(bot.error)
	if not await bot.walk(18300.0):
		return _fail(bot.error)
	print("CULVERT_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	print("CULVERT_TEST_FAIL: " + message)
	quit(1)
