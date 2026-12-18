## Pool de proyectiles: crea instancias por adelantado y las recicla.
class_name ProjectilePool
extends Node2D

@export var scene: PackedScene
@export var initial_size: int = 24

var _free: Array[Node] = []
var created: int = 0


func _ready() -> void:
	for i in initial_size:
		_free.append(_create())


func _create() -> Node:
	var n := scene.instantiate()
	add_child(n)
	created += 1
	if n.has_signal("finished"):
		n.connect("finished", _on_finished)
	return n


func acquire() -> Node:
	if _free.is_empty():
		return _create()
	return _free.pop_back()


func free_count() -> int:
	return _free.size()


func _on_finished(n: Node) -> void:
	if not _free.has(n):
		_free.append(n)
