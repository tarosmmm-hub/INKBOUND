## Vela de Lectura (activo, 2 cargas): "Los enemigos cercanos arden 3 segundos."
extends ItemEffect

const RADIUS: float = 380.0
const BURN_SECONDS: float = 3.0
## Daño por tic (cada 0,5 s) relativo al daño de Nib: 6 tics × 0,45 = 2,7 golpes.
const TICK_RATIO: float = 0.45


func activate() -> bool:
	var n := nib()
	if n.state == Nib.State.DEAD:
		return false
	for e in living_enemies():
		if e.global_position.distance_to(n.global_position) <= RADIUS:
			e.burn(BURN_SECONDS, n.stats.damage * TICK_RATIO)
	RingPulse.spawn(n.get_tree().current_scene, n.global_position, RADIUS, Color(0.98, 0.78, 0.4, 0.8))
	AudioManager.play("item_fire", -2.0)
	FX.feedback(FX.Tier.SMALL)
	return true
