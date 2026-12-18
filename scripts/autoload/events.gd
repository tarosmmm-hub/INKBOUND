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
