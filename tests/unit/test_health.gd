extends TestSuite


func _make(max_hp: float, iframes: float = 0.0) -> HealthComponent:
	var h := HealthComponent.new()
	h.max_health = max_hp
	h.invulnerability_time = iframes
	add(h)
	return h


func test_damage_reduces_health() -> bool:
	var h := _make(10.0)
	check(h.take_damage(DamageInfo.make(3.5)), "el golpe se aplica")
	check_near(h.current, 6.5, 0.001, "vida tras 3,5 de daño")
	return true


func test_dies_exactly_once() -> bool:
	var h := _make(5.0)
	var deaths := [0]
	h.died.connect(func(_i: DamageInfo) -> void: deaths[0] += 1)
	h.take_damage(DamageInfo.make(3.0))
	h.take_damage(DamageInfo.make(3.0))
	h.take_damage(DamageInfo.make(3.0))
	check_eq(deaths[0], 1, "died se emite una vez")
	check(h.is_dead, "queda muerto")
	check_eq(h.current, 0.0, "la vida no baja de 0")
	return true


func test_iframes_block_then_expire() -> bool:
	var h := _make(6.0, 0.5)
	h.take_damage(DamageInfo.make(1.0))
	check(not h.take_damage(DamageInfo.make(1.0)), "segundo golpe inmediato bloqueado")
	await wait_seconds(0.6)
	check(h.take_damage(DamageInfo.make(1.0)), "tras los i-frames vuelve a recibir daño")
	check_eq(h.current, 4.0, "vida final")
	return true


func test_invulnerability_locks_stack() -> bool:
	var h := _make(6.0)
	h.push_invulnerable()
	h.push_invulnerable()
	h.pop_invulnerable()
	check(not h.take_damage(DamageInfo.make(1.0)), "un bloqueo restante sigue protegiendo")
	h.pop_invulnerable()
	check(h.take_damage(DamageInfo.make(1.0)), "sin bloqueos recibe daño")
	return true


func test_heal_clamps_to_max() -> bool:
	var h := _make(6.0)
	h.take_damage(DamageInfo.make(2.0))
	h.heal(10.0)
	check_eq(h.current, 6.0, "la curación no supera el máximo")
	return true
