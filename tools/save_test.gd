extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var save := root.get_node_or_null("SaveGame")
	if save == null:
		_fail("SaveGame autoload is missing")
		return
	save.clear_save()

	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	await physics_frame

	var player: CharacterBody2D = main.get_node("Player")
	player.global_position = Vector2(1720, 1040)
	player.unlock_weapon("smg")
	player.health = 14
	var smg := main.get_node_or_null("Pickups/SMG")
	if smg:
		smg.queue_free()
	var mouth := main.get_node_or_null("Enemies/MouthA")
	if mouth:
		mouth.queue_free()
	await process_frame
	main.save_rescue(true)
	if not save.has_save():
		_fail("Rescue was not written")
		return

	main.queue_free()
	await process_frame
	await process_frame

	var again := packed.instantiate()
	root.add_child(again)
	current_scene = again
	await process_frame
	await physics_frame
	again.load_rescue()
	await process_frame
	await process_frame

	var continued: CharacterBody2D = again.get_node("Player")
	if absf(continued.global_position.x - 1720.0) > 4.0 or continued.global_position.y > 1100.0:
		_fail("Continue did not restore the saved place")
		return
	if continued.health != 14:
		_fail("Continue did not restore health")
		return
	if not continued.unlocked.get("smg", false):
		_fail("Continue did not restore the SMG")
		return
	if again.get_node_or_null("Pickups/SMG") != null:
		_fail("Continue put the SMG back")
		return
	if again.get_node_or_null("Enemies/MouthA") != null:
		_fail("Continue put a downed soldier back")
		return

	save.clear_save()
	print("SAVE_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	print("SAVE_TEST_FAIL ", message)
	quit(1)
