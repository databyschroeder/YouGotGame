extends RefCounted

# Words for the How to play guide. {name} is filled in with the control for the chosen device.

const DEVICES := ["Keyboard", "Controller", "Touch"]

# name: [action, keyboard, controller, touch]
const KEYS := {
	"move": ["Move", "A / D or arrows", "Left stick", "Left stick"],
	"jump": ["Jump", "Space or W", "A", "Jump"],
	"dash": ["Dash", "Shift", "B", "Dash"],
	"aim": ["Aim", "Mouse", "Right stick", "Drag on the right"],
	"shoot": ["Shoot", "Left click", "Right trigger", "Shoot"],
	"gun": ["Switch weapon", "Q / E or wheel", "LB / RB", "Gun"],
	"crouch": ["Crouch", "S or Down", "Left stick down", "Crouch"],
	"use": ["Knock out / use", "F", "X", "Knock"],
	"drop": ["Drop through a platform", "S + Space", "Stick down + A", "Crouch + Jump"],
	"grapple": ["Grapple", "C or right click", "Left trigger", "Grapple"],
	"path": ["Show the blue path", "L", "Y", "Path"],
	"goal": ["Show your small goal", "G", "D-pad up", "Goal"],
	"map": ["Hide or show the map", "M", "Back", "Map"],
	"pause": ["Pause", "Esc or P", "Start", "Pause"],
}

# Shorter wording inside sentences.
const INLINE := {
	"down": ["F", "X", "Down"],
	"letgo": ["Space", "A", "Jump"],
	"climb": ["Space or W", "A", "Jump"],
	"steer": ["A or D", "left or right", "left or right"],
	"off": ["S", "down", "away from the ledge"],
	"grapple": ["C or right click", "the left trigger", "Grapple"],
	"crouch": ["S", "down on the left stick", "Crouch"],
	"drop": ["S + Space", "down + A", "Crouch + Jump"],
}

# Each page: title, intro, and entries of [icon, heading, text].
const PAGES := [
	{
		"title": "Your mission",
		"intro": "The Iron Guard has taken a civilian station inside the mountain and locked every way out.",
		"entries": [
			["beacon", "Find the crew", "Follow their distress beacon into the mountain. The crew waits in the holding room while you clear the way."],
			["key", "Open the route", "Gates block the mountain, the woods, the city, and an office building. Each one needs a gun, key, or tool found nearby."],
			["exit", "Call them out", "Reach the green extract at the far end of the office building to bring the crew to safety."],
			["path", "Stuck?", "Press {path} for a blue line to your next goal, or {goal} to read what that goal is."],
			["save", "Saving", "The game saves as you play, and you have 10 save slots. If you are dropped, you retry from your last checkpoint with full health."],
		],
	},
	{"title": "Controls", "controls": true},
	{
		"title": "Moving around",
		"intro": "",
		"entries": [
			["jump", "Jump and dash", "Press {jump} to jump and {dash} for a quick burst. A dash carries you past soldiers, and shots miss you while you dash."],
			["ledge", "Grab a ledge", "Jump toward the end of a ledge and you catch it on the way down. Press {climb} to climb up, or hold {off} to let go."],
			["deck", "Platforms and ladders", "Jump up through thin platforms and ladders. To come back down through one, use {drop}."],
			["grate", "Floor grates", "Stand on a yellow-striped grate and press {down} to slide to the level below. Jump up the ladder to climb out."],
			["cover", "Cover", "Use {crouch} to crouch behind a low rock or crate, and soldiers lose sight of you. Stand up to shoot over it."],
		],
	},
	{
		"title": "Fighting",
		"intro": "You start with 20 health. Each hit costs 1.",
		"entries": [
			["rifle", "Riflemen", "They stop and shoot when they see you. Keep moving and fire back."],
			["shield", "Shield troops", "Their shield slows your shots from the front. Use the Scatter Gun, get behind them, or keep firing."],
			["drone", "Sentries and drones", "Sentry guns stay put and drones hover. Both watch in every direction, so you cannot sneak up on them."],
			["knock", "Knock out", "Walk up behind a soldier who is facing away and press {use}. Crouching lets you get closer before he hears you."],
			["jump", "Get past", "You can jump over a soldier or dash through one. You do not have to defeat every guard."],
		],
	},
	{
		"title": "Weapons and supplies",
		"intro": "Walk over an item to pick it up.",
		"entries": [
			["pistol", "Pistol", "Your starting gun. It never runs out of ammo."],
			["smg", "SMG", "Fires very fast. Blue crates hold SMG ammo."],
			["scatter", "Scatter Gun", "A wide blast for close range. Orange crates hold its shells. Only this gun breaks the blast door and rock seals."],
			["medkit", "Medkit", "Restores full health. If you are not hurt, it stays where it is for later."],
			["armor", "Body armor", "Adds 4 to your maximum health for the rest of the rescue. It is hidden in side areas."],
			["ammo", "Ammo", "Switch weapons with {gun}. Ammo for a gun you have not found yet is kept until you find it."],
		],
	},
	{
		"title": "Locks and keys",
		"intro": "Signs near a lock tell you what opens it.",
		"entries": [
			["rock", "Blast door and rock seals", "Shoot them with the Scatter Gun until they break."],
			["key", "Keys and passes", "Picking one up opens its gate right away. Look above or behind the gate if the way ahead is shut. The sluice wheel opens the timber yard, the drain valve opens the alley gate, and the plant breaker opens the server stair."],
			["charge", "Breach charges", "Stand beside a sealed door and press {use}. The line at the bottom tells you when you are close enough. Each charge opens one door. Sealed rooms hold extra supplies."],
			["cache", "Hidden caches", "Look behind brush, tarps, odd wall panels, and cracked rock. The map counts how many you have found."],
		],
	},
	{
		"title": "The grapple",
		"intro": "Steel rings hang near high ledges and wide gaps. You need the grapple to use them.",
		"entries": [
			["grapple", "Where to get it", "After you find the crew, go down the grate in the holding room. Their engineer has the grapple at the bottom of the lower levels."],
			["ring_off", "Orange ring", "You do not have the grapple yet. Come back later."],
			["ring_on", "Green ring", "The ring is in reach. Press {grapple} and it pulls you up onto the ledge."],
			["ring_hang", "Ring with a dot", "You hang from this one. Press {grapple} again to swing to the next ring. Hold {steer} to choose a direction, or press {letgo} to let go."],
		],
	},
	{
		"title": "Finding your way",
		"intro": "The line at the bottom of the screen tells you what to do next.",
		"entries": [
			["path", "Blue path", "Press {path} to show a line that leads to your next goal. Press it again to hide the line."],
			["goal", "Small goal", "Press {goal} to show your current goal and the ones still ahead."],
			["map", "Map", "Rooms fill in as you explore. Faint outlines are rooms nearby, and gold rooms are hidden caches. Press {map} to hide or show it."],
			["map", "Full map", "Pause with {pause} and choose Map. Next area switches between the mountain, the woods, and the city."],
		],
	},
	{
		"title": "Saving and loading",
		"intro": "You have 10 save slots. Each one holds its own rescue.",
		"entries": [
			["save", "Saving as you play", "Your progress saves by itself into the slot you are playing. Your other slots stay as they are."],
			["new_slot", "Start another rescue", "Choose New rescue and pick an empty slot. Your earlier rescue is kept, and you can go back to it any time."],
			["copy_slot", "Save by hand", "Pause with {pause} and choose Save game. Pick another slot to keep playing there and leave a copy in the old one."],
			["load_slot", "Load a rescue", "Choose Load game on the title screen or in the pause menu. Continue rescue opens the one you played last."],
			["drop_slot", "Delete a save", "On the Load game screen, choose Delete a save. The game always asks before it erases or replaces a save."],
		],
	},
	{
		"title": "Walkthrough: mountain",
		"intro": "Step-by-step directions. Skip this page to explore on your own.",
		"steps": [
			"Head right to the crew beacon.",
			"Climb the rock above the falls and take the SMG.",
			"Cross the Deep Tunnels and take the Scatter Gun on the decks in the Command Complex.",
			"Shoot the blast door with the Scatter Gun until it breaks.",
			"Find the crew in the holding room.",
			"Go down the floor grate at the right end of the holding room.",
			"Follow the arrows: left, down, right, down, then left to the engineer. Take the grapple.",
			"Go right to the spillway. Grapple up the left wall and across the gap.",
			"Grapple up the lift shaft into Gate Control and take the release.",
			"Grapple up through the hatch and head right out of the mountain.",
		],
	},
	{
		"title": "Walkthrough: beyond",
		"intro": "From the woods to the extract.",
		"steps": [
			"Climb to the fire lookout and take the winch handle.",
			"Climb to the ranger cabin and take the cabin key.",
			"On the logging road, go down the hatch into the culvert.",
			"Grapple the culvert gap, go down the shaft, and take the sluice wheel.",
			"Climb back out. The timber yard is open. Climb the sawmill.",
			"Cross the catwalk and take the checkpoint pass in the signal cab.",
			"On the city street, go down the hatch into the storm drain.",
			"Grapple the drain gap, go down the shaft, and take the drain valve.",
			"Climb out into the alley and take the building key on the fire escape.",
			"In the lobby, go down the hatch and take the plant breaker.",
			"Climb out, enter the server room, and take the override.",
			"Come back down and reach the green extract.",
		],
	},
]
