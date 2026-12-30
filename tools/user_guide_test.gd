extends SceneTree

# The How to play guide opens from the title and pause menus and works on every device.

const Pages := preload("res://scripts/user_guide_pages.gd")


func _initialize() -> void:
	call_deferred("_run")


func _wait(n: int = 4) -> void:
	for i in n:
		await process_frame


func _joy(button: int) -> void:
	for down in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(3)


func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(3)


func _click(b: Button) -> void:
	var at := root.get_final_transform() * b.get_global_rect().get_center()
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = at
		event.global_position = at
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(3)


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var controls := root.get_node("Controls")
	controls.scripted = true
	root.get_node("SaveGame").clear_save()
	change_scene_to_file("res://scenes/title.tscn")
	await _wait(6)
	var title := current_scene
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	var guide = title.guide
	if guide == null or title.menu.visible:
		return _fail("Guide did not open from the title screen")
	if guide.device != 1 or guide.page != 0:
		return _fail("Guide should open on page one with controller buttons")
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_DPAD_RIGHT)
	await _joy(JOY_BUTTON_DPAD_UP)
	if guide.page != 1:
		return _fail("D-pad did not turn pages")
	await _joy(JOY_BUTTON_Y)
	if guide.device != 2:
		return _fail("Y did not switch controls")
	await _key(KEY_TAB)
	if guide.device != 0:
		return _fail("Tab did not switch controls")

	# Every page fits on screen and names real controls.
	for d in Pages.DEVICES.size():
		guide.device = d
		for i in Pages.PAGES.size():
			guide.show_page(i)
			await _wait(3)
			for l in guide.find_children("*", "RichTextLabel", true, false):
				if l.text.contains("{"):
					return _fail("Unknown control in: " + l.text)
			var back: Button = guide.find_child("Back", true, false)
			var view: Rect2 = guide.get_viewport_rect()
			var whole: Control = back.get_parent().get_parent()
			if not view.encloses(whole.get_global_rect()) or whole.size.y > 680.0:
				return _fail("Page %s runs off the screen" % Pages.PAGES[i]["title"])

	await _click(guide.topics[6])
	if guide.page != 6:
		return _fail("Clicking a topic did not open it")
	await _click(guide.find_child("Next", true, false))
	if guide.page != 7:
		return _fail("Next button did not turn the page")
	await _click(guide.find_child("Back", true, false))
	if title.guide != null or not title.menu.visible:
		return _fail("Back button did not close the guide")

	change_scene_to_file("res://scenes/main.tscn")
	await _wait(10)
	var main := current_scene
	await _joy(JOY_BUTTON_START)
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	if main.menu_page != "guide":
		return _fail("Guide did not open from the pause menu")
	await _joy(JOY_BUTTON_Y)
	await _joy(JOY_BUTTON_DPAD_UP)
	if main.guide.shown or main.goal_shown or main.user_guide.page != Pages.PAGES.size() - 1:
		return _fail("Guide input leaked into the game")
	await _joy(JOY_BUTTON_B)
	if main.menu_page != "main" or not main.paused or not main.menu.visible:
		return _fail("B did not return to the pause menu")
	await _joy(JOY_BUTTON_A)
	await _key(KEY_ESCAPE)
	if main.menu_page != "main" or not main.paused:
		return _fail("Escape did not return to the pause menu")
	await _joy(JOY_BUTTON_B)
	if main.paused:
		return _fail("Could not resume after the guide")
	print("USER_GUIDE_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	print("USER_GUIDE_TEST_FAIL: " + message)
	quit(1)
