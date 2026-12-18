extends ItemSuite

var volleys: Array[ShotSpec] = []


func before_each() -> void:
	await super()
	volleys.clear()
	launcher.volley_fired.connect(func(s: ShotSpec, _k: Array[Kunai]) -> void: volleys.append(s))


func _fire_from(origin: Vector2, dir: Vector2) -> Array[Kunai]:
	var spec := nib.make_shot_spec(dir)
	spec.origin = origin
	spec.inherited_velocity = Vector2.ZERO
	return launcher.fire(spec)


func test_tijeras_throws_two_parallel_kunais() -> bool:
	give(["tijeras_plegables"])
	await throw_once(Vector2.RIGHT)
	check_eq(launcher.active.size(), 2, "dos kunais por lanzamiento")
	if launcher.active.size() == 2:
		var gap := absf(launcher.active[0].global_position.y - launcher.active[1].global_position.y)
		check_near(gap, 30.0, 2.0, "en paralelo, separados 30 px")
	return true


func test_without_aguja_kunai_stops_at_first_enemy() -> bool:
	var a := dummy(Vector2(650, 500))
	var b := dummy(Vector2(850, 500))
	await wait_physics(2)
	_fire_from(Vector2(400, 500), Vector2.RIGHT)
	await wait_seconds(0.8)
	check(spent(a) > 0.0, "golpea al primero")
	check_near(spent(b), 0.0, 0.001, "control: el segundo queda intacto")
	return true


func test_aguja_pierces_enemies() -> bool:
	give(["aguja_plata"])
	var a := dummy(Vector2(650, 500))
	var b := dummy(Vector2(850, 500))
	await wait_physics(2)
	_fire_from(Vector2(400, 500), Vector2.RIGHT)
	await wait_seconds(0.8)
	check(spent(a) > 0.0 and spent(b) > 0.0, "un kunai atraviesa y golpea a los dos")
	return true


func test_rana_bolsillo_bounces_off_walls() -> bool:
	give(["rana_bolsillo"])
	wall(Rect2(700, 300, 40, 400))
	var ks := _fire_from(Vector2(400, 500), Vector2.RIGHT)
	await wait_seconds(0.5)
	var k := ks[0]
	check(k.active, "sigue en el aire tras tocar la pared")
	check_eq(k.bounced, 1, "rebotó una vez")
	check(k.velocity.x < 0.0, "ahora vuela hacia la izquierda")
	check(k.global_position.x < 700.0, "no atraviesa la pared")
	return true


func test_polilla_homes_toward_enemy() -> bool:
	var target := dummy(Vector2(800, 360))
	await wait_physics(2)
	_fire_from(Vector2(400, 500), Vector2.RIGHT)
	await wait_seconds(0.9)
	check_near(spent(target), 0.0, 0.001, "control: sin la Polilla el kunai pasa de largo")
	give(["polilla_prensada"])
	_fire_from(Vector2(400, 500), Vector2.RIGHT)
	await wait_seconds(1.2)
	check(spent(target) > 0.0, "con la Polilla Prensada el kunai gira y lo alcanza")
	return true


func test_sello_marks_and_doubles_damage() -> bool:
	give(["sello_encuadernador"])
	var d := dummy(Vector2(700, 500))
	await wait_physics(2)
	_fire_from(Vector2(400, 500), Vector2.RIGHT)
	await wait_seconds(0.5)
	check_near(spent(d), 4.0, 0.001, "primer golpe normal (3,5 + 0,5)")
	check(d.is_marked(), "queda marcado")
	_fire_from(Vector2(400, 500), Vector2.RIGHT)
	await wait_seconds(0.5)
	check_near(spent(d), 12.0, 0.001, "segundo golpe al doble (4 + 8)")
	return true


func test_nota_al_pie_echo_repeats_flight() -> bool:
	give(["nota_al_pie"])
	await throw_once(Vector2.RIGHT)
	check_eq(volleys.size(), 1, "sale el kunai original")
	check_eq(launcher.pending_count(), 1, "queda una copia en espera")
	await wait_seconds(0.55)
	check_eq(volleys.size(), 2, "medio segundo después sale la copia")
	if volleys.size() == 2:
		check(volleys[1].has_tag("echo"), "la copia está marcada como nota")
		check_near(volleys[1].damage, volleys[0].damage * 0.4, 0.001, "la copia hace ×0,4 de daño")
		check(volleys[1].origin == volleys[0].origin and volleys[1].direction == volleys[0].direction, "repite el mismo vuelo")
	await wait_seconds(0.6)
	check_eq(volleys.size(), 2, "la copia no genera más copias")
	return true


func test_synergy_nota_tijeras_four_trajectories() -> bool:
	give(["nota_al_pie", "tijeras_plegables"])
	check(nib.inventory.has_synergy(&"cuatro_trayectorias"), "sinergia registrada")
	var total := [0]
	launcher.volley_fired.connect(func(_s: ShotSpec, k: Array[Kunai]) -> void: total[0] += k.size())
	await throw_once(Vector2.RIGHT)
	await wait_seconds(0.6)
	check_eq(total[0], 4, "cuatro kunais por disparo (dos y sus dos copias)")
	return true


func test_hilo_rojo_cuts_enemy_between_kunais() -> bool:
	give(["hilo_rojo"])
	var d := dummy(Vector2(760, 530))
	await wait_physics(2)
	_fire_from(Vector2(300, 400), Vector2.RIGHT)
	_fire_from(Vector2(300, 600), Vector2.RIGHT)
	var fx := nib.inventory.effect_for(item("hilo_rojo"))
	check_eq((fx.get("links") as Array).size(), 1, "los dos kunais quedan unidos")
	await wait_seconds(0.7)
	check(spent(d) > 0.0, "el hilo corta al enemigo que cruza")
	check(spent(d) < 3.5, "con menos daño que un kunai (%.2f)" % spent(d))
	return true


func test_clip_merges_kunais_that_touch() -> bool:
	give(["clip_oxidado"])
	var a := _fire_from(Vector2(300, 500), Vector2.RIGHT)[0]
	var b := _fire_from(Vector2(1000, 500), Vector2.LEFT)[0]
	await wait_seconds(0.5)
	var alive: Kunai = a if a.active else b
	check(a.active != b.active, "de dos kunais queda uno")
	check_near(alive.damage, 7.0, 0.001, "con el daño sumado")
	check_near(alive.size, 1.3, 0.001, "y más grande")
	return true


func test_clip_does_not_merge_same_volley() -> bool:
	give(["clip_oxidado", "tijeras_plegables"])
	await throw_once(Vector2.RIGHT)
	await wait_seconds(0.2)
	check_eq(launcher.active.size(), 2, "los dos kunais de las Tijeras no se funden al salir")
	return true


func test_synergy_rana_clip_giant_kunais() -> bool:
	give(["rana_bolsillo", "clip_oxidado"])
	check(nib.inventory.has_synergy(&"kunais_gigantes"), "sinergia registrada")
	var a := _fire_from(Vector2(300, 500), Vector2.RIGHT)[0]
	var b := _fire_from(Vector2(1000, 500), Vector2.LEFT)[0]
	await wait_seconds(0.5)
	var alive: Kunai = a if a.active else b
	check_near(alive.size, 1.6, 0.001, "kunai gigante (×1,6)")
	check_eq(alive.bounces_left, 4, "rebota una vez más")
	return true


func test_projectile_budget_is_respected() -> bool:
	for i in 300:
		_fire_from(Vector2(200, 200 + i % 400), Vector2.RIGHT)
	check(launcher.active.size() <= KunaiLauncher.MAX_ACTIVE, "nunca más de %d kunais en vuelo" % KunaiLauncher.MAX_ACTIVE)
	check(launcher.refused > 0, "el resto se descarta")
	return true
