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
	image.save_png("res://tools/uv_join.png")
	print("JOIN_SCAN")
	for x in range(200, 1100, 40):
		var p := image.get_pixel(x, 300)
		print("PX ", x, " ", p)

	var geometry: Node2D = main.get_node("Level/Geometry")
	var city: Sprite2D = null
	for child in geometry.get_children():
		if child is Sprite2D and absf(child.position.x - 19990.0) < 1.0:
			city = child
			break
	if city == null:
		print("NO_CITY")
		quit(1)
		return

	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform float uv_span = 1.0;
void fragment() {
	float span = max(uv_span, 0.0001);
	float u = UV.x / span;
	COLOR = vec4(u, UV.x, UV.y, 1.0);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("uv_span", 1.0)
	city.material = mat
	city.modulate = Color.WHITE
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var uv_image := root.get_viewport().get_texture().get_image()
	uv_image.save_png("res://tools/uv_city.png")
	print("UV_SCAN")
	for x in range(200, 1100, 40):
		var p := uv_image.get_pixel(x, 300)
		print("UV ", x, " ", p)

	print("UV_DEBUG_PASS")
	quit(0)
