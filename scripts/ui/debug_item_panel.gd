## Selector de objetos de depuración de la sala sandbox (Fase 2).
## F1 lo muestra u oculta. Clic en un ícono = dárselo a Nib; botones para generar ranas,
## soltar todo, recargar el activo, poner un atril y volver invulnerable a Nib.
class_name DebugItemPanel
extends CanvasLayer

const COLUMNS: int = 6

var main: Main
var _panel: PanelContainer
var _info: Label
var _god_button: Button
var _god: bool = false


func setup(p_main: Main) -> void:
	main = p_main
	layer = 15
	_build()
	_refresh()
	main.nib.inventory.changed.connect(_refresh)


func _build() -> void:
	var body_font := FontVariation.new()
	body_font.base_font = preload("res://assets/fonts/DMSans-Variable.woff2")
	body_font.variation_opentype = {"wght": 600}
	var title_font := FontVariation.new()
	title_font.base_font = preload("res://assets/fonts/Fraunces-Variable.woff2")
	title_font.variation_opentype = {"wght": 700}
	_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.93, 0.89, 0.81, 0.96)
	style.border_color = Color("161521")
	style.set_border_width_all(4)
	style.set_content_margin_all(16)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.position = Vector2(1920 - 600 - 24, 130)
	_panel.custom_minimum_size = Vector2(600, 0)
	add_child(_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	_panel.add_child(box)
	var title := Label.new()
	title.text = "Sala sandbox · objetos (F1)"
	title.add_theme_font_override("font", title_font)
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("161521"))
	box.add_child(title)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	for it in ItemCatalog.items():
		var b := Button.new()
		b.icon = it.icon
		b.expand_icon = true
		b.custom_minimum_size = Vector2(88, 88)
		b.tooltip_text = "%s (%s)\n“%s”\n%s" % [it.display_name, ItemData.KIND_NAMES[it.kind], it.quote, it.description]
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_give.bind(it))
		b.set_meta(&"item_id", it.id)
		grid.add_child(b)
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	box.add_child(row)
	_button(row, "Ranas ×3 (F2)", func() -> void: spawn_frogs(3))
	_button(row, "Soltar todo", func() -> void: main.nib.inventory.clear_all())
	_button(row, "Recargar activo", func() -> void: main.nib.inventory.add_charges(99))
	_button(row, "Atril al azar", func() -> void: main.spawn_reward())
	_god_button = _button(row, "Invulnerable: no", _toggle_god)
	_info = Label.new()
	_info.add_theme_font_override("font", body_font)
	_info.add_theme_font_size_override("font_size", 19)
	_info.add_theme_color_override("font_color", Color("161521"))
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.custom_minimum_size = Vector2(560, 0)
	box.add_child(_info)
	for c in [title, _info]:
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE


func _button(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _give(it: ItemData) -> void:
	var inv := main.nib.inventory
	if inv.has_item(it.id):
		inv.remove_item(it)
	else:
		main.nib.pick_up(it)


func spawn_frogs(count: int) -> void:
	main.room.enemy_count = count
	main.room.start(main.nib.global_position, RunManager.rng)


func _toggle_god() -> void:
	_god = not _god
	if _god:
		main.nib.health.push_invulnerable()
	else:
		main.nib.health.pop_invulnerable()
	_god_button.text = "Invulnerable: %s" % ("sí" if _god else "no")


func _refresh() -> void:
	if _info == null:
		return
	var inv := main.nib.inventory
	var s := main.nib.stats
	var lines := PackedStringArray()
	lines.append("Daño %.2f · Cadencia %.2f/s · Alcance %.1f · Vel. kunai %.2f · Velocidad %.2f · Suerte %d · Máscaras %d" % [
		s.damage, s.fire_rate, s.range_tiles, s.shot_speed, s.move_speed, s.luck, s.masks])
	for fam in ItemCatalog.FAMILIES:
		lines.append("%s: %d/3" % [fam.capitalize(), inv.family_count(fam)])
	var tr := PackedStringArray()
	for t in inv.transformations:
		tr.append(t.display_name)
	for sy in inv.synergies:
		tr.append(sy.display_name)
	if not tr.is_empty():
		lines.append("Activo: " + ", ".join(tr))
	lines.append("E = usar activo · Q = usar sello · clic de nuevo = quitar objeto")
	_info.text = "\n".join(lines)
	for b in _panel.find_children("*", "Button", true, false):
		if b.has_meta(&"item_id"):
			(b as Button).modulate = Color(1, 1, 1, 1) if inv.has_item(b.get_meta(&"item_id") as StringName) else Color(1, 1, 1, 0.45)


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.physical_keycode == KEY_F1:
		_panel.visible = not _panel.visible
	elif k.physical_keycode == KEY_F2:
		spawn_frogs(3)
