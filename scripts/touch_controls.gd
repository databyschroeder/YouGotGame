extends Control

# On-screen controls. Every finger is tracked on its own, so moving, aiming, and shooting work together.

const STICK_RADIUS := 78.0
const BASE := Vector2(1280, 720)

# [caption, action, position in a 1280x720 layout, size]
const LAYOUT := [
	["Jump", "jump", Vector2(1150, 610), Vector2(116, 90)],
	["Shoot", "shoot", Vector2(1024, 610), Vector2(116, 90)],
	["Dash", "dash", Vector2(1150, 530), Vector2(116, 70)],
	["Knock", "takedown", Vector2(1024, 530), Vector2(116, 70)],
	["Crouch", "crouch", Vector2(918, 630), Vector2(96, 70)],
	["Gun", "weapon_next", Vector2(918, 550), Vector2(96, 70)],
	["Grapple", "grapple", Vector2(1024, 450), Vector2(242, 70)],
	["Path", "toggle_guide", Vector2(14, 200), Vector2(84, 52)],
	["Goal", "toggle_goal", Vector2(106, 200), Vector2(84, 52)],
	["Map", "toggle_map", Vector2(198, 200), Vector2(84, 52)],
	["Pause", "pause", Vector2(290, 200), Vector2(96, 52)],
]

var stick_finger := -1
var aim_finger := -1
var stick_offset := Vector2.ZERO
var held := {}
var crouch_on := false
var grapple_button: Button
var knock_button: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for entry in LAYOUT:
		_add_button(entry[0], entry[1], entry[2], entry[3])
	visible = Controls.wants_touch_controls()
	get_viewport().size_changed.connect(_layout)
	_layout()


func _layout() -> void:
	var extra := get_viewport_rect().size - BASE
	for button in get_children():
		var at: Vector2 = button.get_meta("at")
		button.position = at + (extra if at.x > 640.0 else Vector2.ZERO)


func _stick_center() -> Vector2:
	return Vector2(150, get_viewport_rect().size.y - 150)


func _process(_delta: float) -> void:
	var want: bool = Controls.wants_touch_controls()
	if visible and not want:
		release_all()
	visible = want
	if visible:
		grapple_button.visible = Controls.has_grapple
		var hero := get_tree().get_first_node_in_group("player")
		if hero:
			knock_button.text = "Down" if hero.takedown_target == null and hero.on_hatch() else "Knock"
		queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		_handle_touch(event.index, event.position, event.pressed)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		_handle_drag(event.index, event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		# The emulated mouse click from a touch must not fire the gun.
		get_viewport().set_input_as_handled()


func _handle_touch(index: int, pos: Vector2, pressed: bool) -> void:
	if pressed:
		var button := _button_at(pos)
		if button:
			var action: String = button.get_meta("action")
			if action == "crouch":
				crouch_on = not crouch_on
				_send_action("crouch", crouch_on)
				button.modulate = Color(1.0, 0.8, 0.4) if crouch_on else Color(1, 1, 1, 0.82)
				return
			held[index] = action
			_send_action(action, true)
			return
		var view := get_viewport_rect().size
		if pos.x < 420.0 and pos.y > view.y - 340.0 and stick_finger < 0:
			stick_finger = index
			_set_stick(pos)
		elif pos.x > view.x * 0.5 and aim_finger < 0:
			aim_finger = index
			_set_aim(pos)
	else:
		if held.has(index):
			_send_action(held[index], false)
			held.erase(index)
		if index == stick_finger:
			stick_finger = -1
			stick_offset = Vector2.ZERO
			Controls.touch_move = 0.0
		if index == aim_finger:
			aim_finger = -1
			Controls.touch_aiming = false
			Controls.touch_aim = Vector2.ZERO


func _handle_drag(index: int, pos: Vector2) -> void:
	if index == stick_finger:
		_set_stick(pos)
	elif index == aim_finger:
		_set_aim(pos)


func _set_stick(pos: Vector2) -> void:
	stick_offset = (pos - _stick_center()).limit_length(STICK_RADIUS)
	Controls.touch_move = clampf(stick_offset.x / (STICK_RADIUS * 0.7), -1.0, 1.0)
	Controls.using_touch = true


func _set_aim(pos: Vector2) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var canvas := player.get_global_transform_with_canvas()
	var world := canvas.affine_inverse() * pos
	Controls.touch_aim = (world - player.global_position).normalized()
	Controls.touch_aiming = true
	Controls.using_touch = true


func _button_at(pos: Vector2) -> Button:
	for child in get_children():
		if child is Button and child.visible and child.get_global_rect().has_point(pos):
			return child
	return null


func _add_button(caption: String, action: String, at: Vector2, box: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = box
	button.set_meta("action", action)
	button.set_meta("at", at)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_theme_font_size_override("font_size", 18)
	button.modulate = Color(1, 1, 1, 0.82)
	add_child(button)
	if action == "takedown":
		knock_button = button
	if action == "grapple":
		grapple_button = button
		button.visible = false


func _send_action(action: String, pressed: bool) -> void:
	if action == "shoot":
		Controls.touch_shoot = pressed
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func release_all() -> void:
	for index in held:
		_send_action(held[index], false)
	held.clear()
	if crouch_on:
		crouch_on = false
		_send_action("crouch", false)
		for button in get_children():
			button.modulate = Color(1, 1, 1, 0.82)
	stick_finger = -1
	aim_finger = -1
	stick_offset = Vector2.ZERO
	Controls.touch_move = 0.0
	Controls.touch_aiming = false
	Controls.touch_aim = Vector2.ZERO


func _exit_tree() -> void:
	release_all()


func _draw() -> void:
	if not visible:
		return
	var c := _stick_center()
	draw_circle(c, STICK_RADIUS, Color(0.08, 0.12, 0.16, 0.45))
	draw_circle(c + stick_offset, 28.0, Color(0.35, 0.7, 1.0, 0.7))
