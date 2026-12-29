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
		{"name": "capture_exit", "pos": Vector2(11000, 1240)},
		{"name": "capture_woods", "pos": Vector2(11900, 1240)},
		{"name": "capture_creek", "pos": Vector2(13400, 1240)},
		{"name": "capture_cabin", "pos": Vector2(14940, 940)},
		{"name": "capture_road", "pos": Vector2(16400, 1240)},
		{"name": "capture_outskirts", "pos": Vector2(19400, 1240)},
		{"name": "capture_city", "pos": Vector2(21200, 1240)},
		{"name": "capture_alley", "pos": Vector2(22940, 940)},
		{"name": "capture_lobby", "pos": Vector2(24600, 1240)},
		{"name": "capture_office", "pos": Vector2(25040, 940)},
		{"name": "capture_extract", "pos": Vector2(28800, 1240)},
	]
	for shot in shots:
		player.global_position = shot["pos"]
		player.velocity = Vector2.ZERO
		for i in 36:
			await process_frame
			await physics_frame
		await RenderingServer.frame_post_draw
		var image := root.get_viewport().get_texture().get_image()
		var path := "res://tools/%s.png" % shot["name"]
		image.save_png(path)
		print("CAPTURE ", path)

	print("WOODS_CAPTURE_PASS")
	quit(0)
