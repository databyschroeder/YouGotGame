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

	var player: CharacterBody2D = main.get_node("Player")
	var soldier: CharacterBody2D = main.get_node("Enemies").get_child(0)
	for enemy in main.get_node("Enemies").get_children():
		if enemy != soldier:
			enemy.queue_free()

	soldier.global_position = Vector2(1080, 1240)
	soldier.facing = 1.0
	soldier.origin_x = 1080.0
	soldier.patrol_distance = 0.0
	soldier.speed = 0.0
	player.global_position = Vector2(1030, 1240)
	player.velocity = Vector2.ZERO
	for i in 12:
		await physics_frame
		soldier.global_position = Vector2(1080, 1240)
		soldier.facing = 1.0
		soldier.velocity = Vector2.ZERO
		player.global_position = Vector2(1030, 1240)
		player.velocity = Vector2.ZERO

	if soldier._can_see(player):
		_fail("Soldier saw the hero from behind")
		return
	if not soldier.can_knock_out(player):
		_fail("Could not knock out a soldier from behind. player=%s soldier=%s facing=%s" % [player.global_position, soldier.global_position, soldier.facing])
		return

	var press := InputEventAction.new()
	press.action = "takedown"
	press.pressed = true
	Input.parse_input_event(press)
	await physics_frame
	await physics_frame
	if is_instance_valid(soldier) and not soldier.is_queued_for_deletion():
		_fail("F did not knock the soldier out from behind")
		return

	print("STEALTH_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error("STEALTH_TEST_FAIL: " + message)
	quit(1)
