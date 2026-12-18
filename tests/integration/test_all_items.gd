## Fase 2, aceptación: todos los objetos a la vez durante 60 s sin errores, sin bucles
## infinitos y respetando el presupuesto de proyectiles.
extends TestSuite


func test_all_items_sixty_seconds() -> bool:
	var main := (load("res://scenes/main/main.tscn") as PackedScene).instantiate() as Main
	main.fixed_seed = 11
	main.reward_pedestals = false
	add(main)
	tree.current_scene = main
	await tree.physics_frame
	main.give_all_items()
	var inv := main.nib.inventory
	check(inv.all_items().size() >= 12, "todos los objetos (%d)" % inv.all_items().size())
	check_eq(inv.transformations.size(), 3, "las tres transformaciones")
	var nib := main.nib
	nib.use_virtual_input = true
	nib.health.push_invulnerable()
	var max_active := 0
	var max_nodes := 0
	var dirs: Array[Vector2] = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]
	var frames := 60 * 60
	for f in frames:
		var t := float(f) / 60.0
		nib.virtual_move = Vector2(sin(t * 1.7), cos(t * 1.1)).normalized()
		nib.virtual_shoot = dirs[int(t * 2.0) % 4]
		if f % 90 == 0:
			nib.virtual_dash = true
		if f % 240 == 0:
			inv.add_charges(99)
			nib.virtual_use_item = true
		if f % 600 == 300 and inv.active_item != null:
			# Cambia de activo a mitad de la prueba (Tintero ↔ Vela ↔ Barco).
			var actives: Array[StringName] = [&"tintero_bolsillo", &"vela_lectura", &"barco_papel"]
			var next := actives[(actives.find(inv.active_item.id) + 1) % actives.size()]
			inv.add_item(ItemCatalog.get_item(next))
		if main.room.phase == CombatRoom.Phase.CLEARED:
			main.room.enemy_count = 6
			main.room.start(nib.global_position, RunManager.rng)
		await tree.physics_frame
		max_active = maxi(max_active, main.launcher.active.size())
		if f % 60 == 0:
			max_nodes = maxi(max_nodes, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
	print("  todos los objetos 60 s: kunais simultáneos máx=%d, nodos máx=%d, enemigos=%d, rechazados=%d" % [
		max_active, max_nodes, RunManager.enemies_killed, main.launcher.refused])
	check(max_active <= KunaiLauncher.MAX_ACTIVE, "presupuesto de kunais respetado (máximo %d)" % max_active)
	check(max_active > 10, "hubo mucho fuego cruzado (%d kunais a la vez)" % max_active)
	check(max_nodes < 3000, "sin explosión de nodos (máximo %d)" % max_nodes)
	check(RunManager.enemies_killed > 10, "el combate avanzó (%d enemigos)" % RunManager.enemies_killed)
	check(not nib.is_queued_for_deletion() and nib.state != Nib.State.DEAD, "Nib sigue en pie")
	nib.health.pop_invulnerable()
	return true
