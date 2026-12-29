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
		{"name": "blend_cave_ridge", "pos": Vector2(1680, 1240)},
		{"name": "blend_command", "pos": Vector2(3840, 1240)},
		{"name": "blend_walkout", "pos": Vector2(10080, 1240)},
		{"name": "blend_exit_woods", "pos": Vector2(11520, 1240)},
		{"name": "blend_woods_creek", "pos": Vector2(12800, 1240)},
		{"name": "blend_creek_cabin", "pos": Vector2(14336, 1240)},
		{"name": "blend_cabin_road", "pos": Vector2(15616, 1240)},
		{"name": "blend_road_yard", "pos": Vector2(17152, 1240)},
		{"name": "blend_yard_outskirts", "pos": Vector2(18688, 1240)},
		{"name": "blend_outskirts_city", "pos": Vector2(20480, 1240)},
		{"name": "blend_city_alley", "pos": Vector2(22272, 1240)},
		{"name": "blend_alley_lobby", "pos": Vector2(24064, 1240)},
		{"name": "blend_lobby", "pos": Vector2(24720, 1240)},
		{"name": "blend_lobby_office", "pos": Vector2(25856, 1240)},
		{"name": "blend_office_extract", "pos": Vector2(27648, 1240)},
	]
	for shot in shots:
		player.global_position = shot["pos"]
		player.velocity = Vector2.ZERO
		camera.reset_smoothing()
		for i in 18:
			await process_frame
			await physics_frame
		await RenderingServer.frame_post_draw
		var image := root.get_viewport().get_texture().get_image()
		image.save_png("res://tools/%s.png" % shot["name"])
		print("CAPTURE ", shot["name"])

	print("BLEND_CAPTURE_PASS")
	quit(0)
