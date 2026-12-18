## Zona que causa daño por contacto a los Hurtbox con los que se solapa.
## Repite el golpe mientras dure el contacto; los i-frames del receptor evitan el spam.
class_name HitboxComponent
extends Area2D

@export var damage: float = 1.0
@export var knockback: float = 0.0
@export var active: bool = true

var _overlapping: Array[HurtboxComponent] = []


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


func _on_area_entered(area: Area2D) -> void:
	var hb := area as HurtboxComponent
	if hb != null and not _overlapping.has(hb):
		_overlapping.append(hb)


func _on_area_exited(area: Area2D) -> void:
	var hb := area as HurtboxComponent
	if hb != null:
		_overlapping.erase(hb)


func _physics_process(_delta: float) -> void:
	if not active:
		return
	for hb: HurtboxComponent in _overlapping.duplicate():
		if not is_instance_valid(hb):
			_overlapping.erase(hb)
			continue
		var dir := (hb.global_position - global_position).normalized()
		hb.receive(DamageInfo.make(damage, owner if owner != null else self, dir, knockback))
