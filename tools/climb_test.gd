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
		enemy.queue_free()

	var player: CharacterBody2D = main.get_node("Player")
	if not await _climb_to(player, Vector2(3860, 1250), 1180.0):
		_fail("Could not climb the first Scatter Gun step. pos=%s" % player.global_position)
		return
	if not await _climb_to(player, player.global_position, 1080.0):
		_fail("Could not climb onto the Scatter Gun platform. pos=%s" % player.global_position)
		return

	for i in 50:
		Input.action_press("move_right")
		await physics_frame
		if player.unlocked.get("scatter", false):
			Input.action_release("move_right")
			print("CLIMB_TEST_PASS")
			quit(0)
			return
	Input.action_release("move_right")
	_fail("Reached the platform but did not pick up the Scatter Gun. pos=%s" % player.global_position)


func _climb_to(player: CharacterBody2D, start: Vector2, platform_top: float) -> bool:
	player.global_position = start
	player.velocity = Vector2.ZERO
	for i in 10:
		await physics_frame

	for i in 180:
		if player.global_position.x < 4260.0:
			Input.action_press("move_right")
		else:
			Input.action_release("move_right")
		if player.hanging or (player.is_on_floor() and player.global_position.y > platform_top + 10.0):
			_tap_jump()
		await physics_frame
		if player.is_on_floor() and player.global_position.y <= platform_top + 40.0:
			Input.action_release("move_right")
			return true
	Input.action_release("move_right")
	return false


func _tap_jump() -> void:
	var press := InputEventKey.new()
	press.physical_keycode = KEY_SPACE
	press.pressed = true
	Input.parse_input_event(press)
	var release := InputEventKey.new()
	release.physical_keycode = KEY_SPACE
	release.pressed = false
	Input.parse_input_event(release)


func _fail(message: String) -> void:
	push_error("CLIMB_TEST_FAIL: " + message)
	quit(1)
