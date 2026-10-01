class_name SoundBoard
extends Node

## Placeholder sounds for the roll, synthesised at start-up so the prototype
## ships no audio files. play("hit") fires a one-shot; start_roll() and
## stop_roll() run the drumroll under a roll that could kill.
##
## Sounds: "tick", "click", "hit", "miss", "heal", "gasp", "death", "fanfare".

const MIX_RATE := 22050
const VOLUME_DB := -10.0
const VOICES := 6
const ROLL_STROKES_PER_SECOND := 22

var _streams := {}
var _voices: Array[AudioStreamPlayer] = []
var _next_voice := 0
var _roll: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 1977
	_streams = {
		"tick": _stream(_tone(0.025, 1400.0, 1400.0, 120.0, 0.22, 0.6)),
		"click": _stream(_tone(0.03, 700.0, 500.0, 110.0, 0.3)),
		"hit": _stream(_mix(_tone(0.26, 150.0, 40.0, 14.0, 0.9), _noise(0.08, 0.002, 60.0, 0.5, 0.45))),
		"miss": _stream(_tone(0.32, 320.0, 140.0, 7.0, 0.35, 0.3)),
		"heal": _stream(_sequence([_tone(0.08, 659.0, 659.0, 12.0, 0.3), _tone(0.18, 880.0, 880.0, 10.0, 0.3)])),
		"gasp": _stream(_mix(_noise(0.8, 0.12, 5.0, 0.93, 0.5), _noise(0.6, 0.1, 7.0, 0.8, 0.18))),
		"death": _stream(_mix(_tone(1.0, 220.0, 45.0, 3.5, 0.55, 0.5), _noise(0.5, 0.005, 8.0, 0.85, 0.35))),
		"fanfare": _stream(_sequence([_tone(0.09, 523.0, 523.0, 10.0, 0.35, 0.4), _tone(0.09, 659.0, 659.0, 10.0, 0.35, 0.4), _tone(0.09, 784.0, 784.0, 10.0, 0.35, 0.4), _tone(0.42, 1047.0, 1047.0, 5.0, 0.4, 0.4)])),
	}
	for index in range(VOICES):
		_voices.append(_player())
	_roll = _player()
	_roll.stream = _stream(_drumroll(), true)


func play(sound: String, pitch := 1.0) -> void:
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = _streams[sound]
	voice.pitch_scale = pitch
	voice.play()


func start_roll() -> void:
	_roll.play()


func stop_roll() -> void:
	_roll.stop()


func _player() -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.volume_db = VOLUME_DB
	add_child(player)
	return player


## A fading tone that slides from `from_hz` to `to_hz`. Higher `decay` fades
## faster; `square` (0 to 1) hardens the sine toward a square wave.
func _tone(seconds: float, from_hz: float, to_hz: float, decay: float, gain: float, square := 0.0) -> PackedFloat32Array:
	var count := int(seconds * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(count)
	var phase := 0.0
	for index in range(count):
		phase += lerpf(from_hz, to_hz, index / float(count)) / MIX_RATE
		var wave := sin(phase * TAU)
		if square > 0.0:
			wave = lerpf(wave, signf(wave), square)
		out[index] = wave * gain * exp(-decay * index / MIX_RATE)
	return out


## Noise that swells over `attack` seconds and then fades. `smooth` (0 to 1)
## dulls it: low for a snare or a thud, high for a crowd.
func _noise(seconds: float, attack: float, decay: float, smooth: float, gain: float) -> PackedFloat32Array:
	var count := int(seconds * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(count)
	# Smoothing costs loudness; this puts it back.
	var makeup := 1.0 / sqrt((1.0 - smooth) / (1.0 + smooth))
	var held := 0.0
	for index in range(count):
		held = lerpf(_rng.randf_range(-1.0, 1.0), held, smooth)
		var time := index / float(MIX_RATE)
		var envelope := minf(1.0, time / attack) * exp(-decay * maxf(0.0, time - attack))
		out[index] = clampf(held * makeup, -1.0, 1.0) * gain * envelope
	return out


## A second of snare strokes that loops cleanly.
func _drumroll() -> PackedFloat32Array:
	var stroke := int(MIX_RATE / float(ROLL_STROKES_PER_SECOND))
	var out := PackedFloat32Array()
	out.resize(stroke * ROLL_STROKES_PER_SECOND)
	for index in range(out.size()):
		var since := (index % stroke) / float(MIX_RATE)
		out[index] = _rng.randf_range(-1.0, 1.0) * 0.4 * exp(-55.0 * since)
	return out


func _mix(first: PackedFloat32Array, second: PackedFloat32Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(maxi(first.size(), second.size()))
	for index in range(out.size()):
		out[index] = (first[index] if index < first.size() else 0.0) + (second[index] if index < second.size() else 0.0)
	return out


func _sequence(parts: Array[PackedFloat32Array]) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for part in parts:
		out.append_array(part)
	return out


func _stream(samples: PackedFloat32Array, loop := false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for index in range(samples.size()):
		data.encode_s16(index * 2, int(clampf(samples[index], -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.data = data
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = samples.size()
	return stream
