## Barco de Papel (activo, 2 cargas): "+0,3 Velocidad. 3 s invulnerable sobre la tinta y
## más rápido." Durante 3 s Nib navega: invulnerable y con +0,3 de velocidad.
extends ItemEffect

const SECONDS: float = 3.0
const BUFF: ItemData = preload("res://resources/items/buffs/barco_papel_buff.tres")

var time_left: float = 0.0
var _boat: Sprite2D


func activate() -> bool:
	var n := nib()
	if n.state == Nib.State.DEAD or time_left > 0.0:
		return false
	time_left = SECONDS
	n.health.push_invulnerable()
	inventory.add_buff(&"barco_papel", BUFF, SECONDS)
	if _boat == null:
		_boat = Sprite2D.new()
		_boat.texture = item.icon
		_boat.scale = Vector2(0.62, 0.42)
		_boat.position = Vector2(0, -6)
		_boat.z_index = -1
		_boat.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		n.add_child(_boat)
	_boat.visible = true
	AudioManager.play("item_boat", -2.0)
	return true


func physics_process(delta: float) -> void:
	if time_left <= 0.0:
		return
	time_left -= delta
	if _boat != null:
		_boat.rotation = sin(time_left * 9.0) * 0.06
	if time_left <= 0.0:
		_end()


func _end() -> void:
	time_left = 0.0
	nib().health.pop_invulnerable()
	if _boat != null:
		_boat.visible = false


func on_removed() -> void:
	if time_left > 0.0:
		_end()
	if is_instance_valid(_boat):
		_boat.queue_free()
