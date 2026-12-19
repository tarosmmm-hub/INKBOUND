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
# Fase 2: ranuras de objetos y anuncio al recoger.
var _active: ItemData
var _charges: int = 0
var _max_charges: int = 0
var _trinket: ItemData
var _seal: ItemData
var _use_flash: float = 0.0
var _banner_title: Label
var _banner_quote: Label
var _banner_time: float = 0.0
# Piso actual: tira de salas (visitadas, actual, por venir; el tesoro se ve desde el principio).
var _floor: int = 0
var _plan: Array = []
var _room_index: int = -1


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
	_banner_title = _make_label(_font_title, 64, Color("EDE4CF"), 250.0)
	_banner_quote = _make_label(_font_body, 30, Color("D9B56A"), 330.0)
	Events.item_picked.connect(func(it: Resource) -> void:
		var item := it as ItemData
		show_banner(item.display_name, "“%s”" % item.quote, Color("EDE4CF")))
	Events.transformation_gained.connect(func(t: Resource) -> void:
		var tr := t as TransformationData
		show_banner(tr.display_name, "“%s”" % tr.quote, Color("D9B56A")))
	Events.synergy_found.connect(func(sy: Resource) -> void:
		show_banner((sy as SynergyData).display_name, "Sinergia", Color("E8A39C")))
	Events.player_blocked_hit.connect(func(src: String) -> void: show_status("¡%s!" % src))
	Events.active_item_changed.connect(func(it: Resource, c: int, m: int) -> void:
		_active = it as ItemData
		_charges = c
		_max_charges = m
		_canvas.queue_redraw())
	Events.trinket_changed.connect(func(it: Resource) -> void:
		_trinket = it as ItemData
		_canvas.queue_redraw())
	Events.seal_changed.connect(func(it: Resource) -> void:
		_seal = it as ItemData
		_canvas.queue_redraw())
	Events.active_item_used.connect(func(_it: Resource) -> void: _use_flash = 1.0)
	Events.room_locked.connect(func(_r: Node) -> void: show_status("¡La tinta sella las puertas!"))
	Events.room_cleared.connect(func(_r: Node) -> void: show_status("Sala limpia"))
	Events.treasure_room_entered.connect(func(_r: Node) -> void: show_status("Sala del tesoro"))
	Events.floor_progress.connect(_on_floor_progress)


func _on_floor_progress(floor_number: int, plan: Array, index: int) -> void:
	if floor_number != _floor:
		show_banner("Piso %d" % floor_number, "El Reino se pliega un poco más", Color("D9B56A"))
	_floor = floor_number
	_plan = plan
	_room_index = index
	_canvas.queue_redraw()


func _make_label(font: Font, size: int, color: Color, y: float) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color("0B0A10"))
	l.add_theme_constant_override("outline_size", 12)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_CENTER_TOP)
	l.position = Vector2(-700, y)
	l.size = Vector2(1400, 80)
	l.modulate.a = 0.0
	add_child(l)
	return l


## Nombre y frase corta del objeto al recogerlo (el efecto no se explica: se descubre).
func show_banner(title: String, quote: String, color: Color) -> void:
	_banner_title.text = title
	_banner_title.add_theme_color_override("font_color", color)
	_banner_quote.text = quote
	_banner_time = 2.6


func banner_text() -> String:
	return _banner_title.text if _banner_time > 0.0 else ""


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
	if _banner_time > 0.0:
		_banner_time -= delta
		var a := clampf(_banner_time / 0.5, 0.0, 1.0) if _banner_time < 0.5 else minf(1.0, _banner_title.modulate.a + delta * 5.0)
		_banner_title.modulate.a = a
		_banner_quote.modulate.a = a
	if _use_flash > 0.0:
		_use_flash = maxf(0.0, _use_flash - delta * 3.0)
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
	_draw_item_slots(origin + Vector2(0, 92))
	_draw_floor_strip()


## Minimapa del piso: una casilla por sala, en orden. Visitadas en tinta, la actual en lacre,
## la del tesoro con un libro dorado.
func _draw_floor_strip() -> void:
	if _plan.is_empty():
		return
	var cell := Vector2(28, 22)
	var gap := 10.0
	var w := _plan.size() * cell.x + (_plan.size() - 1) * gap
	var paper := Rect2(Vector2(1920 - 46 - w - 24, 26), Vector2(w + 24, 66))
	_canvas.draw_rect(paper, Color("EDE4CF"))
	_canvas.draw_rect(paper, Color("161521"), false, 3.0)
	_canvas.draw_string(_font_title, paper.position + Vector2(12, 24), "Piso %d" % _floor,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("161521"))
	for i in _plan.size():
		var at := paper.position + Vector2(12 + i * (cell.x + gap), 34)
		var r := Rect2(at, cell)
		if i > 0:
			_canvas.draw_line(at + Vector2(-gap, cell.y * 0.5), at + Vector2(0, cell.y * 0.5), Color("161521"), 2.0)
		var treasure: bool = _plan[i] == RunManager.ROOM_TREASURE
		var fill := Color("EDE4CF")
		if i < _room_index:
			fill = Color("6E6A78")
		if i == _room_index:
			fill = InkFX.SEAL_RED
		_canvas.draw_rect(r, fill)
		if treasure:
			# Libro abierto dorado.
			var c := r.get_center()
			_canvas.draw_rect(Rect2(c - Vector2(9, 6), Vector2(8, 12)), InkFX.GLINT_GOLD)
			_canvas.draw_rect(Rect2(c + Vector2(1, -6), Vector2(8, 12)), InkFX.GLINT_GOLD)
			_canvas.draw_line(c + Vector2(0, -6), c + Vector2(0, 6), Color("161521"), 1.5)
		_canvas.draw_rect(r, Color("161521"), false, 2.0)


## Para pruebas: lo que muestra la tira del piso.
func floor_strip_state() -> Dictionary:
	return {"floor": _floor, "plan": _plan.duplicate(), "index": _room_index}


## Ranura del activo (con cargas), baratija y sello de lacre.
func _draw_item_slots(at: Vector2) -> void:
	if _active != null:
		var box := Rect2(at, Vector2(86, 86))
		_slot_bg(box, _use_flash)
		_canvas.draw_texture_rect(_active.icon, box.grow(-8), false)
		# Cargas: segmentos verticales; dorados cuando está lleno.
		var full := _charges >= _max_charges and _max_charges > 0
		var bar := Rect2(box.end.x + 6, box.position.y, 14, box.size.y)
		_canvas.draw_rect(bar, Color("1B1D2B"))
		var segs := maxi(1, _max_charges)
		var seg_h := (bar.size.y - 4.0) / segs
		for i in segs:
			var r := Rect2(bar.position.x + 2, bar.end.y - 2 - (i + 1) * seg_h + 1.5, bar.size.x - 4, seg_h - 3)
			if i < _charges:
				_canvas.draw_rect(r, InkFX.GLINT_GOLD if full else Color("8E7A4A"))
		_canvas.draw_rect(bar, Color("0B0A10"), false, 2.0)
		_key_hint(box, "E")
		at.x += 120
	for it: ItemData in [_trinket, _seal]:
		if it == null:
			continue
		var box := Rect2(at + Vector2(0, 22), Vector2(62, 62))
		_slot_bg(box, 0.0)
		_canvas.draw_texture_rect(it.icon, box.grow(-6), false)
		if it == _seal:
			_key_hint(box, "Q")
		at.x += 74


func _key_hint(box: Rect2, key: String) -> void:
	var c := box.position + Vector2(box.size.x - 4, box.size.y - 4)
	_canvas.draw_circle(c, 13.0, Color("161521"))
	_canvas.draw_string(_font_body, c + Vector2(-6, 7), key, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("EDE4CF"))


func _slot_bg(box: Rect2, flash: float) -> void:
	_canvas.draw_rect(box, Color("EDE4CF").lerp(Color.WHITE, flash))
	_canvas.draw_rect(box, Color("161521"), false, 3.0)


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
