extends SceneTree

# Travels to every hidden cache past the mountain with real movement and checks the map and rewards.

const Bot := preload("res://tools/route_bot.gd")

var main: Node
var bot
var map: Control


func _initialize() -> void:
	call_deferred("_run")


func _steps(list: Array) -> bool:
	for s in list:
		var ok := false
		match s[0]:
			"walk":
				ok = await bot.walk(s[1])
			"hop":
				ok = await bot.hop(s[1], s[2])
			"climb":
				ok = await bot.climb(s[1], s[2])
			"breach":
				await bot.settle()
				await bot.press("takedown")
				ok = main.get_node_or_null(s[1]) == null
				if not ok:
					bot.fail("Breach did not open " + s[1])
		if not ok:
			return false
	return true


func _run() -> void:
	Engine.physics_ticks_per_second = 240
	Engine.time_scale = 4.0
	Engine.max_physics_steps_per_frame = 16
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	for i in 8:
		await physics_frame
	for enemy in main.get_node("Enemies").get_children():
		enemy.queue_free()
	bot = Bot.new(self, main)
	map = main.get_node("HUD/Map")
	var p = bot.player
	p.unlock_weapon("smg")
	p.unlock_weapon("scatter")
	# The cache walk crosses the catwalk past the chained yard gate.
	main.locks["sluice"] = true
	main.locks["valve"] = true
	main.locks["breaker"] = true
	for gate_name in ["YardGate", "YardChain", "Level/Geometry/Route/YardWall", "AlleyGate", "Level/Geometry/Route/AlleyWall", "StairGate", "Level/Geometry/Route/StairWall"]:
		var gate := main.get_node_or_null(gate_name)
		if gate:
			gate.queue_free()
	await physics_frame
	await physics_frame

	if map.visited.get("Hide", false) or map.found_caches() != 0:
		return _fail("A hidden cache was on the map before it was found")

	var runs := [
		["Hide", 10400.0, [["climb", 10600.0, 960.0], ["walk", 10710.0]]],
		["Poacher", 12900.0, [["climb", 13040.0, 1000.0], ["walk", 13130.0], ["hop", 13220.0, 880.0], ["walk", 13310.0], ["hop", 13530.0, 600.0], ["walk", 12890.0]]],
		["Deck", 16850.0, [["climb", 16850.0, 600.0], ["walk", 18310.0], ["walk", 16600.0], ["climb", 15880.0, 900.0], ["walk", 15945.0], ["breach", "HoldSeal"], ["walk", 16210.0]]],
		["Tower", 16850.0, [["climb", 16850.0, 600.0], ["walk", 20150.0]]],
		["Stash", 21830.0, [["climb", 21830.0, 600.0], ["walk", 21190.0], ["walk", 21020.0], ["climb", 23300.0, 640.0], ["walk", 23375.0], ["breach", "StashSeal"], ["walk", 23710.0]]],
		["Loft", 25590.0, [["climb", 25590.0, 600.0], ["climb", 27060.0, 340.0], ["walk", 27290.0]]],
	]
	var expected := 20
	for run in runs:
		p.global_position = Vector2(run[1], 1240)
		p.velocity = Vector2.ZERO
		await bot.settle()
		if not await _steps(run[2]):
			return _fail("%s: %s" % [run[0], bot.error])
		await process_frame
		await process_frame
		expected += 4
		if not map.visited.get(run[0], false):
			return _fail("Map did not fill " + run[0])
		if p.max_health != expected:
			return _fail("Armor in %s was not collected. max=%d pos=%s" % [run[0], p.max_health, p.global_position])
		print("  ok  ", run[0])

	# The older sealed rooms in the mountain open too.
	p.charges = 1
	p.global_position = Vector2(1540, 860)
	if not await _steps([["breach", "GallerySeal"]]):
		return _fail(bot.error)

	main.save_rescue(true)
	var save := root.get_node("SaveGame")
	var data: Dictionary = save.read_save()
	save.clear_save()
	main.queue_free()
	await process_frame
	var again: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(again)
	current_scene = again
	await process_frame
	again.load_rescue(data)
	await process_frame
	await process_frame
	if again.get_node("Player").max_health != expected or again.get_node_or_null("HoldSeal") != null or again.get_node_or_null("ClosetArmor") != null:
		return _fail("Caches and armor did not survive a save")
	if again.get_node("HUD/Map").found_caches() != 7:
		return _fail("Found caches were lost from the map")
	again.queue_free()
	await process_frame
	var old: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(old)
	current_scene = old
	await process_frame
	old.load_rescue({"x": 1200.0, "y": 1240.0, "gone": ["Pickups/TreeAmmo", "TreeMedkit", "Enemies/MouthA"]})
	await process_frame
	await process_frame
	if old.get_node_or_null("Pickups/TreeAmmo") == null or old.get_node_or_null("TreeMedkit") == null or old.get_node_or_null("Enemies/MouthA") != null:
		return _fail("An older save did not carry over correctly")
	print("CACHE_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	print("CACHE_TEST_FAIL: " + message)
	quit(1)
