## Kunai-tintero: frasco de tinta con hoja de plumín. Al chocar se rompe y mancha.
## Se reutiliza desde ProjectilePool: nunca se libera durante la sala.
class_name Kunai
extends Area2D

signal finished(kunai: Kunai)

const FALL_PORTION: float = 0.18

var velocity: Vector2 = Vector2.ZERO
var damage: float = 3.5
var pierce_left: int = 0
var range_px: float = 780.0
var travelled: float = 0.0
var active: bool = false
var tags: PackedStringArray = PackedStringArray()
var _hit_ids: Dictionary[int, bool] = {}

@onready var visual: Node2D = $Visual
@onready var sprite: Sprite2D = $Visual/Sprite
@onready var shadow: Sprite2D = $Shadow
@onready var trail: Line2D = $Trail


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	deactivate()


func launch(origin: Vector2, dir: Vector2, inherited: Vector2, spec: ShotSpec) -> void:
	global_position = origin
	velocity = dir.normalized() * spec.speed + inherited
	damage = spec.damage
	pierce_left = spec.pierce
	range_px = spec.range_px
	tags = spec.tags
	travelled = 0.0
	_hit_ids.clear()
	scale = Vector2.ONE * spec.scale
	visual.rotation = velocity.angle()
	visual.position = Vector2(0, -38)
	trail.clear_points()
	active = true
	visible = true
	set_deferred("monitoring", true)
	set_deferred("process_mode", Node.PROCESS_MODE_INHERIT)


func deactivate() -> void:
	active = false
	visible = false
	set_deferred("monitoring", false)
	set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)


func _physics_process(delta: float) -> void:
	if not active:
		return
	var step := velocity * delta
	# Paredes y obstáculos: rayo entre la posición anterior y la nueva (sin atravesar
	# paredes aunque el kunai sea rápido).
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + step, 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		global_position = hit["position"] as Vector2
		_break(false)
		return
	global_position += step
	travelled += step.length()
	# Tramo final: el kunai pierde altura y cae, como las lágrimas de Isaac.
	var t := travelled / range_px
	var fall_t := clampf((t - (1.0 - FALL_PORTION)) / FALL_PORTION, 0.0, 1.0)
	visual.position.y = lerpf(-38.0, -4.0, fall_t * fall_t)
	visual.rotation = velocity.angle() + (0.5 * fall_t * signf(velocity.x) if absf(velocity.x) > 1.0 else 0.0)
	shadow.scale = Vector2.ONE * lerpf(0.8, 1.1, fall_t)
	trail.add_point(visual.position)
	if trail.get_point_count() > 6:
		trail.remove_point(0)
	for i in trail.get_point_count():
		trail.set_point_position(i, trail.get_point_position(i) - step)
	if travelled >= range_px:
		_break(false)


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
		RunManager.register_damage(damage)
		AudioManager.play("kunai_hit", -2.0)
	if pierce_left > 0:
		pierce_left -= 1
	else:
		_break(true)


func _on_body_entered(_body: Node2D) -> void:
	if active:
		_break(false)


func _break(hit_enemy: bool) -> void:
	if not active:
		return
	var at := global_position + visual.position * Vector2(0, 0.5)
	InkFX.splash(get_tree().current_scene, at, velocity.normalized(), InkFX.Kind.ALLY, 1.0 if hit_enemy else 0.7)
	if not hit_enemy:
		AudioManager.play("kunai_break", -6.0)
	deactivate()
	finished.emit(self)
