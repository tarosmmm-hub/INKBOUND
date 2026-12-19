## Un objeto por piso: cada piso tiene cinco salas de combate y una sala del tesoro con un
## atril. Limpiar una sala de combate ya no da objetos.
extends TestSuite

var main: Main


func before_each() -> void:
	main = (load("res://scenes/main/main.tscn") as PackedScene).instantiate() as Main
	main.fixed_seed = 7
	add(main)
	tree.current_scene = main
	await tree.physics_frame
	await tree.physics_frame


func _pedestals() -> Array[ItemPedestal]:
	var out: Array[ItemPedestal] = []
	for p in tree.get_nodes_in_group(&"pedestals"):
		if not (p as Node).is_queued_for_deletion():
			out.append(p as ItemPedestal)
	return out


## Pasa a la siguiente sala como lo haría una puerta (sin el fundido).
func _next_room() -> void:
	for p in _pedestals():
		p.queue_free()
	main._start_room()
	await tree.process_frame


func test_floor_plan_has_one_treasure_room() -> bool:
	var positions := {}
	for s in range(1, 40):
		RunManager.seed_value = s
		for f in [1, 2, 3]:
			var plan := RunManager.floor_plan(f)
			check_eq(plan.size(), RunManager.COMBAT_ROOMS_PER_FLOOR + 1, "seis salas por piso")
			check_eq(plan.count(RunManager.ROOM_TREASURE), 1, "exactamente una sala del tesoro")
			var idx := plan.find(RunManager.ROOM_TREASURE)
			check(idx >= 2 and idx <= 4, "el tesoro nunca es la primera ni la última sala (%d)" % idx)
			positions[idx] = true
			check_eq(plan, RunManager.floor_plan(f), "misma semilla y piso, mismo plan")
	check(positions.size() == 3, "la posición del tesoro varía con la semilla")
	return true


func test_first_room_is_combat_and_clear_gives_no_item() -> bool:
	check_eq(main.room_index, 0, "empieza en la primera sala")
	check(not main.is_treasure_room(), "la primera sala es de combate")
	check(not main.room.is_treasure, "la sala sabe que no es tesoro")
	main.room.cleared.emit()
	Events.room_cleared.emit(main.room)
	await tree.process_frame
	check_eq(_pedestals().size(), 0, "limpiar una sala de combate no deja atril")
	return true


func test_exactly_one_item_per_floor() -> bool:
	for floor_n in [1, 2]:
		var peds_this_floor := 0
		var treasure_seen := 0
		for i in RunManager.COMBAT_ROOMS_PER_FLOOR + 1:
			if not (floor_n == 1 and i == 0):
				await _next_room()
			check_eq(RunManager.floor_number, floor_n, "piso %d" % floor_n)
			var peds := _pedestals()
			peds_this_floor += peds.size()
			if main.is_treasure_room():
				treasure_seen += 1
				check_eq(peds.size(), 1, "la sala del tesoro tiene un atril")
				check(peds[0].item != null and peds[0].item.in_pool, "con un objeto del pool")
				check(main.room.is_treasure and main.room.phase == CombatRoom.Phase.CLEARED, "sin combate")
				check(main.room.doors_open(), "puertas abiertas desde el principio")
				check_eq(main.room.alive.size(), 0, "sin enemigos")
				var clear := true
				for o in tree.get_nodes_in_group(&"obstacles"):
					if (o as Node2D).global_position.distance_to(peds[0].global_position) < 150.0:
						clear = false
				check(clear, "el atril queda lejos de los obstáculos")
			else:
				check_eq(peds.size(), 0, "las salas de combate no tienen atril")
		check_eq(treasure_seen, 1, "una sala del tesoro en el piso %d" % floor_n)
		check_eq(peds_this_floor, 1, "un solo objeto en el piso %d" % floor_n)
	await _next_room()
	check_eq(RunManager.floor_number, 3, "tras la última sala empieza el piso siguiente")
	check_eq(main.room_index, 0, "desde su primera sala")
	return true


func test_combat_waves_ignore_treasure_room() -> bool:
	var counts: Array[int] = []
	for i in RunManager.COMBAT_ROOMS_PER_FLOOR + 1:
		if i > 0:
			await _next_room()
		if not main.is_treasure_room():
			counts.append(main.room.enemy_count)
	check_eq(counts, [3, 4, 5, 6, 6] as Array[int], "la dificultad solo avanza con salas de combate")
	return true


func test_same_seed_same_treasure_item() -> bool:
	var first := await _treasure_item()
	main.queue_free()
	await tree.process_frame
	main = (load("res://scenes/main/main.tscn") as PackedScene).instantiate() as Main
	main.fixed_seed = 7
	add(main)
	tree.current_scene = main
	await tree.physics_frame
	check_eq(await _treasure_item(), first, "misma semilla, mismo objeto en el tesoro")
	return true


func _treasure_item() -> StringName:
	while not main.is_treasure_room():
		await _next_room()
	var peds := _pedestals()
	return peds[0].item.id if peds.size() == 1 else &""


func test_urgente_doubles_treasure() -> bool:
	main.nib.inventory.add_item(ItemCatalog.get_item(&"sello_urgente"))
	check(main.nib.inventory.use_seal(), "usa el Sello «Urgente»")
	while not main.is_treasure_room():
		await _next_room()
	check_eq(_pedestals().size(), 2, "la sala del tesoro ofrece dos atriles")
	return true


func test_hud_floor_strip() -> bool:
	var hud := main.get_node("HUD") as HUD if main.has_node("HUD") else null
	if hud == null:
		for c in main.get_children():
			if c is HUD:
				hud = c
	check(hud != null, "hay HUD")
	var st := hud.floor_strip_state()
	check_eq(st.floor, 1, "muestra el piso 1")
	check_eq((st.plan as Array).size(), 6, "seis casillas")
	check_eq(st.index, 0, "marca la sala actual")
	await _next_room()
	check_eq(hud.floor_strip_state().index, 1, "avanza al cambiar de sala")
	return true
