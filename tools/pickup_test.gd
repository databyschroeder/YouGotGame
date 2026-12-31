extends SceneTree

# Every ammo crate and medkit can be reached and taken. Ammo found early is kept for its gun.

var main: Node
var p: CharacterBody2D


func _initialize() -> void:
	call_deferred("_run")


func _start() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await _wait(6)
	for enemy in main.get_node("Enemies").get_children():
		enemy.queue_free()
	p = main.get_node("Player")


func _wait(n: int) -> void:
	for i in n:
		await physics_frame


func _stand(at: Vector2) -> void:
	p.global_position = at
	p.velocity = Vector2.ZERO
	await _wait(5)


func _gone(n) -> bool:
	return not is_instance_valid(n) or n.is_queued_for_deletion()


func _run() -> void:
	root.get_node("Controls").scripted = true
	await _start()

	# Scatter ammo before the Scatter Gun.
	var early: Node2D = main.get_node("Pickups/GalleryAmmo")
	var extra: int = early.amount
	await _stand(early.global_position)
	if not _gone(early) or p.unlocked.get("scatter", false) or p.weapon_id != "pistol":
		return _fail("Early scatter ammo was not stored")
	var data: Dictionary = main._snapshot()
	main.queue_free()
	await process_frame
	await _start()
	main.load_rescue(data)
	await _wait(3)
	p.unlock_weapon("scatter")
	var base: int = root.get_node("WeaponDB").get_weapon("scatter")["ammo"]
	if p.ammo["scatter"] != base + extra:
		return _fail("Stored ammo was lost. scatter=%d" % p.ammo["scatter"])
	p.unlock_weapon("smg")

	# A medkit waits at full health, then heals a hit taken while standing on it.
	var kit: Node2D = main.get_node("WoodsMedkit")
	await _stand(Vector2(kit.global_position.x, 1240))
	if _gone(kit):
		return _fail("Medkit was used at full health")
	p.take_weapon_hit(1)
	await _wait(4)
	if not _gone(kit) or p.health != p.max_health:
		return _fail("Medkit did not heal a hit taken while standing on it")

	# A sealed door tells you how to open it once you are close enough.
	await _stand(Vector2(1602, 860))
	main.arrival_timer = 0.0
	main._prompt_actions()
	if not main.message_label.text.contains("breach charge"):
		return _fail("No prompt beside the gallery seal: " + main.message_label.text)
	p.charges = 1
	main._prompt_actions()
	if not main.message_label.text.contains("Press F"):
		return _fail("Seal prompt did not say how to use the charge: " + main.message_label.text)

	# Every pickup in the world.
	var items := []
	for n in main.get_children() + main.get_node("Pickups").get_children():
		if n is StaticBody2D:
			n.queue_free()
		elif n is Area2D and n.get_script() and n.get_script().resource_path.get_file() in ["medkit.gd", "ammo_cache.gd"]:
			items.append(n)
	await _wait(2)
	var space := p.get_world_2d().direct_space_state
	for n in items:
		if _gone(n):
			continue
		var id := String(n.name)
		var at: Vector2 = n.global_position
		var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(at - Vector2(0, 20), at + Vector2(0, 200), 1))
		if hit.is_empty() or hit["position"].y - at.y > 60.0:
			return _fail("%s floats out of reach at %s" % [id, at])
		p.health = 5
		await _stand(Vector2(at.x, hit["position"].y - 40.0))
		if not _gone(n):
			return _fail("%s could not be picked up at %s" % [id, at])
	print("PICKUP_TEST_PASS")
	quit(0)


func _fail(message: String) -> void:
	print("PICKUP_TEST_FAIL: " + message)
	quit(1)
