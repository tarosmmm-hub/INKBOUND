## Transformación El Encuadernado: "Cuando los kunais se detienen, se cosen entre sí y
## forman una red que atrapa a los enemigos." Cada kunai que cae o choca con una pared
## deja una puntada 3 s; las puntadas cercanas se unen con hilo y atrapan (1,2 s) a
## quien cruce el hilo.
extends ItemEffect

const LIFE: float = 3.0
const LINK_DISTANCE: float = 330.0
const MAX_LINKS: int = 2
const TRAP_RADIUS: float = 30.0
const TRAP_SECONDS: float = 1.2
const TRAP_COOLDOWN: float = 2.2
const MAX_POINTS: int = 40

## Puntadas: [pos: Vector2, vida: float].
var points: Array[Array] = []
## Hilos entre puntadas: [Vector2, Vector2].
var threads: Array[Array] = []
var trapped_count: int = 0
var _cooldowns: Dictionary[int, float] = {}
var _layer: Node2D


func on_added() -> void:
	_layer = make_layer(-2)
	_layer.draw.connect(_draw)


func on_removed() -> void:
	if is_instance_valid(_layer):
		_layer.queue_free()


func on_kunai_finished(kunai: Kunai) -> void:
	if kunai.end_reason != Kunai.End.RANGE and kunai.end_reason != Kunai.End.WALL:
		return
	if points.size() >= MAX_POINTS:
		points.pop_front()
	points.append([kunai.global_position, LIFE])


func physics_process(delta: float) -> void:
	var keep: Array[Array] = []
	for p in points:
		p[1] = float(p[1]) - delta
		if float(p[1]) > 0.0:
			keep.append(p)
	points = keep
	_rebuild_threads()
	for id: int in _cooldowns.keys():
		_cooldowns[id] -= delta
		if _cooldowns[id] <= 0.0:
			_cooldowns.erase(id)
	if not threads.is_empty():
		for e in living_enemies():
			var id := e.get_instance_id()
			if _cooldowns.has(id):
				continue
			var p := e.global_position
			for t in threads:
				if Geometry2D.get_closest_point_to_segment(p, t[0], t[1]).distance_to(p) <= TRAP_RADIUS:
					e.stun(TRAP_SECONDS)
					trapped_count += 1
					_cooldowns[id] = TRAP_COOLDOWN
					AudioManager.play("item_thread", -6.0)
					break
	_layer.queue_redraw()


## Cada puntada se une con sus 2 vecinas más cercanas dentro del alcance.
func _rebuild_threads() -> void:
	threads.clear()
	var seen: Dictionary[Vector2i, bool] = {}
	for i in points.size():
		var a: Vector2 = points[i][0]
		var near: Array[Array] = []
		for j in points.size():
			if j == i:
				continue
			var d := a.distance_to(points[j][0] as Vector2)
			if d <= LINK_DISTANCE:
				near.append([d, j])
		near.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
		for k in mini(MAX_LINKS, near.size()):
			var j: int = near[k][1]
			var key := Vector2i(mini(i, j), maxi(i, j))
			if not seen.has(key):
				seen[key] = true
				threads.append([a, points[j][0]])


func _draw() -> void:
	for t in threads:
		_layer.draw_line(t[0], t[1], Color(InkFX.SEAL_RED, 0.85), 3.0, true)
	for p in points:
		var c: Vector2 = p[0]
		var a := clampf(float(p[1]) / 0.6, 0.0, 1.0)
		_layer.draw_line(c + Vector2(-7, -7), c + Vector2(7, 7), Color(InkFX.SEAL_RED, a), 3.0, true)
		_layer.draw_line(c + Vector2(-7, 7), c + Vector2(7, -7), Color(InkFX.SEAL_RED, a), 3.0, true)
