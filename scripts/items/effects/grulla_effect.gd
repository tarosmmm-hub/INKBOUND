## Grulla de la Suerte: "+1 Suerte. 10 % de esquivar un golpe."
## La suerte sube la probabilidad: +2,5 % por punto por encima de 1 (máximo 35 %).
extends ItemEffect

const BASE_CHANCE: float = 0.10
const PER_LUCK: float = 0.025
const MAX_CHANCE: float = 0.35

var _guard: Callable


func on_added() -> void:
	_guard = _dodge
	nib().health.guards.append(_guard)


func on_removed() -> void:
	nib().health.guards.erase(_guard)


func chance() -> float:
	return clampf(BASE_CHANCE + PER_LUCK * maxf(0.0, float(nib().stats.luck - 1)), BASE_CHANCE, MAX_CHANCE)


func _dodge(_info: DamageInfo) -> bool:
	if RunManager.combat_rng.randf() >= chance():
		return false
	var n := nib()
	AudioManager.play("item_block", -4.0, 0.2)
	InkFX.paper_burst(n.get_tree().current_scene, n.global_position + Vector2(0, -90), 5)
	Events.player_blocked_hit.emit("Grulla")
	return true
