extends SceneTree

# Captures the save slot screens. Pass -- out=DIR.


func _initialize() -> void:
	call_deferred("_run")


func _shot(dir: String, shot_name: String) -> void:
	for i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, shot_name])


func _run() -> void:
	var dir := "res://tools"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="):
			dir = arg.substr(4)
	var controls := root.get_node("Controls")
	controls.scripted = true
	controls.using_controller = true
	var save := root.get_node("SaveGame")
	save.clear_all()
	save.autosave_in_test = true
	var guns := {"pistol": true, "smg": true, "scatter": true}
	var all := {"grapple": true, "winch": true, "checkpoint": true, "override": true}
	save.write_save({"x": 400.0, "y": 1240.0, "health": 20, "max_health": 20, "played": 30.0, "locks": {}}, 4)
	save.write_save({"x": 28800.0, "y": 1240.0, "health": 40, "max_health": 44, "played": 5400.0, "locks": all, "unlocked": guns,
		"door_open": true, "crew_found": true, "release_taken": true, "key_taken": true, "pass_taken": true, "won": true}, 3)
	save.write_save({"x": 1700.0, "y": 1040.0, "health": 12, "max_health": 20, "played": 400.0, "locks": {}, "unlocked": {"pistol": true, "smg": true}}, 2)
	save.write_save({"x": 2400.0, "y": 3560.0, "health": 17, "max_health": 24, "played": 1500.0, "locks": {"grapple": true}, "unlocked": guns,
		"door_open": true, "crew_found": true}, 1)
	save.slot = 1
	change_scene_to_file("res://scenes/title.tscn")
	await _shot(dir, "slots_title")
	var title := current_scene
	title._show_slots("load")
	await _shot(dir, "slots_load")
	title.slots._toggle_delete()
	await _shot(dir, "slots_delete")
	title.slots._press(1)
	await _shot(dir, "slots_ask")
	title.slots.close()
	title._show_slots("new")
	await _shot(dir, "slots_new")
	title.slots.close()
	title._continue()
	for i in 20:
		await process_frame
	var main := current_scene
	main._toggle_pause()
	await _shot(dir, "slots_pause")
	main._show_slots("save")
	await _shot(dir, "slots_save")
	main._on_slot_chosen(5, "save")
	await _shot(dir, "slots_saved")
	main.won = true
	main._show_main_menu()
	await _shot(dir, "slots_won")
	save.clear_all()
	quit(0)
