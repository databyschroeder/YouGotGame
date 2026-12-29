extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if not await _knock("stand-behind", false, false):
		return
	if not await _knock("crouch-behind", true, false):
		return
	if not await _knock("controller-x", false, true):
		return
	print("KNOCKOUT_TEST_PASS")
	quit(0)


func _knock(label: String, crouch: bool, use_pad: bool) -> bool:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	for i in 8:
		await physics_frame

	var player: CharacterBody2D = main.get_node("Player")
	var soldier: CharacterBody2D = main.get_node("Enemies/RifleA")
	for enemy in main.get_node("Enemies").get_children():
		if enemy != soldier:
			enemy.set_physics_process(false)

	soldier.global_position = Vector2(2200, 1240)
	soldier.origin_x = 2200.0
	soldier.facing = 1.0
	soldier.patrol_distance = 180.0
	player.global_position = Vector2(2148, 1240)
	player.velocity = Vector2.ZERO
	if crouch:
		Input.action_press("crouch")
	for i in 12:
		await physics_frame
		soldier.facing = 1.0
		soldier.global_position.x = 2200.0
		player.global_position = Vector2(2148, 1240)
		player.velocity = Vector2.ZERO

	if not soldier.can_knock_out(player):
		_fail("%s could not ready a knockout. dx=%.1f facing=%.1f sees=%s" % [
			label,
			player.global_position.x - soldier.global_position.x,
			soldier.facing,
			soldier._can_see(player),
		])
		return false

	if use_pad:
		_joy(JOY_BUTTON_X, true)
	else:
		_press("takedown")
	await physics_frame
	await physics_frame
	if use_pad:
		_joy(JOY_BUTTON_X, false)
	else:
		_release("takedown")
	await process_frame
	Input.action_release("crouch")

	if is_instance_valid(soldier) and not soldier.is_queued_for_deletion():
		_fail("%s did not knock the soldier out" % label)
		return false

	main.queue_free()
	await process_frame
	await process_frame
	return true


func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)


func _release(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)


func _joy(button: int, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	event.device = 0
	Input.parse_input_event(event)


func _fail(message: String) -> void:
	push_error("KNOCKOUT_TEST_FAIL: " + message)
	quit(1)
