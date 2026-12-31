extends SceneTree

# The city storm drain: hatches, the grapple gap, the valve, and the alley gate.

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
	main.locks["checkpoint"] = true
	var checkpoint := main.get_node_or_null("CheckpointGate")
	if checkpoint:
		checkpoint.queue_free()
	p.global_position = Vector2(20540, 1240)
	p.velocity = Vector2.ZERO
	await bot.settle()

	if main.get_node_or_null("AlleyGate") == null:
		return _fail("Alley gate is missing")
	if not await bot.walk(22180.0):
		return _fail(bot.error)
	await bot.walk(23000.0)
	if p.global_position.x > 22620.0:
		return _fail("Walked through the shut alley gate")

	p.global_position = Vector2(20540, 1240)
	await bot.settle()
	if not await bot.drain_route():
		return _fail(bot.error)
	if not main.locks.get("valve", false):
		return _fail("Drain valve was not taken")
	if main.get_node_or_null("AlleyGate") != null:
		return _fail("Alley gate stayed shut")
	if p.global_position.y > 1300.0:
		return _fail("Did not climb back into the alley")
	if not await bot.walk(22200.0):
		return _fail(bot.error)
	if p.global_position.x > 22340.0:
		return _fail("Alley gate still blocked the street")
	print("DRAIN_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	print("DRAIN_TEST_FAIL: " + message)
	quit(1)
