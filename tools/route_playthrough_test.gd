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

	var player: CharacterBody2D = main.get_node("Player")
	var floors := [
		Vector2(280, 1240),
		Vector2(1720, 1040),
		Vector2(4160, 1040),
		Vector2(6200, 1240),
		Vector2(8680, 940),
		Vector2(9800, 1240),
		Vector2(11000, 1240),
		Vector2(12220, 960),
		Vector2(13520, 760),
		Vector2(14980, 940),
		Vector2(16380, 940),
		Vector2(18380, 760),
		Vector2(21200, 1240),
		Vector2(21920, 840),
		Vector2(22940, 940),
		Vector2(25040, 940),
		Vector2(27260, 840),
		Vector2(28780, 940),
		Vector2(29000, 1240),
	]
	for spot in floors:
		player.global_position = spot
		player.velocity = Vector2.ZERO
		for i in 14:
			await physics_frame
		if not player.is_on_floor():
			_fail("Route floor did not hold at %s. pos=%s" % [spot, player.global_position])
			return

	player.global_position = Vector2(14980, 944)
	player.velocity = Vector2.ZERO
	for i in 16:
		await physics_frame
	if main.key_taken != true:
		_fail("Cabin key was not taken on the porch")
		return

	player.global_position = Vector2(22940, 944)
	player.velocity = Vector2.ZERO
	for i in 16:
		await physics_frame
	if main.pass_taken != true:
		_fail("Building key was not taken on the fire escape")
		return

	main.door_open = true
	main.crew_found = true
	main.release_taken = true
	main.key_taken = true
	main.pass_taken = true
	player.global_position = Vector2(29000, 1210)
	main._on_exit_entered(player)
	if main.won != true:
		_fail("Extract did not finish the rescue")
		return

	print("ROUTE_PLAYTHROUGH_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error("ROUTE_PLAYTHROUGH_TEST_FAIL: " + message)
	quit(1)
