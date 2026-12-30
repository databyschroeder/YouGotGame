extends SceneTree

# Ten save slots: separate rescues, saving by hand, loading, replacing, and deleting.

var Slots: GDScript
var save: Node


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


func _click(b: Control) -> void:
	if b == null:
		_fail("Missing button")
		return
	var at := root.get_final_transform() * b.get_global_rect().get_center()
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = at
		event.global_position = at
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(3)


func _tap(b: Control) -> void:
	var at := root.get_final_transform() * b.get_global_rect().get_center()
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = at
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(3)


func _press(node_name: String) -> void:
	var scene := current_scene
	var from: Node = scene.slots if scene.slots else scene.menu
	await _click(from.find_child(node_name, true, false))


func _raw(n: int) -> String:
	return FileAccess.get_file_as_string(save._path(n))


func _settle() -> Node:
	await _wait(10)
	return current_scene


func _run() -> void:
	root.size = Vector2i(1280, 720)
	root.get_node("Controls").scripted = true
	Slots = load("res://scripts/save_slots.gd")
	save = root.get_node("SaveGame")
	save.clear_all()
	save.autosave_in_test = true
	if save.SLOTS < 10:
		return _fail("Fewer than ten slots")

	# A save from before slots existed.
	var old := FileAccess.open(save._path(1), FileAccess.WRITE)
	old.store_string('{"x":3000.0,"y":1240.0,"health":13,"max_health":20,"locks":{},"unlocked":{"pistol":true,"smg":true}}')
	old.close()
	var first := _raw(1)
	if Slots.describe(1)["place"] != "Deep Tunnels" or not Slots.describe(1)["goal"].contains("Scatter"):
		return _fail("Old save was not described: %s" % Slots.describe(1))

	change_scene_to_file("res://scenes/title.tscn")
	var title := await _settle()
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	var screen = title.slots
	if screen == null or screen.cards.size() != 10 or screen.index != 1:
		return _fail("New rescue should open ten slots on slot 2")
	var view: Rect2 = screen.get_viewport_rect()
	for b in screen.cards + screen.footer:
		if not view.encloses(b.get_global_rect()):
			return _fail("%s is off screen" % b.name)
	await _joy(JOY_BUTTON_DPAD_RIGHT)
	if screen.index != 6:
		return _fail("Right did not cross to slot 7")
	await _key(KEY_LEFT)
	if screen.index != 1:
		return _fail("Left did not return to slot 2")
	await _joy(JOY_BUTTON_A)
	var main := await _settle()
	var player = main.get_node("Player")
	if save.slot != 2 or player.unlocked.get("smg", false) or not save.has_save(2):
		return _fail("New rescue did not start in slot 2")

	# Play the new one, then save it by hand into slot 3.
	player.global_position = Vector2(1720, 1040)
	player.unlock_weapon("smg")
	player.health = 9
	await _wait(6)
	await _joy(JOY_BUTTON_START)
	if not root.get_visible_rect().encloses(main.menu.get_global_rect()):
		return _fail("Pause menu is off screen")
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	if main.menu_page != "slots" or main.slots.mode != "save" or main.slots.index != 1:
		return _fail("Save game did not open on the current slot")
	await _joy(JOY_BUTTON_DPAD_UP)
	await _joy(JOY_BUTTON_A)
	if not main.slots.asking():
		return _fail("Saving over another slot did not ask")
	await _key(KEY_ESCAPE)
	if main.slots == null or main.slots.asking():
		return _fail("Escape should only close the question")
	var second := _raw(2)
	await _press("Slot3")
	if save.slot != 3 or main.menu_page != "main" or not main.menu.get_node("Where").text.contains("slot 3"):
		return _fail("Saving to slot 3 failed")
	await _joy(JOY_BUTTON_A)
	player.health = 5
	await _joy(JOY_BUTTON_START)
	if int(save.read_save(3)["health"]) != 5 or _raw(2) != second or _raw(1) != first:
		return _fail("Autosave did not stay inside slot 3")

	# Go back to the first rescue from the pause menu.
	await _press("Load")
	await _press("Slot8")
	if main.slots == null or save.slot != 3:
		return _fail("An empty slot was loaded")
	await _press("Slot1")
	main = await _settle()
	player = main.get_node("Player")
	if save.slot != 1 or paused or player.health != 13 or absf(player.global_position.x - 3000.0) > 60.0:
		return _fail("Loading slot 1 failed. health=%d x=%s" % [player.health, player.global_position.x])

	# Dying and retrying stays in the same slot.
	player.take_weapon_hit(99)
	await create_timer(1.6).timeout
	await _wait()
	if main.menu.get_node_or_null("Save") != null or main.menu.get_node_or_null("Load") == null:
		return _fail("Death menu should offer Load only")
	await _press("Retry")
	main = await _settle()
	player = main.get_node("Player")
	if save.slot != 1 or player.dead or not player.unlocked.get("smg", false):
		return _fail("Retry left slot 1")

	# A new rescue from the pause menu keeps this one.
	await _joy(JOY_BUTTON_START)
	await _press("New")
	if main.slots.index != 3:
		return _fail("New rescue should offer slot 4")
	await _joy(JOY_BUTTON_A)
	main = await _settle()
	if save.slot != 4 or main.continued or not save.has_save(1):
		return _fail("New rescue from pause failed")

	# Finishing keeps the slot.
	for flag in ["door_open", "crew_found", "release_taken", "key_taken", "pass_taken"]:
		main.set(flag, true)
	main._on_exit_entered(main.get_node("Player"))
	if not save.read_save(4).get("won", false) or Slots.describe(4)["goal"] != "Crew rescued":
		return _fail("A finished rescue was not kept")
	main._toggle_pause()
	await _wait()
	if not root.get_visible_rect().encloses(main.menu.get_global_rect()):
		return _fail("Win menu is off screen")
	await _press("Title")
	title = await _settle()
	if save.latest_slot() != 4:
		return _fail("Continue should point at the latest slot")

	# Delete from the title screen.
	await _press("Load")
	await _tap(title.slots.find_child("Delete", true, false))
	if not title.slots.deleting:
		return _fail("Tapping Delete a save did nothing")
	await _press("Slot4")
	await _press("Keep")
	if not save.has_save(4):
		return _fail("Keep it deleted the save")
	await _press("Slot4")
	await _press("Erase")
	if save.has_save(4) or save.slot != 1:
		return _fail("Delete failed")
	await _press("Slot2")
	main = await _settle()
	if save.slot != 2 or main.get_node("Player").health != 9:
		return _fail("Loading slot 2 from the title failed")

	# All ten full, and one unreadable.
	for n in range(1, 11):
		if not save.has_save(n):
			save.write_save({"x": 280.0, "y": 1240.0}, n)
	var bad := FileAccess.open(save._path(10), FileAccess.WRITE)
	bad.store_string("not a save")
	bad.close()
	if save.first_empty() != 0 or Slots.describe(10)["ok"]:
		return _fail("Full or unreadable slots were misread")
	await _joy(JOY_BUTTON_START)
	await _press("New")
	if main.slots.index != 10:
		return _fail("With every slot full the choice should start on Back")
	await _press("Slot10")
	await _press("Erase")
	main = await _settle()
	if save.slot != 10 or save.read_save(10).is_empty() or main.continued:
		return _fail("Replacing slot 10 failed")

	save.clear_all()
	print("SAVE_SLOTS_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	if save:
		save.clear_all()
	print("SAVE_SLOTS_TEST_FAIL: " + message)
	quit(1)
