extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	var guide: Node2D = main.get_node_or_null("GuideLine")
	if guide:
		guide.toggle()
	for i in 16:
		await process_frame
		await physics_frame
	await RenderingServer.frame_post_draw
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://tools/guide_path.png")
	print("GUIDE_CAPTURE_PASS")
	quit(0)
