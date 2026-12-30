extends SceneTree

# Captures the lower levels, the grapple in use, and the map. Pass -- out=DIR and only=name.

const Rooms := preload("res://scripts/rooms.gd")

const SHOTS := [
	["entry", Vector2(7400, 1240)],
	["lockup", Vector2(7000, 2000)],
	["archive", Vector2(8000, 2000)],
	["shop", Vector2(5300, 2000)],
	["flood", Vector2(4150, 2000)],
	["drain", Vector2(2900, 2000)],
	["sump", Vector2(1500, 2000)],
	["turbine", Vector2(3300, 2760)],
	["pumps", Vector2(4800, 2760)],
	["bunker", Vector2(1800, 2760)],
	["cistern", Vector2(5400, 3560)],
	["ore", Vector2(3900, 3560)],
	["den", Vector2(2500, 3560)],
	["grotto", Vector2(1900, 3560)],
	["chasm", Vector2(6900, 3560)],
	["boiler", Vector2(8700, 3560)],
	["spill", Vector2(6400, 2760)],
	["lift", Vector2(9200, 2760)],
	["control", Vector2(8800, 2000)],
	["exit", Vector2(8660, 1240)],
	["loft", Vector2(860, 1240)],
	["loftin", Vector2(1000, 820)],
	["wardenin", Vector2(7000, 290)],
	["grottoin", Vector2(1500, 3200)],
	["falls", Vector2(1900, 1040)],
	["watch", Vector2(5080, 720)],
	["warden", Vector2(6600, 600)],
]


func _initialize() -> void:
	call_deferred("_run")


func _wait(n: int) -> void:
	for i in n:
		await process_frame


func _shot(dir: String, shot_name: String) -> void:
	await _wait(12)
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
	var controls := root.get_node("Controls")
	controls.scripted = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await _wait(5)
	var player: CharacterBody2D = main.get_node("Player")
	var camera: Camera2D = player.get_node("Camera2D")
	camera.position_smoothing_enabled = false
	main.door_open = true
	main.crew_found = true
	for enemy in main.get_node("Enemies").get_children():
		enemy.set_physics_process(false)
	var map: Control = main.get_node("HUD/Map")
	for shot in SHOTS:
		map.visited[map._room_at(shot[1])] = true
		if only != "" and only != shot[0]:
			continue
		if shot[0] == "grotto":
			main._give_grapple()
		player.global_position = shot[1]
		player.velocity = Vector2.ZERO
		main._update_camera(0.0, true)
		camera.reset_smoothing()
		await _wait(8)
		main._update_camera(0.0, true)
		if shot[0] == "entry":
			main.arrival_timer = 0.0
		await _shot(dir, "deep_" + shot[0])
	if only == "" or only == "use":
		main._give_grapple()
		var depths: Node = main.get_node("Level/Geometry/Depths")
		player.global_position = Vector2(6900, 3560)
		main._update_camera(0.0, true)
		await _wait(5)
		player.grapple.fire(depths.get_node("RingClimb"))
		for i in 10:
			await physics_frame
		player.set_physics_process(false)
		await _shot(dir, "deep_zip")
		player.set_physics_process(true)
		player.grapple.release()
		player.global_position = Vector2(6420, 2760)
		await _wait(5)
		player.grapple.fire(depths.get_node("RingHang1"))
		for i in 60:
			await physics_frame
		main.guide.toggle()
		await _shot(dir, "deep_hang")
		controls.using_touch = true
		await _shot(dir, "deep_touch")
		controls.using_touch = false
		for room in Rooms.all_rooms():
			map.visited[room["id"]] = true
		main._toggle_pause()
		main._show_full_map()
		await _shot(dir, "deep_map")
		main._resume_rescue()
	quit(0)
