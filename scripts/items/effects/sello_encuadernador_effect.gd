## Sello del Encuadernador: "Los kunais marcan: el marcado recibe doble daño."
## El primer golpe marca (4 s, se renueva con cada golpe); los siguientes hacen el doble.
extends ItemEffect

const MARK_TIME: float = 4.0


func on_kunai_hit(kunai: Kunai, hurtbox: HurtboxComponent, _info: DamageInfo) -> void:
	if not kunai.has_tag("mark"):
		return
	var e := hurtbox.get_parent() as Enemy
	if e != null:
		e.mark(MARK_TIME)
