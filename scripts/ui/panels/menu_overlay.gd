extends ColorRect

## The title screen and the pause menu, one overlay in two modes.
##
## The title screen is where the game opens. Its front page is the game's
## name over a line-up of contestants and a short menu: continue the save
## last played, start a new game, load one, settings, the handbook, the
## credits, quit. New game and load game lead to the save slots (a card for
## each, saying what is in it); settings and credits are pages of their
## own. Esc, or BACK, returns to the front page.
## The pause menu comes up on Esc: resume, the handbook, sound, full screen,
## back to the title screen, quit.
##
## Loaded with `const MenuOverlay := preload(...)`: it has no class_name, so
## a fresh copy of the project needs no import step to find it.

const GameSettings := preload("res://scripts/ui/game_settings.gd")
const SoundOverlay := preload("res://scripts/ui/panels/sound_overlay.gd")

## The player picked a save slot: continue it, or start a new game in it.
signal slot_chosen(slot: int)
## A new game's choice of show: "standard" (the group) or the One-Man
## Show's format (Content.Solo.FORMAT).
signal show_chosen(format_id: String)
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
## Which of the title screen's pages is up: "main", "new" (the save slots,
## to start a game in), "load" (the save slots, to carry one on),
## "settings" or "credits".
var _page := "main"
var _backdrop: StudioBackdrop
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
	# The studio's lights behind the title screen; the pause menu is plain.
	_backdrop = StudioBackdrop.new()
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop.modulate = Color(1, 1, 1, 0.55)
	add_child(_backdrop)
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
	_page = "main"
	color = TITLE_COLOR
	_backdrop.visible = true
	_build_title()
	_open()


## Opens the pause menu. `warning` is what going back to the title screen
## would cost, or "" if nothing.
func show_pause(warning: String) -> void:
	title = false
	_page = "main"
	_pause_warning = warning
	color = PAUSE_COLOR
	_backdrop.visible = false
	_build_pause()
	_open()


## Shows the menu. If it was already showing in its other mode, whoever
## watches its visibility is told anyway: the mode changed under them.
func _open() -> void:
	if visible:
		visibility_changed.emit()
	visible = true


## Whether any save slot has something in it.
func _any_save() -> bool:
	for slot in range(1, Profile.SLOTS + 1):
		if not Profile.slot_summary(_folder, slot).is_empty():
			return true
	return false


## Goes to one of the title screen's pages.
func _show_page(page: String) -> void:
	_page = page
	_deleting = 0
	_build_title()


## Backs out of a page of the title screen to its front page. Returns
## whether there was anything to back out of.
func back() -> bool:
	if not title:
		# The pause menu has one page of its own: the controls.
		if _page != "controls":
			return false
		_page = "main"
		_build_pause()
		return true
	if _page == "main":
		return false
	_show_page("settings" if _page == "controls" else "main")
	return true


## Builds whichever page of the title screen is up.
func _build_title() -> void:
	_clear()
	match _page:
		"new", "load":
			_build_slots()
		"settings":
			_build_settings()
		"credits":
			_build_credits()
		"controls":
			_build_controls()
		"show":
			_build_show_choice()
		_:
			_build_front()


## The front page: the name, the line-up, and the menu.
func _build_front() -> void:
	var heading := Label.new()
	heading.text = "DON'T GET CANCELLED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BroadcastTheme.headline(heading, 92, BroadcastTheme.GOLD)
	_box.add_child(heading)
	var tagline := Label.new()
	tagline.text = "Hurt them for ratings. Keep them alive for next week."
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 18)
	tagline.add_theme_color_override("font_color", BroadcastTheme.TEXT.darkened(0.2))
	_box.add_child(tagline)
	_box.add_child(LineUp.new())
	var menu := VBoxContainer.new()
	menu.custom_minimum_size.x = 380
	menu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu.add_theme_constant_override("separation", 8)
	_box.add_child(menu)
	# The save last played is one click away.
	var last := Profile.slot_summary(_folder, _last_slot) if _last_slot > 0 else {}
	if not last.is_empty():
		var resume := _button("CONTINUE ▶", 26, func() -> void: slot_chosen.emit(_last_slot))
		resume.custom_minimum_size.y = 58
		menu.add_child(resume)
		var which := Label.new()
		var seasons := int(last["seasons"])
		which.text = "Save %d  ·  %s" % [_last_slot, str(last["in_progress"]) if not str(last["in_progress"]).is_empty() else ("%d season%s aired" % [seasons, "" if seasons == 1 else "s"] if seasons > 0 else "no season aired yet")]
		which.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		which.add_theme_font_size_override("font_size", 13)
		which.add_theme_color_override("font_color", BroadcastTheme.MUTED)
		menu.add_child(which)
	menu.add_child(_button("NEW GAME", 22, _show_page.bind("new")))
	if _any_save():
		menu.add_child(_button("LOAD GAME", 22, _show_page.bind("load")))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	menu.add_child(row)
	for entry: Array in [["SETTINGS", _show_page.bind("settings")], ["HANDBOOK", func() -> void: handbook_requested.emit()], ["CREDITS", _show_page.bind("credits")]]:
		var small := _button(str(entry[0]), 16, entry[1])
		small.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		small.custom_minimum_size.y = 40
		row.add_child(small)
	menu.add_child(_button("QUIT", 16, func() -> void: quit_requested.emit()))
	var version := Label.new()
	version.text = "version %s" % ProjectSettings.get_setting("application/config/version", "")
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_font_size_override("font_size", 12)
	version.add_theme_color_override("font_color", BroadcastTheme.MUTED.darkened(0.2))
	_box.add_child(version)


## A new game asks which show to make first: both are in the build, so a
## playtester can try either. Each teaches itself the first time.
func ask_show() -> void:
	title = true
	_page = "show"
	_build_title()
	_open()


func _build_show_choice() -> void:
	_page_heading("WHICH SHOW?", "Two shows are on the air. You can make the other one later, from the Network.")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_box.add_child(row)
	for entry: Array in [["standard", "THE STANDARD SEASON", "A hundred contestants, three of them yours. Hurt them for ratings; keep them alive for next week."], [Content.Solo.FORMAT, "THE ONE-MAN SHOW", "One contestant, the same man every season, played on his body and his nerve. He has a will of his own, and he remembers. (A prototype.)"]]:
		var card := VBoxContainer.new()
		card.custom_minimum_size.x = 360
		card.add_theme_constant_override("separation", 8)
		row.add_child(card)
		var pick := _button(str(entry[1]) + "  ▶", 24, func() -> void:
			visible = false
			show_chosen.emit(str(entry[0])))
		pick.custom_minimum_size.y = 70
		card.add_child(pick)
		var about := Label.new()
		about.text = str(entry[2])
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		about.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		about.add_theme_font_size_override("font_size", 15)
		about.add_theme_color_override("font_color", BroadcastTheme.TEXT.darkened(0.15))
		card.add_child(about)


## A page's name across the top, and under it what the page is for.
func _page_heading(text: String, about: String) -> void:
	var heading := Label.new()
	heading.text = text
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BroadcastTheme.headline(heading, 48, BroadcastTheme.GOLD)
	_box.add_child(heading)
	if about.is_empty():
		return
	var words := Label.new()
	words.text = about
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.add_theme_font_size_override("font_size", 15)
	words.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	_box.add_child(words)


## The way back to the front page, at the foot of every other page.
func _back_button() -> void:
	var button := _button("◀  BACK", 18, func() -> void: back())
	button.custom_minimum_size = Vector2(220, 46)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(button)


## The save slots, to start a new game in ("new") or to carry one on
## ("load").
func _build_slots() -> void:
	var fresh := _page == "new"
	var room := false
	for slot in range(1, Profile.SLOTS + 1):
		room = room or Profile.slot_summary(_folder, slot).is_empty()
	if fresh:
		_page_heading("NEW GAME", "Pick an empty slot to start in." if room else "Every slot is in use. Delete a save to make room for a new game.")
	else:
		_page_heading("LOAD GAME", "Pick a save to carry on with.")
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
	_back_button()


## Sound, the window and the rooms. Each is a button that says how it is
## set, and changes it.
func _build_settings() -> void:
	_page_heading("SETTINGS", "")
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 520
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var setting := func(about: String, label: Callable, change: Callable) -> void:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		column.add_child(row)
		var words := Label.new()
		words.text = about
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_theme_font_size_override("font_size", 14)
		words.add_theme_color_override("font_color", BroadcastTheme.MUTED)
		row.add_child(words)
		var button := _button(str(label.call()), 16, Callable())
		button.custom_minimum_size = Vector2(210, 40)
		button.pressed.connect(func() -> void:
			change.call()
			button.text = str(label.call()))
		row.add_child(button)
	setting.call("How loud everything is.", GameSettings.volume_label, GameSettings.cycle_volume)
	setting.call("The window, or the whole screen.", _fullscreen_label, GameSettings.toggle_fullscreen)
	setting.call("The rooms behind the contestants: 3D sets, or the lighter drawn ones.", GameSettings.stage_label, GameSettings.toggle_stage)
	setting.call("Pick a different sound for any moment in the game.", func() -> String: return "SOUND DESK ▶", func() -> void: _sound_desk.call("open"))
	setting.call("The keys and the mouse.", func() -> String: return "CONTROLS ▶", _show_page.bind("controls"))
	_back_button()


## What every key and click does: from the settings on the title screen, or
## from the pause menu.
const CONTROLS: Array[Array] = [
	["Click a card, then a contestant", "Play the card on them. Their monitor or their figure on the PROGRAMME monitor both work."],
	["Right-click, or Esc", "Put the card in hand back."],
	["NEXT ROOM", "Move the group on, when the room is done with."],
	["A / D, or the arrow keys", "Look along the control room (the 3D screen)."],
	["S, or the down arrow", "Turn around to your corner (the 3D screen). W turns back."],
	["Point at something", "Every monitor, room name and mark explains itself."],
	["H", "The handbook: every rule in the game."],
	["Esc", "This menu, and back out of anything."],
]


func _build_controls() -> void:
	if title:
		_page_heading("CONTROLS", "")
	else:
		var heading := Label.new()
		heading.text = "CONTROLS"
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		BroadcastTheme.headline(heading, 44, BroadcastTheme.GOLD)
		_box.add_child(heading)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 640
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(panel)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 8)
	panel.add_child(grid)
	for row: Array in CONTROLS:
		var key := Label.new()
		key.text = str(row[0]).to_upper()
		key.add_theme_font_override("font", BroadcastTheme.HEADLINE_FONT)
		key.add_theme_font_size_override("font_size", 16)
		key.add_theme_color_override("font_color", BroadcastTheme.CYAN)
		grid.add_child(key)
		var does := Label.new()
		does.text = str(row[1])
		does.custom_minimum_size.x = 360
		does.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		does.add_theme_font_size_override("font_size", 14)
		does.add_theme_color_override("font_color", BroadcastTheme.TEXT)
		grid.add_child(does)
	_back_button()


## Who made what: the handbook's credits page, on a page of its own.
func _build_credits() -> void:
	_page_heading("CREDITS", "Other people's work in this game, used with thanks.")
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(860, 430)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	panel.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 6)
	scroll.add_child(column)
	for page: Dictionary in HandbookOverlay.pages():
		if str(page["title"]) != "CREDITS":
			continue
		for section: Dictionary in page["sections"]:
			var heading := Label.new()
			heading.text = str(section["heading"])
			BroadcastTheme.headline(heading, 20, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
			column.add_child(heading)
			for line: String in section["lines"]:
				var words := Label.new()
				words.text = line
				words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				words.add_theme_font_size_override("font_size", 14)
				column.add_child(words)
	_back_button()


## A row of contestants under the title, as they look on the stage: a few
## of the people the show is about, blinking.
class LineUp:
	extends Control

	const NAMES: Array[String] = ["Barry Thistlewood", "Doris Strudwick", "Gus Pennywhistle", "Yuki Gribble", "Priya Fenwick", "Wendell Ramsbottom", "Phyllis Yoon"]

	var _looks: Array[Dictionary] = []
	var _time := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(0.0, 132.0)
		var anyone: Array[String] = ["anyone"]
		for index in range(NAMES.size()):
			_looks.append(CastGenerator.Wardrobe.roll(NAMES[index], anyone, 7))

	func _process(delta: float) -> void:
		_time += delta
		if is_visible_in_tree():
			queue_redraw()

	func _draw() -> void:
		var floor_y := size.y - 14.0
		var width := minf(size.x, 760.0)
		var left := (size.x - width) * 0.5
		draw_rect(Rect2(left, floor_y, width, 3.0), Color(BroadcastTheme.GOLD, 0.5))
		for index in range(_looks.size()):
			var x := left + width * (index + 0.5) / _looks.size()
			var anim := {"blink": fmod(_time + index * 0.83, 3.1 + index * 0.37) < 0.12, "glance": 0.0}
			draw_set_transform(Vector2(x, floor_y), 0.0, Vector2(1.0, 1.0))
			StageView.WardrobeArt.paint_figure(self, _looks[index], "calm", str(index + 1), BroadcastTheme.HEADLINE_FONT, 30.0, 0.0, false, Callable(), anim)
		draw_set_transform(Vector2.ZERO)


## One save slot: what is in it, and what can be done with it.
func _slot_card(slot: int) -> Control:
	var summary := Profile.slot_summary(_folder, slot)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(330, 250)
	var style := BroadcastTheme.panel_style(16)
	if slot == _last_slot and not summary.is_empty() and _page != "new":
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
	var fresh := _page == "new"
	if summary.is_empty():
		about.text = "Empty.\n\nA new showrunner, a new desk, a hundred contestants who haven't read the waiver."
		about.add_theme_color_override("font_color", BroadcastTheme.MUTED)
		column.add_child(_button("START HERE ▶" if fresh else "NEW GAME ▶", 22, func() -> void: slot_chosen.emit(slot)))
		if fresh:
			style.border_color = BroadcastTheme.GOLD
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
	# A save in use isn't where a new game goes: it can be carried on, or
	# deleted to make room.
	column.add_child(_button("CONTINUE ▶", 16 if fresh else 22, func() -> void: slot_chosen.emit(slot)))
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
	column.add_child(_options_row())
	column.add_child(_button("CONTROLS", 16, func() -> void:
		_page = "controls"
		_clear()
		_build_controls()))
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


## The pause menu's settings, in a row: sound, the window, the rooms and the
## sound desk.
func _options_row() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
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
