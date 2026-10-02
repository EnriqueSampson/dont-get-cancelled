extends RefCounted

## What the player has set, kept across launches in one small file: the
## volume, whether the window is full screen, and the save slot they last
## played. Loaded with `const GameSettings := preload(...)` where it is
## used: it has no class_name, so a new copy of the project needs no
## import step to find it.

const VOLUME_STEPS: Array[float] = [1.0, 0.6, 0.3, 0.0]

## Where the settings are kept. Empty keeps them in memory only (the tests).
static var path := "user://settings.json"
static var volume := 1.0
static var fullscreen := false
static var last_slot := 0
## Whether a room that has a 3D set shows it behind the contestants, or
## the drawn room.
static var stage_3d := true
## The sounds the player has picked on the sound desk, by cue (see
## SoundLibrary): {cue: sound}. A cue that isn't here plays the game's pick.
static var sound_picks := {}


static func load_settings() -> void:
	if path.is_empty() or not FileAccess.file_exists(path):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return
	var data: Dictionary = parsed
	volume = clampf(float(data.get("volume", 1.0)), 0.0, 1.0)
	fullscreen = bool(data.get("fullscreen", false))
	last_slot = int(data.get("last_slot", 0))
	stage_3d = bool(data.get("stage_3d", true))
	var picks: Variant = data.get("sound_picks", {})
	sound_picks = picks if picks is Dictionary else {}


static func save_settings() -> void:
	if path.is_empty():
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"volume": volume, "fullscreen": fullscreen, "last_slot": last_slot, "stage_3d": stage_3d, "sound_picks": sound_picks}, "\t"))


## Makes the volume and the window match the settings. It leaves the window
## alone where there isn't one (the tests) or the game is embedded in the
## editor.
static func apply() -> void:
	AudioServer.set_bus_mute(0, volume <= 0.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.001)))
	if DisplayServer.get_name() == "headless" or Engine.is_embedded_in_editor():
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode and (fullscreen or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN):
		DisplayServer.window_set_mode(mode)


## Steps the volume down through VOLUME_STEPS and back to full.
static func cycle_volume() -> void:
	var step := 0
	for index in range(VOLUME_STEPS.size()):
		if is_equal_approx(VOLUME_STEPS[index], volume):
			step = index
	volume = VOLUME_STEPS[(step + 1) % VOLUME_STEPS.size()]
	apply()
	save_settings()


static func toggle_fullscreen() -> void:
	fullscreen = not fullscreen
	apply()
	save_settings()


static func toggle_stage() -> void:
	stage_3d = not stage_3d
	save_settings()


static func stage_label() -> String:
	return "ROOMS: %s" % ("3D" if stage_3d else "DRAWN")


static func volume_label() -> String:
	return "SOUND: OFF" if volume <= 0.0 else "SOUND: %d%%" % roundi(volume * 100.0)
