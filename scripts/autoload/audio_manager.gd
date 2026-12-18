## Reproduce efectos de sonido con un pool de reproductores y variación de tono.
## Los sonidos se registran por nombre lógico; cambiar el archivo no toca el gameplay.
extends Node

const POOL_SIZE: int = 16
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
}

var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary[String, AudioStream] = {}
var _next: int = 0
## Contador de reproducciones por nombre (lo usan los tests para verificar eventos de sonido).
var play_counts: Dictionary[String, int] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = &"Master"
		add_child(p)
		_players.append(p)
	for key: String in SFX:
		var path := SFX_DIR + SFX[key]
		if ResourceLoader.exists(path):
			_streams[key] = load(path) as AudioStream


func play(sfx_name: String, volume_db: float = 0.0, pitch_jitter: float = 0.06) -> void:
	play_counts[sfx_name] = play_counts.get(sfx_name, 0) + 1
	var stream: AudioStream = _streams.get(sfx_name)
	if stream == null:
		return
	var p := _players[_next]
	_next = (_next + 1) % POOL_SIZE
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()
