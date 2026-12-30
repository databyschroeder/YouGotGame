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

	if not InputMap.has_action("pause"):
		_fail("Pause action is missing")
		return

	var pause := InputEventAction.new()
	pause.action = "pause"
	pause.pressed = true
	Input.parse_input_event(pause)
	await process_frame
	await process_frame
	if main.paused != true or not paused:
		_fail("Pause did not stop the rescue")
		return
	var layer: CanvasLayer = main.get_node_or_null("PauseLayer")
	if layer == null or not layer.visible:
		_fail("Pause menu stayed hidden")
		return

	pause.pressed = false
	Input.parse_input_event(pause)
	await process_frame
	pause.pressed = true
	Input.parse_input_event(pause)
	await process_frame
	await process_frame
	if main.paused or paused:
		_fail("Pause did not resume the rescue")
		return

	print("PAUSE_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error("PAUSE_TEST_FAIL: " + message)
	quit(1)
