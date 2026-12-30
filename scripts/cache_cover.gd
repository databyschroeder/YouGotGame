extends Node2D

# Hides a cache until the hero gets close. Brush, a tarp, or a loose wall panel.

const REVEAL := 70.0

var room_id := ""
var area := Rect2()
var kind := "brush"
var found := false


func _ready() -> void:
	add_to_group("cache_cover")
	z_index = 4
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(room_id)
	match kind:
		"brush":
			var mid := Vector2(area.get_center().x, area.end.y)
			for i in 420:
				var a := rng.randf_range(PI, TAU)
				var d := sqrt(rng.randf())
				var dir := Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.6), -pow(absf(sin(a)), 0.6))
				var c := mid + dir * Vector2(area.size.x * 0.5 + 10.0, area.size.y + 10.0) * d
				c.y = minf(c.y, area.end.y - 4.0)
				var light := clampf(float(i) / 420.0 * 0.7 + (1.0 - (c.y - area.position.y) / area.size.y) * 0.3 + rng.randf_range(-0.15, 0.15), 0.0, 1.0)
				var size := lerpf(34.0, 11.0, float(i) / 420.0) * rng.randf_range(0.8, 1.2)
				_blob(c, size, Color(0.07, 0.11, 0.06).lerp(Color(0.30, 0.38, 0.18), light), rng)
		"tarp":
			var r := area
			_poly([r.position + Vector2(-6, -4), Vector2(r.end.x + 6, r.position.y - 4), r.end + Vector2(10, 6), Vector2(r.position.x - 10, r.end.y + 6)], Color(0.27, 0.30, 0.22))
			var x := r.position.x + 20.0
			while x < r.end.x:
				_poly([Vector2(x, r.position.y), Vector2(x + 14, r.position.y), Vector2(x + 26, r.end.y), Vector2(x + 4, r.end.y)], Color(0.20, 0.22, 0.16))
				x += 58.0
			_rect(Rect2(r.position.x, r.position.y + r.size.y * 0.55, r.size.x, 5), Color(0.55, 0.47, 0.32))
		"rock":
			_rect(area, Color(0.17, 0.17, 0.16))
			for i in int(area.size.x * area.size.y / 900.0):
				var c := area.position + Vector2(rng.randf() * area.size.x, rng.randf() * area.size.y)
				c = c.clamp(area.position + Vector2(30, 24), area.end - Vector2(30, 24))
				var g := rng.randf_range(0.15, 0.27)
				_blob(c, rng.randf_range(16, 28), Color(g, g, g * 0.95), rng)
			var k := Vector2(area.end.x - 70, area.position.y + 40)
			for i in 4:
				var n := k + Vector2(rng.randf_range(-22, 10), 26)
				_poly([k, k + Vector2(4, 0), n + Vector2(4, 0), n], Color(0.06, 0.06, 0.06))
				k = n
		"steel":
			_rect(area, Color(0.24, 0.26, 0.29))
			var sx := area.position.x
			while sx < area.end.x:
				_rect(Rect2(sx, area.position.y, 3, area.size.y), Color(0.17, 0.18, 0.2))
				sx += 100.0
			for i in 5:
				_rect(Rect2(area.position.x + 30, area.position.y + 50 + i * 12, 50, 5), Color(0.12, 0.13, 0.14))
		_:
			_rect(area, Color(0.50, 0.48, 0.46))
			_rect(Rect2(area.position.x, area.end.y - 80, area.size.x, 80), Color(0.30, 0.31, 0.33))
			# A faint seam is the only hint.
			_rect(Rect2(area.position.x + 60, area.position.y + 30, 3, area.size.y - 30), Color(0.36, 0.35, 0.34))
			_rect(Rect2(area.position.x + 60, area.position.y + 30, 90, 3), Color(0.36, 0.35, 0.34))
			_rect(Rect2(area.position.x + 148, area.position.y + 30, 3, area.size.y - 30), Color(0.36, 0.35, 0.34))


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var near := area.grow(REVEAL if kind != "tarp" or room_id == "Tower" else 0.0).has_point(player.global_position)
	if area.has_point(player.global_position):
		found = true
	var target := 0.12 if near else (0.45 if found else 1.0)
	modulate.a = move_toward(modulate.a, target, delta * 3.0)


func _rect(r: Rect2, color: Color) -> void:
	_poly([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)], color)


func _blob(c: Vector2, r: float, color: Color, rng: RandomNumberGenerator) -> void:
	var points := []
	var turn := rng.randf() * TAU
	for i in 7:
		var v := Vector2.from_angle(TAU * i / 7.0) * r * rng.randf_range(0.75, 1.15)
		points.append(c + (v * Vector2(1.3, 0.8)).rotated(turn))
	_poly(points, color)


func _poly(points: Array, color: Color) -> void:
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array(points)
	poly.color = color
	add_child(poly)
