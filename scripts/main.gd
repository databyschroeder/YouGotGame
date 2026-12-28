extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var targets: Node2D = $Targets
@onready var hint_label: Label = $HUD/Hint
@onready var status_label: Label = $HUD/Status

var remaining := 0


func _ready() -> void:
	remaining = targets.get_child_count()
	for target in targets.get_children():
		if target.has_signal("destroyed"):
			target.destroyed.connect(_on_target_destroyed)
	_refresh_status()
	hint_label.text = "A/D or arrows: move    Space: jump    Mouse: aim    Left click: shoot    R: restart"


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_R:
		get_tree().reload_current_scene()


func _on_target_destroyed() -> void:
	remaining = max(remaining - 1, 0)
	_refresh_status()


func _refresh_status() -> void:
	if remaining <= 0:
		status_label.text = "Room clear. Press R to play again."
	else:
		status_label.text = "Targets left: %d" % remaining
