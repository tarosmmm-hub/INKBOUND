## Bocanada de tinta enemiga. Tinta de la Mancha: brillo azul frío y ojos de luz pálida
## ("si tiene ojos, te ataca").
class_name InkBlob
extends Area2D

@export var damage: float = 1.0
@export var max_distance: float = 640.0

var velocity: Vector2 = Vector2.ZERO
var _travelled: float = 0.0
var _age: float = 0.0
var _done: bool = false


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	add_to_group(&"enemy_projectiles")


func launch(from: Vector2, vel: Vector2) -> void:
	global_position = from
	velocity = vel


func _physics_process(delta: float) -> void:
	if _done:
		return
	_age += delta
	var step := velocity * delta
	global_position += step
	_travelled += step.length()
	if _travelled >= max_distance:
		_pop()
	queue_redraw()


func _on_area_entered(area: Area2D) -> void:
	var hb := area as HurtboxComponent
	if hb == null or _done:
		return
	if hb.receive(DamageInfo.make(damage, self, velocity.normalized(), 0.0)):
		_pop()


func _on_body_entered(_body: Node2D) -> void:
	_pop()


func _pop() -> void:
	if _done:
		return
	_done = true
	InkFX.splash(get_tree().current_scene, global_position, velocity.normalized(), InkFX.Kind.ENEMY, 0.8)
	queue_free()


func _draw() -> void:
	var h := -26.0
	var wob := sin(_age * 22.0) * 1.5
	draw_circle(Vector2(0, 0), 9.0, Color(0, 0, 0, 0.28))
	var c := Vector2(0, h)
	var back := -velocity.normalized() * 9.0
	draw_circle(c + back, 8.0 + wob * 0.3, InkFX.INK_PURE)
	draw_circle(c, 12.0 + wob, InkFX.INK_PURE)
	draw_arc(c + Vector2(-2, -2), 7.0, PI * 1.05, PI * 1.6, 6, InkFX.GLINT_COLD, 2.0, true)
	var side := velocity.normalized().orthogonal() * 4.0
	var fwd := velocity.normalized() * 4.0
	draw_circle(c + fwd + side, 1.8, Color("E6EBF7"))
	draw_circle(c + fwd - side, 1.8, Color("E6EBF7"))
