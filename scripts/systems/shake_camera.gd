## Cámara fija de sala con temblor por "trauma" que decae en tiempo real
## (funciona durante el hit-stop). Patrón de la skill game-feel.
class_name ShakeCamera
extends Camera2D

@export_range(0.01, 10.0) var decay: float = 1.6
@export var max_offset: Vector2 = Vector2(14, 10)
@export var max_roll: float = 0.025

var trauma: float = 0.0
var _t: float = 0.0
var _last_usec: int = 0


func _ready() -> void:
	ignore_rotation = false
	FX.register_camera(self)
	process_mode = Node.PROCESS_MODE_ALWAYS


func add_trauma(amount: float) -> void:
	if trauma <= 0.0:
		_last_usec = Time.get_ticks_usec()
	trauma = minf(trauma + maxf(0.0, amount), 1.0)


func _process(_delta: float) -> void:
	if trauma <= 0.0:
		offset = Vector2.ZERO
		rotation = 0.0
		return
	var now := Time.get_ticks_usec()
	var dt := (now - _last_usec) / 1_000_000.0
	_last_usec = now
	trauma = maxf(trauma - decay * dt, 0.0)
	var s := trauma * trauma
	_t += dt * 30.0
	offset = max_offset * Vector2(sin(_t * 1.7), sin(_t * 2.3)) * s
	rotation = max_roll * s * sin(_t * 1.1)
