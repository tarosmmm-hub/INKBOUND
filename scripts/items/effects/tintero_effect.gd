## Tintero de Bolsillo (activo, 3 cargas): "Lanza 8 kunais en todas direcciones."
## Cada kunai pasa por la tubería (hereda los modificadores de los demás objetos).
extends ItemEffect


func activate() -> bool:
	var l := launcher()
	var n := nib()
	if l == null or n.state == Nib.State.DEAD:
		return false
	for i in 8:
		var dir := Vector2.RIGHT.rotated(TAU * float(i) / 8.0)
		var spec := n.make_shot_spec(dir)
		spec.inherited_velocity = Vector2.ZERO
		spec.add_tag("burst")
		l.fire(spec)
	InkFX.splash(n.get_tree().current_scene, n.global_position, Vector2.UP, InkFX.Kind.ALLY, 1.6)
	AudioManager.play("item_burst", -2.0)
	FX.feedback(FX.Tier.MEDIUM)
	return true
