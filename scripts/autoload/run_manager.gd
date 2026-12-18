## Estado de la expedición actual. Se reinicia por completo en cada partida:
## nada de lo que vive aquí sobrevive entre expediciones (regla fundamental 1 y 2).
extends Node

var seed_value: int = 0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Flujos aparte para que las tiradas de combate (esquivar, objetos al azar) no cambien
## la generación del mapa de la misma semilla (Fase 3).
var combat_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var item_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var items_picked: int = 0
var elapsed: float = 0.0
var enemies_killed: int = 0
var damage_dealt: float = 0.0
var rooms_cleared: int = 0
var running: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	Events.enemy_killed.connect(_on_enemy_killed)
	Events.room_cleared.connect(_on_room_cleared)
	Events.player_died.connect(_on_player_died)
	Events.item_picked.connect(func(_i: Resource) -> void: items_picked += 1)


func start_run(new_seed: int = -1) -> void:
	seed_value = new_seed if new_seed >= 0 else int(Time.get_unix_time_from_system()) % 1_000_000
	rng.seed = seed_value
	combat_rng.seed = seed_value * 31 + 7
	item_rng.seed = seed_value * 17 + 3
	items_picked = 0
	elapsed = 0.0
	enemies_killed = 0
	damage_dealt = 0.0
	rooms_cleared = 0
	running = true
	Events.run_started.emit(seed_value)


func end_run(victory: bool) -> void:
	if not running:
		return
	running = false
	Events.run_ended.emit(victory)


func register_damage(amount: float) -> void:
	damage_dealt += amount


func _process(delta: float) -> void:
	if running:
		elapsed += delta


func _on_enemy_killed(_enemy: Node2D) -> void:
	enemies_killed += 1


func _on_room_cleared(_room: Node) -> void:
	rooms_cleared += 1


func _on_player_died() -> void:
	end_run(false)


func format_time() -> String:
	var total := int(elapsed)
	return "%02d:%02d" % [total / 60, total % 60]
