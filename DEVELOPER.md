# Developer guide

This is the living guide for building You Got Game. `README.md` is for someone playing the game. This file is for changing it.

Update this guide in the same change as the code. If a change moves a pickup, adds a room, changes a control, or replaces a system, edit the matching section below, check or leave the matching box in the build checklist, and add a line to the log at the bottom.

## What this is right now

A Godot 4.8 side-scroller. The camera stays locked to the side. One continuous mountain, 10240 by 1440 pixels, runs from the cave mouth to extraction. The on-screen job is a rescue: reach the crew beacon, take the SMG, take the Scatter Gun, break the blast door, find the crew in the holding room, take the armory release, and walk them out.

There are no phase walls. Location names change as the player walks. The Scatter Gun opens the command blast door, the cave-mouth medkit, and the tunnel cache. The walk-out gate opens when the armory release is taken.

Godot is installed at `C:\Users\jacki\AppData\Local\Godot\4.8\`. The project uses the GL Compatibility renderer so it runs on the Intel graphics in this machine. The window is 1280 by 720.

## Run it

Open the folder in Godot and press Play, or from PowerShell:

```powershell
& "C:\Users\jacki\AppData\Local\Godot\4.8\Godot_v4.8-stable_win64.exe" --path "C:\Users\jacki\code\YouGotGame"
```

Headless checks, from the project folder:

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
```

Each test prints a `*_PASS` line and exits 0. A connected controller can play the window by itself while you are trying to look at it. The headless tests do not use that controller.

## Where things live

| Path | Job |
| --- | --- |
| `project.godot` | Name, window, input map, autoloads, gravity |
| `scenes/main.tscn` | The run: player, pickups, enemies, beacon, blast door, walk-out gate, extract zone, HUD |
| `scenes/level.tscn` | Empty level node. Geometry is built in code |
| `scripts/main.gd` | Mission text, location name, win and death |
| `scripts/station_map.gd` | Map of rooms already walked |
| `scripts/level.gd` | Backgrounds, floor, rock rises, command decks |
| `scripts/player.gd` | Move, jump, dash, aim, shoot, ledge grab, jumping soldiers |
| `scripts/controls.gd` | Keyboard, mouse, and controller. Autoload `Controls` |
| `scripts/weapons.gd` | Weapon stats. Autoload `WeaponDB` |
| `scripts/art.gd` | Loads PNGs, including ones Godot has not imported yet. Autoload `Art` |
| `scripts/sfx.gd` | Shots, hits, doors, pickups, and cave or station ambience. Autoload `Sfx` |
| `scripts/save_game.gd` | Writes and reads `user://rescue.save`. Autoload `SaveGame` |
| `scripts/gun_visual.gd` | Held pistol, SMG, and scatter gun |
| `scripts/enemy.gd` | Riflemen and shield troops |
| `scripts/door.gd` | Blast door. Ignores every gun except the Scatter Gun |
| `scripts/rubble.gd` | Cave-mouth cache seal and tunnel cache seal. Same gun rule, four hits |
| `scripts/walk_gate.gd` | Walk-out gate. Opens when the armory release is taken |
| `scripts/release_pickup.gd` | Armory release. Opens the walk-out gate |
| `scripts/medkit.gd` | Health pickup. Calls `player.heal()` and stays if health is full |
| `scripts/ammo_cache.gd` | Adds ammo for a weapon the player already carries |
| `shaders/edge_fade.gdshader` | Fades the left edge of a backdrop so the next place dissolves in |
| `assets/` | Backgrounds, tiles, and character art |
| `tools/prepare_art.py` | Turns generated source images into game PNGs |
| `tools/prepare_walk.py` | Keys and aligns the walk frames for the hero, riflemen, and shields. It also removes the painted pistol from the hero frames |
| `tools/prepare_sfx.py` | Writes the original shot, hit, door, and cave sounds into `assets/sfx/` |
| `tools/*.gd` | Headless tests |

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
| 5 | Player reaches the holding room | Walk-out gate is sealed. The armory release is in Records |
| 6 | Armory release taken | Walk the crew out |
| 7 | Player enters the extract zone with the crew found and the release taken | Crew is clear |

The beacon itself is the `Beacon` node in `scenes/main.tscn`, labeled `CREW BEACON`, sitting on the ground before the waterfall climb. That label draws above the soldiers so the words stay readable. The cave-mouth seal and the tunnel cache are labeled `LOCKED MEDKIT`. Three painted crew members stand in the holding room, labeled `STATION CREW`, using `assets/crew_0.png` through `crew_2.png` and a walk frame for each. They face the door until the player reaches the holding room, then they walk out behind the player. They wait at the walk-out gate until the release is taken. The extract zone is `ExitZone` past the walk-out gate, labeled `WALK THEM OUT`. The exit stays shut until the crew has been found and the release has been taken. `tools/prepare_crew.py` keys those crew paintings. The map in the top-right marks rooms already walked.

To change the story, edit `MISSION` and `_mission_step()` together, then update the "How to play" section of `README.md`.

## The mountain

World origin is the top-left. The floor the player stands on is y = 1280. The player collision is 80 pixels tall and centered, so a character standing on that floor has position y = 1240. A surface whose top is `T` puts a standing character at `T - 40`.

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
| Above the station, y below 1020, x 5080 to 5600 | Stores |
| Above Records, y below 1020, x 8220 to 8840 | Armory |
| High passage, y below 860, x 2960 to 5160 | Service Passage |
| Return passage, y below 700, x 5820 to 9200 | Return Passage |

The cave wall is one repeating rock face, `assets/tile_rock_wall.png`, until the command arch. Steel plating starts there, at the gateway, so the mountain does not fade between photographs. Floors show a thin ground lip. Shelves, balconies, and catwalks use `assets/ledge_rock.png` and `assets/ledge_metal.png` at their real proportions, with the underside visible. A high road runs through the deep tunnels. Signs name the SMG cache, the high-road drone, the sentry, and the Scatter Gun door.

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

Command decks are one-way platforms on metal columns, built with `_add_deck()`. The blast wall is at x = 4288. It stays shut at the floor, and a gap lets the service passage cross higher up. The door scene sits at `(4288, 1080)`. Past the door, station decks climb to the stores and the passage. The passage floor is one-way, so the climb can jump up through it. The left end drops into the Deep Tunnels. Past holding, Records climbs to the armory. The return passage floor is one-way at y = 640, and the left end drops into the holding room, clear of the stores roof. The walk-out wall is at x = 9480. The gate scene sits at `(9480, 1080)` until the release is taken.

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
| TunnelSeal | `(2590, 1080)` | Tunnel cache, four scatter hits |
| TunnelMedkit | `(2640, 1236)` | Behind the tunnel cache |
| ArmoryMedkit | `(8600, 944)` | Medkit in the armory |
| ArmoryAmmo | `(8520, 944)` | SMG ammo in the armory |
| Release | `(8680, 944)` | Opens the walk-out gate |
| WalkGate | `(9480, 1080)` | Sealed until the release is taken |
| ExitZone | `(10000, 1210)` | Crew extraction, after the crew is found and the release is taken |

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

Facing follows walking. The mouse turns him after it moves, and while he stands still the gun stays on that aim. Walking without a recent mouse move returns facing to the walk, so a parked cursor does not leave him facing left. Shooting also aims at the mouse. S or Down crouches on the ground and drops from a ledge while hanging. Crouch lowers the body to 48 pixels and the gun. Low cover is 52 pixels tall, in the `cover` group, and draws in front of the player. Sight rays aim at `player.sight_point()`, the head when standing and the crouched head when down, so low rock hides a crouch and not a stand. Tall outcrops hide either. `tools/cover_test.gd` checks both.

The rescue saves to `user://rescue.save` when the place changes, when a soldier falls, when the blast door opens, every few seconds, and when the window closes. Opening the game again continues that rescue. R clears the save and starts a new rescue at the cave mouth. Headless tests do not load or write that save. `tools/save_test.gd` writes a rescue and continues it.

Sound lives in `scripts/sfx.gd`. The pistol, SMG, Scatter Gun, and enemy rifles each have their own shot. A hit, a kill, and a player wound are separate. The blast door clangs, the cave seals crack, and the walk-out gate opens with a heavier metal sound. Pickups and medkits have short tones. The cave loops a low rumble with drips. Past the command arch the station loops a quieter steel hum. `tools/prepare_sfx.py` writes those sounds. `tools/sound_test.gd` checks that they load and play.

The player starts with 20 health. Enemy shots deal 1, and a hit grants 0.85 seconds of invulnerability. A medkit restores full health. Walk-through arches keep their posts and beam as pictures, and those pieces do not block walking, jumping, or shots. Drone hit boxes cover the drone sprite, and the tunnel drone sits clear of the high-road platform so a shot from the floor can reach it. Weapon numbers live in `scripts/weapons.gd`. The pistol has infinite ammo. The SMG and Scatter Gun get their ammo when picked up. Held-weapon art and grip points live in `scripts/gun_visual.gd`. The painted pistol is removed from the hero walk frames, including the short barrel and trigger that still showed past the fingers. At the hero's 100-pixel height that leftover read as a stick. The held pistol, SMG, and Scatter Gun are drawn over the hands at a size that still reads as a gun. The grip stays in those hands, and the barrel turns with the aim, including up toward a drone. While the hero is standing still, the gun stays on the mouse after the mouse has moved. Walking without a recent mouse move returns facing to the walk. The shot leaves the barrel. The body leans a little toward the aim. `hero_visual.gd` plays eight walk frames. The first four are one step: a stride, the rear boot lifted low, both boots down, and the front boot reaching forward. Frames 4 through 7 are the next step, with the opposite boot leading. Riflemen use the same eight-frame cycle. Shield troops keep the four-frame cycle, because the shield covers the legs. The rear boot stays near the ground. Step rate follows distance traveled, about 52 pixels a step for the hero and 40 for a soldier. `tools/prepare_opposite_walk.py` builds the opposite-boot frames from the existing step frames. Standing shows the feet-together frame and a small breath. A shot kicks the body and the gun back. A shadow sits under the feet. Drones and turrets stay whole sprites.

## Art

The cave background is one repeating rock wall until the command arch, then steel. The cave floor is `assets/tile_cave_ground.png`, with a mossy rock lip along the walk line. Rock rises and shelves use the cave wall for the mass and `assets/ledge_rock.png` for the uneven top, and the rises meet the floor. The station floor is `assets/tile_metal_floor.png`. Gameplay sits on the floor at y = 1280.

Generated character and weapon art is chroma-keyed by `tools/prepare_art.py`. Source images live outside the repo. The game reads the PNGs in `assets/` through the `Art` autoload, which also loads a PNG directly if Godot has no import for it yet.

New level art should be a mass that meets the floor or a wall. A thin rectangle floating in front of the painting is what made the old shelves look fake.

## Goal

You Got Game is a side-scrolling rescue inside one mountain. The player goes in after a distress call, learns the place by walking it, finds the gun each lock asks for, and brings the station crew out. The camera stays on the side. One mission line stays on screen. The mountain should feel like one real place a person can stay in. A full rescue should last for hours because the rooms connect, lock, and reopen.

The game is tested on this computer first. Later it should be a game a person can buy and play on their own machine. Art stays original. Length comes from opening the map.

## Build checklist

Check a box only when that piece is in the running game. Take the next work from the open boxes. After a change, check what landed and leave what is still missing.

### Already built

- [x] Side-on camera, 1280 by 720, local play in Godot
- [x] Keyboard, mouse, and controller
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

### Ready to sell

- [ ] A packaged build a person can install and play without this project folder
- [ ] A title screen, pause, and a clear way to start a new rescue or continue one
- [ ] A full playthrough of the finished mountain, from the cave mouth to walking the crew out

Keep the side-on camera. Keep one mission line on screen. Add length by opening the map.

## When you change the game

1. Change the code or scene.
2. Update the section of this file that describes it.
3. Check the matching box in the build checklist only if that piece is in the running game. Leave the rest open.
4. If a player would notice, update `README.md` too.
5. Run the headless tests that cover the change. `smoke_test.gd` covers movement, the beacon, the door, and the mission advancing. The climb tests teleport to the SMG rock and the Scatter Gun deck, so a moved platform can fail them even when the game still feels fine.
6. Add a dated line to the log.

## Log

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
