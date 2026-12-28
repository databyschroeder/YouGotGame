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
	if not await _climb_to(player, Vector2(8000, 1240), 1180.0, 1.0):
		_fail("Could not climb the first records deck. pos=%s" % player.global_position)
		return
	if not await _climb_to(player, player.global_position, 1080.0, 1.0):
		_fail("Could not climb the second records deck. pos=%s" % player.global_position)
		return
	if not await _climb_to(player, player.global_position, 980.0, -1.0):
		_fail("Could not climb the third records deck. pos=%s" % player.global_position)
		return
	player.global_position = Vector2(8120, 940)
	player.velocity = Vector2.ZERO
	for i in 8:
		await physics_frame
	Input.action_press("move_right")
	var in_armory := false
	for i in 80:
		await physics_frame
		if player.is_on_floor() and player.global_position.x >= 8440.0 and player.global_position.y <= 1020.0:
			in_armory = true
			break
	Input.action_release("move_right")
	if not in_armory:
		_fail("Could not walk into the armory. pos=%s" % player.global_position)
		return

	if not await _jump_onto(player, Vector2(9080, 1240), 1180.0):
		_fail("Could not start the return passage climb. pos=%s" % player.global_position)
		return
	if not await _jump_onto(player, Vector2(9080, 1140), 1080.0):
		_fail("Could not climb the second return deck. pos=%s" % player.global_position)
		return
	if not await _jump_onto(player, Vector2(9080, 1040), 980.0):
		_fail("Could not climb the third return deck. pos=%s" % player.global_position)
		return
	if not await _jump_onto(player, Vector2(9080, 940), 880.0):
		_fail("Could not climb toward the return passage. pos=%s" % player.global_position)
		return
	if not await _jump_onto(player, Vector2(9080, 840), 760.0):
		_fail("Could not climb the return passage step. pos=%s" % player.global_position)
		return
	if not await _jump_onto(player, Vector2(9080, 720), 640.0):
		_fail("Could not climb into the return passage. pos=%s" % player.global_position)
		return

	player.global_position = Vector2(5960, 600)
	player.velocity = Vector2.ZERO
	for i in 10:
		await physics_frame
	Input.action_press("move_left")
	var left_passage := false
	for i in 80:
		await physics_frame
		if player.global_position.y > 700.0:
			left_passage = true
			break
	Input.action_release("move_left")
	var dropped := false
	for i in 50:
		await physics_frame
		if player.is_on_floor() and player.global_position.y > 1100.0:
			dropped = true
			break
	if not left_passage or not dropped:
		_fail("Return passage did not drop into the holding room. pos=%s" % player.global_position)
		return
	if player.global_position.x > 6400.0 or player.global_position.x < 5600.0:
		_fail("Return drop missed the holding room. pos=%s" % player.global_position)
		return

	print("RECORDS_ROUTE_TEST_PASS")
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


func _jump_onto(player: CharacterBody2D, start: Vector2, platform_top: float) -> bool:
	player.global_position = start
	player.velocity = Vector2.ZERO
	for i in 8:
		await physics_frame
	for i in 80:
		if player.is_on_floor() and player.global_position.y > platform_top + 10.0:
			_tap_jump()
		await physics_frame
		if player.is_on_floor() and player.global_position.y <= platform_top + 40.0:
			return true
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
	push_error("RECORDS_ROUTE_TEST_FAIL: " + message)
	quit(1)
