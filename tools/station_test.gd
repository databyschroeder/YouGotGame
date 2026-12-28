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

	if main.get_node_or_null("StoresMedkit") == null:
		_fail("Stores medkit is missing")
		return
	if main.get_node_or_null("Pickups/ScatterAmmo") == null:
		_fail("Stores scatter ammo is missing")
		return
	if main.get_node_or_null("HUD/Map") == null:
		_fail("Station map is missing")
		return

	var crew: Node2D = main.get_node("Crew/CrewA")
	if crew.global_position.x < 6000.0:
		_fail("Crew is not held deeper in the station. x=%s" % crew.global_position.x)
		return
	var exit_zone: Node2D = main.get_node("ExitZone")
	if exit_zone.global_position.x < 9600.0:
		_fail("Exit is not past the walk-out gate. x=%s" % exit_zone.global_position.x)
		return

	var player: CharacterBody2D = main.get_node("Player")
	player.unlock_weapon("scatter")
	var door: Node = main.get_node("Door")
	for i in 6:
		if is_instance_valid(door):
			door.take_weapon_hit(1, "scatter", Vector2.RIGHT)
	await process_frame
	if is_instance_valid(door) or main.door_open != true:
		_fail("Blast door did not open into the station")
		return

	player.global_position = Vector2(5000, 720)
	player.velocity = Vector2.ZERO
	for i in 20:
		await physics_frame
	if player.global_position.y > 780.0:
		_fail("Service passage did not hold the player. pos=%s" % player.global_position)
		return

	player.global_position = Vector2(5300, 940)
	player.velocity = Vector2.ZERO
	for i in 16:
		await physics_frame
	if player.global_position.y > 1000.0:
		_fail("Stores floor did not hold the player. pos=%s" % player.global_position)
		return

	player.global_position = Vector2(6100, 1240)
	player.velocity = Vector2.ZERO
	for i in 12:
		await physics_frame
	if main.crew_found != true:
		_fail("Reaching the holding room did not find the crew")
		return

	print("STATION_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error("STATION_TEST_FAIL: " + message)
	quit(1)
