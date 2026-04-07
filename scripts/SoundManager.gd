extends Node
## Generates simple procedural tones — zero external assets.

var _players: Array[AudioStreamPlayer] = []

func _ready() -> void:
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

func _free_player() -> AudioStreamPlayer:
	for p in _players:
		if not p.playing:
			return p
	return _players[0]

func _make_tone(freq: float, dur: float, vol_db: float = -10.0) -> AudioStreamWAV:
	var sample_rate := 22050
	var n := int(sample_rate * dur)
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in n:
		var t := float(i) / sample_rate
		var env := clamp(1.0 - (t / dur), 0.0, 1.0)
		var s := sin(TAU * freq * t) * env * 0.6
		var v := int(clamp(s, -1.0, 1.0) * 32767)
		bytes[i * 2] = v & 0xff
		bytes[i * 2 + 1] = (v >> 8) & 0xff
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = bytes
	return stream

func play_click() -> void:
	_play(_make_tone(880.0, 0.08))

func play_explosion() -> void:
	_play(_make_tone(80.0, 0.5, -5.0))

func play_thud() -> void:
	_play(_make_tone(140.0, 0.12))

func _play(stream: AudioStreamWAV) -> void:
	if not SaveSystem.data["settings"].get("sfx", true):
		return
	var p := _free_player()
	p.stream = stream
	p.play()
