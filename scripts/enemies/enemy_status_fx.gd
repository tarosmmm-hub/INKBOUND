## Dibujo de los estados alterados de un enemigo: llamas de vela (arde), sello rojo
## (marcado) e hilo rojo enrollado (atrapado). Se crea al aplicar el primer estado.
class_name EnemyStatusFX
extends Node2D

var enemy: Enemy
var _t: float = 0.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	if enemy == null or enemy.is_dead:
		return
	if enemy.is_burning():
		var f := int(_t * 12.0) % 3
		for i in 3:
			var x := (float(i) - 1.0) * 22.0
			var h := 26.0 + float((i + f) % 3) * 8.0
			var base := Vector2(x, -18)
			draw_colored_polygon(PackedVector2Array([base + Vector2(-8, 0), base + Vector2(0, -h), base + Vector2(8, 0)]), Color(0.95, 0.72, 0.32, 0.85))
			draw_colored_polygon(PackedVector2Array([base + Vector2(-4, 0), base + Vector2(0, -h * 0.55), base + Vector2(4, 0)]), Color(1.0, 0.93, 0.7, 0.9))
	if enemy.is_marked():
		var c := Vector2(0, -118)
		draw_circle(c, 15.0, InkFX.SEAL_RED)
		draw_arc(c, 15.0, 0.0, TAU, 20, Color("7E1F1A"), 2.5, true)
		draw_line(c + Vector2(-6, 0), c + Vector2(6, 0), InkFX.PAPER, 2.5, true)
		draw_line(c + Vector2(0, -7), c + Vector2(0, 7), InkFX.PAPER, 2.5, true)
	if enemy.is_stunned():
		for i in 3:
			var y := -30.0 - i * 18.0
			draw_arc(Vector2(0, y), 44.0 - i * 6.0, PI * 0.1 + _t, PI * 1.3 + _t, 10, InkFX.SEAL_RED, 3.0, true)
