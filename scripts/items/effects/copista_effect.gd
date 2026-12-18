## Transformación El Copista: "Sus kunais dejan un trazo de tinta que queda 2 s en el
## suelo y daña a quien lo pisa."
extends ItemEffect

const LIFE: float = 2.0
const STEP: float = 38.0
const RADIUS: float = 30.0
const HIT_COOLDOWN: float = 0.35
const DAMAGE_RATIO: float = 0.25
const MAX_SEGMENTS: int = 500

## Segmentos del trazo: [a: Vector2, b: Vector2, vida: float].
var segments: Array[Array] = []
var _last_drop: Dictionary[int, Vector2] = {}
var _cooldowns: Dictionary[int, float] = {}
var _layer: Node2D


func on_added() -> void:
	_layer = make_layer(-3)
	_layer.draw.connect(_draw)


func on_removed() -> void:
	if is_instance_valid(_layer):
		_layer.queue_free()


func physics_process(delta: float) -> void:
	var l := launcher()
	if l != null:
		var seen: Dictionary[int, bool] = {}
		for k in l.active:
			var id := k.get_instance_id()
			seen[id] = true
			var p := k.global_position
			if not _last_drop.has(id) or k.age < 0.02:
				_last_drop[id] = p
			elif _last_drop[id].distance_to(p) >= STEP:
				if segments.size() < MAX_SEGMENTS:
					segments.append([_last_drop[id], p, LIFE])
				_last_drop[id] = p
		for id: int in _last_drop.keys():
			if not seen.has(id):
				_last_drop.erase(id)
	var keep: Array[Array] = []
	for s in segments:
		s[2] = float(s[2]) - delta
		if float(s[2]) > 0.0:
			keep.append(s)
	segments = keep
	for id: int in _cooldowns.keys():
		_cooldowns[id] -= delta
		if _cooldowns[id] <= 0.0:
			_cooldowns.erase(id)
	if not segments.is_empty():
		_hurt_enemies()
	_layer.queue_redraw()


func _hurt_enemies() -> void:
	var dmg := maxf(0.5, nib().stats.damage * DAMAGE_RATIO)
	for e in living_enemies():
		var id := e.get_instance_id()
		if _cooldowns.has(id):
			continue
		# Pisar: solo cuenta si el enemigo está en el suelo.
		if e.has_method("is_airborne") and bool(e.call("is_airborne")):
			continue
		var p := e.global_position
		for s in segments:
			if Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) <= RADIUS:
				var info := DamageInfo.make(dmg, nib(), Vector2.ZERO, 0.0)
				info.tags = PackedStringArray(["ink_trail"])
				if e.hurtbox.receive(info):
					RunManager.register_damage(info.amount)
				_cooldowns[id] = HIT_COOLDOWN
				break


func _draw() -> void:
	for s in segments:
		# Trazo de pincel que se seca: más fino y claro al final de su vida.
		var life := float(s[2]) / LIFE
		var a := clampf(float(s[2]) / 0.5, 0.0, 1.0)
		_layer.draw_line(s[0], s[1], Color(InkFX.INK_PURE, 0.6 * a), lerpf(3.0, 8.0, life), true)
