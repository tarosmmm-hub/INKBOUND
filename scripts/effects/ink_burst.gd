## Gotas de tinta que saltan con peso desde un impacto y caen al suelo.
class_name InkBurst
extends Node2D

const GRAVITY: float = 1400.0

var kind: InkFX.Kind = InkFX.Kind.ALLY
var _drops: Array[Dictionary] = []
var _age: float = 0.0


func setup(at: Vector2, dir: Vector2, p_kind: InkFX.Kind, size: float) -> void:
	position = at
	kind = p_kind
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var count := int(6 * size) + 2
	for i in count:
		var base := (-dir).angle() if dir != Vector2.ZERO else -PI / 2.0
		var a := base + rng.randf_range(-1.3, 1.3)
		var speed := rng.randf_range(120.0, 320.0) * size
		_drops.append({
			"p": Vector2.ZERO,
			"h": rng.randf_range(10.0, 30.0),
			"v": Vector2(cos(a), sin(a) * 0.6) * speed,
			"vh": rng.randf_range(160.0, 380.0),
			"r": rng.randf_range(2.0, 5.0) * size,
			"landed": false,
		})


func _process(delta: float) -> void:
	_age += delta
	var alive := false
	for d in _drops:
		if d["landed"]:
			continue
		alive = true
		d["p"] += (d["v"] as Vector2) * delta
		d["vh"] -= GRAVITY * delta
		d["h"] += float(d["vh"]) * delta
		if float(d["h"]) <= 0.0:
			d["landed"] = true
	if not alive or _age > 1.5:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var glint := InkFX.GLINT_GOLD if kind == InkFX.Kind.ALLY else InkFX.GLINT_COLD
	for d in _drops:
		if d["landed"]:
			continue
		var p: Vector2 = d["p"] + Vector2(0, -float(d["h"]))
		var r: float = d["r"]
		# Gota estirada en la dirección del movimiento: se mueve como líquido.
		var vel: Vector2 = d["v"] + Vector2(0, -float(d["vh"]))
		var stretch := clampf(vel.length() / 400.0, 0.0, 1.0)
		draw_circle(p, r, InkFX.INK_PURE)
		draw_circle(p - vel.normalized() * r * (1.0 + stretch), r * 0.7, InkFX.INK_PURE)
		draw_circle(p + Vector2(-r * 0.35, -r * 0.35), maxf(0.8, r * 0.28), glint)
