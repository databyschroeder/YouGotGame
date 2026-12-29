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
	var enemies: Node = main.get_node("Enemies")
	for enemy in enemies.get_children():
		enemy.set_physics_process(false)

	var watcher: CharacterBody2D = enemies.get_node("MouthA")
	# Stay left of the waterfall arch so the post is not the thing blocking sight.
	watcher.global_position = Vector2(860, 1245)
	watcher.facing = -1.0

	# Standing behind the tall cave-mouth rock, the soldier should not see him.
	player.global_position = Vector2(390, 1240)
	player.velocity = Vector2.ZERO
	await physics_frame
	await physics_frame
	if watcher._can_see(player):
		_fail("Tall rock did not hide the standing player")
		return

	# Low cover hides a crouch, and a stand can still be seen over it.
	watcher.global_position = Vector2(996, 1245)
	watcher.facing = -1.0
	player.global_position = Vector2(860, 1240)
	Input.action_press("crouch")
	await physics_frame
	await physics_frame
	await physics_frame
	if not player.crouching:
		_fail("Crouch input did not lower the player")
		return
	if watcher._can_see(player):
		_fail("Crouched player was seen over the low rock")
		return

	Input.action_release("crouch")
	await physics_frame
	await physics_frame
	await physics_frame
	if not watcher._can_see(player):
		_fail("Standing player should be seen over the low rock")
		return

	print("COVER_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error("COVER_TEST_FAIL: " + message)
	quit(1)
