extends TestSuite

var main: Main


func before_each() -> void:
	main = (load("res://scenes/main/main.tscn") as PackedScene).instantiate() as Main
	main.fixed_seed = 7
	add(main)
	tree.current_scene = main
	await tree.physics_frame
	await tree.physics_frame


func _item(id: String) -> ItemData:
	return ItemCatalog.get_item(StringName(id))


func test_pick_up_passive_from_pedestal() -> bool:
	var ped := main.spawn_pedestal(_item("plumin_acero"), main.nib.global_position + Vector2(0, 300))
	await tree.physics_frame
	main.nib.global_position = ped.global_position
	await wait_physics(3)
	check(main.nib.inventory.has_item(&"plumin_acero"), "Nib recoge el objeto al tocar el atril")
	check(ped.item == null, "el atril queda vacío")
	check(main.nib.visual.is_holding_up(), "Nib levanta el objeto sobre la cabeza")
	return true


func test_active_swap_leaves_old_on_pedestal() -> bool:
	main.nib.inventory.add_item(_item("tintero_bolsillo"))
	var ped := main.spawn_pedestal(_item("vela_lectura"), main.nib.global_position + Vector2(0, 300))
	await tree.physics_frame
	main.nib.global_position = ped.global_position
	await wait_physics(3)
	check_eq(main.nib.inventory.active_item.id, &"vela_lectura", "toma la Vela")
	check(ped.item != null and ped.item.id == &"tintero_bolsillo", "el Tintero queda en el atril")
	await wait_physics(10)
	check_eq(main.nib.inventory.active_item.id, &"vela_lectura", "no lo recoge otra vez sin salir del atril")
	main.nib.global_position = ped.global_position + Vector2(0, 300)
	await wait_physics(3)
	main.nib.global_position = ped.global_position
	await wait_physics(3)
	check_eq(main.nib.inventory.active_item.id, &"tintero_bolsillo", "al volver a entrar lo cambia de nuevo")
	return true


func test_room_clear_spawns_reward_pedestal() -> bool:
	main.room.cleared.emit()
	await tree.process_frame
	var peds := tree.get_nodes_in_group(&"pedestals")
	check_eq(peds.size(), 1, "una sala limpia deja un atril")
	if peds.size() == 1:
		var ped := peds[0] as ItemPedestal
		check(ped.item != null and ped.item.in_pool, "con un objeto del pool")
		var obstacle_free := true
		for o in tree.get_nodes_in_group(&"obstacles"):
			if (o as Node2D).global_position.distance_to(ped.global_position) < 150.0:
				obstacle_free = false
		check(obstacle_free, "lejos de los obstáculos")
	return true


func test_urgente_brings_two_pedestals() -> bool:
	main.nib.inventory.add_item(_item("sello_urgente"))
	check(main.nib.inventory.use_seal(), "usa el sello")
	var peds := main.spawn_reward()
	check_eq(peds.size(), 2, "el siguiente atril trae dos objetos")
	if peds.size() == 2:
		check(peds[0].item.id != peds[1].item.id, "distintos")
	check(not main.nib.inventory.urgent_pending, "el efecto se consume")
	check_eq(main.spawn_reward().size(), 1, "el siguiente vuelve a ser uno")
	return true


func test_new_run_starts_with_empty_inventory() -> bool:
	main.give_all_items()
	check(main.nib.inventory.all_items().size() >= 12, "con todos los objetos")
	check(main.nib.inventory.transformations.size() == 3, "y las tres transformaciones")
	# Nueva expedición: una escena Main nueva (como reload_current_scene).
	main.queue_free()
	await tree.process_frame
	main = (load("res://scenes/main/main.tscn") as PackedScene).instantiate() as Main
	add(main)
	tree.current_scene = main
	await tree.physics_frame
	var inv := main.nib.inventory
	check(inv.all_items().is_empty(), "inventario vacío")
	check(inv.transformations.is_empty() and inv.synergies.is_empty(), "sin transformaciones ni sinergias")
	check_eq(main.nib.pipeline.modifiers.size(), 0, "sin modificadores de kunai")
	check_near(main.nib.stats.damage, 3.5, 0.001, "estadísticas base")
	check_eq(RunManager.items_picked, 0, "contador de objetos a cero")
	return true
