extends RefCounted

# Layout of the basement under the building, and the walking graph the blue path follows there.

const F1 := 2040.0
const F2 := 2800.0
const C1 := 1440.0
const C2 := 2120.0
const BOTTOM := 2960.0

const WEST := 24160.0
const EAST := 27620.0
const ENTRY_X := 24560.0
const EXIT_X := 27080.0
const SHAFT_X := 26420.0
const GAP0 := 25320.0
const GAP1 := 25720.0
const HATCH_HALF := 100.0

# Openings in the surface floor. level.gd cuts the floor around them.
const HATCHES := [[24460.0, 24660.0], [26980.0, 27180.0]]

const BREAKER_AT := Vector2(27240, 2760)

const ROOMS := [
	{"id": "BoilerHall", "name": "Boiler Hall", "rect": Rect2(24160, 1440, 1080, 640), "row": 4, "sound": "station", "check": true, "arrival": "The boiler hall. A cable run goes east under the building."},
	{"id": "CableRun", "name": "Cable Run", "rect": Rect2(25240, 1440, 1080, 640), "row": 4, "sound": "station", "arrival": "The cable run. The far side of the gap is too far to jump."},
	{"id": "PlantFloor", "name": "Plant Floor", "rect": Rect2(26320, 1440, 1300, 640), "row": 4, "sound": "station", "check": true, "arrival": "The plant floor. A shaft drops to the breaker."},
	{"id": "CableVault", "name": "Cable Vault", "rect": Rect2(24160, 2120, 1680, 720), "row": 5, "cache": true, "sound": "cave"},
	{"id": "BreakerRoom", "name": "Breaker Room", "rect": Rect2(25840, 2120, 1780, 720), "row": 5, "sound": "station", "check": true, "arrival": "The breaker room. The switch here opens the stair to the server room."},
]

const NODES := {
	"entry": Vector2(24560, 1240),
	"exit": Vector2(27080, 1240),
	"boiler": Vector2(24560, 2000),
	"boiler_w": Vector2(24320, 2000),
	"gap_w": Vector2(25260, 2000),
	"gap_e": Vector2(25780, 2000),
	"plant": Vector2(26420, 2000),
	"breaker": Vector2(27240, 2760),
	"vault": Vector2(24600, 2760),
	"shaft": Vector2(26420, 2760),
}

# [from, to, needs, one way]
const EDGES := [
	["entry", "boiler", "", false],
	["boiler", "boiler_w", "", false],
	["boiler", "gap_w", "", false],
	["gap_w", "gap_e", "grapple", false],
	["gap_e", "plant", "", false],
	["plant", "shaft", "", false],
	["shaft", "breaker", "", false],
	["shaft", "vault", "", false],
	["plant", "exit", "", false],
	["gap_w", "boiler", "", false],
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
