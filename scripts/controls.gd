extends Node

var using_controller := false
var using_touch := false
var touch_move := 0.0
var touch_aim := Vector2.ZERO
var touch_aiming := false
var scripted := false
var touch_shoot := false
var has_grapple := false


func _ready() -> void:
	if InputMap.has_action("grapple"):
		return
	InputMap.add_action("grapple", 0.5)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_C
	InputMap.action_add_event("grapple", key)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_RIGHT
	InputMap.action_add_event("grapple", click)
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_LEFT
	trigger.axis_value = 1.0
	InputMap.action_add_event("grapple", trigger)


func grapple_hint() -> String:
	if using_controller:
		return "LT"
	if wants_touch_controls():
		return "Grapple"
	return "C"


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		using_controller = true
	elif event is InputEventJoypadMotion and abs(event.axis_value) > 0.35:
		using_controller = true
	elif event is InputEventKey and event.pressed:
		using_controller = false
	elif event is InputEventMouseButton and event.pressed:
		using_controller = false
	elif event is InputEventMouseMotion and event.relative.length() > 6.0:
		using_controller = false
	elif event is InputEventScreenTouch or event is InputEventScreenDrag:
		using_touch = true
		using_controller = false


func move_axis() -> float:
	if scripted:
		return Input.get_axis("move_left", "move_right")
	if absf(touch_move) > 0.15:
		return touch_move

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
	if touch_aiming and touch_aim.length() > 0.2:
		return touch_aim
	if scripted:
		return Vector2.ZERO
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		return Vector2.ZERO
	var joy_id: int = pads[0]
	return Vector2(
		Input.get_joy_axis(joy_id, JOY_AXIS_RIGHT_X),
		Input.get_joy_axis(joy_id, JOY_AXIS_RIGHT_Y)
	)


func wants_touch_controls() -> bool:
	return using_touch or OS.has_feature("mobile")


func hint_text() -> String:
	if wants_touch_controls() and not using_controller:
		return "Left stick: move    Drag on the right: aim    Crouch + Jump: drop down"
	if using_controller:
		if has_grapple:
			return "A: jump  B: dash  LT: grapple  X: knock out  RT: shoot  LB/RB: guns  Down: crouch  Y: path  Up: goal  Back: map  Start: pause"
		return "A: jump   B: dash   X: knock out   RT: shoot   LB/RB: guns   Down: crouch   Y: path   Up: goal   Back: map   Start: pause"
	if has_grapple:
		return "A/D: move  Space: jump  Shift: dash  C: grapple  F: knock out  Click: shoot  Q/E: guns  S: crouch  L: path  G: goal  M: map  Esc: pause"
	return "A/D: move   Space: jump   Shift: dash   F: knock out   Click: shoot   Q/E: guns   S: crouch   L: path   G: goal   M: map   Esc: pause"
