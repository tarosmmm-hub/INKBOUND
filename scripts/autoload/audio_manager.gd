## Reproduce efectos de sonido con un pool de reproductores.
## Los sonidos se registran por nombre lógico; cambiar el archivo no toca el gameplay.
## Anti-fatiga (docs/AUDIO.md): cada nombre tiene variantes (`x.wav`, `x_2.wav`, `x_3.wav`)
## que se alternan sin repetir la anterior, con variación de tono, y un mismo sonido no se
## reproduce dos veces en menos de COOLDOWN_MS (evita que una ráfaga se apile en un zumbido).
## El volumen relativo entre sonidos viene ya mezclado en los archivos.
extends Node

const POOL_SIZE: int = 16
const MAX_VARIANTS: int = 3
const COOLDOWN_MS: int = 35
## Ganancia general: los archivos se masterizan bajos (pico -6 dB) para dejar margen.
const MASTER_GAIN_DB: float = 4.0
const SFX_DIR: String = "res://assets/_placeholder/audio/"
## Nombre lógico -> archivo. Los actuales son placeholders generados (ver tools/audio).
const SFX: Dictionary[String, String] = {
	"kunai_throw": "kunai_throw.wav",
	"kunai_hit": "kunai_hit.wav",
	"kunai_break": "kunai_break.wav",
	"dash": "dash.wav",
	"player_hurt": "player_hurt.wav",
	"player_death": "player_death.wav",
	"frog_crouch": "frog_crouch.wav",
	"frog_jump": "frog_jump.wav",
	"frog_land": "frog_land.wav",
	"frog_spit": "frog_spit.wav",
	"enemy_hurt": "enemy_hurt.wav",
	"enemy_death": "enemy_death.wav",
	"door_close": "door_close.wav",
	"door_open": "door_open.wav",
	"ink_spawn": "ink_spawn.wav",
	"item_pickup": "item_pickup.wav",
	"item_block": "item_block.wav",
	"item_burst": "item_burst.wav",
	"item_fire": "item_fire.wav",
	"item_boat": "item_boat.wav",
	"item_seal": "item_seal.wav",
	"item_empty": "item_empty.wav",
	"item_thread": "item_thread.wav",
	"kunai_merge": "kunai_merge.wav",
	"transform": "transform.wav",
	"treasure": "treasure.wav",
}

var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary[String, Array] = {}
var _last_variant: Dictionary[String, int] = {}
var _last_play_ms: Dictionary[String, int] = {}
var _next: int = 0
## Contador de peticiones por nombre (lo usan los tests para verificar eventos de sonido).
var play_counts: Dictionary[String, int] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = &"Master"
		add_child(p)
		_players.append(p)
	for key: String in SFX:
		var base: String = SFX[key].get_basename()
		var variants: Array = []
		for v in MAX_VARIANTS:
			var path := SFX_DIR + (base if v == 0 else "%s_%d" % [base, v + 1]) + ".wav"
			if ResourceLoader.exists(path):
				variants.append(load(path) as AudioStream)
		if not variants.is_empty():
			_streams[key] = variants


## Número de variantes cargadas para un nombre (0 si no existe).
func variant_count(sfx_name: String) -> int:
	return _streams.get(sfx_name, []).size()


func play(sfx_name: String, volume_db: float = 0.0, pitch_jitter: float = 0.06) -> void:
	play_counts[sfx_name] = play_counts.get(sfx_name, 0) + 1
	var variants: Array = _streams.get(sfx_name, [])
	if variants.is_empty():
		return
	var now := Time.get_ticks_msec()
	if now - _last_play_ms.get(sfx_name, -100000) < COOLDOWN_MS:
		return
	_last_play_ms[sfx_name] = now
	var idx := randi() % variants.size()
	if variants.size() > 1 and idx == _last_variant.get(sfx_name, -1):
		idx = (idx + 1 + randi() % (variants.size() - 1)) % variants.size()
	_last_variant[sfx_name] = idx
	var p := _players[_next]
	_next = (_next + 1) % POOL_SIZE
	p.stream = variants[idx]
	p.volume_db = volume_db + MASTER_GAIN_DB
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()
