extends SceneTree

# Pause, map page, restart confirmation, death retry, and return to title, driven by controller buttons.


func _initialize() -> void:
	call_deferred("_run")


func _wait(n: int = 4) -> void:
	for i in n:
		await process_frame


func _joy(button: int) -> void:
	for down in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(3)


func _run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await _wait(10)
	var main := current_scene
	var player = main.get_node("Player")

	await _joy(JOY_BUTTON_BACK)
	if main.get_node("HUD/Map").visible:
		return _fail("Back did not hide the map")
	await _joy(JOY_BUTTON_BACK)

	player.weapon_id = "pistol"
	player._try_shoot()
	var bullet: Node2D = main.get_child(main.get_child_count() - 1)
	await _joy(JOY_BUTTON_START)
	if not main.paused or not paused or not main.get_node("PauseLayer").visible:
		return _fail("Start did not pause")
	var at := bullet.global_position
	for i in 10:
		await physics_frame
	if bullet.global_position != at:
		return _fail("A shot kept moving while paused")

	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	if main.menu_page != "map":
		return _fail("Map page did not open")
	await _joy(JOY_BUTTON_B)
	if main.menu_page != "main":
		return _fail("B did not leave the map page")
	await _joy(JOY_BUTTON_A)
	if main.paused or paused:
		return _fail("Resume did not unpause")
	await physics_frame
	await physics_frame
	if player.velocity.y < -100.0:
		return _fail("Closing the menu made the hero jump")

	var r := InputEventAction.new()
	r.action = "restart"
	r.pressed = true
	Input.parse_input_event(r)
	await _wait()
	r = r.duplicate()
	r.pressed = false
	Input.parse_input_event(r)
	if main.menu_page != "slots" or main.slots.mode != "new":
		return _fail("Restart did not ask for a slot first")
	await _joy(JOY_BUTTON_B)
	if main.paused:
		return _fail("Backing out did not resume")

	player.unlock_weapon("smg")
	player.global_position = Vector2(1400, 1140)
	await _wait(6)
	player.take_weapon_hit(99)
	await create_timer(1.6).timeout
	await _wait()
	if not main.paused or main.menu.get_node_or_null("Retry") == null:
		return _fail("Death menu did not open")
	await _joy(JOY_BUTTON_A)
	await _wait(10)
	main = current_scene
	player = main.get_node("Player")
	if player.dead or player.health != player.max_health or not player.unlocked.get("smg", false) or player.global_position.x < 1300.0:
		return _fail("Retry did not restore the checkpoint. pos=%s" % player.global_position)

	await _joy(JOY_BUTTON_START)
	await _joy(JOY_BUTTON_DPAD_UP)
	await _joy(JOY_BUTTON_A)
	await _wait(6)
	if current_scene.name != "Title" or paused:
		return _fail("Title screen did not open from the pause menu")
	print("PAUSE_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	print("PAUSE_TEST_FAIL: " + message)
	quit(1)
