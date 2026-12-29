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
		{"name": "tunnel_door", "pos": Vector2(2480, 1240)},
		{"name": "tunnel_cache", "pos": Vector2(2660, 1240)},
		{"name": "tunnel_balcony", "pos": Vector2(2520, 1140)},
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
		print("CAPTURE ", shot["name"], " pos=", player.global_position)

	print("TUNNEL_CAPTURE_PASS")
	quit(0)
