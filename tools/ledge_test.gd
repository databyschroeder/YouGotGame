extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	await process_frame
	await physics_frame
	await physics_frame

	var player: CharacterBody2D = main.get_node("Player")
	player.collision_mask = 1
	player.global_position = Vector2(396, 1196)
	player.velocity = Vector2(40, 60)

	var grabbed := false
	for i in 30:
		await physics_frame
		if player.hanging:
			grabbed = true
			break
	if not grabbed:
		_fail("Player did not grab the ledge. pos=%s" % player.global_position)
		return

	Input.action_press("jump")
	await physics_frame
	Input.action_release("jump")

	for i in 24:
		await physics_frame
		if player.global_position.y <= 1160.0 and not player.hanging:
			print("LEDGE_TEST_PASS")
			quit(0)
			return

	_fail("Grabbed the ledge but did not climb up. pos=%s hanging=%s" % [player.global_position, player.hanging])


func _fail(message: String) -> void:
	push_error("LEDGE_TEST_FAIL: " + message)
	quit(1)
