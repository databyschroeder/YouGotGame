extends Control

# The How to play guide, opened from the title screen and the pause menu.
# Up, down, left, and right turn pages. Topics and buttons can also be clicked or tapped.

signal closed

const Pages := preload("res://scripts/user_guide_pages.gd")

const GOLD := Color(0.96, 0.84, 0.5)
const INK := Color(0.88, 0.91, 0.92)
const DIM := Color(0.62, 0.68, 0.7)

var page := 0
var device := 0
var topics: Array[Button] = []
var body: VBoxContainer
var device_button: Button
var hint: Label
var _stick_held := false
var _stick_axis := -1
var _opened_frame := 0


func _ready() -> void:
	name = "UserGuide"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_opened_frame = Engine.get_process_frames()
	if Controls.using_controller:
		device = 1
	elif Controls.wants_touch_controls():
		device = 2

	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.04, 0.05, 0.96)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(1180, 670)
	column.add_theme_constant_override("separation", 10)
	center.add_child(column)

	var top := HBoxContainer.new()
	column.add_child(top)
	var title := _label("HOW TO PLAY", 32, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	hint = _label("", 16, DIM)
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(hint)

	var middle := HBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 24)
	column.add_child(middle)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	middle.add_child(list)
	for i in Pages.PAGES.size():
		var b := _button(Pages.PAGES[i]["title"], show_page.bind(i), "Topic%d" % i, Vector2(270, 42), 18)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		list.add_child(b)
		topics.append(b)

	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _box(Color(0.08, 0.10, 0.12), Color(0.25, 0.29, 0.31), 20))
	middle.add_child(panel)
	body = VBoxContainer.new()
	body.name = "Body"
	body.add_theme_constant_override("separation", 14)
	panel.add_child(body)

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 14)
	column.add_child(bottom)
	bottom.add_child(_button("Previous", turn.bind(-1), "Previous", Vector2(180, 50)))
	bottom.add_child(_button("Next", turn.bind(1), "Next", Vector2(180, 50)))
	device_button = _button("", next_device, "Device", Vector2(300, 50))
	bottom.add_child(device_button)
	bottom.add_child(_button("Back", close, "Back", Vector2(180, 50)))
	show_page(0)


func turn(step: int) -> void:
	show_page(posmod(page + step, Pages.PAGES.size()))


func next_device() -> void:
	device = (device + 1) % Pages.DEVICES.size()
	show_page(page)


func close() -> void:
	if is_queued_for_deletion():
		return
	visible = false
	queue_free()
	closed.emit()


func show_page(i: int) -> void:
	page = i
	for k in topics.size():
		_style(topics[k], k == page)
	device_button.text = "Controls: %s" % Pages.DEVICES[device]
	hint.text = _hint()
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	var data: Dictionary = Pages.PAGES[page]
	body.add_child(_label(data["title"], 28, GOLD))
	if data.get("controls", false):
		_add_controls()
		return
	if data.get("intro", "") != "":
		body.add_child(_wrapped(data["intro"], 19, DIM))
	if data.has("steps"):
		for s in data["steps"].size():
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 12)
			var n := _label("%d." % (s + 1), 19, GOLD)
			n.custom_minimum_size.x = 34
			row.add_child(n)
			row.add_child(_wrapped(data["steps"][s], 19, INK))
			body.add_child(row)
		body.add_theme_constant_override("separation", 9)
		return
	body.add_theme_constant_override("separation", [14, 14, 14, 14, 14, 8, 6][data["entries"].size()])
	for e in data["entries"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		row.add_child(_icon(e[0]))
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.add_theme_constant_override("separation", 0)
		words.add_child(_label(e[1], 20, Color.WHITE))
		words.add_child(_rich(fill(e[2])))
		row.add_child(words)
		body.add_child(row)


func _add_controls() -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	var n := 0
	for key in Pages.KEYS:
		var cell := PanelContainer.new()
		var shade := Color(1, 1, 1, 0.06 if (n / 2) % 2 == 0 else 0.02)
		n += 1
		var style := _box(shade, shade, 10)
		style.set_border_width_all(0)
		cell.add_theme_stylebox_override("panel", style)
		grid.add_child(cell)
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(390, 30)
		cell.add_child(row)
		var what := _label(Pages.KEYS[key][0], 18, INK)
		what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(what)
		row.add_child(_label(Pages.KEYS[key][device + 1], 18, GOLD))


# Puts the chosen device's controls into a sentence.
func fill(text: String) -> String:
	var words := {}
	for key in Pages.KEYS:
		words[key] = Pages.KEYS[key][device + 1]
	for key in Pages.INLINE:
		words[key] = Pages.INLINE[key][device]
	for key in words:
		words[key] = "[color=#f5d680]%s[/color]" % words[key]
	return text.format(words)


func _hint() -> String:
	if Controls.using_controller:
		return "D-pad: turn page    Y: switch controls    B: back"
	if Controls.wants_touch_controls():
		return "Tap a topic"
	return "Arrows: turn page    Tab: switch controls    Esc: back"


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var act := ""
	if event is InputEventKey and event.pressed:
		match event.physical_keycode:
			KEY_UP, KEY_W, KEY_LEFT, KEY_A:
				act = "prev"
			KEY_DOWN, KEY_S, KEY_RIGHT, KEY_D:
				act = "next"
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				act = "" if event.echo else "next"
			KEY_TAB:
				act = "" if event.echo else "device"
			KEY_ESCAPE, KEY_BACKSPACE, KEY_P:
				act = "" if event.echo else "close"
	elif event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_LEFT_SHOULDER:
				act = "prev"
			JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_A:
				act = "next"
			JOY_BUTTON_Y, JOY_BUTTON_X:
				act = "device"
			JOY_BUTTON_B, JOY_BUTTON_START:
				act = "close"
	elif event is InputEventJoypadMotion and (event.axis == JOY_AXIS_LEFT_Y or event.axis == JOY_AXIS_LEFT_X):
		if absf(event.axis_value) > 0.6 and not _stick_held:
			_stick_held = true
			act = "next" if event.axis_value > 0.0 else "prev"
		elif absf(event.axis_value) < 0.3 and _stick_held and _stick_axis == event.axis:
			_stick_held = false
		if act != "":
			_stick_axis = event.axis
	if act == "":
		return
	get_viewport().set_input_as_handled()
	if Engine.get_process_frames() - _opened_frame < 2:
		return
	match act:
		"prev":
			turn(-1)
		"next":
			turn(1)
		"device":
			next_device()
		"close":
			close()


func _box(fill_color: Color, edge: Color, pad: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill_color
	style.border_color = edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(pad)
	return style


func _style(b: Button, on: bool) -> void:
	var style := _box(Color(0.85, 0.68, 0.30) if on else Color(0.10, 0.12, 0.14), Color(1.0, 0.92, 0.7) if on else Color(0.38, 0.42, 0.44), 6)
	style.content_margin_left = 14
	style.content_margin_right = 14
	var over := style if on else _box(Color(0.18, 0.21, 0.24), Color(0.7, 0.72, 0.7), 6)
	over.content_margin_left = 14
	over.content_margin_right = 14
	b.add_theme_stylebox_override("normal", style)
	b.add_theme_stylebox_override("hover", over)
	b.add_theme_stylebox_override("pressed", over)
	var ink := Color(0.08, 0.07, 0.05) if on else INK
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, ink)


func _button(caption: String, callback: Callable, node_name: String, box: Vector2, font_size: int = 20) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = caption
	b.custom_minimum_size = box
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", font_size)
	b.pressed.connect(callback)
	_style(b, false)
	return b


func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	return l


func _wrapped(text: String, font_size: int, color: Color) -> Label:
	var l := _label(text, font_size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = 200
	return l


func _rich(text: String) -> RichTextLabel:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.custom_minimum_size.x = 200
	l.add_theme_font_size_override("normal_font_size", 18)
	l.add_theme_color_override("default_color", INK)
	l.text = text
	return l


func _icon(kind: String) -> Control:
	var art := {"smg": "pickup_smg", "scatter": "pickup_scatter", "key": "pickup_key", "charge": "pickup_key"}
	if art.has(kind):
		var pic := TextureRect.new()
		pic.texture = Art.texture("res://assets/%s.png" % art[kind])
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(64, 56)
		pic.modulate = Color(1.8, 1.0, 0.5) if kind == "charge" else Color(1.7, 1.7, 1.7)
		return pic
	var c := Control.new()
	c.custom_minimum_size = Vector2(64, 56)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func(): _draw_icon(c, kind))
	return c


func _draw_icon(c: Control, kind: String) -> void:
	var o := c.size * 0.5
	var steel := Color(0.62, 0.66, 0.7)
	var green := Color(0.45, 0.82, 0.48)
	var red := Color(0.9, 0.4, 0.32)
	match kind:
		"ring_off", "ring_on", "ring_hang":
			var tone := Color(0.85, 0.62, 0.25) if kind == "ring_off" else Color(0.45, 1.0, 0.75)
			if kind != "ring_off":
				c.draw_circle(o, 22, Color(tone, 0.2))
				c.draw_arc(o, 22, 0, TAU, 28, tone, 2.5, true)
			c.draw_arc(o, 12, 0, TAU, 24, tone, 5.0, true)
			if kind == "ring_hang":
				c.draw_circle(o, 4, tone)
		"grapple":
			c.draw_rect(Rect2(o + Vector2(-20, -6), Vector2(26, 12)), steel.darkened(0.4))
			c.draw_rect(Rect2(o + Vector2(-16, 5), Vector2(8, 13)), steel.darkened(0.5))
			c.draw_circle(o + Vector2(-6, 0), 7, Color(0.95, 0.75, 0.3))
			c.draw_line(o + Vector2(6, 0), o + Vector2(20, 0), INK, 4)
			c.draw_arc(o + Vector2(14, 0), 9, -PI * 0.6, PI * 0.6, 10, INK, 3.5, true)
		"medkit":
			c.draw_rect(Rect2(o + Vector2(-5, -15), Vector2(10, 30)), green)
			c.draw_rect(Rect2(o + Vector2(-15, -5), Vector2(30, 10)), green)
		"armor":
			var pts := PackedVector2Array()
			for v in [Vector2(-14, -14), Vector2(-6, -14), Vector2(0, -7), Vector2(6, -14), Vector2(14, -14), Vector2(14, 12), Vector2(0, 18), Vector2(-14, 12)]:
				pts.append(o + v)
			c.draw_colored_polygon(pts, Color(0.95, 0.72, 0.25))
		"ammo":
			c.draw_rect(Rect2(o + Vector2(-20, -6), Vector2(18, 12)), Color(0.4, 0.75, 0.9))
			c.draw_rect(Rect2(o + Vector2(2, -6), Vector2(18, 12)), Color(0.9, 0.52, 0.26))
		"pistol":
			c.draw_rect(Rect2(o + Vector2(-16, -10), Vector2(32, 10)), steel)
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(-15, 0), o + Vector2(-4, 0), o + Vector2(-8, 16), o + Vector2(-18, 16)]), steel.darkened(0.2))
		"beacon":
			c.draw_rect(Rect2(o + Vector2(-4, -20), Vector2(8, 28)), GOLD)
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(-14, 6), o + Vector2(14, 6), o + Vector2(0, 20)]), GOLD)
		"exit":
			c.draw_rect(Rect2(o + Vector2(-13, -20), Vector2(26, 40)), Color(green, 0.3))
			c.draw_rect(Rect2(o + Vector2(-13, -20), Vector2(26, 40)), green, false, 3)
		"path":
			c.draw_polyline(PackedVector2Array([o + Vector2(-22, 12), o + Vector2(-4, 12), o + Vector2(-4, -10), o + Vector2(18, -10)]), Color(0.25, 0.6, 1.0), 5)
			c.draw_circle(o + Vector2(18, -10), 6, Color(0.25, 0.6, 1.0))
		"save", "goal":
			for k in 3:
				c.draw_rect(Rect2(o + Vector2(-18, -14 + k * 11), Vector2(36 - k * 8 if kind == "goal" else 36, 6)), GOLD if kind == "goal" else steel)
		"new_slot", "drop_slot", "load_slot":
			var tone: Color = {"new_slot": green, "drop_slot": red, "load_slot": GOLD}[kind]
			c.draw_rect(Rect2(o + Vector2(-24, -16), Vector2(48, 32)), Color(tone, 0.2))
			c.draw_rect(Rect2(o + Vector2(-24, -16), Vector2(48, 32)), tone, false, 3)
			if kind == "new_slot":
				c.draw_line(o + Vector2(-9, 0), o + Vector2(9, 0), tone, 4)
				c.draw_line(o + Vector2(0, -9), o + Vector2(0, 9), tone, 4)
			elif kind == "drop_slot":
				c.draw_line(o + Vector2(-8, -8), o + Vector2(8, 8), tone, 4, true)
				c.draw_line(o + Vector2(8, -8), o + Vector2(-8, 8), tone, 4, true)
			else:
				c.draw_colored_polygon(PackedVector2Array([o + Vector2(-6, -10), o + Vector2(10, 0), o + Vector2(-6, 10)]), tone)
		"copy_slot":
			c.draw_rect(Rect2(o + Vector2(-22, -18), Vector2(34, 24)), steel, false, 3)
			c.draw_rect(Rect2(o + Vector2(-12, -6), Vector2(34, 24)), GOLD)
		"map":
			c.draw_rect(Rect2(o + Vector2(-22, 2), Vector2(20, 14)), Color(0.36, 0.42, 0.46))
			c.draw_rect(Rect2(o + Vector2(0, 2), Vector2(22, 14)), Color(0.36, 0.42, 0.46))
			c.draw_rect(Rect2(o + Vector2(-14, -14), Vector2(18, 14)), Color(0.75, 0.56, 0.2))
		"jump":
			c.draw_polyline(PackedVector2Array([o + Vector2(-14, -2), o + Vector2(0, -18), o + Vector2(14, -2)]), INK, 5)
			c.draw_line(o + Vector2(0, -16), o + Vector2(0, 18), INK, 5)
		"ledge":
			c.draw_rect(Rect2(o + Vector2(-2, -8), Vector2(24, 28)), steel.darkened(0.3))
			c.draw_circle(o + Vector2(-12, -4), 6, INK)
			c.draw_line(o + Vector2(-12, 2), o + Vector2(-12, 20), INK, 6)
			c.draw_line(o + Vector2(-12, 4), o + Vector2(-2, -9), INK, 4)
		"deck":
			for k in 3:
				c.draw_rect(Rect2(o + Vector2(-18, -16 + k * 14), Vector2(36, 6)), steel)
		"grate":
			c.draw_rect(Rect2(o + Vector2(-24, -7), Vector2(48, 14)), Color(0.12, 0.12, 0.12))
			for k in 4:
				c.draw_rect(Rect2(o + Vector2(-22 + k * 12, -5), Vector2(8, 10)), Color(0.85, 0.66, 0.22))
		"cover":
			c.draw_rect(Rect2(o + Vector2(-20, -4), Vector2(40, 22)), steel.darkened(0.4))
			c.draw_rect(Rect2(o + Vector2(-20, -4), Vector2(40, 5)), Color(0.75, 0.6, 0.2))
		"rock":
			c.draw_rect(Rect2(o + Vector2(-10, -22), Vector2(20, 44)), Color(0.5, 0.5, 0.44))
			c.draw_polyline(PackedVector2Array([o + Vector2(2, -18), o + Vector2(-4, -4), o + Vector2(4, 4), o + Vector2(-2, 18)]), Color(0.15, 0.15, 0.13), 3)
		"cache":
			for v in [Vector2(-10, 6), Vector2(10, 6), Vector2(0, -6)]:
				c.draw_circle(o + v, 12, Color(0.28, 0.42, 0.2))
		"rifle", "shield", "knock":
			c.draw_circle(o + Vector2(-4, -14), 7, red)
			c.draw_rect(Rect2(o + Vector2(-10, -6), Vector2(12, 26)), red.darkened(0.25))
			if kind == "rifle":
				c.draw_rect(Rect2(o + Vector2(-2, -2), Vector2(24, 5)), steel)
			elif kind == "shield":
				c.draw_rect(Rect2(o + Vector2(8, -18), Vector2(9, 38)), steel)
			else:
				c.draw_line(o + Vector2(8, -20), o + Vector2(22, -6), GOLD, 4)
				c.draw_line(o + Vector2(22, -20), o + Vector2(8, -6), GOLD, 4)
		"drone":
			c.draw_rect(Rect2(o + Vector2(-14, -6), Vector2(28, 12)), red.darkened(0.2))
			c.draw_line(o + Vector2(-24, -10), o + Vector2(-6, -10), steel, 3)
			c.draw_line(o + Vector2(6, -10), o + Vector2(24, -10), steel, 3)
