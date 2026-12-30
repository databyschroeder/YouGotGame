extends Control

const STICK_CENTER := Vector2(150, 560)
const STICK_RADIUS := 78.0

var stick_finger := -1
var aim_finger := -1
var stick_offset := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_add_button("Jump", "jump", Vector2(1040, 560), Vector2(110, 64))
	_add_button("Shoot", "shoot", Vector2(1160, 470), Vector2(100, 64))
	_add_button("Dash", "dash", Vector2(920, 560), Vector2(100, 64))
	_add_button("Crouch", "crouch", Vector2(920, 640), Vector2(100, 56))
	_add_button("Knock", "takedown", Vector2(1040, 640), Vector2(110, 56))
	_add_button("Path", "toggle_guide", Vector2(1160, 560), Vector2(100, 56))
	_add_button("Goal", "toggle_goal", Vector2(800, 560), Vector2(100, 56))
	_add_button("Map", "toggle_map", Vector2(1160, 630), Vector2(100, 56))
	_add_button("Gun", "weapon_next", Vector2(1040, 470), Vector2(110, 56))
	_add_button("New", "restart", Vector2(800, 640), Vector2(100, 56))
	_add_button("Pause", "pause", Vector2(800, 470), Vector2(100, 56))
	visible = Controls.wants_touch_controls()


func _process(_delta: float) -> void:
	visible = Controls.wants_touch_controls()
	if not visible:
		_clear_touch()
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		_handle_touch(event.index, event.position, event.pressed)
	elif event is InputEventScreenDrag:
		_handle_drag(event.index, event.position)


func _handle_touch(index: int, pos: Vector2, pressed: bool) -> void:
	if pressed:
		if pos.x < 420.0 and pos.y > 380.0 and stick_finger < 0:
			stick_finger = index
			_set_stick(pos)
		elif pos.x > 700.0 and pos.y < 450.0 and aim_finger < 0 and not _over_button(pos):
			aim_finger = index
			_set_aim(pos)
	else:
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
	stick_offset = pos - STICK_CENTER
	if stick_offset.length() > STICK_RADIUS:
		stick_offset = stick_offset.normalized() * STICK_RADIUS
	Controls.touch_move = clampf(stick_offset.x / STICK_RADIUS, -1.0, 1.0)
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


func _over_button(pos: Vector2) -> bool:
	for child in get_children():
		if child is Button and child.get_global_rect().has_point(pos):
			return true
	return false


func _add_button(caption: String, action: String, at: Vector2, size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = size
	button.focus_mode = Control.FOCUS_NONE
	button.modulate = Color(1, 1, 1, 0.82)
	button.button_down.connect(func(): _send_action(action, true))
	button.button_up.connect(func(): _send_action(action, false))
	add_child(button)


func _send_action(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)
	Controls.using_touch = true


func _clear_touch() -> void:
	stick_finger = -1
	aim_finger = -1
	stick_offset = Vector2.ZERO
	Controls.touch_move = 0.0
	Controls.touch_aiming = false
	Controls.touch_aim = Vector2.ZERO


func _draw() -> void:
	if not visible:
		return
	draw_circle(STICK_CENTER, STICK_RADIUS, Color(0.08, 0.12, 0.16, 0.45))
	draw_circle(STICK_CENTER + stick_offset, 28.0, Color(0.35, 0.7, 1.0, 0.7))
