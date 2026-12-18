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
var scale: float = 1.0
var pierce: int = 0
var bounces: int = 0
var homing: float = 0.0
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
	s.scale = scale
	s.pierce = pierce
	s.bounces = bounces
	s.homing = homing
	s.generation = generation
	s.tags = tags.duplicate()
	return s


## Direcciones finales de cada kunai según count y spread.
func directions() -> Array[Vector2]:
	var out: Array[Vector2] = []
	if count <= 1:
		out.append(direction.normalized())
		return out
	var total := deg_to_rad(spread_degrees)
	for i in count:
		var t := float(i) / float(count - 1) - 0.5
		out.append(direction.normalized().rotated(total * t))
	return out
