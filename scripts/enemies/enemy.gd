## Base mínima compartida por los enemigos: vida, reacción al daño, aparición y muerte.
## Cada enemigo implementa su propia IA en su script (no hay una IA genérica).
class_name Enemy
extends CharacterBody2D

signal defeated(enemy: Enemy)

@export var max_health: float = 14.0
@export var contact_damage: float = 1.0
## Retroceso recibido multiplicado por este factor (enemigos pesados: menos).
@export var knockback_resist: float = 0.0
@export var paper_scraps: int = 8

var spawned: bool = false
var is_dead: bool = false
var knockback: Vector2 = Vector2.ZERO
## Estados alterados que aplican los objetos (segundos restantes).
var burn_time: float = 0.0
var burn_damage: float = 0.0
var mark_time: float = 0.0
var stun_time: float = 0.0
var _burn_tick: float = 0.0
var _status_fx: EnemyStatusFX

@onready var health: HealthComponent = $Health
@onready var hurtbox: HurtboxComponent = $Hurtbox
@onready var contact: HitboxComponent = $Contact


func _ready() -> void:
	health.max_health = max_health
	health.reset()
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	contact.damage = contact_damage
	add_to_group(&"enemies")


func player() -> Node2D:
	return get_tree().get_first_node_in_group(&"player") as Node2D


func play_rect() -> Rect2:
	var room := get_tree().get_first_node_in_group(&"room")
	if room != null and room.has_method("get_play_rect"):
		return room.call("get_play_rect") as Rect2
	return Rect2(-10000, -10000, 20000, 20000)


# --- Estados alterados -----------------------------------------------------------

const BURN_TICK: float = 0.5


## Arde: `damage` por tic cada 0,5 s durante `seconds` (Vela de Lectura).
func burn(seconds: float, damage: float) -> void:
	if is_dead:
		return
	burn_time = maxf(burn_time, seconds)
	burn_damage = maxf(burn_damage, damage)
	_ensure_status_fx()


## Marca: recibe el doble de daño mientras dure (Sello del Encuadernador).
func mark(seconds: float) -> void:
	if is_dead:
		return
	mark_time = maxf(mark_time, seconds)
	health.damage_taken_multiplier = 2.0
	_ensure_status_fx()


## Atrapado: no se mueve ni ataca (red del Encuadernado). La IA lo consulta con is_stunned().
func stun(seconds: float) -> void:
	if is_dead:
		return
	stun_time = maxf(stun_time, seconds)
	_ensure_status_fx()


func is_stunned() -> bool:
	return stun_time > 0.0


func is_marked() -> bool:
	return mark_time > 0.0


func is_burning() -> bool:
	return burn_time > 0.0


func _ensure_status_fx() -> void:
	if _status_fx == null:
		_status_fx = EnemyStatusFX.new()
		_status_fx.enemy = self
		add_child(_status_fx)


## Avanza los estados. Lo llama cada IA al principio de su _physics_process.
func tick_status(delta: float) -> void:
	if burn_time > 0.0:
		burn_time -= delta
		_burn_tick += delta
		if _burn_tick >= BURN_TICK:
			_burn_tick -= BURN_TICK
			var info := DamageInfo.make(burn_damage, null, Vector2.ZERO, 0.0)
			info.tags = PackedStringArray(["burn"])
			if health.take_damage(info):
				RunManager.register_damage(info.amount)
		if burn_time <= 0.0:
			_burn_tick = 0.0
	if mark_time > 0.0:
		mark_time -= delta
		if mark_time <= 0.0:
			health.damage_taken_multiplier = 1.0
	if stun_time > 0.0:
		stun_time = maxf(0.0, stun_time - delta)


func _on_damaged(info: DamageInfo) -> void:
	knockback += info.direction * info.knockback * (1.0 - knockback_resist)
	AudioManager.play("enemy_hurt", -3.0)
	FX.hit_stop(0.03)
	FX.shake(0.15)
	_on_hurt(info)


func _on_died(info: DamageInfo) -> void:
	if is_dead:
		return
	is_dead = true
	contact.active = false
	hurtbox.set_deferred("monitorable", false)
	set_deferred("collision_layer", 0)
	AudioManager.play("enemy_death")
	FX.feedback(FX.Tier.MEDIUM)
	InkFX.paper_burst(get_tree().current_scene, global_position + Vector2(0, -30), paper_scraps)
	InkFX.splash(get_tree().current_scene, global_position, info.direction, InkFX.Kind.ENEMY, 2.2)
	Events.enemy_killed.emit(self)
	defeated.emit(self)
	_on_death(info)


## Ganchos para la IA concreta.
func _on_hurt(_info: DamageInfo) -> void:
	pass


func _on_death(_info: DamageInfo) -> void:
	queue_free()


func apply_knockback(delta: float) -> Vector2:
	var k := knockback
	knockback = knockback.move_toward(Vector2.ZERO, 2400.0 * delta)
	return k
