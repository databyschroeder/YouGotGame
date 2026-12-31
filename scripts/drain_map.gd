extends RefCounted

# Layout of the storm drain under the city, and the walking graph the blue path follows there.

const F1 := 2040.0
const F2 := 2800.0
const C1 := 1440.0
const C2 := 2120.0
const BOTTOM := 2960.0

const WEST := 20600.0
const EAST := 23800.0
const ENTRY_X := 20720.0
const EXIT_X := 23480.0
const SHAFT_X := 22680.0
const GAP0 := 21640.0
const GAP1 := 22040.0
const HATCH_HALF := 100.0

# Openings in the surface floor. level.gd cuts the floor around them.
const HATCHES := [[20620.0, 20820.0], [23380.0, 23580.0]]

const VALVE_AT := Vector2(23240, 2760)

const ROOMS := [
	{"id": "StreetDrain", "name": "Street Drain", "rect": Rect2(20600, 1440, 1000, 640), "row": 4, "sound": "station", "check": true, "arrival": "The street drain. A storm tunnel runs east under the city."},
	{"id": "StormMain", "name": "Storm Tunnel", "rect": Rect2(21600, 1440, 1200, 640), "row": 4, "sound": "station", "arrival": "The storm tunnel. The far side of the gap is too far to jump."},
	{"id": "AlleyRun", "name": "Alley Run", "rect": Rect2(22800, 1440, 1000, 640), "row": 4, "sound": "station", "check": true, "arrival": "The alley run. A shaft drops to the drain valve."},
	{"id": "FloodSump", "name": "Flood Sump", "rect": Rect2(20600, 2120, 1600, 720), "row": 5, "cache": true, "sound": "cave"},
	{"id": "ValveRoom", "name": "Valve Room", "rect": Rect2(22200, 2120, 1600, 720), "row": 5, "sound": "station", "check": true, "arrival": "The valve room. The wheel here opens the alley gate."},
]

const NODES := {
	"entry": Vector2(20720, 1240),
	"exit": Vector2(23480, 1240),
	"street": Vector2(20720, 2000),
	"street_w": Vector2(20740, 2000),
	"gap_w": Vector2(21580, 2000),
	"gap_e": Vector2(22100, 2000),
	"alley": Vector2(22680, 2000),
	"valve": Vector2(23240, 2760),
	"sump": Vector2(21000, 2760),
	"shaft": Vector2(22680, 2760),
}

# [from, to, needs, one way]
const EDGES := [
	["entry", "street", "", false],
	["street", "street_w", "", false],
	["street", "gap_w", "", false],
	["gap_w", "gap_e", "grapple", false],
	["gap_e", "alley", "", false],
	["alley", "shaft", "", false],
	["shaft", "valve", "", false],
	["shaft", "sump", "", false],
	["alley", "exit", "", false],
	["gap_w", "street", "", false],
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
