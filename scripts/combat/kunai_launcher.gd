## Convierte ShotSpec en kunais reales: carriles paralelos, abanico, retrasos (copias de
## la Nota al Pie), límite de generación y presupuesto de proyectiles activos.
## Lleva la lista de kunais en vuelo para los objetos que los unen o fusionan.
class_name KunaiLauncher
extends Node2D

signal volley_fired(spec: ShotSpec, kunais: Array[Kunai])

## Presupuesto: nunca hay más kunais en vuelo que esto, pase lo que pase con las sinergias.
const MAX_ACTIVE: int = 160
const KUNAI_SCENE: PackedScene = preload("res://scenes/projectiles/kunai.tscn")

var pool: ProjectilePool
var active: Array[Kunai] = []
var peak_active: int = 0
var refused: int = 0
var _pending: Array[ShotSpec] = []
var _next_volley: int = 1


func _ready() -> void:
	add_to_group(&"kunai_launcher")
	pool = ProjectilePool.new()
	pool.name = "KunaiPool"
	pool.scene = KUNAI_SCENE
	add_child(pool)


func fire(spec: ShotSpec) -> Array[Kunai]:
	var out: Array[Kunai] = []
	if spec.count <= 0 or spec.generation > ShotPipeline.MAX_GENERATION:
		return out
	if spec.delay > 0.0:
		var later := spec.duplicate_spec()
		_pending.append(later)
		return out
	if spec.volley_id == 0:
		spec.volley_id = _next_volley
		_next_volley += 1
	var dirs := spec.directions()
	var lanes := spec.lane_offsets()
	for i in dirs.size():
		if active.size() >= MAX_ACTIVE:
			refused += 1
			break
		var k := pool.acquire() as Kunai
		if not k.finished.is_connected(_on_finished):
			k.finished.connect(_on_finished)
		k.launch(spec.origin + lanes[i], dirs[i], spec.inherited_velocity, spec)
		active.append(k)
		out.append(k)
	peak_active = maxi(peak_active, active.size())
	if not out.is_empty():
		volley_fired.emit(spec, out)
		Events.kunai_volley.emit(spec, out)
	return out


func _physics_process(delta: float) -> void:
	if _pending.is_empty():
		return
	var due: Array[ShotSpec] = []
	for s in _pending:
		s.delay -= delta
		if s.delay <= 0.0:
			due.append(s)
	for s in due:
		_pending.erase(s)
		s.delay = 0.0
		fire(s)


func _on_finished(k: Kunai) -> void:
	active.erase(k)


func pending_count() -> int:
	return _pending.size()


## Limpia todo lo que vuela (cambio de sala).
func clear_all() -> void:
	_pending.clear()
	for k in active.duplicate():
		k.retire(Kunai.End.CLEARED)
	active.clear()
