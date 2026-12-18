## Puerta de sala. Abierta: hueco oscuro. Cerrada: la tinta la sella con un goteo y un
## sello de lacre rojo. Bloquea el paso con un cuerpo estático mientras está cerrada.
class_name Door
extends Node2D

signal entered(door: Door)

@export var side: RoomLayout.Side = RoomLayout.Side.TOP

var is_open: bool = true
var _seal: float = 0.0  # 0 = abierta, 1 = sellada
var _target: float = 0.0
var _blocker: StaticBody2D
var _trigger: Area2D
var _arch: Texture2D


func _ready() -> void:
	position = RoomLayout.door_center(side)
	rotation = 0.0
	_blocker = StaticBody2D.new()
	_blocker.collision_layer = 1
	_blocker.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(RoomLayout.DOOR_WIDTH, 30.0) if _horizontal() else Vector2(30.0, RoomLayout.DOOR_WIDTH)
	shape.shape = rect
	_blocker.add_child(shape)
	add_child(_blocker)
	_trigger = Area2D.new()
	_trigger.collision_layer = 0
	_trigger.collision_mask = 2
	var tshape := CollisionShape2D.new()
	var trect := RectangleShape2D.new()
	trect.size = Vector2(RoomLayout.DOOR_WIDTH * 0.7, 30.0) if _horizontal() else Vector2(30.0, RoomLayout.DOOR_WIDTH * 0.7)
	tshape.shape = trect
	tshape.position = _outward() * 28.0
	_trigger.add_child(tshape)
	_trigger.body_entered.connect(func(b: Node2D) -> void:
		if is_open and b.is_in_group(&"player"):
			entered.emit(self))
	add_child(_trigger)
	if side == RoomLayout.Side.TOP:
		_arch = preload("res://assets/environments/biblioteca/door_arch.svg")
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# En la Fase 1 no hay salas vecinas: tras la puerta abierta hay pared, pero el
	# disparador permite pasar a la "siguiente sala".
	set_open(true, true)


func _horizontal() -> bool:
	return side == RoomLayout.Side.TOP or side == RoomLayout.Side.BOTTOM


func _outward() -> Vector2:
	match side:
		RoomLayout.Side.TOP: return Vector2.UP
		RoomLayout.Side.BOTTOM: return Vector2.DOWN
		RoomLayout.Side.LEFT: return Vector2.LEFT
		_: return Vector2.RIGHT


func set_open(open: bool, instant: bool = false) -> void:
	is_open = open
	_target = 0.0 if open else 1.0
	if instant:
		_seal = _target
	# El bloqueo es inmediato al cerrar: nadie se escapa mientras la tinta baja.
	_blocker.position = Vector2.ZERO if not open else _outward() * 60.0
	queue_redraw()


func _process(delta: float) -> void:
	if not is_equal_approx(_seal, _target):
		_seal = move_toward(_seal, _target, delta * 4.0)
		queue_redraw()


func _draw() -> void:
	var w := RoomLayout.DOOR_WIDTH
	var out := _outward()
	var along := out.orthogonal()
	# Hueco de la puerta (umbral).
	var depth := 34.0
	var quad := PackedVector2Array([
		along * w * 0.5, along * w * 0.5 + out * depth, -along * w * 0.5 + out * depth, -along * w * 0.5,
	])
	if _arch != null:
		# El arco del documento, dibujado aquí para que la tinta lo cubra al sellarse.
		var size := _arch.get_size() * 0.55
		draw_texture_rect(_arch, Rect2(Vector2(-size.x * 0.5, -62.0 - size.y * 0.5), size), false)
	if side != RoomLayout.Side.TOP:
		draw_colored_polygon(quad, Color("0B0C14"))
		draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3]]), Color("D9B56A", 0.8), 3.0, true)
	if _seal <= 0.0:
		return
	# Tinta que baja y sella la puerta, cuantizada a cuadros (12 fps de dibujo).
	var s := floorf(_seal * 6.0) / 6.0
	var ink := InkFX.INK_PURE
	if side == RoomLayout.Side.TOP:
		var h := 120.0 * s
		draw_rect(Rect2(-w * 0.46, -118.0, w * 0.92, h), ink)
		for i in 4:
			var dx := -w * 0.36 + i * w * 0.24
			draw_circle(Vector2(dx, -118.0 + h), 7.0 + (i % 2) * 3.0, ink)
		if s >= 1.0:
			draw_circle(Vector2(0, -58), 13.0, InkFX.SEAL_RED)
			draw_circle(Vector2(0, -58), 13.0, Color("161521"), false, 2.0, true)
			draw_rect(Rect2(-4, -62, 8, 8), Color("F4EEDD", 0.6))
	else:
		var c := ink
		c.a = s
		draw_colored_polygon(quad, c)
		if s >= 1.0:
			draw_circle(out * depth * 0.5, 11.0, InkFX.SEAL_RED)
			draw_arc(Vector2(-8, -4) + out * depth * 0.5, 7.0, PI * 1.1, PI * 1.6, 6, InkFX.GLINT_COLD, 2.0, true)
