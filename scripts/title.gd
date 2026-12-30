extends Control

@onready var continue_button: Button = $Panel/Continue
@onready var new_button: Button = $Panel/New
@onready var hint: Label = $Panel/Hint


func _ready() -> void:
	continue_button.visible = SaveGame.has_save()
	continue_button.disabled = not SaveGame.has_save()
	if SaveGame.has_save():
		continue_button.grab_focus()
		hint.text = "Continue the rescue, or start a new one."
	else:
		new_button.grab_focus()
		hint.text = "Start the rescue."
	continue_button.pressed.connect(_continue_rescue)
	new_button.pressed.connect(_new_rescue)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		if SaveGame.has_save() and continue_button.has_focus():
			_continue_rescue()
		else:
			_new_rescue()
		get_viewport().set_input_as_handled()


func _continue_rescue() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _new_rescue() -> void:
	SaveGame.clear_save()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
