## Modificador de disparos aportado por un objeto. Fase 2 añadirá subclases concretas
## (triple, rastreador, perforante, rebote, tintero-bomba...).
class_name ProjectileModifier
extends Resource

## Menor prioridad se aplica antes. Orden determinista entre objetos.
@export var priority: int = 100
@export var id: StringName = &""


func apply(_spec: ShotSpec) -> void:
	pass
