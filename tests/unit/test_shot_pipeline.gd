extends TestSuite


class AddDamage extends ProjectileModifier:
	var amount: float = 1.0
	func apply(spec: ShotSpec) -> void:
		spec.damage += amount


class DoubleDamage extends ProjectileModifier:
	func apply(spec: ShotSpec) -> void:
		spec.damage *= 2.0


func test_modifiers_apply_in_priority_order() -> bool:
	var add_mod := AddDamage.new()
	add_mod.priority = 10
	var dbl := DoubleDamage.new()
	dbl.priority = 20
	var p := ShotPipeline.new()
	p.add(dbl)
	p.add(add_mod)  # se añade después pero tiene menor prioridad: va primero
	var base := ShotSpec.new()
	base.damage = 3.5
	check_near(p.build(base).damage, 9.0, 0.001, "(3,5 + 1) × 2")
	check_near(base.damage, 3.5, 0.001, "el ShotSpec base no se modifica")
	return true


func test_generation_limit_stops_cascades() -> bool:
	var p := ShotPipeline.new()
	var base := ShotSpec.new()
	base.generation = ShotPipeline.MAX_GENERATION + 1
	check_eq(p.build(base).count, 0, "más allá del límite no se generan proyectiles")
	return true


func test_directions_spread() -> bool:
	var s := ShotSpec.new()
	s.direction = Vector2.RIGHT
	s.count = 3
	s.spread_degrees = 30.0
	var dirs := s.directions()
	check_eq(dirs.size(), 3, "tres direcciones")
	check_near(rad_to_deg(dirs[0].angle()), -15.0, 0.01, "primera a -15°")
	check_near(rad_to_deg(dirs[2].angle()), 15.0, 0.01, "última a +15°")
	return true


func test_player_stats_match_art_document() -> bool:
	var st := PlayerStats.new()
	check_eq(st.max_health_halves(), 6, "3 máscaras = 6 medias máscaras")
	check_near(st.damage, 3.5, 0.001, "daño 3,5")
	check_near(st.fire_interval(), 1.0 / 2.7, 0.0001, "cadencia 2,7/s")
	check_near(st.range_px(), 6.5 * 120.0, 0.01, "alcance 6,5 baldosas")
	return true
