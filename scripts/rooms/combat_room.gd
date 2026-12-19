## Sala de combate: el jugador entra, las puertas se sellan con tinta, los enemigos brotan
## de charcos, y al vencerlos las puertas se abren. Lógica separada de la presentación:
## emite señales y el HUD, el audio y las estadísticas reaccionan.
class_name CombatRoom
extends Node2D

signal locked
signal cleared
signal wave_spawned(count: int)
signal exit_requested(door: Door)

enum Phase { WAITING, TELEGRAPH, FIGHTING, CLEARED }

const LOCK_DELAY: float = 0.45
const SPAWN_TELEGRAPH: float = 0.85

@export var enemy_scene: PackedScene
@export var enemy_count: int = 3
@export var obstacle_layout: int = 0

var phase: Phase = Phase.WAITING
## Sala del tesoro: sin enemigos, con las puertas abiertas desde el principio.
var is_treasure: bool = false
var alive: Array[Enemy] = []
var doors: Array[Door] = []
var entities: Node2D
var _timer: float = 0.0
var _spawn_points: Array[Vector2] = []
var _telegraphs: Array[SpawnTelegraph] = []


func _ready() -> void:
	add_to_group(&"room")
	_build_walls()


func get_play_rect() -> Rect2:
	return RoomLayout.play_rect()


func setup(p_entities: Node2D, p_doors_parent: Node2D) -> void:
	entities = p_entities
	for s: RoomLayout.Side in [RoomLayout.Side.TOP, RoomLayout.Side.BOTTOM, RoomLayout.Side.LEFT, RoomLayout.Side.RIGHT]:
		var d := Door.new()
		d.side = s
		d.name = "Door%d" % s
		p_doors_parent.add_child(d)
		d.entered.connect(func(door: Door) -> void: exit_requested.emit(door))
		doors.append(d)
	_build_obstacles()


## Paredes: cuatro rectángulos con huecos para las puertas.
func _build_walls() -> void:
	var body := StaticBody2D.new()
	body.name = "Walls"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var r := RoomLayout.play_rect()
	var half := RoomLayout.DOOR_WIDTH * 0.5
	var t := 200.0
	var cx := r.get_center().x
	var cy := r.get_center().y
	var rects: Array[Rect2] = [
		Rect2(r.position.x - t, r.position.y - t, cx - half - r.position.x + t, t),
		Rect2(cx + half, r.position.y - t, r.end.x - cx - half + t, t),
		Rect2(r.position.x - t, r.end.y, cx - half - r.position.x + t, t),
		Rect2(cx + half, r.end.y, r.end.x - cx - half + t, t),
		Rect2(r.position.x - t, r.position.y, t, cy - half - r.position.y),
		Rect2(r.position.x - t, cy + half, t, r.end.y - cy - half),
		Rect2(r.end.x, r.position.y, t, cy - half - r.position.y),
		Rect2(r.end.x, cy + half, t, r.end.y - cy - half),
		# Fondo de los huecos de puerta (no hay salas vecinas todavía).
		Rect2(cx - half, r.position.y - t - 60.0, RoomLayout.DOOR_WIDTH, t),
		Rect2(cx - half, r.end.y + 60.0, RoomLayout.DOOR_WIDTH, t),
		Rect2(r.position.x - t - 60.0, cy - half, t, RoomLayout.DOOR_WIDTH),
		Rect2(r.end.x + 60.0, cy - half, t, RoomLayout.DOOR_WIDTH),
	]
	for rect in rects:
		var cs := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		cs.shape = shape
		cs.position = rect.get_center()
		body.add_child(cs)


## Obstáculos del documento: pila de libros (roca), escritorio con vela.
func _build_obstacles() -> void:
	var layouts: Array[Array] = [
		[["book_pile", 3, 2], ["book_pile", 9, 4], ["desk", 1, 0], ["book_pile", 10, 1]],
		[["book_pile", 6, 3], ["desk", 11, 0], ["book_pile", 2, 5]],
		[["book_pile", 4, 2], ["book_pile", 8, 2], ["book_pile", 4, 4], ["book_pile", 8, 4], ["desk", 1, 0]],
	]
	var layout: Array = layouts[obstacle_layout % layouts.size()]
	for item: Array in layout:
		var kind: String = item[0]
		var pos := RoomLayout.tile_center(item[1], item[2])
		entities.add_child(_make_obstacle(kind, pos))
	# Papeles sueltos decorativos.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234 + obstacle_layout
	for i in 7:
		var scrap := Sprite2D.new()
		scrap.texture = preload("res://assets/environments/biblioteca/paper_scrap.svg")
		scrap.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		var r := RoomLayout.play_rect().grow(-60.0)
		scrap.position = Vector2(rng.randf_range(r.position.x, r.end.x), rng.randf_range(r.position.y, r.end.y))
		scrap.rotation = rng.randf_range(-0.8, 0.8)
		scrap.scale = Vector2.ONE * 0.6
		scrap.z_index = -2
		add_child(scrap)


func _make_obstacle(kind: String, pos: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos
	body.add_to_group(&"obstacles")
	var spr := Sprite2D.new()
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	match kind:
		"book_pile":
			spr.texture = preload("res://assets/environments/biblioteca/book_pile.svg")
			spr.scale = Vector2.ONE * 0.95
			spr.offset = Vector2(0, -40)
			shape.size = Vector2(100, 56)
			cs.position = Vector2(0, -14)
		"desk":
			spr.texture = preload("res://assets/environments/biblioteca/desk_candle.svg")
			spr.scale = Vector2.ONE * 0.85
			spr.offset = Vector2(0, -70)
			shape.size = Vector2(170, 70)
			cs.position = Vector2(0, -20)
			var glow := WarmLight.new()
			glow.position = Vector2(0, -150)
			glow.radius = 300.0
			body.add_child(glow)
	cs.shape = shape
	body.add_child(spr)
	body.add_child(cs)
	return body


## Puntos de aparición: baldosas libres lejos del jugador.
func pick_spawn_points(count: int, avoid: Vector2, rng: RandomNumberGenerator) -> Array[Vector2]:
	var candidates: Array[Vector2] = []
	for c in range(1, RoomLayout.COLS - 1):
		for r in range(1, RoomLayout.ROWS - 1):
			var p := RoomLayout.tile_center(c, r)
			if p.distance_to(avoid) < 420.0:
				continue
			var blocked := false
			for o in get_tree().get_nodes_in_group(&"obstacles"):
				if (o as Node2D).global_position.distance_to(p) < 130.0:
					blocked = true
					break
			if not blocked:
				candidates.append(p)
	var out: Array[Vector2] = []
	for i in count:
		if candidates.is_empty():
			break
		var idx := rng.randi() % candidates.size()
		var chosen := candidates[idx]
		out.append(chosen)
		# Evita que dos enemigos salgan pegados.
		candidates = candidates.filter(func(p: Vector2) -> bool: return p.distance_to(chosen) > 200.0)
	return out


func start(player_pos: Vector2, rng: RandomNumberGenerator) -> void:
	is_treasure = false
	phase = Phase.WAITING
	_timer = 0.0
	_spawn_points = pick_spawn_points(enemy_count, player_pos, rng)
	Events.room_entered.emit(self)


## Entra en la sala del tesoro: no se sella ni hay oleada (no cuenta como sala limpia).
func start_treasure() -> void:
	is_treasure = true
	phase = Phase.CLEARED
	_timer = 0.0
	_spawn_points.clear()
	for d in doors:
		d.set_open(true)
	Events.room_entered.emit(self)
	Events.treasure_room_entered.emit(self)


func _process(delta: float) -> void:
	_timer += delta
	match phase:
		Phase.WAITING:
			if _timer >= LOCK_DELAY:
				_lock()
		Phase.TELEGRAPH:
			if _timer >= SPAWN_TELEGRAPH:
				_spawn_wave()


func _lock() -> void:
	phase = Phase.TELEGRAPH
	_timer = 0.0
	for d in doors:
		d.set_open(false)
	AudioManager.play("door_close")
	FX.shake(0.2)
	locked.emit()
	Events.room_locked.emit(self)
	# Aviso de aparición: charcos que burbujean donde saldrán los enemigos.
	for p in _spawn_points:
		var tel := SpawnTelegraph.new()
		tel.position = p
		tel.duration = SPAWN_TELEGRAPH
		tel.z_index = -1
		entities.add_child(tel)
		_telegraphs.append(tel)
	AudioManager.play("ink_spawn")


func _spawn_wave() -> void:
	phase = Phase.FIGHTING
	for t in _telegraphs:
		if is_instance_valid(t):
			t.finish()
	_telegraphs.clear()
	for p in _spawn_points:
		var e := enemy_scene.instantiate() as Enemy
		e.position = p
		entities.add_child(e)
		alive.append(e)
		e.defeated.connect(_on_enemy_defeated)
	wave_spawned.emit(alive.size())
	if alive.is_empty():
		_clear()


func _on_enemy_defeated(e: Enemy) -> void:
	alive.erase(e)
	if alive.is_empty() and phase == Phase.FIGHTING:
		_clear()


func _clear() -> void:
	phase = Phase.CLEARED
	await get_tree().create_timer(0.5).timeout
	for d in doors:
		d.set_open(true)
	AudioManager.play("door_open")
	cleared.emit()
	Events.room_cleared.emit(self)


func doors_open() -> bool:
	for d in doors:
		if not d.is_open:
			return false
	return true
