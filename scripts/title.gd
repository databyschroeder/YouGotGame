extends Control

const MenuScript := preload("res://scripts/menu.gd")
const Rooms := preload("res://scripts/rooms.gd")
const GuideScript := preload("res://scripts/user_guide.gd")

var menu: VBoxContainer
var confirming := false
var guide: Control


func _ready() -> void:
	get_tree().paused = false
	var back := TextureRect.new()
	back.texture = Art.texture("res://assets/bg_exit.png")
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.04, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	menu = MenuScript.new()
	menu.name = "Panel"
	menu.custom_minimum_size = Vector2(560, 0)
	center.add_child(menu)
	menu.back.connect(_on_back)
	Sfx.set_place("Tree Line")
	_show_main()


func _show_main() -> void:
	confirming = false
	menu.clear()
	menu.add_title("YOU GOT GAME", 64)
	menu.add_title("The Iron Guard holds the station crew. Get them out.", 20, Color(0.85, 0.9, 0.92))
	var saved := SaveGame.has_save()
	if saved:
		var data := SaveGame.read_save()
		var room := Rooms.room_at(Vector2(float(data.get("x", 280.0)), float(data.get("y", 1240.0))))
		menu.add_title("Saved in %s" % room["name"], 17, Color(0.7, 0.86, 0.78))
		menu.add_button("Continue rescue", _start, "Continue")
	menu.add_button("New rescue", _ask_new, "New")
	menu.add_button("How to play", _show_guide, "Guide")
	if not OS.has_feature("mobile"):
		menu.add_button("Quit", func(): get_tree().quit(), "Quit")


func _show_guide() -> void:
	menu.visible = false
	guide = GuideScript.new()
	guide.closed.connect(func():
		guide = null
		menu.visible = true)
	add_child(guide)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		if guide:
			guide.close()
		else:
			_on_back()


func _ask_new() -> void:
	if not SaveGame.has_save():
		_new_rescue()
		return
	confirming = true
	menu.clear()
	menu.add_title("Start over?", 40)
	menu.add_title("Your saved rescue will be erased.", 20, Color(0.85, 0.9, 0.92))
	menu.add_button("Keep my rescue", _show_main, "Keep")
	menu.add_button("Erase and start over", _new_rescue, "Erase")


func _on_back() -> void:
	if confirming:
		_show_main()


func _new_rescue() -> void:
	SaveGame.clear_save()
	_start()


func _start() -> void:
	SaveGame.pending = {}
	get_tree().change_scene_to_file("res://scenes/main.tscn")
