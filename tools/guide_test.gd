extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	for i in 10:
		await process_frame
		await physics_frame

	var guide: Node2D = main.get_node_or_null("GuideLine")
	if guide == null:
		_fail("Guide line is missing")
		return
	if guide.points.size() < 2:
		_fail("Guide line has no path to the first small goal")
		return
	if guide.shown or guide.visible:
		_fail("Guide line should stay hidden until it is brought up")
		return
	_press("toggle_guide")
	await process_frame
	_release("toggle_guide")
	await process_frame
	if not guide.shown or not guide.visible:
		_fail("Guide line did not appear when brought up")
		return
	_press("toggle_guide")
	await process_frame
	_release("toggle_guide")
	await process_frame
	if guide.shown or guide.visible:
		_fail("Guide line did not hide again")
		return
	var goal_label: Label = main.get_node("HUD/Goal")
	var need_label: Label = main.get_node("HUD/Need")
	if goal_label.visible or need_label.visible:
		_fail("Small goal text should stay hidden until it is brought up")
		return
	if not str(goal_label.text).begins_with("Small goal:"):
		_fail("Small goal text is missing. text=%s" % goal_label.text)
		return
	_press("toggle_goal")
	await process_frame
	_release("toggle_goal")
	await process_frame
	if not goal_label.visible or not need_label.visible:
		_fail("Small goal text did not appear when brought up")
		return
	_press("toggle_goal")
	await process_frame
	_release("toggle_goal")
	await process_frame
	if goal_label.visible or need_label.visible:
		_fail("Small goal text did not hide again")
		return

	print("GUIDE_TEST_PASS")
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
	push_error("GUIDE_TEST_FAIL: " + message)
	quit(1)
