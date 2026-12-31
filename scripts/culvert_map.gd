extends RefCounted

# Layout of the culvert under the woods, and the walking graph the blue path follows there.

const F1 := 2040.0
const F2 := 2800.0
const C1 := 1440.0
const C2 := 2120.0
const BOTTOM := 2960.0

const WEST := 15600.0
const EAST := 19400.0
const ENTRY_X := 16440.0
const EXIT_X := 17120.0
const SHAFT_X := 18600.0
const GAP0 := 17480.0
const GAP1 := 17880.0
const HATCH_HALF := 100.0

# Openings in the surface floor. level.gd cuts the floor around them.
const HATCHES := [[16340.0, 16540.0], [17020.0, 17220.0]]

const SLUICE_AT := Vector2(18840, 2760)

const ROOMS := [
	{"id": "RoadDrain", "name": "Road Drain", "rect": Rect2(15600, 1440, 1400, 640), "row": 4, "sound": "cave", "check": true, "arrival": "The road drain. A culvert runs east under the logging road."},
	{"id": "Culvert", "name": "Culvert", "rect": Rect2(17000, 1440, 1200, 640), "row": 4, "sound": "cave", "arrival": "The culvert. The far side of the gap is too far to jump."},
	{"id": "Approach", "name": "Pump Approach", "rect": Rect2(18200, 1440, 1200, 640), "row": 4, "sound": "station", "check": true, "arrival": "The pump approach. A shaft drops to the sluice room."},
	{"id": "RootCellar", "name": "Root Cellar", "rect": Rect2(15600, 2120, 2000, 720), "row": 5, "cache": true, "sound": "cave"},
	{"id": "SluiceRoom", "name": "Sluice Room", "rect": Rect2(17600, 2120, 1800, 720), "row": 5, "sound": "station", "check": true, "arrival": "The sluice room. The wheel here opens the timber yard gate."},
]

const NODES := {
	"entry": Vector2(16440, 1240),
	"exit": Vector2(17120, 1240),
	"drain": Vector2(16440, 2000),
	"drain_w": Vector2(15840, 2000),
	"hall": Vector2(17200, 2000),
	"gap_w": Vector2(17420, 2000),
	"gap_e": Vector2(17940, 2000),
	"approach": Vector2(18600, 2000),
	"sluice": Vector2(18840, 2760),
	"cellar": Vector2(16200, 2760),
	"shaft": Vector2(18600, 2760),
}

# [from, to, needs, one way]
const EDGES := [
	["entry", "drain", "", false],
	["drain", "drain_w", "", false],
	["drain", "hall", "", false],
	["hall", "gap_w", "", false],
	["gap_w", "gap_e", "grapple", false],
	["gap_e", "approach", "", false],
	["approach", "shaft", "", false],
	["shaft", "sluice", "", false],
	["shaft", "cellar", "", false],
	["hall", "exit", "", false],
]


static func nearest(pos: Vector2) -> String:
	var best := ""
	var best_d := INF
	for id in NODES:
		if id == "entry" or id == "exit":
			continue
		var d: Vector2 = NODES[id] - pos
		var cost := absf(d.x) + absf(d.y) * 6.0
		if cost < best_d:
			best_d = cost
			best = id
	return best


static func floor_under(pos: Vector2) -> float:
	return F2 if pos.y > F1 - 80.0 else F1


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
