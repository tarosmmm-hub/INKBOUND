## Bot de QA: juega solo para grabar capturas y GIFs, y para pruebas de humo largas.
## Se activa pasando argumentos de usuario al ejecutable:
##   godot --path . -- --qa-bot --seconds=14 --shots=1,3,5 --shot-dir=/tmp/shots
## No forma parte del juego normal: Main solo lo crea si recibe --qa-bot.
class_name QABot
extends Node

var seconds: float = 14.0
var shots: Array[float] = []
var shot_dir: String = "user://shots"
var quit_at_end: bool = true
var _nib: Nib
var _t: float = 0.0
var _next_report: float = 10.0
var _last_pos: Vector2 = Vector2.ZERO
var _stuck_check: float = 0.0
var _sidestep: float = 0.0
var _visited_pedestals: Dictionary[int, bool] = {}
var _ped_time: float = 0.0


func configure(args: PackedStringArray) -> void:
	for arg in args:
		if arg.begins_with("--seconds="):
			seconds = float(arg.get_slice("=", 1))
		elif arg.begins_with("--shots="):
			for v in arg.get_slice("=", 1).split(","):
				shots.append(float(v))
		elif arg.begins_with("--shot-dir="):
			shot_dir = arg.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(shot_dir)
	Events.treasure_room_entered.connect(func(_r: Node) -> void:
		print("QA bot t=%.1fs: sala del tesoro (piso %d)" % [_t, RunManager.floor_number]))


func _process(delta: float) -> void:
	_t += delta
	if _nib == null or not is_instance_valid(_nib):
		_nib = get_tree().get_first_node_in_group(&"player") as Nib
		if _nib != null:
			_nib.use_virtual_input = true
	if _nib != null and _nib.state != Nib.State.DEAD:
		_drive()
	if _t >= _next_report:
		_next_report += 10.0
		print("QA bot t=%.0fs nib=%s nodos=%d enemigos_derrotados=%d salas=%d" % [_t, str(_nib.global_position.round()) if _nib else "-",
			int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), RunManager.enemies_killed, RunManager.rooms_cleared])
	for s in shots.duplicate():
		if _t >= s:
			shots.erase(s)
			var img := get_viewport().get_texture().get_image()
			img.save_png("%s/game_%05.2f.png" % [shot_dir, s])
	if quit_at_end and _t >= seconds:
		print("QA bot: fin. Enemigos derrotados=%d salas=%d vida=%d objetos=%d kunais_max=%d piso=%d" % [
			RunManager.enemies_killed, RunManager.rooms_cleared, int(_nib.health.current) if _nib else -1,
			_nib.inventory.all_items().size() if _nib else 0, _launcher_peak(), RunManager.floor_number])
		get_tree().quit(0)


## Se acerca o aleja del enemigo más cercano, se alinea en el eje secundario, le lanza
## kunais y hace dash cuando algo se le acerca demasiado. Sin enemigos, busca una puerta.
func _drive() -> void:
	var target: Node2D = null
	var best := INF
	for e in get_tree().get_nodes_in_group(&"enemies"):
		var en := e as Enemy
		if en.is_dead or not en.spawned:
			continue
		var d := en.global_position.distance_to(_nib.global_position)
		if d < best:
			best = d
			target = en
	if target == null:
		var room := get_tree().get_first_node_in_group(&"room") as CombatRoom
		_nib.virtual_shoot = Vector2.ZERO
		# Fase 2: primero recoge los atriles con objeto; luego busca la puerta.
		var ped := _nearest_pedestal()
		if ped != null:
			var to_ped := (ped.global_position - _nib.global_position).normalized()
			_ped_time += get_physics_process_delta_time()
			if _ped_time > 6.0:
				# No llega (obstáculo): lo deja y sigue.
				_visited_pedestals[ped.get_instance_id()] = true
				_ped_time = 0.0
			_nib.virtual_move = _avoid_stuck(to_ped)
			return
		_ped_time = 0.0
		if room != null and room.phase == CombatRoom.Phase.CLEARED and room.doors_open():
			var door := RoomLayout.door_center(RoomLayout.Side.RIGHT)
			var dir := (door - _nib.global_position).normalized()
			# Si un obstáculo lo frena, rodea por un lado durante un momento.
			_stuck_check += get_physics_process_delta_time()
			if _stuck_check >= 0.4:
				if _nib.global_position.distance_to(_last_pos) < 20.0:
					_sidestep = 0.8
				_last_pos = _nib.global_position
				_stuck_check = 0.0
			if _sidestep > 0.0:
				_sidestep -= get_physics_process_delta_time()
				dir = Vector2(0, -1 if _nib.global_position.y > door.y - 200.0 else 1)
			_nib.virtual_move = dir
		else:
			_nib.virtual_move = Vector2(sin(_t * 1.3), cos(_t * 0.9) * 0.6) * 0.6
		return
	# Usa el activo en cuanto está cargado; el sello, al momento.
	var inv := _nib.inventory
	if inv.active_item != null and inv.active_charges >= inv.active_item.max_charges:
		_nib.virtual_use_item = true
	if inv.seal != null:
		_nib.virtual_use_seal = true
	var to := target.global_position - _nib.global_position
	_nib.virtual_shoot = Vector2(signf(to.x), 0) if absf(to.x) > absf(to.y) else Vector2(0, signf(to.y))
	var move := Vector2.ZERO
	if absf(to.x) > absf(to.y):
		move.y = clampf(to.y / 120.0, -1.0, 1.0)
		move.x = -signf(to.x) if absf(to.x) < 300.0 else signf(to.x) * 0.3
	else:
		move.x = clampf(to.x / 120.0, -1.0, 1.0)
		move.y = -signf(to.y) if absf(to.y) < 260.0 else signf(to.y) * 0.3
	_nib.virtual_move = move
	if best < 150.0 and _nib.dash_ready_ratio() >= 1.0:
		_nib.virtual_move = to.orthogonal().normalized()
		_nib.virtual_dash = true


func _nearest_pedestal() -> ItemPedestal:
	var best: ItemPedestal = null
	var best_d := INF
	for p in get_tree().get_nodes_in_group(&"pedestals"):
		var ped := p as ItemPedestal
		if ped.item == null or _visited_pedestals.has(ped.get_instance_id()):
			continue
		var d := ped.global_position.distance_to(_nib.global_position)
		if d < 40.0:
			# Ya lo tocó (p. ej. dejó un activo cambiado): no insiste.
			_visited_pedestals[ped.get_instance_id()] = true
			continue
		if d < best_d:
			best_d = d
			best = ped
	return best


func _launcher_peak() -> int:
	var l := get_tree().get_first_node_in_group(&"kunai_launcher") as KunaiLauncher
	return l.peak_active if l != null else 0


## Si Nib no avanza (obstáculo), rodea en perpendicular un momento.
func _avoid_stuck(dir: Vector2) -> Vector2:
	var dt := get_physics_process_delta_time()
	_stuck_check += dt
	if _stuck_check >= 0.4:
		if _nib.global_position.distance_to(_last_pos) < 20.0:
			_sidestep = 0.7
		_last_pos = _nib.global_position
		_stuck_check = 0.0
	if _sidestep > 0.0:
		_sidestep -= dt
		return dir.orthogonal()
	return dir
