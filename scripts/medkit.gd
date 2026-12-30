extends Area2D

const Note := preload("res://scripts/pickup_note.gd")

@export var amount := 4

var _told_at := -10000


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	set_physics_process(false)
	var label: Label = $Label
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("outline_size", 4)


func _on_body_entered(body: Node) -> void:
	if not body.has_method("heal") or _try_heal(body):
		return
	# Keep watching, so a hit taken while standing here still uses the medkit.
	set_physics_process(true)
	if Time.get_ticks_msec() - _told_at > 2500:
		_told_at = Time.get_ticks_msec()
		Note.show_at(self, "Health full. Saved for later.", Color(0.7, 0.95, 0.72))


func _physics_process(_delta: float) -> void:
	var bodies := get_overlapping_bodies()
	if bodies.is_empty():
		set_physics_process(false)
		return
	for body in bodies:
		if body.has_method("heal") and _try_heal(body):
			return


func _try_heal(body: Node) -> bool:
	if is_queued_for_deletion():
		return true
	if not body.heal(amount):
		return false
	Note.show_at(self, "Health restored", Color(0.7, 0.95, 0.72))
	Sfx.play("medkit")
	queue_free()
	return true
