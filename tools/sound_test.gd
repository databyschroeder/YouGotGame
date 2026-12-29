extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var sfx := root.get_node_or_null("Sfx")
	if sfx == null:
		_fail("Sfx autoload is missing")
		return
	var needed := [
		"shot_pistol", "shot_smg", "shot_scatter", "shot_enemy",
		"hit", "hurt", "down", "door_hit", "door_open",
		"rock_hit", "rock_break", "gate_open", "pickup", "medkit",
		"cave", "station", "woods", "city",
	]
	for sound_name in needed:
		if sfx.streams.get(sound_name) == null:
			_fail("Missing sound " + sound_name)
			return

	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	await physics_frame

	if sfx.ambient_name != "cave" or not sfx.ambient.playing:
		_fail("Cave ambient did not start")
		return

	var player: CharacterBody2D = main.get_node("Player")
	player._try_shoot()
	if sfx.last_played != "shot_pistol":
		_fail("Pistol shot did not play")
		return

	var enemy: Node = main.get_node("Enemies").get_child(0)
	enemy.take_weapon_hit(1, "pistol", Vector2.RIGHT)
	if sfx.last_played != "hit" and sfx.last_played != "down":
		_fail("Enemy hit did not play")
		return

	player.take_weapon_hit(1, "rifle", Vector2.LEFT)
	if sfx.last_played != "hurt":
		_fail("Player hit did not play")
		return

	var door: Node = main.get_node("Door")
	door.take_weapon_hit(1, "scatter", Vector2.RIGHT)
	if sfx.last_played != "door_hit":
		_fail("Blast door hit did not play")
		return

	player.global_position = Vector2(4500, 1240)
	for i in 8:
		await process_frame
		await physics_frame
	if sfx.ambient_name != "station":
		_fail("Station hum did not start")
		return

	player.global_position = Vector2(11000, 1240)
	for i in 8:
		await process_frame
		await physics_frame
	if sfx.ambient_name != "woods":
		_fail("Woods ambient did not start")
		return

	player.global_position = Vector2(21200, 1240)
	for i in 8:
		await process_frame
		await physics_frame
	if sfx.ambient_name != "city":
		_fail("City ambient did not start")
		return

	print("SOUND_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	print("SOUND_TEST_FAIL ", message)
	quit(1)
