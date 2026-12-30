extends SceneTree

# Title screen with and without a save, driven by controller buttons.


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


func _open() -> Node:
	if current_scene:
		current_scene.queue_free()
		await _wait(2)
	change_scene_to_file("res://scenes/title.tscn")
	await _wait(6)
	return current_scene


func _run() -> void:
	var save := root.get_node("SaveGame")
	save.clear_save()
	var title := await _open()
	if title.menu.get_node_or_null("Continue") != null:
		return _fail("Continue showed with no save")
	await _joy(JOY_BUTTON_A)
	await _wait(10)
	if current_scene == null or current_scene.name != "Main":
		return _fail("A on New rescue did not start the game")

	save.write_save({"x": 12000.0, "y": 1240.0, "health": 11})
	title = await _open()
	if title.menu.get_node_or_null("Continue") == null:
		return _fail("Continue missing with a save")
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	if not title.confirming or not save.has_save():
		return _fail("New rescue did not ask before erasing")
	await _joy(JOY_BUTTON_B)
	if title.confirming or not save.has_save():
		return _fail("B did not back out of the confirmation")
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	await _wait(10)
	if save.has_save() or current_scene.name != "Main":
		return _fail("Confirming did not start a new rescue")
	print("TITLE_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	root.get_node("SaveGame").clear_save()
	print("TITLE_TEST_FAIL: " + message)
	quit(1)
