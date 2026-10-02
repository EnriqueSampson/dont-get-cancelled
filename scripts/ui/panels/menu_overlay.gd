extends ColorRect

## The title screen and the pause menu, one overlay in two modes.
##
## The title screen is where the game opens: a card for each save slot,
## saying what is in it, with CONTINUE or NEW GAME and a way to delete it.
## The pause menu comes up on Esc: resume, the handbook, sound, full screen,
## back to the title screen, quit.
##
## Loaded with `const MenuOverlay := preload(...)`: it has no class_name, so
## a fresh copy of the project needs no import step to find it.

const GameSettings := preload("res://scripts/ui/game_settings.gd")
const SoundOverlay := preload("res://scripts/ui/panels/sound_overlay.gd")

## The player picked a save slot: continue it, or start a new game in it.
signal slot_chosen(slot: int)
## The pause menu was closed.
signal resumed
## The player wants the title screen back.
signal title_requested
signal handbook_requested
signal quit_requested

const TITLE_COLOR := Color(0.03, 0.02, 0.06, 1.0)
const PAUSE_COLOR := Color(0.02, 0.01, 0.04, 0.86)

## Whether the title screen is showing (as against the pause menu).
var title := true
var _folder := ""
var _last_slot := 0
## The slot waiting on "really delete?", or 0.
var _deleting := 0
## What the pause menu warns about before going back to the title screen.
var _pause_warning := ""
var _center: CenterContainer
var _box: VBoxContainer
## The sound desk, which opens over the menu.
var _sound_desk: ColorRect


func _init() -> void:
	theme = BroadcastTheme.build()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_center = CenterContainer.new()
	_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_center)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 14)
	_center.add_child(_box)
	_sound_desk = SoundOverlay.new()
	add_child(_sound_desk)
	# Whatever closes the menu closes the sound desk with it.
	visibility_changed.connect(func() -> void:
		if not visible:
			_sound_desk.call("close"))


## Opens the title screen on the save slots in `folder`. `last_slot` is the
## one played most recently (0 for none): its card is marked.
func show_title(folder: String, last_slot: int) -> void:
	title = true
	_folder = folder
	_last_slot = last_slot
	_deleting = 0
	color = TITLE_COLOR
	_build_title()
	_open()


## Opens the pause menu. `warning` is what going back to the title screen
## would cost, or "" if nothing.
func show_pause(warning: String) -> void:
	title = false
	_pause_warning = warning
	color = PAUSE_COLOR
	_build_pause()
	_open()


## Shows the menu. If it was already showing in its other mode, whoever
## watches its visibility is told anyway: the mode changed under them.
func _open() -> void:
	if visible:
		visibility_changed.emit()
	visible = true


func _build_title() -> void:
	_clear()
	var heading := Label.new()
	heading.text = "DON'T GET CANCELLED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BroadcastTheme.headline(heading, 84, BroadcastTheme.GOLD)
	_box.add_child(heading)
	var tagline := Label.new()
	tagline.text = "Hurt them for ratings. Keep them alive for next week."
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 18)
	tagline.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	_box.add_child(tagline)
	var gap := Control.new()
	gap.custom_minimum_size.y = 18
	_box.add_child(gap)
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 16)
	slots.alignment = BoxContainer.ALIGNMENT_CENTER
	_box.add_child(slots)
	for slot in range(1, Profile.SLOTS + 1):
		slots.add_child(_slot_card(slot))
	var saved := Label.new()
	saved.text = "The game saves by itself: after every purchase, and as each episode starts."
	saved.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	saved.add_theme_font_size_override("font_size", 13)
	saved.add_theme_color_override("font_color", BroadcastTheme.MUTED.darkened(0.15))
	_box.add_child(saved)
	_box.add_child(_options_row(false))
	var version := Label.new()
	version.text = "version %s" % ProjectSettings.get_setting("application/config/version", "")
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_font_size_override("font_size", 12)
	version.add_theme_color_override("font_color", BroadcastTheme.MUTED.darkened(0.3))
	_box.add_child(version)


## One save slot: what is in it, and what can be done with it.
func _slot_card(slot: int) -> Control:
	var summary := Profile.slot_summary(_folder, slot)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(330, 250)
	var style := BroadcastTheme.panel_style(16)
	if slot == _last_slot and not summary.is_empty():
		style.border_color = BroadcastTheme.GOLD
	panel.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "SAVE %d%s" % [slot, "  ·  LAST PLAYED" if slot == _last_slot and not summary.is_empty() else ""]
	BroadcastTheme.headline(heading, 24, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
	column.add_child(heading)
	var about := Label.new()
	about.size_flags_vertical = Control.SIZE_EXPAND_FILL
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.add_theme_font_size_override("font_size", 15)
	column.add_child(about)
	if summary.is_empty():
		about.text = "Empty.\n\nA new showrunner, a new desk, a hundred contestants who haven't read the waiver."
		about.add_theme_color_override("font_color", BroadcastTheme.MUTED)
		column.add_child(_button("NEW GAME ▶", 22, func() -> void: slot_chosen.emit(slot)))
		return panel
	about.text = describe(summary)
	if _deleting == slot:
		var sure := Label.new()
		sure.text = "Delete this save for good?"
		sure.add_theme_color_override("font_color", BroadcastTheme.DANGER)
		column.add_child(sure)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		column.add_child(row)
		row.add_child(_button("YES, DELETE IT", 15, func() -> void:
			Profile.delete_slot(_folder, slot)
			_deleting = 0
			_build_title()))
		row.add_child(_button("KEEP IT", 15, func() -> void:
			_deleting = 0
			_build_title()))
		return panel
	column.add_child(_button("CONTINUE ▶", 22, func() -> void: slot_chosen.emit(slot)))
	var remove := _button("DELETE THIS SAVE", 12, func() -> void:
		_deleting = slot
		_build_title())
	remove.size_flags_horizontal = Control.SIZE_SHRINK_END
	column.add_child(remove)
	return panel


## A save slot's summary (Profile.slot_summary) in a few lines.
static func describe(summary: Dictionary) -> String:
	var seasons := int(summary["seasons"])
	var lines := PackedStringArray()
	lines.append("%d season%s aired, %d renewed" % [seasons, "" if seasons == 1 else "s", int(summary["renewals"])] if seasons > 0 else "No season aired yet")
	lines.append("%d royalties  ·  %d of %d nodes owned" % [int(summary["royalties"]), int(summary["nodes"]), int(summary["nodes_total"])])
	if not str(summary["in_progress"]).is_empty():
		lines.append("Under way: %s" % summary["in_progress"])
	for ending: String in summary["endings"]:
		lines.append("Ending reached: %s" % ending)
	lines.append("Last played %s" % when(int(summary["played_at"])))
	return "\n".join(lines)


## A Unix time as local date and time: "1 October 2026, 13:10".
static func when(unix_time: int) -> String:
	const MONTHS: Array[String] = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
	var bias := int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var date := Time.get_datetime_dict_from_unix_time(unix_time + bias)
	return "%d %s %d, %02d:%02d" % [int(date["day"]), MONTHS[int(date["month"]) - 1], int(date["year"]), int(date["hour"]), int(date["minute"])]


func _build_pause() -> void:
	_clear()
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 0)
	_box.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BroadcastTheme.headline(heading, 44, BroadcastTheme.GOLD)
	column.add_child(heading)
	column.add_child(_button("RESUME ▶", 24, _resume))
	column.add_child(_button("HANDBOOK", 18, func() -> void: handbook_requested.emit()))
	column.add_child(_options_row(true))
	if not _pause_warning.is_empty():
		var warning := Label.new()
		warning.text = _pause_warning
		warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		warning.add_theme_font_size_override("font_size", 13)
		warning.add_theme_color_override("font_color", BroadcastTheme.MUTED)
		column.add_child(warning)
	column.add_child(_button("SAVE AND GO TO THE TITLE SCREEN", 18, func() -> void: title_requested.emit()))
	column.add_child(_button("SAVE AND QUIT", 18, func() -> void: quit_requested.emit()))


## Sound and full screen, and on the title screen the handbook and quit.
func _options_row(paused: bool) -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	if not paused:
		row.add_child(_button("HANDBOOK", 15, func() -> void: handbook_requested.emit()))
	var sound := _button(GameSettings.volume_label(), 15, Callable())
	sound.pressed.connect(func() -> void:
		GameSettings.cycle_volume()
		sound.text = GameSettings.volume_label())
	row.add_child(sound)
	var screen := _button(_fullscreen_label(), 15, Callable())
	screen.pressed.connect(func() -> void:
		GameSettings.toggle_fullscreen()
		screen.text = _fullscreen_label())
	row.add_child(screen)
	var stage := _button(GameSettings.stage_label(), 15, Callable())
	stage.pressed.connect(func() -> void:
		GameSettings.toggle_stage()
		stage.text = GameSettings.stage_label())
	row.add_child(stage)
	row.add_child(_button("SOUND DESK", 15, func() -> void: _sound_desk.call("open")))
	if not paused:
		row.add_child(_button("QUIT", 15, func() -> void: quit_requested.emit()))
	return row


func _fullscreen_label() -> String:
	return "FULL SCREEN: %s" % ("ON" if GameSettings.fullscreen else "OFF")


func _resume() -> void:
	visible = false
	resumed.emit()


func _button(text: String, font_size: int, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", font_size)
	if font_size >= 20:
		button.custom_minimum_size.y = 50
	if action.is_valid():
		button.pressed.connect(action)
	return button


func _clear() -> void:
	for child in _box.get_children():
		_box.remove_child(child)
		child.queue_free()
