extends Area2D

const Note := preload("res://scripts/pickup_note.gd")

@export var weapon_id := "smg"
@export var amount := 40


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var tone := _tone()
	$Box.color = tone.darkened(0.15)
	var label: Label = $Label
	label.text = "SCATTER AMMO" if weapon_id == "scatter" else "SMG AMMO"
	label.offset_left = -60.0
	label.offset_right = 60.0
	label.add_theme_color_override("font_color", tone.lightened(0.3))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("outline_size", 4)


func _tone() -> Color:
	return Color(1.0, 0.6, 0.3) if weapon_id == "scatter" else Color(0.45, 0.85, 1.0)


func _on_body_entered(body: Node) -> void:
	if is_queued_for_deletion() or not body.has_method("add_ammo") or not body.add_ammo(weapon_id, amount):
		return
	var gun: String = WeaponDB.get_weapon(weapon_id)["name"]
	var line := "+%d %s ammo" % [amount, gun]
	if not body.unlocked.get(weapon_id, false):
		line += ", saved for later"
	Note.show_at(self, line, _tone().lightened(0.3))
	Sfx.play("pickup")
	queue_free()
