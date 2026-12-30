extends RefCounted

# Layout of the levels under the mountain, and the walking graph the blue path follows there.
# scripts/depths.gd builds the geometry from these numbers.

const SURFACE := 1280.0
const C1 := 1440.0
const F1 := 2040.0
const C2 := 2120.0
const F2 := 2800.0
const C3 := 2880.0
const F3 := 3600.0
const BOTTOM := 3760.0

const ENTRY_X := 7400.0
const EXIT_X := 8660.0
const DRAIN_X := 2900.0
const PUMP_X := 5400.0
const HATCH_HALF := 100.0

# Openings in the surface floor. level.gd cuts the floor around them.
const HATCHES := [[7300.0, 7500.0], [8540.0, 8780.0]]

const GRAPPLE_AT := Vector2(2350, 3564)
const RELEASE_AT := Vector2(8980, 2004)

# Rooms. row continues below the four rows of the surface map.
const ROOMS := [
	# Above the old route, reached only with the grapple.
	{"id": "Smugglers", "name": "Smuggler's Loft", "rect": Rect2(700, 680, 560, 190), "row": 0, "cache": true, "sound": "cave"},
	{"id": "HighFalls", "name": "High Falls", "rect": Rect2(1980, 540, 560, 190), "row": 0, "sound": "cave", "arrival": "A ledge high over the falls. Someone stashed supplies here."},
	{"id": "Watch", "name": "Watch Post", "rect": Rect2(5180, 260, 410, 190), "row": 0, "sound": "station", "arrival": "The watch post over the station hall."},
	{"id": "Warden", "name": "Warden's Office", "rect": Rect2(6440, 150, 960, 190), "row": 0, "cache": true, "sound": "station"},
	# First level down.
	{"id": "DeepCache", "name": "Deep Cache", "rect": Rect2(300, 1800, 660, 250), "row": 4, "cache": true, "sound": "cave"},
	{"id": "Sump", "name": "Sump", "rect": Rect2(960, 1300, 1440, 780), "row": 4, "sound": "cave", "arrival": "The sump. Water from the falls collects here."},
	{"id": "Drain", "name": "Drain", "rect": Rect2(2400, 1300, 1300, 780), "row": 4, "sound": "cave", "check": true, "arrival": "The drain. A grate here leads further down."},
	{"id": "FloodLock", "name": "Flood Lock", "rect": Rect2(3700, 1300, 900, 780), "row": 4, "sound": "station", "check": true, "arrival": "The flood lock. Boot prints in the mud lead west."},
	{"id": "Shop", "name": "Machine Shop", "rect": Rect2(4600, 1300, 1400, 780), "row": 4, "sound": "station", "check": true, "arrival": "The machine shop. The Guard has been searching the benches."},
	{"id": "Lockup", "name": "Lockup", "rect": Rect2(6000, 1300, 1700, 780), "row": 4, "sound": "station", "check": true, "arrival": "The lockup under the holding room. One cell was forced open from inside."},
	{"id": "LowerArchive", "name": "Lower Archive", "rect": Rect2(7700, 1300, 620, 780), "row": 4, "sound": "station", "arrival": "The lower archive. Gate Control is sealed behind the bulkhead."},
	{"id": "GateControl", "name": "Gate Control", "rect": Rect2(8320, 1300, 1280, 780), "row": 4, "sound": "station", "check": true, "arrival": "Gate Control. The release for the walk-out gate is on the console."},
	# Second level down.
	{"id": "Bunker", "name": "Old Bunker", "rect": Rect2(700, 2080, 800, 760), "row": 5, "sound": "station", "arrival": "An old bunker behind the flood wall."},
	{"id": "OldWorks", "name": "Old Works", "rect": Rect2(1500, 2080, 1100, 760), "row": 5, "sound": "station", "arrival": "The old works. A flood wall blocks the west end."},
	{"id": "Turbine", "name": "Turbine Hall", "rect": Rect2(2600, 2080, 1500, 760), "row": 5, "sound": "station", "check": true, "arrival": "The turbine hall. Chalk arrows point east."},
	{"id": "Pumps", "name": "Pump Works", "rect": Rect2(4100, 2080, 1850, 760), "row": 5, "sound": "station", "check": true, "arrival": "The pump works. The trail goes down again."},
	{"id": "Spillway", "name": "Spillway", "rect": Rect2(5950, 2080, 2250, 760), "row": 5, "sound": "cave", "arrival": "The spillway. The far side is too far to jump."},
	{"id": "Lift", "name": "Lift Shaft", "rect": Rect2(8200, 2080, 1400, 760), "row": 5, "sound": "station", "check": true, "arrival": "The lift shaft. The car is gone, but the shaft climbs to Gate Control."},
	# Bottom level.
	{"id": "Grotto", "name": "Flooded Grotto", "rect": Rect2(1000, 2840, 720, 420), "row": 6, "cache": true, "sound": "cave"},
	{"id": "Den", "name": "Engineer's Den", "rect": Rect2(1720, 2840, 1180, 800), "row": 6, "sound": "cave", "check": true, "arrival": "A lamp is still burning. Someone has been hiding here."},
	{"id": "Ore", "name": "Ore Gallery", "rect": Rect2(2900, 2840, 1900, 800), "row": 6, "sound": "cave", "check": true, "arrival": "The old ore gallery. The chalk arrows keep going west."},
	{"id": "Cistern", "name": "Cistern", "rect": Rect2(4800, 2840, 1500, 800), "row": 6, "sound": "cave", "check": true, "arrival": "The cistern, at the bottom of the mountain."},
	{"id": "Chasm", "name": "Spillway Floor", "rect": Rect2(6300, 2840, 1700, 800), "row": 6, "sound": "cave", "arrival": "The floor of the spillway. Steel rings glint far overhead."},
	{"id": "Boiler", "name": "Boiler Room", "rect": Rect2(8000, 2840, 1600, 800), "row": 6, "sound": "station", "arrival": "The boiler room. The Guard keeps a post down here."},
]

# Walking graph. Points are where the hero's middle is.
const NODES := {
	"entry": Vector2(7400, 1240),
	"exit": Vector2(8660, 1240),
	"lockup": Vector2(7400, 2000),
	"archive": Vector2(8100, 2000),
	"shop": Vector2(5300, 2000),
	"floodlock": Vector2(4150, 2000),
	"drain": Vector2(2900, 2000),
	"sump": Vector2(1900, 2000),
	"cache": Vector2(1100, 2000),
	"turbine": Vector2(2900, 2760),
	"works": Vector2(1800, 2760),
	"bunker": Vector2(1300, 2760),
	"hall": Vector2(4100, 2760),
	"pumps": Vector2(5400, 2760),
	"pumps_e": Vector2(5800, 2760),
	"cistern": Vector2(5400, 3560),
	"ore": Vector2(3900, 3560),
	"den": Vector2(2350, 3560),
	"den_w": Vector2(1850, 3560),
	"grotto": Vector2(1600, 3200),
	"chasm": Vector2(6760, 3560),
	"chasm_e": Vector2(7900, 3560),
	"boiler": Vector2(8800, 3560),
	"climb": Vector2(6600, 3160),
	"spill_w": Vector2(6420, 2760),
	"spill_ww": Vector2(6100, 2760),
	"hang1": Vector2(6900, 2700),
	"hang2": Vector2(7300, 2700),
	"spill_e": Vector2(7780, 2760),
	"lift": Vector2(9300, 2760),
	"lift_mid": Vector2(9500, 2380),
	"lift_top": Vector2(9160, 2000),
	"control": Vector2(8980, 2000),
	"exit_low": Vector2(8660, 2000),
}

# [from, to, needs, one way]
const EDGES := [
	["entry", "lockup", "", false],
	["lockup", "archive", "", false],
	["lockup", "shop", "", false],
	["shop", "floodlock", "", false],
	["floodlock", "drain", "", false],
	["drain", "sump", "", false],
	["sump", "cache", "", false],
	["drain", "turbine", "", false],
	["turbine", "works", "", false],
	["works", "bunker", "grapple", false],
	["turbine", "hall", "", false],
	["hall", "pumps", "", false],
	["pumps", "pumps_e", "", false],
	["pumps", "cistern", "", false],
	["cistern", "ore", "", false],
	["ore", "den", "", false],
	["den", "den_w", "", false],
	["den_w", "grotto", "grapple", false],
	["cistern", "chasm", "", false],
	["chasm", "chasm_e", "", false],
	["chasm_e", "boiler", "", false],
	["chasm", "climb", "grapple", false],
	["climb", "spill_w", "grapple", false],
	["pumps_e", "spill_ww", "grapple", false],
	["spill_ww", "spill_w", "", false],
	["spill_w", "hang1", "grapple", false],
	["hang1", "hang2", "grapple", false],
	["hang2", "spill_e", "grapple", false],
	["spill_e", "lift", "", false],
	["lift", "lift_mid", "grapple", false],
	["lift_mid", "lift_top", "grapple", false],
	["lift_top", "lift", "", true],
	["lift_top", "control", "", false],
	["control", "exit_low", "", false],
	["exit_low", "exit", "lift_out", true],
	["exit", "exit_low", "release", true],
	["exit_low", "archive", "release", false],
]


static func below(pos: Vector2) -> bool:
	return pos.y > 1300.0


# The floor of the level the hero is in.
static func floor_under(pos: Vector2) -> float:
	if pos.x > 9240.0 and pos.y > F1 - 120.0 and pos.y < F2:
		return F2
	if pos.x > 6500.0 and pos.x < 7700.0 and pos.y > F2:
		return F3
	for f in [F1, F2, F3]:
		if pos.y < f:
			return f
	return F3


static func nearest(pos: Vector2) -> String:
	var best := ""
	var best_d := INF
	for id in NODES:
		if id == "entry" or id == "exit":
			continue
		var d: Vector2 = NODES[id] - pos
		# Being on another level counts far more than being along the same floor.
		var cost := absf(d.x) + absf(d.y) * 6.0
		if cost < best_d:
			best_d = cost
			best = id
	return best


# Cheapest list of node ids from `start` to any of `goals`.
static func find(start: String, goals: Array, have: Dictionary) -> Array:
	var dist := {start: 0.0}
	var prev := {}
	var open := [start]
	while not open.is_empty():
		open.sort_custom(func(a, b): return dist[a] > dist[b])
		var at: String = open.pop_back()
		if at in goals:
			var out := [at]
			while prev.has(out[0]):
				out.push_front(prev[out[0]])
			return out
		for e in EDGES:
			if e[2] != "" and not have.get(e[2], false):
				continue
			var next := ""
			if e[0] == at:
				next = e[1]
			elif e[1] == at and not e[3]:
				next = e[0]
			if next == "":
				continue
			var cost: float = dist[at] + (NODES[at] as Vector2).distance_to(NODES[next])
			if cost < dist.get(next, INF):
				dist[next] = cost
				prev[next] = at
				if not next in open:
					open.append(next)
	return []
