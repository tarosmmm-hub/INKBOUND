## Luz cálida de lámpara: "Luz cálida = seguro". Brillo aditivo dibujado con un gradiente.
class_name WarmLight
extends Sprite2D

@export var radius: float = 260.0
@export var color: Color = Color(0.95, 0.78, 0.45, 0.30)


func _ready() -> void:
	var g := Gradient.new()
	g.set_color(0, color)
	g.set_color(1, Color(color, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256
	texture = tex
	scale = Vector2.ONE * (radius * 2.0 / 256.0)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	z_as_relative = false
	z_index = 50
	# Parpadeo suave de vela, a cuadros.
	var tw := create_tween().set_loops()
	tw.tween_property(self, "modulate:a", 0.85, 0.25).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_SINE)
