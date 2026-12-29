extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	for i in 8:
		await process_frame
		await physics_frame

	var guide: Node2D = main.get_node_or_null("GuideLine")
	if guide == null:
		_fail("Guide line is missing")
		return
	if guide.shown or guide.visible:
		_fail("Guide line should start hidden")
		return

	_joy(JOY_BUTTON_Y, true)
	await process_frame
	await process_frame
	_joy(JOY_BUTTON_Y, false)
	await process_frame
	if not guide.shown:
		_fail("Controller Y did not turn the path line on")
		return

	_joy(JOY_BUTTON_Y, true)
	await process_frame
	await process_frame
	_joy(JOY_BUTTON_Y, false)
	await process_frame
	if guide.shown:
		_fail("Controller Y did not turn the path line off")
		return

	var goal_label: Label = main.get_node("HUD/Goal")
	_joy(JOY_BUTTON_DPAD_UP, true)
	await process_frame
	await process_frame
	_joy(JOY_BUTTON_DPAD_UP, false)
	await process_frame
	if not goal_label.visible:
		_fail("Controller D-pad up did not show the small goal")
		return

	print("JOY_TOGGLE_TEST_PASS")
	quit(0)


func _joy(button: int, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	event.device = 0
	Input.parse_input_event(event)


func _fail(message: String) -> void:
	push_error("JOY_TOGGLE_TEST_FAIL: " + message)
	quit(1)
