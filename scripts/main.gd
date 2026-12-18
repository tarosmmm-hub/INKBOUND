## Escena principal del vertical slice: monta la sala, a Nib, las capas de dibujo, el HUD
## y el flujo "entrar → sellar → combatir → abrir → siguiente sala".
class_name Main
extends Node2D

const NIB_SCENE: PackedScene = preload("res://scenes/player/nib.tscn")
const KUNAI_SCENE: PackedScene = preload("res://scenes/projectiles/kunai.tscn")
const RANA_SCENE: PackedScene = preload("res://scenes/enemies/rana_pliegue.tscn")

## Semilla fija para pruebas (-1 = aleatoria).
@export var fixed_seed: int = -1

var room: CombatRoom
var nib: Nib
var pool: ProjectilePool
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
	RunManager.start_run(fixed_seed)
	_build()
	_start_room()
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
	pool = ProjectilePool.new()
	pool.name = "KunaiPool"
	pool.scene = KUNAI_SCENE
	entities.add_child(pool)
	nib = NIB_SCENE.instantiate() as Nib
	nib.position = RoomLayout.tile_center(6, 5)
	entities.add_child(nib)
	nib.kunai_requested.connect(_on_kunai_requested)
	var cam := ShakeCamera.new()
	cam.position = RoomLayout.SCREEN * 0.5
	add_child(cam)
	cam.make_current()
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
	wave += 1
	room.enemy_count = mini(2 + wave, 6)
	room.start(nib.global_position, RunManager.rng)


func _on_kunai_requested(spec: ShotSpec) -> void:
	for dir in spec.directions():
		var k := pool.acquire() as Kunai
		k.launch(spec.origin, dir, spec.inherited_velocity, spec)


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
