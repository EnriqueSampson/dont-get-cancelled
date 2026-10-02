class_name SoundBoard
extends Node

## Every sound the game makes. play("hit") fires the sound picked for that
## moment (a cue: see SoundLibrary.CUES); start_roll() and stop_roll() run
## the drumroll under a roll that could kill; music("music_show") changes
## the music, fading from one track to the next.
##
## What each cue sounds like is the game's pick (SoundLibrary) unless the
## player has picked another on the sound desk (GameSettings.sound_picks).
## A pick can be a file, one of a family of files, silence, or one of the
## sounds this node synthesises at start-up: the placeholders the game had
## before it had any audio files, kept as something to fall back on and
## compare against.

const SoundLibrary := preload("res://scripts/ui/sound_library.gd")
const GameSettings := preload("res://scripts/ui/game_settings.gd")

const MIX_RATE := 22050
const VOLUME_DB := -10.0
const VOICES := 8
const ROLL_STROKES_PER_SECOND := 22
## One track gives way to the next quickly: the new one is there at once,
## a little under its level, and the old one slips out from under it.
const MUSIC_IN_SECONDS := 0.35
const MUSIC_OUT_SECONDS := 0.8
const MUSIC_IN_FROM_DB := -14.0
## How far the music drops on a page for reading (the casting call).
const HUSH_DB := -9.0
## How far the music drops while the reel holds its breath.
const DUCK_DB := -14.0
const SILENT_DB := -60.0

## The board the game is using, for the places that have no other way to
## reach it: see cue().
static var current: SoundBoard

var _synth := {}
var _streams := {}
var _voices: Array[AudioStreamPlayer] = []
var _next_voice := 0
var _roll: AudioStreamPlayer
## Two music players, to fade between: the one playing, and the one fading out.
var _music: Array[AudioStreamPlayer] = []
## The volume slide each music player is in the middle of, if any.
var _fades := {}
var _music_cue := ""
var _music_sound := ""
var _ducked := false
var _hushed := false
var _rng := RandomNumberGenerator.new()


## Plays a cue on the game's board, if it has one. For panels that aren't
## handed the board.
static func cue(sound: String) -> void:
	if current != null and is_instance_valid(current):
		current.play(sound)


func _ready() -> void:
	_build()
	current = self


## Synthesises the placeholder sounds and makes the players. It runs when
## the board joins the tree, or the first time it is asked to play if that
## comes sooner.
func _build() -> void:
	if not _voices.is_empty():
		return
	_rng.seed = 1977
	_synth = {
		"tick": _stream(_tone(0.025, 1400.0, 1400.0, 120.0, 0.22, 0.6)),
		"click": _stream(_tone(0.03, 700.0, 500.0, 110.0, 0.3)),
		"hit": _stream(_mix(_tone(0.26, 150.0, 40.0, 14.0, 0.9), _noise(0.08, 0.002, 60.0, 0.5, 0.45))),
		"miss": _stream(_tone(0.32, 320.0, 140.0, 7.0, 0.35, 0.3)),
		"heal": _stream(_sequence([_tone(0.08, 659.0, 659.0, 12.0, 0.3), _tone(0.18, 880.0, 880.0, 10.0, 0.3)])),
		"gasp": _stream(_mix(_noise(0.8, 0.12, 5.0, 0.93, 0.5), _noise(0.6, 0.1, 7.0, 0.8, 0.18))),
		"death": _stream(_mix(_tone(1.0, 220.0, 45.0, 3.5, 0.55, 0.5), _noise(0.5, 0.005, 8.0, 0.85, 0.35))),
		"fanfare": _stream(_sequence([_tone(0.09, 523.0, 523.0, 10.0, 0.35, 0.4), _tone(0.09, 659.0, 659.0, 10.0, 0.35, 0.4), _tone(0.09, 784.0, 784.0, 10.0, 0.35, 0.4), _tone(0.42, 1047.0, 1047.0, 5.0, 0.4, 0.4)])),
		"roll": _stream(_drumroll(), true),
	}
	for index in range(VOICES):
		_voices.append(_player())
	_roll = _player()
	for index in range(2):
		var player := _player()
		player.volume_db = SILENT_DB
		_music.append(player)


func _exit_tree() -> void:
	if current == self:
		current = null


## The sound a cue plays: the player's pick if it still exists, else the
## game's.
static func pick(sound_cue: String) -> String:
	var chosen := str(GameSettings.sound_picks.get(sound_cue, ""))
	if not chosen.is_empty() and SoundLibrary.exists(chosen):
		return chosen
	return str(SoundLibrary.CUES[sound_cue]["pick"]) if SoundLibrary.CUES.has(sound_cue) else "none"


## Plays the sound picked for a cue. `pitch` raises or lowers it.
func play(sound_cue: String, pitch := 1.0) -> void:
	if not SoundLibrary.CUES.has(sound_cue):
		push_warning("SoundBoard: no cue called %s" % sound_cue)
		return
	audition(pick(sound_cue), float(SoundLibrary.CUES[sound_cue]["db"]), pitch)


## Plays one sound by name (see SoundLibrary), `db` louder or quieter than
## the rest.
func audition(sound: String, db := 0.0, pitch := 1.0) -> void:
	_build()
	var stream := _stream_for(sound)
	if stream == null:
		return
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = stream
	voice.pitch_scale = pitch
	voice.volume_db = VOLUME_DB + db
	voice.play()


## The stream for a sound: synthesised, or loaded from its file (one of
## them at random, for a family). null for silence.
func _stream_for(sound: String) -> AudioStream:
	if sound.begins_with("synth/"):
		return _synth.get(sound.trim_prefix("synth/"))
	var files := SoundLibrary.files(sound)
	if files.is_empty():
		return null
	var file := files[_rng.randi_range(0, files.size() - 1)]
	if not _streams.has(file):
		_streams[file] = load(file)
	return _streams[file]


func start_roll() -> void:
	_build()
	var stream := _stream_for(pick("roll"))
	_roll.stream = stream
	_roll.volume_db = VOLUME_DB + float(SoundLibrary.CUES["roll"]["db"])
	if stream != null:
		_roll.play()
	_duck(true)


func stop_roll() -> void:
	_build()
	_roll.stop()
	_duck(false)


## Changes the music to a music cue's track ("music_menu", "music_show",
## "music_shop"), or stops it with "". Asking for what is already playing
## does nothing.
func music(music_cue: String) -> void:
	_build()
	var sound := pick(music_cue) if not music_cue.is_empty() else "none"
	# A hush belongs to the page that asked for it, not to the next track.
	if music_cue != _music_cue:
		_hushed = false
	_music_cue = music_cue
	if sound == _music_sound:
		return
	_music_sound = sound
	# The player that was playing fades out; the other one fades in.
	_music.reverse()
	var incoming := _music[0]
	var outgoing := _music[1]
	_fade(outgoing, SILENT_DB, MUSIC_OUT_SECONDS, true)
	var files := SoundLibrary.files(sound)
	if files.is_empty():
		return
	var stream: AudioStream = load(files[0])
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	incoming.stream = stream
	incoming.volume_db = _music_db() + MUSIC_IN_FROM_DB
	incoming.play(float(SoundLibrary.CUES[music_cue].get("from", 0.0)))
	_fade(incoming, _music_db(), MUSIC_IN_SECONDS, false)


## Slides a music player's volume to `db`, in place of whatever slide it
## was in the middle of, and stops it at the end if asked.
func _fade(player: AudioStreamPlayer, db: float, seconds: float, then_stop: bool) -> void:
	if _fades.has(player) and (_fades[player] as Tween).is_valid():
		(_fades[player] as Tween).kill()
	var fade := create_tween()
	fade.tween_property(player, "volume_db", db, seconds)
	if then_stop:
		fade.tween_callback(player.stop)
	_fades[player] = fade


## Plays the music cue's current pick again from the settings: the sound
## desk calls it when the pick changes.
func refresh_music() -> void:
	var playing := _music_cue
	_music_sound = ""
	music(playing)


## How loud the music should be just now.
func _music_db() -> float:
	if _music_cue.is_empty():
		return SILENT_DB
	return VOLUME_DB + float(SoundLibrary.CUES[_music_cue]["db"]) + (DUCK_DB if _ducked else 0.0) + (HUSH_DB if _hushed else 0.0)


## Turns the music down for a page that wants reading, or back up. It
## lasts until it is turned off or the music changes.
func hush(down: bool) -> void:
	_build()
	_hushed = down
	if _music[0].playing:
		_fade(_music[0], _music_db(), 0.6, false)


## hush(), on the game's board if it has one: for panels.
static func hush_music(down: bool) -> void:
	if current != null and is_instance_valid(current):
		current.hush(down)


## Drops the music while a roll holds its breath, and brings it back.
func _duck(down: bool) -> void:
	_ducked = down
	if _music[0].playing:
		_fade(_music[0], _music_db(), 0.25, false)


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
