## Base de las suites de pruebas. Cada método que empieza por `test_` es una prueba.
## Las pruebas pueden usar `await` (esperar cuadros de física). Deben terminar con
## `return true`: si una prueba muere a mitad por un error de ejecución devuelve null y
## el runner la cuenta como fallo.
class_name TestSuite
extends RefCounted

var tree: SceneTree
var passed: int = 0
var failed: int = 0
var failures: PackedStringArray = PackedStringArray()
var _current: String = ""
var _nodes: Array[Node] = []


func before_each() -> void:
	pass


func after_each() -> void:
	for n in _nodes:
		if is_instance_valid(n):
			n.queue_free()
	_nodes.clear()
	await tree.process_frame


## Añade un nodo al árbol y lo libera al final de la prueba.
func add(node: Node) -> Node:
	tree.root.add_child(node)
	_nodes.append(node)
	return node


func wait_physics(frames: int) -> void:
	for i in frames:
		await tree.physics_frame


func wait_seconds(seconds: float) -> void:
	await wait_physics(int(ceil(seconds * Engine.physics_ticks_per_second)))


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		failures.append("%s: %s" % [_current, label])


func check_eq(actual: Variant, expected: Variant, label: String) -> void:
	check(actual == expected, "%s (esperado %s, obtenido %s)" % [label, str(expected), str(actual)])


func check_near(actual: float, expected: float, tolerance: float, label: String) -> void:
	check(absf(actual - expected) <= tolerance, "%s (esperado %.3f ± %.3f, obtenido %.3f)" % [label, expected, tolerance, actual])
