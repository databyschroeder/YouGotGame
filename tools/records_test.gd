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

	if main.get_node_or_null("WalkGate") == null:
		_fail("Walk-out gate is missing")
		return
	if main.get_node_or_null("Pickups/Release") == null:
		_fail("Armory release is missing")
		return
	if main.get_node_or_null("ArmoryMedkit") == null:
		_fail("Armory medkit is missing")
		return
	if main.get_node_or_null("Pickups/ArmoryAmmo") == null:
		_fail("Armory ammo is missing")
		return
	if main.get_node_or_null("TunnelSeal") == null:
		_fail("Tunnel cache seal is missing")
		return
	if main.get_node_or_null("TunnelMedkit") == null:
		_fail("Tunnel cache medkit is missing")
		return

	var player: CharacterBody2D = main.get_node("Player")
	player.global_position = Vector2(8600, 940)
	player.velocity = Vector2.ZERO
	for i in 16:
		await physics_frame
	if player.global_position.y > 1000.0:
		_fail("Armory floor did not hold the player. pos=%s" % player.global_position)
		return

	player.global_position = Vector2(7000, 600)
	player.velocity = Vector2.ZERO
	for i in 20:
		await physics_frame
	if player.global_position.y > 660.0:
		_fail("Return passage did not hold the player. pos=%s" % player.global_position)
		return

	player.global_position = Vector2(8680, 944)
	player.velocity = Vector2.ZERO
	for i in 20:
		await physics_frame
	if main.release_taken != true:
		_fail("Walking onto the armory release did not take it. pos=%s" % player.global_position)
		return
	if main.get_node_or_null("WalkGate") != null:
		_fail("Walk-out gate stayed shut after the release")
		return

	player.unlock_weapon("scatter")
	var seal: Node = main.get_node("TunnelSeal")
	for i in 4:
		if is_instance_valid(seal):
			seal.take_weapon_hit(1, "scatter", Vector2.RIGHT)
	await process_frame
	if is_instance_valid(seal):
		_fail("Scatter Gun did not open the tunnel cache")
		return

	print("RECORDS_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error("RECORDS_TEST_FAIL: " + message)
	quit(1)
