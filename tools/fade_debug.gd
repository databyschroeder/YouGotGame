extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	for i in 8:
		await process_frame
		await physics_frame

	var player: CharacterBody2D = main.get_node("Player")
	var camera: Camera2D = player.get_node("Camera2D")
	camera.position_smoothing_enabled = false
	player.global_position = Vector2(20480, 1240)
	player.velocity = Vector2.ZERO
	camera.reset_smoothing()
	for i in 10:
		await process_frame
		await physics_frame

	var geometry: Node2D = main.get_node("Level/Geometry")
	var city: Sprite2D = null
	var outskirts: Sprite2D = null
	for child in geometry.get_children():
		if child is Sprite2D and absf(child.position.x - 19990.0) < 1.0:
			city = child
		if child is Sprite2D and absf(child.position.x - 18198.0) < 2.0:
			outskirts = child
	print("CITY ", city, " OUTSKIRTS ", outskirts)
	if city:
		print("CITY mat ", city.material, " mod ", city.modulate, " vis ", city.visible, " z ", city.z_index)

	await _shot("fade_both")
	if city:
		city.visible = false
	await _shot("fade_hide_city")
	if city:
		city.visible = true
		city.material = null
	await _shot("fade_city_noshader")
	if city:
		city.material = null
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/edge_fade.gdshader")
		mat.set_shader_parameter("fade_left", 0.35)
		mat.set_shader_parameter("fade_right", 0.35)
		mat.set_shader_parameter("uv_span", 1.0)
		city.material = mat
		# Force a very obvious fade: left half gone.
		mat.set_shader_parameter("fade_left", 0.9)
	await _shot("fade_city_strong")
	print("FADE_DEBUG_PASS")
	quit(0)


func _shot(name: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://tools/%s.png" % name)
	print("SHOT ", name, " mid=", image.get_pixel(400, 300), " right=", image.get_pixel(900, 300))
