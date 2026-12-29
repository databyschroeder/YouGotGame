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
	player.global_position = Vector2(24064, 1240)
	player.velocity = Vector2.ZERO
	camera.reset_smoothing()
	for i in 10:
		await process_frame
		await physics_frame

	var geometry: Node2D = main.get_node("Level/Geometry")
	var wall: Sprite2D = null
	var floor_plate: Sprite2D = null
	for child in geometry.get_children():
		if child is Sprite2D:
			var sprite := child as Sprite2D
			if sprite.region_enabled and sprite.position.y == 0.0 and sprite.position.x > 22000.0 and sprite.position.x < 24000.0 and sprite.z_index == -20:
				wall = sprite
			if sprite.region_enabled and absf(sprite.position.y - 1268.0) < 1.0 and sprite.position.x > 19000.0 and sprite.position.x < 21000.0:
				floor_plate = sprite
	print("WALL ", wall.position if wall else null, " FLOOR ", floor_plate.position if floor_plate else null)
	if wall and wall.material is ShaderMaterial:
		var mat := wall.material as ShaderMaterial
		print("WALL fade ", mat.get_shader_parameter("fade_left"), " span ", mat.get_shader_parameter("uv_span"), " region ", wall.region_rect, " scale ", wall.scale)

	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	COLOR = vec4(UV.x, UV.y, 0.2, 1.0);
}
"""
	if wall:
		var mat := ShaderMaterial.new()
		mat.shader = shader
		wall.material = mat
		wall.modulate = Color.WHITE
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://tools/uv_wall.png")
	print("WALL_UV_SCAN")
	for x in range(80, 1200, 80):
		print("WALLUV ", x, " ", image.get_pixel(x, 240))

	print("UV_TILE_DEBUG_PASS")
	quit(0)
