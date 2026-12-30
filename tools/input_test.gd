extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var buttons := {
		"jump": 0,
		"dash": 1,
		"takedown": 2,
		"toggle_guide": 3,
		"weapon_prev": 4,
		"weapon_next": 5,
		"restart": 6,
		"toggle_map": 7,
		"toggle_goal": 11,
		"pause": 9,
	}
	for action in buttons.keys():
		if not _has_joy_button(action, buttons[action]):
			_fail("Controller button for %s is not bound" % action)
			return
	if not _has_joy_axis("shoot", 5):
		_fail("Controller shoot is not on the right trigger")
		return
	if not _has_joy_axis("crouch", 1):
		_fail("Controller crouch is not on the left stick")
		return
	if not _has_joy_axis("move_left", 0) or not _has_joy_axis("move_right", 0):
		_fail("Controller move is not on the left stick")
		return
	if load("res://scripts/touch_controls.gd") == null:
		_fail("Touch controls script is missing")
		return
	print("INPUT_TEST_PASS")
	quit(0)


func _has_joy_button(action: String, button_index: int) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton and event.button_index == button_index:
			return true
	return false


func _has_joy_axis(action: String, axis: int) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadMotion and event.axis == axis:
			return true
	return false


func _fail(message: String) -> void:
	push_error("INPUT_TEST_FAIL: " + message)
	quit(1)
