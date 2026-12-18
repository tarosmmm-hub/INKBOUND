## Mancha de tinta en el suelo: forma orgánica + gotas satélite + brillo húmedo que se seca.
class_name InkStain
extends Node2D

var kind: InkFX.Kind = InkFX.Kind.ALLY
var radius: float = 18.0
var lifetime: float = 4.0
var satellites: int = 5
var _age: float = 0.0
var _blobs: PackedVector3Array = PackedVector3Array()  # x, y, r
var _shape: PackedVector2Array = PackedVector2Array()
var _dir: Vector2 = Vector2.ZERO


func setup(at: Vector2, dir: Vector2, p_kind: InkFX.Kind, size: float) -> void:
	position = at
	kind = p_kind
	_dir = dir
	radius = 16.0 * size
	z_index = -1


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(position)
	# Contorno irregular: la tinta "se funde" con bordes ondulados.
	var n := 18
	for i in n:
		var a := TAU * float(i) / float(n)
		var r := radius * (0.78 + 0.32 * rng.randf())
		_shape.append(Vector2(cos(a), sin(a) * 0.62) * r)
	for i in satellites:
		var spread := _dir.angle() + rng.randf_range(-1.1, 1.1) if _dir != Vector2.ZERO else rng.randf() * TAU
		var d := radius * rng.randf_range(1.2, 2.3)
		_blobs.append(Vector3(cos(spread) * d, sin(spread) * d * 0.62, rng.randf_range(2.0, 4.5) * radius / 16.0))


func _process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var fade := 1.0 - clampf((_age - lifetime * 0.6) / (lifetime * 0.4), 0.0, 1.0)
	var ink := InkFX.INK_PURE
	ink.a = 0.92 * fade
	draw_colored_polygon(_shape, ink)
	for b in _blobs:
		draw_circle(Vector2(b.x, b.y), b.z, ink)
	# Brillo húmedo: se seca en el primer segundo.
	var wet := clampf(1.0 - _age / 1.2, 0.0, 1.0) * fade
	if wet > 0.0:
		var glint := InkFX.GLINT_GOLD if kind == InkFX.Kind.ALLY else InkFX.GLINT_COLD
		glint.a = 0.85 * wet
		draw_arc(Vector2(-radius * 0.15, -radius * 0.12), radius * 0.45, PI * 1.05, PI * 1.6, 8, glint, 2.0, true)
		draw_circle(Vector2(-radius * 0.38, -radius * 0.2), 1.8, Color(1, 1, 1, 0.9 * wet))
