extends ItemSuite


func test_plumin_adds_damage() -> bool:
	give(["plumin_acero"])
	check_near(nib.stats.damage, 4.5, 0.001, "Plumín de Acero: +1 daño")
	check_near((load("res://resources/player/nib_stats.tres") as PlayerStats).damage, 3.5, 0.001, "el recurso base no se toca")
	return true


func test_pluma_fire_rate_and_range() -> bool:
	give(["pluma_ganso"])
	check_near(nib.stats.fire_rate, 3.2, 0.001, "Pluma de Ganso: +0,5 cadencia")
	check_near(nib.stats.range_tiles, 7.5, 0.001, "Pluma de Ganso: +1 alcance")
	return true


func test_corazon_adds_a_mask_and_heals_it() -> bool:
	give(["corazon_plegado"])
	check_eq(nib.stats.masks, 4, "Corazón Plegado: 4 máscaras")
	check_near(nib.health.max_health, 8.0, 0.001, "vida máxima 8 medias")
	check_near(nib.health.current, 8.0, 0.001, "la máscara nueva llega llena")
	nib.inventory.remove_item(item("corazon_plegado"))
	check_near(nib.health.max_health, 6.0, 0.001, "al soltarlo vuelve a 3 máscaras")
	check(nib.health.current <= 6.0, "la vida actual no supera la máxima")
	return true


func test_luck_items() -> bool:
	give(["grulla_suerte"])
	check_eq(nib.stats.luck, 1, "Grulla: +1 suerte")
	give(["estrella_papel"])
	check_eq(nib.stats.luck, 3, "Estrella: +2 suerte")
	return true


func test_shot_speed_items() -> bool:
	give(["aguja_plata"])
	check_near(nib.stats.shot_speed, 1.2, 0.001, "Aguja: +0,2 vel. kunai")
	give(["polilla_prensada"])
	check_near(nib.stats.shot_speed, 0.9, 0.001, "Polilla: −0,3 vel. kunai")
	return true


func test_tijeras_damage_multiplier_applies_after_adds() -> bool:
	give(["tijeras_plegables", "plumin_acero"])
	check_near(nib.stats.damage, (3.5 + 1.0) * 0.8, 0.001, "(3,5 + 1) × 0,8")
	return true


func test_removing_items_restores_stats_and_pipeline() -> bool:
	give(["plumin_acero", "aguja_plata", "tijeras_plegables"])
	check_eq(nib.pipeline.modifiers.size(), 2, "dos modificadores de kunai")
	nib.inventory.clear_all()
	check_near(nib.stats.damage, 3.5, 0.001, "daño base")
	check_near(nib.stats.shot_speed, 1.0, 0.001, "vel. kunai base")
	check_eq(nib.pipeline.modifiers.size(), 0, "tubería vacía")
	check(nib.inventory.all_items().is_empty(), "inventario vacío")
	return true


func test_duplicates_are_ignored() -> bool:
	give(["plumin_acero"])
	nib.inventory.add_item(item("plumin_acero"))
	check_near(nib.stats.damage, 4.5, 0.001, "el mismo objeto no se suma dos veces")
	return true
