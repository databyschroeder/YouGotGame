extends Node2D

const Rooms := preload("res://scripts/rooms.gd")
const Route := preload("res://scripts/route.gd")
const Depths := preload("res://scripts/depths.gd")
const DepthsMap := preload("res://scripts/depths_map.gd")
const CulvertMap := preload("res://scripts/culvert_map.gd")
const Culvert := preload("res://scripts/culvert.gd")
const DrainMap := preload("res://scripts/drain_map.gd")
const Drain := preload("res://scripts/drain.gd")
const BaseMap := preload("res://scripts/basement_map.gd")
const Basement := preload("res://scripts/basement.gd")
const MenuScript := preload("res://scripts/menu.gd")
const GuideScript := preload("res://scripts/user_guide.gd")
const SlotsScript := preload("res://scripts/save_slots.gd")
const ArmorScript := preload("res://scripts/armor_pickup.gd")

const PLACES := [
	{"name": "Cave Mouth", "x1": 1280.0, "arrival": ""},
	{"name": "Waterfall Cavern", "x1": 2560.0, "arrival": "The cave mouth opens into the Waterfall Cavern."},
	{"name": "Deep Tunnels", "x1": 3840.0, "arrival": "The falls close behind you. These are the Deep Tunnels."},
	{"name": "Command Complex", "x1": 4332.0, "arrival": "Cut rock gives way to steel. This is the Command Complex."},
	{"name": "Station Hall", "x1": 5600.0, "arrival": "The blast door opens into the station hall. The crew is held deeper in."},
	{"name": "Holding", "x1": 7680.0, "arrival": "This is the holding room. The station crew stays here until the route is clear."},
	{"name": "Records", "x1": 9200.0, "arrival": "This is Records. The armory is above. A return passage runs back to the holding room."},
	{"name": "Walk-out", "x1": 10240.0, "arrival": "This is the walk-out. The gate opens from Gate Control, deep under the station."},
	{"name": "Tree Line", "x1": 11520.0, "arrival": "The mountain opens into the woods. The crew still needs a way out."},
	{"name": "Woods Trail", "x1": 12800.0, "arrival": "This is the woods trail. A high path runs above the floor."},
	{"name": "Creek", "x1": 14336.0, "arrival": "This is the creek bank. The ranger cabin is ahead."},
	{"name": "Ranger Cabin", "x1": 15616.0, "arrival": "This is the ranger cabin. The key here opens the road gate."},
	{"name": "Logging Road", "x1": 17152.0, "arrival": "This is the logging road. The gate opens with the cabin key."},
	{"name": "Timber Yard", "x1": 18688.0, "arrival": "This is the timber yard. The town is further on."},
	{"name": "Outskirts", "x1": 20480.0, "arrival": "The woods thin out. The city street is ahead."},
	{"name": "City Street", "x1": 22272.0, "arrival": "This is the city street. The building is past the alley."},
	{"name": "Alley", "x1": 24064.0, "arrival": "This is the alley. The building key is up the fire escape."},
	{"name": "Lobby", "x1": 25856.0, "arrival": "This is the lobby. The gate opens with the building key."},
	{"name": "Offices", "x1": 27648.0, "arrival": "These are the offices. The extract is further on."},
	{"name": "Extract", "x1": 29440.0, "arrival": "This is the extract. Call the crew out once the route is clear."},
]

const MISSION := [
	"Mission: The crew is held in the mountain. Reach the beacon, clear the locked route, and call them out.",
	"Beacon found. The crew was taken deeper. Climb the falls and take the SMG.",
	"SMG recovered. The high rock runs on above the path. The blast door needs the Scatter Gun.",
	"Scatter Gun ready. Break the blast door. The same gun opens the cave-mouth medkit and the tunnel cache.",
	"Door is down. The crew is held deeper in the station. Stores are above. A service passage runs back to the tunnels.",
	"The walk-out gate is sealed from below. The crew says their engineer fled into the lower levels.",
	"Release taken. The mountain is open. The crew stays in holding. The woods are beyond the gate.",
	"The logging road is blocked. The ranger cabin key is above the creek. Caches sit off the floor path.",
	"Cabin key taken. The road is open. The city is past the timber yard.",
	"The building is locked. The building key is up the alley fire escape.",
	"Building key taken. Reach the extract. The crew comes out once the route is clear.",
	"The route is clear. The crew is out.",
	"The timber yard gate is chained. A hatch on the logging road drops into the culvert.",
	"The alley gate is chained. A hatch on the city street drops into the storm drain.",
	"The stair to the server room is chained. A hatch in the lobby drops into the basement.",
]

@onready var player: CharacterBody2D = $Player
@onready var enemies: Node2D = $Enemies
@onready var door: StaticBody2D = $Door
@onready var exit_zone: Area2D = $ExitZone
@onready var hint_label: Label = $HUD/Hint
@onready var status_label: Label = $HUD/Status
@onready var weapon_label: Label = $HUD/Weapon
@onready var health_label: Label = $HUD/Health
@onready var message_label: Label = $HUD/Message
@onready var location_label: Label = $HUD/Location
@onready var phase_label: Label = $HUD/Phase
@onready var goal_label: Label = $HUD/Goal
@onready var need_label: Label = $HUD/Need

var remaining := 0
var door_open := false
var crew_found := false
var release_taken := false
var key_taken := false
var pass_taken := false
var won := false
var mission_step := -1
var beacon_time := 0.0
var place_index := 0
var arrival_timer := 0.0
var save_timer := 0.0
var continued := false
var guide: Node2D
var goal_shown := false
var paused := false
var pause_layer: CanvasLayer
var menu: VBoxContainer
var menu_page := ""
var full_map: Control
var user_guide: Control
var slots: Control
var played := 0.0
var leaving := false
var slots_from_play := false
var locks := {}
var spawned: Array[String] = []
var checkpoint := {}
var room_id := ""
var shown_line := ""
var cam_bottom := 1440.0
var cam_lift := 0.0
var prompting := false


func _ready() -> void:
	_spawn_route()
	Controls.has_grapple = false
	remaining = enemies.get_child_count()
	for enemy in enemies.get_children():
		if enemy.has_signal("died"):
			enemy.died.connect(_on_enemy_died)
	player.health_changed.connect(_on_health_changed)
	player.weapon_changed.connect(_on_weapon_changed)
	player.died.connect(_on_player_died)
	door.opened.connect(_on_door_opened)
	exit_zone.body_entered.connect(_on_exit_entered)
	_on_health_changed(player.health, player.max_health)
	_on_weapon_changed(player.weapon_id, player.ammo[player.weapon_id])
	phase_label.text = "GET THE CREW OUT"
	message_label.text = MISSION[0]
	_refresh_status()
	_refresh_mission()
	_refresh_goal()
	_apply_goal_visibility()
	_setup_guide()
	_setup_touch()
	_setup_pause()
	_setup_hud()
	Sfx.set_place("Cave Mouth")
	if not SaveGame.pending.is_empty():
		var data: Dictionary = SaveGame.pending
		SaveGame.pending = {}
		load_rescue(data)
		message_label.text = "Back at the last checkpoint."
	elif SaveGame.fresh:
		SaveGame.fresh = false
		# Claim the slot now, so the new rescue is listed even if the game closes early.
		save_rescue()
	elif SaveGame.autosaves() and SaveGame.has_save():
		load_rescue()
		# Marks this slot as the latest, so Continue comes back to it.
		save_rescue()
	checkpoint = _snapshot()


func _spawn_route() -> void:
	var pickups := $Pickups
	for lock in Rooms.LOCKS:
		var gate: Node2D = load("res://scenes/walk_gate.tscn").instantiate()
		gate.name = lock["gate"]
		gate.need_text = lock["need"]
		gate.position = Vector2(lock["gate_x"], 1080)
		add_child(gate)
		if lock.has("high"):
			var high: Node2D = load("res://scenes/walk_gate.tscn").instantiate()
			high.name = lock["high"]
			high.need_text = lock["need"]
			high.position = Vector2(lock["gate_x"], 400)
			add_child(high)
		var item: Node2D = load("res://scenes/key_pickup.tscn").instantiate()
		item.name = lock["pickup"]
		item.kind = lock["id"]
		item.caption = lock["caption"]
		item.position = lock["at"]
		pickups.add_child(item)
	for entry in Route.SPAWNS + Depths.DEEP_SPAWNS + Culvert.CULV_SPAWNS + Drain.DRAIN_SPAWNS + Basement.BASE_SPAWNS:
		var kind: String = entry[1]
		var node: Node2D
		var parent: Node = self
		var lift := 36.0
		match kind:
			"smg", "scatter":
				node = load("res://scenes/ammo_cache.tscn").instantiate()
				node.weapon_id = kind
				node.amount = entry[4]
				parent = pickups
			"medkit":
				node = load("res://scenes/medkit.tscn").instantiate()
			"charge":
				node = load("res://scenes/charge_pickup.tscn").instantiate()
			"grapple":
				node = preload("res://scripts/grapple_pickup.gd").new()
			"seal":
				node = load("res://scenes/breach_seal.tscn").instantiate()
				lift = 160.0
			_:
				node = ArmorScript.new()
				node.amount = entry[4]
		node.name = entry[0]
		node.position = Vector2(entry[2], entry[3] - lift)
		parent.add_child(node)
		spawned.append(("Pickups/" if parent == pickups else "") + entry[0])
	for entry in Route.GUARDS + Depths.DEEP_GUARDS + Culvert.CULV_GUARDS + Drain.DRAIN_GUARDS + Basement.BASE_GUARDS:
		var guard: Node2D = load("res://scenes/enemy.tscn").instantiate()
		guard.name = entry[0]
		guard.kind = entry[1]
		guard.position = Vector2(entry[2], entry[3] - 40.0)
		guard.patrol_distance = entry[4]
		guard.keep_ledge = true
		enemies.add_child(guard)
		# Guards on the westbound stretches below start out facing the way the hero comes from.
		if (entry[3] > 1300.0 and entry[3] < 2100.0 and entry[2] < 7400.0) or (entry[3] > 2900.0 and entry[2] < 5400.0):
			guard.facing = 1.0
		spawned.append("Enemies/" + entry[0])


func _setup_hud() -> void:
	for label in [hint_label, status_label, weapon_label, health_label, message_label, location_label, phase_label, goal_label, need_label]:
		label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		label.add_theme_constant_override("outline_size", 5)
	hint_label.add_theme_font_size_override("font_size", 14)
	status_label.add_theme_font_size_override("font_size", 18)
	status_label.offset_left = 560.0
	weapon_label.offset_right = 550.0
	var map: Control = $HUD/Map
	map.anchor_left = 1.0
	map.anchor_right = 1.0
	map.offset_left = -262.0
	map.offset_right = -8.0
	map.offset_bottom = 190.0


func _process(delta: float) -> void:
	hint_label.text = Controls.hint_text()
	var view := get_viewport_rect().size
	var line_y := view.y - 40.0
	if Controls.wants_touch_controls():
		line_y = view.y - (320.0 if player.has_grapple else 290.0)
	message_label.offset_top = line_y
	message_label.offset_bottom = line_y + 32.0
	_update_place()
	_update_camera(delta)
	_pulse_beacon(delta)
	_watch_crew()
	if player.dead:
		return
	played += delta
	if arrival_timer > 0.0:
		arrival_timer = maxf(arrival_timer - delta, 0.0)
		if arrival_timer == 0.0:
			mission_step = -1
			_refresh_mission()
		_refresh_goal()
		_update_guide()
		return
	_refresh_mission()
	_refresh_goal()
	_refresh_status()
	_update_guide()
	_prompt_actions()
	if not player.dead:
		save_timer += delta
		if save_timer >= 4.0:
			save_timer = 0.0
			save_rescue()


# The camera stays above ground until the hero goes down a hatch.
func _update_camera(delta: float, snap: bool = false) -> void:
	var want := 1440.0
	if DepthsMap.below(player.global_position):
		want = CulvertMap.BOTTOM if player.global_position.x >= 10240.0 else DepthsMap.BOTTOM
	if want < cam_bottom:
		cam_bottom = minf(cam_bottom, maxf(want, player.global_position.y + 400.0))
	cam_bottom = want if snap else move_toward(cam_bottom, want, delta * 2400.0)
	player.camera.limit_bottom = int(cam_bottom)
	var below := DepthsMap.below(player.global_position)
	player.camera.limit_right = 10000 if below and player.global_position.x < 10240.0 else 29440
	var half := get_viewport_rect().size.y * 0.5
	var low := maxf(cam_bottom - half, half)
	var y: float = player.global_position.y
	var lift := _camera_center(half, low) - clampf(y, half, low)
	cam_lift = lift if snap else move_toward(cam_lift, lift, delta * 420.0)
	player.camera.position.y = 0.0 if absf(cam_lift) < 0.5 else clampf(y, half, low) + cam_lift - y


# Below ground the floor sits near the bottom of the screen. A ring in reach pulls the view up to show it.
func _camera_center(half: float, low: float) -> float:
	var here: Vector2 = player.global_position
	var center := clampf(here.y, half, low)
	var g = player.grapple
	if DepthsMap.below(here) and not g.hanging:
		var floor_y: float = CulvertMap.floor_under(here) if here.x >= 10240.0 else DepthsMap.floor_under(here)
		center = clampf(floor_y + 130.0 - half, here.y - 190.0, here.y)
	var focus: Node2D = g.target
	if focus and is_instance_valid(focus) and not g.busy():
		var show: float = minf(focus.global_position.y, focus.via.y - 70.0) + half - 170.0
		if show < center:
			center = maxf(show, here.y - (half - 120.0))
	return clampf(center, half, low)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_rescue()
	elif what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready():
		save_rescue()
		if not paused:
			_toggle_pause()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		if paused:
			_menu_back()
		else:
			_toggle_pause()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if paused:
			_menu_back()
		else:
			_toggle_pause()
		return
	if paused:
		return
	if event.is_action_pressed("restart"):
		get_viewport().set_input_as_handled()
		if player.dead:
			return
		save_rescue()
		_open_menu()
		_show_slots("new")
		slots_from_play = true
		return
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_Y and guide:
			guide.toggle()
			get_viewport().set_input_as_handled()
			return
		if event.button_index == JOY_BUTTON_DPAD_UP:
			goal_shown = not goal_shown
			_apply_goal_visibility()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("toggle_guide") and guide and not (event is InputEventJoypadButton):
		guide.toggle()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("toggle_goal") and not (event is InputEventJoypadButton):
		goal_shown = not goal_shown
		_apply_goal_visibility()
		get_viewport().set_input_as_handled()
		return


func _on_enemy_died() -> void:
	remaining = max(remaining - 1, 0)
	_refresh_status()
	save_rescue()


func _on_health_changed(current: int, maximum: int) -> void:
	health_label.text = "Health  %d / %d" % [current, maximum]


func _on_weapon_changed(weapon_id: String, ammo: int) -> void:
	var weapon_name: String = WeaponDB.get_weapon(weapon_id)["name"]
	if ammo < 0:
		weapon_label.text = "%s  ∞" % weapon_name
	else:
		weapon_label.text = "%s  %d" % [weapon_name, ammo]
	_refresh_mission()


func _on_player_died() -> void:
	status_label.text = "You were dropped."
	message_label.text = "The route is not clear yet."
	if not checkpoint.is_empty() and SaveGame.autosaves() and not leaving:
		SaveGame.write_save(_retry_data())
	_end_later()


func _end_later() -> void:
	await get_tree().create_timer(1.2 if player.dead else 2.5, false).timeout
	if not paused:
		_open_menu()


func _on_door_opened() -> void:
	door_open = true
	_refresh_status()
	_refresh_mission()
	save_rescue()
	_mark_checkpoint()


func _on_exit_entered(body: Node) -> void:
	if won or not body.is_in_group("player"):
		return
	if not door_open:
		message_label.text = "The crew is behind the blast door. The Scatter Gun breaks it."
		return
	if not crew_found:
		message_label.text = "The crew is still held deeper in the station."
		return
	if not release_taken:
		message_label.text = "The walk-out gate needs the release from Gate Control."
		return
	if not key_taken:
		message_label.text = "The logging road is blocked. The ranger cabin key opens the gate."
		return
	if not pass_taken:
		message_label.text = "The lobby gate needs the building key from the alley."
		return
	won = true
	status_label.text = "Route clear. Crew extracted."
	_refresh_mission()
	_refresh_goal()
	save_rescue()
	_mark_checkpoint()
	_end_later()


func _refresh_mission() -> void:
	var step := _mission_step()
	var lock := _active_lock()
	var line: String = lock["line"] if not lock.is_empty() else MISSION[step]
	if step == 5 and player.has_grapple:
		line = "Gate Control holds the release. The only way in climbs up through the spillway."
	if step == mission_step and line == shown_line:
		return
	mission_step = step
	shown_line = line
	arrival_timer = 0.0
	message_label.text = line


# The next lock past the mountain that still stands between the hero and the main goal.
func _active_lock() -> Dictionary:
	var step := _mission_step()
	for lock in Rooms.LOCKS:
		if lock["step"] == step and not locks.get(lock["id"], false):
			return lock
	return {}


func _lock_piece(piece: String) -> Node:
	var node := get_node_or_null(piece)
	if node:
		return node
	return get_node_or_null("Level/Geometry/Route/" + piece)


func take_lock(id: String) -> void:
	var lock := Rooms.lock(id)
	if lock.is_empty() or locks.get(id, false):
		return
	locks[id] = true
	for gate_name in [lock["gate"], lock.get("high", ""), lock.get("wall", "")]:
		if gate_name == "":
			continue
		var gate := _lock_piece(gate_name)
		if gate == null:
			continue
		if gate.has_method("open_gate"):
			gate.open_gate()
		else:
			gate.queue_free()
	mission_step = -1
	_refresh_status()
	_refresh_mission()
	_refresh_goal()
	show_note(lock["done"])
	save_rescue()
	_mark_checkpoint()


func take_grapple() -> void:
	if player.has_grapple:
		return
	_give_grapple()
	mission_step = -1
	_refresh_status()
	_refresh_mission()
	_refresh_goal()
	show_note("The engineer's grapple. Face a steel ring and press %s. Gate Control is up through the spillway, east of here." % Controls.grapple_hint())
	arrival_timer = 7.0
	save_rescue()
	_mark_checkpoint()


func _give_grapple() -> void:
	player.has_grapple = true
	locks["grapple"] = true
	Controls.has_grapple = true


func _mission_step() -> int:
	if won:
		return 11
	if pass_taken and not locks.get("breaker", false):
		return 14
	if pass_taken:
		return 10
	if key_taken and player.global_position.x > 20480.0 and not locks.get("valve", false):
		return 13
	if key_taken and player.global_position.x > 20480.0:
		return 9
	if key_taken and not locks.get("sluice", false):
		return 12
	if key_taken:
		return 8
	if release_taken and player.global_position.x > 10240.0:
		return 7
	if release_taken:
		return 6
	if crew_found:
		return 5
	if door_open:
		return 4
	if player.unlocked.get("scatter", false):
		return 3
	if player.unlocked.get("smg", false):
		return 2
	if player.global_position.x > 1180.0 and player.global_position.y > 1100.0:
		return 1
	return 0


func _update_place() -> void:
	var room := Rooms.room_at(player.global_position)
	var place := _place_name(player.global_position)
	if room.has("sound"):
		place = room["name"]
	location_label.text = place
	if room["id"] != room_id:
		room_id = room["id"]
		if room.has("sound"):
			Sfx.set_place(place, room["sound"])
			if room.get("cache", false):
				if not locks.get("seen_" + room_id, false):
					locks["seen_" + room_id] = true
					show_note("Hidden cache found: %s." % room["name"])
			elif room.has("arrival") and not won:
				show_note(room["arrival"])
			if room.get("check", false):
				_mark_checkpoint()
				save_rescue()
		else:
			Sfx.set_place(place)
			if not room.has("rect"):
				_mark_checkpoint()
	if room.has("sound"):
		return
	var index := _place_index(place)
	if index == place_index:
		return
	place_index = index
	Sfx.set_place(place)
	save_rescue()
	var arrival := _arrival_for(place)
	if arrival == "" or player.dead:
		return
	message_label.text = arrival
	arrival_timer = 4.0


func _place_name(pos: Vector2) -> String:
	if pos.y < 700.0 and pos.x >= 5820.0 and pos.x <= 9200.0:
		return "Return Passage"
	if pos.y < 920.0 and pos.x >= 3040.0 and pos.x <= 3520.0:
		return "Barracks"
	if pos.y < 1120.0 and pos.x >= 6440.0 and pos.x <= 6960.0:
		return "Cells"
	if pos.y < 800.0 and pos.x >= 2960.0 and pos.x <= 5160.0:
		return "Service Passage"
	if pos.y < 1020.0 and pos.x >= 5080.0 and pos.x <= 5600.0:
		return "Stores"
	if pos.y < 1020.0 and pos.x >= 8220.0 and pos.x <= 8840.0:
		return "Armory"
	if pos.y < 1020.0 and pos.x >= 14520.0 and pos.x <= 15280.0:
		return "Ranger Cabin"
	if pos.y < 920.0 and pos.x >= 13140.0 and pos.x <= 13640.0:
		return "Creek Overlook"
	if pos.y < 920.0 and pos.x >= 18040.0 and pos.x <= 18500.0:
		return "Yard Shed"
	if pos.y < 920.0 and pos.x >= 27180.0 and pos.x <= 27380.0:
		return "Office Records"
	if pos.y < 1050.0 and pos.x >= 11600.0 and pos.x <= 14600.0:
		return "High Trail"
	if pos.y < 1020.0 and pos.x >= 22520.0 and pos.x <= 23140.0:
		return "Fire Escape"
	if pos.y < 1020.0 and pos.x >= 24640.0 and pos.x <= 25400.0:
		return "Offices"
	for place in PLACES:
		if pos.x < place["x1"]:
			return place["name"]
	return PLACES[PLACES.size() - 1]["name"]


func _place_index(place: String) -> int:
	match place:
		"Cave Mouth":
			return 0
		"Waterfall Cavern":
			return 1
		"Deep Tunnels":
			return 2
		"Barracks":
			return 2
		"Command Complex":
			return 3
		"Station Hall":
			return 4
		"Stores":
			return 5
		"Service Passage":
			return 6
		"Holding":
			return 7
		"Cells":
			return 7
		"Records":
			return 8
		"Armory":
			return 9
		"Return Passage":
			return 10
		"Walk-out":
			return 11
		"Tree Line":
			return 12
		"Woods Trail":
			return 13
		"High Trail":
			return 14
		"Creek Overlook":
			return 14
		"Yard Shed":
			return 18
		"Office Records":
			return 24
		"Creek":
			return 15
		"Ranger Cabin":
			return 16
		"Logging Road":
			return 17
		"Timber Yard":
			return 18
		"Outskirts":
			return 19
		"City Street":
			return 20
		"Alley":
			return 21
		"Fire Escape":
			return 22
		"Lobby":
			return 23
		"Offices":
			return 24
		"Extract":
			return 25
	return 0


func _arrival_for(place: String) -> String:
	match place:
		"Waterfall Cavern":
			return "The cave mouth opens into the Waterfall Cavern."
		"Deep Tunnels":
			return "The falls close behind you. These are the Deep Tunnels."
		"Command Complex":
			return "Cut rock gives way to steel. This is the Command Complex."
		"Station Hall":
			return "The blast door opens into the station hall. The crew is held deeper in."
		"Stores":
			return "These are the station stores. A medkit and scatter ammo are here."
		"Service Passage":
			return "This service passage runs back to the Deep Tunnels."
		"Barracks":
			return "These are the tunnel barracks. SMG ammo is here."
		"Cells":
			return "These are the holding cells. Scatter ammo is here."
		"Holding":
			return "This is the holding room. The station crew stays here until the route is clear."
		"Records":
			return "This is Records. The armory is above. A return passage runs back to the holding room."
		"Armory":
			return "This is the armory. The gate release was moved to the lower levels."
		"Return Passage":
			return "This return passage runs back to the holding room."
		"Walk-out":
			return "This is the walk-out. The gate opens from Gate Control, deep under the station."
		"Tree Line":
			return "The mountain opens into the woods. The crew stays in holding until the route is clear."
		"Woods Trail":
			return "This is the woods trail. A high path runs above the floor."
		"High Trail":
			return "This high trail runs through the woods and along the creek."
		"Creek Overlook":
			return "This overlook sits above the creek. Scatter ammo is here."
		"Yard Shed":
			return "This yard shed holds SMG ammo above the floor."
		"Office Records":
			return "These office records hold a scatter cache above the stair."
		"Creek":
			return "This is the creek bank. The ranger cabin is ahead."
		"Ranger Cabin":
			return "This is the ranger cabin. The key here opens the road gate."
		"Logging Road":
			return "This is the logging road. The gate opens with the cabin key."
		"Timber Yard":
			return "This is the timber yard. The town is further on."
		"Outskirts":
			return "The woods thin out. The city street is ahead."
		"City Street":
			return "This is the city street. The building is past the alley."
		"Alley":
			return "This is the alley. The building key is up the fire escape."
		"Fire Escape":
			return "This fire escape holds the building key."
		"Lobby":
			return "This is the lobby. The gate opens with the building key."
		"Offices":
			return "These are the offices. The extract is further on."
		"Extract":
			return "This is the extract. Call the crew out once the route is clear."
	return ""


func _watch_crew() -> void:
	if crew_found or not door_open or player.dead:
		return
	if player.global_position.x > 5960.0 and not DepthsMap.below(player.global_position):
		crew_found = true
		mission_step = -1
		_refresh_mission()
		save_rescue()
		_mark_checkpoint()


func _goal_now() -> String:
	var lock := _active_lock()
	if not lock.is_empty():
		return lock["goal"]
	match _mission_step():
		0:
			return "Reach the crew beacon"
		1:
			return "Get the SMG"
		2:
			return "Get the Scatter Gun"
		3:
			return "Break the blast door"
		4:
			return "Find the crew in holding"
		5:
			if player.has_grapple:
				return "Climb the spillway to Gate Control and take the release"
			return "Find the engineer at the bottom of the lower levels"
		6:
			return "Open the walk-out gate"
		7:
			return "Get the ranger cabin key"
		8:
			return "Open the logging-road gate"
		9:
			return "Get the building key"
		10:
			return "Reach the extract and call the crew out"
		_:
			return "The crew is out"


func _setup_touch() -> void:
	var touch := Control.new()
	touch.name = "TouchControls"
	touch.set_script(load("res://scripts/touch_controls.gd"))
	$HUD.add_child(touch)


func _setup_pause() -> void:
	pause_layer = CanvasLayer.new()
	pause_layer.name = "PauseLayer"
	pause_layer.layer = 20
	pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_layer.visible = false
	add_child(pause_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.04, 0.8)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_layer.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_layer.add_child(center)
	menu = MenuScript.new()
	menu.name = "Menu"
	menu.custom_minimum_size = Vector2(520, 0)
	center.add_child(menu)
	menu.back.connect(_menu_back)


func _toggle_pause() -> void:
	if paused:
		_resume_rescue()
	else:
		save_rescue()
		_open_menu()


func _open_menu() -> void:
	paused = true
	get_tree().paused = true
	pause_layer.visible = true
	var touch := get_node_or_null("HUD/TouchControls")
	if touch:
		touch.release_all()
	_show_main_menu()


func _show_main_menu(news: String = "") -> void:
	menu_page = "main"
	menu.clear()
	menu.custom_minimum_size = Vector2(520, 0)
	if player.dead:
		menu.add_title("YOU WERE DROPPED", 40, Color(0.95, 0.5, 0.42))
		menu.add_title("The route is not clear yet.", 18, Color(0.85, 0.9, 0.92))
		menu.add_button("Retry from checkpoint", _retry, "Retry")
	else:
		if won:
			menu.add_title("THE CREW IS OUT", 40, Color(0.55, 0.95, 0.7))
			var map := $HUD/Map
			menu.add_title("Hidden caches found: %d / %d" % [map.found_caches(), map.total_caches()], 18, Color(0.95, 0.78, 0.4))
		else:
			menu.add_title("PAUSED", 40)
		var where := "%s   ·   Slot %d" % [location_label.text, SaveGame.slot]
		menu.add_title(news if news != "" else where, 18, Color(0.55, 0.95, 0.7) if news != "" else Color(0.7, 0.86, 0.78)).name = "Where"
		menu.add_button("Keep exploring" if won else "Resume", _resume_rescue, "Resume")
		menu.add_button("Map", _show_full_map, "Map")
		menu.add_button("Save game", _show_slots.bind("save"), "Save")
	menu.add_button("Load game", _show_slots.bind("load"), "Load")
	if not player.dead:
		menu.add_button("How to play", _show_user_guide, "Guide")
	menu.add_button("New rescue", _show_slots.bind("new"), "New")
	menu.add_button("Title screen", _return_to_title, "Title")
	# Seven buttons need to be a little shorter to sit comfortably on screen.
	menu.add_theme_constant_override("separation", 9)
	for b in menu.buttons:
		b.custom_minimum_size.y = 48


func _show_slots(mode: String) -> void:
	save_rescue()
	menu_page = "slots"
	slots_from_play = false
	menu.visible = false
	slots = SlotsScript.new()
	slots.mode = mode
	slots.playing = SaveGame.slot
	slots.chosen.connect(_on_slot_chosen.bind(mode))
	slots.closed.connect(func():
		slots = null
		menu.visible = true
		if slots_from_play:
			_resume_rescue()
		else:
			_show_main_menu()
			var back_to: String = {"save": "Save", "load": "Load", "new": "New"}[mode]
			for i in menu.buttons.size():
				if menu.buttons[i].name == back_to:
					menu.select(i))
	pause_layer.add_child(slots)


func _on_slot_chosen(n: int, mode: String) -> void:
	if leaving:
		return
	var before: int = SaveGame.slot
	if mode == "save":
		SaveGame.slot = n
		if not save_rescue(true):
			SaveGame.slot = before
			slots.failed("Could not save to slot %d." % n)
			return
		slots.visible = false
		slots.queue_free()
		slots = null
		menu.visible = true
		var news := "Saved to slot %d." % n
		if n != before:
			news += " Slot %d is kept as it was." % before
		_show_main_menu(news)
		return
	save_rescue()
	leaving = true
	if mode == "new":
		SaveGame.start_new(n)
	else:
		SaveGame.resume(n)
	get_tree().paused = false
	get_tree().reload_current_scene()


func _show_full_map() -> void:
	menu_page = "map"
	menu.clear()
	menu.add_theme_constant_override("separation", 12)
	var map: Control = $HUD/Map
	menu.add_title("MAP", 28)
	menu.add_title("Hidden caches found: %d / %d" % [map.found_caches(), map.total_caches()], 16, Color(0.95, 0.78, 0.4))
	map.page = map.page_here()
	full_map = Control.new()
	full_map.custom_minimum_size = Vector2(1160, 420)
	full_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var canvas := full_map
	canvas.draw.connect(func(): map.draw_full(canvas, Rect2(Vector2.ZERO, canvas.size)))
	menu.add_child(canvas)
	var back: Button = menu.add_button("Back", _show_main_menu, "Back")
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.custom_minimum_size.y = 44
	var turn: Button = menu.add_button("Next area", func():
		map.next_page()
		canvas.queue_redraw(), "NextArea")
	turn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	turn.custom_minimum_size.y = 44


func _show_user_guide() -> void:
	menu_page = "guide"
	menu.visible = false
	user_guide = GuideScript.new()
	user_guide.closed.connect(func():
		user_guide = null
		menu.visible = true
		menu_page = "main")
	pause_layer.add_child(user_guide)


func _menu_back() -> void:
	if menu_page == "guide":
		user_guide.close()
	elif menu_page == "slots":
		slots.go_back()
	elif menu_page == "map":
		_show_main_menu()
	elif not player.dead:
		_resume_rescue()


func _resume_rescue() -> void:
	paused = false
	get_tree().paused = false
	pause_layer.visible = false
	menu_page = ""
	# The press that closed the menu should not also jump or shoot.
	player.input_lock = 0.25


func _return_to_title() -> void:
	if leaving:
		return
	save_rescue()
	leaving = true
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title.tscn")


func _mark_checkpoint() -> void:
	if player.dead:
		return
	checkpoint = _snapshot()
	var here: Vector2 = player.global_position
	if DepthsMap.below(here) and not player.is_on_floor():
		# A checkpoint taken in midair below ground restarts on solid floor.
		var chart = _under(here)
		var spot: Vector2 = chart.NODES[chart.nearest(here)]
		if spot.y != 2700.0:
			checkpoint["x"] = spot.x
			checkpoint["y"] = spot.y


func _retry_data() -> Dictionary:
	var data := checkpoint.duplicate(true)
	data["health"] = int(data.get("max_health", player.MAX_HEALTH))
	var map := get_node_or_null("HUD/Map")
	if map:
		data["visited"] = map.visited.duplicate()
	data["guide_shown"] = guide.shown if guide else false
	data["goal_shown"] = goal_shown
	data["played"] = played
	return data


func _retry() -> void:
	SaveGame.pending = _retry_data()
	get_tree().paused = false
	get_tree().reload_current_scene()


func _setup_guide() -> void:
	guide = Node2D.new()
	guide.name = "GuideLine"
	guide.set_script(load("res://scripts/guide_line.gd"))
	add_child(guide)
	_update_guide()


func _update_guide() -> void:
	if guide == null or player.dead:
		return
	var lock := _active_lock()
	var here := player.global_position
	var goal_at: Vector2 = lock["at"] if not lock.is_empty() else _guide_target()
	if DepthsMap.below(here) or DepthsMap.below(goal_at):
		guide.set_path(_deep_path(here, goal_at, lock), goal_at)
		return
	if not lock.is_empty():
		guide.set_path(_lock_path(lock), lock["at"])
		return
	guide.set_path(_guide_path(goal_at), goal_at)


func _deep_have() -> Dictionary:
	return {"grapple": player.has_grapple, "release": release_taken, "lift_out": release_taken and player.has_grapple}


func _under(here: Vector2) -> Object:
	if here.x >= 24064.0:
		return BaseMap
	if here.x >= 20480.0:
		return DrainMap
	return CulvertMap if here.x >= 10240.0 else DepthsMap


# Follows the walking graph under the mountain or the woods, joined to the surface path at a hatch.
func _deep_path(here: Vector2, target: Vector2, lock: Dictionary) -> PackedVector2Array:
	var have := _deep_have()
	var path := PackedVector2Array()
	var ids: Array
	var chart = _under(here if DepthsMap.below(here) else target)
	if not DepthsMap.below(here):
		var start := "entry"
		ids = chart.find(start, [chart.nearest(target)], have)
		path = _guide_path(chart.NODES[start])
	elif DepthsMap.below(target):
		path.append(here)
		ids = chart.find(chart.nearest(here), [chart.nearest(target)], have)
	else:
		path.append(here)
		ids = chart.find(chart.nearest(here), ["entry", "exit"], have)
	if DepthsMap.below(here) and ids.size() > 1:
		# Already on the way to the second point: skip the one behind.
		var a: Vector2 = chart.NODES[ids[0]]
		var b: Vector2 = chart.NODES[ids[1]]
		if absf(a.y - b.y) < 10.0 and absf(here.y - a.y) < 200.0 and (here.x - a.x) * (b.x - a.x) > 0.0:
			ids.pop_front()
	for id in ids:
		path.append(chart.NODES[id])
	if ids.is_empty():
		path.append(target)
		return path
	if DepthsMap.below(target):
		path.append(target)
		return path
	var out: Vector2 = chart.NODES[ids[ids.size() - 1]]
	if lock.is_empty():
		path.append_array(_guide_path(target, out))
	else:
		path.append_array(_guide_path(lock["path"][0], out))
		for i in range(1, lock["path"].size()):
			path.append(lock["path"][i])
	return path


func _lock_path(lock: Dictionary) -> PackedVector2Array:
	var marks: Array = lock["path"]
	var here := player.global_position
	if here.y > 1180.0:
		var path := _guide_path(marks[0])
		for i in range(1, marks.size()):
			path.append(marks[i])
		return path
	# Off the floor: join the route at the nearest leg and follow the rest.
	var best := 0
	var best_d := INF
	for i in marks.size() - 1:
		var near := Geometry2D.get_closest_point_to_segment(here, marks[i], marks[i + 1])
		var d := here.distance_to(near)
		if d <= best_d:
			best_d = d
			best = i
	var route := PackedVector2Array([here])
	for i in range(best + 1, marks.size()):
		route.append(marks[i])
	return route


func _guide_target() -> Vector2:
	match _mission_step():
		0:
			return Vector2(1220, 1200)
		1:
			return Vector2(1720, 1048)
		2:
			return Vector2(4160, 1048)
		3:
			return Vector2(4310, 1160)
		4:
			return Vector2(6190, 1200)
		5:
			return DepthsMap.RELEASE_AT if player.has_grapple else DepthsMap.GRAPPLE_AT
		6:
			return Vector2(9600, 1200)
		7:
			return Vector2(14980, 944)
		8:
			return Vector2(15840, 1200)
		12:
			return CulvertMap.SLUICE_AT
		13:
			return DrainMap.VALVE_AT
		14:
			return BaseMap.BREAKER_AT
		9:
			return Vector2(22940, 944)
		_:
			return Vector2(29000, 1200)


func _guide_path(target: Vector2, from: Vector2 = Vector2.INF) -> PackedVector2Array:
	var path := PackedVector2Array()
	var start := player.global_position if from == Vector2.INF else from
	path.append(start)
	var floor_y := 1240.0
	if absf(start.y - floor_y) > 50.0 and absf(start.x - target.x) > 180.0:
		path.append(Vector2(start.x, floor_y))
	var marks := [
		1220.0, 1720.0, 2560.0, 3840.0, 4160.0, 4500.0, 5600.0, 6190.0,
		7680.0, 8680.0, 9600.0, 11000.0, 12800.0, 14980.0, 15840.0,
		18688.0, 21200.0, 22940.0, 25000.0, 27648.0, 29000.0,
	]
	var going_right := target.x >= start.x
	var between_marks: Array[float] = []
	for mark in marks:
		var between: bool = (going_right and mark > start.x + 40.0 and mark < target.x - 40.0) or (not going_right and mark < start.x - 40.0 and mark > target.x + 40.0)
		if between:
			between_marks.append(mark)
	if not going_right:
		between_marks.reverse()
	for mark in between_marks:
		path.append(Vector2(mark, floor_y))
	for climb in _guide_climbs(target):
		path.append(climb)
	path.append(target)
	return path


func _guide_climbs(target: Vector2) -> Array[Vector2]:
	var climbs: Array[Vector2] = []
	if target.y > 1120.0:
		return climbs
	if target.x < 2000.0:
		climbs.append(Vector2(1400, 1140))
		climbs.append(Vector2(1600, 1040))
	elif target.x < 4300.0:
		climbs.append(Vector2(3920, 1140))
		climbs.append(Vector2(4080, 1040))
	elif target.x < 16000.0:
		climbs.append(Vector2(14540, 1140))
		climbs.append(Vector2(14880, 980))
	elif target.x < 24000.0:
		climbs.append(Vector2(22540, 1140))
		climbs.append(Vector2(22800, 980))
	return climbs


func _refresh_goal() -> void:
	if won:
		goal_label.text = "Goal complete. The station crew is out."
		need_label.text = "The route is clear."
		_apply_goal_visibility()
		return
	goal_label.text = "Small goal: %s" % _goal_now()
	var needed: PackedStringArray = []
	if player.global_position.x < 1180.0:
		needed.append("Beacon")
	if not player.unlocked.get("smg", false):
		needed.append("SMG")
	if not player.unlocked.get("scatter", false):
		needed.append("Scatter Gun")
	if not door_open:
		needed.append("blast door")
	if not crew_found:
		needed.append("crew")
	if not release_taken:
		if not player.has_grapple:
			needed.append("grapple")
		needed.append("release")
	if not locks.get("winch", false) and not key_taken:
		needed.append("winch handle")
	if not key_taken:
		needed.append("cabin key")
	if not locks.get("sluice", false) and not locks.get("checkpoint", false) and not pass_taken:
		needed.append("sluice wheel")
	if not locks.get("checkpoint", false) and not pass_taken:
		needed.append("checkpoint pass")
	if not locks.get("valve", false) and not pass_taken:
		needed.append("drain valve")
	if not pass_taken:
		needed.append("building key")
	if not locks.get("breaker", false) and not locks.get("override", false):
		needed.append("plant breaker")
	if not locks.get("override", false):
		needed.append("override")
	needed.append("extract")
	need_label.text = "Small goals left: " + ", ".join(needed)
	if player.charges > 0:
		need_label.text += "    Charges: %d" % player.charges
	if player.takedown_target != null:
		need_label.text += "    %s" % _knock_hint()
	_apply_goal_visibility()


func _apply_goal_visibility() -> void:
	var show_goal := goal_shown or won
	goal_label.visible = show_goal
	need_label.visible = show_goal


func _prompt_actions() -> void:
	if player.dead or won:
		return
	if arrival_timer > 0.0:
		return
	var touch: bool = Controls.wants_touch_controls() and not Controls.using_controller
	if player.takedown_target == null and player.on_hatch():
		prompting = true
		if touch:
			message_label.text = "Floor grate. Tap Down to go below."
		elif Controls.using_controller:
			message_label.text = "Floor grate. Press X to go below."
		else:
			message_label.text = "Floor grate. Press F to go below."
		return
	if player.takedown_target == null and not player.has_grapple and _near_ring():
		prompting = true
		message_label.text = "A steel ring hangs up there. Some kind of grapple could reach it."
		return
	var seal: Node2D = player.near_seal()
	if player.takedown_target == null and seal:
		prompting = true
		if player.charges > 0:
			if touch:
				message_label.text = "Sealed door. Tap Knock to use a breach charge."
			elif Controls.using_controller:
				message_label.text = "Sealed door. Press X to use a breach charge."
			else:
				message_label.text = "Sealed door. Press F to use a breach charge."
		else:
			message_label.text = "Sealed door. It needs a breach charge."
		return
	if prompting and player.takedown_target == null:
		prompting = false
		message_label.text = shown_line
	if player.takedown_target != null and arrival_timer <= 0.0:
		prompting = true
		if Controls.wants_touch_controls() and not Controls.using_controller:
			message_label.text = "Soldier walking away. Tap Knock to knock him out."
		else:
			message_label.text = "Soldier walking away. Press %s to knock him out." % _knock_hint()


func _near_ring() -> bool:
	for ring in get_tree().get_nodes_in_group("grapple_anchor"):
		var d: Vector2 = ring.global_position - player.global_position
		if ring.enabled and not ring.hangs and absf(d.x) < 140.0 and d.y < -150.0 and d.y > -600.0:
			if not player.grapple._blocked(player.global_position, ring.global_position):
				return true
	return false


func _knock_hint() -> String:
	if Controls.wants_touch_controls() and not Controls.using_controller:
		return "Knock"
	if Controls.using_controller:
		return "X"
	return "F"


func _refresh_status() -> void:
	if won:
		return
	var gate := "Blast door sealed" if not door_open else "Blast door open"
	if pass_taken:
		gate = "Lobby open"
	elif key_taken:
		gate = "Lobby sealed"
	elif release_taken:
		gate = "Road sealed"
	elif crew_found:
		gate = "Walk-out sealed"
	var lock := _active_lock()
	if not lock.is_empty():
		gate = {"winch": "Creek gate shut", "sluice": "Yard gate chained", "checkpoint": "Checkpoint shut", "valve": "Alley gate chained", "breaker": "Server stair chained", "override": "Extract locked"}[lock["id"]]
	status_label.text = "Iron Guard ahead: %d    %s" % [remaining, gate]
	if player.charges > 0:
		status_label.text += "    Charges: %d" % player.charges


func take_pass() -> void:
	if pass_taken:
		return
	pass_taken = true
	var gate := get_node_or_null("LobbyGate")
	if gate and gate.has_method("open_gate"):
		gate.open_gate()
	mission_step = -1
	_refresh_status()
	_refresh_mission()
	save_rescue()
	_mark_checkpoint()


func take_key() -> void:
	if key_taken:
		return
	key_taken = true
	var gate := get_node_or_null("RoadGate")
	if gate and gate.has_method("open_gate"):
		gate.open_gate()
	mission_step = -1
	_refresh_status()
	_refresh_mission()
	save_rescue()
	_mark_checkpoint()


func take_release() -> void:
	if release_taken:
		return
	release_taken = true
	$Level/Geometry/Depths.open_control()
	var gate := get_node_or_null("WalkGate")
	if gate and gate.has_method("open_gate"):
		gate.open_gate()
	mission_step = -1
	_refresh_status()
	_refresh_mission()
	show_note("Gate release taken. The walk-out gate and the hatch up to Records are open.")
	arrival_timer = 5.0
	save_rescue()
	_mark_checkpoint()


func save_rescue(force: bool = false) -> bool:
	if player.dead or leaving:
		return false
	if not SaveGame.autosaves() and not force:
		return false
	return SaveGame.write_save(_snapshot())


func _snapshot() -> Dictionary:
	var gone: Array = []
	for path in _saved_nodes() + spawned:
		var node := get_node_or_null(path)
		if node == null or node.is_queued_for_deletion():
			gone.append(path)
	var map := get_node_or_null("HUD/Map")
	var visited := {}
	if map:
		visited = map.visited.duplicate()
	return {
		"max_health": player.max_health,
		"locks": locks.duplicate(),
		"x": player.global_position.x,
		"y": player.global_position.y,
		"health": player.health,
		"weapon_id": player.weapon_id,
		"unlocked": player.unlocked.duplicate(),
		"ammo": player.ammo.duplicate(),
		"facing": player.facing,
		"charges": player.charges,
		"guide_shown": guide.shown if guide else false,
		"guide_choice_saved": true,
		"goal_shown": goal_shown,
		"door_open": door_open,
		"crew_found": crew_found,
		"release_taken": release_taken,
		"key_taken": key_taken,
		"pass_taken": pass_taken,
		"gone": gone,
		"visited": visited,
		"played": played,
		"won": won,
	}


func load_rescue(data: Dictionary = {}) -> void:
	if data.is_empty():
		data = SaveGame.read_save()
	if data.is_empty():
		return
	player.global_position = Vector2(float(data.get("x", 280.0)), float(data.get("y", 1240.0)))
	player.max_health = int(data.get("max_health", player.MAX_HEALTH))
	player.health = int(data.get("health", player.max_health))
	locks = (data.get("locks", {}) as Dictionary).duplicate()
	if locks.get("grapple", false):
		_give_grapple()
		var tool_node := get_node_or_null("Grapple")
		if tool_node:
			tool_node.queue_free()
	played = float(data.get("played", 0.0))
	won = bool(data.get("won", false))
	if won:
		status_label.text = "Route clear. Crew extracted."
	player.facing = float(data.get("facing", 1.0))
	player.charges = int(data.get("charges", 0))
	if guide:
		if bool(data.get("guide_choice_saved", false)):
			guide.shown = bool(data.get("guide_shown", false))
		else:
			guide.shown = false
		guide.visible = guide.shown
	goal_shown = bool(data.get("goal_shown", false))
	_apply_goal_visibility()
	_refresh_status()
	var unlocked: Dictionary = data.get("unlocked", {})
	for weapon_id in unlocked:
		player.unlocked[weapon_id] = bool(unlocked[weapon_id])
	var ammo: Dictionary = data.get("ammo", {})
	for weapon_id in ammo:
		player.ammo[weapon_id] = int(ammo[weapon_id])
	player.weapon_id = str(data.get("weapon_id", "pistol"))
	player.health_changed.emit(player.health, player.max_health)
	player._emit_weapon()

	door_open = bool(data.get("door_open", false))
	crew_found = bool(data.get("crew_found", false))
	release_taken = bool(data.get("release_taken", false))
	key_taken = bool(data.get("key_taken", false))
	pass_taken = bool(data.get("pass_taken", false))
	for lock in Rooms.LOCKS:
		# A save from before these locks existed keeps every gate it already passed.
		if player.global_position.x > lock["gate_x"] or (lock["id"] == "winch" and key_taken) or (lock["id"] == "checkpoint" and pass_taken) or (lock["id"] == "sluice" and (pass_taken or locks.get("checkpoint", false))) or (lock["id"] == "valve" and pass_taken) or (lock["id"] == "breaker" and locks.get("override", false)):
			locks[lock["id"]] = true
		if locks.get(lock["id"], false):
			for path in [lock["gate"], lock.get("high", ""), lock.get("wall", ""), "Pickups/" + lock["pickup"]]:
				if path == "":
					continue
				var node := _lock_piece(path)
				if node:
					node.queue_free()
	var legacy := not data.has("locks")
	for path in data.get("gone", []):
		# Older saves list some of these names as gone before the items existed.
		if legacy and spawned.has(str(path)):
			continue
		var node := get_node_or_null(str(path))
		if node:
			node.queue_free()
	if door_open and get_node_or_null("Door"):
		door.queue_free()
	if release_taken:
		$Level/Geometry/Depths.open_control()
		var gate := get_node_or_null("WalkGate")
		if gate:
			gate.queue_free()
	if key_taken:
		var road := get_node_or_null("RoadGate")
		if road:
			road.queue_free()
	if pass_taken:
		var lobby := get_node_or_null("LobbyGate")
		if lobby:
			lobby.queue_free()
	if crew_found:
		var label := get_node_or_null("Crew/CrewLabel") as Label
		if label:
			label.text = "CREW HOLDING HERE"
	var map := get_node_or_null("HUD/Map")
	if map:
		var visited: Dictionary = data.get("visited", {})
		for room in visited:
			map.visited[room] = bool(visited[room])
	remaining = 0
	for enemy in enemies.get_children():
		if is_instance_valid(enemy) and not enemy.is_queued_for_deletion():
			remaining += 1
	continued = true
	mission_step = -1
	_refresh_status()
	_refresh_mission()
	message_label.text = "Rescue continued."
	arrival_timer = 3.0
	var room := Rooms.room_at(player.global_position)
	Sfx.set_place(_place_name(player.global_position), room.get("sound", ""))
	place_index = _place_index(_place_name(player.global_position))
	room_id = room["id"]
	_update_camera(0.0, true)
	player.camera.reset_smoothing()
	checkpoint = _snapshot()


func _saved_nodes() -> Array[String]:
	return [
		"Pickups/SMG",
		"Pickups/Scatter",
		"Pickups/SMGAmmo",
		"Pickups/ScatterAmmo",
		"Pickups/ArmoryAmmo",
		"Pickups/Release",
		"Pickups/Key",
		"Pickups/Pass",
		"Pickups/WoodsAmmo",
		"Pickups/CabinAmmo",
		"Pickups/RoadAmmo",
		"Pickups/AlleyAmmo",
		"Pickups/OfficeAmmo",
		"Pickups/CreekAmmo",
		"Pickups/YardAmmo",
		"Pickups/CityAmmo",
		"Pickups/OverlookAmmo",
		"Pickups/ShedAmmo",
		"Pickups/RecordsAmmo",
		"Pickups/BarracksAmmo",
		"Pickups/CellsAmmo",
		"Pickups/SurveyAmmo",
		"Pickups/GalleryAmmo",
		"Pickups/RadioAmmo",
		"Pickups/FilesAmmo",
		"BarracksCharge",
		"CellsCharge",
		"SurveySeal",
		"GallerySeal",
		"RadioSeal",
		"FilesSeal",
		"Medkit",
		"StoresMedkit",
		"TunnelMedkit",
		"ArmoryMedkit",
		"WoodsMedkit",
		"CreekMedkit",
		"CabinMedkit",
		"RoadMedkit",
		"CityMedkit",
		"AlleyMedkit",
		"OfficeMedkit",
		"ExtractMedkit",
		"CacheSeal",
		"TunnelSeal",
		"Door",
		"WalkGate",
		"RoadGate",
		"LobbyGate",
		"Enemies/MouthA",
		"Enemies/MouthB",
		"Enemies/Balcony",
		"Enemies/RifleA",
		"Enemies/RifleB",
		"Enemies/RifleC",
		"Enemies/RifleD",
		"Enemies/Sentry",
		"Enemies/DroneA",
		"Enemies/DroneB",
		"Enemies/DroneC",
		"Enemies/RifleF",
		"Enemies/ShieldA",
		"Enemies/ShieldB",
		"Enemies/StationRifle",
		"Enemies/HoldingShield",
		"Enemies/HoldingRifle",
		"Enemies/RecordsRifle",
		"Enemies/RecordsShield",
		"Enemies/RecordsDrone",
		"Enemies/WalkRifle",
		"Enemies/WalkShield",
		"Enemies/TreeRifle",
		"Enemies/TreeShield",
		"Enemies/WoodsRifle",
		"Enemies/WoodsShield",
		"Enemies/WoodsDrone",
		"Enemies/TrailRifle",
		"Enemies/CreekRifle",
		"Enemies/CreekShield",
		"Enemies/CreekDrone",
		"Enemies/CabinRifle",
		"Enemies/RoadSentry",
		"Enemies/RoadRifle",
		"Enemies/RoadShield",
		"Enemies/RoadDrone",
		"Enemies/YardRifle",
		"Enemies/YardShield",
		"Enemies/YardDrone",
		"Enemies/PickupRifle",
		"Enemies/PickupShield",
		"Enemies/OutskirtsShield",
		"Enemies/OutskirtsRifle",
		"Enemies/CityRifle",
		"Enemies/CityShield",
		"Enemies/StreetRifle",
		"Enemies/CityDrone",
		"Enemies/AlleyRifle",
		"Enemies/AlleyShield",
		"Enemies/EscapeRifle",
		"Enemies/LobbySentry",
		"Enemies/LobbyShield",
		"Enemies/LobbyRifle",
		"Enemies/OfficeRifle",
		"Enemies/OfficeShield",
		"Enemies/OfficeDrone",
		"Enemies/ExtractRifle",
		"Enemies/ExtractShield",
		"Enemies/OverlookRifle",
		"Enemies/OverlookShield",
		"Enemies/ShedRifle",
		"Enemies/ShedDrone",
		"Enemies/RecordsGuard",
		"Enemies/TrailShield",
		"Enemies/StreetShield",
		"Enemies/ExtractDrone",
		"Enemies/BarracksRifle",
		"Enemies/CellsShield",
	]


func show_note(text: String) -> void:
	if won or player.dead:
		return
	message_label.text = text
	arrival_timer = 3.2


func _pulse_beacon(delta: float) -> void:
	var beacon := get_node_or_null("Beacon/Glow")
	if beacon == null:
		return
	beacon_time += delta
	var pulse := 0.55 + sin(beacon_time * 4.0) * 0.35
	beacon.modulate = Color(1.0, 0.86, 0.45, pulse)
