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

	var geometry: Node2D = main.get_node("Level/Geometry")
	print("CHILD_COUNT ", geometry.get_child_count())
	for child in geometry.get_children():
		if child is Sprite2D:
			var sprite := child as Sprite2D
			var tex_path := ""
			if sprite.texture:
				tex_path = sprite.texture.resource_path
			var world_x := sprite.position.x
			if world_x < 17500.0 or world_x > 23000.0:
				continue
			var fade_l := -1.0
			var fade_r := -1.0
			var span := -1.0
			if sprite.material is ShaderMaterial:
				var mat := sprite.material as ShaderMaterial
				fade_l = float(mat.get_shader_parameter("fade_left"))
				fade_r = float(mat.get_shader_parameter("fade_right"))
				span = float(mat.get_shader_parameter("uv_span"))
			print("SPRITE x=%.1f y=%.1f scale=%s region=%s rect=%s tex=%s path=%s z=%d mod=%s fade=%.3f/%.3f span=%.4f vis=%s" % [
				sprite.position.x,
				sprite.position.y,
				str(sprite.scale),
				str(sprite.region_enabled),
				str(sprite.region_rect),
				str(sprite.texture.get_size()) if sprite.texture else "none",
				tex_path,
				sprite.z_index,
				str(sprite.modulate),
				fade_l,
				fade_r,
				span,
				str(sprite.visible),
			])
		elif child is Polygon2D:
			var poly := child as Polygon2D
			if poly.polygon.size() > 0 and poly.polygon[0].x > 17000.0 and poly.polygon[0].x < 23000.0:
				print("POLY x=%.1f z=%d color=%s" % [poly.polygon[0].x, poly.z_index, str(poly.color)])

	print("SPRITE_DUMP_PASS")
	quit(0)
