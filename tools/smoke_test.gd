extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	if packed == null:
		_fail("Could not load main scene")
		return

	var main := packed.instantiate()
	root.add_child(main)
	await process_frame
	await physics_frame
	await physics_frame

	var player: CharacterBody2D = main.get_node("Player")
	var start_x := player.global_position.x
	var start_y := player.global_position.y

	Input.action_press("move_right")
	for i in 20:
		await physics_frame
	Input.action_release("move_right")

	if player.global_position.x <= start_x + 20.0:
		_fail("Player did not move right")
		return

	Input.action_press("jump")
	await physics_frame
	Input.action_release("jump")
	var peak_y := player.global_position.y
	for i in 24:
		await physics_frame
		peak_y = min(peak_y, player.global_position.y)

	if peak_y >= start_y - 120.0:
		_fail("Jump is too short to reach the weapon platforms")
		return

	for i in 40:
		await physics_frame
		if player.is_on_floor():
			break

	var dash_x := player.global_position.x
	Input.action_press("move_right")
	Input.action_press("dash")
	await physics_frame
	await physics_frame
	Input.action_release("dash")
	for i in 8:
		await physics_frame
	Input.action_release("move_right")

	if player.global_position.x <= dash_x + 12.0:
		_fail("Player did not dash")
		return

	if main.get_node("Pickups/SMG") == null or main.get_node("Pickups/Scatter") == null:
		_fail("Weapon pickups are missing")
		return

	if main.get_node("Enemies").get_child_count() < 4:
		_fail("Iron Guard enemies are missing")
		return

	if main.get_node("Door") == null:
		_fail("Reinforced gate is missing")
		return

	player.unlock_weapon("scatter")
	var door: Node = main.get_node("Door")
	door.take_weapon_hit(1, "pistol", Vector2.RIGHT)
	if not is_instance_valid(door):
		_fail("Pistol should not break the gate")
		return
	for i in 6:
		if is_instance_valid(door):
			door.take_weapon_hit(1, "scatter", Vector2.RIGHT)
	await process_frame
	if is_instance_valid(door):
		_fail("Scatter Gun did not break the gate")
		return

	print("SMOKE_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error("SMOKE_TEST_FAIL: " + message)
	quit(1)
