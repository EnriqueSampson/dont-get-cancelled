class_name NetworkOverlay
extends ColorRect

## The Network: the screen between seasons. It shows your royalties, the
## tree they buy (scripts/game/network.gd), the back catalogue earning them,
## and the way into the next season. Once the story has handed over the
## resistance's root, a second tab shows that tree and the trust it costs.

signal start_season(format_id: String, deck_id: String, sweeps: int)
## The player wants today's broadcast: the season everyone gets today.
signal start_daily
## The player wants the season they left between episodes back, or wants
## to give it up (it is then filed as cancelled).
signal resume_season
signal abandon_season
## The player wants the pause menu: the way to the title screen and out.
signal menu_requested
## A node, or its next rank, has just been bought.
signal bought(node_id: String)
## The player wants Channel 13 (only offered where there is no set in a
## corner to tune: the flat screen sets offer_channel).
signal channel_requested
## The player wants the history of the seasons they've aired.
signal history_requested

var offer_channel := false

const NODE_SIZE := Vector2(138, 48)
## Room between the columns and the rows of nodes: 18 and 20 pixels.
const COLUMN_STEP := 156.0
const ROW_STEP := 68.0
## How far the first row sits under the root: the root, a gap, the strip of
## column headings (HEADING_HEIGHT), and another gap, so none of them touch.
const HEADING_HEIGHT := 16.0
const ROOT_DROP := NODE_SIZE.y + 12.0 + HEADING_HEIGHT + 12.0
## The resistance tree is small: its columns sit wider apart, in the middle.
const RESISTANCE_STEP := 220.0
## How many catalogue entries are listed by name.
const CATALOGUE_LINES := 4
## Where the first column and the first row of nodes start in the tree.
const ORIGIN := Vector2(4, 12)
## What a node adds, by Network.kind(), as the colour of its box and the
## word for it in the legend.
const KINDS := {
	"perk": {"color": Color("ffcf3a"), "word": "upgrades"},
	"cards": {"color": Color("33e1ff"), "word": "cards"},
	"sponsors": {"color": Color("4fe0a0"), "word": "sponsors"},
	"rooms": {"color": Color("b48cff"), "word": "rooms, corridors, backstage"},
	"encounters": {"color": Color("b48cff"), "word": ""},
	"backstage": {"color": Color("b48cff"), "word": ""},
	"format": {"color": Color("ff3d8b"), "word": "formats and decks"},
}

var _profile: Profile
var _format := "standard"
## The deck the next season starts with: a key of Content.DECKS.
var _deck := "house"
## The sweeps level the next season is played at (Content.SWEEPS).
var _sweeps := 0
var _sweeps_row: HFlowContainer
## The One-Man Show's man's quirks, between seasons: a bad one can be taken
## away here for royalties.
var _quirks_row: HFlowContainer
var _history: Button
## Which tree is on show: a key of Network.TREES.
var _tab := "network"
var _tabs: HBoxContainer
var _royalties: Label
var _news: Label
var _tree: Control
var _info: Label
var _catalogue: Label
var _channel: Button
var _formats: HBoxContainer
var _decks: HFlowContainer
var _start: Button
var _daily: Button
## The captions under the two ways into a season, and the daily's column.
var _start_about: Label
var _daily_about: Label
var _daily_way: Control
var _abandon: Button


func _init() -> void:
	theme = BroadcastTheme.build()
	color = Color(0.03, 0.02, 0.06, 1.0)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 18)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	margin.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	header.add_theme_constant_override("separation", 16)
	# The tabs are the heading: the one that is lit is the tree on show.
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 6)
	_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(_tabs)
	_royalties = Label.new()
	BroadcastTheme.headline(_royalties, 24, BroadcastTheme.SAFE)
	header.add_child(_royalties)
	var menu := Button.new()
	menu.text = "MENU  (ESC)"
	menu.add_theme_font_size_override("font_size", 13)
	menu.focus_mode = Control.FOCUS_NONE
	menu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	menu.pressed.connect(func() -> void: menu_requested.emit())
	header.add_child(menu)
	_news = Label.new()
	_news.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_news.add_theme_color_override("font_color", BroadcastTheme.TEXT)
	column.add_child(_news)

	# The tree is drawn in one row of columns; centre it in the window.
	var tree_row := CenterContainer.new()
	column.add_child(tree_row)
	_tree = Control.new()
	_tree.custom_minimum_size = Vector2(ORIGIN.x * 2.0 + COLUMN_STEP * (Network.COLUMNS.size() - 1) + NODE_SIZE.x, ORIGIN.y + _row_y(5) + NODE_SIZE.y + 26.0)
	_tree.draw.connect(_draw_tree)
	tree_row.add_child(_tree)

	var info_panel := PanelContainer.new()
	info_panel.custom_minimum_size.y = 54
	info_panel.add_theme_stylebox_override("panel", BroadcastTheme.panel_style(10))
	column.add_child(info_panel)
	_info = Label.new()
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info_panel.add_child(_info)

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 18)
	bottom.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(bottom)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 8)
	bottom.add_child(left)
	_catalogue = Label.new()
	_catalogue.add_theme_font_size_override("font_size", 14)
	_catalogue.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	left.add_child(_catalogue)
	_channel = Button.new()
	_channel.text = "CHANNEL 13 ▶"
	_channel.add_theme_font_size_override("font_size", 14)
	_channel.add_theme_color_override("font_color", BroadcastTheme.MAGENTA.lightened(0.25))
	_channel.focus_mode = Control.FOCUS_NONE
	_channel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_channel.pressed.connect(func() -> void: channel_requested.emit())
	left.add_child(_channel)
	_history = Button.new()
	_history.text = "SEASON HISTORY ▶"
	_history.add_theme_font_size_override("font_size", 14)
	_history.focus_mode = Control.FOCUS_NONE
	_history.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_history.pressed.connect(func() -> void: history_requested.emit())
	left.add_child(_history)
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 600
	right.alignment = BoxContainer.ALIGNMENT_END
	right.add_theme_constant_override("separation", 6)
	bottom.add_child(right)
	_formats = HBoxContainer.new()
	_formats.add_theme_constant_override("separation", 6)
	right.add_child(_formats)
	_decks = HFlowContainer.new()
	_decks.add_theme_constant_override("h_separation", 6)
	_decks.add_theme_constant_override("v_separation", 4)
	right.add_child(_decks)
	_sweeps_row = HFlowContainer.new()
	_sweeps_row.add_theme_constant_override("h_separation", 4)
	_sweeps_row.add_theme_constant_override("v_separation", 4)
	right.add_child(_sweeps_row)
	_quirks_row = HFlowContainer.new()
	_quirks_row.add_theme_constant_override("h_separation", 4)
	_quirks_row.add_theme_constant_override("v_separation", 4)
	right.add_child(_quirks_row)
	_abandon = Button.new()
	_abandon.text = "ABANDON THAT SEASON (IT IS FILED AS CANCELLED)"
	_abandon.add_theme_font_size_override("font_size", 12)
	_abandon.focus_mode = Control.FOCUS_NONE
	_abandon.size_flags_horizontal = Control.SIZE_SHRINK_END
	_abandon.pressed.connect(func() -> void: abandon_season.emit())
	right.add_child(_abandon)
	# The two ways into a season, side by side, each with a line under it
	# saying what it is.
	var ways := HBoxContainer.new()
	ways.add_theme_constant_override("separation", 10)
	right.add_child(ways)
	_start = Button.new()
	_start.custom_minimum_size = Vector2(0, 54)
	_start.add_theme_font_size_override("font_size", 24)
	_start.focus_mode = Control.FOCUS_NONE
	_start.pressed.connect(func() -> void:
		if _profile.season_in_progress.is_empty():
			start_season.emit(_format, _deck, _sweeps)
		else:
			resume_season.emit())
	_start_about = _way(ways, _start)
	_daily = Button.new()
	_daily.custom_minimum_size = Vector2(0, 54)
	_daily.add_theme_font_size_override("font_size", 20)
	_daily.focus_mode = Control.FOCUS_NONE
	_daily.pressed.connect(func() -> void: start_daily.emit())
	_daily.mouse_entered.connect(_describe_daily)
	_daily.mouse_exited.connect(_show_format)
	_daily_about = _way(ways, _daily)
	_daily_way = _daily.get_parent()


## Puts `button` in a column of `row` with a caption under it, and returns
## the caption.
func _way(row: HBoxContainer, button: Button) -> Label:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 3)
	row.add_child(column)
	column.add_child(button)
	var caption := Label.new()
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.custom_minimum_size.y = 50
	caption.add_theme_font_size_override("font_size", 12)
	caption.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	column.add_child(caption)
	return caption


## Opens the Network on `profile`. `report` says what has just come in:
## "idle" (royalties earned while away) and "season" (what Profile.add_season
## returned for a season that has just ended, or {}).
func show_network(profile: Profile, report: Dictionary) -> void:
	_profile = profile
	if not profile.formats().has(_format):
		_format = "standard"
	if not profile.decks().has(_deck):
		_deck = "house"
	_sweeps = clampi(_sweeps, 0, profile.sweeps_open())
	if _tab == "resistance" and not profile.owns(Network.RESISTANCE_ROOT):
		_tab = "network"
	var news := PackedStringArray()
	var season: Dictionary = report.get("season", {})
	if not season.is_empty():
		var entry: Dictionary = season["entry"]
		news.append("%s brought in %d royalties%s." % [entry["title"], int(season["royalties"]), " and went into the back catalogue" if season["kept"] else ", and wasn't good enough for the back catalogue"])
	if int(report.get("idle", 0)) > 0:
		news.append("While you were gone, your reruns earned %d royalties." % int(report["idle"]))
	if news.is_empty():
		news.append("Every season you finish, cancelled or not, pays royalties and can earn more as a rerun while you're away. Spend them on the trees (the tabs above): you can see one step ahead of what you own. Press H for the handbook." if profile.seasons_played == 0 else "The reruns are running. The trees are waiting.")
	_news.text = "  ".join(news)
	_refresh()
	visible = true


## Redraws everything from the profile: after a purchase, or after a story
## beat has changed what it holds.
func refresh() -> void:
	_refresh()


func _refresh() -> void:
	var underground := _profile.owns(Network.RESISTANCE_ROOT)
	_channel.visible = offer_channel and Story.channel_open(_profile)
	_royalties.text = "ROYALTIES  %d%s" % [_profile.royalties, "     TRUST  %d" % _profile.trust if underground else ""]
	for child in _tabs.get_children():
		_tabs.remove_child(child)
		child.queue_free()
	# A tab for each tree, with how much of it is owned. The resistance's
	# stays out of sight until the story hands over its root.
	for tab: String in Network.TREES:
		if tab == "resistance" and not underground:
			continue
		var nodes := Network.nodes_on(tab)
		var owned := nodes.filter(func(node_id: String) -> bool: return _profile.owns(node_id)).size()
		var button := Button.new()
		# Six tabs to a row: each goes by its name without the "THE".
		button.text = "%s  %d/%d" % [str(Network.TREES[tab]["tab"]).trim_prefix("THE "), owned, nodes.size()]
		button.toggle_mode = true
		button.button_pressed = tab == _tab
		button.custom_minimum_size.y = 40
		button.add_theme_font_size_override("font_size", 18 if tab == _tab else 14)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(func() -> void:
			_tab = tab
			_refresh())
		_tabs.add_child(button)
	_rebuild_tree()
	_rebuild_formats()
	_rebuild_decks()
	_rebuild_sweeps()
	_history.visible = not _profile.history.is_empty()
	_show_format()
	var lines := PackedStringArray(["BACK CATALOGUE  ·  %d of %d shelves  ·  %s royalties an hour, for up to %d hours away" % [_profile.catalogue.size(), _profile.rerun_slots(), VitalsPanel.number(snappedf(_profile.rerun_rate(), 0.1)), roundi(_profile.idle_hours())]])
	# The best few; a long shelf is summed up rather than pushing the
	# buttons off the screen.
	for entry in _profile.catalogue.slice(0, CATALOGUE_LINES):
		lines.append("%s%s   %s viewers over %d episode%s   %s an hour" % [entry["title"], "  ★ renewed" if entry.get("renewed", false) else "", LiveBadge.format_count(int(entry.get("viewers", 0))), int(entry.get("episodes", 0)), "" if int(entry.get("episodes", 0)) == 1 else "s", VitalsPanel.number(snappedf(float(entry["rate"]), 0.1))])
	if _profile.catalogue.size() > CATALOGUE_LINES:
		lines.append("and %d more" % (_profile.catalogue.size() - CATALOGUE_LINES))
	if _profile.catalogue.is_empty():
		lines.append("Nothing on the shelves yet.")
	_catalogue.text = "\n".join(lines)
	var under_way := not _profile.season_in_progress.is_empty()
	_abandon.visible = under_way
	var date := ShowFlow.today()
	_daily_way.visible = not under_way
	_daily.text = "TODAY'S BROADCAST ▶"
	_daily_about.text = "A ONE-OFF.  The same season for everyone today: everything unlocked, none of your perks.  %s" % ("Your best today: %s viewers. Play it again to beat it." % LiveBadge.format_count(_profile.daily_best) if _profile.daily_done(date) else "+%d royalties the first time you finish it today." % _profile.daily_bonus(date))
	_formats.visible = _formats.visible and not under_way
	_decks.visible = _decks.visible and not under_way
	_sweeps_row.visible = _sweeps_row.visible and not under_way
	if under_way:
		var daily := not str(_profile.season_in_progress.get("daily", "")).is_empty()
		var which := "TODAY'S BROADCAST" if daily else "SEASON %d" % (_profile.seasons_played + 1)
		_start.text = "RESUME %s  ·  EPISODE %d ▶" % [which, int(_profile.season_in_progress["episode_index"]) + 1]
		_start_about.text = "You left %s between episodes. It picks up at the casting call for episode %d." % ["today's broadcast" if daily else "this season", int(_profile.season_in_progress["episode_index"]) + 1]
	else:
		_start.text = "START SEASON %d ▶" % (_profile.seasons_played + 1)
		_start_about.text = "YOUR SHOW.  Four episodes with the cards, sponsors and perks your Network has unlocked. What it earns buys more of the tree."


func _rebuild_tree() -> void:
	for child in _tree.get_children():
		_tree.remove_child(child)
		child.queue_free()
	for node_id: String in Network.NODES:
		if _on_tab(node_id):
			_tree.add_child(_node_button(node_id))
	# What the colours mean, under the tree.
	var legend := HBoxContainer.new()
	legend.add_theme_constant_override("separation", 14)
	legend.position = Vector2(ORIGIN.x, _tree.custom_minimum_size.y - 16.0)
	for kind: String in KINDS:
		if str(KINDS[kind]["word"]).is_empty():
			continue
		var key := Label.new()
		key.text = "■ %s" % KINDS[kind]["word"]
		key.add_theme_font_size_override("font_size", 11)
		key.add_theme_color_override("font_color", (KINDS[kind]["color"] as Color).darkened(0.15))
		legend.add_child(key)
	_tree.add_child(legend)
	_tree.queue_redraw()
	# The column headings go on last, each on a dark plate of its own, so
	# they read over the links and the glow of the nodes under them.
	var columns: Array = Network.TREES[_tab]["columns"]
	for index in range(columns.size()):
		var heading := Label.new()
		heading.text = str(columns[index])
		heading.position = Vector2(ORIGIN.x + _column_x(_tab, index) + 6.0, ORIGIN.y + NODE_SIZE.y + 12.0)
		heading.size = Vector2(NODE_SIZE.x - 12.0, HEADING_HEIGHT)
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
		heading.z_index = 1
		var plate := StyleBoxFlat.new()
		plate.bg_color = Color("0b0a12")
		plate.set_corner_radius_all(3)
		plate.border_color = BroadcastTheme.PANEL_EDGE
		plate.set_border_width_all(1)
		heading.add_theme_stylebox_override("normal", plate)
		heading.add_theme_font_override("font", BroadcastTheme.HEADLINE_FONT)
		heading.add_theme_font_size_override("font_size", 11)
		heading.add_theme_color_override("font_color", BroadcastTheme.TEXT)
		_tree.add_child(heading)


## One node's box: coloured by what it adds, filled once it is owned, lit
## when its next purchase can be afforded, and dark until it is revealed.
func _node_button(node_id: String) -> Button:
	var node: Dictionary = Network.NODES[node_id]
	var colour: Color = KINDS[Network.kind(node_id)]["color"]
	var owned := _profile.owns(node_id)
	var revealed := _profile.revealed(node_id)
	var affordable := _profile.can_buy(node_id)
	var ranks := Network.max_rank(node_id)
	var button := Button.new()
	button.position = _place(node_id)
	button.size = NODE_SIZE
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.clip_text = true
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 11 if str(node["name"]).length() > 19 else 12)
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var style := BroadcastTheme.button_style(state)
		style.content_margin_left = 6
		style.content_margin_right = 6
		if state != "hover" and state != "pressed":
			style.bg_color = colour.darkened(0.72) if owned else Color(BroadcastTheme.STUDIO_LIGHT, 0.92)
			style.border_color = colour if owned or affordable else (colour.darkened(0.55) if revealed else BroadcastTheme.PANEL_EDGE.darkened(0.3))
			if affordable:
				style.shadow_color = Color(colour, 0.35)
				style.shadow_size = 8
		button.add_theme_stylebox_override(state, style)
	if not revealed:
		button.text = "? ? ?"
		button.disabled = true
	else:
		# Second line: what it costs next, or that there is nothing left to buy.
		var pips := "%s%s  " % ["●".repeat(_profile.rank(node_id)), "○".repeat(ranks - _profile.rank(node_id))] if ranks > 1 else ""
		var cost := "%d%s" % [_profile.cost(node_id), " trust" if Profile.is_resistance(node_id) else ""]
		button.text = "%s\n%s%s" % [node["name"], pips, ("MAX" if ranks > 1 else "OWNED") if _profile.maxed(node_id) else cost]
		var text_colour := colour.lightened(0.25) if owned else (BroadcastTheme.TEXT if affordable else BroadcastTheme.MUTED)
		button.add_theme_color_override("font_color", text_colour)
		if not _profile.maxed(node_id):
			button.pressed.connect(_buy.bind(node_id))
	button.mouse_entered.connect(_describe.bind(node_id))
	button.mouse_exited.connect(_show_format)
	return button


func _rebuild_formats() -> void:
	for child in _formats.get_children():
		_formats.remove_child(child)
		child.queue_free()
	var formats := _profile.formats()
	_formats.visible = formats.size() > 1
	for format_id in formats:
		var button := Button.new()
		button.text = str(Network.FORMATS[format_id]["name"])
		button.toggle_mode = true
		button.button_pressed = format_id == _format
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 13)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(func() -> void:
			_format = format_id
			_rebuild_formats()
			_show_format())
		_formats.add_child(button)


## A button for each deck the profile can start a season with, when there is
## more than the house deck.
func _rebuild_decks() -> void:
	for child in _decks.get_children():
		_decks.remove_child(child)
		child.queue_free()
	var decks := _profile.decks()
	_decks.visible = decks.size() > 1
	if not _decks.visible:
		return
	var label := Label.new()
	label.text = "DECK"
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	_decks.add_child(label)
	for deck_id in decks:
		var button := Button.new()
		button.text = str(Content.DECKS[deck_id]["short"])
		button.toggle_mode = true
		button.button_pressed = deck_id == _deck
		button.add_theme_font_size_override("font_size", 13)
		button.focus_mode = Control.FOCUS_NONE
		button.tooltip_text = "%s  %s." % [Content.DECKS[deck_id]["text"], deck_contents(_profile.starting_deck(deck_id))]
		button.pressed.connect(func() -> void:
			_deck = deck_id
			_rebuild_decks()
			_show_format())
		_decks.add_child(button)


## His quirks, when the One-Man Show is the format picked: the good ones
## named, and a button on each bad one that pays to take it away.
func _rebuild_quirks(solo: bool) -> void:
	for child in _quirks_row.get_children():
		_quirks_row.remove_child(child)
		child.queue_free()
	var quirks: Array = _profile.solo.get("quirks", [])
	_quirks_row.visible = solo and not quirks.is_empty() and _profile.season_in_progress.is_empty()
	if not _quirks_row.visible:
		return
	var label := Label.new()
	label.text = "HIS QUIRKS"
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	_quirks_row.add_child(label)
	for entry: Dictionary in quirks:
		var quirk_id := str(entry["id"])
		var data: Dictionary = Content.Solo.QUIRKS[quirk_id]
		var button := Button.new()
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 13)
		button.tooltip_text = "%s  %s\n%s" % [data["name"], data["text"], entry.get("how", "")]
		if data["good"]:
			button.text = str(data["name"])
			button.disabled = true
		else:
			button.text = "%s  ·  TAKE AWAY %d" % [data["name"], _profile.quirk_removal_price()]
			button.disabled = _profile.royalties < _profile.quirk_removal_price()
			button.pressed.connect(func() -> void:
				if _profile.remove_quirk(quirk_id):
					SoundBoard.cue("click")
					refresh())
		_quirks_row.add_child(button)


## The sweeps ladder, once there is one: a button for each level open, the
## off switch first.
func _rebuild_sweeps() -> void:
	for child in _sweeps_row.get_children():
		_sweeps_row.remove_child(child)
		child.queue_free()
	var open := _profile.sweeps_open()
	_sweeps_row.visible = open > 0
	if open == 0:
		return
	var label := Label.new()
	label.text = "SWEEPS"
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	_sweeps_row.add_child(label)
	for level in range(open + 1):
		var button := Button.new()
		button.text = "OFF" if level == 0 else str(level)
		button.toggle_mode = true
		button.button_pressed = level == _sweeps
		button.custom_minimum_size.x = 34
		button.add_theme_font_size_override("font_size", 13)
		button.focus_mode = Control.FOCUS_NONE
		if level == 0:
			button.tooltip_text = "No hardships."
		else:
			var hardship: Dictionary = Content.SWEEPS[level - 1]
			var reward: Dictionary = hardship.get("reward", {})
			button.tooltip_text = "%s  %s\n%s: %s  %s" % [hardship["name"], hardship["text"], "EARNED" if _profile.sweeps_cleared >= level else "RENEW AT THIS LEVEL TO EARN", reward.get("name", ""), reward.get("text", "")]
		button.pressed.connect(func() -> void:
			_sweeps = level
			_rebuild_sweeps()
			_show_format())
		_sweeps_row.add_child(button)


## A deck's cards in a few words: "3 Joy Buzzer, 2 Bucket of Water, ...".
static func deck_contents(cards: Array) -> String:
	var counts := {}
	for card_id: String in cards:
		counts[card_id] = int(counts.get(card_id, 0)) + 1
	var parts := PackedStringArray()
	for card_id: String in counts:
		parts.append("%d %s" % [int(counts[card_id]), str(Content.CARDS[card_id]["name"])])
	return ", ".join(parts)


func _buy(node_id: String) -> void:
	if _profile.buy(node_id):
		SoundBoard.cue("upgrade")
		_refresh()
		_describe(node_id)
		bought.emit(node_id)


## Puts a node's details on the info line.
func _describe(node_id: String) -> void:
	var node: Dictionary = Network.NODES[node_id]
	if not _profile.revealed(node_id):
		_info.text = "Something further down this branch. Buy what leads to it to find out."
		_info.add_theme_color_override("font_color", BroadcastTheme.MUTED)
		return
	var ranks := Network.max_rank(node_id)
	var price := "%d %s%s." % [_profile.cost(node_id), "trust" if Profile.is_resistance(node_id) else "royalties", "" if _profile.can_buy(node_id) else " (you have %d)" % _profile.purse(node_id)]
	var cost := ("Every rank owned." if ranks > 1 else "Owned.") if _profile.maxed(node_id) else price
	var standing := "   Rank %d of %d: each rank adds this again.   " % [_profile.rank(node_id), ranks] if ranks > 1 else "   "
	_info.text = "%s   %s%s%s" % [node["name"], Network.describe(node_id), standing, ("Next rank: " if ranks > 1 and _profile.owns(node_id) and not _profile.maxed(node_id) else "") + cost]
	_info.add_theme_color_override("font_color", BroadcastTheme.TEXT)


## Puts the daily streak on the info line.
func _describe_daily() -> void:
	var date := ShowFlow.today()
	var running := _profile.daily_streak > 0 and (_profile.daily_done(date) or Profile.is_day_after(_profile.daily_date, date))
	_info.text = "TODAY'S BROADCAST   The first one you finish each day pays %d royalties on top, and %d more for every day in a row before it (up to %d days).%s" % [Network.DAILY_BONUS, Network.DAILY_STREAK_BONUS, Network.DAILY_STREAK_MAX, "  You have finished it %d day%s running." % [_profile.daily_streak, "" if _profile.daily_streak == 1 else "s"] if running else ""]
	_info.add_theme_color_override("font_color", BroadcastTheme.TEXT)


## The info line's resting state: the format the next season will use.
func _show_format() -> void:
	var format: Dictionary = Network.FORMATS[_format]
	var about := str(Network.TREES[_tab]["about"])
	if not about.is_empty():
		_info.text = about
		_info.add_theme_color_override("font_color", BroadcastTheme.MUTED)
		return
	_info.text = "NEXT: %s   %s" % [format["name"], format["text"]]
	if _sweeps > 0:
		# The names only: each level's button says what its hardship does.
		var hard := PackedStringArray()
		for index in range(_sweeps):
			hard.append(str(Content.SWEEPS[index]["name"]).to_lower())
		_info.text += "\nSWEEPS %d  (+%d%% royalties):  %s." % [_sweeps, roundi(Content.SWEEPS_ROYALTIES * _sweeps * 100.0), ", ".join(hard)]
		var reward: Dictionary = Content.SWEEPS[_sweeps - 1].get("reward", {})
		if _profile.sweeps_cleared < _sweeps and not reward.is_empty():
			_info.text += "  Renew it to earn %s: %s" % [reward["name"], reward["text"]]
	# The One-Man Show always starts with his own deck.
	var solo := (Network.FORMATS[_format] as Dictionary).has("solo")
	_rebuild_quirks(solo)
	if solo:
		_info.text += "\nHe starts with his own deck. Clone %d. %s" % [int(_profile.solo.get("clone", 1)), "He remembers nothing yet." if (_profile.solo.get("memories", []) as Array).is_empty() else "He remembers %d thing%s." % [(_profile.solo["memories"] as Array).size(), "" if (_profile.solo["memories"] as Array).size() == 1 else "s"]]
	elif _profile.decks().size() > 1:
		var kit: Dictionary = Content.DECKS[_deck]
		_info.text += "\nDECK: %s   %s   %d cards." % [kit["name"], kit["text"], _profile.starting_deck(_deck).size()]
	_decks.visible = _profile.decks().size() > 1 and not solo and not (_profile.season_in_progress.size() > 0)
	_info.add_theme_color_override("font_color", BroadcastTheme.MUTED)


## Whether a node belongs to the tree on show.
func _on_tab(node_id: String) -> bool:
	return Network.tree_of(node_id) == _tab


## Where column `index` of `tree` starts, from the left of the drawing. A
## tree with few columns spreads them wider, and every tree is centred.
func _column_x(tree: String, index: int) -> float:
	var count := (Network.TREES[tree]["columns"] as Array).size()
	var step := COLUMN_STEP if count > 4 else RESISTANCE_STEP
	return _middle() + (index - (count - 1) * 0.5) * step


## The middle of the drawing: where a tree's root sits.
func _middle() -> float:
	return (Network.COLUMNS.size() - 1) * 0.5 * COLUMN_STEP


func _place(node_id: String) -> Vector2:
	var node: Dictionary = Network.NODES[node_id]
	var at: Vector2i = node["at"]
	var tree := Network.tree_of(node_id)
	if tree == "resistance":
		return ORIGIN + Vector2(_middle() + (at.x - 1) * RESISTANCE_STEP, _row_y(at.y))
	# A root, and the top floor, sit over the middle of the tree.
	var across := _middle() if node_id == Network.ROOT or node.get("centre", false) else _column_x(tree, at.x)
	return ORIGIN + Vector2(across, _row_y(at.y))


## How far down row `row` of a tree starts: the root on its own, then the
## rows under the column headings.
func _row_y(row: int) -> float:
	return 0.0 if row <= 0 else ROOT_DROP + (row - 1) * ROW_STEP


## The lines from each node to what it requires: gold where both are owned.
func _draw_tree() -> void:
	# Unlit links first and lit ones over them: links from one node share
	# their run across, and a lit one must not be drawn over by an unlit one.
	for lit: bool in [false, true]:
		for node_id: String in Network.NODES:
			if _profile == null or not _on_tab(node_id) or _profile.owns(node_id) != lit:
				continue
			var top := _place(node_id) + Vector2(NODE_SIZE.x * 0.5, 0.0)
			for required: String in Network.NODES[node_id]["requires"]:
				# A root hangs off the pilot, which is on another tab.
				if not _on_tab(required):
					continue
				var bottom := _place(required) + Vector2(NODE_SIZE.x * 0.5, NODE_SIZE.y)
				var colour: Color = (KINDS[Network.kind(node_id)]["color"] as Color).darkened(0.2) if lit else BroadcastTheme.PANEL_EDGE
				# Under the root, the run across sits in the gap above the column
				# headings, where nothing covers it.
				var from_root := int((Network.NODES[required]["at"] as Vector2i).y) == 0
				var bend := bottom.y + 6.0 if from_root else bottom.y + (top.y - bottom.y) * 0.3
				_tree.draw_polyline(PackedVector2Array([bottom, Vector2(bottom.x, bend), Vector2(top.x, bend), top]), colour, 2.0)
