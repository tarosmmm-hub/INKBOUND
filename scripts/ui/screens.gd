## Pantallas superpuestas: pausa y derrota (con estadísticas de la expedición).
class_name Screens
extends CanvasLayer

signal restart_requested

var _pause: Control
var _defeat: Control
var _defeat_stats: Label
var _title_font: FontVariation
var _body_font: FontVariation


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_title_font = FontVariation.new()
	_title_font.base_font = preload("res://assets/fonts/Fraunces-Variable.woff2")
	_title_font.variation_opentype = {"wght": 800}
	_body_font = FontVariation.new()
	_body_font.base_font = preload("res://assets/fonts/DMSans-Variable.woff2")
	_body_font.variation_opentype = {"wght": 500}
	_pause = _make_panel("Pausa", "Esc — continuar   ·   R — empezar de nuevo")
	_defeat = _make_panel("La tinta te devoró", "")
	_defeat_stats = _defeat.get_node("Box/Body") as Label
	Events.player_died.connect(_on_player_died)


func _make_panel(title: String, body: String) -> Control:
	var root := ColorRect.new()
	root.color = Color(0.043, 0.047, 0.078, 0.78)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.visible = false
	add_child(root)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.position = Vector2(-500, -170)
	box.size = Vector2(1000, 340)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 26)
	root.add_child(box)
	var t := Label.new()
	t.name = "Title"
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_override("font", _title_font)
	t.add_theme_font_size_override("font_size", 96)
	t.add_theme_color_override("font_color", Color("EDE4CF"))
	box.add_child(t)
	var b := Label.new()
	b.name = "Body"
	b.text = body
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_font_override("font", _body_font)
	b.add_theme_font_size_override("font_size", 30)
	b.add_theme_color_override("font_color", Color("C7BCA3"))
	box.add_child(b)
	return root


func toggle_pause() -> void:
	if _defeat.visible:
		return
	var tree := get_tree()
	tree.paused = not tree.paused
	_pause.visible = tree.paused


func _on_player_died() -> void:
	await get_tree().create_timer(1.3, true, false, true).timeout
	_defeat_stats.text = "Tiempo  %s     ·     Enemigos derrotados  %d     ·     Salas limpias  %d\nDaño causado  %d\n\nR — volver a empezar" % [
		RunManager.format_time(), RunManager.enemies_killed, RunManager.rooms_cleared, int(RunManager.damage_dealt)]
	_defeat.visible = true
	_defeat.modulate.a = 0.0
	create_tween().tween_property(_defeat, "modulate:a", 1.0, 0.4)


func is_defeat_visible() -> bool:
	return _defeat.visible


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("restart") and (_defeat.visible or _pause.visible):
		get_tree().paused = false
		restart_requested.emit()
		get_viewport().set_input_as_handled()
