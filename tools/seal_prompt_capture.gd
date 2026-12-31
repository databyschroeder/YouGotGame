extends SceneTree

# Photographs the prompt shown beside a sealed door. Pass -- out=DIR.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var dir := "res://tools"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="):
			dir = arg.substr(4)
	root.get_node("Controls").scripted = true
	change_scene_to_file("res://scenes/main.tscn")
	for i in 12:
		await process_frame
	var main := current_scene
	var player: CharacterBody2D = main.get_node("Player")
	player.charges = 1
	player.global_position = Vector2(1602, 860)
	player.velocity = Vector2.ZERO
	for i in 16:
		await physics_frame
	main.arrival_timer = 0.0
	main._prompt_actions()
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/seal_prompt.png" % dir)
	quit(0)
