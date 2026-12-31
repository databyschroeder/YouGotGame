extends Control

# The map fills one room at a time. Rooms sit where they are in the world.
# The corner map shows the stretch around the hero. draw_full() paints the whole route.

const Rooms := preload("res://scripts/rooms.gd")

const SIZE := Vector2(254, 112)
const VIEW_SPAN := 6400.0

var visited := {}
var current := "Cave"
var shown := true
var hero := Vector2(280, 1240)
var page := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visited["Cave"] = true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_map"):
		shown = not shown
		visible = shown
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	hero = player.global_position
	current = _room_at(hero)
	visited[current] = true
	if shown:
		queue_redraw()


func _room_at(pos: Vector2) -> String:
	return Rooms.room_at(pos)["id"]


func found_caches() -> int:
	var count := 0
	for room in Rooms.side_rooms():
		if room.get("cache", false) and visited.get(room["id"], false):
			count += 1
	return count


func total_caches() -> int:
	var count := 0
	for room in Rooms.side_rooms():
		if room.get("cache", false):
			count += 1
	return count


func _key_hint() -> String:
	if Controls.using_controller:
		return "Back"
	if Controls.wants_touch_controls():
		return ""
	return "M"


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color(0.02, 0.03, 0.04, 0.72))
	var font := ThemeDB.fallback_font
	var room := Rooms.find(current)
	draw_string(font, Vector2(8, 16), str(room.get("name", current)), HORIZONTAL_ALIGNMENT_LEFT, 190, 13, Color(0.95, 0.9, 0.7))
	draw_string(font, Vector2(190, 16), _key_hint(), HORIZONTAL_ALIGNMENT_RIGHT, 56, 12, Color(0.7, 0.75, 0.75))
	var left := clampf(hero.x - VIEW_SPAN * 0.5, 0.0, 29440.0 - VIEW_SPAN)
	# Four rows show at a time. The view follows the hero down into the lower levels.
	var first := 0
	if hero.y > 1300.0:
		first = clampi(Rooms.row(room) - 2, 0, 3)
	_draw_rooms(self, Rect2(8, 24, SIZE.x - 16, 66), left, left + VIEW_SPAN, false, first, 4)
	draw_string(font, Vector2(8, 105), "Hidden caches  %d / %d" % [found_caches(), total_caches()], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.95, 0.78, 0.4))


func page_here() -> int:
	return maxi(Rooms.REGIONS.find(Rooms.region_at(hero.x)), 0)


func next_page() -> void:
	page = (page + 1) % Rooms.REGIONS.size()


func draw_full(canvas: CanvasItem, area: Rect2) -> void:
	var font := ThemeDB.fallback_font
	var region: Dictionary = Rooms.REGIONS[page]
	var rows := 7 if page == 0 else 6
	var row_h := minf((area.size.y - 40.0) / rows, 64.0)
	var top := area.position.y + (area.size.y - rows * row_h - 30.0) * 0.5
	var title := "%s    (%d of %d)" % [str(region["name"]).to_upper(), page + 1, Rooms.REGIONS.size()]
	canvas.draw_string(font, Vector2(area.position.x, top + 16), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.8, 0.84, 0.8))
	var grid := Rect2(area.position.x, top + 30, area.size.x, rows * row_h)
	if page == 0:
		var under := Rect2(grid.position.x, grid.position.y + row_h * 4, grid.size.x, row_h * 3)
		canvas.draw_rect(under, Color(0, 0, 0, 0.35))
		canvas.draw_line(under.position, Vector2(under.end.x, under.position.y), Color(0.7, 0.7, 0.65, 0.5), 2.0)
		for h in [Rooms.Depths.ENTRY_X, Rooms.Depths.EXIT_X]:
			var hx: float = grid.position.x + h / region["x1"] * grid.size.x
			if visited.get("Lockup" if h == Rooms.Depths.ENTRY_X else "GateControl", false):
				canvas.draw_line(Vector2(hx, under.position.y - 6), Vector2(hx, under.position.y + 8), Color(0.95, 0.75, 0.3), 5.0)
	_draw_rooms(canvas, grid, region["x0"], region["x1"], true, 0, rows)


func _draw_rooms(canvas: CanvasItem, area: Rect2, x0: float, x1: float, labels: bool, first: int, rows: int) -> void:
	var scale_x := area.size.x / (x1 - x0)
	var row_h := area.size.y / float(rows)
	var font := ThemeDB.fallback_font
	var here_row := 3
	var order: Array = Rooms.FLOOR + [Rooms.find("Trail")] + Rooms.side_rooms().filter(func(r): return r["id"] != "Trail")
	for room in order:
		var id: String = room["id"]
		var span := Rooms.span(room)
		var mid := (span.x + span.y) * 0.5
		if labels and (mid < x0 or mid >= x1):
			continue
		if span.y <= x0 or span.x >= x1:
			continue
		var row := Rooms.row(room) - first
		if row < 0 or row >= rows:
			continue
		var seen: bool = visited.get(id, false)
		var cache: bool = room.get("cache", false)
		if not seen and (cache or not _next_to_seen(room)):
			continue
		var a := clampf(span.x, x0, x1)
		var b := clampf(span.y, x0, x1)
		var rect := Rect2(area.position.x + (a - x0) * scale_x, area.position.y + row * row_h, maxf((b - a) * scale_x, 6.0), row_h).grow(-1.0)
		if not seen:
			canvas.draw_rect(rect, Color(0.6, 0.65, 0.65, 0.28), false, 1.0)
			continue
		var fill: Color = Rooms.region_at(mid)["color"]
		if Rooms.row(room) >= 4:
			fill = Color(0.40, 0.36, 0.50)
		if cache:
			fill = Color(0.62, 0.46, 0.16)
		if id == current:
			fill = fill.lightened(0.3)
			here_row = row
		canvas.draw_rect(rect, fill)
		canvas.draw_rect(rect, fill.lightened(0.35), false, 1.0)
		if labels:
			_draw_label(canvas, font, rect, str(room["name"]))
	if hero.x >= x0 and hero.x < x1:
		var dot := Vector2(area.position.x + (hero.x - x0) * scale_x, area.position.y + (here_row + (0.82 if labels else 0.5)) * row_h)
		var r := 5.0 if labels else 3.5
		canvas.draw_circle(dot, r + 1.5, Color(0, 0, 0, 0.8))
		canvas.draw_circle(dot, r, Color(0.4, 0.85, 1.0))


# Fits a room name inside its box: one line, two lines, or the most telling single word.
func _draw_label(canvas: CanvasItem, font: Font, rect: Rect2, text: String) -> void:
	var room_w := rect.size.x - 4.0
	var ink := Color(1, 1, 1, 0.95)
	var mid := rect.get_center().y
	var fits := func(s: String, size_px: int) -> bool:
		return font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px).x <= room_w
	var big := rect.size.y > 40.0
	for size_px in ([15, 13, 12] if big else [11, 10]):
		if fits.call(text, size_px):
			canvas.draw_string(font, Vector2(rect.position.x, mid + 4), text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size_px, ink)
			return
	var words := text.split(" ")
	var small := 13 if big else 10
	if words.size() == 2 and fits.call(words[0], small) and fits.call(words[1], small) and rect.size.y >= 24.0:
		canvas.draw_string(font, Vector2(rect.position.x, mid - 2), words[0], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, small, ink)
		canvas.draw_string(font, Vector2(rect.position.x, mid + small - 1), words[1], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, small, ink)
		return
	var short := words[words.size() - 1]
	if short in ["Room", "Cache", "Base", "Walk"] and words.size() > 1:
		short = words[0]
	if fits.call(short, small):
		canvas.draw_string(font, Vector2(rect.position.x, mid + 4), short, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, small, ink)


# Unexplored rooms next to a walked room show as faint outlines.
func _next_to_seen(room: Dictionary) -> bool:
	var span := Rooms.span(room)
	for other in Rooms.all_rooms():
		if not visited.get(other["id"], false):
			continue
		var o := Rooms.span(other)
		var a_row := Rooms.row(room)
		var b_row := Rooms.row(other)
		if (a_row >= 4 or b_row >= 4) and a_row != b_row:
			# Between levels, only rooms joined by a shaft count as neighbors.
			if absi(a_row - b_row) == 1 and _shaft_joins(span, o, maxi(a_row, b_row)):
				return true
			continue
		if span.x <= o.y + 150.0 and span.y >= o.x - 150.0:
			return true
	return false


func _shaft_joins(a: Vector2, b: Vector2, lower: int) -> bool:
	var shafts := {
		4: [Rooms.Depths.ENTRY_X, Rooms.Depths.EXIT_X, Rooms.Culvert.ENTRY_X, Rooms.Culvert.EXIT_X, Rooms.Drain.ENTRY_X, Rooms.Drain.EXIT_X, Rooms.Basement.ENTRY_X, Rooms.Basement.EXIT_X],
		5: [Rooms.Depths.DRAIN_X, 9400.0, Rooms.Culvert.SHAFT_X, Rooms.Drain.SHAFT_X, Rooms.Basement.SHAFT_X],
		6: [Rooms.Depths.PUMP_X, 7100.0],
	}
	for x in shafts[lower]:
		if x >= a.x and x < a.y and x >= b.x and x < b.y:
			return true
	return false
