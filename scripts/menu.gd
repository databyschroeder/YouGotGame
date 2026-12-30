extends VBoxContainer

# A column of buttons that works the same with keyboard, mouse, controller, and touch.

signal back

var buttons: Array[Button] = []
var index := 0
var _stick_held := false
var _opened_frame := 0


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	alignment = BoxContainer.ALIGNMENT_CENTER


func clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	buttons.clear()
	index = 0
	_opened_frame = Engine.get_process_frames()


func add_title(text: String, font_size: int = 36, color: Color = Color(0.96, 0.9, 0.7)) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("outline_size", 6)
	add_child(label)
	return label


func add_button(caption: String, callback: Callable, node_name: String = "") -> Button:
	var button := Button.new()
	button.text = caption
	if node_name != "":
		button.name = node_name
	button.custom_minimum_size = Vector2(340, 54)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 22)
	var slot := buttons.size()
	button.pressed.connect(func():
		index = slot
		callback.call())
	button.gui_input.connect(func(event):
		if event is InputEventMouseMotion and event.relative.length() > 0.5 and index != slot:
			select(slot))
	add_child(button)
	buttons.append(button)
	select(index)
	return button


func select(slot: int) -> void:
	if buttons.is_empty():
		return
	index = posmod(slot, buttons.size())
	for i in buttons.size():
		var on := i == index
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.85, 0.68, 0.30) if on else Color(0.10, 0.12, 0.14, 0.92)
		style.border_color = Color(1.0, 0.92, 0.7) if on else Color(0.45, 0.5, 0.52)
		style.set_border_width_all(2)
		style.set_corner_radius_all(4)
		var ink := Color(0.08, 0.07, 0.05) if on else Color(0.9, 0.92, 0.92)
		for state in ["normal", "hover", "pressed", "focus"]:
			buttons[i].add_theme_stylebox_override(state, style)
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			buttons[i].add_theme_color_override(state, ink)


func press_selected() -> void:
	if index < buttons.size():
		buttons[index].pressed.emit()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or buttons.is_empty():
		return
	var move := 0
	var accept := false
	var cancel := false
	if event is InputEventKey and event.pressed:
		match event.physical_keycode:
			KEY_UP, KEY_W:
				move = -1
			KEY_DOWN, KEY_S:
				move = 1
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				accept = not event.echo
			KEY_ESCAPE, KEY_BACKSPACE:
				cancel = not event.echo
	elif event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_DPAD_UP:
				move = -1
			JOY_BUTTON_DPAD_DOWN:
				move = 1
			JOY_BUTTON_A:
				accept = true
			JOY_BUTTON_B:
				cancel = true
	elif event is InputEventJoypadMotion and event.axis == JOY_AXIS_LEFT_Y:
		if absf(event.axis_value) > 0.6 and not _stick_held:
			_stick_held = true
			move = 1 if event.axis_value > 0.0 else -1
		elif absf(event.axis_value) < 0.3:
			_stick_held = false
	if move == 0 and not accept and not cancel:
		return
	get_viewport().set_input_as_handled()
	if Engine.get_process_frames() - _opened_frame < 2:
		return
	# This event stops here, so tell Controls which device sent it.
	Controls.using_controller = not (event is InputEventKey)
	if move != 0:
		select(index + move)
	elif accept:
		press_selected()
	else:
		back.emit()
