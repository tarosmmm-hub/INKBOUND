## Atril: "un objeto sobre un libro abierto" (documento, "Lo que tomamos de Isaac").
## Al tocarlo Nib recoge el objeto. Si era un activo, baratija o sello y ya tenía uno,
## el anterior queda en el atril (hay que salir y volver a entrar para recogerlo).
class_name ItemPedestal
extends Node2D

signal taken(item: ItemData)

const PICK_RADIUS: float = 56.0
const RARITY_COLORS: Array[Color] = [Color("EDE4CF"), Color("D9B56A"), Color("B5342B")]

var item: ItemData:
	set(v):
		item = v
		_update_icon()
var _armed: bool = true
var _t: float = 0.0
var _icon: Sprite2D
var _area: Area2D


func _ready() -> void:
	add_to_group(&"pedestals")
	_area = Area2D.new()
	_area.collision_layer = 128
	_area.collision_mask = 2
	_area.monitorable = false
	var cs := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = PICK_RADIUS
	cs.shape = sh
	cs.position = Vector2(0, -10)
	_area.add_child(cs)
	add_child(_area)
	_area.body_entered.connect(_on_body_entered)
	_area.body_exited.connect(func(_b: Node2D) -> void: _armed = true)
	_icon = Sprite2D.new()
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_icon)
	_update_icon()


func _update_icon() -> void:
	if _icon == null:
		return
	_icon.visible = item != null and item.icon != null
	if _icon.visible:
		_icon.texture = item.icon
		_icon.scale = Vector2.ONE * (92.0 / maxf(1.0, float(item.icon.get_width())))
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	var n := body as Nib
	if n == null or item == null or not _armed or n.state == Nib.State.DEAD:
		return
	try_pick(n)


## Entrega el objeto a Nib. Devuelve true si lo recogió.
func try_pick(n: Nib) -> bool:
	if item == null:
		return false
	var got := item
	var displaced := n.pick_up(got)
	item = displaced
	_armed = displaced == null
	taken.emit(got)
	return true


func _process(delta: float) -> void:
	_t += delta
	if _icon.visible:
		# Flota a cuadros (12 fps), como el resto de la animación del documento.
		var f := floorf(_t * 12.0) / 12.0
		_icon.position = Vector2(0, -150 + sin(f * 3.0) * 7.0)
	queue_redraw()


func _draw() -> void:
	# Sombra y pie del atril (madera índigo del documento).
	draw_set_transform(Vector2(0, 0), 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 58.0, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
	var wood := Color("3B2E2A")
	var edge := Color("161521")
	draw_colored_polygon(PackedVector2Array([Vector2(-34, 0), Vector2(34, 0), Vector2(18, -18), Vector2(-18, -18)]), wood)
	draw_rect(Rect2(-9, -78, 18, 62), wood)
	draw_rect(Rect2(-9, -78, 18, 62), edge, false, 2.0)
	# Libro abierto inclinado.
	var left := PackedVector2Array([Vector2(-62, -84), Vector2(0, -76), Vector2(0, -102), Vector2(-58, -112)])
	var right := PackedVector2Array([Vector2(62, -84), Vector2(0, -76), Vector2(0, -102), Vector2(58, -112)])
	draw_colored_polygon(PackedVector2Array([Vector2(-66, -80), Vector2(66, -80), Vector2(62, -88), Vector2(-62, -88)]), Color("7E1F1A"))
	draw_colored_polygon(left, InkFX.PAPER)
	draw_colored_polygon(right, InkFX.PAPER_FOLD)
	draw_polyline(PackedVector2Array([left[0], left[1], left[2], left[3], left[0]]), edge, 2.0, true)
	draw_polyline(PackedVector2Array([right[0], right[1], right[2], right[3], right[0]]), edge, 2.0, true)
	for i in 3:
		var y := -92.0 - i * 6.0
		draw_line(Vector2(-48, y + 3), Vector2(-10, y + 6), Color(0.09, 0.08, 0.13, 0.35), 1.5)
		draw_line(Vector2(10, y + 6), Vector2(48, y + 3), Color(0.09, 0.08, 0.13, 0.35), 1.5)
	if item != null:
		# Halo del color de la rareza bajo el objeto.
		var c := RARITY_COLORS[clampi(item.rarity, 0, 2)]
		var pulse := 0.25 + 0.1 * sin(_t * 4.0)
		draw_circle(Vector2(0, -150), 60.0, Color(c, pulse * 0.6))
		draw_arc(Vector2(0, -150), 58.0, 0.0, TAU, 32, Color(c, 0.8), 3.0, true)
