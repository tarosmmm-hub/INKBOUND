## Rig de Nib por piezas (documento: "Nib está armado por piezas para animarlo con huesos").
## Cada pieza es un dibujo vectorial del documento, recortado por tools/art/build_nib_rig.py.
## Las animaciones se reproducen "a cuadros" (8/12/14/18 fps según el documento) para que
## conserven la sensación de dibujo animado, no un movimiento interpolado.
class_name NibVisual
extends Node2D

enum Facing { DOWN, UP, SIDE }

## Escala del dibujo (unidades del documento) al juego. Nib mide ~150 px.
const RIG_SCALE: float = 0.36
const PARTS_DIR: String = "res://assets/characters/nib/"
## Pivote común del documento: los pies de Nib.
const FEET: Vector2 = Vector2(200, 436)
const VIEW_ORIGIN: Vector2 = Vector2(-30, -10)
## Pivotes de cada pieza en coordenadas del documento.
const PIVOTS: Dictionary[String, Vector2] = {
	"shadow": Vector2(200, 440), "leg_back": Vector2(184, 366), "leg_front": Vector2(216, 366),
	"cape": Vector2(200, 196), "head": Vector2(200, 188), "ribbon": Vector2(214, 200),
	"arm": Vector2(200, 214),
}
const ORDER: Dictionary[Facing, Array] = {
	Facing.DOWN: ["ribbon", "leg_back", "leg_front", "cape", "head", "arm"],
	Facing.UP: ["leg_back", "leg_front", "cape", "arm", "ribbon", "head"],
	Facing.SIDE: ["ribbon", "leg_back", "leg_front", "cape", "head", "arm"],
}
const FACING_DIR: Dictionary[Facing, String] = {Facing.DOWN: "down", Facing.UP: "up", Facing.SIDE: "side"}

enum Anim { IDLE, WALK, DASH, HURT, DEATH }
enum Throw { NONE, CARGA, SUELTA, REMATE }

var upper_facing: Facing = Facing.DOWN
var lower_facing: Facing = Facing.DOWN
var upper_flip: bool = false
var lower_flip: bool = false
var anim: Anim = Anim.IDLE
var throw_frame: Throw = Throw.NONE
## Velocidad de Nib normalizada (0..1) para la cinta y el balanceo.
var move_amount: float = 0.0
var move_velocity: Vector2 = Vector2.ZERO

var _tex: Dictionary[String, Texture2D] = {}
var _rig: Node2D
var _shadow: Sprite2D
var _pivots: Dictionary[String, Node2D] = {}
var _sprites: Dictionary[String, Sprite2D] = {}
var _time: float = 0.0
var _anim_time: float = 0.0
var _flash: float = 0.0
var _blink: bool = false
var _head_lag_y: float = 0.0
var _puddle: Node2D
var _material: ShaderMaterial
## Última transformación (tiñe la capa) y todas las conseguidas (cada una suma su detalle).
var look: StringName = &""
var looks: Array[StringName] = []
## Origamista: el dash es un vuelo (el rig se eleva en lugar de volverse charco).
var flying: bool = false
var _look_layer: Node2D
var _held: Sprite2D
var _held_time: float = 0.0


func _ready() -> void:
	for f: Facing in FACING_DIR:
		var d := FACING_DIR[f]
		for part in ["shadow", "ribbon", "leg_back", "leg_front", "cape", "head", "arm_carga", "arm_suelta", "arm_remate"]:
			var path := "%s%s/%s.svg" % [PARTS_DIR, d, part]
			if ResourceLoader.exists(path):
				_tex["%s/%s" % [d, part]] = load(path) as Texture2D
	_material = ShaderMaterial.new()
	_material.shader = preload("res://shaders/paper_flash.gdshader")
	_shadow = _make_sprite("shadow")
	add_child(_shadow)
	_shadow.scale = Vector2.ONE * RIG_SCALE
	_shadow.position = (PIVOTS["shadow"] - FEET) * RIG_SCALE
	_puddle = NibPuddle.new()
	_puddle.visible = false
	add_child(_puddle)
	_rig = Node2D.new()
	_rig.name = "Rig"
	_rig.scale = Vector2.ONE * RIG_SCALE
	_rig.material = _material
	add_child(_rig)
	for part in ["ribbon", "leg_back", "leg_front", "cape", "head", "arm"]:
		var pivot := Node2D.new()
		pivot.name = part
		pivot.position = PIVOTS[part] - FEET
		var spr := _make_sprite(part)
		spr.use_parent_material = true
		pivot.add_child(spr)
		_rig.add_child(pivot)
		_pivots[part] = pivot
		_sprites[part] = spr
	_look_layer = Node2D.new()
	_look_layer.name = "Look"
	_look_layer.draw.connect(_draw_look)
	add_child(_look_layer)
	move_child(_look_layer, _rig.get_index())
	_held = Sprite2D.new()
	_held.name = "Held"
	_held.visible = false
	_held.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_held)
	_apply_textures()


## Cambia el aspecto por una transformación (documento, página "Sinergias").
func set_look(new_look: StringName) -> void:
	look = new_look
	if new_look == &"":
		looks.clear()
	elif not looks.has(new_look):
		looks.append(new_look)
	var cape := _sprites.get("cape") as Sprite2D
	if cape != null:
		match look:
			&"copista": cape.self_modulate = Color(0.78, 0.78, 0.86)
			&"encuadernado": cape.self_modulate = Color(1.0, 0.8, 0.78)
			&"origamista": cape.self_modulate = Color(1.0, 0.97, 0.9)
			_: cape.self_modulate = Color.WHITE
	_look_layer.queue_redraw()


## "Nib levanta el objeto sobre la cabeza" al recogerlo.
func hold_up(tex: Texture2D) -> void:
	if tex == null:
		return
	_held.texture = tex
	_held.scale = Vector2.ONE * (84.0 / maxf(1.0, float(tex.get_width())))
	_held.visible = true
	_held_time = 1.2


func is_holding_up() -> bool:
	return _held_time > 0.0


func _draw_look() -> void:
	for l in looks:
		_draw_look_part(l)


func _draw_look_part(part: StringName) -> void:
	var lift := _rig.position.y
	var flip := -1.0 if upper_flip else 1.0
	match part:
		&"copista":
			# Pluma clavada en la máscara y capa manchada.
			var base := Vector2(16 * flip, -150 + lift)
			var tip := base + Vector2(30 * flip, -52)
			_look_layer.draw_line(base, tip, Color("EDE4CF"), 7.0, true)
			_look_layer.draw_line(base, tip, Color("161521"), 2.0, true)
			_look_layer.draw_circle(base, 5.0, InkFX.INK_PURE)
			_look_layer.draw_circle(Vector2(-12 * flip, -58 + lift), 9.0, InkFX.INK_PURE)
			_look_layer.draw_circle(Vector2(-2 * flip, -48 + lift), 4.0, InkFX.INK_PURE)
		&"encuadernado":
			# Capa cosida con hilo rojo.
			var pts := PackedVector2Array()
			for i in 7:
				var t := float(i) / 6.0
				pts.append(Vector2(lerpf(-26, 24, t) * flip, lerpf(-84, -40, t) + lift))
			_look_layer.draw_polyline(pts, InkFX.SEAL_RED, 3.0, true)
			for p in pts:
				_look_layer.draw_line(p + Vector2(-5, -5), p + Vector2(5, 5), InkFX.SEAL_RED, 2.5, true)
		&"origamista":
			# Alas de grulla plegadas a la espalda (aletean al volar).
			var flap := sin(_time * (22.0 if flying else 4.0)) * (14.0 if flying else 4.0)
			for side: float in [-1.0, 1.0]:
				var root := Vector2(14 * side, -88 + lift)
				var wing := PackedVector2Array([root, root + Vector2(70 * side, -44 + flap), root + Vector2(46 * side, 18)])
				_look_layer.draw_colored_polygon(wing, Color("EDE4CF"))
				_look_layer.draw_polyline(PackedVector2Array([wing[0], wing[1], wing[2], wing[0]]), Color("161521"), 2.5, true)
				_look_layer.draw_line(root, root + Vector2(52 * side, -14 + flap * 0.5), Color("C7BCA3"), 2.0, true)


func _make_sprite(part: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.offset = -(PIVOTS[part] - VIEW_ORIGIN)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return s


func _apply_textures() -> void:
	var up := FACING_DIR[upper_facing]
	var lo := FACING_DIR[lower_facing]
	_shadow.texture = _tex.get("%s/shadow" % lo)
	for part in ["leg_back", "leg_front"]:
		_sprites[part].texture = _tex.get("%s/%s" % [lo, part])
	for part in ["cape", "head", "ribbon"]:
		_sprites[part].texture = _tex.get("%s/%s" % [up, part])
	var arm_key := ""
	match throw_frame:
		Throw.CARGA: arm_key = "arm_carga"
		Throw.SUELTA: arm_key = "arm_suelta"
		Throw.REMATE: arm_key = "arm_remate"
	_sprites["arm"].texture = _tex.get("%s/%s" % [up, arm_key]) if arm_key != "" else null
	# Orden de dibujo según la orientación del torso.
	var order: Array = ORDER[upper_facing]
	for i in order.size():
		var key: String = str(order[i])
		_rig.move_child(_pivots.get(key) as Node2D, i)
	# Espejo: la izquierda es la derecha espejada (documento). Torso y piernas por separado.
	var up_sign := -1.0 if upper_flip else 1.0
	var lo_sign := -1.0 if lower_flip else 1.0
	for part in ["cape", "head", "ribbon", "arm"]:
		_pivots[part].scale.x = up_sign
		_pivots[part].position.x = (PIVOTS[part].x - FEET.x) * up_sign
	for part in ["leg_back", "leg_front"]:
		_pivots[part].scale.x = lo_sign
		_pivots[part].position.x = (PIVOTS[part].x - FEET.x) * lo_sign


static func facing_from(dir: Vector2) -> Array:
	if dir == Vector2.ZERO:
		return [Facing.DOWN, false]
	if absf(dir.x) > absf(dir.y) * 1.05:
		return [Facing.SIDE, dir.x < 0.0]
	return [Facing.DOWN if dir.y > 0.0 else Facing.UP, false]


func set_facings(upper_dir: Vector2, lower_dir: Vector2) -> void:
	var u := facing_from(upper_dir)
	var l := facing_from(lower_dir)
	var changed: bool = u[0] != upper_facing or u[1] != upper_flip or l[0] != lower_facing or l[1] != lower_flip
	upper_facing = u[0]
	upper_flip = u[1]
	lower_facing = l[0]
	lower_flip = l[1]
	if changed:
		_apply_textures()


func set_throw_frame(f: Throw) -> void:
	if f != throw_frame:
		throw_frame = f
		_apply_textures()


func play(a: Anim) -> void:
	if a != anim:
		anim = a
		_anim_time = 0.0


func flash() -> void:
	_flash = 1.0


func set_blink(on: bool) -> void:
	_blink = on


## Cuadro actual cuantizado a `fps`, para animar "a cuadros".
func _frame(t: float, fps: float) -> int:
	return int(floor(t * fps))


func _process(delta: float) -> void:
	_time += delta
	_anim_time += delta
	_flash = maxf(0.0, _flash - delta * 12.0)
	_material.set_shader_parameter("flash", 1.0 if _flash > 0.5 else 0.0)
	match anim:
		Anim.IDLE: _pose_idle()
		Anim.WALK: _pose_walk()
		Anim.DASH: _pose_dash()
		Anim.HURT: _pose_hurt()
		Anim.DEATH: _pose_death()
	_rig.modulate.a = 0.35 if (_blink and _frame(_time, 12.0) % 2 == 0) else 1.0
	_look_layer.modulate.a = _rig.modulate.a if _rig.visible else 0.0
	if not looks.is_empty():
		_look_layer.queue_redraw()
	if _held_time > 0.0:
		_held_time -= delta
		var k := clampf(_held_time / 0.25, 0.0, 1.0)
		_held.position = Vector2(0, -215 - (1.2 - _held_time) * 18.0 + _rig.position.y)
		_held.modulate.a = k
		_held.visible = _held_time > 0.0


func _reset_pose() -> void:
	_rig.position = Vector2.ZERO
	_shadow.scale = Vector2.ONE * RIG_SCALE
	_rig.rotation = 0.0
	_rig.scale = Vector2.ONE * RIG_SCALE
	_rig.visible = true
	_puddle.visible = false
	_shadow.visible = true
	_shadow.modulate.a = 1.0
	for p in _pivots.values():
		(p as Node2D).rotation = 0.0
	for part in ["leg_back", "leg_front", "cape", "head", "ribbon", "arm"]:
		var base := PIVOTS[part] - FEET
		var sx: float = _pivots[part].scale.x
		_pivots[part].position = Vector2(base.x * sx, base.y)
		_pivots[part].modulate.a = 1.0


func _lean_for_throw() -> float:
	match throw_frame:
		Throw.CARGA: return deg_to_rad(-3.0)
		Throw.SUELTA: return deg_to_rad(3.0)
	return 0.0


## Idle: 6 cuadros a 8 fps. El cuerpo sube 2 px, la máscara llega un cuadro tarde,
## la cinta se mece.
func _pose_idle() -> void:
	_reset_pose()
	var f := _frame(_anim_time, 8.0) % 6
	var bob: float = [0.0, -3.0, -6.0, -6.0, -3.0, 0.0][f]
	var lag: float = [0.0, 0.0, -3.0, -6.0, -6.0, -3.0][f]
	for part in ["cape", "ribbon", "arm"]:
		_pivots[part].position.y += bob
	_pivots["head"].position.y += lag
	_pivots["ribbon"].rotation = deg_to_rad([0.0, 2.0, 4.0, 3.0, 0.0, -2.0][f])
	_rig.rotation = _lean_for_throw()


## Caminar: 8 cuadros a 12 fps, pasos cortos bajo la capa, inclinado 5° y rebote por pisada.
func _pose_walk() -> void:
	_reset_pose()
	var f := _frame(_anim_time, 12.0) % 8
	var phase := TAU * float(f) / 8.0
	var lift_a := maxf(0.0, sin(phase)) * 16.0
	var lift_b := maxf(0.0, -sin(phase)) * 16.0
	var stride := cos(phase) * 10.0
	var side := lower_facing == Facing.SIDE
	_pivots["leg_back"].position.y -= lift_a
	_pivots["leg_front"].position.y -= lift_b
	if side:
		_pivots["leg_back"].position.x += stride * _pivots["leg_back"].scale.x
		_pivots["leg_front"].position.x -= stride * _pivots["leg_front"].scale.x
	var bounce := -absf(sin(phase)) * 9.0
	for part in ["cape", "head", "ribbon", "arm"]:
		_pivots[part].position.y += bounce
	_pivots["head"].position.y += -absf(sin(phase - 0.8)) * 3.0
	var lean := 0.0
	if upper_facing == Facing.SIDE:
		lean = deg_to_rad(5.0) * (-1.0 if upper_flip else 1.0)
	_rig.rotation = lean + _lean_for_throw()
	_pivots["cape"].rotation = deg_to_rad(sin(phase) * 2.0)
	# La cinta arrastra: se inclina contra el movimiento.
	var drag := clampf(-move_velocity.x / 470.0, -1.0, 1.0) * (-1.0 if upper_flip else 1.0)
	_pivots["ribbon"].rotation = deg_to_rad(drag * 18.0 + sin(phase * 2.0) * 4.0)


## Dash: 6 cuadros a 18 fps. Se aplasta, se vuelve charco (invulnerable) y reaparece estirado.
func _pose_dash() -> void:
	_reset_pose()
	var f := mini(_frame(_anim_time, 30.0), 5)
	if flying:
		# Origamista: vuelo corto por encima de charcos y balas.
		var lift: float = [-18.0, -46.0, -60.0, -60.0, -40.0, -14.0][f]
		_rig.position.y = lift
		_rig.scale = Vector2(1.04, 0.98) * RIG_SCALE
		_shadow.scale = Vector2.ONE * RIG_SCALE * (1.0 + lift / 140.0)
		return
	match f:
		0:
			_rig.scale = Vector2(1.2, 0.72) * RIG_SCALE
		1, 2, 3:
			_rig.visible = false
			_shadow.visible = false
			_puddle.visible = true
		4:
			_rig.scale = Vector2(0.84, 1.24) * RIG_SCALE
		5:
			_rig.scale = Vector2(1.05, 0.96) * RIG_SCALE


## Daño: 1 cuadro blanco papel y retroceso.
func _pose_hurt() -> void:
	_reset_pose()
	var f := mini(_frame(_anim_time, 12.0), 2)
	var back: float = [0.0, -8.0, -4.0][f]
	_rig.rotation = deg_to_rad(back) * (-1.0 if upper_flip else 1.0)
	_pivots["head"].position.y += [0.0, 4.0, 2.0][f]


## Muerte: 8 cuadros a 10 fps. Se arrodilla, se derrite en tinta y solo quedan la máscara
## y la cinta.
func _pose_death() -> void:
	_reset_pose()
	var f := mini(_frame(_anim_time, 10.0), 7)
	var melt: float = [0.0, 0.08, 0.2, 0.38, 0.58, 0.78, 0.9, 1.0][f]
	_rig.scale = Vector2(1.0 + melt * 0.35, 1.0 - melt * 0.8) * RIG_SCALE
	for part in ["leg_back", "leg_front", "cape", "arm"]:
		_pivots[part].modulate.a = 1.0 - clampf((melt - 0.4) / 0.4, 0.0, 1.0)
	# La máscara cae al suelo y se queda.
	_pivots["head"].position.y += melt * 170.0
	_pivots["head"].rotation = deg_to_rad(-70.0 * melt) * (-1.0 if upper_flip else 1.0)
	_pivots["ribbon"].position.y += melt * 120.0
	_pivots["ribbon"].rotation = deg_to_rad(80.0 * melt)
	_puddle.visible = melt > 0.1
	_puddle.scale = Vector2.ONE * (0.6 + melt * 1.1)
	_shadow.modulate.a = 1.0 - melt
