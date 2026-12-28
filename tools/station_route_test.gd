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
	if not await _climb_to(player, Vector2(4600, 1240), 1180.0, 1.0):
		_fail("Could not climb the first station deck. pos=%s" % player.global_position)
		return
	if not await _climb_to(player, player.global_position, 1080.0, 1.0):
		_fail("Could not climb the second station deck. pos=%s" % player.global_position)
		return
	if not await _climb_to(player, player.global_position, 980.0, -1.0):
		_fail("Could not climb the third station deck. pos=%s" % player.global_position)
		return
	if not await _climb_to(player, player.global_position, 880.0, 1.0):
		_fail("Could not climb the fourth station deck. pos=%s" % player.global_position)
		return
	if not await _climb_to(player, player.global_position, 760.0, 1.0):
		_fail("Could not climb into the service passage. pos=%s" % player.global_position)
		return

	player.global_position = Vector2(5300, 900)
	player.velocity = Vector2.ZERO
	for i in 20:
		await physics_frame
	if player.global_position.y > 1000.0 or player.global_position.x < 5140.0:
		_fail("Could not stand in the stores. pos=%s" % player.global_position)
		return

	player.global_position = Vector2(3120, 720)
	player.velocity = Vector2.ZERO
	for i in 10:
		await physics_frame
	Input.action_press("move_left")
	var dropped := false
	for i in 80:
		await physics_frame
		if player.global_position.y > 1100.0:
			dropped = true
			break
	Input.action_release("move_left")
	if not dropped:
		_fail("Service passage did not drop into the tunnels. pos=%s" % player.global_position)
		return
	if player.global_position.x > 3840.0 or player.global_position.x < 2560.0:
		_fail("Passage drop missed the Deep Tunnels. pos=%s" % player.global_position)
		return

	print("STATION_ROUTE_TEST_PASS")
	quit(0)


func _climb_to(player: CharacterBody2D, start: Vector2, platform_top: float, direction: float) -> bool:
	player.global_position = start
	player.velocity = Vector2.ZERO
	for i in 8:
		await physics_frame

	var action := "move_right" if direction > 0.0 else "move_left"
	for i in 200:
		Input.action_press(action)
		if player.hanging or (player.is_on_floor() and player.global_position.y > platform_top + 10.0):
			_tap_jump()
		await physics_frame
		if player.is_on_floor() and player.global_position.y <= platform_top + 40.0:
			Input.action_release(action)
			return true
	Input.action_release(action)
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
	push_error("STATION_ROUTE_TEST_FAIL: " + message)
	quit(1)
