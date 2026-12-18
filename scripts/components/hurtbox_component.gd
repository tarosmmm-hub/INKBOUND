## Zona que recibe golpes y los reenvía a un HealthComponent.
class_name HurtboxComponent
extends Area2D

signal hit_received(info: DamageInfo, applied: bool)

@export var health: HealthComponent


func receive(info: DamageInfo) -> bool:
	if health == null:
		return false
	var applied := health.take_damage(info)
	hit_received.emit(info, applied)
	return applied
