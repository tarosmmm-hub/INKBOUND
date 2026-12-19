## Escena principal del vertical slice: monta la sala, a Nib, las capas de dibujo, el HUD
## y el flujo "entrar → sellar → combatir → abrir → siguiente sala". Cada piso tiene cinco
## salas de combate y una sala del tesoro con el único objeto del piso (docs/DECISIONS.md D26).
class_name Main
extends Node2D

const NIB_SCENE: PackedScene = preload("res://scenes/player/nib.tscn")
const RANA_SCENE: PackedScene = preload("res://scenes/enemies/rana_pliegue.tscn")

## Semilla fija para pruebas (-1 = aleatoria).
@export var fixed_seed: int = -1
## Sala sandbox (Fase 2): sin oleadas automáticas, con el selector de objetos (F1).
@export var sandbox: bool = false

## Piso actual: orden de salas y posición dentro de él (un objeto por piso, en la sala del tesoro).
var floor_plan: Array[String] = []
var room_index: int = -1
var _treasure_light: WarmLight

var room: CombatRoom
var nib: Nib
var launcher: KunaiLauncher
var entities: Node2D
var wave: int = 0
var _transitioning: bool = false
var _fade: ColorRect
var screens: Screens


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--seed="):
			fixed_seed = int(arg.get_slice("=", 1))
	if args.has("--sandbox"):
		sandbox = true
	RunManager.start_run(fixed_seed)
	_build()
	if args.has("--all-items"):
		give_all_items()
	_start_room()
	if sandbox:
		var panel := DebugItemPanel.new()
		panel.name = "DebugItemPanel"
		add_child(panel)
		panel.setup(self)
	if args.has("--qa-bot"):
		var bot := QABot.new()
		bot.name = "QABot"
		bot.configure(args)
		add_child(bot)


func _build() -> void:
	var backdrop := LibraryBackdrop.new()
	backdrop.name = "Backdrop"
	backdrop.z_index = -10
	add_child(backdrop)
	var decals := Node2D.new()
	decals.name = "Decals"
	decals.z_index = -5
	decals.add_to_group(&"decal_layer")
	add_child(decals)
	var doors := Node2D.new()
	doors.name = "Doors"
	doors.z_index = -4
	add_child(doors)
	entities = Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	add_child(entities)
	var fx := Node2D.new()
	fx.name = "FX"
	fx.z_index = 20
	fx.add_to_group(&"fx_layer")
	add_child(fx)
	var door_light := WarmLight.new()
	door_light.position = RoomLayout.door_center(RoomLayout.Side.TOP) + Vector2(0, -40)
	door_light.radius = 320.0
	door_light.color = Color(0.95, 0.8, 0.5, 0.22)
	add_child(door_light)
	room = CombatRoom.new()
	room.name = "Room"
	room.enemy_scene = RANA_SCENE
	add_child(room)
	room.setup(entities, doors)
	room.exit_requested.connect(_on_exit_requested)
	launcher = KunaiLauncher.new()
	launcher.name = "KunaiLauncher"
	entities.add_child(launcher)
	nib = NIB_SCENE.instantiate() as Nib
	nib.position = RoomLayout.tile_center(6, 5)
	entities.add_child(nib)
	nib.kunai_requested.connect(_on_kunai_requested)
	var cam := ShakeCamera.new()
	cam.position = RoomLayout.SCREEN * 0.5
	add_child(cam)
	cam.make_current()
	_treasure_light = WarmLight.new()
	_treasure_light.name = "TreasureLight"
	_treasure_light.position = RoomLayout.play_rect().get_center() + Vector2(0, -60)
	_treasure_light.radius = 560.0
	_treasure_light.color = Color(1.0, 0.78, 0.35, 0.3)
	_treasure_light.visible = false
	add_child(_treasure_light)
	add_child(HUD.new())
	var post_layer := CanvasLayer.new()
	post_layer.layer = 5
	var post := ColorRect.new()
	post.set_anchors_preset(Control.PRESET_FULL_RECT)
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/post_paper.gdshader")
	post.material = mat
	post_layer.add_child(post)
	add_child(post_layer)
	screens = Screens.new()
	add_child(screens)
	screens.restart_requested.connect(_restart)
	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 30
	_fade = ColorRect.new()
	_fade.color = Color("0B0A10")
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	fade_layer.add_child(_fade)
	add_child(fade_layer)


func _start_room() -> void:
	if sandbox:
		room.enemy_count = 0
		room.start(nib.global_position, RunManager.rng)
		return
	room_index += 1
	if floor_plan.is_empty() or room_index >= floor_plan.size():
		if not floor_plan.is_empty():
			RunManager.floor_number += 1
		floor_plan = RunManager.floor_plan(RunManager.floor_number)
		room_index = 0
	Events.floor_progress.emit(RunManager.floor_number, floor_plan, room_index)
	if is_treasure_room():
		_treasure_light.visible = true
		room.start_treasure()
		spawn_reward()
		AudioManager.play("treasure")
	else:
		_treasure_light.visible = false
		wave += 1
		room.enemy_count = mini(2 + wave, 6)
		room.start(nib.global_position, RunManager.rng)


func is_treasure_room() -> bool:
	return not sandbox and room_index >= 0 and room_index < floor_plan.size() \
		and floor_plan[room_index] == RunManager.ROOM_TREASURE


func _on_kunai_requested(spec: ShotSpec) -> void:
	launcher.fire(spec)


## El objeto del piso: un atril en la sala del tesoro (dos con el Sello «Urgente»).
func spawn_reward() -> Array[ItemPedestal]:
	var out: Array[ItemPedestal] = []
	var count := 1
	if nib.inventory.urgent_pending:
		nib.inventory.urgent_pending = false
		count = 2
	var exclude := nib.inventory.item_ids()
	for p in get_tree().get_nodes_in_group(&"pedestals"):
		var ped := p as ItemPedestal
		if ped.item != null:
			exclude.append(ped.item.id)
	for i in count:
		var it := ItemCatalog.draw(RunManager.item_rng, exclude)
		if it == null:
			break
		exclude.append(it.id)
		out.append(spawn_pedestal(it, free_spot(RoomLayout.play_rect().get_center() + Vector2((float(i) - (count - 1) * 0.5) * 260.0, 0))))
	return out


func spawn_pedestal(item: ItemData, at: Vector2) -> ItemPedestal:
	var ped := ItemPedestal.new()
	ped.item = item
	ped.position = at
	entities.add_child(ped)
	InkFX.paper_burst(self, at + Vector2(0, -100), 6, InkFX.GLINT_GOLD)
	return ped


## Baldosa libre más cercana a `near` (sin obstáculos, atriles ni Nib encima).
func free_spot(near: Vector2) -> Vector2:
	var best := near
	var best_d := INF
	for c in range(1, RoomLayout.COLS - 1):
		for r in range(1, RoomLayout.ROWS - 1):
			var p := RoomLayout.tile_center(c, r)
			var blocked := p.distance_to(nib.global_position) < 150.0
			for o in get_tree().get_nodes_in_group(&"obstacles"):
				if (o as Node2D).global_position.distance_to(p) < 150.0:
					blocked = true
			for o in get_tree().get_nodes_in_group(&"pedestals"):
				if (o as Node2D).global_position.distance_to(p) < 200.0:
					blocked = true
			var d := p.distance_to(near)
			if not blocked and d < best_d:
				best_d = d
				best = p
	return best


func give_all_items() -> void:
	for it in ItemCatalog.items():
		if it.in_pool:
			nib.inventory.add_item(it)


## Al cruzar una puerta abierta: transición a una "nueva sala" (en la Fase 3 será el mapa real).
func _on_exit_requested(door: Door) -> void:
	if _transitioning:
		return
	_transitioning = true
	nib.input_enabled = false
	var tw := create_tween()
	tw.tween_property(_fade, "modulate:a", 1.0, 0.25)
	await tw.finished
	for n in get_tree().get_nodes_in_group(&"decal_layer"):
		for c in n.get_children():
			c.queue_free()
	# Los atriles no recogidos se quedan atrás (Fase 3: cada sala conservará los suyos).
	for p in get_tree().get_nodes_in_group(&"pedestals"):
		p.queue_free()
	launcher.clear_all()
	# Nib aparece por la puerta opuesta.
	var opposite := {RoomLayout.Side.TOP: RoomLayout.Side.BOTTOM, RoomLayout.Side.BOTTOM: RoomLayout.Side.TOP,
		RoomLayout.Side.LEFT: RoomLayout.Side.RIGHT, RoomLayout.Side.RIGHT: RoomLayout.Side.LEFT}
	var entry: RoomLayout.Side = opposite[door.side]
	var c := RoomLayout.play_rect().get_center()
	nib.global_position = RoomLayout.door_center(entry).lerp(c, 0.12)
	nib.velocity = Vector2.ZERO
	_start_room()
	var tw2 := create_tween()
	tw2.tween_property(_fade, "modulate:a", 0.0, 0.25)
	await tw2.finished
	nib.input_enabled = true
	_transitioning = false


func _restart() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()
