extends ItemSuite

var gained: Array[Resource] = []


func before_each() -> void:
	await super()
	gained.clear()
	Events.transformation_gained.connect(_on_gained)


func after_each() -> void:
	Events.transformation_gained.disconnect(_on_gained)
	await super()


func _on_gained(t: Resource) -> void:
	gained.append(t)


func test_copista_needs_three_items() -> bool:
	give(["plumin_acero", "pluma_ganso"])
	check(not nib.inventory.has_transformation(&"copista"), "con 2 objetos aún no")
	give(["nota_al_pie"])
	check(nib.inventory.has_transformation(&"copista"), "con 3 objetos de la familia: El Copista")
	check_eq(nib.visual.look, &"copista", "cambia el aspecto de Nib")
	check_eq(gained.size(), 1, "se anuncia una vez")
	nib.inventory.remove_item(item("plumin_acero"))
	check(nib.inventory.has_transformation(&"copista"), "no se pierde al soltar un objeto")
	nib.inventory.add_item(item("plumin_acero"))
	check_eq(gained.size(), 1, "no se repite")
	return true


func test_copista_trail_hurts_enemies() -> bool:
	give(["plumin_acero", "pluma_ganso", "nota_al_pie"])
	var spec := nib.make_shot_spec(Vector2.RIGHT)
	spec.origin = Vector2(300, 500)
	spec.inherited_velocity = Vector2.ZERO
	spec.add_tag("burst")
	launcher.fire(spec)
	await wait_seconds(0.5)
	var fx := nib.inventory.effect_for(_t("copista"))
	check((fx.get("segments") as Array).size() > 3, "el kunai deja un trazo de tinta")
	var d := dummy(Vector2(500, 500))
	await wait_seconds(0.5)
	check(spent(d) > 0.0, "quien pisa el trazo recibe daño")
	await wait_seconds(2.2)
	check_eq((fx.get("segments") as Array).size(), 0, "el trazo se seca a los 2 s")
	return true


func test_encuadernado_net_traps_enemies() -> bool:
	give(["aguja_plata", "hilo_rojo", "dedal_costurera"])
	check(nib.inventory.has_transformation(&"encuadernado"), "El Encuadernado")
	wall(Rect2(700, 300, 40, 400))
	var d := dummy(Vector2(676, 480))
	await wait_physics(2)
	for y: float in [380.0, 600.0]:
		var spec := nib.make_shot_spec(Vector2.RIGHT)
		spec.origin = Vector2(300, y)
		spec.inherited_velocity = Vector2.ZERO
		launcher.fire(spec)
	await wait_seconds(0.5)
	var fx := nib.inventory.effect_for(_t("encuadernado"))
	check_eq((fx.get("points") as Array).size(), 2, "los kunais detenidos dejan dos puntadas")
	check((fx.get("threads") as Array).size() >= 1, "unidas por un hilo")
	check(d.is_stunned() or int(fx.get("trapped_count")) > 0, "el enemigo que cruza el hilo queda atrapado")
	return true


func test_origamista_dash_is_a_longer_flight() -> bool:
	var base_tiles := nib.stats.dash_distance_tiles
	give(["grulla_suerte", "rana_bolsillo", "estrella_papel"])
	check(nib.inventory.has_transformation(&"origamista"), "El Origamista")
	check_near(nib.stats.dash_distance_tiles, base_tiles * 1.35, 0.001, "el dash llega más lejos")
	nib.virtual_move = Vector2.RIGHT
	nib.virtual_dash = true
	await wait_physics(3)
	check(nib.is_flying(), "el dash es un vuelo")
	check(nib.visual.flying, "Nib se eleva en lugar de volverse charco")
	await wait_seconds(nib.stats.dash_duration)
	check(not nib.is_dashing(), "aterriza")
	check(nib.health.is_invulnerable(), "con un instante de invulnerabilidad al aterrizar")
	return true


func _t(id: String) -> TransformationData:
	for t in ItemCatalog.transformations():
		if t.id == StringName(id):
			return t
	return null
