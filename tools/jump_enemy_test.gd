extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	await process_frame
	await physics_frame
	await physics_frame

	for enemy in main.get_node("Enemies").get_children():
		if enemy.name != "MouthA":
			enemy.queue_free()
	await physics_frame

	var player: CharacterBody2D = main.get_node("Player")
	var enemy: CharacterBody2D = main.get_node("Enemies/MouthA")
	enemy.set_physics_process(false)
	enemy.global_position = Vector2(360, 1245)
	enemy.velocity = Vector2.ZERO
	player.global_position = Vector2(260, 1240)
	player.velocity = Vector2.ZERO

	for i in 8:
		await physics_frame

	Input.action_press("move_right")
	for i in 25:
		await physics_frame
	var blocked_x := player.global_position.x
	if blocked_x > enemy.global_position.x - 8.0:
		Input.action_release("move_right")
		_fail("Soldier did not block the player. pos=%s enemy=%s" % [player.global_position, enemy.global_position])
		return

	Input.action_press("jump")
	await physics_frame
	Input.action_release("jump")
	var passed := false
	for i in 50:
		await physics_frame
		if player.global_position.x > enemy.global_position.x + 28.0:
			passed = true
			break
	Input.action_release("move_right")
	if not passed:
		_fail("Player could not jump the soldier. pos=%s enemy=%s" % [player.global_position, enemy.global_position])
		return

	print("JUMP_ENEMY_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error("JUMP_ENEMY_TEST_FAIL: " + message)
	quit(1)
