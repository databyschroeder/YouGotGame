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

	var image := root.get_viewport().get_texture().get_image()
	print("FLOOR_SCAN")
	for x in range(200, 1100, 40):
		print("FL ", x, " y620 ", image.get_pixel(x, 620), " y500 ", image.get_pixel(x, 500))

	var geometry: Node2D = main.get_node("Level/Geometry")
	var plate: Sprite2D = null
	for child in geometry.get_children():
		if child is Sprite2D and absf(child.position.x - 19740.0) < 1.0 and absf(child.position.y - 1268.0) < 1.0:
			plate = child
			break
	print("PLATE ", plate)
	if plate and plate.material is ShaderMaterial:
		var mat := plate.material as ShaderMaterial
		print("PLATE fade ", mat.get_shader_parameter("fade_left"), " span ", mat.get_shader_parameter("uv_span"), " region ", plate.region_rect, " scale ", plate.scale)

	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	COLOR = vec4(UV.x / 43.433, UV.x, UV.y, 1.0);
}
"""
	if plate:
		var mat := ShaderMaterial.new()
		mat.shader = shader
		plate.material = mat
		plate.modulate = Color.WHITE
		plate.z_index = 20
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var uv_image := root.get_viewport().get_texture().get_image()
	uv_image.save_png("res://tools/uv_floor.png")
	print("FLOOR_UV")
	for x in range(200, 1100, 40):
		print("FLUV ", x, " ", uv_image.get_pixel(x, 640))

	print("UV_FLOOR_DEBUG_PASS")
	quit(0)
