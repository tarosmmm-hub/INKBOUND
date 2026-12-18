## Nota al Pie: "Cada kunai suelta medio segundo después una copia pequeña que repite su
## vuelo." La copia hace ×0,4 de daño y no genera nuevas copias.
extends ItemEffect

const DELAY: float = 0.5
const DAMAGE_MULT: float = 0.4


func on_volley(spec: ShotSpec, _kunais: Array[Kunai]) -> void:
	if spec.has_tag("echo") or spec.has_tag("burst"):
		return
	var l := launcher()
	if l == null:
		return
	var echo := spec.duplicate_spec()
	echo.damage *= DAMAGE_MULT
	echo.scale *= 0.65
	echo.delay = DELAY
	echo.volley_id = 0
	echo.generation += 1
	echo.add_tag("echo")
	l.fire(echo)
