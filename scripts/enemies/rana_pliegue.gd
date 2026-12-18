## Rana de Pliegue (Bestiario, capítulo 1). Común, saltadora.
## "Salta en arcos cortos y escupe una bocanada de tinta al aterrizar."
## Aviso: "Se encoge y los pliegues de las patas se marcan" + ojos de luz (va a atacar).
class_name RanaPliegue
extends Enemy

enum State { SPAWN, IDLE, CROUCH, JUMP, LAND, RECOVER, DEAD }

## Cuadros del documento: (desplazamiento y, escala, rotación°, radio de sombra).
const FRAMES: Array[Array] = [
	[0.0, Vector2(1.0, 1.0), 0.0, 96.0],
	[6.0, Vector2(1.12, 0.82), 0.0, 92.0],
	[-40.0, Vector2(0.9, 1.15), -6.0, 72.0],
	[-70.0, Vector2(1.0, 1.0), -10.0, 54.0],
	[-30.0, Vector2(1.0, 1.0), 4.0, 78.0],
	[4.0, Vector2(1.15, 0.85), 0.0, 94.0],
]
const SPRITE_SCALE: float = 0.52

@export var crouch_time: float = 0.5
@export var jump_time: float = 0.55
@export var jump_range: float = 330.0
@export var idle_time_min: float = 0.5
@export var idle_time_max: float = 1.1
@export var recover_time: float = 0.55
@export var spit_count: int = 3
@export var spit_spread_degrees: float = 36.0
@export var spit_speed: float = 330.0
@export var ink_blob_scene: PackedScene

var state: State = State.SPAWN
var state_time: float = 0.0
var _state_duration: float = 0.0
var _jump_from: Vector2 = Vector2.ZERO
var _jump_to: Vector2 = Vector2.ZERO
var _height: float = 0.0
var _flip: bool = false
var _flash: float = 0.0
var _frames: Array[Texture2D] = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Registro de estados visitados (lo usan los tests de IA).
var visited: Array[State] = []

@onready var body: Node2D = $Body
@onready var sprite: Sprite2D = $Body/Sprite
@onready var shadow: Node2D = $Shadow


func _ready() -> void:
	super()
	rng.randomize()
	for i in 6:
		_frames.append(load("res://assets/enemies/rana_pliegue/rana_%d.svg" % (i + 1)) as Texture2D)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/paper_flash.gdshader")
	sprite.material = mat
	sprite.scale = Vector2.ONE * SPRITE_SCALE
	_enter(State.SPAWN, 0.45)


func _enter(s: State, duration: float = 0.0) -> void:
	state = s
	state_time = 0.0
	_state_duration = duration
	if not visited.has(s):
		visited.append(s)
	match s:
		State.CROUCH:
			AudioManager.play("frog_crouch", -6.0)
			var p := player()
			if p != null:
				_flip = p.global_position.x < global_position.x
		State.JUMP:
			_jump_from = global_position
			_jump_to = _pick_target()
			_flip = _jump_to.x < _jump_from.x
			contact.active = false
			AudioManager.play("frog_jump", -4.0)
		State.LAND:
			contact.active = true
			_height = 0.0
			AudioManager.play("frog_land", -4.0)
			FX.shake(0.12)
			_spit()
		State.IDLE, State.RECOVER:
			contact.active = true


func _pick_target() -> Vector2:
	var p := player()
	var aim := p.global_position if p != null else global_position
	# Apunta cerca del jugador pero no exactamente: deja espacio para esquivar.
	aim += Vector2(rng.randf_range(-70, 70), rng.randf_range(-50, 50))
	var to := aim - global_position
	if to.length() > jump_range:
		to = to.normalized() * jump_range
	var target := global_position + to
	var r := play_rect().grow(-50.0)
	return Vector2(clampf(target.x, r.position.x, r.end.x), clampf(target.y, r.position.y, r.end.y))


func _spit() -> void:
	if ink_blob_scene == null:
		return
	var p := player()
	if p == null:
		return
	AudioManager.play("frog_spit", -3.0)
	var dir := (p.global_position - global_position).normalized()
	for i in spit_count:
		var t := 0.0 if spit_count == 1 else float(i) / float(spit_count - 1) - 0.5
		var blob := ink_blob_scene.instantiate() as InkBlob
		get_parent().add_child(blob)
		blob.launch(global_position + dir * 30.0, dir.rotated(deg_to_rad(spit_spread_degrees) * t) * spit_speed)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	tick_status(delta)
	var kb := apply_knockback(delta)
	if is_stunned():
		# Atrapada por la red: queda en el suelo, sin avanzar su IA.
		if state == State.JUMP:
			_height = 0.0
		velocity = kb * 0.3
		move_and_slide()
		_update_visual(delta)
		return
	state_time += delta
	match state:
		State.SPAWN:
			velocity = Vector2.ZERO
			if state_time >= _state_duration:
				spawned = true
				_enter(State.IDLE, rng.randf_range(idle_time_min, idle_time_max))
		State.IDLE:
			velocity = kb
			if state_time >= _state_duration:
				_enter(State.CROUCH, crouch_time)
		State.CROUCH:
			velocity = kb * 0.5
			if state_time >= _state_duration:
				_enter(State.JUMP, jump_time)
		State.JUMP:
			var t := clampf(state_time / jump_time, 0.0, 1.0)
			var next := _jump_from.lerp(_jump_to, t)
			velocity = (next - global_position) / maxf(delta, 0.0001)
			_height = 4.0 * 70.0 * t * (1.0 - t)
			if t >= 1.0:
				_enter(State.LAND, 0.18)
		State.LAND:
			velocity = Vector2.ZERO
			if state_time >= _state_duration:
				_enter(State.RECOVER, recover_time)
		State.RECOVER:
			velocity = kb
			if state_time >= _state_duration:
				_enter(State.IDLE, rng.randf_range(idle_time_min, idle_time_max))
	move_and_slide()
	_update_visual(delta)


func _update_visual(delta: float) -> void:
	var frame := 0
	var breathe := 1.0
	match state:
		State.SPAWN:
			# Sube del charco de tinta, a cuadros.
			var k := floorf(clampf(state_time / _state_duration, 0.0, 1.0) * 6.0) / 6.0
			body.scale = Vector2(1.0, k)
		State.IDLE, State.RECOVER:
			frame = 0
			breathe = 1.0 + (0.03 if int(state_time * 6.0) % 2 == 0 else 0.0)
		State.CROUCH:
			frame = 1
		State.JUMP:
			var t := state_time / jump_time
			frame = 2 if t < 0.33 else (3 if t < 0.7 else 4)
		State.LAND:
			frame = 5
	if state != State.SPAWN:
		body.scale = Vector2.ONE
	var data: Array = FRAMES[frame]
	sprite.texture = _frames[frame]
	var sc: Vector2 = data[1]
	sprite.scale = Vector2(sc.x * SPRITE_SCALE * (-1.0 if _flip else 1.0), sc.y * SPRITE_SCALE * breathe)
	sprite.rotation = deg_to_rad(float(data[2])) * (-1.0 if _flip else 1.0)
	sprite.position = Vector2(0, -_height if state == State.JUMP else float(data[0]) * SPRITE_SCALE)
	shadow.scale = Vector2.ONE * (float(data[3]) / 96.0)
	# Aviso: ojos de luz y tinte frío durante la anticipación (parpadeo a 12 fps).
	var warn := 0.0
	if state == State.CROUCH:
		warn = 1.0 if int(state_time * 12.0) % 2 == 0 else 0.55
	_flash = maxf(0.0, _flash - delta * 14.0)
	var mat := sprite.material as ShaderMaterial
	mat.set_shader_parameter("warn", warn)
	mat.set_shader_parameter("flash", 1.0 if _flash > 0.5 else 0.0)
	z_index = 1 if state == State.JUMP else 0


func is_airborne() -> bool:
	return state == State.JUMP


func _on_hurt(_info: DamageInfo) -> void:
	_flash = 1.0


func _on_death(_info: DamageInfo) -> void:
	_enter(State.DEAD)
	velocity = Vector2.ZERO
	var tw := create_tween()
	sprite.texture = _frames[5]
	tw.tween_property(body, "scale", Vector2(1.3, 0.2), 0.12)
	tw.parallel().tween_property(self, "modulate:a", 0.0, 0.18).set_delay(0.06)
	tw.tween_callback(queue_free)
