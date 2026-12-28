extends Node2D

const PLACES := [
	{"name": "Cave Mouth", "x1": 1280.0, "arrival": ""},
	{"name": "Waterfall Cavern", "x1": 2560.0, "arrival": "The cave mouth opens into the Waterfall Cavern."},
	{"name": "Deep Tunnels", "x1": 3840.0, "arrival": "The falls close behind you. These are the Deep Tunnels."},
	{"name": "Command Complex", "x1": 4332.0, "arrival": "Cut rock gives way to steel. This is the Command Complex."},
	{"name": "Station Hall", "x1": 5600.0, "arrival": "The blast door opens into the station hall. The crew is held deeper in."},
	{"name": "Holding", "x1": 7680.0, "arrival": "This is the holding room. The station crew is here."},
]

const MISSION := [
	"Mission: Reach the crew beacon. The station crew called from the cavern.",
	"Beacon found. The crew was taken deeper. Climb the falls and take the SMG.",
	"SMG recovered. The high rock runs on above the path. The blast door needs the Scatter Gun.",
	"Scatter Gun ready. Break the blast door. The same gun opens the locked medkit at the cave mouth.",
	"Door is down. The crew is held deeper in the station. Stores are above. A service passage runs back to the tunnels.",
	"The crew is with you. Walk them out to the green exit.",
	"The crew is clear of the mountain.",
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

var remaining := 0
var door_open := false
var crew_found := false
var won := false
var mission_step := -1
var beacon_time := 0.0
var place_index := 0
var arrival_timer := 0.0


func _ready() -> void:
	remaining = enemies.get_child_count()
	for enemy in enemies.get_children():
		if enemy.has_signal("died"):
			enemy.died.connect(_on_enemy_died)
	player.health_changed.connect(_on_health_changed)
	player.weapon_changed.connect(_on_weapon_changed)
	player.died.connect(_on_player_died)
	door.opened.connect(_on_door_opened)
	exit_zone.body_entered.connect(_on_exit_entered)
	_on_health_changed(player.health, player.MAX_HEALTH)
	_on_weapon_changed(player.weapon_id, player.ammo[player.weapon_id])
	phase_label.text = "Rescue"
	_refresh_status()
	_refresh_mission()


func _process(delta: float) -> void:
	hint_label.text = Controls.hint_text()
	_update_place()
	_pulse_beacon(delta)
	_watch_crew()
	if player.dead:
		return
	if arrival_timer > 0.0:
		arrival_timer = maxf(arrival_timer - delta, 0.0)
		if arrival_timer == 0.0:
			mission_step = -1
			_refresh_mission()
		return
	_refresh_mission()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


func _on_enemy_died() -> void:
	remaining = max(remaining - 1, 0)
	_refresh_status()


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
	status_label.text = "You were dropped. Press restart."
	message_label.text = "The crew is still inside. Restart from the cave mouth."


func _on_door_opened() -> void:
	door_open = true
	_refresh_status()
	_refresh_mission()


func _on_exit_entered(body: Node) -> void:
	if won or not body.is_in_group("player"):
		return
	if not door_open:
		message_label.text = "The crew is behind the blast door. The Scatter Gun breaks it."
		return
	if not crew_found:
		message_label.text = "The crew is still held deeper in the station."
		return
	won = true
	status_label.text = "Crew extracted."
	_refresh_mission()


func _refresh_mission() -> void:
	var step := _mission_step()
	if step == mission_step:
		return
	mission_step = step
	arrival_timer = 0.0
	message_label.text = MISSION[step]


func _mission_step() -> int:
	if won:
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
	var place := _place_name(player.global_position)
	location_label.text = place
	var index := _place_index(place)
	if index == place_index:
		return
	place_index = index
	var arrival := _arrival_for(place)
	if arrival == "" or player.dead:
		return
	message_label.text = arrival
	arrival_timer = 4.0


func _place_name(pos: Vector2) -> String:
	if pos.y < 860.0 and pos.x >= 2960.0 and pos.x <= 5160.0:
		return "Service Passage"
	if pos.y < 1020.0 and pos.x >= 5080.0 and pos.x <= 5600.0:
		return "Stores"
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
		"Holding":
			return "This is the holding room. The station crew is here."
	return ""


func _watch_crew() -> void:
	if crew_found or not door_open or player.dead:
		return
	if player.global_position.x > 5960.0:
		crew_found = true
		mission_step = -1
		_refresh_mission()


func _refresh_status() -> void:
	if won:
		return
	var gate := "Blast door sealed" if not door_open else "Blast door open"
	status_label.text = "Iron Guard ahead: %d    %s" % [remaining, gate]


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
