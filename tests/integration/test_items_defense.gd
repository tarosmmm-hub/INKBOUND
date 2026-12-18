extends ItemSuite


func _hit(amount: float = 1.0) -> bool:
	return nib.hurtbox.receive(DamageInfo.make(amount, null, Vector2.LEFT, 0.0))


func test_dedal_blocks_first_hit_each_room() -> bool:
	give(["dedal_costurera"])
	check(not _hit(), "bloquea el primer golpe")
	check_near(nib.health.current, 6.0, 0.001, "sin daño")
	await wait_seconds(0.6)
	check(_hit(), "el segundo golpe entra")
	Events.room_entered.emit(null)
	nib.health.grant_invulnerability(0.0)
	await wait_seconds(1.1)
	check(not _hit(), "en la sala siguiente vuelve a bloquear")
	return true


func test_grulla_dodge_chance() -> bool:
	give(["grulla_suerte"])
	var fx := nib.inventory.effect_for(item("grulla_suerte"))
	check_near(float(fx.call("chance")), 0.10, 0.0001, "10 % con la suerte de la Grulla")
	var dodged := 0
	var n := 1500
	RunManager.combat_rng.seed = 5
	for i in n:
		if fx.call("_dodge", DamageInfo.make(1.0)):
			dodged += 1
	var ratio := float(dodged) / n
	check(ratio > 0.07 and ratio < 0.13, "esquiva ~10 %% de los golpes (%.3f)" % ratio)
	give(["estrella_papel"])
	check_near(float(fx.call("chance")), 0.15, 0.0001, "la Estrella de Papel sube la probabilidad al 15 %")
	return true


func test_guards_are_removed_with_the_item() -> bool:
	give(["dedal_costurera"])
	nib.inventory.remove_item(item("dedal_costurera"))
	check_eq(nib.health.guards.size(), 0, "sin guardas al soltar el Dedal")
	check(_hit(), "el golpe entra")
	return true
