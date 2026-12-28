extends Node2D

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

var remaining := 0
var door_open := false
var won := false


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
	_refresh_status()
	message_label.text = "Find the SMG, then the Scatter Gun. The gate only breaks under scatter fire."


func _process(_delta: float) -> void:
	hint_label.text = Controls.hint_text()
	location_label.text = _location_name(player.global_position.x)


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


func _on_player_died() -> void:
	status_label.text = "You were dropped. Press restart."
	message_label.text = "The Iron Guard held the complex. Restart and try the dash."


func _on_door_opened() -> void:
	door_open = true
	message_label.text = "Gate down. Push into the shield hall and reach extraction."
	_refresh_status()


func _on_exit_entered(body: Node) -> void:
	if won or not body.is_in_group("player"):
		return
	if not door_open:
		message_label.text = "Extraction is sealed until the gate is broken."
		return
	won = true
	status_label.text = "Sector clear."
	message_label.text = "You Got Game. Press restart to run it again."


func _location_name(x: float) -> String:
	if x < 1280.0:
		return "Cave Mouth"
	if x < 2560.0:
		return "Waterfall Cavern"
	if x < 3840.0:
		return "Deep Tunnels"
	return "Command Complex"


func _refresh_status() -> void:
	if won:
		return
	var gate := "Gate sealed" if not door_open else "Gate open"
	status_label.text = "Iron Guard left: %d    %s" % [remaining, gate]
