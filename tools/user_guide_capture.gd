extends SceneTree

# Captures every page of the How to play guide. Pass -- out=DIR.


func _initialize() -> void:
	call_deferred("_run")


func _shot(dir: String, shot_name: String) -> void:
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, shot_name])


func _run() -> void:
	var dir := "res://tools"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="):
			dir = arg.substr(4)
	var controls := root.get_node("Controls")
	controls.scripted = true
	controls.using_controller = true
	change_scene_to_file("res://scenes/title.tscn")
	await _shot(dir, "guide_title")
	current_scene._show_guide()
	var guide = current_scene.guide
	for i in guide.topics.size():
		guide.show_page(i)
		await _shot(dir, "guide_%d" % i)
	guide.device = 0
	guide.show_page(1)
	await _shot(dir, "guide_keys")
	guide.device = 2
	guide.show_page(1)
	await _shot(dir, "guide_touch")
	quit(0)
