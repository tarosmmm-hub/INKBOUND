## Controlador de Nib: movimiento en 8 direcciones con inercia, lanzamiento de
## kunais-tintero en 4 direcciones independiente del movimiento (estilo Isaac) y
## dash-charco con invulnerabilidad.
class_name Nib
extends CharacterBody2D

signal kunai_requested(spec: ShotSpec)
signal died

enum State { NORMAL, DASH, HURT, DEAD }

const SHOOT_ACTIONS: Dictionary[String, Vector2] = {
	"shoot_up": Vector2.UP, "shoot_down": Vector2.DOWN,
	"shoot_left": Vector2.LEFT, "shoot_right": Vector2.RIGHT,
}
const HURT_TIME: float = 0.18
## Altura desde los pies a la que nace el kunai (la mano de Nib).
const HAND_HEIGHT: float = 52.0
## Margen de invulnerabilidad al aterrizar del vuelo del Origamista.
const FLIGHT_LANDING_GRACE: float = 0.15

@export var stats: PlayerStats

var state: State = State.NORMAL
var facing: Vector2 = Vector2.DOWN
var shoot_dir: Vector2 = Vector2.ZERO
var pipeline: ShotPipeline = ShotPipeline.new()
## Entrada inyectable para tests y bots: si `use_virtual_input` es true se ignora Input.
var use_virtual_input: bool = false
var virtual_move: Vector2 = Vector2.ZERO
var virtual_shoot: Vector2 = Vector2.ZERO
var virtual_dash: bool = false
var virtual_use_item: bool = false
var virtual_use_seal: bool = false
var input_enabled: bool = true

var _fire_cooldown: float = 0.0
var _throw_anim_time: float = -1.0
var _dash_time: float = 0.0
var _dash_cooldown: float = 0.0
var _dash_buffer: float = 0.0
var _dash_dir: Vector2 = Vector2.ZERO
var _dash_invuln: bool = false
var _hurt_time: float = 0.0
var _shoot_order: Array[String] = []
var _trail_timer: float = 0.0

@onready var health: HealthComponent = $Health
@onready var hurtbox: HurtboxComponent = $Hurtbox
@onready var visual: NibVisual = $Visual
var inventory: Inventory


func _ready() -> void:
	if stats == null:
		stats = PlayerStats.new()
	# Cada Nib trabaja con su copia: los objetos nunca tocan el recurso compartido.
	inventory = Inventory.new()
	inventory.name = "Inventory"
	add_child(inventory)
	inventory.setup(self)
	health.max_health = stats.max_health_halves()
	health.invulnerability_time = stats.invulnerability_after_hit
	health.reset()
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	health.health_changed.connect(func(c: float, m: float) -> void: Events.player_health_changed.emit(int(c), int(m)))
	add_to_group(&"player")
	Events.player_spawned.emit(self)
	Events.player_health_changed.emit(int(health.current), int(health.max_health))


func _move_input() -> Vector2:
	if not input_enabled:
		return Vector2.ZERO
	if use_virtual_input:
		return virtual_move.limit_length(1.0)
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")


## Dirección de lanzamiento: la última flecha pulsada entre las que siguen apretadas.
func _shoot_input() -> Vector2:
	if not input_enabled:
		return Vector2.ZERO
	if use_virtual_input:
		return virtual_shoot
	for action: String in SHOOT_ACTIONS:
		var held := Input.is_action_pressed(action)
		var known := _shoot_order.has(action)
		if held and not known:
			_shoot_order.append(action)
		elif not held and known:
			_shoot_order.erase(action)
	return SHOOT_ACTIONS[_shoot_order.back()] if not _shoot_order.is_empty() else Vector2.ZERO


func _dash_pressed() -> bool:
	if not input_enabled:
		return false
	if use_virtual_input:
		var v := virtual_dash
		virtual_dash = false
		return v
	return Input.is_action_just_pressed("dash")


func _item_input() -> void:
	if not input_enabled or state == State.DEAD:
		virtual_use_item = false
		virtual_use_seal = false
		return
	var use_item := virtual_use_item or (not use_virtual_input and Input.is_action_just_pressed("use_item"))
	var use_seal := virtual_use_seal or (not use_virtual_input and Input.is_action_just_pressed("use_seal"))
	virtual_use_item = false
	virtual_use_seal = false
	if use_item:
		inventory.use_active()
	if use_seal:
		inventory.use_seal()


func _physics_process(delta: float) -> void:
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)
	var prev_cd := _dash_cooldown
	_dash_cooldown = maxf(0.0, _dash_cooldown - delta)
	if prev_cd > 0.0:
		Events.dash_cooldown_changed.emit(1.0 - _dash_cooldown / stats.dash_cooldown)
	_dash_buffer = maxf(0.0, _dash_buffer - delta)
	if _dash_pressed():
		_dash_buffer = stats.dash_buffer
	_item_input()
	match state:
		State.NORMAL: _state_normal(delta)
		State.DASH: _state_dash(delta)
		State.HURT: _state_hurt(delta)
		State.DEAD: velocity = velocity.move_toward(Vector2.ZERO, stats.friction * delta)
	move_and_slide()
	_update_visual(delta)


func _state_normal(delta: float) -> void:
	var move := _move_input()
	var target := move * stats.move_px()
	var rate := stats.acceleration if move != Vector2.ZERO else stats.friction
	velocity = velocity.move_toward(target, rate * delta)
	if move != Vector2.ZERO:
		facing = move
	shoot_dir = _shoot_input()
	if shoot_dir != Vector2.ZERO and _fire_cooldown <= 0.0:
		_throw()
	if _dash_buffer > 0.0 and _dash_cooldown <= 0.0:
		_start_dash(move)


## Disparo con las estadísticas actuales y la tubería de objetos ya aplicada.
func make_shot_spec(dir: Vector2) -> ShotSpec:
	var base := ShotSpec.new()
	base.origin = global_position
	base.direction = dir
	# Solo se hereda el movimiento perpendicular y a favor, como en Isaac: evita kunais lentos.
	base.inherited_velocity = velocity * stats.shot_inherit
	if base.inherited_velocity.dot(dir) < 0.0:
		base.inherited_velocity -= dir * base.inherited_velocity.dot(dir)
	base.damage = stats.damage
	base.speed = stats.shot_px()
	base.range_px = stats.range_px()
	return pipeline.build(base)


func _throw() -> void:
	_fire_cooldown = stats.fire_interval()
	_throw_anim_time = 0.0
	var spec := make_shot_spec(shoot_dir)
	kunai_requested.emit(spec)
	Events.kunai_thrown.emit(shoot_dir)
	AudioManager.play("kunai_throw", -4.0, 0.1)


func _start_dash(move: Vector2) -> void:
	_dash_buffer = 0.0
	_dash_dir = (move if move != Vector2.ZERO else facing).normalized()
	_dash_time = 0.0
	state = State.DASH
	_dash_cooldown = stats.dash_cooldown
	Events.dash_cooldown_changed.emit(0.0)
	Events.player_dashed.emit()
	AudioManager.play("dash", -3.0)
	FX.feedback(FX.Tier.SMALL)
	InkFX.splash(get_tree().current_scene, global_position, _dash_dir, InkFX.Kind.ALLY, 0.8)


func _state_dash(delta: float) -> void:
	_dash_time += delta
	var t := _dash_time
	# Origamista: el dash es un vuelo corto, invulnerable de principio a fin.
	var flight := inventory.has_transformation(&"origamista")
	var want_invuln := (t >= stats.dash_invuln_start and t <= stats.dash_invuln_end) or flight
	if want_invuln and not _dash_invuln:
		health.push_invulnerable()
		_dash_invuln = true
	elif not want_invuln and _dash_invuln:
		health.pop_invulnerable()
		_dash_invuln = false
	# Curva: arranque explosivo y frenada al final.
	var k := 1.0 - pow(clampf(t / stats.dash_duration, 0.0, 1.0), 3.0)
	velocity = _dash_dir * stats.dash_speed() * (0.55 + 0.75 * k)
	_trail_timer -= delta
	if _trail_timer <= 0.0:
		_trail_timer = 0.035
		InkFX.puddle(get_tree().current_scene, global_position, 0.7, 1.4)
	if t >= stats.dash_duration:
		_end_dash()


func _end_dash() -> void:
	if _dash_invuln:
		health.pop_invulnerable()
		_dash_invuln = false
	if inventory.has_transformation(&"origamista") and state == State.DASH:
		health.grant_invulnerability(FLIGHT_LANDING_GRACE)
	state = State.NORMAL
	velocity = _dash_dir * stats.move_px() * 0.8


func is_flying() -> bool:
	return state == State.DASH and inventory.has_transformation(&"origamista")


func is_dashing() -> bool:
	return state == State.DASH


func dash_ready_ratio() -> float:
	return 1.0 - _dash_cooldown / stats.dash_cooldown


## Recoge un objeto (atril). Devuelve el objeto desplazado o null.
func pick_up(item: ItemData) -> ItemData:
	var displaced := inventory.add_item(item)
	visual.hold_up(item.icon)
	AudioManager.play("item_pickup", -2.0, 0.0)
	FX.feedback(FX.Tier.SMALL)
	return displaced


func set_look(look: StringName) -> void:
	visual.set_look(look)


func _state_hurt(delta: float) -> void:
	_hurt_time -= delta
	velocity = velocity.move_toward(Vector2.ZERO, stats.friction * 0.6 * delta)
	if _hurt_time <= 0.0:
		state = State.NORMAL


func _on_damaged(info: DamageInfo) -> void:
	if state == State.DASH:
		_end_dash()
	if state != State.DEAD:
		state = State.HURT
		_hurt_time = HURT_TIME
	var dir := info.direction if info.direction != Vector2.ZERO else -facing
	velocity = dir.normalized() * stats.knockback_on_hit
	visual.flash()
	visual.play(NibVisual.Anim.HURT)
	FX.feedback(FX.Tier.LARGE if health.current > 0.0 else FX.Tier.LARGE)
	InkFX.splash(get_tree().current_scene, global_position + Vector2(0, -50), -dir, InkFX.Kind.ALLY, 1.1)
	AudioManager.play("player_hurt")
	Events.player_damaged.emit(int(health.current), int(health.max_health))


func _on_died(_info: DamageInfo) -> void:
	state = State.DEAD
	input_enabled = false
	visual.play(NibVisual.Anim.DEATH)
	visual.set_blink(false)
	AudioManager.play("player_death")
	FX.hit_stop(0.2)
	hurtbox.set_deferred("monitorable", false)
	died.emit()
	Events.player_died.emit()


func _update_visual(delta: float) -> void:
	visual.move_velocity = velocity
	visual.flying = is_flying()
	visual.set_blink(health.is_invulnerable() and state != State.DASH and state != State.DEAD)
	if state == State.DEAD:
		return
	# Piernas siguen el movimiento; cabeza y brazo miran hacia donde se lanza.
	var lower := velocity if velocity.length() > 40.0 else facing
	var upper := shoot_dir if shoot_dir != Vector2.ZERO else lower
	visual.set_facings(upper, lower)
	match state:
		State.DASH:
			visual.play(NibVisual.Anim.DASH)
		State.HURT:
			visual.play(NibVisual.Anim.HURT)
		_:
			visual.play(NibVisual.Anim.WALK if velocity.length() > 60.0 else NibVisual.Anim.IDLE)
	# Brazo: suelta (1 cuadro) -> remate (2) -> carga (2) mientras se mantiene el disparo.
	if _throw_anim_time >= 0.0:
		_throw_anim_time += delta
		var f := int(_throw_anim_time * 14.0)
		if f < 1:
			visual.set_throw_frame(NibVisual.Throw.SUELTA)
		elif f < 3:
			visual.set_throw_frame(NibVisual.Throw.REMATE)
		elif shoot_dir != Vector2.ZERO:
			visual.set_throw_frame(NibVisual.Throw.CARGA)
		else:
			visual.set_throw_frame(NibVisual.Throw.NONE)
			_throw_anim_time = -1.0
	else:
		visual.set_throw_frame(NibVisual.Throw.NONE)
