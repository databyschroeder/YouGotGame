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

	_hold_key(KEY_D, true)
	for i in 20:
		await physics_frame
	_hold_key(KEY_D, false)

	if player.global_position.x <= start_x + 20.0:
		_fail("Player did not move right")
		return

	_hold_key(KEY_SPACE, true)
	await physics_frame
	_hold_key(KEY_SPACE, false)
	for i in 8:
		await physics_frame

	if player.global_position.y >= start_y - 8.0:
		_fail("Player did not jump")
		return

	var target: Node = main.get_node("Targets/TargetA")
	var bullet_scene: PackedScene = load("res://scenes/bullet.tscn")
	var bullet := bullet_scene.instantiate()
	bullet.global_position = target.global_position + Vector2(-40, 0)
	bullet.direction = Vector2.RIGHT
	main.add_child(bullet)
	for i in 20:
		await physics_frame

	if is_instance_valid(target) and target.hits_left >= 2:
		_fail("Bullet did not hit the first target")
		return
	if not is_instance_valid(target):
		_fail("One bullet should damage the target, not destroy it")
		return

	print("SMOKE_TEST_PASS")
	quit(0)


func _hold_key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)


func _fail(message: String) -> void:
	push_error("SMOKE_TEST_FAIL: " + message)
	quit(1)
