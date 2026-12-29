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
	var map: Control = main.get_node_or_null("HUD/Map")
	if map == null:
		_fail("Station map is missing")
		return
	if map.size.x > 270.0 or map.size.y > 130.0:
		_fail("Map is large enough to cover the fight. size=%s" % map.size)
		return
	var hide := InputEventAction.new()
	hide.action = "toggle_map"
	hide.pressed = true
	map._unhandled_input(hide)
	if map.visible or map.shown:
		_fail("M did not hide the map")
		return
	map._unhandled_input(hide)
	if not map.visible or not map.shown:
		_fail("M did not show the map again")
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
