## Un objeto del catálogo del Reino Plegado (documento de arte, páginas "Catálogo de
## objetos" y "Objetos raros"). Los datos viven en resources/items/<id>.tres; el
## comportamiento especial, si lo hay, en un ItemEffect (scripts/items/effects/).
class_name ItemData
extends Resource

## Tipos del documento ("Lo que tomamos de Isaac").
enum Kind { PASSIVE, ACTIVE, TRINKET, SEAL }
## Borde del ícono: papel (común), dorado (rara), rojo sello (única).
enum Rarity { COMMON, RARE, UNIQUE }

const KIND_NAMES: Dictionary[Kind, String] = {
	Kind.PASSIVE: "Pasivo", Kind.ACTIVE: "Activo", Kind.TRINKET: "Baratija", Kind.SEAL: "Sello de lacre",
}

@export var id: StringName = &""
@export var display_name: String = ""
## Frase corta que aparece al recogerlo.
@export var quote: String = ""
## Descripción exacta (solo para la sala sandbox y la documentación: en el juego el
## efecto se descubre jugando, como en Isaac).
@export_multiline var description: String = ""
@export var kind: Kind = Kind.PASSIVE
@export var rarity: Rarity = Rarity.COMMON
@export_range(0, 4) var quality: int = 1
## Familias de transformación: "copista", "encuadernado", "origamista".
@export var families: PackedStringArray = PackedStringArray()
@export var icon: Texture2D
## false = no sale en atriles (objetos de prueba).
@export var in_pool: bool = true

@export_group("Estadísticas")
@export var damage_add: float = 0.0
@export var damage_mult: float = 1.0
@export var fire_rate_add: float = 0.0
@export var range_add: float = 0.0
@export var shot_speed_add: float = 0.0
@export var move_speed_add: float = 0.0
@export var luck_add: int = 0
@export var masks_add: int = 0

@export_group("Comportamiento")
@export var shot_modifiers: Array[ProjectileModifier] = []
## Script que extiende ItemEffect (opcional).
@export var effect: Script
## Cargas de los activos (se recargan al limpiar salas).
@export var max_charges: int = 0


func make_effect() -> ItemEffect:
	if effect == null:
		return null
	var e := effect.new() as ItemEffect
	return e


func is_active() -> bool:
	return kind == Kind.ACTIVE


## Aplica las estadísticas del objeto (las sumas primero; los multiplicadores los
## aplica el inventario al final, como en Isaac).
func apply_stats(s: PlayerStats) -> void:
	s.damage += damage_add
	s.fire_rate += fire_rate_add
	s.range_tiles += range_add
	s.shot_speed += shot_speed_add
	s.move_speed += move_speed_add
	s.luck += luck_add
	s.masks += masks_add


func has_family(family: String) -> bool:
	return families.has(family)
