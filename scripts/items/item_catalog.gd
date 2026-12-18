## Carga el catálogo de objetos, transformaciones y sinergias desde resources/.
## ResourceLoader.list_directory funciona también en exportaciones (archivos .remap).
class_name ItemCatalog
extends RefCounted

const ITEMS_DIR: String = "res://resources/items/"
const TRANSFORMATIONS_DIR: String = "res://resources/transformations/"
const SYNERGIES_DIR: String = "res://resources/synergies/"
const FAMILIES: PackedStringArray = ["copista", "encuadernado", "origamista"]

static var _items: Array[ItemData] = []
static var _transformations: Array[TransformationData] = []
static var _synergies: Array[SynergyData] = []


static func _load_dir(dir: String) -> Array[Resource]:
	var out: Array[Resource] = []
	var files := Array(ResourceLoader.list_directory(dir))
	files.sort()
	for f: String in files:
		if f.get_extension() == "tres":
			var r := load(dir + f)
			if r != null:
				out.append(r)
	return out


static func items() -> Array[ItemData]:
	if _items.is_empty():
		for r in _load_dir(ITEMS_DIR):
			_items.append(r as ItemData)
	return _items


static func transformations() -> Array[TransformationData]:
	if _transformations.is_empty():
		for r in _load_dir(TRANSFORMATIONS_DIR):
			_transformations.append(r as TransformationData)
	return _transformations


static func synergies() -> Array[SynergyData]:
	if _synergies.is_empty():
		for r in _load_dir(SYNERGIES_DIR):
			_synergies.append(r as SynergyData)
	return _synergies


static func get_item(item_id: StringName) -> ItemData:
	for it in items():
		if it.id == item_id:
			return it
	return null


## Saca un objeto al azar del pool (sin repetir los que ya se tienen ni los excluidos).
## Determinista con el rng de la expedición.
static func draw(rng: RandomNumberGenerator, exclude: Array[StringName]) -> ItemData:
	var pool: Array[ItemData] = []
	for it in items():
		if it.in_pool and not exclude.has(it.id):
			pool.append(it)
	if pool.is_empty():
		return null
	return pool[rng.randi() % pool.size()]
