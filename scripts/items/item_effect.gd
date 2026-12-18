## Comportamiento especial de un objeto, transformación o sinergia. El inventario crea
## una instancia por objeto poseído y le reenvía los eventos que le interesan.
## Ninguna instancia sobrevive a la expedición: muere con el inventario de Nib.
class_name ItemEffect
extends RefCounted

var item: ItemData
var inventory: Inventory


func nib() -> Nib:
	return inventory.nib


func launcher() -> KunaiLauncher:
	return inventory.launcher()


func tree() -> SceneTree:
	return inventory.get_tree()


## Nodo de dibujo propio en coordenadas globales (hilos, trazos), hijo del inventario.
func make_layer(z: int) -> Node2D:
	var n := Node2D.new()
	n.top_level = true
	n.z_index = z
	inventory.add_child(n)
	return n


func on_added() -> void:
	pass


func on_removed() -> void:
	pass


func on_room_entered() -> void:
	pass


func on_room_cleared() -> void:
	pass


func physics_process(_delta: float) -> void:
	pass


## Activos y sellos. Devuelve true si se usó (gasta cargas).
func activate() -> bool:
	return false


## Una ráfaga de kunais acaba de salir (ya con la tubería aplicada).
func on_volley(_spec: ShotSpec, _kunais: Array[Kunai]) -> void:
	pass


func on_kunai_hit(_kunai: Kunai, _hurtbox: HurtboxComponent, _info: DamageInfo) -> void:
	pass


func on_kunai_finished(_kunai: Kunai) -> void:
	pass


## Utilidad común: enemigos vivos y aparecidos.
func living_enemies() -> Array[Enemy]:
	var out: Array[Enemy] = []
	for e in tree().get_nodes_in_group(&"enemies"):
		var en := e as Enemy
		if en != null and not en.is_dead and en.spawned:
			out.append(en)
	return out
