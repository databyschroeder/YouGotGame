extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var controls := root.get_node_or_null("Controls")
	if controls == null:
		_fail("Controls autoload is missing")
		return
	controls.using_touch = true
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	for i in 8:
		await process_frame
		await physics_frame

	var touch: Control = main.get_node_or_null("HUD/TouchControls")
	if touch == null:
		_fail("Touch controls are missing from the HUD")
		return
	if not touch.visible:
		_fail("Touch controls stayed hidden during phone play")
		return

	var needed := ["Jump", "Shoot", "Dash", "Crouch", "Knock", "Path", "Goal", "Map", "Gun", "Pause"]
	var found := {}
	for child in touch.get_children():
		if child is Button:
			found[child.text] = true
	for caption in needed:
		if not found.has(caption):
			_fail("Touch button missing: %s" % caption)
			return

	var player: CharacterBody2D = main.get_node("Player")
	var start_y := player.global_position.y
	_press("jump")
	for i in 8:
		await physics_frame
	_release("jump")
	if player.global_position.y >= start_y - 8.0 and player.velocity.y >= 0.0:
		_fail("Jump button did not lift the hero")
		return

	# Two fingers at once: hold the stick and press Shoot.
	var shoot: Button = null
	var pause: Button = null
	for child in touch.get_children():
		if child.text == "Shoot":
			shoot = child
		elif child.text == "Pause":
			pause = child
	touch._handle_touch(0, touch._stick_center() + Vector2(60, 0), true)
	touch._handle_touch(1, shoot.get_global_rect().get_center(), true)
	if controls.touch_move < 0.5 or not controls.touch_shoot:
		_fail("Moving and shooting together did not work on touch")
		return
	touch._handle_touch(1, Vector2.ZERO, false)
	touch._handle_touch(0, Vector2.ZERO, false)
	if controls.touch_shoot or controls.touch_move != 0.0:
		_fail("Touch input stuck after release")
		return
	touch._handle_touch(0, pause.get_global_rect().get_center(), true)
	for i in 4:
		await process_frame
	if not main.paused:
		_fail("Touch Pause did not open the menu")
		return

	print("TOUCH_TEST_PASS")
	quit(0)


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


func _fail(message: String) -> void:
	push_error("TOUCH_TEST_FAIL: " + message)
	quit(1)
