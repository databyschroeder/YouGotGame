extends Node

const PATHS := {
	"shot_pistol": "res://assets/sfx/shot_pistol.wav",
	"shot_smg": "res://assets/sfx/shot_smg.wav",
	"shot_scatter": "res://assets/sfx/shot_scatter.wav",
	"shot_enemy": "res://assets/sfx/shot_enemy.wav",
	"hit": "res://assets/sfx/hit.wav",
	"hurt": "res://assets/sfx/hurt.wav",
	"down": "res://assets/sfx/down.wav",
	"door_hit": "res://assets/sfx/door_hit.wav",
	"door_open": "res://assets/sfx/door_open.wav",
	"rock_hit": "res://assets/sfx/rock_hit.wav",
	"rock_break": "res://assets/sfx/rock_break.wav",
	"gate_open": "res://assets/sfx/gate_open.wav",
	"pickup": "res://assets/sfx/pickup.wav",
	"medkit": "res://assets/sfx/medkit.wav",
	"cave": "res://assets/sfx/cave.wav",
	"station": "res://assets/sfx/station.wav",
}

var streams := {}
var players: Array[AudioStreamPlayer] = []
var ambient: AudioStreamPlayer
var ambient_name := ""
var last_played := ""


func _ready() -> void:
	for i in 10:
		var player := AudioStreamPlayer.new()
		player.bus = "Master"
		add_child(player)
		players.append(player)
	ambient = AudioStreamPlayer.new()
	ambient.bus = "Master"
	ambient.volume_db = -12.0
	add_child(ambient)
	for key in PATHS:
		streams[key] = _load_stream(PATHS[key], key == "cave" or key == "station")


func play(sound_name: String, volume_db: float = 0.0) -> void:
	var stream: AudioStream = streams.get(sound_name)
	if stream == null:
		return
	last_played = sound_name
	for player in players:
		if not player.playing:
			player.stream = stream
			player.volume_db = volume_db
			player.play()
			return
	players[0].stream = stream
	players[0].volume_db = volume_db
	players[0].play()


func play_shot(weapon_id: String) -> void:
	play("shot_%s" % weapon_id, -2.0)


func set_place(place: String) -> void:
	var next := "station" if place in ["Command Complex", "Station Hall", "Stores", "Holding", "Records", "Armory", "Walk-out"] else "cave"
	if next == ambient_name and ambient.playing:
		return
	var stream: AudioStream = streams.get(next)
	if stream == null:
		return
	ambient_name = next
	ambient.stream = stream
	ambient.play()


func _load_stream(path: String, loop: bool) -> AudioStream:
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path)
	if stream == null:
		stream = AudioStreamWAV.load_from_file(ProjectSettings.globalize_path(path))
	if stream is AudioStreamWAV and loop:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
	return stream
