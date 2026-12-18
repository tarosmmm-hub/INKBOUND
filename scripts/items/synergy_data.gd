## Par de objetos que se potencian (documento, "Pares que se potencian"). Si no tiene
## efecto propio, la sinergia surge sola de cómo se combinan los objetos y solo se anuncia.
class_name SynergyData
extends Resource

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var item_a: StringName = &""
@export var item_b: StringName = &""
@export var effect: Script


func make_effect() -> ItemEffect:
	return effect.new() as ItemEffect if effect != null else null


func matches(has: Callable) -> bool:
	return bool(has.call(item_a)) and bool(has.call(item_b))
