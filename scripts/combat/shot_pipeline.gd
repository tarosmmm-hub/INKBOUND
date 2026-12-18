## Aplica una lista de ProjectileModifier a un ShotSpec en orden de prioridad estable.
class_name ShotPipeline
extends RefCounted

const MAX_GENERATION: int = 2

var modifiers: Array[ProjectileModifier] = []


func add(mod: ProjectileModifier) -> void:
	modifiers.append(mod)
	_sort()


func remove(mod: ProjectileModifier) -> void:
	modifiers.erase(mod)


func clear() -> void:
	modifiers.clear()


func _sort() -> void:
	# Orden estable por prioridad y luego por id para que sea determinista.
	modifiers.sort_custom(func(a: ProjectileModifier, b: ProjectileModifier) -> bool:
		if a.priority == b.priority:
			return String(a.id) < String(b.id)
		return a.priority < b.priority)


func build(base: ShotSpec) -> ShotSpec:
	var spec := base.duplicate_spec()
	if spec.generation > MAX_GENERATION:
		spec.count = 0
		return spec
	for m in modifiers:
		m.apply(spec)
	return spec
