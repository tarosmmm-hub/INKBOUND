## Descripción de un disparo antes de crearse. Los objetos la modifican en orden de
## prioridad (ProjectileModifier) y después el arma la convierte en kunais reales.
class_name ShotSpec
extends RefCounted

var origin: Vector2 = Vector2.ZERO
var direction: Vector2 = Vector2.RIGHT
## Velocidad heredada del lanzador (como en Isaac, el kunai arrastra parte del movimiento).
var inherited_velocity: Vector2 = Vector2.ZERO
var damage: float = 3.5
var speed: float = 900.0
var range_px: float = 780.0
var count: int = 1
var spread_degrees: float = 0.0
## Si es > 0, los kunais salen en paralelo separados por esta distancia (sin abanico).
var lane_gap: float = 0.0
var scale: float = 1.0
var pierce: int = 0
var bounces: int = 0
## Giro máximo hacia el enemigo más cercano, en radianes por segundo.
var homing: float = 0.0
## Retraso antes de salir (copias de la Nota al Pie).
var delay: float = 0.0
## Identificador de la ráfaga: los kunais de la misma ráfaga no se fusionan entre sí.
var volley_id: int = 0
## Profundidad de generación: proyectiles creados por efectos de otros proyectiles.
## Se limita para evitar cascadas infinitas entre sinergias.
var generation: int = 0
var tags: PackedStringArray = PackedStringArray(["kunai"])


func duplicate_spec() -> ShotSpec:
	var s := ShotSpec.new()
	s.origin = origin
	s.direction = direction
	s.inherited_velocity = inherited_velocity
	s.damage = damage
	s.speed = speed
	s.range_px = range_px
	s.count = count
	s.spread_degrees = spread_degrees
	s.lane_gap = lane_gap
	s.scale = scale
	s.pierce = pierce
	s.bounces = bounces
	s.homing = homing
	s.delay = delay
	s.volley_id = volley_id
	s.generation = generation
	s.tags = tags.duplicate()
	return s


func has_tag(tag: String) -> bool:
	return tags.has(tag)


func add_tag(tag: String) -> void:
	if not tags.has(tag):
		tags.append(tag)


## Desplazamiento lateral de cada kunai respecto al origen (carriles paralelos).
func lane_offsets() -> Array[Vector2]:
	var out: Array[Vector2] = []
	var n := maxi(count, 0)
	var side := direction.normalized().orthogonal()
	for i in n:
		if lane_gap <= 0.0 or n <= 1:
			out.append(Vector2.ZERO)
		else:
			out.append(side * lane_gap * (float(i) - float(n - 1) * 0.5))
	return out


## Direcciones finales de cada kunai según count y spread (o carriles paralelos).
func directions() -> Array[Vector2]:
	var out: Array[Vector2] = []
	if count <= 0:
		return out
	if count <= 1 or (lane_gap > 0.0 and spread_degrees <= 0.0):
		for i in count:
			out.append(direction.normalized())
		return out
	var total := deg_to_rad(spread_degrees)
	for i in count:
		var t := float(i) / float(count - 1) - 0.5
		out.append(direction.normalized().rotated(total * t))
	return out
