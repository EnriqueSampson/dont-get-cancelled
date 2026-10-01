extends Control

## The prototype's one screen: the gauntlet, the contestants, your hand and
## the System. Built in code; the rules live in scripts/game/.

const SLOT_COUNT := 5
const RED := Color("ff4d5e")
const GREEN := Color("4fe0a0")

var season: Season
var episode: Episode
var _selected_card := -1
var _rng := RandomNumberGenerator.new()

var _room_labels: Array[Label] = []
var _panels: Array[PanelContainer] = []
var _widgets: Array[Dictionary] = []
var _hand_box: HBoxContainer
var _tally: Label
var _top_episode: Label
var _top_target: Label
var _top_budget: Label
var _top_cast: Label
var _airtime_label: Label
var _sponsor_label: Label
var _next_button: Button
var _system: SystemLowerThird
var _overlay: ColorRect
var _overlay_box: VBoxContainer


func _ready() -> void:
	theme = BroadcastTheme.build()
	_rng.randomize()
	_build()
	_new_season()


# --- Flow ----------------------------------------------------------------------

func _new_season() -> void:
	season = Season.new()
	_system.say(SystemVoice.line("season_start", [], _rng))
	_start_episode(false)


func _start_episode(announce := true) -> void:
	episode = season.begin_episode()
	_selected_card = -1
	_overlay.visible = false
	if announce:
		_system.say(SystemVoice.line("episode_start", [season.episode_index + 1, LiveBadge.format_count(season.target())], _rng))
	_refresh()


func _on_card_pressed(hand_index: int) -> void:
	if _selected_card == hand_index:
		_selected_card = -1
		_refresh()
		return
	var data := episode.card(hand_index)
	if data.is_empty() or int(data["cost"]) > episode.airtime:
		return
	if str(data["target"]) == "one":
		_selected_card = hand_index
		_refresh()
	else:
		_play(hand_index, -1)


func _on_contestant_clicked(index: int) -> void:
	if _selected_card >= 0 and episode.can_play(_selected_card, index):
		_play(_selected_card, index)


func _play(hand_index: int, target: int) -> void:
	var events := episode.play(hand_index, target)
	_selected_card = -1
	_show_events(events)
	_refresh()


func _on_next_pressed() -> void:
	_selected_card = -1
	if episode.is_last_room():
		_wrap_episode()
		return
	var events := episode.next_room()
	var said := _show_events(events)
	if not said:
		_system.say(SystemVoice.line("room", [], _rng))
	_refresh()


func _wrap_episode() -> void:
	var results := season.end_episode()
	var total := int(results["total"])
	match season.state:
		Season.State.CANCELLED:
			_system.say(SystemVoice.line("cancelled", [LiveBadge.format_count(total)], _rng))
		Season.State.RENEWED:
			_system.say(SystemVoice.line("renewed", [], _rng))
		_:
			_system.say(SystemVoice.line("passed", [LiveBadge.format_count(total)], _rng))
	_show_results(results)


func _unhandled_input(event: InputEvent) -> void:
	var cancel: bool = (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT)
	if cancel and _selected_card >= 0:
		_selected_card = -1
		_refresh()


## Flashes numbers on panels and lets the System react. Returns whether the
## System said something.
func _show_events(events: Array[Dictionary]) -> bool:
	var line := ""
	var priority := 0
	for event in events:
		var who: Contestant = event["who"]
		var slot := episode.contestants.find(who) if who != null else -1
		var kind := str(event["kind"])
		match kind:
			"hit":
				_flash(slot, "-%d" % int(event["amount"]), RED)
				if who.hp == 1 and priority < 3:
					line = SystemVoice.line("one_hp", [who.display_name], _rng)
					priority = 3
				elif who.is_alive() and float(who.hp) / who.max_hp <= 0.15 and priority < 1:
					line = SystemVoice.line("low", [who.display_name], _rng)
					priority = 1
			"heal":
				_flash(slot, "+%d" % int(event["amount"]), GREEN)
				if priority < 1:
					line = SystemVoice.line("heal", [], _rng)
					priority = 1
			"dodge":
				_flash(slot, "MISS", BroadcastTheme.MUTED)
				if priority < 1:
					line = SystemVoice.line("dodge", [], _rng)
					priority = 1
			"blocked":
				_flash(slot, "BLOCKED", BroadcastTheme.CYAN)
			"saved":
				_flash(slot, "SAVED!", BroadcastTheme.GOLD)
			"death":
				_flash(slot, "DEAD", RED)
				if priority < 4:
					line = SystemVoice.line("death", [who.display_name], _rng)
					priority = 4
			"sabotage":
				if priority < 2:
					line = SystemVoice.line("sabotage", [event["text"]], _rng)
					priority = 2
			"shield":
				_flash(slot, "SHIELDED", BroadcastTheme.CYAN)
				if priority < 2:
					line = SystemVoice.line("shield", [event["text"]], _rng)
					priority = 2
	if not line.is_empty():
		_system.say(line)
	return not line.is_empty()


# --- Layout ----------------------------------------------------------------------

func _build() -> void:
	var backdrop := StudioBackdrop.new()
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 22)
	column.add_child(top)
	var title := Label.new()
	title.text = "DON'T GET CANCELLED"
	BroadcastTheme.headline(title, 32, BroadcastTheme.GOLD)
	top.add_child(title)
	var live := LiveBadge.new()
	live.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(live)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	_top_episode = _stat(top, BroadcastTheme.TEXT)
	_top_target = _stat(top, BroadcastTheme.GOLD)
	_top_budget = _stat(top, GREEN)
	_top_cast = _stat(top, BroadcastTheme.MUTED)

	var rooms := HBoxContainer.new()
	rooms.alignment = BoxContainer.ALIGNMENT_CENTER
	rooms.add_theme_constant_override("separation", 14)
	column.add_child(rooms)
	for index in range(Content.ROOMS.size()):
		if index > 0:
			var arrow := Label.new()
			arrow.text = "▶"
			arrow.add_theme_color_override("font_color", BroadcastTheme.MUTED)
			rooms.add_child(arrow)
		var room := Label.new()
		room.text = Content.ROOMS[index]
		BroadcastTheme.headline(room, 20, BroadcastTheme.MUTED, Color(0, 0, 0, 0.6))
		rooms.add_child(room)
		_room_labels.append(room)

	var stage := HBoxContainer.new()
	stage.add_theme_constant_override("separation", 12)
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(stage)
	for slot in range(SLOT_COUNT):
		_build_contestant_panel(stage, slot)

	_tally = Label.new()
	_tally.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BroadcastTheme.headline(_tally, 24, BroadcastTheme.TEXT)
	column.add_child(_tally)

	var hand_row := HBoxContainer.new()
	hand_row.add_theme_constant_override("separation", 14)
	column.add_child(hand_row)
	var airtime_box := VBoxContainer.new()
	hand_row.add_child(airtime_box)
	_airtime_label = Label.new()
	BroadcastTheme.headline(_airtime_label, 22, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
	airtime_box.add_child(_airtime_label)
	_sponsor_label = Label.new()
	_sponsor_label.custom_minimum_size.x = 150
	_sponsor_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sponsor_label.add_theme_font_size_override("font_size", 12)
	_sponsor_label.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	airtime_box.add_child(_sponsor_label)
	_hand_box = HBoxContainer.new()
	_hand_box.add_theme_constant_override("separation", 8)
	_hand_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_row.add_child(_hand_box)
	_next_button = Button.new()
	_next_button.custom_minimum_size = Vector2(170, 120)
	_next_button.add_theme_font_size_override("font_size", 22)
	_next_button.pressed.connect(_on_next_pressed)
	hand_row.add_child(_next_button)

	_system = SystemLowerThird.new()
	_system.custom_minimum_size.y = 44
	column.add_child(_system)

	_overlay = ColorRect.new()
	_overlay.color = Color(0.02, 0.01, 0.04, 0.82)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false
	add_child(_overlay)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(820, 0)
	center.add_child(panel)
	_overlay_box = VBoxContainer.new()
	_overlay_box.add_theme_constant_override("separation", 8)
	panel.add_child(_overlay_box)


func _stat(parent: Control, color: Color) -> Label:
	var label := Label.new()
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	BroadcastTheme.headline(label, 20, color, Color(0, 0, 0, 0.6))
	parent.add_child(label)
	return label


func _build_contestant_panel(parent: Control, slot: int) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_on_contestant_clicked(slot))
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)
	var widgets := {}
	widgets["name"] = _panel_label(box, 22, BroadcastTheme.TEXT, true)
	widgets["quirk"] = _panel_label(box, 12, BroadcastTheme.MUTED)
	widgets["perk"] = _panel_label(box, 13, BroadcastTheme.CYAN)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 16
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0, 0, 0, 0.6)
	back.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", back)
	widgets["fill"] = StyleBoxFlat.new()
	(widgets["fill"] as StyleBoxFlat).set_corner_radius_all(3)
	bar.add_theme_stylebox_override("fill", widgets["fill"])
	box.add_child(bar)
	widgets["bar"] = bar
	widgets["hp"] = _panel_label(box, 18, BroadcastTheme.TEXT, true)
	widgets["outlook"] = _panel_label(box, 15, BroadcastTheme.GOLD, true)
	widgets["status"] = _panel_label(box, 12, BroadcastTheme.MAGENTA.lightened(0.3))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(spacer)
	widgets["preview"] = _panel_label(box, 14, BroadcastTheme.TEXT, true)
	widgets["flash"] = _panel_label(box, 30, RED, true)
	widgets["flash"].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	widgets["flash"].modulate.a = 0.0
	_panels.append(panel)
	_widgets.append(widgets)


func _panel_label(parent: Control, size: int, color: Color, headline := false) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if headline:
		BroadcastTheme.headline(label, size, color, Color(0, 0, 0, 0.6))
	else:
		label.add_theme_font_size_override("font_size", size)
		label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


func _flash(slot: int, text: String, color: Color) -> void:
	if slot < 0 or slot >= _widgets.size():
		return
	var label: Label = _widgets[slot]["flash"]
	label.text = text
	label.add_theme_color_override("font_color", color)
	label.modulate.a = 1.0
	var tween := label.create_tween()
	tween.tween_interval(0.8)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)


# --- Refresh ----------------------------------------------------------------------

func _refresh() -> void:
	_top_episode.text = "EPISODE %d / %d%s" % [season.episode_index + 1, season.episode_count(), "  ·  FINALE" if season.is_finale() else ""]
	_top_target.text = "TARGET %s" % LiveBadge.short_count(season.target())
	_top_budget.text = "$%d" % season.budget
	_top_cast.text = "%d CONTESTANTS LEFT" % season.remaining()
	for index in range(_room_labels.size()):
		var color := BroadcastTheme.GOLD if index == episode.room else (BroadcastTheme.MUTED.darkened(0.3) if index < episode.room else BroadcastTheme.MUTED)
		_room_labels[index].add_theme_color_override("font_color", color)
	for slot in range(SLOT_COUNT):
		_refresh_contestant(slot)
	var projected := int(episode.results()["total"])
	_tally.text = "ON AIR NOW: %s VIEWERS  ·  NETWORK TARGET %s" % [LiveBadge.format_count(projected), LiveBadge.format_count(season.target())]
	_tally.add_theme_color_override("font_color", GREEN if projected >= season.target() else BroadcastTheme.TEXT)
	_airtime_label.text = "AIRTIME  " + "●".repeat(episode.airtime)
	var sponsor_names := PackedStringArray()
	for sponsor_id in season.sponsors:
		sponsor_names.append(str(Content.SPONSORS[sponsor_id]["name"]))
	_sponsor_label.text = "Sponsors: " + (", ".join(sponsor_names) if not sponsor_names.is_empty() else "none yet")
	_next_button.text = "WRAP\nEPISODE" if episode.is_last_room() else "NEXT ROOM\n▶"
	_refresh_hand()


func _refresh_contestant(slot: int) -> void:
	var panel := _panels[slot]
	if slot >= episode.contestants.size():
		panel.visible = false
		return
	panel.visible = true
	var contestant := episode.contestants[slot]
	var widgets := _widgets[slot]
	(widgets["name"] as Label).text = contestant.display_name.to_upper()
	(widgets["quirk"] as Label).text = contestant.quirk
	(widgets["perk"] as Label).text = contestant.perk_name() if contestant.perk != "plain" else ""
	(widgets["perk"] as Label).tooltip_text = str(Content.PERKS[contestant.perk]["text"])
	var bar: ProgressBar = widgets["bar"]
	bar.max_value = contestant.max_hp
	bar.value = maxi(0, contestant.hp)
	var ratio := float(maxi(0, contestant.hp)) / contestant.max_hp
	(widgets["fill"] as StyleBoxFlat).bg_color = GREEN.lerp(RED, 1.0 - ratio)
	(widgets["hp"] as Label).text = "HP %d / %d" % [maxi(0, contestant.hp), contestant.max_hp] if contestant.is_alive() else "DECEASED"
	var outlook: Label = widgets["outlook"]
	if contestant.is_alive():
		var multiplier := Content.close_call_multiplier(contestant.hp, contestant.max_hp, season.sponsors)
		outlook.text = "x%s  %s\npays %s" % [_number(multiplier), Content.close_call_label(multiplier), LiveBadge.short_count(roundi(contestant.spectacle * multiplier * Content.VIEWERS_PER_SPECTACLE))]
	else:
		outlook.text = "DIED ON AIR\nshock pays %s" % LiveBadge.short_count(roundi(contestant.spectacle * Content.SHOCK_MULTIPLIER * (2.0 if season.sponsors.has("coffins") else 1.0) * Content.VIEWERS_PER_SPECTACLE))
	var status := PackedStringArray()
	if contestant.is_star():
		status.append("★ STAR")
	if contestant.defiance > 0:
		status.append("DEFIANCE %d" % contestant.defiance)
	if contestant.shielded:
		status.append("SHIELDED")
	if contestant.chill > 0:
		status.append("CHILLED +%d" % contestant.chill)
	if contestant.spotlight > 1.0:
		status.append("SPOTLIGHT x%s" % _number(contestant.spotlight))
	(widgets["status"] as Label).text = "  ·  ".join(status)
	var preview: Label = widgets["preview"]
	preview.text = ""
	var style := BroadcastTheme.panel_style(12)
	if _selected_card >= 0 and contestant.is_alive():
		var card_id := episode.hand[_selected_card]
		var data: Dictionary = Content.CARDS[card_id]
		style.border_color = BroadcastTheme.CYAN
		if data.has("heal_min"):
			preview.text = "HEALS %d-%d" % [int(data["heal_min"]), int(data["heal_max"])]
			preview.add_theme_color_override("font_color", GREEN)
		elif data.has("spotlight"):
			preview.text = "SPOTLIGHT: HITS COUNT DOUBLE"
			preview.add_theme_color_override("font_color", BroadcastTheme.GOLD)
		else:
			var damage := episode.damage_range(card_id, contestant)
			var after_low := contestant.hp - damage.y
			var after_high := contestant.hp - damage.x
			if after_high <= 0:
				preview.text = "TAKES %d-%d  ·  WILL DIE" % [damage.x, damage.y]
				preview.add_theme_color_override("font_color", RED)
			elif after_low <= 0:
				preview.text = "TAKES %d-%d  ·  COULD DIE" % [damage.x, damage.y]
				preview.add_theme_color_override("font_color", RED.lightened(0.2))
			else:
				preview.text = "TAKES %d-%d  ·  LEFT AT %d-%d" % [damage.x, damage.y, after_low, after_high]
				preview.add_theme_color_override("font_color", GREEN)
	panel.add_theme_stylebox_override("panel", style)
	panel.modulate = Color(1, 1, 1, 1) if contestant.is_alive() else Color(0.55, 0.5, 0.6, 0.85)


func _refresh_hand() -> void:
	for child in _hand_box.get_children():
		child.queue_free()
	for hand_index in range(episode.hand.size()):
		var data: Dictionary = Content.CARDS[episode.hand[hand_index]]
		var button := Button.new()
		button.custom_minimum_size = Vector2(118, 120)
		button.toggle_mode = true
		button.button_pressed = hand_index == _selected_card
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.add_theme_font_size_override("font_size", 13)
		button.text = "%s\n%s\n%s" % [str(data["name"]).to_upper(), "●".repeat(int(data["cost"])) if int(data["cost"]) > 0 else "FREE", data["text"]]
		button.disabled = int(data["cost"]) > episode.airtime
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_on_card_pressed.bind(hand_index))
		_hand_box.add_child(button)


# --- Between episodes ----------------------------------------------------------------

func _show_results(results: Dictionary) -> void:
	for child in _overlay_box.get_children():
		child.queue_free()
	var heading := Label.new()
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	match season.state:
		Season.State.CANCELLED:
			heading.text = "CANCELLED"
			BroadcastTheme.headline(heading, 54, RED)
		Season.State.RENEWED:
			heading.text = "RENEWED FOR SEASON 2!"
			BroadcastTheme.headline(heading, 48, BroadcastTheme.GOLD)
		_:
			heading.text = "THE RATINGS ARE IN"
			BroadcastTheme.headline(heading, 40, BroadcastTheme.CYAN)
	_overlay_box.add_child(heading)
	for row: Dictionary in results["rows"]:
		var contestant: Contestant = row["contestant"]
		var line := Label.new()
		line.text = "%s   %s   spectacle %s x %s = %s" % [contestant.display_name, row["label"], _number(float(row["spectacle"])), _number(float(row["multiplier"])), LiveBadge.format_count(int(row["viewers"]))]
		line.add_theme_font_size_override("font_size", 15)
		line.add_theme_color_override("font_color", RED if not contestant.is_alive() else (BroadcastTheme.GOLD if float(row["multiplier"]) >= 3.0 else BroadcastTheme.TEXT))
		_overlay_box.add_child(line)
	var total := Label.new()
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	total.text = "%s VIEWERS  ·  TARGET %s" % [LiveBadge.format_count(int(results["total"])), LiveBadge.format_count(Content.EPISODE_TARGETS[mini(season.episode_index - (1 if season.state == Season.State.PLAYING else 0), season.episode_count() - 1)])]
	BroadcastTheme.headline(total, 26, GREEN if results["passed"] else RED)
	_overlay_box.add_child(total)
	if season.state == Season.State.PLAYING:
		var earned := Label.new()
		earned.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		earned.text = "+$%d budget  ·  survivors heal 30%%  ·  stars grow defiant" % int(results["budget_earned"])
		earned.add_theme_color_override("font_color", BroadcastTheme.MUTED)
		_overlay_box.add_child(earned)
		for contestant in season.group:
			if contestant.is_alive() and contestant.fame == Content.STAR_FAME:
				_system.say(SystemVoice.line("star", [contestant.display_name], _rng))
		_build_shop()
		_overlay_button("NEXT EPISODE ▶", func() -> void: _start_episode())
	else:
		var summary := Label.new()
		summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var stars := PackedStringArray()
		for contestant in season.group:
			if contestant.is_alive() and contestant.is_star():
				stars.append(contestant.display_name)
		summary.text = "%d episodes aired  ·  %s viewers in total  ·  %d contestants lost" % [season.episode_index + (1 if season.state == Season.State.RENEWED else 0), LiveBadge.format_count(season.total_viewers), season.deaths]
		if not stars.is_empty():
			summary.text += "\nStill standing: %s. They keep asking who owns the network." % ", ".join(stars)
		summary.add_theme_color_override("font_color", BroadcastTheme.MUTED)
		_overlay_box.add_child(summary)
		_overlay_button("NEW SEASON", _new_season)
	_overlay.visible = true


func _build_shop() -> void:
	var heading := Label.new()
	heading.text = "THE STUDIO SHOP  ·  BUDGET $%d" % season.budget
	BroadcastTheme.headline(heading, 22, BroadcastTheme.GOLD, Color(0, 0, 0, 0.6))
	_overlay_box.add_child(heading)
	var offers := season.shop_offers()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_overlay_box.add_child(row)
	for card_id in offers["cards"]:
		var data: Dictionary = Content.CARDS[card_id]
		var button := _shop_button(row, "%s  $%d\n%s" % [str(data["name"]).to_upper(), int(data["price"]), data["text"]])
		button.disabled = season.budget < int(data["price"])
		button.pressed.connect(func() -> void:
			if season.buy_card(card_id):
				button.disabled = true
				button.text = "BOUGHT\n" + str(data["name"])
				heading.text = "THE STUDIO SHOP  ·  BUDGET $%d" % season.budget)
	var sponsor_id := str(offers["sponsor"])
	if not sponsor_id.is_empty():
		var data: Dictionary = Content.SPONSORS[sponsor_id]
		var button := _shop_button(row, "SPONSOR: %s  $%d\n%s" % [str(data["name"]).to_upper(), int(data["price"]), data["text"]])
		button.disabled = season.budget < int(data["price"]) or season.sponsors.size() >= Content.SPONSOR_SLOTS
		button.pressed.connect(func() -> void:
			if season.buy_sponsor(sponsor_id):
				button.disabled = true
				button.text = "SIGNED\n" + str(data["name"])
				heading.text = "THE STUDIO SHOP  ·  BUDGET $%d" % season.budget)


func _shop_button(parent: Control, text: String) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(190, 96)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", 13)
	button.text = text
	parent.add_child(button)
	return button


func _overlay_button(text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 54)
	button.add_theme_font_size_override("font_size", 24)
	button.pressed.connect(action)
	_overlay_box.add_child(button)


static func _number(value: float) -> String:
	return str(int(value)) if is_equal_approx(value, roundf(value)) else "%.1f" % value
