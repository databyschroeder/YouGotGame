extends RefCounted

# Every room on the map. Upper rooms come first so they win over the floor room below.
# id stays stable for saves. rect is in world pixels. row is the map row: 0 top, 1 upper, 2 middle, 3 floor.

const Depths := preload("res://scripts/depths_map.gd")
const Culvert := preload("res://scripts/culvert_map.gd")
const Drain := preload("res://scripts/drain_map.gd")
const Basement := preload("res://scripts/basement_map.gd")

const UPPER := [
	# Mountain
	{"id": "Survey", "name": "Survey Room", "rect": Rect2(36, 960, 130, 130), "row": 2, "cache": true},
	{"id": "Gallery", "name": "Falls Gallery", "rect": Rect2(1400, 790, 300, 120), "row": 2, "cache": true},
	{"id": "Radio", "name": "Radio Room", "rect": Rect2(3900, 800, 280, 110), "row": 2, "cache": true},
	{"id": "Files", "name": "File Room", "rect": Rect2(7840, 790, 280, 120), "row": 2, "cache": true},
	{"id": "Barracks", "name": "Barracks", "rect": Rect2(3040, 790, 480, 120), "row": 2},
	{"id": "Cells", "name": "Cells", "rect": Rect2(6440, 960, 520, 150), "row": 2},
	{"id": "Armory", "name": "Armory", "rect": Rect2(8220, 820, 620, 200), "row": 2},
	{"id": "Return", "name": "Return Passage", "rect": Rect2(5820, 500, 3380, 200), "row": 1},
	{"id": "Stores", "name": "Stores", "rect": Rect2(5080, 820, 500, 200), "row": 2},
	{"id": "Passage", "name": "Service Passage", "rect": Rect2(2960, 620, 2200, 170), "row": 1},
	# Woods
	{"id": "Hide", "name": "Hunter's Blind", "rect": Rect2(10440, 800, 320, 170), "row": 2, "cache": true, "sound": "woods"},
	{"id": "Lookout", "name": "Fire Lookout", "rect": Rect2(10860, 200, 620, 170), "row": 0, "sound": "woods", "arrival": "The fire lookout. The winch handle for the creek gate is up here."},
	{"id": "Perch", "name": "Lookout Base", "rect": Rect2(10860, 400, 640, 210), "row": 1, "sound": "woods"},
	{"id": "Canopy", "name": "Canopy Walk", "rect": Rect2(11500, 400, 1200, 210), "row": 1, "sound": "woods", "arrival": "The canopy walk runs back west to the fire lookout."},
	{"id": "Poacher", "name": "Poacher's Cache", "rect": Rect2(12820, 420, 320, 190), "row": 1, "cache": true, "sound": "woods"},
	{"id": "Ridge", "name": "Ridge Walk", "rect": Rect2(13200, 400, 940, 210), "row": 1, "sound": "woods", "arrival": "A ridge walk above the creek."},
	{"id": "Overlook", "name": "Creek Overlook", "rect": Rect2(13140, 700, 500, 220), "row": 2},
	{"id": "Porch", "name": "Cabin Porch", "rect": Rect2(14700, 800, 560, 220), "row": 2},
	{"id": "Trail", "name": "High Trail", "rect": Rect2(11600, 880, 2700, 240), "row": 2},
	# Road
	{"id": "Deck", "name": "Smuggler's Hold", "rect": Rect2(16010, 720, 280, 190), "row": 2, "cache": true, "sound": "woods"},
	{"id": "Signal", "name": "Signal Cab", "rect": Rect2(19240, 200, 520, 170), "row": 0, "sound": "woods", "arrival": "The signal cab. The checkpoint pass is here."},
	{"id": "Catwalk", "name": "Sawmill Catwalk", "rect": Rect2(16680, 400, 1020, 210), "row": 1, "sound": "woods", "arrival": "The sawmill catwalk. Follow it east toward the signal tower."},
	{"id": "Mill", "name": "Mill Loft", "rect": Rect2(17700, 400, 900, 210), "row": 1, "sound": "woods", "arrival": "The mill loft. The Guard stores supplies up here."},
	{"id": "Gantry", "name": "Signal Gantry", "rect": Rect2(18600, 400, 1200, 210), "row": 1, "sound": "woods"},
	{"id": "Tower", "name": "Water Tower", "rect": Rect2(19880, 420, 340, 190), "row": 1, "cache": true, "sound": "woods"},
	{"id": "Shed", "name": "Yard Shed", "rect": Rect2(18040, 700, 460, 220), "row": 2},
	# City
	{"id": "Roof", "name": "Rooftops", "rect": Rect2(21100, 400, 1300, 210), "row": 1, "sound": "city", "arrival": "The rooftops run over the street toward the alley."},
	{"id": "Stash", "name": "Rooftop Stash", "rect": Rect2(23440, 460, 370, 190), "row": 1, "cache": true, "sound": "city"},
	{"id": "Escape", "name": "Fire Escape", "rect": Rect2(22520, 820, 620, 220), "row": 2},
	# Building
	{"id": "Server", "name": "Server Room", "rect": Rect2(25260, 160, 1160, 190), "row": 0, "sound": "station", "arrival": "The server room. The security override is at the west end."},
	{"id": "Loft", "name": "Supply Closet", "rect": Rect2(26960, 180, 400, 170), "row": 0, "cache": true, "sound": "station"},
	{"id": "Security", "name": "Security Office", "rect": Rect2(24500, 400, 800, 210), "row": 1, "sound": "station", "arrival": "The security office. Supplies are kept here."},
	{"id": "Briefing", "name": "Briefing Room", "rect": Rect2(25300, 400, 1200, 210), "row": 1, "sound": "station", "arrival": "The briefing room. Stairs lead up to the server room."},
	{"id": "Vault", "name": "Records Vault", "rect": Rect2(26500, 400, 1100, 210), "row": 1, "sound": "station", "arrival": "The records vault."},
	{"id": "Mezz", "name": "Mezzanine", "rect": Rect2(24640, 820, 760, 220), "row": 2, "sound": "station"},
	{"id": "Archive", "name": "Office Records", "rect": Rect2(27160, 740, 240, 180), "row": 2},
]

const FLOOR := [
	{"id": "Cave", "name": "Cave Mouth", "x0": 0.0, "x1": 1280.0},
	{"id": "Falls", "name": "Waterfall Cavern", "x0": 1280.0, "x1": 2560.0},
	{"id": "Tunnels", "name": "Deep Tunnels", "x0": 2560.0, "x1": 3840.0},
	{"id": "Command", "name": "Command Complex", "x0": 3840.0, "x1": 4332.0},
	{"id": "Station", "name": "Station Hall", "x0": 4332.0, "x1": 5600.0},
	{"id": "Holding", "name": "Holding", "x0": 5600.0, "x1": 7680.0},
	{"id": "Records", "name": "Records", "x0": 7680.0, "x1": 9200.0},
	{"id": "Walk-out", "name": "Walk-out", "x0": 9200.0, "x1": 10240.0},
	{"id": "Tree", "name": "Tree Line", "x0": 10240.0, "x1": 11520.0},
	{"id": "Woods", "name": "Woods Trail", "x0": 11520.0, "x1": 12800.0},
	{"id": "Creek", "name": "Creek", "x0": 12800.0, "x1": 14336.0},
	{"id": "Cabin", "name": "Ranger Cabin", "x0": 14336.0, "x1": 15616.0},
	{"id": "Road", "name": "Logging Road", "x0": 15616.0, "x1": 17152.0},
	{"id": "Yard", "name": "Timber Yard", "x0": 17152.0, "x1": 18688.0},
	{"id": "Edge", "name": "Outskirts", "x0": 18688.0, "x1": 20480.0},
	{"id": "Street", "name": "City Street", "x0": 20480.0, "x1": 22272.0},
	{"id": "Alley", "name": "Alley", "x0": 22272.0, "x1": 24064.0},
	{"id": "Lobby", "name": "Lobby", "x0": 24064.0, "x1": 25856.0},
	{"id": "Office", "name": "Offices", "x0": 25856.0, "x1": 27648.0},
	{"id": "Extract", "name": "Extract", "x0": 27648.0, "x1": 29440.0},
]

const REGIONS := [
	{"name": "Mountain", "x0": 0.0, "x1": 10240.0, "color": Color(0.36, 0.42, 0.46)},
	{"name": "Woods", "x0": 10240.0, "x1": 20480.0, "color": Color(0.34, 0.46, 0.30)},
	{"name": "City and building", "x0": 20480.0, "x1": 29440.0, "color": Color(0.46, 0.40, 0.34)},
]

# Locks past the mountain. Each pickup opens one gate. path runs from the floor to the pickup.
const LOCKS := [
	{
		"id": "winch", "step": 7, "gate": "CreekGate", "gate_x": 12740.0,
		"pickup": "Winch", "at": Vector2(10960, 324), "caption": "WINCH HANDLE",
		"need": "Needs the winch handle.", "short": "winch handle",
		"goal": "Get the winch handle in the fire lookout",
		"line": "The creek gate is winched shut. Climb to the canopy walk and head west to the fire lookout.",
		"done": "Winch handle taken. The creek gate is open.",
		"path": [Vector2(12530, 1240), Vector2(12530, 560), Vector2(11330, 560), Vector2(11330, 320), Vector2(10960, 320)],
	},
	{
		"id": "checkpoint", "step": 8, "gate": "CheckpointGate", "gate_x": 20340.0,
		"pickup": "CheckpointPass", "at": Vector2(19660, 324), "caption": "CHECKPOINT PASS",
		"need": "Needs the checkpoint pass.", "short": "checkpoint pass",
		"goal": "Get the checkpoint pass in the signal cab",
		"line": "A checkpoint blocks the city. Climb the sawmill and cross east to the signal tower.",
		"done": "Checkpoint pass taken. The way into the city is open.",
		"path": [Vector2(16850, 1240), Vector2(16850, 560), Vector2(19390, 560), Vector2(19390, 320), Vector2(19660, 320)],
	},
	{
		"id": "sluice", "step": 12, "gate": "YardGate", "high": "YardChain", "wall": "YardWall", "gate_x": 17600.0,
		"pickup": "Sluice", "at": Vector2(18840, 2760), "caption": "SLUICE WHEEL",
		"need": "Needs the sluice wheel.", "short": "sluice wheel",
		"goal": "Get the sluice wheel in the culvert under the logging road",
		"line": "The timber yard gate is chained. A hatch on the logging road drops into the culvert.",
		"done": "Sluice wheel taken. The timber yard gate is open.",
		"path": [Vector2(16440, 1240), Vector2(16440, 2000), Vector2(17420, 2000), Vector2(17940, 2000), Vector2(18600, 2000), Vector2(18600, 2760), Vector2(18840, 2760)],
	},
	{
		"id": "valve", "step": 13, "gate": "AlleyGate", "gate_x": 22480.0,
		"pickup": "Valve", "at": Vector2(23240, 2760), "caption": "DRAIN VALVE",
		"need": "Needs the drain valve.", "short": "drain valve",
		"goal": "Get the drain valve in the storm drain under the city",
		"line": "The alley gate is chained. A hatch on the city street drops into the storm drain.",
		"done": "Drain valve taken. The alley gate is open.",
		"path": [Vector2(20720, 1240), Vector2(20720, 2000), Vector2(21580, 2000), Vector2(22100, 2000), Vector2(22680, 2000), Vector2(22680, 2760), Vector2(23240, 2760)],
	},
	{
		"id": "breaker", "step": 14, "gate": "StairGate", "wall": "StairWall", "low": true, "gate_x": 25440.0,
		"pickup": "Breaker", "at": Vector2(27240, 2760), "caption": "PLANT BREAKER",
		"need": "Needs the plant breaker.", "short": "plant breaker",
		"goal": "Get the plant breaker in the basement under the building",
		"line": "The stair to the server room is chained. A hatch in the lobby drops into the basement.",
		"done": "Plant breaker taken. The server stair is open.",
		"path": [Vector2(24560, 1240), Vector2(24560, 2000), Vector2(25260, 2000), Vector2(25780, 2000), Vector2(26420, 2000), Vector2(26420, 2760), Vector2(27240, 2760)],
	},
	{
		"id": "override", "step": 10, "gate": "SecurityGate", "gate_x": 27740.0,
		"pickup": "Override", "at": Vector2(25380, 304), "caption": "SECURITY OVERRIDE",
		"need": "Needs the security override.", "short": "security override",
		"goal": "Get the security override in the server room",
		"line": "The extract is locked down. Take the stairs up to the server room for the override.",
		"done": "Security override taken. The extract is open.",
		"path": [Vector2(25590, 1240), Vector2(25590, 560), Vector2(26230, 560), Vector2(26230, 300), Vector2(25380, 300)],
	},
]


static func room_at(pos: Vector2) -> Dictionary:
	for room in Depths.ROOMS:
		if (room["rect"] as Rect2).has_point(pos):
			return room
	for room in Culvert.ROOMS:
		if (room["rect"] as Rect2).has_point(pos):
			return room
	for room in Drain.ROOMS:
		if (room["rect"] as Rect2).has_point(pos):
			return room
	for room in Basement.ROOMS:
		if (room["rect"] as Rect2).has_point(pos):
			return room
	if Depths.below(pos):
		return _nearest_below(pos)
	for room in UPPER:
		var rect: Rect2 = room["rect"]
		if rect.has_point(pos):
			return room
	for room in FLOOR:
		if pos.x < room["x1"]:
			return room
	return FLOOR[FLOOR.size() - 1]


static func _nearest_below(pos: Vector2) -> Dictionary:
	var rooms: Array = Depths.ROOMS
	if pos.x >= 24064.0:
		rooms = Basement.ROOMS
	elif pos.x >= 20480.0:
		rooms = Drain.ROOMS
	elif pos.x >= 10240.0:
		rooms = Culvert.ROOMS
	var best: Dictionary = rooms[0]
	var best_d := INF
	for room in rooms:
		if room["row"] < 4 or room.get("cache", false):
			continue
		var r: Rect2 = room["rect"]
		var d := pos.distance_to(pos.clamp(r.position, r.end))
		if d < best_d:
			best_d = d
			best = room
	return best


static func side_rooms() -> Array:
	return UPPER + Depths.ROOMS + Culvert.ROOMS + Drain.ROOMS + Basement.ROOMS


static func find(id: String) -> Dictionary:
	for room in side_rooms():
		if room["id"] == id:
			return room
	for room in FLOOR:
		if room["id"] == id:
			return room
	return {}


static func all_rooms() -> Array:
	return FLOOR + side_rooms()


static func span(room: Dictionary) -> Vector2:
	if room.has("rect"):
		var rect: Rect2 = room["rect"]
		return Vector2(rect.position.x, rect.end.x)
	return Vector2(room["x0"], room["x1"])


static func row(room: Dictionary) -> int:
	return int(room.get("row", 3))


static func region_at(x: float) -> Dictionary:
	for region in REGIONS:
		if x < region["x1"]:
			return region
	return REGIONS[REGIONS.size() - 1]


static func lock(id: String) -> Dictionary:
	for entry in LOCKS:
		if entry["id"] == id:
			return entry
	return {}
