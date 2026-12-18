## Nib convertido en charco durante el dash (documento: "Dash: se vuelve charco").
## Tinta aliada: brillo dorado, nunca tiene ojos.
class_name NibPuddle
extends Node2D


func _draw() -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * float(i) / 20.0
		var r := 1.0 + 0.08 * sin(a * 3.0)
		pts.append(Vector2(cos(a) * 46.0 * r, sin(a) * 13.0 * r))
	draw_colored_polygon(pts, InkFX.INK_PURE)
	draw_arc(Vector2(-8, -3), 22.0, PI * 1.1, PI * 1.75, 10, InkFX.GLINT_GOLD, 2.0, true)
	draw_circle(Vector2(-22, -4), 2.0, Color.WHITE)
	# La cinta roja asoma del charco: así el jugador sabe que sigue siendo Nib.
	draw_line(Vector2(18, -2), Vector2(30, -9), InkFX.SEAL_RED, 4.0, true)
