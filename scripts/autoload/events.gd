## Bus de eventos globales de juego.
## Solo para eventos que interesan a varios sistemas lejanos (HUD, audio, estadísticas).
## La comunicación local entre nodos usa señales directas.
extends Node

signal player_spawned(player: Node2D)
signal player_damaged(current: int, maximum: int)
signal player_health_changed(current: int, maximum: int)
signal player_died
signal player_dashed
signal dash_cooldown_changed(ratio: float)
signal kunai_thrown(direction: Vector2)
signal enemy_killed(enemy: Node2D)
signal room_entered(room: Node)
signal room_locked(room: Node)
signal room_cleared(room: Node)
signal run_started(seed_value: int)
signal run_ended(victory: bool)
## Pisos: cada piso es una secuencia de salas (combate y una sala del tesoro).
signal floor_progress(floor_number: int, plan: Array, index: int)
signal treasure_room_entered(room: Node)
## Combate de kunais (los objetos y sinergias se enganchan aquí).
signal kunai_volley(spec: RefCounted, kunais: Array)
signal kunai_hit(kunai: Node2D, hurtbox: Node, info: DamageInfo)
signal kunai_finished(kunai: Node2D)
## Objetos (Fase 2).
signal item_picked(item: Resource)
signal item_dropped(item: Resource)
signal active_item_changed(item: Resource, charges: int, max_charges: int)
signal active_item_used(item: Resource)
signal trinket_changed(item: Resource)
signal seal_changed(item: Resource)
signal transformation_gained(transformation: Resource)
signal synergy_found(synergy: Resource)
signal player_blocked_hit(source: String)
