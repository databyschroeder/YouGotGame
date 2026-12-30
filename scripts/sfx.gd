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
	"woods": "res://assets/sfx/woods.wav",
	"city": "res://assets/sfx/city.wav",
}

const AMBIENT_DB := -12.0
const AMBIENT_FADE := 1.6

var streams := {}
var players: Array[AudioStreamPlayer] = []
var ambient: AudioStreamPlayer
var ambient_fade: AudioStreamPlayer
var ambient_name := ""
var last_played := ""
var ambient_mix := 1.0


func _ready() -> void:
	for i in 10:
		var player := AudioStreamPlayer.new()
		player.bus = "Master"
		add_child(player)
		players.append(player)
	ambient = AudioStreamPlayer.new()
	ambient.bus = "Master"
	ambient.volume_db = AMBIENT_DB
	add_child(ambient)
	ambient_fade = AudioStreamPlayer.new()
	ambient_fade.bus = "Master"
	ambient_fade.volume_db = -80.0
	add_child(ambient_fade)
	streams["grapple"] = _make_zip()
	for key in PATHS:
		streams[key] = _load_stream(PATHS[key], key == "cave" or key == "station" or key == "woods" or key == "city")


# A short rising whir with a click at the end, made here so it needs no file.
func _make_zip() -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * 0.32)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in count:
		var t := float(i) / count
		phase += TAU * lerpf(180.0, 900.0, t * t) / rate
		var env := minf(t * 12.0, 1.0) * (1.0 - t)
		var s := (sin(phase) * 0.5 + sin(phase * 2.01) * 0.2 + rng.randf_range(-0.25, 0.25)) * env
		if t < 0.06:
			s += rng.randf_range(-0.6, 0.6) * (1.0 - t / 0.06)
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 20000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav


func _process(delta: float) -> void:
	if ambient_mix >= 1.0:
		return
	ambient_mix = minf(1.0, ambient_mix + delta / AMBIENT_FADE)
	ambient.volume_db = lerpf(-36.0, AMBIENT_DB, ambient_mix)
	if ambient_fade.playing:
		ambient_fade.volume_db = lerpf(AMBIENT_DB, -48.0, ambient_mix)
		if ambient_mix >= 1.0:
			ambient_fade.stop()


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


func set_place(place: String, forced: String = "") -> void:
	var next := "cave"
	if forced != "":
		next = forced
	elif place in ["Cells"]:
		next = "station"
	elif place in ["Creek Overlook", "Yard Shed"]:
		next = "woods"
	elif place == "Office Records":
		next = "station"
	elif place in ["Command Complex", "Station Hall", "Stores", "Holding", "Records", "Armory", "Walk-out", "Service Passage", "Return Passage"]:
		next = "station"
	elif place in ["Tree Line", "Woods Trail", "High Trail", "Creek", "Ranger Cabin", "Logging Road", "Timber Yard", "Outskirts"]:
		next = "woods"
	elif place in ["City Street", "Alley", "Fire Escape"]:
		next = "city"
	elif place in ["Lobby", "Offices", "Extract"]:
		next = "station"
	if next == ambient_name and ambient.playing:
		return
	var stream: AudioStream = streams.get(next)
	if stream == null:
		return
	if ambient.playing and ambient_name != "":
		var previous := ambient
		ambient = ambient_fade
		ambient_fade = previous
		ambient_mix = 0.0
		ambient.volume_db = -36.0
	else:
		ambient_mix = 1.0
		ambient.volume_db = AMBIENT_DB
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
