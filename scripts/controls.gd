extends Node

var using_controller := false


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		using_controller = true
	elif event is InputEventJoypadMotion and abs(event.axis_value) > 0.35:
		using_controller = true
	elif event is InputEventKey and event.pressed:
		using_controller = false
	elif event is InputEventMouseButton and event.pressed:
		using_controller = false
	elif event is InputEventMouseMotion and event.relative.length() > 1.5:
		using_controller = false


func move_axis() -> float:
	var keyboard := 0.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		keyboard -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		keyboard += 1.0
	if keyboard != 0.0:
		return keyboard

	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		return Input.get_axis("move_left", "move_right")
	var stick_x := Input.get_joy_axis(pads[0], JOY_AXIS_LEFT_X)
	if abs(stick_x) < 0.45:
		return 0.0
	return stick_x


func stick_aim() -> Vector2:
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		return Vector2.ZERO
	var joy_id: int = pads[0]
	return Vector2(
		Input.get_joy_axis(joy_id, JOY_AXIS_RIGHT_X),
		Input.get_joy_axis(joy_id, JOY_AXIS_RIGHT_Y)
	)


func hint_text() -> String:
	if using_controller:
		return "Left stick: move    A: jump / climb    B: dash    Right stick: aim    RT: shoot    LB: switch    Down: crouch    Start: map    Back: new rescue"
	return "A/D: move    Space: jump / climb    Shift: dash    Mouse: aim    Click: shoot    S: crouch / drop    M: map    R: new rescue"
