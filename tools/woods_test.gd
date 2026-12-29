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

	if main.get_node_or_null("RoadGate") == null:
		_fail("Road gate is missing")
		return
	if main.get_node_or_null("LobbyGate") == null:
		_fail("Lobby gate is missing")
		return
	if main.get_node_or_null("Pickups/Key") == null:
		_fail("Cabin key is missing")
		return
	if main.get_node_or_null("Pickups/Pass") == null:
		_fail("Building key is missing")
		return
	if main.get_node_or_null("WoodsMedkit") == null:
		_fail("Woods medkit is missing")
		return
	if main.get_node_or_null("CityMedkit") == null:
		_fail("City medkit is missing")
		return
	if main.get_node_or_null("OfficeMedkit") == null:
		_fail("Office medkit is missing")
		return

	var exit_zone: Node2D = main.get_node("ExitZone")
	if exit_zone.global_position.x < 28000.0:
		_fail("Exit is not past the building. x=%s" % exit_zone.global_position.x)
		return

	var player: CharacterBody2D = main.get_node("Player")
	for spot in [Vector2(11000, 1240), Vector2(13200, 1240), Vector2(16000, 1240), Vector2(19200, 1240), Vector2(21200, 1240), Vector2(23000, 1240), Vector2(25000, 1240), Vector2(28200, 1240)]:
		player.global_position = spot
		player.velocity = Vector2.ZERO
		for i in 16:
			await physics_frame
		if player.global_position.y > 1280.0 or not player.is_on_floor():
			_fail("Floor did not hold the player. pos=%s" % player.global_position)
			return

	player.global_position = Vector2(14980, 940)
	player.velocity = Vector2.ZERO
	for i in 16:
		await physics_frame
	if player.global_position.y > 1000.0:
		_fail("Cabin porch did not hold the player. pos=%s" % player.global_position)
		return

	player.global_position = Vector2(14980, 944)
	player.velocity = Vector2.ZERO
	for i in 20:
		await physics_frame
	if main.key_taken != true:
		_fail("Walking onto the cabin key did not take it. pos=%s" % player.global_position)
		return
	if main.get_node_or_null("RoadGate") != null:
		_fail("Road gate stayed shut after the cabin key")
		return

	player.global_position = Vector2(22940, 940)
	player.velocity = Vector2.ZERO
	for i in 16:
		await physics_frame
	if player.global_position.y > 1000.0:
		_fail("Fire escape did not hold the player. pos=%s" % player.global_position)
		return

	player.global_position = Vector2(22940, 944)
	player.velocity = Vector2.ZERO
	for i in 20:
		await physics_frame
	if main.pass_taken != true:
		_fail("Walking onto the building key did not take it. pos=%s" % player.global_position)
		return
	if main.get_node_or_null("LobbyGate") != null:
		_fail("Lobby gate stayed shut after the building key")
		return

	player.global_position = Vector2(25040, 940)
	player.velocity = Vector2.ZERO
	for i in 16:
		await physics_frame
	if player.global_position.y > 1000.0:
		_fail("Office floor did not hold the player. pos=%s" % player.global_position)
		return

	main.door_open = true
	main.crew_found = true
	main.release_taken = true
	main.key_taken = true
	main.pass_taken = false
	main.won = false
	player.global_position = Vector2(29000, 1210)
	player.velocity = Vector2.ZERO
	for i in 12:
		await physics_frame
	if main.won:
		_fail("Extract ended the rescue before the building key")
		return

	main.pass_taken = true
	main._on_exit_entered(player)
	if main.won != true:
		_fail("Extract did not finish the rescue after the building key")
		return

	print("WOODS_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error("WOODS_TEST_FAIL: " + message)
	quit(1)
