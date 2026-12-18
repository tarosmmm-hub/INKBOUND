## Datos de un golpe. Viaja del Hitbox al Hurtbox y de ahí al HealthComponent.
class_name DamageInfo
extends RefCounted

var amount: float = 1.0
var source: Node = null
## Dirección del golpe (normalizada) para el retroceso y los efectos.
var direction: Vector2 = Vector2.ZERO
var knockback: float = 0.0
## Etiquetas libres para objetos y sinergias futuras ("kunai", "explosive", "ink"...).
var tags: PackedStringArray = PackedStringArray()


static func make(p_amount: float, p_source: Node = null, p_direction: Vector2 = Vector2.ZERO, p_knockback: float = 0.0) -> DamageInfo:
	var d := DamageInfo.new()
	d.amount = p_amount
	d.source = p_source
	d.direction = p_direction
	d.knockback = p_knockback
	return d
