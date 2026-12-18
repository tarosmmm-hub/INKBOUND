## HUD de papel (documento: "Vida en máscaras de zorro que se manchan al perderlas y la
## tinta de Nib como un trazo de pincel dorado").
class_name HUD
extends CanvasLayer

const MASK_TEX: Texture2D = preload("res://assets/characters/nib/down/head.svg")
const MASK_SIZE: float = 64.0

var _health: int = 6
var _max_health: int = 6
var _dash_ratio: float = 1.0
var _shake: float = 0.0
var _canvas: Control
var _status: Label
var _status_time: float = 0.0
var _font_title: FontVariation
var _font_body: FontVariation


func _ready() -> void:
	layer = 10
	_font_title = FontVariation.new()
	_font_title.base_font = preload("res://assets/fonts/Fraunces-Variable.woff2")
	_font_title.variation_opentype = {"wght": 700}
	_font_body = FontVariation.new()
	_font_body.base_font = preload("res://assets/fonts/DMSans-Variable.woff2")
	_font_body.variation_opentype = {"wght": 500}
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_hud)
	add_child(_canvas)
	_status = Label.new()
	_status.add_theme_font_override("font", _font_title)
	_status.add_theme_font_size_override("font_size", 44)
	_status.add_theme_color_override("font_color", Color("EDE4CF"))
	_status.add_theme_color_override("font_outline_color", Color("0B0A10"))
	_status.add_theme_constant_override("outline_size", 10)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_status.position = Vector2(-400, 180)
	_status.size = Vector2(800, 60)
	_status.modulate.a = 0.0
	add_child(_status)
	Events.player_health_changed.connect(_on_health)
	Events.player_damaged.connect(func(_c: int, _m: int) -> void: _shake = 1.0)
	Events.dash_cooldown_changed.connect(func(r: float) -> void:
		_dash_ratio = r
		_canvas.queue_redraw())
	Events.room_locked.connect(func(_r: Node) -> void: show_status("¡La tinta sella las puertas!"))
	Events.room_cleared.connect(func(_r: Node) -> void: show_status("Sala limpia"))


func _on_health(current: int, maximum: int) -> void:
	_health = current
	_max_health = maximum
	_canvas.queue_redraw()


func show_status(text: String) -> void:
	_status.text = text
	_status_time = 1.8


func _process(delta: float) -> void:
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 3.0)
		_canvas.queue_redraw()
	if _status_time > 0.0:
		_status_time -= delta
		_status.modulate.a = clampf(_status_time / 0.4, 0.0, 1.0) if _status_time < 0.4 else minf(1.0, _status.modulate.a + delta * 6.0)


func _draw_hud() -> void:
	var origin := Vector2(46, 30)
	var masks := int(ceil(_max_health / 2.0))
	# El recorte de la máscara dentro del dibujo de la cabeza (unidades de textura).
	var region := Rect2(150, 20, 330, 200)
	for i in masks:
		var jitter := Vector2(sin(Time.get_ticks_msec() * 0.07 + i) * 4.0, 0) * _shake
		var pos := origin + Vector2(i * (MASK_SIZE + 10.0), 0) + jitter
		var dst := Rect2(pos, Vector2(MASK_SIZE, MASK_SIZE * region.size.y / region.size.x))
		var halves := clampi(_health - i * 2, 0, 2)
		# Máscara perdida: silueta manchada de tinta.
		_canvas.draw_texture_rect_region(MASK_TEX, dst, region, Color(0.11, 0.11, 0.17, 0.9))
		if halves == 2:
			_canvas.draw_texture_rect_region(MASK_TEX, dst, region)
		elif halves == 1:
			var half_region := Rect2(region.position, Vector2(region.size.x * 0.5, region.size.y))
			var half_dst := Rect2(dst.position, Vector2(dst.size.x * 0.5, dst.size.y))
			_canvas.draw_texture_rect_region(MASK_TEX, half_dst, half_region)
		if halves < 2:
			# Mancha de tinta sobre la máscara perdida.
			var c := dst.get_center() + Vector2(dst.size.x * 0.12, dst.size.y * 0.1)
			_canvas.draw_circle(c, 9.0, InkFX.INK_PURE)
			_canvas.draw_circle(c + Vector2(8, 10), 3.5, InkFX.INK_PURE)
	# Trazo de pincel dorado: el dash.
	var bar_pos := origin + Vector2(2, MASK_SIZE * 0.68 + 14.0)
	var full_w := 190.0
	_draw_brush(bar_pos, full_w, Color("1B1D2B"))
	_draw_brush(bar_pos, full_w * _dash_ratio, InkFX.GLINT_GOLD if _dash_ratio >= 1.0 else Color("8E7A4A"))
	# Minimapa de papel (una sola sala por ahora).
	var mm := Rect2(Vector2(1920 - 46 - 110, 26), Vector2(110, 72))
	_canvas.draw_rect(mm, Color("EDE4CF"))
	_canvas.draw_rect(mm, Color("161521"), false, 3.0)
	_canvas.draw_rect(Rect2(mm.get_center() - Vector2(14, 10), Vector2(28, 20)), InkFX.SEAL_RED)
	_canvas.draw_rect(Rect2(mm.get_center() - Vector2(14, 10), Vector2(28, 20)), Color("161521"), false, 2.0)


func _draw_brush(at: Vector2, width: float, color: Color) -> void:
	if width <= 2.0:
		return
	var pts := PackedVector2Array()
	var steps := 12
	for i in steps + 1:
		var t := float(i) / steps
		pts.append(at + Vector2(t * width, sin(t * PI * 1.3) * -2.0))
	for i in steps + 1:
		var t := 1.0 - float(i) / steps
		var thick := lerpf(9.0, 3.0, t) * (1.0 + 0.15 * sin(t * 17.0))
		pts.append(at + Vector2(t * width, thick + sin(t * PI * 1.3) * -2.0))
	_canvas.draw_colored_polygon(pts, color)
