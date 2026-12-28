extends StaticBody2D

signal opened

@onready var visual: Polygon2D = $Visual
@onready var label: Label = $Label

var hits_left := 6
var opened_already := false


func take_weapon_hit(_damage: int, weapon_id: String = "", _from_dir: Vector2 = Vector2.ZERO) -> void:
	if opened_already:
		return
	if weapon_id != "scatter":
		label.text = "Reinforced. Needs Scatter Gun."
		visual.color = Color(0.55, 0.22, 0.18)
		return
	hits_left -= 1
	visual.color = Color(0.95, 0.55, 0.20)
	label.text = "Scatter hit  %d" % hits_left
	if hits_left <= 0:
		opened_already = true
		opened.emit()
		queue_free()
