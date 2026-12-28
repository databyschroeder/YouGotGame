# Developer guide

This is the living guide for building You Got Game. `README.md` is for someone playing the game. This file is for changing it.

Update this guide in the same change as the code. If a change moves a pickup, adds a room, changes a control, or replaces a system, edit the matching section below and add a line to the log at the bottom.

## What this is right now

A Godot 4.8 side-scroller. The camera stays locked to the side. One continuous mountain, 5120 by 1440 pixels, runs from the cave mouth to extraction. The on-screen job is a rescue: reach the crew beacon, take the SMG, take the Scatter Gun, break the blast door, and walk the station crew out.

There are no phase walls. Location names change as the player walks. The only hard lock is the command blast door, and only the Scatter Gun breaks it.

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
```

Each test prints a `*_PASS` line and exits 0. A connected controller can play the window by itself while you are trying to look at it. The headless tests do not use that controller.

## Where things live

| Path | Job |
| --- | --- |
| `project.godot` | Name, window, input map, autoloads, gravity |
| `scenes/main.tscn` | The run: player, pickups, enemies, beacon, blast door, extract zone, HUD |
| `scenes/level.tscn` | Empty level node. Geometry is built in code |
| `scripts/main.gd` | Mission text, location name, win and death |
| `scripts/level.gd` | Backgrounds, floor, rock rises, command decks |
| `scripts/player.gd` | Move, jump, dash, aim, shoot, ledge grab, jumping soldiers |
| `scripts/controls.gd` | Keyboard, mouse, and controller. Autoload `Controls` |
| `scripts/weapons.gd` | Weapon stats. Autoload `WeaponDB` |
| `scripts/art.gd` | Loads PNGs, including ones Godot has not imported yet. Autoload `Art` |
| `scripts/gun_visual.gd` | Held pistol, SMG, and scatter gun |
| `scripts/enemy.gd` | Riflemen and shield troops |
| `scripts/door.gd` | Blast door. Ignores every gun except the Scatter Gun |
| `scripts/rubble.gd` | Cave-mouth cache seal. Same gun rule, four hits |
| `scripts/medkit.gd` | Health pickup. Calls `player.heal()` and stays if health is full |
| `scripts/ammo_cache.gd` | Adds ammo for a weapon the player already carries |
| `shaders/edge_fade.gdshader` | Fades the left edge of a backdrop so the next place dissolves in |
| `assets/` | Backgrounds, tiles, and character art |
| `tools/prepare_art.py` | Turns generated source images into game PNGs |
| `tools/prepare_walk.py` | Keys and aligns the walk frames for the hero, riflemen, and shields. It also removes the painted pistol from the hero frames |
| `tools/*.gd` | Headless tests |

`scripts/phase_gate.gd` and `scenes/phase_gate.tscn` are leftover from the sealed-phase version. Nothing in `main.tscn` instances them.

## Mission

`scripts/main.gd` owns the job text. `MISSION` is the list of lines. `_mission_step()` picks the line from player position and gear:

| Step | When it shows | Line |
| --- | --- | --- |
| 0 | Start | Reach the crew beacon |
| 1 | Player x is past 1180 and y is below 1100 | Climb the falls and take the SMG |
| 2 | SMG unlocked | Cross the tunnels and find the Scatter Gun |
| 3 | Scatter Gun unlocked | Break the blast door, and the locked medkit opens with the same gun |
| 4 | Door opened | Walk the crew out |
| 5 | Player enters the extract zone after the door is open | Crew is clear |

The beacon itself is the `Beacon` node in `scenes/main.tscn`, labeled `CREW BEACON`, sitting on the ground before the waterfall climb. That label draws above the soldiers so the words stay readable. The cave-mouth seal is labeled `LOCKED MEDKIT`. Three painted crew members stand past the blast door, labeled `STATION CREW`, using `assets/crew_0.png` through `crew_2.png` and a walk frame for each. They face the door until the player reaches them, then they walk out behind the player. The extract zone is `ExitZone` at the far right of the command complex, labeled `WALK THEM OUT`. `tools/prepare_crew.py` keys those crew paintings.

To change the story, edit `MISSION` and `_mission_step()` together, then update the "How to play" section of `README.md`.

## The mountain

World origin is the top-left. The floor the player stands on is y = 1280. The player collision is 80 pixels tall and centered, so a character standing on that floor has position y = 1240. A surface whose top is `T` puts a standing character at `T - 40`.

Places, from `PLACES` in `scripts/main.gd`:

| x | Place |
| --- | --- |
| 0 to 1280 | Cave Mouth |
| 1280 to 2560 | Waterfall Cavern. Arrival line plays once |
| 2560 to 3840 | Deep Tunnels. Arrival line plays once |
| 3840 to 5120 | Command Complex. Arrival line plays once |

The cave wall is one repeating rock face, `assets/tile_rock_wall.png`, until the command arch. Steel plating starts there, at the gateway, so the mountain does not fade between photographs. Floors show a thin ground lip. Shelves, balconies, and catwalks use `assets/ledge_rock.png` and `assets/ledge_metal.png` at their real proportions, with the underside visible. A high road runs through the deep tunnels. Signs name the SMG cache, the high-road drone, the sentry, and the Scatter Gun door.

Walk-through arches, built by `_add_arch()`:

| x | Name on the arch | Material |
| --- | --- | --- |
| 1000 | Waterfall Cavern | Rock |
| 2520 | Deep Tunnels | Rock |
| 3630 | Command Complex | Steel |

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

Command decks are one-way platforms on metal columns, built with `_add_deck()`. The blast wall is a solid at x = 4288 from y = 40 down to the door. The door scene sits at `(4288, 1080)`.

Important scene positions in `scenes/main.tscn`:

| Node | Position | Notes |
| --- | --- | --- |
| Player | `(280, 1240)` | Cave mouth spawn, to the right of the sealed cache |
| CacheSeal | `(160, 1080)` | Rock seal, 200 pixels tall, four scatter hits |
| Medkit | `(96, 1236)` | Heals 3, only if the player is hurt |
| Beacon | `(1220, 1248)` | Distress marker |
| SMG | `(1720, 1048)` | On the cache rock |
| Scatter | `(4160, 1048)` | On the command deck |
| Door | `(4288, 1080)` | Six scatter hits |
| ExitZone | `(5000, 1210)` | Crew extraction |

If you move a rock, move the pickup or enemy that stands on it. A standing body belongs at `top - 40`.

## Player, combat, and collision

Jump velocity is -740 and gravity is 1800, so a full jump clears about 150 pixels. That is enough for the 100-pixel rock steps and for hopping a soldier. Soldiers are solid. While the player's feet are above an enemy's head, or while dashing, the player ignores that enemy and passes over.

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

The player starts with 10 health. Enemy shots deal 1, and a hit grants 0.85 seconds of invulnerability. A medkit restores 3. Weapon numbers live in `scripts/weapons.gd`. The pistol has infinite ammo. The SMG and Scatter Gun get their ammo when picked up. Held-weapon art and grip points live in `scripts/gun_visual.gd`. The painted pistol is removed from the hero walk frames, including the short barrel and trigger that still showed past the fingers. At the hero's 100-pixel height that leftover read as a stick. The held pistol, SMG, and Scatter Gun are drawn over the hands at a size that still reads as a gun. The grip stays in those hands, and the barrel turns with the aim, including up toward a drone. While the hero is standing still, the gun stays on the mouse after the mouse has moved. Walking without a recent mouse move returns facing to the walk. The shot leaves the barrel. The body leans a little toward the aim. `hero_visual.gd` and `enemy_visual.gd` play four walk frames in step order: a stride, the rear boot lifted low, both boots down, and the front boot reaching forward. The rear boot stays near the ground. Step rate follows distance traveled, about 52 pixels a step for the hero and 40 for a soldier. Standing shows the feet-together frame and a small breath. A shot kicks the body and the gun back. A shadow sits under the feet. Drones and turrets stay whole sprites.

## Art

Backgrounds are four 1280-wide paintings placed edge to edge at y = 0 and scaled to 1280 tall. Gameplay sits on the bottom of that view, on the floor at y = 1280. A rock shore sprite covers the painted water from x = 1280 to x = 3840 so soldiers are not standing in the lake.

Generated character and weapon art is chroma-keyed by `tools/prepare_art.py`. Source images live outside the repo. The game reads the PNGs in `assets/` through the `Art` autoload, which also loads a PNG directly if Godot has no import for it yet.

New level art should be a mass that meets the floor or a wall. A thin rectangle floating in front of the painting is what made the old shelves look fake.

## What we are building toward

The mountain should keep feeling like one place a person can stay in for a long time. The next growth, after this rescue slice, is:

- More rooms behind the blast door, and another return passage besides the cave-mouth medkit and the waterfall balcony. The mountain is still one screen-width per place. Hours of play means more of these connected places, not a longer straight hall.
- Side rooms with ammo and a shortcut. The cave-mouth medkit is the first of these.
- A map of the rooms you have opened.
- Ground and shelves shaped to the rock already painted in the backgrounds, so the collision and the picture are the same shape.

Keep the side-on camera. Keep one mission line on screen. Add length by opening the map, not by stacking another sealed room on the end.

## When you change the game

1. Change the code or scene.
2. Update the section of this file that describes it.
3. If a player would notice, update `README.md` too.
4. Run the headless tests that cover the change. `smoke_test.gd` covers movement, the beacon, the door, and the mission advancing. The climb tests teleport to the SMG rock and the Scatter Gun deck, so a moved platform can fail them even when the game still feels fine.
5. Add a dated line to the log.

## Log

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
