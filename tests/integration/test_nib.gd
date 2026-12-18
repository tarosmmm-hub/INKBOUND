extends TestSuite

var world: Node2D
var nib: Nib
var shots: Array[ShotSpec] = []


func before_each() -> void:
	world = add(Node2D.new()) as Node2D
	tree.current_scene = world
	nib = (load("res://scenes/player/nib.tscn") as PackedScene).instantiate() as Nib
	nib.position = Vector2(600, 500)
	world.add_child(nib)
	nib.use_virtual_input = true
	shots.clear()
	nib.kunai_requested.connect(func(s: ShotSpec) -> void: shots.append(s))
	await tree.physics_frame


func _wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = rect.size
	cs.shape = sh
	body.position = rect.get_center()
	body.add_child(cs)
	world.add_child(body)


func test_reaches_top_speed_and_stops() -> bool:
	nib.virtual_move = Vector2.RIGHT
	var t_needed := nib.stats.move_px() / nib.stats.acceleration
	await wait_seconds(t_needed + 0.05)
	check_near(nib.velocity.length(), nib.stats.move_px(), 1.0, "alcanza la velocidad máxima en el tiempo de aceleración")
	nib.virtual_move = Vector2.ZERO
	await wait_seconds(nib.stats.move_px() / nib.stats.friction + 0.05)
	check_near(nib.velocity.length(), 0.0, 0.5, "frena hasta parar")
	return true


func test_diagonal_is_not_faster() -> bool:
	nib.virtual_move = Vector2(1, 1)
	await wait_seconds(0.4)
	check(nib.velocity.length() <= nib.stats.move_px() + 0.5, "la diagonal no supera la velocidad máxima")
	return true


func test_shoot_direction_independent_of_movement() -> bool:
	nib.virtual_move = Vector2.LEFT
	nib.virtual_shoot = Vector2.UP
	await wait_physics(2)
	check(shots.size() >= 1, "lanza un kunai")
	if shots.size() >= 1:
		check(shots[0].direction == Vector2.UP, "el kunai va hacia arriba aunque Nib camine a la izquierda")
	return true


func test_fire_rate_matches_stats() -> bool:
	nib.virtual_shoot = Vector2.RIGHT
	await wait_seconds(2.0)
	# 2,7 kunais/s durante 2 s => 6 lanzamientos (el primero en t=0).
	check(shots.size() >= 5 and shots.size() <= 7, "cadencia de 2,7/s (lanzados: %d)" % shots.size())
	return true


func test_dash_grants_invulnerability_and_cooldown() -> bool:
	nib.virtual_move = Vector2.RIGHT
	nib.virtual_dash = true
	await wait_physics(3)
	check(nib.is_dashing(), "empieza el dash")
	check(nib.health.is_invulnerable(), "invulnerable durante el charco")
	var before := nib.health.current
	nib.health.take_damage(DamageInfo.make(1.0))
	check_eq(nib.health.current, before, "un golpe durante el dash no hace daño")
	await wait_seconds(nib.stats.dash_duration + 0.05)
	check(not nib.is_dashing(), "el dash termina")
	check(not nib.health.is_invulnerable(), "la invulnerabilidad termina con el dash")
	nib.virtual_dash = true
	await wait_physics(2)
	check(not nib.is_dashing(), "el cooldown impide encadenar otro dash")
	return true


func test_dash_buffer_remembers_early_press() -> bool:
	nib.virtual_move = Vector2.RIGHT
	nib.virtual_dash = true
	await wait_seconds(nib.stats.dash_duration + 0.02)
	# Pulsar justo antes de que acabe el cooldown: el buffer lo guarda.
	await wait_seconds(nib.stats.dash_cooldown - nib.stats.dash_duration - nib.stats.dash_buffer * 0.5)
	nib.virtual_dash = true
	await wait_seconds(nib.stats.dash_buffer)
	check(nib.is_dashing(), "el dash pulsado un poco antes se ejecuta al estar listo")
	return true


func test_dash_does_not_pass_through_walls() -> bool:
	_wall(Rect2(700, 300, 40, 400))
	nib.virtual_move = Vector2.RIGHT
	nib.virtual_dash = true
	await wait_seconds(0.5)
	check(nib.global_position.x < 700.0, "Nib queda antes de la pared (x=%.1f)" % nib.global_position.x)
	return true


func test_damage_knockback_and_death() -> bool:
	var died := [false]
	nib.died.connect(func() -> void: died[0] = true)
	nib.health.take_damage(DamageInfo.make(1.0, null, Vector2.LEFT))
	await wait_physics(1)
	check(nib.velocity.x < 0.0, "el golpe empuja a Nib")
	check_eq(nib.health.current, 5.0, "pierde media máscara")
	for i in 6:
		nib.health.grant_invulnerability(0.0)
		await wait_seconds(nib.stats.invulnerability_after_hit + 0.02)
		nib.health.take_damage(DamageInfo.make(1.0))
	check(died[0], "muere al perder todas las máscaras")
	check_eq(nib.state, Nib.State.DEAD, "estado muerto")
	return true
