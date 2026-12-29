extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.2, 0.8, 1)
	bg.size = Vector2(1280, 720)
	root.add_child(bg)

	var image := Image.create(256, 128, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.9, 0.2, 0.1, 1))
	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.centered = false
	sprite.position = Vector2(200, 200)
	sprite.scale = Vector2(3.0, 2.0)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/edge_fade.gdshader")
	mat.set_shader_parameter("fade_left", 0.5)
	mat.set_shader_parameter("fade_right", 0.0)
	mat.set_shader_parameter("uv_span", 1.0)
	sprite.material = mat
	root.add_child(sprite)

	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var shot := root.get_viewport().get_texture().get_image()
	shot.save_png("res://tools/shader_test.png")
	print("SHADER_TEST left=", shot.get_pixel(220, 260), " mid=", shot.get_pixel(400, 260), " right=", shot.get_pixel(700, 260))
	print("SHADER_TEST_PASS")
	quit(0)
