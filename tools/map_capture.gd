extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	for i in 12:
		await process_frame
		await physics_frame

	var player: CharacterBody2D = main.get_node("Player")
	var shots := [
		{"name": "capture_map_floor", "pos": Vector2(21200, 1240)},
		{"name": "capture_map_office", "pos": Vector2(25040, 940)},
		{"name": "capture_map_alley", "pos": Vector2(22940, 940)},
	]
	for shot in shots:
		player.global_position = shot["pos"]
		player.velocity = Vector2.ZERO
		for i in 30:
			await process_frame
			await physics_frame
		await RenderingServer.frame_post_draw
		var image := root.get_viewport().get_texture().get_image()
		image.save_png("res://tools/%s.png" % shot["name"])
		print("CAPTURE ", shot["name"])

	var map: Control = main.get_node("HUD/Map")
	var hide := InputEventAction.new()
	hide.action = "toggle_map"
	hide.pressed = true
	map._unhandled_input(hide)
	player.global_position = Vector2(25040, 940)
	for i in 20:
		await process_frame
		await physics_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("res://tools/capture_map_hidden.png")
	print("CAPTURE capture_map_hidden")
	print("MAP_CAPTURE_PASS")
	quit(0)
