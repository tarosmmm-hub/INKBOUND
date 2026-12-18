## Fábrica de efectos de tinta siguiendo las reglas del documento "Tinta viva":
## solo la tinta es negra pura, el brillo es frío (azul acero + punto blanco) en la tinta
## enemiga y dorado en la tinta aliada de Nib; las salpicaduras llevan gotas satélite.
class_name InkFX
extends RefCounted

enum Kind { ALLY, ENEMY }

const INK: Color = Color("161521")
const INK_PURE: Color = Color("0B0A10")
const GLINT_COLD: Color = Color("9FB4E6")
const GLINT_GOLD: Color = Color("D9B56A")
const PAPER: Color = Color("EDE4CF")
const PAPER_FOLD: Color = Color("C7BCA3")
const SEAL_RED: Color = Color("B5342B")


static func _layer(fallback: Node, group: StringName) -> Node:
	if fallback == null or not fallback.is_inside_tree():
		return null
	var n := fallback.get_tree().get_first_node_in_group(group)
	return n if n != null else fallback


## Salpicadura de impacto: mancha que se mete en el papel + gotas que saltan.
static func splash(context: Node, at: Vector2, dir: Vector2, kind: Kind, size: float = 1.0) -> void:
	var decals := _layer(context, &"decal_layer")
	var fx := _layer(context, &"fx_layer")
	if decals == null or fx == null:
		return
	var stain := InkStain.new()
	stain.setup(at, dir, kind, size)
	decals.add_child(stain)
	var burst := InkBurst.new()
	burst.setup(at, dir, kind, size)
	fx.add_child(burst)


## Charco permanente (dash, muerte). Más grande y lento en desaparecer.
static func puddle(context: Node, at: Vector2, size: float, lifetime: float = 6.0) -> void:
	var decals := _layer(context, &"decal_layer")
	if decals == null:
		return
	var stain := InkStain.new()
	stain.setup(at, Vector2.ZERO, Kind.ENEMY, size)
	stain.lifetime = lifetime
	stain.satellites = 0
	decals.add_child(stain)


## Papel roto: trozos de origami que salen despedidos al morir una criatura.
static func paper_burst(context: Node, at: Vector2, count: int, tint: Color = PAPER) -> void:
	var fx := _layer(context, &"fx_layer")
	if fx == null:
		return
	for i in count:
		var scrap := PaperScrap.new()
		scrap.setup(at, tint if i % 3 != 0 else PAPER_FOLD)
		fx.add_child(scrap)
