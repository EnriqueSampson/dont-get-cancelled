class_name SponsorPanel
extends PanelContainer

## The sponsor monitor: the season's ad slots and the budget. A sponsor's
## name lights up when its effect fires.

var _header: Label
var _slots: Array[Label] = []
## What each sponsor does, under its name (only when built `detailed`).
var _texts: Array[Label] = []
var _ids: Array = []
## What a sponsor wants from this episode, and whether it has it yet.
var _demand: Label
## Where more ad slots come from, while there are more to be had.
var _more: Label


## `detailed` spells out what each sponsor does under its name, for the
## control room, where there are no tooltips. Otherwise that's the tooltip.
func _init(detailed := false) -> void:
	custom_minimum_size.x = 0 if detailed else 290
	add_theme_stylebox_override("panel", BroadcastTheme.panel_style(10))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	add_child(column)
	_header = Label.new()
	BroadcastTheme.headline(_header, 18, BroadcastTheme.SAFE, Color(0, 0, 0, 0.6))
	column.add_child(_header)
	# As many as a season can ever hold: the Network adds slots.
	for slot in range(Content.MAX_SPONSOR_SLOTS):
		var label := Label.new()
		label.mouse_filter = Control.MOUSE_FILTER_STOP
		label.clip_text = true
		label.add_theme_font_size_override("font_size", 13)
		column.add_child(label)
		_slots.append(label)
		if detailed:
			var text := Label.new()
			text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			text.add_theme_font_size_override("font_size", 11)
			text.add_theme_color_override("font_color", BroadcastTheme.MUTED)
			column.add_child(text)
			_texts.append(text)

	_more = Label.new()
	_more.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_more.add_theme_font_size_override("font_size", 11)
	_more.add_theme_color_override("font_color", BroadcastTheme.MUTED.darkened(0.2))
	_more.text = "More ad slots come from the Network's sales branch."
	_more.visible = false
	column.add_child(_more)
	_demand = Label.new()
	_demand.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_demand.add_theme_font_size_override("font_size", 11)
	_demand.visible = false
	column.add_child(_demand)

func show_season(season: Season) -> void:
	_ids = season.sponsors
	var episode := season.episode
	_demand.visible = episode != null and not episode.demand.is_empty() and season.state == Season.State.PLAYING
	if _demand.visible:
		var met := episode.demand_met()
		_demand.text = "%s WANTS: %s  +$%d  %s" % [episode.demand_sponsor.to_upper(), Content.DEMANDS[episode.demand]["text"], episode.demand_pays(), "(SO FAR, YES)" if met else "(NOT YET)"]
		_demand.add_theme_color_override("font_color", BroadcastTheme.SAFE if met else BroadcastTheme.GOLD)
	_header.text = "SPONSORS %d/%d  ·  BUDGET $%d" % [season.sponsors.size(), season.sponsor_slots, season.budget]
	# A finale the sponsors have walked out of: they are listed, and greyed.
	var walked := episode != null and episode.twist_has("no_sponsors") and season.state == Season.State.PLAYING
	if walked:
		_header.text = "SPONSORS: SITTING THIS ONE OUT  ·  $%d" % season.budget
	_more.visible = not season.everything and season.sponsor_slots < Content.MAX_SPONSOR_SLOTS - 1
	# A fourth sponsor fills the monitor: everything gets a little smaller so
	# the demand still fits under them.
	var crowded := season.sponsors.size() >= Content.MAX_SPONSOR_SLOTS
	_demand.add_theme_font_size_override("font_size", 10 if crowded else 11)
	for slot in range(_slots.size()):
		var label := _slots[slot]
		var signed := slot < season.sponsors.size()
		label.visible = slot < season.sponsor_slots
		var data: Dictionary = Content.SPONSORS[season.sponsors[slot]] if signed else {}
		label.text = str(data["name"]) if signed else "open slot"
		label.tooltip_text = str(data["text"]) if signed else ""
		label.add_theme_color_override("font_color", BroadcastTheme.TEXT if signed and not walked else BroadcastTheme.MUTED.darkened(0.2))
		label.add_theme_font_size_override("font_size", 12 if crowded else 13)
		if slot < _texts.size():
			_texts[slot].visible = label.visible and signed
			_texts[slot].text = str(data["text"]) if signed else ""
			_texts[slot].add_theme_font_size_override("font_size", 10 if crowded else 11)
			_texts[slot].max_lines_visible = 2 if crowded else -1


## Lights up `sponsor_id`'s slot: its effect just fired.
func pulse(sponsor_id: String) -> void:
	var slot := _ids.find(sponsor_id)
	if slot < 0 or slot >= _slots.size():
		return
	var label := _slots[slot]
	label.modulate = BroadcastTheme.GOLD * 1.6
	label.create_tween().tween_property(label, "modulate", Color.WHITE, 1.2)
