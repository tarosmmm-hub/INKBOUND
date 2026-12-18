## Vida reutilizable para el jugador, enemigos y jefes.
## Emite `died` exactamente una vez. Admite invulnerabilidad temporal (i-frames).
class_name HealthComponent
extends Node

signal damaged(info: DamageInfo)
signal healed(amount: float)
signal health_changed(current: float, maximum: float)
signal died(info: DamageInfo)

@export var max_health: float = 10.0
## Segundos de invulnerabilidad tras recibir daño (0 = ninguno).
@export var invulnerability_time: float = 0.0

var current: float = 0.0
var is_dead: bool = false
var _invulnerable_left: float = 0.0
var _invulnerable_locks: int = 0


func _ready() -> void:
	current = max_health


func reset(new_max: float = -1.0) -> void:
	if new_max > 0.0:
		max_health = new_max
	current = max_health
	is_dead = false
	_invulnerable_left = 0.0
	_invulnerable_locks = 0
	health_changed.emit(current, max_health)


## Los i-frames corren en tiempo de juego: se pausan con la pausa y el hit-stop.
func _process(delta: float) -> void:
	if _invulnerable_left > 0.0:
		_invulnerable_left = maxf(0.0, _invulnerable_left - delta)


func is_invulnerable() -> bool:
	return _invulnerable_locks > 0 or _invulnerable_left > 0.0


## Bloqueos de invulnerabilidad apilables (dash, transiciones). Cada push necesita su pop.
func push_invulnerable() -> void:
	_invulnerable_locks += 1


func pop_invulnerable() -> void:
	_invulnerable_locks = maxi(0, _invulnerable_locks - 1)


func grant_invulnerability(seconds: float) -> void:
	_invulnerable_left = maxf(_invulnerable_left, seconds)


## Aplica daño. Devuelve true si el golpe se aplicó.
func take_damage(info: DamageInfo) -> bool:
	if is_dead or is_invulnerable() or info.amount <= 0.0:
		return false
	current = maxf(0.0, current - info.amount)
	damaged.emit(info)
	health_changed.emit(current, max_health)
	if current <= 0.0:
		is_dead = true
		died.emit(info)
	elif invulnerability_time > 0.0:
		grant_invulnerability(invulnerability_time)
	return true


func heal(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return
	var before := current
	current = minf(max_health, current + amount)
	if current > before:
		healed.emit(current - before)
		health_changed.emit(current, max_health)
