## Estadísticas base de Nib (documento de arte, página "Combate").
## Las unidades del documento (estilo Isaac) se convierten a píxeles aquí.
class_name PlayerStats
extends Resource

const TILE: float = 120.0

@export_group("Documento")
## Vida en máscaras. Cada golpe quita media máscara.
@export var masks: int = 3
@export var damage: float = 3.5
## Kunais por segundo.
@export var fire_rate: float = 2.7
## Baldosas que recorre un kunai antes de caer.
@export var range_tiles: float = 6.5
## Multiplicador de velocidad del kunai.
@export var shot_speed: float = 1.0
## Multiplicador de velocidad de movimiento.
@export var move_speed: float = 1.0
@export var luck: int = 0

@export_group("Sensación")
@export var base_move_px: float = 470.0
@export var base_shot_px: float = 960.0
@export var acceleration: float = 3600.0
@export var friction: float = 4200.0
## Fracción de la velocidad de Nib que hereda el kunai.
@export var shot_inherit: float = 0.35
@export var invulnerability_after_hit: float = 1.0
@export var knockback_on_hit: float = 520.0

@export_group("Dash-charco")
@export var dash_distance_tiles: float = 2.3
@export var dash_duration: float = 0.2
@export var dash_cooldown: float = 0.75
## Ventana para recordar una pulsación de dash hecha un poco antes de que esté listo.
@export var dash_buffer: float = 0.12
## Tramo del dash en el que Nib es charco e invulnerable (cuadros 2 a 4 de 6).
@export var dash_invuln_start: float = 0.0
@export var dash_invuln_end: float = 0.2


func max_health_halves() -> int:
	return masks * 2


func move_px() -> float:
	return base_move_px * move_speed


func shot_px() -> float:
	return base_shot_px * shot_speed


func range_px() -> float:
	return range_tiles * TILE


func fire_interval() -> float:
	return 1.0 / maxf(0.1, fire_rate)


func dash_speed() -> float:
	return dash_distance_tiles * TILE / dash_duration
