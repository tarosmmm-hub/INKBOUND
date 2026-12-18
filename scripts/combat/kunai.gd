## Kunai-tintero: frasco de tinta con hoja de plumín. Al chocar se rompe y mancha.
## Se reutiliza desde ProjectilePool: nunca se libera durante la sala.
## Admite los modificadores de los objetos: atravesar (pierce), rebotar (bounces),
## buscar (homing) y escala/daño variables (fusiones del Clip Oxidado).
class_name Kunai
extends Area2D

signal finished(kunai: Kunai)
## Golpe aplicado a un enemigo (los objetos reaccionan: marcas, quemaduras...).
signal hit_target(kunai: Kunai, hurtbox: HurtboxComponent, info: DamageInfo)

enum End { NONE, RANGE, WALL, ENEMY, MERGED, CLEARED }

const FALL_PORTION: float = 0.18
const HEIGHT: float = 38.0
const HOMING_RADIUS: float = 620.0
const BASE_RADIUS: float = 11.0

var velocity: Vector2 = Vector2.ZERO
var damage: float = 3.5
var pierce_left: int = 0
var bounces_left: int = 0
var homing: float = 0.0
var range_px: float = 780.0
var travelled: float = 0.0
var active: bool = false
var tags: PackedStringArray = PackedStringArray()
var volley_id: int = 0
var size: float = 1.0
var age: float = 0.0
var bounced: int = 0
var end_reason: End = End.NONE
var _hit_ids: Dictionary[int, bool] = {}

@onready var visual: Node2D = $Visual
@onready var sprite: Sprite2D = $Visual/Sprite
@onready var shadow: Sprite2D = $Shadow
@onready var trail: Line2D = $Trail
@onready var shape: CollisionShape2D = $Shape


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	deactivate()


func launch(origin: Vector2, dir: Vector2, inherited: Vector2, spec: ShotSpec) -> void:
	global_position = origin
	velocity = dir.normalized() * spec.speed + inherited
	damage = spec.damage
	pierce_left = spec.pierce
	bounces_left = spec.bounces
	homing = spec.homing
	range_px = spec.range_px
	tags = spec.tags.duplicate()
	volley_id = spec.volley_id
	travelled = 0.0
	age = 0.0
	bounced = 0
	end_reason = End.NONE
	_hit_ids.clear()
	set_size(spec.scale)
	visual.rotation = velocity.angle()
	visual.position = Vector2(0, -HEIGHT)
	sprite.modulate = Color.WHITE
	trail.clear_points()
	active = true
	visible = true
	set_deferred("monitoring", true)
	set_deferred("process_mode", Node.PROCESS_MODE_INHERIT)


func set_size(s: float) -> void:
	size = s
	scale = Vector2.ONE * s


func radius() -> float:
	return BASE_RADIUS * size


func has_tag(tag: String) -> bool:
	return tags.has(tag)


## Punto donde se ve el frasco (para hilos y trazos).
func visual_point() -> Vector2:
	return global_position + visual.position * scale


func deactivate() -> void:
	active = false
	visible = false
	set_deferred("monitoring", false)
	set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)


func _physics_process(delta: float) -> void:
	if not active:
		return
	age += delta
	if homing > 0.0:
		_steer(delta)
	var step := velocity * delta
	# Paredes y obstáculos: rayo entre la posición anterior y la nueva (sin atravesar
	# paredes aunque el kunai sea rápido).
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + step, 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		if bounces_left > 0:
			_bounce(hit["position"] as Vector2, hit["normal"] as Vector2)
			return
		global_position = hit["position"] as Vector2
		_break(End.WALL)
		return
	global_position += step
	travelled += step.length()
	# Tramo final: el kunai pierde altura y cae, como las lágrimas de Isaac.
	var t := travelled / range_px
	var fall_t := clampf((t - (1.0 - FALL_PORTION)) / FALL_PORTION, 0.0, 1.0)
	visual.position.y = lerpf(-HEIGHT, -4.0, fall_t * fall_t)
	visual.rotation = velocity.angle() + (0.5 * fall_t * signf(velocity.x) if absf(velocity.x) > 1.0 else 0.0)
	shadow.scale = Vector2.ONE * lerpf(0.8, 1.1, fall_t)
	trail.add_point(visual.position)
	if trail.get_point_count() > 6:
		trail.remove_point(0)
	for i in trail.get_point_count():
		trail.set_point_position(i, trail.get_point_position(i) - step / scale.x)
	if travelled >= range_px:
		_break(End.RANGE)


## Gira la velocidad hacia el enemigo vivo más cercano (Polilla Prensada).
func _steer(delta: float) -> void:
	var best: Node2D = null
	var best_d := HOMING_RADIUS
	for e in get_tree().get_nodes_in_group(&"enemies"):
		var en := e as Enemy
		if en == null or en.is_dead or not en.spawned:
			continue
		var d := en.global_position.distance_to(global_position)
		if d < best_d:
			best_d = d
			best = en
	if best == null:
		return
	var want := (best.global_position + Vector2(0, -30) - global_position).angle()
	var cur := velocity.angle()
	var diff := wrapf(want - cur, -PI, PI)
	var turn := clampf(diff, -homing * delta, homing * delta)
	velocity = velocity.rotated(turn)


func _bounce(at: Vector2, normal: Vector2) -> void:
	bounces_left -= 1
	bounced += 1
	global_position = at + normal * 2.0
	velocity = velocity.bounce(normal)
	visual.rotation = velocity.angle()
	trail.clear_points()
	InkFX.splash(get_tree().current_scene, at, normal, InkFX.Kind.ALLY, 0.35)
	AudioManager.play("kunai_break", -12.0, 0.2)


func _on_area_entered(area: Area2D) -> void:
	if not active:
		return
	var hb := area as HurtboxComponent
	if hb == null:
		return
	var id := hb.get_instance_id()
	if _hit_ids.has(id):
		return
	_hit_ids[id] = true
	var info := DamageInfo.make(damage, self, velocity.normalized(), 260.0)
	info.tags = tags
	if hb.receive(info):
		RunManager.register_damage(info.amount)
		AudioManager.play("kunai_hit", -2.0)
		hit_target.emit(self, hb, info)
		Events.kunai_hit.emit(self, hb, info)
	if pierce_left > 0:
		pierce_left -= 1
	else:
		_break(End.ENEMY)


func _on_body_entered(_body: Node2D) -> void:
	if active and bounces_left <= 0:
		_break(End.WALL)


## Termina el kunai sin salpicar (fusión del Clip, limpieza de sala).
func retire(reason: End) -> void:
	if not active:
		return
	end_reason = reason
	deactivate()
	finished.emit(self)


func _break(reason: End) -> void:
	if not active:
		return
	end_reason = reason
	var at := global_position + visual.position * Vector2(0, 0.5)
	InkFX.splash(get_tree().current_scene, at, velocity.normalized(), InkFX.Kind.ALLY, (1.0 if reason == End.ENEMY else 0.7) * size)
	if reason != End.ENEMY:
		AudioManager.play("kunai_break", -6.0)
	deactivate()
	Events.kunai_finished.emit(self)
	finished.emit(self)
