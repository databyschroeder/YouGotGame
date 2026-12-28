extends Control

const ROOMS := [
	{"name": "Cave", "rect": Rect2(8, 94, 52, 20)},
	{"name": "Falls", "rect": Rect2(64, 94, 52, 20)},
	{"name": "Tunnels", "rect": Rect2(120, 94, 58, 20)},
	{"name": "Command", "rect": Rect2(182, 94, 58, 20)},
	{"name": "Station", "rect": Rect2(8, 70, 58, 20)},
	{"name": "Stores", "rect": Rect2(70, 70, 58, 20)},
	{"name": "Holding", "rect": Rect2(132, 70, 58, 20)},
	{"name": "Records", "rect": Rect2(194, 70, 58, 20)},
	{"name": "Passage", "rect": Rect2(8, 46, 78, 20)},
	{"name": "Return", "rect": Rect2(90, 46, 78, 20)},
	{"name": "Armory", "rect": Rect2(172, 46, 80, 20)},
	{"name": "Walk-out", "rect": Rect2(48, 22, 204, 20)},
]

const WORLD := [
	{"name": "Armory", "rect": Rect2(8220, 820, 620, 200)},
	{"name": "Return", "rect": Rect2(5820, 500, 3380, 200)},
	{"name": "Stores", "rect": Rect2(5080, 820, 500, 200)},
	{"name": "Passage", "rect": Rect2(2960, 620, 2200, 200)},
	{"name": "Walk-out", "rect": Rect2(9200, 980, 1040, 460)},
	{"name": "Records", "rect": Rect2(7680, 980, 1520, 460)},
	{"name": "Holding", "rect": Rect2(5600, 980, 2080, 460)},
	{"name": "Station", "rect": Rect2(4332, 980, 1268, 460)},
	{"name": "Command", "rect": Rect2(3840, 980, 492, 460)},
	{"name": "Tunnels", "rect": Rect2(2560, 980, 1280, 460)},
	{"name": "Falls", "rect": Rect2(1280, 980, 1280, 460)},
	{"name": "Cave", "rect": Rect2(0, 980, 1280, 460)},
]

var visited := {}
var current := "Cave"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visited["Cave"] = true


func _process(_delta: float) -> void:
	var main := get_tree().current_scene
	if main == null:
		return
	var player := main.get_node_or_null("Player") as Node2D
	if player == null:
		return
	var here := _room_at(player.global_position)
	if here != "":
		current = here
		visited[here] = true
	queue_redraw()


func _room_at(pos: Vector2) -> String:
	for room in WORLD:
		var rect: Rect2 = room["rect"]
		if rect.has_point(pos):
			return room["name"]
	return current


func _draw() -> void:
	draw_rect(Rect2(0, 0, 260, 122), Color(0.02, 0.03, 0.04, 0.78))
	draw_string(ThemeDB.fallback_font, Vector2(8, 16), "MAP", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.95, 0.9, 0.7))
	for room in ROOMS:
		var rect: Rect2 = room["rect"]
		var name: String = room["name"]
		var fill := Color(0.12, 0.14, 0.16, 0.95)
		if visited.get(name, false):
			fill = Color(0.22, 0.34, 0.30, 0.95)
		if name == current:
			fill = Color(0.42, 0.62, 0.48, 0.98)
		draw_rect(rect, fill)
		var ink := Color(0.55, 0.58, 0.60) if not visited.get(name, false) else Color(0.92, 0.94, 0.88)
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(4, 14), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, ink)
