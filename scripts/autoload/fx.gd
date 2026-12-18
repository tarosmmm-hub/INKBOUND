## Dueño único de la "sensación de juego": hit-stop, temblor de cámara y efectos puntuales.
## Basado en la skill game-feel: un solo dueño de Engine.time_scale y trauma con decaimiento
## en tiempo real para que funcione durante el hit-stop.
extends Node

enum Tier { SMALL, MEDIUM, LARGE }

## Ajustes de accesibilidad (0..1). Se exponen en opciones más adelante.
var shake_strength: float = 1.0
var reduce_flashing: bool = false
## Las pruebas automáticas lo desactivan: el hit-stop se mide en tiempo real y distorsiona
## una simulación que corre más rápido que el reloj.
var hit_stop_enabled: bool = true

var _stop_until_usec: int = 0
var _previous_time_scale: float = 1.0
var _camera: Camera2D = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func register_camera(camera: Camera2D) -> void:
	_camera = camera


## Congela la simulación durante `duration` segundos reales.
## Solapar dos golpes mantiene la velocidad más lenta hasta el último plazo.
func hit_stop(duration: float, slow: float = 0.05) -> void:
	if duration <= 0.0 or not is_inside_tree() or not hit_stop_enabled:
		return
	if _stop_until_usec == 0:
		_previous_time_scale = Engine.time_scale
	_stop_until_usec = maxi(_stop_until_usec, Time.get_ticks_usec() + ceili(duration * 1_000_000.0))
	Engine.time_scale = minf(Engine.time_scale, maxf(slow, 0.0))


func is_stopped() -> bool:
	return _stop_until_usec > 0


func shake(trauma: float) -> void:
	if _camera != null and is_instance_valid(_camera) and _camera.has_method("add_trauma"):
		_camera.call("add_trauma", trauma * shake_strength)


## Paquete de feedback proporcional por nivel (tabla de la skill game-feel).
func feedback(tier: Tier) -> void:
	match tier:
		Tier.SMALL:
			shake(0.12)
		Tier.MEDIUM:
			shake(0.35)
			hit_stop(0.045)
		Tier.LARGE:
			shake(0.75)
			hit_stop(0.11)


func _process(_delta: float) -> void:
	if _stop_until_usec > 0 and Time.get_ticks_usec() >= _stop_until_usec:
		_restore()


func _restore() -> void:
	if _stop_until_usec > 0:
		Engine.time_scale = _previous_time_scale
		_stop_until_usec = 0


func _exit_tree() -> void:
	_restore()
