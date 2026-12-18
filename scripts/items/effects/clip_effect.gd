## Clip Oxidado (baratija): "Si dos de tus kunais se tocan en el aire, se juntan en uno
## grande con el daño sumado." Los kunais de la misma ráfaga no se juntan al salir.
## Con la Rana de Bolsillo (sinergia "Kunais gigantes") rebotan, chocan y crecen más.
extends ItemEffect

const MAX_SIZE: float = 3.0
var merges: int = 0


func physics_process(_delta: float) -> void:
	var l := launcher()
	if l == null or l.active.size() < 2:
		return
	var giant := inventory.has_synergy(&"kunais_gigantes")
	var list := l.active.duplicate()
	for i in list.size():
		var a := list[i] as Kunai
		if not a.active:
			continue
		for j in range(i + 1, list.size()):
			var b := list[j] as Kunai
			if not b.active:
				continue
			var same := a.volley_id == b.volley_id
			if same and not (giant and (a.bounced > 0 or b.bounced > 0)):
				continue
			if a.global_position.distance_to(b.global_position) > a.radius() + b.radius():
				continue
			_merge(a, b, giant)
			break


func _merge(a: Kunai, b: Kunai, giant: bool) -> void:
	var keep := a if a.damage >= b.damage else b
	var other := b if keep == a else a
	keep.damage += other.damage
	keep.set_size(minf(MAX_SIZE, keep.size * (1.6 if giant else 1.3)))
	keep.pierce_left = maxi(keep.pierce_left, other.pierce_left)
	keep.bounces_left = maxi(keep.bounces_left, other.bounces_left) + (1 if giant else 0)
	keep.travelled = minf(keep.travelled, other.travelled)
	keep.velocity = (keep.velocity + other.velocity * 0.5).normalized() * keep.velocity.length()
	other.retire(Kunai.End.MERGED)
	merges += 1
	InkFX.splash(keep.get_tree().current_scene, keep.global_position, keep.velocity.normalized(), InkFX.Kind.ALLY, 0.5)
	AudioManager.play("kunai_merge", -4.0)
