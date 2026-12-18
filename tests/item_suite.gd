## Base de las suites de objetos: un mundo con Nib, el lanzador de kunais y muñecos de
## práctica (enemigos que no atacan) para medir daño, estados y trayectorias.
class_name ItemSuite
extends TestSuite


class Dummy extends Enemy:
	func _physics_process(delta: float) -> void:
		tick_status(delta)
		velocity = apply_knockback(delta) if not is_stunned() else Vector2.ZERO
		move_and_slide()


var world: Node2D
var nib: Nib
var launcher: KunaiLauncher


func before_each() -> void:
	world = add(Node2D.new()) as Node2D
	tree.current_scene = world
	launcher = KunaiLauncher.new()
	world.add_child(launcher)
	nib = (load("res://scenes/player/nib.tscn") as PackedScene).instantiate() as Nib
	nib.position = Vector2(400, 500)
	world.add_child(nib)
	nib.use_virtual_input = true
	nib.kunai_requested.connect(func(s: ShotSpec) -> void: launcher.fire(s))
	RunManager.start_run(99)
	await tree.physics_frame


func item(item_id: String) -> ItemData:
	var it := ItemCatalog.get_item(StringName(item_id))
	check(it != null, "existe el objeto %s" % item_id)
	return it


func give(ids: Array[String]) -> void:
	for i in ids:
		nib.inventory.add_item(item(i))


func dummy(at: Vector2, hp: float = 100.0) -> Dummy:
	var d := Dummy.new()
	d.max_health = hp
	d.collision_layer = 4
	d.collision_mask = 1
	d.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var body := CollisionShape2D.new()
	var bs := CircleShape2D.new()
	bs.radius = 20.0
	body.shape = bs
	d.add_child(body)
	var h := HealthComponent.new()
	h.name = "Health"
	d.add_child(h)
	var hb := HurtboxComponent.new()
	hb.name = "Hurtbox"
	hb.collision_layer = 16
	hb.collision_mask = 0
	hb.monitoring = false
	hb.health = h
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(60, 80)
	cs.shape = sh
	cs.position = Vector2(0, -40)
	hb.add_child(cs)
	d.add_child(hb)
	var hit := HitboxComponent.new()
	hit.name = "Contact"
	hit.collision_layer = 0
	hit.collision_mask = 0
	d.add_child(hit)
	d.position = at
	world.add_child(d)
	d.spawned = true
	return d


func wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = rect.size
	cs.shape = sh
	body.position = rect.get_center()
	body.add_child(cs)
	world.add_child(body)


## Lanza una vez en `dir` y deja de disparar.
func throw_once(dir: Vector2) -> void:
	nib.virtual_shoot = dir
	await tree.physics_frame
	await tree.physics_frame
	nib.virtual_shoot = Vector2.ZERO


func spent(d: Dummy) -> float:
	return d.health.max_health - d.health.current
