extends SceneTree

# Photographs the title screen. Pass -- out=DIR.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var dir := "res://tools"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="):
			dir = arg.substr(4)
	root.get_node("Controls").scripted = true
	change_scene_to_file("res://scenes/title.tscn")
	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/title_name.png" % dir)
	quit(0)
