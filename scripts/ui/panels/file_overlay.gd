extends ColorRect

## His file, in the One-Man Show: a manila folder opened over the screen.
## The left page is him (his face, what he wears, his record) and his three
## meters with what each level means; the right page is his quirks, the
## newest stamped JUST IN until the file has been opened once, and what he
## remembers. Opened by clicking his monitor (ShowFlow.open_file), put away
## with the button or Esc. No class_name: ShowFlow preloads it as FileOverlay.

const PAPER := Color("e6dcc2")
const PAPER_RIGHT := Color("ece3cb")
const INK := Color("2a2118")
const FADED := Color("6a5a3a")
const STAMP := Color("a8322a")
const BODY := Color("c0392b")
const NERVE := Color("7d52c8")
const TRUST := Color("1d7a4e")
const BAR_BACK := Color("c9bd9f")
const TYPE_FONT: Font = preload("res://assets/fonts/SpecialElite-Regular.ttf")

signal put_away
## He has changed clothes: the stage should show it.
signal dressed

## His head and shoulders, big, for the file: the portrait on his monitor,
## scaled up.
class Mugshot:
	extends Control
	var contestant: Contestant

	func _init() -> void:
		custom_minimum_size = Vector2(120, 132)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("cfc3a5"))
		draw_rect(Rect2(Vector2.ZERO, size), Color("8a7a5a"), false, 2.0)
		if contestant == null:
			return
		draw_set_transform(Vector2(size.x * 0.5 - 45.0, 6.0), 0.0, Vector2(3.0, 3.0))
		var look := StageView.look_of(contestant)
		var colours: Dictionary = StageView.WardrobeArt.body(look)
		var plain := func(base: Color) -> Color: return base
		draw_rect(Rect2(1.0, 30.0, 28.0, 12.0), colours["torso"])
		StageView.WardrobeArt.paint_head(self, Vector2(15.0, 20.0), look, "calm", plain)
		draw_set_transform(Vector2.ZERO)

var _left: VBoxContainer
var _right: VBoxContainer
var _season: Season
var _episode: Episode
## What he said the last time he was asked to change, if he wouldn't.
var _refused := ""


func _init() -> void:
	visible = false
	color = Color(0.016, 0.012, 0.03, 0.72)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	var spread := HBoxContainer.new()
	spread.add_theme_constant_override("separation", 0)
	centre.add_child(spread)
	_left = _page(spread, PAPER)
	_right = _page(spread, PAPER_RIGHT)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if visible and key != null and key.pressed and key.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()


## Opens his file on how things stand in `season` (and `episode`, if one is
## on: his meters are tonight's).
func open(season: Season, episode: Episode) -> void:
	_season = season
	_episode = episode
	_refused = ""
	_fill(season, episode)
	visible = true


## Puts it back. What was new has now been seen.
func close() -> void:
	visible = false
	put_away.emit()


## How many of his quirks haven't been seen in his file yet.
static func unseen(season: Season) -> int:
	var seen: Array = season.solo_record.get("quirks_seen", [])
	return season.quirk_ids().filter(func(quirk_id: String) -> bool: return not seen.has(quirk_id)).size()


func _fill(season: Season, episode: Episode) -> void:
	for page: VBoxContainer in [_left, _right]:
		for child in page.get_children():
			page.remove_child(child)
			child.queue_free()
	var record := season.solo_record
	var man: Contestant = episode.him() if episode != null else (season.group[0] if not season.group.is_empty() else null)
	var trust := episode.his_trust if episode != null else int(record.get("trust", 0))
	# The left page: him.
	var head := HBoxContainer.new()
	_left.add_child(head)
	var person := Content.Solo.who(record)
	head.add_child(_type("CONTESTANT FILE %04d" % int(person["number"]), 16, INK, true))
	var clone := _type("CLONE %d" % int(record.get("clone", 1)), 16, STAMP)
	clone.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clone.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(clone)
	var who := HBoxContainer.new()
	who.add_theme_constant_override("separation", 16)
	_left.add_child(who)
	var face := Mugshot.new()
	face.contestant = man
	who.add_child(face)
	var about := VBoxContainer.new()
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.add_child(about)
	face.contestant = man
	about.add_child(_type(str(person["name"]).to_upper(), 30, INK, false, BroadcastTheme.HEADLINE_FONT))
	about.add_child(_type("Wears: %s" % _wearing(record), 14, INK))
	about.add_child(_type("%d deaths  ·  %d breaking points  ·  %d escapes  ·  %d seasons" % [int(record.get("deaths", 0)), int(record.get("panics", 0)), int(record.get("escapes", 0)), int(record.get("seasons", 0))], 14, FADED))
	_add_wardrobe(season)
	if man != null:
		_meter("BODY %d / %d" % [maxi(0, man.hp), man.max_hp], _body_word(man), float(maxi(0, man.hp)) / man.max_hp, BODY, "Exactly 1 HP is the jackpot, x10 after a scare. At 0 he goes back in the vat.")
		_meter("NERVE %d / %d" % [man.nerve, man.max_nerve], "x%s ON THE EDGE" % VitalsPanel.number(Content.Solo.nerve_edge(man.nerve)) if Content.Solo.nerve_edge(man.nerve) > 1.0 else "STEADY", float(man.nerve) / maxi(1, man.max_nerve), NERVE, "Frights take it; at 1 he's worth x%s. At 0 he reaches his breaking point: he rises (%d%% now) or breaks." % [VitalsPanel.number(Content.Solo.NERVE_EDGE[1]), roundi(_rise(episode, trust, season) * 100.0)])
	_meter("TRUST %s%d" % ["+" if trust > 0 else "", trust], VitalsPanel.trust_word(trust), (trust - Content.Solo.TRUST_MIN) / float(Content.Solo.TRUST_MAX - Content.Solo.TRUST_MIN), TRUST, "Low, he sulks, steals and runs. High, he plays to the camera and dares you. It lasts from season to season.")
	# The right page: what has happened to him, and what he remembers.
	_right.add_child(_type("QUIRKS  (%d good, %d bad at most)" % [Content.Solo.QUIRK_LIMIT, Content.Solo.QUIRK_LIMIT], 18, INK, true))
	var seen: Array = record.get("quirks_seen", [])
	var quirks: Array = record.get("quirks", [])
	if quirks.is_empty():
		_right.add_child(_type("None yet. What happens to him will leave some: good and bad.", 15, FADED))
	for entry: Dictionary in quirks:
		_right.add_child(_quirk(str(entry["id"]), str(entry.get("how", "")), not seen.has(str(entry["id"]))))
	_right.add_child(_type("HE REMEMBERS", 18, INK, true))
	var memories: Array = record.get("memories", [])
	for memory: String in memories:
		var data: Dictionary = Content.Solo.MEMORIES[memory]
		_right.add_child(_type("%s.  %s" % [data["name"], str(data["text"]).get_slice(".", 0) + "."], 14, INK))
	var left := Content.Solo.MEMORIES.size() - memories.size()
	if left > 0:
		_right.add_child(_type("? ? ?   %d more to find." % left, 14, FADED))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right.add_child(spacer)
	var done := Button.new()
	done.text = "PUT IT BACK ▶"
	done.focus_mode = Control.FOCUS_NONE
	done.size_flags_horizontal = Control.SIZE_SHRINK_END
	done.add_theme_font_size_override("font_size", 18)
	done.pressed.connect(close)
	_right.add_child(done)
	# Everything here has now been seen.
	record["quirks_seen"] = season.quirk_ids()


## What he has to wear, as buttons that put a piece on him or take it off.
func _add_wardrobe(season: Season) -> void:
	var owned := season.wardrobe()
	if owned.is_empty():
		return
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 4)
	row.add_theme_constant_override("v_separation", 4)
	_left.add_child(row)
	row.add_child(_type("WARDROBE:", 13, INK))
	var worn: Array = season.solo_record.get("worn", [])
	for piece_id in owned:
		var piece := Button.new()
		piece.text = str(Content.Solo.WARDROBE[piece_id]["name"])
		piece.toggle_mode = true
		piece.button_pressed = worn.has(piece_id)
		piece.focus_mode = Control.FOCUS_NONE
		piece.add_theme_font_size_override("font_size", 12)
		piece.tooltip_text = "Take it off." if worn.has(piece_id) else "Put it on him."
		piece.pressed.connect(func() -> void:
			if season.dress(piece_id):
				dressed.emit()
			else:
				_refused = "\"Wear it yourself.\" He won't change for you while he doesn't trust you."
			_fill(_season, _episode))
		row.add_child(piece)
	if not _refused.is_empty():
		_left.add_child(_type(_refused, 13, STAMP))


func _rise(episode: Episode, trust: int, season: Season) -> float:
	if episode != null:
		return episode.rise_chance()
	var chance := Content.Solo.RISE_BASE + Content.Solo.RISE_PER_TRUST * maxi(0, trust)
	for quirk_id in season.quirk_ids():
		chance += float(Content.Solo.QUIRKS[quirk_id].get("rise", 0.0))
	if season.has_quirk("flinch"):
		chance += Content.Solo.FLINCH_RISE
	return clampf(chance, Content.Solo.RISE_LIMITS.x, Content.Solo.RISE_LIMITS.y)


func _body_word(man: Contestant) -> String:
	if not man.is_alive():
		return "IN THE VAT"
	var multiplier := Content.close_call_multiplier(man.hp, man.max_hp, [], true)
	return "x%s  %s" % [VitalsPanel.number(multiplier), Content.close_call_label(multiplier)]


## What he wears, in words: the default until something changes it.
func _wearing(record: Dictionary) -> String:
	var worn: Array = record.get("worn", [])
	if worn.is_empty():
		return "the default. A plain blue shirt, black hair."
	var pieces := PackedStringArray()
	for piece_id: String in worn:
		pieces.append(str(Content.Solo.WARDROBE[piece_id]["name"]))
	return "the default, with %s." % ", ".join(pieces)


func _meter(title: String, word: String, share: float, colour: Color, explain: String) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	_left.add_child(box)
	var row := HBoxContainer.new()
	box.add_child(row)
	row.add_child(_type(title, 18, colour, true, null))
	var right := _type(word, 16, INK, true, null)
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(right)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 16
	bar.max_value = 1.0
	bar.value = clampf(share, 0.0, 1.0)
	var back := StyleBoxFlat.new()
	back.bg_color = BAR_BACK
	var fill := StyleBoxFlat.new()
	fill.bg_color = colour
	bar.add_theme_stylebox_override("background", back)
	bar.add_theme_stylebox_override("fill", fill)
	box.add_child(bar)
	box.add_child(_type(explain, 14, FADED, false, null))


func _quirk(quirk_id: String, how: String, fresh: bool) -> Control:
	var data: Dictionary = Content.Solo.QUIRKS[quirk_id]
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("fff6dc") if fresh else Color("f3ead2")
	style.border_color = STAMP if fresh else Color("c2b48f")
	style.set_border_width_all(2 if fresh else 1)
	style.set_content_margin_all(8)
	card.add_theme_stylebox_override("panel", style)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 1)
	card.add_child(lines)
	var top := HBoxContainer.new()
	lines.add_child(top)
	top.add_child(_type("%s  %s" % ["+" if data["good"] else "-", data["name"]], 17, TRUST if data["good"] else STAMP, true, null))
	if fresh:
		var stamp := _type("JUST IN", 13, STAMP)
		stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		stamp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(stamp)
	lines.add_child(_type(str(data["text"]), 14, INK, false, null))
	if not how.is_empty():
		lines.add_child(_type(how, 12, FADED))
	return card


func _page(parent: Control, paper: Color) -> VBoxContainer:
	var sheet := PanelContainer.new()
	sheet.custom_minimum_size = Vector2(460, 620)
	var style := StyleBoxFlat.new()
	style.bg_color = paper
	style.set_content_margin_all(24)
	style.shadow_color = Color(0, 0, 0, 0.6)
	style.shadow_size = 14
	sheet.add_theme_stylebox_override("panel", style)
	parent.add_child(sheet)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 12)
	sheet.add_child(page)
	return page


## A line of the file: typewritten unless `font` says otherwise (null is
## the theme's own, for what has to be read at a glance).
func _type(text: String, font_size: int, colour: Color, bold := false, font: Font = TYPE_FONT) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 120
	if font != null:
		label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	if bold:
		label.add_theme_constant_override("outline_size", 0)
	return label
