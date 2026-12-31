extends SceneTree

# The building basement: hatches, the grapple gap, the breaker, and the server stair.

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
	main.pass_taken = true
	var lobby := main.get_node_or_null("LobbyGate")
	if lobby:
		lobby.queue_free()
	p.global_position = Vector2(24340, 1240)
	p.velocity = Vector2.ZERO
	await bot.settle()

	if main.get_node_or_null("StairGate") == null:
		return _fail("Server stair gate is missing")
	if not await bot.walk(25280.0):
		return _fail(bot.error)
	await bot.walk(25800.0)
	if p.global_position.x > 25620.0:
		return _fail("Walked through the shut server stair")

	p.global_position = Vector2(24340, 1240)
	await bot.settle()
	if not await bot.basement_route():
		return _fail(bot.error)
	if not main.locks.get("breaker", false):
		return _fail("Plant breaker was not taken")
	if main.get_node_or_null("StairGate") != null:
		return _fail("Server stair stayed shut")
	if main.get_node_or_null("Level/Geometry/Route/StairWall") != null:
		return _fail("Server stair wall stayed up")
	if p.global_position.y > 1300.0:
		return _fail("Did not climb back into the offices")
	if not await bot.walk(25590.0):
		return _fail(bot.error)
	if p.global_position.x > 25640.0:
		return _fail("Server stair still blocked the lobby")
	print("BASEMENT_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	print("BASEMENT_TEST_FAIL: " + message)
	quit(1)
