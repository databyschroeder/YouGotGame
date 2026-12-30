extends Control

const ROOMS := [
	{"name": "Cave", "rect": Rect2(4, 20, 46, 13)},
	{"name": "Falls", "rect": Rect2(52, 20, 46, 13)},
	{"name": "Tunnels", "rect": Rect2(100, 20, 50, 13)},
	{"name": "Command", "rect": Rect2(152, 20, 50, 13)},
	{"name": "Station", "rect": Rect2(204, 20, 46, 13)},
	{"name": "Stores", "rect": Rect2(4, 35, 46, 13)},
	{"name": "Holding", "rect": Rect2(52, 35, 46, 13)},
	{"name": "Records", "rect": Rect2(100, 35, 50, 13)},
	{"name": "Passage", "rect": Rect2(152, 35, 50, 13)},
	{"name": "Return", "rect": Rect2(204, 35, 46, 13)},
	{"name": "Armory", "rect": Rect2(4, 50, 46, 13)},
	{"name": "Walk-out", "rect": Rect2(52, 50, 46, 13)},
	{"name": "Tree", "rect": Rect2(100, 50, 50, 13)},
	{"name": "Woods", "rect": Rect2(152, 50, 50, 13)},
	{"name": "Trail", "rect": Rect2(204, 50, 46, 13)},
	{"name": "Creek", "rect": Rect2(4, 65, 46, 13)},
	{"name": "Cabin", "rect": Rect2(52, 65, 46, 13)},
	{"name": "Road", "rect": Rect2(100, 65, 50, 13)},
	{"name": "Yard", "rect": Rect2(152, 65, 50, 13)},
	{"name": "Edge", "rect": Rect2(204, 65, 46, 13)},
	{"name": "Street", "rect": Rect2(4, 80, 46, 13)},
	{"name": "Alley", "rect": Rect2(52, 80, 46, 13)},
	{"name": "Escape", "rect": Rect2(100, 80, 50, 13)},
	{"name": "Lobby", "rect": Rect2(152, 80, 50, 13)},
	{"name": "Office", "rect": Rect2(204, 80, 46, 13)},
	{"name": "Extract", "rect": Rect2(4, 95, 46, 13)},
	{"name": "Overlook", "rect": Rect2(52, 95, 46, 13)},
	{"name": "Shed", "rect": Rect2(100, 95, 50, 13)},
	{"name": "Roof", "rect": Rect2(152, 95, 50, 13)},
	{"name": "Loft", "rect": Rect2(204, 95, 46, 13)},
	{"name": "Barracks", "rect": Rect2(4, 110, 46, 13)},
	{"name": "Cells", "rect": Rect2(52, 110, 46, 13)},
	{"name": "Hide", "rect": Rect2(100, 110, 50, 13)},
	{"name": "Deck", "rect": Rect2(152, 110, 50, 13)},
	{"name": "Porch", "rect": Rect2(204, 110, 46, 13)},
]

const WORLD := [
	{"name": "Hide", "rect": Rect2(10540, 900, 280, 140)},
	{"name": "Deck", "rect": Rect2(16280, 900, 280, 140)},
	{"name": "Roof", "rect": Rect2(21780, 800, 280, 140)},
	{"name": "Loft", "rect": Rect2(28680, 900, 280, 140)},
	{"name": "Overlook", "rect": Rect2(13140, 740, 500, 180)},
	{"name": "Shed", "rect": Rect2(18040, 740, 460, 180)},
	{"name": "Porch", "rect": Rect2(14700, 820, 560, 200)},
	{"name": "Barracks", "rect": Rect2(3040, 780, 480, 140)},
	{"name": "Cells", "rect": Rect2(6440, 980, 520, 140)},
	{"name": "Office", "rect": Rect2(24640, 820, 760, 220)},
	{"name": "Escape", "rect": Rect2(22520, 820, 620, 220)},
	{"name": "Cabin", "rect": Rect2(14520, 820, 760, 220)},
	{"name": "Trail", "rect": Rect2(11600, 760, 3000, 360)},
	{"name": "Armory", "rect": Rect2(8220, 820, 620, 200)},
	{"name": "Return", "rect": Rect2(5820, 500, 3380, 200)},
	{"name": "Stores", "rect": Rect2(5080, 820, 500, 200)},
	{"name": "Passage", "rect": Rect2(2960, 620, 2200, 200)},
	{"name": "Extract", "rect": Rect2(27648, 980, 1792, 460)},
	{"name": "Office", "rect": Rect2(25856, 980, 1792, 460)},
	{"name": "Lobby", "rect": Rect2(24064, 980, 1792, 460)},
	{"name": "Alley", "rect": Rect2(22272, 980, 1792, 460)},
	{"name": "Street", "rect": Rect2(20480, 980, 1792, 460)},
	{"name": "Edge", "rect": Rect2(18688, 980, 1792, 460)},
	{"name": "Yard", "rect": Rect2(17152, 980, 1536, 460)},
	{"name": "Road", "rect": Rect2(15616, 980, 1536, 460)},
	{"name": "Cabin", "rect": Rect2(14336, 980, 1280, 460)},
	{"name": "Creek", "rect": Rect2(12800, 980, 1536, 460)},
	{"name": "Woods", "rect": Rect2(11520, 980, 1280, 460)},
	{"name": "Tree", "rect": Rect2(10240, 980, 1280, 460)},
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
var shown := true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visited["Cave"] = true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_map"):
		shown = not shown
		visible = shown
		get_viewport().set_input_as_handled()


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
	if shown:
		queue_redraw()


func _room_at(pos: Vector2) -> String:
	for room in WORLD:
		var rect: Rect2 = room["rect"]
		if rect.has_point(pos):
			return room["name"]
	return current


func _draw() -> void:
	draw_rect(Rect2(0, 0, 254, 128), Color(0.02, 0.03, 0.04, 0.58))
	draw_string(ThemeDB.fallback_font, Vector2(6, 14), "MAP  M", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.95, 0.9, 0.7))
	for room in ROOMS:
		var rect: Rect2 = room["rect"]
		var name: String = room["name"]
		var seen: bool = visited.get(name, false)
		if seen:
			var fill := Color(0.42, 0.62, 0.48, 0.86) if name == current else Color(0.22, 0.34, 0.30, 0.78)
			draw_rect(rect, fill)
			draw_string(ThemeDB.fallback_font, rect.position + Vector2(3, 10), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.92, 0.94, 0.88))
		else:
			draw_rect(rect, Color(0.10, 0.12, 0.14, 0.35), false, 1.0)
