extends Control

# The ten save slots, opened from the title screen and the pause menu.
# mode is "load", "save", or "new". Set mode and playing before adding it to the tree.

signal chosen(slot: int)
signal closed

const Rooms := preload("res://scripts/rooms.gd")
const MenuScript := preload("res://scripts/menu.gd")

const GOLD := Color(0.96, 0.84, 0.5)
const INK := Color(0.88, 0.91, 0.92)
const DIM := Color(0.62, 0.68, 0.7)
const GREEN := Color(0.55, 0.92, 0.7)
const RED := Color(0.98, 0.55, 0.47)
const DARK := Color(0.08, 0.07, 0.05)
const ROWS := 5
const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

var mode := "load"
# The slot being played behind this screen, or 0 on the title screen.
var playing := 0
var deleting := false
var index := 0
var cards: Array[Button] = []
var footer: Array[Button] = []
var confirm: VBoxContainer
var title: Label
var note: Label
var hint: Label
var _page: Control
var _grid: GridContainer
var _bar: HBoxContainer
var _ask_layer: Control
var _infos := {}
var _stick_held := false
var _stick_axis := -1
var _opened_frame := 0


func _ready() -> void:
	name = "SaveSlots"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_opened_frame = Engine.get_process_frames()

	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.04, 0.05, 0.96)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_page = center
	var column := VBoxContainer.new()
	column.name = "Column"
	column.custom_minimum_size = Vector2(1180, 0)
	column.add_theme_constant_override("separation", 10)
	center.add_child(column)

	var top := HBoxContainer.new()
	column.add_child(top)
	title = _label("", 32, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	hint = _label("", 16, DIM)
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(hint)
	note = _label("", 19, INK)
	note.name = "Note"
	note.clip_text = true
	column.add_child(note)

	# Slots run down the left column and then the right, so pressing down walks them in order.
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 10)
	column.add_child(_grid)

	_bar = HBoxContainer.new()
	_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_bar.add_theme_constant_override("separation", 14)
	column.add_child(_bar)

	var ask := CenterContainer.new()
	ask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ask.visible = false
	add_child(ask)
	_ask_layer = ask
	confirm = MenuScript.new()
	confirm.name = "Confirm"
	confirm.custom_minimum_size = Vector2(560, 0)
	confirm.back.connect(_cancel_ask)
	ask.add_child(confirm)

	index = _first_index()
	_build()


func _first_index() -> int:
	match mode:
		"new":
			var empty: int = SaveGame.first_empty()
			# With every slot full, start on Back so one stray press replaces nothing.
			return empty - 1 if empty > 0 else SaveGame.SLOTS
		"save":
			return maxi(playing, 1) - 1
	var n: int = playing if playing > 0 else SaveGame.latest_slot()
	return maxi(n, 1) - 1


func _build() -> void:
	for parent in [_grid, _bar]:
		for child in parent.get_children():
			parent.remove_child(child)
			child.queue_free()
	cards.clear()
	footer.clear()
	_infos.clear()
	for n in range(1, SaveGame.SLOTS + 1):
		_infos[n] = describe(n)
		var card := _button("", _press.bind(n - 1), "Slot%d" % n, Vector2(582, 90))
		cards.append(card)
		_fill_card(card, n)
	for r in ROWS:
		_grid.add_child(cards[r])
		_grid.add_child(cards[r + ROWS])
	if mode == "load" and _can_delete_any():
		_add_footer("Cancel delete" if deleting else "Delete a save", _toggle_delete, "Delete")
	_add_footer("Back", close, "Back")
	title.text = _title()
	title.add_theme_color_override("font_color", RED if deleting else GOLD)
	_say(_intro(), INK)
	hint.text = _hint()
	select(mini(index, cards.size() + footer.size() - 1))


func _title() -> String:
	if deleting:
		return "DELETE A SAVE"
	return {"load": "LOAD GAME", "save": "SAVE GAME", "new": "NEW RESCUE"}[mode]


func _intro() -> String:
	if deleting:
		return "Choose the save you want to delete."
	match mode:
		"new":
			if SaveGame.first_empty() == 0:
				return "All %d slots are full. Choose one to replace, or go back." % SaveGame.SLOTS
			if playing > 0:
				return "Choose a slot for the new rescue. This one stays saved in slot %d." % playing
			if SaveGame.used_count() == 0:
				return "Choose a slot for your rescue."
			return "Choose a slot for the new rescue. Your other saves stay as they are."
		"save":
			return "Choose a slot. If you pick a new one, you keep playing there and slot %d stays as it is." % playing
	if playing > 0:
		return "Choose a save to load. This rescue stays saved in slot %d." % playing
	return "Choose a saved rescue to continue."


func _say(text: String, color: Color = GOLD) -> void:
	note.text = text
	note.add_theme_color_override("font_color", color)


func _hint() -> String:
	if Controls.using_controller:
		return "D-pad: choose    A: select    B: back"
	if Controls.wants_touch_controls():
		return "Tap a slot"
	return "Arrows: choose    Enter: select    Esc: back"


func _can_delete_any() -> bool:
	for n in _infos:
		if _infos[n]["used"] and n != playing:
			return true
	return false


# What a card shows for one slot. Worked out from the save itself, so older saves read correctly.
static func describe(n: int) -> Dictionary:
	if not SaveGame.has_save(n):
		return {"used": false, "ok": false, "place": "Empty slot", "goal": "", "detail": "", "progress": 0.0, "won": false}
	var data: Dictionary = SaveGame.read_save(n)
	if data.is_empty():
		return {"used": true, "ok": false, "place": "Unreadable save", "goal": "This save cannot be loaded.", "detail": "", "progress": 0.0, "won": false}
	var at := Vector2(float(data.get("x", 280.0)), float(data.get("y", 1240.0)))
	var guns: Dictionary = data.get("unlocked", {})
	var locks: Dictionary = data.get("locks", {})
	var key := bool(data.get("key_taken", false))
	var building := bool(data.get("pass_taken", false))
	var release := bool(data.get("release_taken", false))
	var won := bool(data.get("won", false))
	var steps := [
		[guns.get("smg", false), "Get the SMG above the falls"],
		[guns.get("scatter", false), "Get the Scatter Gun"],
		[data.get("door_open", false), "Break the blast door"],
		[data.get("crew_found", false), "Find the crew in holding"],
		[locks.get("grapple", false) or release, "Find the engineer's grapple"],
		[release, "Take the release in Gate Control"],
		[locks.get("winch", false) or key, "Get the winch handle"],
		[key, "Get the ranger cabin key"],
		[locks.get("sluice", false) or locks.get("checkpoint", false) or building, "Get the sluice wheel"],
		[locks.get("checkpoint", false) or building, "Get the checkpoint pass"],
		[locks.get("valve", false) or building, "Get the drain valve"],
		[building, "Get the building key"],
		[locks.get("breaker", false) or locks.get("override", false), "Get the plant breaker"],
		[locks.get("override", false), "Get the security override"],
		[won, "Call the crew out"],
	]
	var done := 0
	for i in steps.size():
		if steps[i][0]:
			done = i + 1
	var goal: String = "Crew rescued" if won else "Next: %s" % steps[done][1]
	var most := int(data.get("max_health", 20))
	var parts: PackedStringArray = ["Health %d/%d" % [int(data.get("health", most)), most]]
	if data.has("played"):
		parts.append("%s played" % _duration(float(data["played"])))
	parts.append(_when(SaveGame.saved_at(n, data)))
	return {
		"used": true, "ok": true, "place": Rooms.room_at(at)["name"], "goal": goal,
		"detail": "   ·   ".join(parts), "progress": float(done) / steps.size(), "won": won,
	}


static func _duration(seconds: float) -> String:
	var minutes := int(seconds / 60.0)
	if minutes < 1:
		return "Under 1 min"
	if minutes < 60:
		return "%d min" % minutes
	return "%dh %02dm" % [minutes / 60, minutes % 60]


static func _when(stamp: float) -> String:
	var bias := int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var t := Time.get_datetime_dict_from_unix_time(int(stamp) + bias)
	var hour := int(t["hour"])
	var shown := hour % 12
	return "%s %d, %d:%02d %s" % [MONTHS[int(t["month"]) - 1], t["day"], 12 if shown == 0 else shown, t["minute"], "AM" if hour < 12 else "PM"]


func _fill_card(card: Button, n: int) -> void:
	var info: Dictionary = _infos[n]
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12
	row.offset_right = -16
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	card.add_child(row)
	var number := _ink(_label(str(n), 30, GOLD), GOLD)
	number.custom_minimum_size.x = 44
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(number)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_constant_override("separation", 0)
	row.add_child(words)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(head)
	var place := _ink(_label(info["place"], 21, Color.WHITE), Color.WHITE if info["used"] else DIM)
	place.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	place.clip_text = true
	head.add_child(place)
	var tag := ""
	if n == playing:
		tag = "Playing now"
	elif playing == 0 and mode == "load" and n == SaveGame.slot and info["ok"]:
		tag = "Latest"
	if info["ok"]:
		tag = ("%s   " % tag if tag != "" else "") + "%d%%" % roundi(info["progress"] * 100.0)
	if tag != "":
		var mark := _ink(_label(tag, 16, GREEN), GREEN)
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		head.add_child(mark)
	if info["used"]:
		var goal := _ink(_label(info["goal"], 17, INK), GREEN if info["won"] else INK)
		goal.clip_text = true
		words.add_child(goal)
		var detail := _ink(_label(info["detail"], 15, DIM), DIM)
		detail.clip_text = true
		words.add_child(detail)
	elif mode != "load":
		words.add_child(_ink(_label("Start here" if mode == "new" else "Save here", 17, DIM), DIM))


func _ink(l: Label, color: Color) -> Label:
	l.set_meta("ink", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _usable(n: int) -> bool:
	var info: Dictionary = _infos[n]
	if deleting:
		return info["used"] and n != playing
	if mode == "load":
		return info["ok"]
	return true


func select(i: int) -> void:
	index = i
	for k in cards.size():
		var on := k == index
		var card := cards[k]
		_style(card, on, deleting)
		card.modulate.a = 1.0 if on or _usable(k + 1) else 0.55
		for l in card.find_children("*", "Label", true, false):
			l.add_theme_color_override("font_color", DARK if on else l.get_meta("ink"))
	for k in footer.size():
		_style(footer[k], cards.size() + k == index, false)


func _press(i: int) -> void:
	select(i)
	var n := i + 1
	var info: Dictionary = _infos[n]
	if deleting:
		if n == playing:
			_say("You are playing slot %d. Delete it from the title screen." % n, RED)
		elif not info["used"]:
			_say("Slot %d is already empty." % n)
		else:
			_ask("Delete slot %d?" % n, info, "Delete this save", _delete.bind(n))
		return
	match mode:
		"load":
			if not info["used"]:
				_say("Slot %d is empty. Choose a saved rescue." % n)
			elif not info["ok"]:
				_say("Slot %d cannot be loaded. You can delete it." % n, RED)
			else:
				_choose(n)
		"save":
			if info["used"] and n != playing:
				_ask("Replace slot %d?" % n, info, "Replace it", _choose.bind(n))
			else:
				_choose(n)
		"new":
			if info["used"]:
				_ask("Replace slot %d?" % n, info, "Erase and start over", _choose.bind(n))
			else:
				_choose(n)


func _choose(n: int) -> void:
	if is_queued_for_deletion():
		return
	chosen.emit(n)


func _ask(question: String, info: Dictionary, yes: String, action: Callable) -> void:
	_page.visible = false
	_ask_layer.visible = true
	confirm.clear()
	confirm.add_title(question, 38, RED)
	confirm.add_title("%s\n%s\n%s" % [info["place"], info["goal"], info["detail"]], 19, INK)
	confirm.add_title("That saved rescue will be erased for good.", 19, GOLD)
	confirm.add_button("Keep it", _cancel_ask, "Keep")
	confirm.add_button(yes, func():
		_cancel_ask()
		action.call(), "Erase")


func asking() -> bool:
	return _ask_layer.visible


func _cancel_ask() -> void:
	_ask_layer.visible = false
	_page.visible = true
	_opened_frame = Engine.get_process_frames()


func _toggle_delete() -> void:
	deleting = not deleting
	if deleting:
		for n in _infos:
			if _infos[n]["used"] and n != playing:
				index = n - 1
				break
	_build()


func _delete(n: int) -> void:
	SaveGame.clear_save(n)
	deleting = false
	if playing == 0 and n == SaveGame.slot:
		SaveGame.slot = maxi(SaveGame.latest_slot(), 1)
	_build()
	_say("Slot %d was deleted." % n)


# Called by the owner when a save could not be written.
func failed(text: String) -> void:
	_build()
	_say(text, RED)


func go_back() -> void:
	if asking():
		_cancel_ask()
	elif deleting:
		_toggle_delete()
	else:
		close()


func close() -> void:
	if is_queued_for_deletion():
		return
	visible = false
	queue_free()
	closed.emit()


func move(dx: int, dy: int) -> void:
	var count := cards.size()
	if index >= count:
		if dx != 0:
			select(count + posmod(index - count + dx, footer.size()))
		elif dy < 0:
			select(ROWS - 1)
		else:
			select(0)
		return
	var col := index / ROWS
	var r := index % ROWS
	if dx != 0:
		select(posmod(col + dx, 2) * ROWS + r)
	elif r + dy < 0 or r + dy >= ROWS:
		select(count + footer.size() - 1)
	else:
		select(index + dy)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var step := Vector2i.ZERO
	var act := ""
	if event is InputEventKey and event.pressed:
		match event.physical_keycode:
			KEY_UP, KEY_W:
				step.y = -1
			KEY_DOWN, KEY_S:
				step.y = 1
			KEY_LEFT, KEY_A:
				step.x = -1
			KEY_RIGHT, KEY_D:
				step.x = 1
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				act = "" if event.echo else "accept"
			KEY_DELETE:
				act = "" if event.echo else "delete"
			KEY_ESCAPE, KEY_BACKSPACE, KEY_P:
				act = "" if event.echo else "back"
	elif event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_DPAD_UP:
				step.y = -1
			JOY_BUTTON_DPAD_DOWN:
				step.y = 1
			JOY_BUTTON_DPAD_LEFT:
				step.x = -1
			JOY_BUTTON_DPAD_RIGHT:
				step.x = 1
			JOY_BUTTON_A:
				act = "accept"
			JOY_BUTTON_X:
				act = "delete"
			JOY_BUTTON_B, JOY_BUTTON_START:
				act = "back"
	elif event is InputEventJoypadMotion and (event.axis == JOY_AXIS_LEFT_Y or event.axis == JOY_AXIS_LEFT_X):
		if asking():
			return
		if absf(event.axis_value) > 0.6 and not _stick_held:
			_stick_held = true
			_stick_axis = event.axis
			var dir := 1 if event.axis_value > 0.0 else -1
			step = Vector2i(dir, 0) if event.axis == JOY_AXIS_LEFT_X else Vector2i(0, dir)
		elif absf(event.axis_value) < 0.3 and _stick_held and _stick_axis == event.axis:
			_stick_held = false
	if step == Vector2i.ZERO and act == "":
		return
	if asking():
		# The confirmation menu handles its own keys. Only the pause keys reach here.
		if act == "back":
			get_viewport().set_input_as_handled()
			_cancel_ask()
		return
	get_viewport().set_input_as_handled()
	if Engine.get_process_frames() - _opened_frame < 2:
		return
	Controls.using_controller = not (event is InputEventKey)
	hint.text = _hint()
	if step != Vector2i.ZERO:
		move(step.x, step.y)
	elif act == "accept":
		if index < cards.size():
			_press(index)
		else:
			footer[index - cards.size()].pressed.emit()
	elif act == "delete":
		if mode == "load" and index < cards.size():
			var n := index + 1
			if _infos[n]["used"] and n != playing:
				_ask("Delete slot %d?" % n, _infos[n], "Delete this save", _delete.bind(n))
	else:
		go_back()


func _add_footer(caption: String, callback: Callable, node_name: String) -> void:
	var b := _button(caption, callback, node_name, Vector2(240, 50))
	b.add_theme_font_size_override("font_size", 20)
	_bar.add_child(b)
	footer.append(b)


func _button(caption: String, callback: Callable, node_name: String, box: Vector2) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = caption
	b.custom_minimum_size = box
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(callback)
	b.gui_input.connect(func(event):
		if event is InputEventMouseMotion and event.relative.length() > 0.5:
			var i := cards.find(b)
			if i < 0:
				i = cards.size() + footer.find(b)
			if i != index:
				select(i))
	return b


func _style(b: Button, on: bool, danger: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = (Color(0.95, 0.55, 0.47) if danger else Color(0.85, 0.68, 0.30)) if on else Color(0.10, 0.12, 0.14)
	style.border_color = Color(1.0, 0.92, 0.7) if on else Color(0.38, 0.42, 0.44)
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	for state in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(state, style)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, DARK if on else INK)


func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	return l
