## Anillo que se expande y se desvanece (radio de efecto de los activos).
class_name RingPulse
extends Node2D

var radius: float = 300.0
var color: Color = Color.WHITE
var _t: float = 0.0
const DURATION: float = 0.45


static func spawn(context: Node, at: Vector2, p_radius: float, p_color: Color) -> RingPulse:
	var r := RingPulse.new()
	r.radius = p_radius
	r.color = p_color
	r.global_position = at
	r.z_index = 18
	var layer := context.get_tree().get_first_node_in_group(&"fx_layer") if context != null else null
	(layer if layer != null else context).add_child(r)
	return r


func _process(delta: float) -> void:
	_t += delta
	if _t >= DURATION:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k := _t / DURATION
	var c := color
	c.a *= 1.0 - k
	draw_arc(Vector2.ZERO, radius * (0.3 + 0.7 * sqrt(k)), 0.0, TAU, 64, c, 10.0 * (1.0 - k) + 2.0, true)
