extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	for i in 8:
		await physics_frame

	for enemy in main.get_node("Enemies").get_children():
		enemy.queue_free()

	var needed := [
		"Pickups/TreeAmmo",
		"Pickups/DeckAmmo",
		"Pickups/RoofAmmo",
		"Pickups/LoftAmmo",
		"TreeMedkit",
		"RoofMedkit",
	]
	for path in needed:
		if main.get_node_or_null(path) == null:
			_fail("Hidden cache is missing: %s" % path)
			return

	var player: CharacterBody2D = main.get_node("Player")
	var spots := [
		[Vector2(10640, 940), "tree cache"],
		[Vector2(16380, 940), "road deck"],
		[Vector2(21920, 840), "street roof"],
		[Vector2(28780, 940), "extract loft"],
	]
	for spot in spots:
		player.global_position = spot[0]
		player.velocity = Vector2.ZERO
		for i in 16:
			await physics_frame
		if not player.is_on_floor() or player.global_position.y > spot[0].y + 40.0:
			_fail("%s did not hold the player. pos=%s" % [spot[1], player.global_position])
			return

	var map: Control = main.get_node("HUD/Map")
	player.global_position = Vector2(10640, 940)
	for i in 8:
		await process_frame
	if map.visited.get("Hide", false) != true:
		_fail("Map did not fill the tree cache room")
		return

	print("CACHE_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error("CACHE_TEST_FAIL: " + message)
	quit(1)
