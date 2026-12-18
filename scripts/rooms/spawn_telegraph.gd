## Charco que burbujea antes de que brote un enemigo: avisa dónde va a aparecer.
class_name SpawnTelegraph
extends Node2D

var duration: float = 0.85
var _t: float = 0.0
var _closing: float = -1.0


## El enemigo ya brota: el charco se encoge y desaparece a cuadros.
func finish() -> void:
	_closing = 0.0


func _process(delta: float) -> void:
	_t += delta
	if _closing >= 0.0:
		_closing += delta
		scale = Vector2.ONE * (1.0 - floorf(clampf(_closing / 0.5, 0.0, 1.0) * 6.0) / 6.0)
		if _closing >= 0.5:
			queue_free()
	queue_redraw()


func _draw() -> void:
	var k := clampf(_t / duration, 0.0, 1.0)
	var step := floorf(k * 8.0) / 8.0
	var r := 18.0 + 40.0 * step
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * float(i) / 16.0
		var w := 1.0 + 0.12 * sin(a * 4.0 + _t * 9.0)
		pts.append(Vector2(cos(a), sin(a) * 0.45) * r * w)
	draw_colored_polygon(pts, InkFX.INK_PURE)
	draw_arc(Vector2(-r * 0.2, -r * 0.08), r * 0.5, PI * 1.05, PI * 1.6, 8, InkFX.GLINT_COLD, 2.0, true)
	# Burbujas.
	for i in 3:
		var phase := fmod(_t * 2.5 + i * 0.33, 1.0)
		var bx := (i - 1) * r * 0.45
		draw_circle(Vector2(bx, -phase * 14.0), 3.0 + phase * 3.0, Color(InkFX.INK_PURE, 1.0 - phase))
	# Ojos de luz al final: va a atacar.
	if k > 0.6:
		draw_circle(Vector2(-7, -6), 2.5, Color("E6EBF7"))
		draw_circle(Vector2(7, -6), 2.5, Color("E6EBF7"))
