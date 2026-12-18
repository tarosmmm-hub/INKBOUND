## Transformación (documento, página "Sinergias"): juntar 3 objetos de la misma familia
## cambia el aspecto de Nib y le da un poder. No se pierde aunque se suelte un objeto.
class_name TransformationData
extends Resource

@export var id: StringName = &""
@export var display_name: String = ""
@export var quote: String = ""
@export_multiline var description: String = ""
## Familia de objetos que cuenta ("copista", "encuadernado", "origamista").
@export var family: String = ""
@export var required: int = 3
@export var effect: Script


func make_effect() -> ItemEffect:
	return effect.new() as ItemEffect if effect != null else null
