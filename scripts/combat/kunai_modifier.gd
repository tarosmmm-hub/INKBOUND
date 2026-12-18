## Modificador de kunai configurable desde datos (.tres): varios kunais en paralelo o en
## abanico, atravesar, rebotar, buscar, tamaño y etiquetas de efecto (p. ej. "mark").
class_name KunaiModifier
extends ProjectileModifier

## Kunais extra por lanzamiento (Tijeras Plegables: +1).
@export var extra_count: int = 0
## Separación lateral entre kunais paralelos, en píxeles (0 = abanico con spread).
@export var lane_gap: float = 0.0
@export var spread_degrees: float = 0.0
## Atravesar enemigos (se queda con el mayor de todos los objetos).
@export var pierce: int = 0
## Rebotes en paredes (se suman).
@export var bounces: int = 0
## Giro hacia el enemigo más cercano, en rad/s (se queda con el mayor).
@export var homing: float = 0.0
@export var scale_mult: float = 1.0
@export var tags: PackedStringArray = PackedStringArray()


func apply(spec: ShotSpec) -> void:
	spec.count += extra_count
	if lane_gap > 0.0:
		spec.lane_gap = maxf(spec.lane_gap, lane_gap)
	if spread_degrees > 0.0:
		spec.spread_degrees = maxf(spec.spread_degrees, spread_degrees)
	spec.pierce = maxi(spec.pierce, pierce)
	spec.bounces += bounces
	spec.homing = maxf(spec.homing, homing)
	spec.scale *= scale_mult
	for t in tags:
		spec.add_tag(t)
