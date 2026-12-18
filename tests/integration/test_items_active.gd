extends ItemSuite


func test_tintero_throws_eight_and_spends_charges() -> bool:
	give(["tintero_bolsillo"])
	var inv := nib.inventory
	check_eq(inv.active_charges, 3, "llega con las 3 cargas")
	var count := [0]
	launcher.volley_fired.connect(func(_s: ShotSpec, k: Array[Kunai]) -> void: count[0] += k.size())
	nib.virtual_use_item = true
	await wait_physics(2)
	check_eq(count[0], 8, "lanza 8 kunais")
	var dirs: Dictionary[Vector2i, bool] = {}
	for k in launcher.active:
		dirs[Vector2i((k.velocity.normalized() * 10.0).round())] = true
	check_eq(dirs.size(), 8, "en 8 direcciones distintas")
	check_eq(inv.active_charges, 0, "gasta todas las cargas")
	check(not inv.use_active(), "sin cargas no se puede usar")
	for i in 3:
		Events.room_cleared.emit(null)
	check_eq(inv.active_charges, 3, "cada sala limpia suma una carga")
	check(inv.use_active(), "recargado se puede volver a usar")
	return true


func test_vela_burns_only_nearby_enemies() -> bool:
	give(["vela_lectura"])
	var near := dummy(nib.position + Vector2(250, 0))
	var far := dummy(nib.position + Vector2(700, 0))
	await wait_physics(2)
	check(nib.inventory.use_active(), "se enciende")
	check(near.is_burning() and not far.is_burning(), "solo arden los cercanos")
	await wait_seconds(3.2)
	check_near(spent(near), 6.0 * 3.5 * 0.45, 0.01, "6 tics de quemadura en 3 s")
	check_near(spent(far), 0.0, 0.001, "el lejano no recibe daño")
	check(not near.is_burning(), "la quemadura se apaga")
	return true


func test_barco_invulnerable_and_faster_for_three_seconds() -> bool:
	give(["barco_papel"])
	check(nib.inventory.use_active(), "zarpa")
	check(nib.health.is_invulnerable(), "invulnerable")
	check_near(nib.stats.move_speed, 1.3, 0.001, "+0,3 velocidad")
	check(not nib.hurtbox.receive(DamageInfo.make(1.0)), "los golpes no entran")
	await wait_seconds(3.1)
	check(not nib.health.is_invulnerable(), "a los 3 s deja de ser invulnerable")
	check_near(nib.stats.move_speed, 1.0, 0.001, "vuelve a la velocidad normal")
	return true


func test_new_active_displaces_old_one() -> bool:
	give(["tintero_bolsillo"])
	var displaced := nib.inventory.add_item(item("vela_lectura"))
	check(displaced != null and displaced.id == &"tintero_bolsillo", "el Tintero queda desplazado")
	check_eq(nib.inventory.active_item.id, &"vela_lectura", "la Vela es el nuevo activo")
	check_eq(nib.inventory.active_charges, 2, "con sus 2 cargas")
	return true


func test_seal_single_use() -> bool:
	give(["sello_urgente"])
	check(nib.inventory.seal != null, "el sello ocupa su ranura")
	nib.virtual_use_seal = true
	await wait_physics(2)
	check(nib.inventory.urgent_pending, "el próximo atril traerá dos objetos")
	check(nib.inventory.seal == null, "el sello se gasta")
	return true


func test_trinket_slot_swaps() -> bool:
	give(["clip_oxidado"])
	check_eq(nib.inventory.trinket.id, &"clip_oxidado", "la baratija ocupa su ranura")
	check(nib.inventory.passives.is_empty(), "no cuenta como pasivo")
	return true
