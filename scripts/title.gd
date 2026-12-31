extends Control

const MenuScript := preload("res://scripts/menu.gd")
const Rooms := preload("res://scripts/rooms.gd")
const GuideScript := preload("res://scripts/user_guide.gd")
const SlotsScript := preload("res://scripts/save_slots.gd")

var menu: VBoxContainer
var guide: Control
var slots: Control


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
	Sfx.set_place("Tree Line")
	_show_main()


func _show_main(focus: String = "") -> void:
	menu.clear()
	menu.add_title("DISTRESS CALL", 64)
	menu.add_title("The Iron Guard holds the station crew. Get them out.", 20, Color(0.85, 0.9, 0.92))
	var data := SaveGame.read_save()
	if data.is_empty():
		var latest := SaveGame.latest_slot()
		if latest > 0:
			SaveGame.slot = latest
			data = SaveGame.read_save()
	if not data.is_empty():
		var room := Rooms.room_at(Vector2(float(data.get("x", 280.0)), float(data.get("y", 1240.0))))
		menu.add_title("Slot %d: saved in %s" % [SaveGame.slot, room["name"]], 17, Color(0.7, 0.86, 0.78))
		menu.add_button("Continue rescue", _continue, "Continue")
	if SaveGame.used_count() > 0:
		menu.add_button("Load game", _show_slots.bind("load"), "Load")
	menu.add_button("New rescue", _show_slots.bind("new"), "New")
	menu.add_button("How to play", _show_guide, "Guide")
	if not OS.has_feature("mobile"):
		menu.add_button("Quit", func(): get_tree().quit(), "Quit")
	for i in menu.buttons.size():
		if menu.buttons[i].name == focus:
			menu.select(i)


func _show_guide() -> void:
	menu.visible = false
	guide = GuideScript.new()
	guide.closed.connect(func():
		guide = null
		menu.visible = true)
	add_child(guide)


func _show_slots(mode: String) -> void:
	menu.visible = false
	slots = SlotsScript.new()
	slots.mode = mode
	slots.chosen.connect(func(n: int):
		if mode == "new":
			SaveGame.start_new(n)
		else:
			SaveGame.resume(n)
		_start())
	slots.closed.connect(func():
		slots = null
		menu.visible = true
		_show_main("New" if mode == "new" else "Load"))
	add_child(slots)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		if guide:
			guide.close()
		elif slots:
			slots.go_back()


func _continue() -> void:
	SaveGame.resume(SaveGame.slot)
	_start()


func _start() -> void:
	if slots:
		slots.visible = false
		slots.queue_free()
		slots = null
	SaveGame.pending = {}
	get_tree().change_scene_to_file("res://scenes/main.tscn")
