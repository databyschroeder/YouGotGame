extends SceneTree

# Captures the storm drain, the alley gate, and the city map. Pass -- out=DIR and only=name.

const SHOTS := [
	["hatch", Vector2(20720, 1240)],
	["gate", Vector2(22340, 1240)],
	["street", Vector2(20720, 2000)],
	["gap", Vector2(21580, 2000)],
	["alleyrun", Vector2(22680, 2000)],
	["sump", Vector2(21000, 2760)],
	["valve", Vector2(23240, 2760)],
	["exit", Vector2(23480, 1240)],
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
	main.release_taken = true
	main.key_taken = true
	main.locks["winch"] = true
	main.locks["sluice"] = true
	main.locks["checkpoint"] = true
	for enemy in main.get_node("Enemies").get_children():
		enemy.set_physics_process(false)
	for gate_name in ["RoadGate", "YardGate", "YardChain", "CheckpointGate"]:
		var gate := main.get_node_or_null(gate_name)
		if gate:
			gate.queue_free()
	var map: Control = main.get_node("HUD/Map")
	for shot in SHOTS:
		map.visited[map._room_at(shot[1])] = true
		if only != "" and only != shot[0]:
			continue
		player.global_position = shot[1]
		player.velocity = Vector2.ZERO
		main.arrival_timer = 0.0
		main._update_camera(0.0, true)
		camera.reset_smoothing()
		await _wait(8)
		main._update_camera(0.0, true)
		await _shot(dir, "drain_" + shot[0])
	if only == "" or only == "map":
		for room in ["Street", "Alley", "StreetDrain", "StormMain", "AlleyRun", "ValveRoom"]:
			map.visited[room] = true
		player.global_position = Vector2(23240, 2760)
		main._update_camera(0.0, true)
		main._toggle_pause()
		main._show_full_map()
		main.get_node("HUD/Map").page = 2
		await _shot(dir, "drain_map")
	print("DRAIN_CAPTURE_DONE")
	quit(0)
