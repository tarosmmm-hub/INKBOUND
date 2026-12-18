extends TestSuite

var world: Node2D
var room: CombatRoom
var entities: Node2D


func before_each() -> void:
	world = add(Node2D.new()) as Node2D
	tree.current_scene = world
	entities = Node2D.new()
	world.add_child(entities)
	var doors := Node2D.new()
	world.add_child(doors)
	room = CombatRoom.new()
	room.enemy_scene = load("res://scenes/enemies/rana_pliegue.tscn") as PackedScene
	room.enemy_count = 3
	world.add_child(room)
	room.setup(entities, doors)
	var p := CharacterBody2D.new()
	p.add_to_group(&"player")
	p.position = RoomLayout.tile_center(6, 5)
	entities.add_child(p)
	await tree.physics_frame


func test_combat_room_flow() -> bool:
	var events := {"locked": false, "cleared": false}
	room.locked.connect(func() -> void: events["locked"] = true)
	room.cleared.connect(func() -> void: events["cleared"] = true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	check(room.doors_open(), "puertas abiertas antes de empezar")
	room.start(RoomLayout.tile_center(6, 5), rng)
	await wait_seconds(CombatRoom.LOCK_DELAY + 0.1)
	check(events["locked"], "la sala se sella")
	check(not room.doors_open(), "puertas cerradas en combate")
	await wait_seconds(CombatRoom.SPAWN_TELEGRAPH + 0.1)
	check_eq(room.alive.size(), 3, "aparecen 3 ranas")
	for e in room.alive.duplicate():
		e.health.take_damage(DamageInfo.make(999.0))
	await wait_seconds(0.8)
	check(events["cleared"], "la sala queda limpia")
	check(room.doors_open(), "las puertas se abren al vencer")
	return true


func test_spawn_points_avoid_player_and_obstacles() -> bool:
	var rng := RandomNumberGenerator.new()
	for s in 50:
		rng.seed = s
		var player_pos := RoomLayout.tile_center(rng.randi_range(1, 11), rng.randi_range(1, 5))
		var pts := room.pick_spawn_points(4, player_pos, rng)
		for p in pts:
			check(p.distance_to(player_pos) >= 420.0, "lejos del jugador (semilla %d)" % s)
			check(RoomLayout.play_rect().has_point(p), "dentro de la sala (semilla %d)" % s)
	return true


func test_doors_block_when_closed() -> bool:
	for d in room.doors:
		d.set_open(false, true)
	var nib := (load("res://scenes/player/nib.tscn") as PackedScene).instantiate() as Nib
	nib.position = RoomLayout.door_center(RoomLayout.Side.RIGHT) + Vector2(-100, 0)
	entities.add_child(nib)
	nib.use_virtual_input = true
	nib.virtual_move = Vector2.RIGHT
	await wait_seconds(1.0)
	check(nib.global_position.x < RoomLayout.play_rect().end.x + 10.0, "la puerta cerrada no deja salir (x=%.0f)" % nib.global_position.x)
	return true
