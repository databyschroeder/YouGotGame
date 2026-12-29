extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	for i in 8:
		await physics_frame

	for enemy in main.get_node("Enemies").get_children():
		enemy.queue_free()

	var player: CharacterBody2D = main.get_node("Player")
	player.global_position = Vector2(2200, 1240)
	player.velocity = Vector2.ZERO
	for i in 10:
		await physics_frame

	Input.action_press("move_right")
	for i in 120:
		await physics_frame
		if player.global_position.x >= 2620.0:
			break
	Input.action_release("move_right")
	if player.global_position.x < 2620.0:
		_fail("Floor path through the Deep Tunnels is blocked. pos=%s" % player.global_position)
		return

	player.global_position = Vector2(2760, 1240)
	player.velocity = Vector2.ZERO
	for i in 8:
		await physics_frame
	Input.action_press("move_right")
	for i in 140:
		if i % 16 == 0:
			Input.action_press("jump")
		if i % 16 == 2:
			Input.action_release("jump")
		await physics_frame
		if player.global_position.x >= 3100.0:
			break
	Input.action_release("jump")
	Input.action_release("move_right")
	if player.global_position.x < 3100.0:
		_fail("Could not continue past the tunnel cache. pos=%s" % player.global_position)
		return

	player.global_position = Vector2(2480, 1240)
	player.velocity = Vector2.ZERO
	for i in 8:
		await physics_frame
	Input.action_press("jump")
	Input.action_press("move_right")
	await physics_frame
	Input.action_release("jump")
	var max_x := player.global_position.x
	for i in 28:
		await physics_frame
		max_x = maxf(max_x, player.global_position.x)
	Input.action_release("move_right")
	if max_x < 2680.0:
		_fail("Jump through the Deep Tunnels door is blocked. x=%s" % max_x)
		return

	print("TUNNEL_BLOCK_TEST_PASS")
	quit(0)


func _climb_left(player: CharacterBody2D, platform_top: float) -> bool:
	for i in 90:
		Input.action_press("move_left")
		if player.is_on_floor() and player.global_position.y > platform_top + 10.0:
			Input.action_press("jump")
		else:
			Input.action_release("jump")
		await physics_frame
		if player.is_on_floor() and player.global_position.y <= platform_top - 20.0:
			Input.action_release("move_left")
			Input.action_release("jump")
			return true
	Input.action_release("move_left")
	Input.action_release("jump")
	return false


func _climb_to(player: CharacterBody2D, start: Vector2, platform_top: float) -> bool:
	player.global_position = start
	player.velocity = Vector2.ZERO
	for i in 8:
		await physics_frame
	for i in 90:
		Input.action_press("move_right")
		if player.is_on_floor() and player.global_position.y > platform_top + 10.0:
			Input.action_press("jump")
		else:
			Input.action_release("jump")
		await physics_frame
		if player.is_on_floor() and player.global_position.y <= platform_top - 20.0:
			Input.action_release("move_right")
			Input.action_release("jump")
			return true
	Input.action_release("move_right")
	Input.action_release("jump")
	return false


func _fail(message: String) -> void:
	push_error("TUNNEL_BLOCK_TEST_FAIL: " + message)
	quit(1)
