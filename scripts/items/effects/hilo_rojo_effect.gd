## Hilo Rojo: "Los kunais quedan unidos por un hilo que corta."
## Cada ráfaga se une con la anterior si sigue en el aire. El hilo daña a los enemigos
## que lo cruzan (35 % del daño de Nib cada 0,3 s por enemigo) y se rompe si se estira.
extends ItemEffect

const MAX_LENGTH: float = 560.0
const CUT_RADIUS: float = 34.0
const DAMAGE_RATIO: float = 0.35
const HIT_COOLDOWN: float = 0.3

## Pares [kunai_a, kunai_b] unidos.
var links: Array[Array] = []
var _last: Kunai
var _cooldowns: Dictionary[int, float] = {}
var _layer: Node2D


func on_added() -> void:
	_layer = make_layer(15)
	_layer.draw.connect(_draw)


func on_removed() -> void:
	if is_instance_valid(_layer):
		_layer.queue_free()


func on_volley(spec: ShotSpec, kunais: Array[Kunai]) -> void:
	if spec.has_tag("burst") or kunais.is_empty():
		return
	var head := kunais[0]
	if _last != null and is_instance_valid(_last) and _last.active and _last != head \
			and _last.global_position.distance_to(head.global_position) <= MAX_LENGTH:
		links.append([_last, head])
	# Los kunais de una misma ráfaga también se cosen entre sí.
	for i in range(1, kunais.size()):
		links.append([kunais[i - 1], kunais[i]])
	_last = head


func physics_process(delta: float) -> void:
	for id: int in _cooldowns.keys():
		_cooldowns[id] -= delta
		if _cooldowns[id] <= 0.0:
			_cooldowns.erase(id)
	var alive: Array[Array] = []
	for pair in links:
		var a := pair[0] as Kunai
		var b := pair[1] as Kunai
		if a.active and b.active and a.global_position.distance_to(b.global_position) <= MAX_LENGTH:
			alive.append(pair)
	links = alive
	if links.is_empty():
		_layer.queue_redraw()
		return
	var dmg := nib().stats.damage * DAMAGE_RATIO
	for e in living_enemies():
		var id := e.get_instance_id()
		if _cooldowns.has(id):
			continue
		var p := e.global_position + Vector2(0, -30)
		for pair in links:
			var a := (pair[0] as Kunai).global_position
			var b := (pair[1] as Kunai).global_position
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) <= CUT_RADIUS:
				var info := DamageInfo.make(dmg, nib(), (b - a).orthogonal().normalized(), 60.0)
				info.tags = PackedStringArray(["thread"])
				if e.hurtbox.receive(info):
					RunManager.register_damage(info.amount)
				_cooldowns[id] = HIT_COOLDOWN
				break
	_layer.queue_redraw()


func _draw() -> void:
	for pair in links:
		var a := pair[0] as Kunai
		var b := pair[1] as Kunai
		_layer.draw_line(a.visual_point(), b.visual_point(), InkFX.SEAL_RED, 3.0, true)
