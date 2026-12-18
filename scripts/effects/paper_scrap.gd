## Trozo de papel plegado que sale despedido, gira y se posa en el suelo.
class_name PaperScrap
extends Node2D

var _v: Vector2 = Vector2.ZERO
var _h: float = 20.0
var _vh: float = 300.0
var _spin: float = 0.0
var _angle: float = 0.0
var _color: Color = InkFX.PAPER
var _age: float = 0.0
var _poly: PackedVector2Array = PackedVector2Array()
var _landed: bool = false


func setup(at: Vector2, color: Color) -> void:
	position = at
	_color = color
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var a := rng.randf() * TAU
	_v = Vector2(cos(a), sin(a) * 0.6) * rng.randf_range(90.0, 260.0)
	_vh = rng.randf_range(200.0, 420.0)
	_spin = rng.randf_range(-12.0, 12.0)
	var s := rng.randf_range(6.0, 12.0)
	# Triángulos y cuadriláteros: pliegues de origami rotos.
	_poly = PackedVector2Array([Vector2(-s, -s * 0.6), Vector2(s, -s * 0.3), Vector2(s * 0.4, s * 0.8)])
	if rng.randf() < 0.5:
		_poly.append(Vector2(-s * 0.7, s * 0.5))


func _process(delta: float) -> void:
	_age += delta
	if not _landed:
		position += _v * delta
		_vh -= 1300.0 * delta
		_h += _vh * delta
		_angle += _spin * delta
		if _h <= 0.0:
			_h = 0.0
			_landed = true
	if _age > 2.4:
		modulate.a -= delta * 2.0
		if modulate.a <= 0.0:
			queue_free()
	queue_redraw()


func _draw() -> void:
	var off := Vector2(0, -_h)
	draw_set_transform(off, _angle)
	draw_colored_polygon(_poly, _color)
	var outline := _poly.duplicate()
	outline.append(_poly[0])
	draw_polyline(outline, InkFX.INK, 1.5, true)
