# Developer guide

This is the living guide for building Distress Call. `README.md` is for someone playing the game. This file is for changing it.

Update this guide in the same change as the code. If a change moves a pickup, adds a room, changes a control, or replaces a system, edit the matching section below, check or leave the matching box in the build checklist, and add a line to the log at the bottom.

## What this is right now

A Godot 4.8 side-scroller. The camera stays locked to the side. One continuous route, 29440 by 1440 pixels, runs from the cave mouth through the mountain, the woods, the city, and an office building. The mountain is in graybox: plain rooms and door gaps, with tunnel barracks and holding cells. Three more levels run under it, down to y = 3760. Past the mountain, upper rooms, locks, and hidden caches stand in front of the painted backdrops. Two levels run under the logging road, two more run under the city, and two more run under the building. The on-screen job is a rescue: reach the crew beacon, take the SMG, take the Scatter Gun, break the blast door, find the crew in the holding room, go down to the lower levels for the engineer's grapple, take the gate release in Gate Control, take the winch handle, take the ranger cabin key, take the sluice wheel, take the checkpoint pass, take the drain valve, take the building key, take the plant breaker, take the security override, and reach the extract. The crew stays in holding until that route is clear.

There are no phase walls. Location names change as the player walks. The Scatter Gun opens the command blast door, the cave-mouth medkit, and the tunnel cache. The walk-out gate opens when the gate release is taken. Gate Control can only be reached with the grapple. The creek gate opens with the winch handle. The logging-road gate opens when the cabin key is taken. The timber yard stays chained until the sluice wheel is taken. The city checkpoint opens with the checkpoint pass. The alley gate stays chained until the drain valve is taken. The lobby gate opens when the building key is taken. The stair to the server room stays chained until the plant breaker is taken. The extract security gate opens with the security override.

Godot is installed at `C:\Users\jacki\AppData\Local\Godot\4.8\`. The project uses the GL Compatibility renderer so it runs on the Intel graphics in this machine. The window is 1280 by 720.

## Run it

Open the folder in Godot and press Play, or from PowerShell:

```powershell
& "C:\Users\jacki\AppData\Local\Godot\4.8\Godot_v4.8-stable_win64.exe" --path "C:\Users\jacki\code\YouGotGame"
```

Play opens the title screen. There are ten save slots. Continue rescue loads the latest one, Load game opens any of them, and New rescue starts at the cave mouth in the slot you choose. Slot 1 is `user://rescue.save` and slots 2 to 10 are `user://rescue_2.save` through `user://rescue_10.save`. Those files live in `%APPDATA%\Godot\app_userdata\Distress Call`. On the first launch, saves from the old `You Got Game` folder are copied there.

Run every headless test at once with `powershell -ExecutionPolicy Bypass -File tools\run_tests.ps1`. Logs go to `%TEMP%\yougotgame_tests`. Single checks, from the project folder:

```powershell
$godot = "C:\Users\jacki\AppData\Local\Godot\4.8\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . -s res://tools/smoke_test.gd
& $godot --headless --path . -s res://tools/ledge_test.gd
& $godot --headless --path . -s res://tools/jump_enemy_test.gd
& $godot --headless --path . -s res://tools/smg_climb_test.gd
& $godot --headless --path . -s res://tools/cover_test.gd
& $godot --headless --path . -s res://tools/climb_test.gd
& $godot --headless --path . -s res://tools/station_test.gd
& $godot --headless --path . -s res://tools/station_route_test.gd
& $godot --headless --path . -s res://tools/records_test.gd
& $godot --headless --path . -s res://tools/records_route_test.gd
& $godot --headless --path . -s res://tools/sound_test.gd
& $godot --headless --path . -s res://tools/save_test.gd
& $godot --headless --path . -s res://tools/save_slots_test.gd
& $godot --headless --path . -s res://tools/woods_test.gd
& $godot --headless --path . -s res://tools/woods_route_test.gd
& $godot --headless --path . -s res://tools/stealth_test.gd
& $godot --headless --path . -s res://tools/knockout_test.gd
& $godot --headless --path . -s res://tools/guide_test.gd
& $godot --headless --path . -s res://tools/input_test.gd
& $godot --headless --path . -s res://tools/joy_toggle_test.gd
& $godot --headless --path . -s res://tools/touch_test.gd
& $godot --headless --path . -s res://tools/title_test.gd
& $godot --headless --path . -s res://tools/pause_test.gd
& $godot --headless --path . -s res://tools/cache_test.gd
& $godot --headless --path . -s res://tools/depths_test.gd
& $godot --headless --path . -s res://tools/culvert_test.gd
& $godot --headless --path . -s res://tools/drain_test.gd
& $godot --headless --path . -s res://tools/basement_test.gd
& $godot --headless --path . -s res://tools/pickup_test.gd
& $godot --headless --path . -s res://tools/user_guide_test.gd
& $godot --headless --path . -s res://tools/route_playthrough_test.gd
```

Each test prints a `*_PASS` line and exits 0. Any script run from `tools/` uses its own throwaway save file, so tests never touch the real rescue. `tools/route_capture.gd` (run without `--headless`) photographs the new rooms, joins, and menus. `tools/depths_capture.gd` does the same for the lower levels and the grapple, `tools/culvert_capture.gd` for the culvert, `tools/drain_capture.gd` for the storm drain, `tools/basement_capture.gd` for the basement, `tools/user_guide_capture.gd` for each page of the guide, `tools/save_slots_capture.gd` for the save slots, and `tools/seal_prompt_capture.gd` for the sealed-door prompt. A connected controller can play the window by itself while you are trying to look at it. The headless tests do not use that controller.

## Where things live

| Path | Job |
| --- | --- |
| `project.godot` | Name, window, input map, autoloads, gravity |
| `scenes/title.tscn` | Title screen. Continue or load a saved rescue, or start a new one |
| `scenes/main.tscn` | The run: player, pickups, enemies, beacon, blast door, walk-out gate, extract zone, HUD |
| `scenes/level.tscn` | Empty level node. Geometry is built in code |
| `scripts/title.gd` | Title buttons and the jump into the run |
| `scripts/menu.gd` | Shared menu buttons for keyboard, mouse, controller, and touch |
| `scripts/user_guide.gd` | The How to play screen opened from the title and pause menus |
| `scripts/user_guide_pages.gd` | Every page and control name in that guide |
| `scripts/main.gd` | Mission text, location name, locks, checkpoints, pause, win and death |
| `scripts/rooms.gd` | Table of every map room, and the locks past the mountain with their guide paths |
| `scripts/route.gd` | Builds the upper rooms past the mountain and the ranger cabin. `SPAWNS` and `GUARDS` list what is placed there |
| `scripts/depths_map.gd` | Layout numbers, rooms, and the walking graph for the lower levels |
| `scripts/depths.gd` | Builds the lower levels, the grapple rings, and the high nooks. `DEEP_SPAWNS` and `DEEP_GUARDS` list what is placed there |
| `scripts/culvert_map.gd` | Layout numbers, rooms, and the walking graph for the culvert under the logging road |
| `scripts/culvert.gd` | Builds the culvert, the grapple gap, and the sluice room. `CULV_SPAWNS` and `CULV_GUARDS` list what is placed there |
| `scripts/drain_map.gd` | Layout numbers, rooms, and the walking graph for the storm drain under the city |
| `scripts/drain.gd` | Builds the storm drain, the grapple gap, and the valve room. `DRAIN_SPAWNS` and `DRAIN_GUARDS` list what is placed there |
| `scripts/basement_map.gd` | Layout numbers, rooms, and the walking graph for the basement under the building |
| `scripts/basement.gd` | Builds the basement, the grapple gap, and the breaker room. `BASE_SPAWNS` and `BASE_GUARDS` list what is placed there |
| `scripts/grapple.gd` | Picks a ring, pulls the hero to it, and draws the line. A child of the player |
| `scripts/grapple_anchor.gd` | One grapple ring |
| `scripts/grapple_pickup.gd` | The grapple in the engineer's den |
| `scripts/cache_cover.gd` | Brush, tarp, rock, or panel that hides a cache until the hero is close |
| `scripts/armor_pickup.gd` | Body armor. Adds 4 maximum health |
| `scripts/station_map.gd` | Corner map and full map. Rooms fill in as they are walked. M or Back hides it |
| `scripts/level.gd` | Backgrounds, floor, rock rises, command decks |
| `scripts/player.gd` | Move, jump, dash, aim, shoot, ledge grab, jumping soldiers |
| `scripts/controls.gd` | Keyboard, mouse, controller, and touch. Autoload `Controls` |
| `scripts/touch_controls.gd` | On-screen stick, aim drag, and buttons for phone play |
| `scripts/guide_line.gd` | Blue path line to the current small goal |
| `scripts/weapons.gd` | Weapon stats. Autoload `WeaponDB` |
| `scripts/art.gd` | Loads PNGs, including ones Godot has not imported yet. Autoload `Art` |
| `scripts/sfx.gd` | Shots, hits, doors, pickups, and cave, station, woods, or city ambience. Autoload `Sfx` |
| `scripts/save_game.gd` | Writes and reads the ten save slots and remembers which one is being played. Autoload `SaveGame` |
| `scripts/save_slots.gd` | The slot screen for saving, loading, starting, and deleting. `describe()` works out what each card shows |
| `scripts/gun_visual.gd` | Held pistol, SMG, and scatter gun |
| `scripts/enemy.gd` | Riflemen and shield troops. They see forward. A hero behind them can knock them out with F, X, or Knock |
| `scripts/breach_seal.gd` | Sealed side room. Opens with a breach charge. Standing beside one shows how to open it |
| `scripts/charge_pickup.gd` | Breach charge pickup |
| `scripts/door.gd` | Blast door. Ignores every gun except the Scatter Gun |
| `scripts/rubble.gd` | Cave-mouth cache seal and tunnel cache seal. Same gun rule, four hits |
| `scripts/walk_gate.gd` | Walk-out gate, road gate, and lobby gate. Each opens when its key is taken |
| `scripts/release_pickup.gd` | Gate release. Opens the walk-out gate and the ways out of Gate Control |
| `scripts/key_pickup.gd` | Cabin key and building key |
| `scripts/medkit.gd` | Health pickup. Calls `player.heal()`. At full health it stays, says so, and heals if the hero is hit while standing on it |
| `scripts/ammo_cache.gd` | Adds ammo for one gun. Ammo found before that gun waits in `player.ammo` and is added by `unlock_weapon()` |
| `scripts/pickup_note.gd` | Short line that floats up from a pickup |
| `shaders/backdrop.gdshader` | Draws backdrops and floors in world space. Repeats crossfade and each stretch dissolves over the last |
| `shaders/edge_fade.gdshader` | Older sprite edge fade, used only when `GRAYBOX_MOUNTAIN` is off |
| `assets/` | Backgrounds, tiles, and character art |
| `tools/prepare_art.py` | Turns generated source images into game PNGs |
| `tools/prepare_walk.py` | Keys and aligns the walk frames for the hero, riflemen, and shields. It also removes the painted pistol from the hero frames |
| `tools/prepare_sfx.py` | Writes the original shot, hit, door, and cave sounds into `assets/sfx/` |
| `tools/*.gd` | Headless tests |
| `tools/route_bot.gd` | Drives the hero with player inputs for the playthrough and cache tests |
| `tools/run_tests.ps1` | Runs every headless test |
| `tools/build.ps1` | Packages the game into `export/` |

`scripts/phase_gate.gd` and `scenes/phase_gate.tscn` are leftover from the sealed-phase version. Nothing in `main.tscn` instances them.

## Mission

`scripts/main.gd` owns the job text. `MISSION` is the list of lines. `_mission_step()` picks the line from player position and gear:

| Step | When it shows | Line |
| --- | --- | --- |
| 0 | Start | Reach the crew beacon |
| 1 | Player x is past 1180 and y is below 1100 | Climb the falls and take the SMG |
| 2 | SMG unlocked | Cross the tunnels and find the Scatter Gun |
| 3 | Scatter Gun unlocked | Break the blast door. The same gun opens the cave-mouth medkit and the tunnel cache |
| 4 | Door opened | Crew is held deeper. Stores are above. A service passage runs back to the tunnels |
| 5 | Player reaches the holding room | The engineer fled into the lower levels. With the grapple: climb through the spillway to Gate Control |
| 6 | Gate release taken | The mountain is open. The crew stays in holding. The woods are beyond the gate |
| 7 | Release taken and player past the mountain | Logging road is blocked. The ranger cabin key is above the creek |
| 8 | Cabin key taken and sluice wheel taken | Road is open. The city is past the timber yard |
| 9 | Cabin key taken, drain valve taken, and player in the city | Building is locked. The building key is up the alley fire escape |
| 10 | Building key taken and plant breaker taken | Reach the extract. The crew comes out once the route is clear |
| 11 | Player enters the extract zone with the crew found, the release, the cabin key, and the building key | Route clear. Crew is out |
| 12 | Cabin key taken and sluice wheel still shut | The timber yard gate is chained. A hatch on the logging road drops into the culvert |
| 13 | Player in the city and drain valve still shut | The alley gate is chained. A hatch on the city street drops into the storm drain |
| 14 | Building key taken and plant breaker still shut | The stair to the server room is chained. A hatch in the lobby drops into the basement |

Six locks sit inside those steps. While a lock in `LOCKS` (`scripts/rooms.gd`) is shut and its `step` is current, its line, small goal, and guide path replace the ones above: the winch handle in step 7, the sluice wheel in step 12, the checkpoint pass in step 8, the drain valve in step 13, the plant breaker in step 14, and the security override in step 10. Steps 12, 13, and 14 keep the older step numbers in place.

The beacon itself is the `Beacon` node in `scenes/main.tscn`, labeled `CREW BEACON`, sitting on the ground before the waterfall climb. That label draws above the soldiers so the words stay readable. The cave-mouth seal and the tunnel cache are labeled `LOCKED MEDKIT`. Three painted crew members stand in the holding room, labeled `STATION CREW`, using `assets/crew_0.png` through `crew_2.png` and a walk frame for each. They face the door until the player reaches the holding room, then the label reads `CREW HOLDING HERE`. They stay in that room. They are not soldiers, and they do not walk through the firefight. The extract zone is `ExitZone` in the building, labeled `CALL THEM OUT`. The exit stays shut until the crew has been found, the release has been taken, the cabin key has been taken, and the building key has been taken. `tools/prepare_crew.py` keys those crew paintings. The compact map in the top-right shows the 6400 pixels around the hero, laid out in four rows that scroll down when the hero goes below. A room fills in after it is walked. Unvisited rooms beside a visited one show as faint outlines. Hidden caches appear only once found. M on the keyboard, Back on a controller, or Map on a phone, hides and shows it. The pause menu opens the full map one region at a time, and Next area turns the page. The HUD keeps the main goal on screen: get the station crew out. The current small goal, such as get the Scatter Gun, stays hidden until the player brings it up. G, D-pad up on a controller, or Goal on a phone, shows that small goal and the remaining small goals. The same control hides them again. A blue path line can run from the hero to that goal. The line stays hidden until the player brings it up. L, Y on a controller, or Path on a phone, shows the line, and the same control hides it again. `scripts/guide_line.gd` draws it. On a phone held sideways, `scripts/touch_controls.gd` draws the stick and buttons. The overlay stays off on this computer unless a touch is used, because this machine also reports a touch screen. Touch buttons track each finger separately, and the overlay anchors to the screen edges. A packaged Android build still needs the Android SDK, Java, and the Android export templates.

To change the story, edit `MISSION` and `_mission_step()` together, then update the "How to play" section of `README.md`.

## The route

World origin is the top-left. The floor the player stands on is y = 1280. The player collision is 80 pixels tall and centered, so a character standing on that floor has position y = 1240. A surface whose top is `T` puts a standing character at `T - 40`. One screen is 1280 by 720. Jump height is about 178 pixels, from jump speed 800 and gravity 1800. A safe climb step is 100 pixels.

## Screen grid

This is the rescue map in screens. `S` is a screen column. The mountain is graybox. The woods, city, and building use the same kind of room layout in front of painted backdrops.

```
High:   [Loft  ] [HighFalls]                  [Watch] [Warden]
Upper:  [Survey] [Gallery] [Barracks] [Radio] [Stores] [Cells] [Armory]
Floor:  [Cave  ] [Falls  ] [Tunnels ] [Cmd  ] [Hall ] [Hold ] [Records] [Walk  ]
Down 1: [Cache ] [Sump   ] [Drain   ] [Lock ] [Shop ] [Lockup] [Archive] [Control]
Down 2:          [Bunker ] [Works] [Turbine ] [Pumps ] [Spillway]      [Lift  ]
Down 3:          [Grotto ] [Den  ] [Ore     ] [Cistern] [Chasm]        [Boiler]
S:         0        1         2        3      4      5       6        7

Top:    [Lookout]                    [Signal]           [Server] [Closet]
Upper:  [Canopy ] [Poacher] [Ridge]  [Catwalk] [Mill] [Gantry] [Tower] [Roofs] [Stash] [Security] [Briefing] [Vault]
Middle: [Blind  ] [Trail  ] [Overlook] [Porch] [Hold] [Shed] [Escape] [Mezzanine] [Archive]
Floor:  [Tree] [Woods] [Creek] [Cabin] [Road] [Yard] [Edge] [Street] [Alley] [Lobby] [Offices] [Extract]
Culvert:[Drain] [Culvert] [Approach]
Under:  [Root cellar] [Sluice room]
City:   [Street drain] [Storm tunnel] [Alley run]
Sump:   [Flood sump] [Valve room]
Base:   [Boiler hall] [Cable run] [Plant floor]
Vault:  [Cable vault] [Breaker room]
```

Built now: Cave, Falls, Tunnels, Barracks, Command, Station Hall, Stores, Holding, Cells, Records, Armory, Walk-out, Service Passage, Return Passage, the four sealed mountain rooms, and every room listed in `scripts/rooms.gd`, `scripts/depths_map.gd`, `scripts/culvert_map.gd`, `scripts/drain_map.gd`, and `scripts/basement_map.gd`.

### Lower levels and the grapple

`scripts/depths.gd` builds three levels under the mountain, from x = 300 to x = 9600. Floors are at y = 2040, 2800, and 3600. `level.gd` cuts the surface floor at the two hatches in `HATCHES`.

Main path: down the grate at x = 7400 in Holding, west through the Lockup, Machine Shop, and Flood Lock, down the grate at 2900, east through the Turbine Hall and Pump Works, down the grate at 5400, and west through the Ore Gallery to the Engineer's Den, where the grapple waits at `(2350, 3564)`. Then east to the Spillway Floor, grapple up rings `Climb` and `SpillW`, across `Hang1` and `Hang2` to `SpillE`, east to the Lift Shaft, up `LiftMid` and `LiftTop`, and take the release at `(8980, 2004)`. `open_control()` then removes the bulkhead at x = 8300 and the lock on the exit hatch at x = 8660, and turns on the `Exit` ring.

Grates are one-way bodies in the `hatch` group. The takedown action, or crouch plus jump, calls `player.go_below()`, which ignores the ladder rungs until the floor below. Jumping climbs back up.

`grapple.gd` picks the nearest ring in reach that has a clear path, favoring the direction held, the aim stick, recent mouse aim, and, while hanging, the direction of travel. It skips rings that lead down or to the same floor. The hero moves straight to `via`, or sideways then up when a corner is in the way, and then steps onto `land`. A ring with `hangs` set holds the hero until the next grapple, jump, or down. The action `grapple` is added in `controls.gd`: C, right mouse, left trigger, and the Grapple touch button. Ownership is saved as `locks["grapple"]`. Keep grapple-only ledges at least 300 pixels above anything the hero can jump from. `_chain_ring()` hangs the visible ring below its ledge so it shows on screen from the ground.

The blue path below ground follows `NODES` and `EDGES` in `depths_map.gd`. Edges can require `grapple`, `release`, or `lift_out` (both). If you move a shaft or a ring, move its nodes too. Rooms with `check` set a checkpoint on entry. `main._update_camera()` lowers the camera limit once the hero is below y = 1300 and lifts the view to keep the floor low and a targeted ring in sight.

| Side area | Where | Way in |
| --- | --- | --- |
| Deep Cache (armor) | x 300 to 960, y 2040 | Sealed. Charge in the Lower Archive at x 8150 |
| Sump shelf | x 1300 to 1720, y 1700 | Grapple |
| Old Bunker | x 700 to 1500, y 2800 | Grapple over the wall at 1570 |
| Flooded Grotto (armor) | x 1000 to 1720, y 3240 | Grapple from the den |
| Ore catwalk | x 3300 to 4500, y 3240 | Grapple at either end |
| Boiler Room | x 8000 to 9600, y 3600 | Walk east from the Spillway Floor |
| Smuggler's Loft (armor) | x 700 to 1260, y 860 | Grapple from the cave mouth |
| High Falls | x 1980 to 2540, y 720 | Grapple from the falls balcony |
| Watch Post | x 5180 to 5590, y 440 | Grapple from the east end of the service passage |
| Warden's Office (armor) | x 6440 to 7400, y 330 | Grapple through the gap in the return passage roof at x 6600 |

Saves that already hold the release keep the walk-out gate open and can still go down for the grapple.

### Culvert under the logging road

`scripts/culvert.gd` builds two levels under the woods, from x = 15600 to x = 19400. It reuses the mountain floor heights, y = 2040 and y = 2800, so the map rows and the backdrop code stay the same. `level.gd` cuts the surface floor at the hatches in `culvert_map.gd`.

Main path: down the grate at x = 16440, east through the Road Drain and the Culvert, grapple from the west lip to ring `CulvE`, east to the shaft at 18600, down, and take the sluice wheel at `(18840, 2760)`. The return is the shaft, ring `CulvW` back across the gap, and the ladder at 17120. The root cellar is west of the shaft on the lower level and holds armor.

The yard gate at x = 17600 sits in a full-height wall, and a chain on the catwalk closes the same gap. Both stay shut until the wheel is taken. The sawmill climb at 16850 stays reachable before that. Saves already past x = 17600, or already holding the checkpoint pass, treat the wheel as taken. The blue path below the woods follows `NODES` and `EDGES` in `culvert_map.gd`. The gap edge requires `grapple`.

### Storm drain under the city

`scripts/drain.gd` builds two levels under the city, from x = 20600 to x = 23800. It uses the same floor heights as the culvert. `level.gd` cuts the surface floor at the hatches in `drain_map.gd`. The entry hatch is at x = 20720, west of the street climb at 20940.

Main path: down the grate at x = 20720, east through the Street Drain, grapple from the west lip to ring `DrainE`, east to the shaft at 22680, down, and take the drain valve at `(23240, 2760)`. The exit ladder is at 23480, already past the gap, and comes up in the alley. The flood sump is west of the shaft on the lower level and holds armor.

The alley gate at x = 22480 stays shut until the valve is taken. The rooftop deck ends at 22400, so the gate wall does not cut that roof. Saves already past x = 22480, or already holding the building key, treat the valve as taken. The blue path below the city follows `NODES` and `EDGES` in `drain_map.gd`.

### Basement under the building

`scripts/basement.gd` builds two levels under the building, from x = 24160 to x = 27620. It uses the same floor heights as the culvert. `level.gd` cuts the surface floor at the hatches in `basement_map.gd`. The entry hatch is at x = 24560, east of the lobby arch and west of the lobby climb at 24640.

Main path: down the grate at x = 24560, east through the Boiler Hall, grapple from the west lip to ring `BaseE`, east to the shaft at 26420, down, and take the plant breaker at `(27240, 2760)`. The exit ladder is at 27080, already past the gap, and comes up in the offices. The cable vault is west of the shaft on the lower level and holds armor.

The server stair at x = 25440 stays shut until the breaker is taken. The wall there starts at y = 720, so it blocks a jump on the floor and leaves the briefing room and the server room open. The lobby mezzanine ends at 25380, west of that wall. Saves already past x = 25440, or already holding the security override, treat the breaker as taken. The blue path below the building follows `NODES` and `EDGES` in `basement_map.gd`.

### Rooms past the mountain

`scripts/route.gd` builds these. The upper floor is y = 600. The lookout and signal cab are at y = 360, and the server room is at y = 340. Climbs are columns of one-way rungs at most 120 pixels apart, so jumping straight up at the column's x climbs them. Crouch plus jump drops through any one-way deck.

| Lock | Gate x | Pickup | Route |
| --- | --- | --- | --- |
| Winch handle | 12740 | `(10960, 324)` | Climb at 12530, west along the Canopy Walk, climb at 11330 to the Fire Lookout |
| Sluice wheel | 17600 | `(18840, 2760)` | Hatch at 16440, east through the culvert, grapple the gap, down the shaft at 18600 |
| Checkpoint pass | 20340 | `(19660, 324)` | Climb at 16850, east over the Sawmill Catwalk, Mill Loft, and Signal Gantry, climb at 19390 |
| Drain valve | 22480 | `(23240, 2760)` | Hatch at 20720, east through the storm drain, grapple the gap, down the shaft at 22680 |
| Plant breaker | 25440 | `(27240, 2760)` | Hatch at 24560, east through the basement, grapple the gap, down the shaft at 26420 |
| Security override | 27740 | `(25380, 304)` | Climb at 25590 to the Briefing Room, climb at 26230, west through the Server Room |

The Ridge Walk, the Rooftops, the Security Office, and the Records Vault are optional.

| Hidden cache | Where | Way in |
| --- | --- | --- |
| Hunter's Blind | x 10440 to 10760, y 960 | Side ladder at 10600 |
| Poacher's Cache | x 12820 to 13140, y 600 | Climb at 13040, the overlook, then the ladder at 13530 and west |
| Smuggler's Hold | x 15970 to 16280, y 900 | Ladder at 15880. Sealed. Charge in the Mill Loft |
| Water Tower | x 19880 to 20220, y 600 | East end of the Signal Gantry |
| Rooftop Stash | x 23400 to 23800, y 640 | Ladder at 23300. Sealed. Charge on the Rooftops |
| Supply Closet | x 26960 to 27360, y 340 | Ladder at 27060 in the Records Vault |
| Root Cellar | x 15600 to 17600, y 2800 | Down the culvert shaft at 18600, then west |
| Flood Sump | x 20600 to 22200, y 2800 | Down the storm-drain shaft at 22680, then west |
| Cable Vault | x 24160 to 25840, y 2800 | Down the basement shaft at 26420, then west |

Each cache holds armor worth 4 maximum health. Guards spawned by `route.gd` have `keep_ledge` set so they stay on their deck.

Locks on the grid: cave-mouth Scatter cache, SMG on the falls, Scatter Gun in Command, blast door, grapple, gate release, walk-out gate, winch handle, creek gate, cabin key, road gate, sluice wheel, timber yard gate, checkpoint pass, checkpoint gate, drain valve, alley gate, building key, lobby gate, plant breaker, server stair, security override, security gate, extract.

Places, from `PLACES` in `scripts/main.gd`:

| x | Place |
| --- | --- |
| 0 to 1280 | Cave Mouth |
| 1280 to 2560 | Waterfall Cavern. Arrival line plays once |
| 2560 to 3840 | Deep Tunnels. Arrival line plays once |
| 3840 to 4332 | Command Complex. Arrival line plays once |
| 4332 to 5600 | Station Hall. Arrival line plays once |
| 5600 to 7680 | Holding. Arrival line plays once |
| 7680 to 9200 | Records. Arrival line plays once |
| 9200 to 10240 | Walk-out. Arrival line plays once |
| 10240 to 11520 | Tree Line. Arrival line plays once |
| 11520 to 12800 | Woods Trail. Arrival line plays once |
| 12800 to 14336 | Creek. Arrival line plays once |
| 14336 to 15616 | Ranger Cabin. Arrival line plays once |
| 15616 to 17152 | Logging Road. Arrival line plays once |
| 17152 to 18688 | Timber Yard. Arrival line plays once |
| 18688 to 20480 | Outskirts. Arrival line plays once |
| Creek overlook, y below 920, x 13140 to 13640 | Creek overlook |
| Yard shed, y below 920, x 18040 to 18500 | Yard shed |
| Office records, y below 920, x 27180 to 27380 | Office records |
| 20480 to 22272 | City Street. Arrival line plays once |
| 22272 to 24064 | Alley. Arrival line plays once |
| 24064 to 25856 | Lobby. Arrival line plays once |
| 25856 to 27648 | Offices. Arrival line plays once |
| 27648 to 29440 | Extract. Arrival line plays once |
| Above the station, y below 1020, x 5080 to 5600 | Stores |
| Barracks, y below 920, x 3040 to 3520 | Barracks |
| Cells, y below 1120, x 6440 to 6960 | Cells |
| Above Records, y below 1020, x 8220 to 8840 | Armory |
| High passage, y below 860, x 2960 to 5160 | Service Passage |
| Return passage, y below 700, x 5820 to 9200 | Return Passage |
| High woods trail, y below 1050, x 11600 to 14600 | High Trail |
| Cabin porch, y below 1020, x 14520 to 15280 | Ranger Cabin |
| New upper rooms | Named by `scripts/rooms.gd` |
| Lower levels and high nooks | Named by `scripts/depths_map.gd` |
| Culvert under the logging road | Named by `scripts/culvert_map.gd` |
| Storm drain under the city | Named by `scripts/drain_map.gd` |
| Fire escape, y below 1020, x 22520 to 23140 | Fire Escape |
| Office floor, y below 1020, x 24640 to 25400 | Mezzanine |

The cave wall is one repeating rock face, `assets/tile_rock_wall.png`, until the command arch. Steel plating fades in across that gateway. Past the walk-out the mountain opens into woods, then outskirts, a city street, an alley, and an office building. Outdoor places use paintings that overlap and fade. The building uses `assets/tile_office_wall.png`, with doors, windows, desks, chairs, and plants at soldier scale. Floors dissolve across the same joins. Rock ridges use `assets/ledge_ridge.png`. Metal shelves use `assets/ledge_metal.png`. A high road runs through the deep tunnels. Signs name the SMG cache, the high-road drone, the sentry, and the Scatter Gun door.

Walk-through arches, built by `_add_arch()`:

| x | Name on the arch | Material |
| --- | --- | --- |
| 1000 | Waterfall Cavern | Rock |
| 2520 | Deep Tunnels | Rock |
| 3630 | Command Complex | Steel |
| 4380 | Station Hall | Steel |
| 5680 | Holding | Steel |
| 7760 | Records | Steel |
| 9280 | Walk-out | Steel |
| 10320 | Tree Line | Rock |
| 12840 | Creek | Rock |
| 14270 | Ranger Cabin | Rock |
| 15420 | Logging Road | Rock |
| 18720 | Outskirts | Rock |
| 20520 | City Street | Steel |
| 22320 | Alley | Steel |
| 24280 | Lobby | Steel |
| 25900 | Offices | Steel |
| 27700 | Extract | Steel |

Each arch is a pair of short floor posts with a beam across them. The beam bottom is y = 1160, so a standing player walks under it.

Rock in the cave is built with `_add_outcrop()` in `scripts/level.gd`. An outcrop is solid from its top down to the floor, so it reads as a rise in the ground. The rectangles are `(x, top, width, height)`:

| Rect | Where |
| --- | --- |
| `(420, 1170, 380, 110)` | Cave Mouth rise |
| `(1340, 1180, 240, 100)` | First waterfall step |
| `(1560, 1080, 420, 200)` | SMG cache rock |
| `(1980, 1080, 260, 90)` | Balcony off the cache rock. Floor path stays open underneath |
| `(2240, 1040, 140, 130)` | Higher end of that balcony. SMG ammo crate sits here |
| `(2780, 1180, 260, 100)` | First tunnel rise |
| `(3340, 1170, 280, 110)` | Second tunnel rise |

Command decks are one-way platforms on metal columns, built with `_add_deck()`. The blast wall is at x = 4288. It stays shut at the floor, and a gap lets the service passage cross higher up. The door scene sits at `(4288, 1080)`. Past the door, station decks climb to the stores and the passage. The passage floor is one-way, so the climb can jump up through it. The left end drops into the Deep Tunnels. Past holding, Records climbs to the armory. The return passage floor is one-way at y = 640, and the left end drops into the holding room, clear of the stores roof. The walk-out wall is at x = 9480. The gate scene sits at `(9480, 1080)` until the release is taken. Past the mountain, the woods trail climbs to a ranger cabin. The cabin key opens the road gate at x = 15720. The city alley climbs a fire escape. The building key there opens the lobby gate at x = 24120. The mezzanine sits above the lobby, open on its east side toward the stairs.

Important scene positions in `scenes/main.tscn`:

| Node | Position | Notes |
| --- | --- | --- |
| Player | `(280, 1240)` | Cave mouth spawn, to the right of the sealed cache |
| CacheSeal | `(160, 1080)` | Rock seal, 200 pixels tall, four scatter hits |
| Medkit | `(96, 1236)` | Restores full health, only if the player is hurt |
| Beacon | `(1220, 1248)` | Distress marker |
| SMG | `(1720, 1048)` | On the cache rock |
| Scatter | `(4160, 1048)` | On the command deck |
| Door | `(4288, 1080)` | Six scatter hits |
| StoresMedkit | `(5260, 944)` | Medkit in the stores |
| ScatterAmmo | `(5400, 944)` | Scatter ammo in the stores |
| Crew | `(6120, 1240)` and the next two | Holding room |
| TunnelSeal | `(2640, 920)` | Tunnel cache above the floor, four scatter hits |
| TunnelMedkit | `(2688, 1076)` | Behind the tunnel cache |
| ArmoryMedkit | `(8600, 944)` | Medkit in the armory |
| ArmoryAmmo | `(8520, 944)` | SMG ammo in the armory |
| Release | `(8980, 2004)` | In Gate Control. Opens the walk-out gate |
| WalkGate | `(9480, 1080)` | Sealed until the release is taken |
| New caches, locks, guards | See `SPAWNS` and `GUARDS` in `scripts/route.gd`, `DEEP_SPAWNS` and `DEEP_GUARDS` in `scripts/depths.gd`, `CULV_SPAWNS` and `CULV_GUARDS` in `scripts/culvert.gd`, `DRAIN_SPAWNS` and `DRAIN_GUARDS` in `scripts/drain.gd`, and `LOCKS` in `scripts/rooms.gd` | Spawned by `main._spawn_route()` and saved automatically |
| Sluice | `(18840, 2760)` | Opens the timber yard gate and the chain on the catwalk |
| YardGate | `(17600, 1080)` | Floor gate, shut until the sluice wheel is taken |
| YardChain | `(17600, 400)` | Catwalk gate, shut until the sluice wheel is taken |
| YardWall | x 17600, full height | Wall through the catwalk, removed with the sluice wheel |
| Valve | `(23240, 2760)` | Opens the alley gate |
| AlleyGate | `(22480, 1080)` | Shut until the drain valve is taken |
| Key | `(14980, 944)` | Opens the road gate |
| RoadGate | `(15720, 1080)` | Sealed until the cabin key is taken |
| Pass | `(22940, 944)` | Opens the lobby gate |
| LobbyGate | `(24120, 1080)` | Sealed until the building key is taken |
| ExitZone | `(29000, 1210)` | Crew extraction, after the crew, the release, the cabin key, and the building key |

If you move a rock, move the pickup or enemy that stands on it. A standing body belongs at `top - 40`.

## Player, combat, and collision

Jump velocity is -800 and gravity is 1800, so a full jump clears about 178 pixels. That is enough for the 100-pixel rock steps and for hopping a soldier. Soldiers are solid. While the player's feet are above an enemy's head, or while dashing, the player ignores that enemy and passes over.

Ledge grab happens on the way down, within 24 pixels of either end of a node in the `ledge` group. Jump or up climbs. Down or away drops. Outcrops and command decks both register a ledge rect.

Collision layers:

| Layer | Bit value | Used by |
| --- | --- | --- |
| World | 1 | Floor, rocks, decks, blast wall, door |
| Player | 2 | Player body |
| Enemy | 4 | Soldiers |
| Door bit | 8 | Combined with world on the door, so the door's layer value is 9 |

The player mask is 5, which is world plus enemies. Enemy mask is 1, world only, so soldiers do not shove the player. Player bullets use mask 13 and hit world, enemies, and the door. Enemy bullets use mask 3 and hit world and the player.

Shield troops ignore shots that come from the direction they are facing. Riflemen shoot when they can see the player. Sight is a raycast on the world layer, so rock blocks vision.

Facing follows walking. The mouse turns him after it moves, and while he stands still the gun stays on that aim. Walking without a recent mouse move returns facing to the walk, so a parked cursor does not leave him facing left. Shooting with the mouse also aims at the mouse. On a controller or touch screen, shooting without the aim stick fires straight ahead. S or Down crouches on the ground and drops from a ledge while hanging. Crouch plus jump drops through a one-way deck. Crouch lowers the body to 48 pixels and the gun. Low cover is 52 pixels tall, in the `cover` group, and draws in front of the player. Sight rays aim at `player.sight_point()`, the head when standing and the crouched head when down, so low rock hides a crouch and not a stand. Tall outcrops hide either. `tools/cover_test.gd` checks both.

The rescue saves to the slot being played (`SaveGame.slot`) when the place changes, when a soldier falls, when the blast door opens, every few seconds, when the app is suspended, and when the window closes. The title screen offers Continue rescue when a save exists, Load game, and New rescue always. Escape, P, Start on a controller, the Android back button, or Pause on a phone stops the rescue and opens Resume, Map, Save game, Load game, How to play, New rescue, and Title screen. R opens the slot screen for a new rescue. A checkpoint is kept in memory on entering a floor area and on each lock. After death, Retry from checkpoint reloads it with full health, and that checkpoint is also written to the save. Saves from before the new locks treat any gate already passed as open and keep every item in the new rooms. Headless tests do not load or write the real save. `tools/save_test.gd` writes a rescue and continues it.

Save slots: `SLOTS` in `save_game.gd` sets how many there are, and `save_slots.gd` lays them out in two columns. Each write goes to a `.tmp` file first and stamps `saved_at`. The newest stamp is the slot Continue opens. `SaveGame.start_new()` sets `fresh`, so the next `main` replaces that slot on its first save. Saving by hand into another slot moves play there and leaves the old slot untouched. Leaving a slot saves it and sets `main.leaving`, so the old scene cannot write into the new slot. Replacing or deleting a slot always asks. Saves also carry `played` (seconds) and `won`. A finished rescue stays in its slot and loads ready to keep exploring. `tools/save_slots_test.gd` turns on `autosave_in_test` to cover all of this. Controller bindings are checked by `tools/input_test.gd`. Phone buttons are checked by `tools/touch_test.gd`. Title and pause are checked by `tools/title_test.gd` and `tools/pause_test.gd`.

Sound lives in `scripts/sfx.gd`. The pistol, SMG, Scatter Gun, and enemy rifles each have their own shot. A hit, a kill, and a player wound are separate. The blast door clangs, the cave seals crack, and the walk-out gate opens with a heavier metal sound. Pickups and medkits have short tones. The cave loops a low rumble with drips. Past the command arch the station loops a quieter steel hum. The woods loop wind and birds. The city loops a low traffic bed. The building uses the station hum again. `tools/prepare_sfx.py` writes those sounds. `tools/sound_test.gd` checks that they load and play.

The player starts with 20 health. Each armor pickup adds 4 to `max_health`. Enemy shots deal 1, and a hit grants 0.85 seconds of invulnerability. A medkit restores full health. Walk-through arches keep their posts and beam as pictures, and those pieces do not block walking, jumping, or shots. Drone hit boxes cover the drone sprite, and the tunnel drone sits clear of the high-road platform so a shot from the floor can reach it. Weapon numbers live in `scripts/weapons.gd`. The pistol has infinite ammo. The SMG and Scatter Gun get their ammo when picked up. Held-weapon art and grip points live in `scripts/gun_visual.gd`. The painted pistol is removed from the hero walk frames, including the short barrel and trigger that still showed past the fingers. At the hero's 100-pixel height that leftover read as a stick. The held pistol, SMG, and Scatter Gun are drawn over the hands at a size that still reads as a gun. The grip stays in those hands, and the barrel turns with the aim, including up toward a drone. While the hero is standing still, the gun stays on the mouse after the mouse has moved. Walking without a recent mouse move returns facing to the walk. The shot leaves the barrel. The body leans a little toward the aim. `hero_visual.gd` plays eight walk frames. The first four are one step: a stride, the rear boot lifted low, both boots down, and the front boot reaching forward. Frames 4 through 7 are the next step, with the opposite boot leading. Riflemen use the same eight-frame cycle. Shield troops keep the four-frame cycle, because the shield covers the legs. The rear boot stays near the ground. Step rate follows distance traveled, about 52 pixels a step for the hero and 40 for a soldier. `tools/prepare_opposite_walk.py` builds the opposite-boot frames from the existing step frames. Standing shows the feet-together frame and a small breath. A shot kicks the body and the gun back. A shadow sits under the feet. Drones and turrets stay whole sprites.

## Art

The cave background is one repeating rock wall until the command arch, then steel. The cave floor is `assets/tile_cave_ground.png`, with a mossy ridge along the walk line. Rock rises and shelves use the cave wall for the mass and `assets/ledge_ridge.png` for the uneven top, and the rises meet the floor. The station floor is `assets/tile_metal_floor.png`. Past the mountain the woods use `assets/bg_exit.png`, `bg_woods.png`, `bg_creek_bank.png`, `bg_creek.png`, and `bg_road.png`, drawn 1000 pixels tall at their own aspect, with `tile_woods_ground.png` underfoot. Woods and creek shelves are earth banks with a moss cap. The ranger cabin is built by `route._build_cabin()`: 42-pixel timber landings on braced posts, a stone footing and log undercroft beneath the porch, a log back wall, and a pitched roof. The city uses `bg_outskirts.png`, `bg_city.png`, and `bg_alley.png`, with `tile_city_walk.png`. The building uses `tile_office_wall.png` with a darker lower wall, a concrete front around the lobby gate, interior floor slabs, and props `prop_door.png`, `prop_window.png`, `prop_desk.png`, `prop_office_desk.png`, `prop_chair.png`, and `prop_plant.png`, with `tile_building_floor.png`. A soldier is 100 pixels tall. A door is 148. A desk is about 50. Gameplay sits on the floor at y = 1280. Ground fills run to the bottom of the camera. `_add_backgrounds()` and `_add_ground()` in `scripts/level.gd` list each stretch. `shaders/backdrop.gdshader` samples in world space, crossfades one repeat into the next so no painting shows a seam, continues the top of a painting softly above it, and dissolves each stretch over the one behind across about 800 pixels. The floor collision runs under all of it, broken only at the mountain hatches, the culvert hatches, and the storm-drain hatches. The lower levels use tinted rock and steel tiles with shapes drawn in `depths.gd`.

Generated character and weapon art is chroma-keyed by `tools/prepare_art.py`. Source images live outside the repo. The game reads the PNGs in `assets/` through the `Art` autoload, which also loads a PNG directly if Godot has no import for it yet.

New level art should be a mass that meets the floor or a wall. A thin rectangle floating in front of the painting is what made the old shelves look fake.

## Goal

Distress Call is a side-scrolling rescue. The Iron Guard took the station, locked the mountain, the road, and the building, and held the crew where they could not walk out under fire. The player goes in after a distress call, learns the place by walking it, finds the gun or key each lock asks for, and clears the route so the crew can come out. The camera stays on the side. One mission line stays on screen. Each stretch should feel like a real place. A full rescue should last for hours because the rooms connect, lock, hide caches off the floor path, and reopen.

The chosen build path is 2D Godot, rebuilt as connected rooms. Shadow Complex used a 3D world with a locked side camera. This game keeps the side camera, the rescue, and the realistic military site, and gets its length from a mapped complex. Design the whole route on a screen grid first. Graybox each room with plain masses that meet the floor. Dress a room only after the jumps and the fight feel right. A later gun, key, or tool should reopen rooms already walked.

The game is tested on this computer first. Later it should be a game a person can buy and play on their own machine. Art stays original. Length comes from opening the map.

## Build checklist

Check a box only when that piece is in the running game. Take the next work from the open boxes. After a change, check what landed and leave what is still missing.

### Already built

- [x] Side-on camera, 1280 by 720, local play in Godot
- [x] Keyboard, mouse, and controller
- [x] Touch controls for phone play: move, aim, jump, shoot, dash, crouch, knock out, path, goal, map, pause, gun switch, and new rescue from the pause menu
- [ ] A packaged phone build. The Android SDK, Java, and the Android export templates are not installed on this machine yet
- [x] Move, jump, dash, crouch, ledge grab, and climb
- [x] Facing follows walking. The mouse aims. The held gun stays in the hands and turns with the aim, including up toward a drone
- [x] Pistol, SMG, and Scatter Gun, plus an SMG ammo crate
- [x] Health 20, and a medkit that restores full health
- [x] Riflemen, shield troops, sentry guns, and scout drones
- [x] Low rock cover. Crouch hides. Standing shoots over it
- [x] Four named places, walk-through arches, one cave wall, then steel
- [x] Rock rises, ledge lips, a waterfall balcony, and a tunnel high road
- [x] Crew beacon, locked medkit, weapon signs, station crew, and the walk-out exit
- [x] Walk cycles for the hero, riflemen, shield troops, and crew
- [x] Mission line, location name, restart, `README.md`, and this guide

### Next slice: the station past the blast door

- [x] The blast door opens into station rooms. The crew is held deeper in the complex
- [x] One side room off that path holds ammo or a medkit
- [x] One shortcut returns to the Deep Tunnels, so the walk back is a new route
- [x] A simple map shows the rooms already walked

### A rescue that lasts for hours

- [x] More connected rooms behind the station, and another return passage besides the cave-mouth medkit and the waterfall balcony
- [x] Further side rooms with ammo, a medkit, or a shortcut. The cave-mouth medkit is the first of these
- [x] Locks that send the player back through rooms already walked, once a new gun is in hand
- [x] Ground and shelves shaped to the rock already painted in the backgrounds
- [x] The opposite boot leads the next step. The current walk repeats the same lead leg
- [x] Sound for shots, hits, doors, and the cave
- [x] A save, so a long rescue can be left and continued
- [x] Woods past the mountain: trail, creek, ranger cabin, logging road, and a cabin key that opens the road gate
- [x] A city past the woods, with a street, an alley, and a fire escape
- [x] A building past the city, with a lobby, offices, and a building key that opens the lobby gate
- [x] Places dissolve into each other. Rock, steel, woods, city, and the building do not hard-cut
- [x] Rock ridges read as stone shelves, and building furniture sits at soldier scale
- [x] The crew stays in holding. The goal is to clear the locked route and call them out
- [x] Ground fills the view, woods shelves read as earth banks, and side caches sit above the creek, the timber yard, and the offices
- [x] Walk-out floor, outskirts-to-city floor, alley-to-lobby wall, and the logging-road painting blend without hard cuts
- [x] Cabin climb platforms have posts, thickness, and a porch mass

### Rebuild as a connected complex

- [x] Draw the full rescue on a screen grid: jump height, locks, return paths, caches, and the extract
- [x] Graybox the mountain as connected rooms before more painted joins
- [x] Build the woods, city, and building out as connected rooms, in front of the painted backdrops
- [x] Three levels under the mountain, with the gate release moved to Gate Control
- [x] A grapple that opens the way out of the lower levels and high nooks over the old route
- [ ] More deep areas and movement tools past the mountain
- [ ] Enough rooms and locks for a rescue that lasts for hours. A scripted run of the main path takes about five minutes
- [x] A later tool reopens rooms already walked, besides the Scatter Gun, the release, and the two keys
- [x] The map fills by room, and hidden caches sit off the critical path

### Ready to sell

- [x] A packaged build a person can install and play without this project folder
- [x] A title screen, pause, and a clear way to start a new rescue or continue one
- [x] Retry from a checkpoint after being dropped
- [x] Ten save slots, so a new rescue can start without losing an old one
- [x] A How to play guide inside the game, on the title screen and in the pause menu
- [x] A full scripted playthrough of the route, from the cave mouth to calling the crew out of the building
- [ ] A full playthrough by hand

Keep the side-on camera. Keep one mission line on screen. Add length by opening the map.

## Packaging

```powershell
powershell -ExecutionPolicy Bypass -File tools\build.ps1
```

This writes `export/windows/DistressCall.exe`, a single file with the game inside, and `export/DistressCall-windows.zip`. It creates `export_presets.cfg` if that file is missing and leaves `tools/` out of the build. The Windows release template is in `%APPDATA%\Godot\export_templates\4.8.stable`. The build is not code-signed.

For a phone build, install Java 17 and the Android SDK, set both in Godot under Editor Settings, Export, Android, install the Android export templates, and run `tools\build.ps1 -Android`.

## When you change the game

1. Change the code or scene.
2. Update the section of this file that describes it.
3. Check the matching box in the build checklist only if that piece is in the running game. Leave the rest open.
4. If a player would notice, update `README.md` and the in-game guide in `scripts/user_guide_pages.gd` too.
5. Run the headless tests that cover the change. `smoke_test.gd` covers movement, the beacon, the door, and the mission advancing. The climb tests teleport to the SMG rock and the Scatter Gun deck, so a moved platform can fail them even when the game still feels fine.
6. Add a dated line to the log.

## Log

- 2026-12-31: Dug a basement under the building. The stair to the server room stays chained until the plant breaker is taken from the lower room. The gap in the basement needs the grapple, and the exit ladder comes up in the offices. A cable vault off that lower room holds armor. The stair wall starts below the upper rooms, so it blocks the floor without cutting the briefing room. Saves already past the stair, or already holding the security override, treat the breaker as taken. A scripted run of the main path now takes about five minutes.
- 2026-12-31: Dug a storm drain under the city. The alley gate stays chained until the drain valve is taken from the lower room. The gap in the drain needs the grapple, and the exit ladder comes up in the alley. A flood sump off that lower room holds armor. Saves already past the alley gate, or already holding the building key, treat the valve as taken. The walkthrough past the mountain was shortened so that page fits on screen. A scripted run of the main path now takes about four minutes.
- 2026-12-31: Dug a culvert under the logging road. The timber yard is chained on the road and on the catwalk until the sluice wheel is taken from the lower room. The gap in the culvert needs the grapple. A root cellar off that lower room holds armor. Saves already past the yard, or already holding the checkpoint pass, treat the wheel as taken. A scripted run of the main path now takes about four minutes.
- 2026-12-31: Renamed the game to Distress Call. The title screen, window, and Windows build use the new name. Saves made under You Got Game are copied into the new save folder the first time the game opens.
- 2026-12-31: Standing beside a sealed door now says to use a breach charge, and names F, X, or Knock. Without a charge it says the door needs one.
- 2026-12-30: Added ten save slots. New rescue picks a slot and leaves the others alone. Save game and Load game are in the pause menu, and Load game is on the title screen. Each slot shows its place, next goal, progress, health, play time, and date. An existing save appears in slot 1. Finished rescues are kept, and the guide has a Saving and loading page.
- 2026-12-30: Added a How to play guide to the title screen and the pause menu. Ten pages cover the mission, controls, movement, fighting, supplies, locks, the grapple, finding your way, and a two-part walkthrough. It shows the buttons for the device in use and can switch between keyboard, controller, and touch.
- 2026-12-30: Ammo crates are always picked up, including ammo for a gun not found yet, which is added when the gun is found. Crates name their gun, and pickups show what was gained. A medkit says when health is full and now heals a hit taken while standing on it.
- 2026-12-30: Dug three levels under the mountain, with 20 rooms and 27 guards. The crew's engineer gives the hero a grapple, which works on keyboard, mouse, controller, and touch. The gate release moved from the armory to Gate Control, reached only by grappling up the spillway. Four high nooks over the old route and four new armor caches were added. The camera follows the hero below, the blue path routes through the shafts, and the full map pages by region.
- 2026-12-30: Built upper rooms past the mountain in front of the painted backdrops, with three new locks: the winch handle, the checkpoint pass, and the security override. Six hidden caches hold armor. A new backdrop shader removes the hard cuts in floors, walls, and repeated paintings. Rebuilt the ranger cabin. The map now follows the layout of the world, with a full map in the pause menu. Fixed controller bindings that used old button numbers: Start pauses, Back toggles the map, LB and RB switch guns. Fixed breach seals that could not be reached and controller shots that aimed at the mouse. Added checkpoints, multitouch controls, a packaged Windows build, and a scripted full playthrough.
- 2026-12-30: Grayboxed the woods, city, and building as rooms. The map fills a room after it is walked. Hidden caches sit above the tree line, the logging road, the street, and the extract. Cabin platforms have thicker boards, posts, and a porch mass. Floor joins fade across the walk-out, the city, and the lobby. The title screen continues a save or starts a new rescue. Escape, P, right-stick click, or Pause stops the run.
- 2026-12-29: Knockout works from behind a soldier who is walking away, standing or crouched. F, X, or Knock does it. A soldier hears a standing hero only when very close, and a wall no longer flips facing every frame.
- 2026-12-29: The blue path line and the small goal can be turned on and off with the controller. Y toggles the path. D-pad up toggles the small goal.
- 2026-12-29: The small goal line stays hidden until it is brought up. G, D-pad up, or Goal on a phone shows it, and the same control hides it again.
- 2026-12-29: Controller buttons now match the guide: Start map, Back new rescue, LB and RB switch guns, Y path. Touch controls cover the same actions for a phone held sideways, including New for a fresh rescue. The overlay stays off on this computer unless the screen is touched.
- 2026-12-29: The HUD names the current small goal. A blue path line leads to it, and L or Y turns the line off and on.
- 2026-12-29: Soldiers see forward. F or X knocks out a soldier from behind. Breach charges open the survey, gallery, radio, and file rooms. The goal and the remaining locks stay on screen.
- 2026-12-29: Opened the Deep Tunnels floor. The tunnel cache sits on a shelf above the path, room doors clear a jump, and the falls balcony can be climbed again from the floor.
- 2026-12-29: Drew the rescue on a screen grid. The mountain is grayboxed as rooms with door gaps. Tunnel barracks and holding cells sit above the floor path.
- 2026-12-29: Chose to stay in 2D Godot and rebuild the rescue as connected rooms. Design the map on a screen grid, graybox first, and get hours from locks, returns, and hidden caches.
- 2026-12-28: Stopped for the day. Ground fills the view. Woods shelves are earth banks. Side caches sit above the creek, yard, and offices. Tiled sprites use region UV for fades. Walk-out, outskirts-to-city, alley-to-lobby, and the logging-road painting still hard-cut. Cabin platforms still look like thin boards.
- 2026-12-28: Edge fades use tiled-region UV. The place behind stays solid, and the next place fades in over it. Ground fills the bottom of the view. Paintings tile at their own aspect. Woods shelves are earth banks. Creek, yard, and office side caches add length to the rescue.
- 2026-12-28: Places dissolve into each other. Rock ridges use a mossy shelf. The building is a built interior with furniture at soldier scale. The crew stays in holding, and the extract calls them out once the route is clear.
- 2026-12-28: The map is smaller and sits higher in the corner. M or Start hides it when it covers the fight.
- 2026-12-28: Opened the woods, the city, and an office building past the mountain. The cabin key opens the logging road. The building key opens the lobby. Extract is inside the building.
- 2026-12-28: The rescue saves as you go and continues when the game opens again. R starts a new rescue.
- 2026-12-28: Shots, hits, doors, pickups, and the cave now have sound. The station uses a quieter steel hum.
- 2026-12-28: Cave ground is mossy stone, and rock rises meet the floor. The hero and riflemen lead the next step with the opposite boot.
- 2026-12-28: Opened Records past the holding room. The armory holds a medkit, SMG ammo, and the walk-out release. A return passage drops back into the holding room. The Scatter Gun opens a tunnel cache, and the walk-out gate stays shut until the release is taken.
- 2026-12-28: The hero starts with 20 health. A medkit restores full health.
- 2026-12-28: Arches no longer block walking, jumping, or shots. The hero jumps higher, starts with 16 health, and a medkit heals 4. Drone shots connect, including the station drone past the blast door.
- 2026-12-28: Opened the station past the blast door. The crew is held in the holding room, the stores hold a medkit and scatter ammo, a service passage drops back into the Deep Tunnels, and the map marks rooms already walked.
- 2026-12-28: Wrote the game goal and a build checklist. Checked boxes are in the running game. Open boxes are the next work, starting with the station past the blast door.
- 2026-12-28: The thin aim line past the held gun is gone. That line was the stick still showing in the hands. The gun still turns with the aim, including up toward a drone.
- 2026-12-28: The leftover painted barrel and trigger are gone from the hero walk frames. The held gun turns with the aim, so it lifts toward a drone, and the grip stays in the hands.
- 2026-12-28: The painted pistol is removed from the hero walk frames. At game height it showed as a stick beside the held gun. The held pistol stays drawn over the hands.
- 2026-12-28: The held pistol is drawn over the hero's hands at a size that reads as a gun. The painted pistol on the walk frames shrinks to a stick at game height. The laser leaves the barrel.
- 2026-12-28: The station crew are painted people who wait past the blast door and walk out with the player. The crew beacon label stays readable above the soldiers, and the held gun leans with the hero's body.
- 2026-12-28: The held gun stays in the hero's hands while the laser shows the aim. The beacon, locked medkit, and station crew are labeled in plain words, and the crew walks out with the player after the blast door opens.
- 2026-12-28: Walk steps now follow a real stride. The rear boot lifts low, the feet pass, and the front boot reaches, for the hero, riflemen, and shield troops. Soldiers no longer kick the rear boot up, and the step rate follows how far they travel.
- 2026-12-28: Walk frames now show a real step. The front boot lifts, the feet come together, and the rear boot lifts, for the hero, riflemen, and shield troops. The painted pistol stays in the hero's hands, and the SMG and Scatter Gun sit on those hands.
- 2026-12-28: The hero, riflemen, and shield troops now play a walk cycle. The legs step past each other instead of swinging as one stiff piece. The painted weapon stays in both hands.
- 2026-12-28: The hero's boots now meet the floor and the ledges, and the gun sits in his hands instead of up by the visor.
- 2026-12-28: The hero and soldiers now step, lean, breathe, and kick when they shoot, so they no longer slide around as one still picture.
- 2026-12-28: Facing now follows walking, and the mouse turns him only when it moves or he shoots. S crouches. Low rocks hide a crouch, tall rock hides a stand, and soldiers lose sight when the rock is in the way.
- 2026-12-28: Raised the player health from 6 to 10. Shots still deal 1, and the medkit still heals 3.
- 2026-12-28: Removed the photo crossfade. The cave is one rock wall until the command arch, then steel. Ledges keep their real shape, with a lip and an underside. Added a tunnel high road, sentry guns, and scout drones. Shields still soak frontal fire, but every target can be brought down, and signs say which gun a lock needs.
- 2026-12-28: Blended the four places. Backdrops crossfade, the floor color changes with the cave, and a named arch marks each crossing. A thick balcony continues past the SMG cache with an ammo crate and a rifleman. The ground path underneath stays open. Arrival text names the new place for four seconds, then the mission line returns.
- 2026-12-28: Added a sealed cache on the left of the cave mouth. Four Scatter Gun hits open it. The medkit inside heals 3 and is not consumed at full health. The mission line at the Scatter Gun tells the player they can go back for it.
- 2026-12-28: Replaced the four sealed phases with one rescue route. Removed the phase walls from the level. Cave, waterfall, and tunnel shelves are floor-to-top rock rises. Command decks sit on columns. Mission text follows the beacon, SMG, Scatter Gun, blast door, and extraction. Added this guide.
