extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var controls := root.get_node_or_null("Controls")
	if controls == null:
		push_error("TOUCH_CAPTURE_FAIL: Controls autoload is missing")
		quit(1)
		return
	controls.using_touch = true
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	for i in 16:
		await process_frame
		await physics_frame
	await RenderingServer.frame_post_draw
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://tools/touch_controls.png")
	print("TOUCH_CAPTURE_PASS")
	quit(0)
