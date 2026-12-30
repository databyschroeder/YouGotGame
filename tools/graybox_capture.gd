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
	var camera: Camera2D = player.get_node("Camera2D")
	camera.position_smoothing_enabled = false
	var shots := [
		{"name": "graybox_cave", "pos": Vector2(1100, 1240)},
		{"name": "graybox_falls", "pos": Vector2(2100, 1240)},
		{"name": "graybox_tunnels", "pos": Vector2(3200, 1240)},
		{"name": "graybox_barracks", "pos": Vector2(3260, 840)},
		{"name": "graybox_holding", "pos": Vector2(6200, 1240)},
		{"name": "graybox_cells", "pos": Vector2(6680, 1040)},
		{"name": "graybox_walkout", "pos": Vector2(9800, 1240)},
		{"name": "graybox_tree", "pos": Vector2(11000, 1240)},
		{"name": "graybox_cabin", "pos": Vector2(14940, 940)},
		{"name": "graybox_city", "pos": Vector2(21200, 1240)},
		{"name": "graybox_lobby", "pos": Vector2(24600, 1240)},
		{"name": "graybox_extract", "pos": Vector2(28800, 1240)},
	]
	for shot in shots:
		player.global_position = shot["pos"]
		player.velocity = Vector2.ZERO
		camera.reset_smoothing()
		for i in 16:
			await process_frame
			await physics_frame
		await RenderingServer.frame_post_draw
		var image := root.get_viewport().get_texture().get_image()
		image.save_png("res://tools/%s.png" % shot["name"])
		print("CAPTURE ", shot["name"])

	print("GRAYBOX_CAPTURE_PASS")
	quit(0)
