extends ColorRect

## The sound desk: a page that lists every moment the game makes a sound
## for (SoundLibrary.CUES), plays what is picked for each, and lets the
## player pick something else from that cue's banks. A pick is saved in the
## settings as it is made, and the game uses it from then on.
##
## It opens over the menu, which owns it.
##
## Loaded with `const SoundOverlay := preload(...)`: it has no class_name.

const SoundLibrary := preload("res://scripts/ui/sound_library.gd")
const GameSettings := preload("res://scripts/ui/game_settings.gd")

signal closed

const PAGE_WIDTH := 1120
## The music that was playing when the page opened, to go back to.
var _music_before := ""
var _rows: VBoxContainer


func _init() -> void:
	theme = BroadcastTheme.build()
	color = Color(0.03, 0.02, 0.06, 1.0)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 18)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	column.add_child(top)
	var heading := Label.new()
	heading.text = "THE SOUND DESK"
	BroadcastTheme.headline(heading, 34, BroadcastTheme.GOLD)
	top.add_child(heading)
	var about := Label.new()
	about.text = "A sound for every moment. Step through with ◀ and ▶ or pick from the list: each one plays as you land on it, and is saved."
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.add_theme_font_size_override("font_size", 13)
	about.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	top.add_child(about)
	top.add_child(_button("BACK TO THE GAME'S PICKS", 13, _reset_all))
	top.add_child(_button("DONE", 18, close))
	# The bar's width is always kept: a page that gains and loses a scrollbar
	# as its rows wrap can change its mind for ever.
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	column.add_child(scroll)
	_rows = VBoxContainer.new()
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 4)
	scroll.add_child(_rows)


func open() -> void:
	var board := SoundBoard.current
	_music_before = str(board.get("_music_cue")) if board != null else ""
	_build()
	visible = true


func close() -> void:
	if not visible:
		return
	visible = false
	if SoundBoard.current != null:
		SoundBoard.current.music(_music_before)
	closed.emit()


func _build() -> void:
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	for group in range(SoundLibrary.GROUPS.size()):
		var heading := Label.new()
		heading.text = SoundLibrary.GROUPS[group]
		BroadcastTheme.headline(heading, 20, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
		_rows.add_child(heading)
		for cue: String in SoundLibrary.CUES:
			if int(SoundLibrary.CUES[cue]["group"]) == group:
				_rows.add_child(_row(cue))


## One cue: what it is, the sound picked for it, and the ways to change it.
func _row(cue: String) -> Control:
	var data: Dictionary = SoundLibrary.CUES[cue]
	var options := SoundLibrary.options(cue)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var words := VBoxContainer.new()
	words.custom_minimum_size.x = 360
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 0)
	row.add_child(words)
	var title := Label.new()
	title.text = str(data["name"])
	title.add_theme_font_size_override("font_size", 16)
	words.add_child(title)
	var about := Label.new()
	about.text = str(data["about"])
	about.add_theme_font_size_override("font_size", 12)
	about.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	words.add_child(about)
	var list := OptionButton.new()
	list.custom_minimum_size.x = 400
	list.fit_to_longest_item = false
	list.clip_text = true
	list.focus_mode = Control.FOCUS_NONE
	list.add_theme_font_size_override("font_size", 13)
	var ours := str(data["pick"])
	for index in range(options.size()):
		var bank := options[index].get_slice("/", 0)
		var prefix := "%s:  " % SoundLibrary.BANKS[bank]["name"] if SoundLibrary.BANKS.has(bank) and (data["banks"] as Array).size() > 1 else ""
		list.add_item("%s%s%s" % [prefix, SoundLibrary.label(options[index]), "   ★" if options[index] == ours else ""])
	list.select(maxi(0, options.find(SoundBoard.pick(cue))))
	var choose := func(index: int) -> void:
		index = posmod(index, options.size())
		list.select(index)
		if options[index] == ours:
			GameSettings.sound_picks.erase(cue)
		else:
			GameSettings.sound_picks[cue] = options[index]
		GameSettings.save_settings()
		_hear(cue)
	list.item_selected.connect(choose)
	row.add_child(_button("◀", 14, func() -> void: choose.call(list.selected - 1)))
	row.add_child(list)
	row.add_child(_button("▶", 14, func() -> void: choose.call(list.selected + 1)))
	row.add_child(_button("PLAY", 13, func() -> void: _hear(cue)))
	var reset := _button("★", 13, func() -> void: choose.call(options.find(ours)))
	reset.tooltip_text = "Back to the game's pick: %s." % SoundLibrary.label(ours)
	row.add_child(reset)
	return row


## Plays a cue as the game would: a sound, the drumroll for a moment, or
## the music changing.
func _hear(cue: String) -> void:
	var board := SoundBoard.current
	if board == null:
		return
	if SoundLibrary.CUES[cue].get("music", false):
		board.music("")
		board.set("_music_sound", "?")
		board.music(cue)
	elif cue == "roll":
		board.start_roll()
		get_tree().create_timer(1.6).timeout.connect(board.stop_roll)
	else:
		board.play(cue)


func _reset_all() -> void:
	GameSettings.sound_picks.clear()
	GameSettings.save_settings()
	_build()


func _button(text: String, font_size: int, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", font_size)
	button.pressed.connect(action)
	return button
