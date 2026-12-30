extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/title.tscn")
	if packed == null:
		_fail("Title scene is missing")
		return
	var title := packed.instantiate()
	root.add_child(title)
	current_scene = title
	await process_frame
	await process_frame

	var new_button: Button = title.get_node_or_null("Panel/New")
	var continue_button: Button = title.get_node_or_null("Panel/Continue")
	if new_button == null or continue_button == null:
		_fail("Title is missing New rescue or Continue")
		return
	if new_button.text != "New rescue":
		_fail("New rescue button text is wrong")
		return

	print("TITLE_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	push_error("TITLE_TEST_FAIL: " + message)
	quit(1)
