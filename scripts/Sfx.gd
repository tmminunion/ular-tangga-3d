extends Node
# Sfx.gd — Synthesizer efek suara prosedural ringan (tanpa file audio eksternal).

var muted: bool = false
var _player: AudioStreamPlayer = null

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.volume_db = -8.0
	add_child(_player)

func _play_tones(freqs: Array[float], step_dur: float = 0.065) -> void:
	if muted or _player == null:
		return
	var sample_rate: int = 22050
	var total_samples: int = int(float(sample_rate) * step_dur * float(freqs.size()))
	if total_samples <= 0:
		return
	var pcm := PackedByteArray()
	pcm.resize(total_samples * 2)
	var per_step: int = maxi(1, total_samples / freqs.size())
	var phase: float = 0.0
	for i in range(total_samples):
		var fi: int = mini(freqs.size() - 1, i / per_step)
		var f: float = freqs[fi]
		var local_t: float = float(i % per_step) / float(per_step)
		var env: float = sin(local_t * PI)
		phase += TAU * f / float(sample_rate)
		var val: int = clampi(int(sin(phase) * env * 22000.0), -32767, 32767)
		pcm[i * 2] = val & 0xFF
		pcm[i * 2 + 1] = (val >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = pcm
	_player.stream = wav
	_player.play()

func play_click() -> void:
	_play_tones([660.0], 0.04)

func play_dice() -> void:
	_play_tones([320.0, 440.0, 380.0, 520.0], 0.045)

func play_hop() -> void:
	_play_tones([520.0, 680.0], 0.035)

func play_ladder() -> void:
	_play_tones([440.0, 554.0, 659.0, 880.0], 0.07)

func play_snake() -> void:
	_play_tones([580.0, 460.0, 340.0, 220.0], 0.085)

func play_win() -> void:
	_play_tones([523.0, 659.0, 784.0, 1046.0, 1046.0], 0.11)
