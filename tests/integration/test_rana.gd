extends TestSuite

var world: Node2D
var rana: RanaPliegue
var dummy: CharacterBody2D


func before_each() -> void:
	world = add(Node2D.new()) as Node2D
	tree.current_scene = world
	dummy = CharacterBody2D.new()
	dummy.add_to_group(&"player")
	dummy.position = Vector2(700, 500)
	world.add_child(dummy)
	rana = (load("res://scenes/enemies/rana_pliegue.tscn") as PackedScene).instantiate() as RanaPliegue
	rana.position = Vector2(400, 500)
	world.add_child(rana)
	await tree.physics_frame


func test_full_behaviour_cycle() -> bool:
	await wait_seconds(4.0)
	for s: RanaPliegue.State in [RanaPliegue.State.SPAWN, RanaPliegue.State.IDLE, RanaPliegue.State.CROUCH,
			RanaPliegue.State.JUMP, RanaPliegue.State.LAND, RanaPliegue.State.RECOVER]:
		check(rana.visited.has(s), "recorre el estado %s" % RanaPliegue.State.keys()[s])
	return true


func test_telegraph_is_readable() -> bool:
	check(rana.crouch_time >= 0.4, "la anticipación dura al menos 0,4 s")
	var started := -1.0
	var t := 0.0
	while t < 3.0:
		await tree.physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
		if rana.state == RanaPliegue.State.CROUCH and started < 0.0:
			started = t
		if rana.state == RanaPliegue.State.JUMP and started >= 0.0:
			check(t - started >= 0.4, "salta tras ≥0,4 s de aviso (%.2f s)" % (t - started))
			return true
	check(false, "llegó a saltar")
	return true


func test_jump_moves_towards_player_and_contact_off_in_air() -> bool:
	var start := rana.global_position
	var saw_air_contact_off := false
	for i in 240:
		await tree.physics_frame
		if rana.is_airborne() and not rana.contact.active:
			saw_air_contact_off = true
	check(saw_air_contact_off, "no hace daño por contacto en el aire")
	check(rana.global_position.distance_to(dummy.global_position) < start.distance_to(dummy.global_position), "se acerca al jugador")
	return true


func test_spits_ink_on_landing() -> bool:
	var blobs := 0
	for i in 240:
		await tree.physics_frame
		blobs = maxi(blobs, tree.get_nodes_in_group(&"enemy_projectiles").size())
	check(blobs >= rana.spit_count, "escupe %d bocanadas al aterrizar (vistas: %d)" % [rana.spit_count, blobs])
	return true


func test_dies_once_and_emits_defeated() -> bool:
	var count := [0]
	rana.defeated.connect(func(_e: Enemy) -> void: count[0] += 1)
	for i in 6:
		rana.health.take_damage(DamageInfo.make(3.5, null, Vector2.RIGHT, 100.0))
	await wait_physics(2)
	check_eq(count[0], 1, "defeated una sola vez")
	check(rana.is_dead, "queda muerta")
	await wait_seconds(0.4)
	check(not is_instance_valid(rana), "se libera tras la animación de muerte")
	return true
