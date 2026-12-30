extends Node2D

# A ring the grapple can catch. The ring pulls the hero to `via`.
# With a landing, the hero then steps onto `land`. Without one, the hero hangs at `via`.

var via := Vector2.ZERO
var land := Vector2.ZERO
var hangs := false
var reach := 600.0
var mount := Vector2.ZERO
var lit := false
var owned := false
var enabled := true
var _time := 0.0


func _ready() -> void:
	add_to_group("grapple_anchor")
	z_index = 5
	_time = position.x * 0.01


func _process(delta: float) -> void:
	_time += delta
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and absf(player.global_position.x - global_position.x) < 1100.0:
		owned = player.has_grapple
		queue_redraw()


func _draw() -> void:
	if mount != Vector2.ZERO:
		draw_line(Vector2.ZERO, mount - global_position, Color(0.12, 0.13, 0.14), 7.0)
		draw_line(Vector2.ZERO, mount - global_position, Color(0.45, 0.47, 0.5), 3.0)
	var tone := Color(0.85, 0.62, 0.25)
	if not enabled:
		tone = Color(0.45, 0.3, 0.28)
	elif lit:
		tone = Color(0.45, 1.0, 0.75)
	elif owned:
		tone = Color(1.0, 0.82, 0.35)
	if lit:
		var pulse := 22.0 + sin(_time * 8.0) * 3.0
		draw_circle(Vector2.ZERO, pulse, Color(0.45, 1.0, 0.75, 0.22))
		draw_arc(Vector2.ZERO, pulse, 0, TAU, 28, tone, 2.5, true)
	draw_arc(Vector2.ZERO, 12.0, 0, TAU, 24, Color(0.05, 0.05, 0.05), 9.0, true)
	draw_arc(Vector2.ZERO, 12.0, 0, TAU, 24, tone, 5.0, true)
	if hangs:
		draw_circle(Vector2.ZERO, 4.0, tone)
	if lit:
		var font := ThemeDB.fallback_font
		var hint: String = Controls.grapple_hint()
		var w := font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		var at := Vector2(-w * 0.5, -30)
		draw_string_outline(font, at, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Color(0, 0, 0, 0.9))
		draw_string(font, at, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, tone)
