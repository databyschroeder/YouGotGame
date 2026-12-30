extends SceneTree

# Captures the new rooms, joins, and menus. Pass -- out=DIR to choose a folder, and only=name to pick shots.

const SHOTS := [
	["walkout", Vector2(10040, 1240)],
	["blind", Vector2(10900, 1100)],
	["canopy", Vector2(12000, 560)],
	["lookout", Vector2(11250, 320)],
	["creekgate", Vector2(12700, 1240)],
	["ridge", Vector2(13900, 560)],
	["cabin", Vector2(14900, 940)],
	["road", Vector2(15716, 1240)],
	["mill", Vector2(18100, 560)],
	["signal", Vector2(19600, 500)],
	["city", Vector2(20480, 1240)],
	["roofs", Vector2(21700, 560)],
	["lobby", Vector2(24064, 1240)],
	["briefing", Vector2(25900, 560)],
	["server", Vector2(25800, 300)],
	["extract", Vector2(28600, 1240)],
]


func _initialize() -> void:
	call_deferred("_run")


func _wait(n: int) -> void:
	for i in n:
		await process_frame


func _shot(dir: String, shot_name: String) -> void:
	await _wait(20)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, shot_name])
	print("CAPTURE ", shot_name)


func _run() -> void:
	var dir := "res://tools"
	var only := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="):
			dir = arg.substr(4)
		elif arg.begins_with("only="):
			only = arg.substr(5)
	var save := root.get_node("SaveGame")
	save.write_save({"x": 12000.0, "y": 1240.0})
	if only == "" or only == "menu":
		var title: Node = load("res://scenes/title.tscn").instantiate()
		root.add_child(title)
		current_scene = title
		await _shot(dir, "route_title")
		title.queue_free()
		await _wait(2)
	save.clear_save()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await _wait(5)
	var player: CharacterBody2D = main.get_node("Player")
	var camera: Camera2D = player.get_node("Camera2D")
	camera.position_smoothing_enabled = false
	player.set_physics_process(false)
	var map: Control = main.get_node("HUD/Map")
	for shot in SHOTS:
		map.visited[map._room_at(shot[1])] = true
		map.visited[map._room_at(Vector2(shot[1].x, 1240))] = true
		if only != "" and only != shot[0]:
			continue
		player.global_position = shot[1]
		camera.reset_smoothing()
		await _shot(dir, "route_" + shot[0])
	if only == "" or only == "menu":
		player.global_position = Vector2(12000, 560)
		await _wait(3)
		main._toggle_pause()
		await _shot(dir, "route_pause")
		main._show_full_map()
		await _shot(dir, "route_map")
		main._resume_rescue()
		root.get_node("Controls").using_touch = true
		await _shot(dir, "route_touch")
	quit(0)
