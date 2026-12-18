extends TestSuite

var world: Node2D
var pool: ProjectilePool


func before_each() -> void:
	world = add(Node2D.new()) as Node2D
	tree.current_scene = world
	pool = ProjectilePool.new()
	pool.scene = load("res://scenes/projectiles/kunai.tscn") as PackedScene
	pool.initial_size = 8
	world.add_child(pool)
	await tree.physics_frame


func _fire(from: Vector2, dir: Vector2, range_px: float = 780.0) -> Kunai:
	var spec := ShotSpec.new()
	spec.range_px = range_px
	var k := pool.acquire() as Kunai
	k.launch(from, dir, Vector2.ZERO, spec)
	return k


func test_kunai_travels_its_range_and_returns_to_pool() -> bool:
	var k := _fire(Vector2(100, 100), Vector2.RIGHT, 300.0)
	await wait_physics(2)
	check(k.active, "el kunai vuela")
	await wait_seconds(300.0 / 960.0 + 0.2)
	check(not k.active, "cae al terminar su alcance")
	check_near(k.global_position.x - 100.0, 300.0, 40.0, "recorre unas 300 px")
	check_eq(pool.free_count(), 8, "vuelve al pool")
	return true


func test_pool_reuses_instances() -> bool:
	for i in 40:
		_fire(Vector2(100, 100 + i), Vector2.RIGHT, 120.0)
		await wait_physics(4)
	await wait_seconds(0.4)
	check(pool.created <= 12, "40 lanzamientos con pocas instancias (creadas: %d)" % pool.created)
	return true


func test_kunai_damages_enemy_hurtbox_once() -> bool:
	var target := Node2D.new()
	target.position = Vector2(400, 100)
	world.add_child(target)
	var health := HealthComponent.new()
	health.max_health = 20.0
	target.add_child(health)
	var hb := HurtboxComponent.new()
	hb.collision_layer = 16
	hb.collision_mask = 0
	hb.monitoring = false
	hb.health = health
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(60, 60)
	cs.shape = sh
	hb.add_child(cs)
	target.add_child(hb)
	await wait_physics(2)
	var k := _fire(Vector2(100, 100), Vector2.RIGHT)
	await wait_seconds(0.6)
	check_near(health.current, 20.0 - 3.5, 0.001, "un impacto de 3,5")
	check(not k.active, "el kunai se rompe al impactar")
	return true


func test_kunai_breaks_on_wall() -> bool:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.position = Vector2(300, 100)
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(20, 200)
	cs.shape = sh
	body.add_child(cs)
	world.add_child(body)
	var k := _fire(Vector2(100, 100), Vector2.RIGHT)
	await wait_seconds(0.4)
	check(not k.active, "se rompe contra la pared")
	check(k.global_position.x < 320.0, "no atraviesa la pared")
	return true
