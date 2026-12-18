## Dedal de Costurera: "Bloquea el primer golpe de cada sala."
extends ItemEffect

var used_this_room: bool = false
var _guard: Callable


func on_added() -> void:
	_guard = _block
	nib().health.guards.append(_guard)


func on_removed() -> void:
	nib().health.guards.erase(_guard)


func on_room_entered() -> void:
	used_this_room = false


func _block(_info: DamageInfo) -> bool:
	if used_this_room:
		return false
	used_this_room = true
	var n := nib()
	AudioManager.play("item_block", -2.0)
	InkFX.paper_burst(n.get_tree().current_scene, n.global_position + Vector2(0, -70), 6, InkFX.GLINT_GOLD)
	FX.feedback(FX.Tier.SMALL)
	Events.player_blocked_hit.emit("Dedal")
	return true
