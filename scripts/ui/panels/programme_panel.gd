class_name ProgrammePanel
extends PanelContainer

## The programme monitor: the room on air with the contestants in it (the
## stage), and the roll as it happens. spin() cycles through what a card
## could deal, hush() holds the beat before a roll that could kill, and
## land() shows what it did.

## Emitted each time the spinning number changes, for the tick sound.
signal ticked
## A roll that could kill has stopped on its question mark (true), or the
## result has landed (false): the held breath, for the room to feel.
signal breath(held: bool)

## Seconds between numbers at the start and the end of a spin.
const TICK_FAST := 0.045
const TICK_SLOW := 0.2
const NUMBER_SIZE := 56
const COMPACT_NUMBER_SIZE := 42
const NOTICE_SECONDS := 8.0
## A new room's name and rule come up as the group walks in, stay this long,
## and fade; the name along the top keeps the rule on its tooltip.
const ROOM_TITLE_SECONDS := 5.0
## What a room nobody has walked into yet is called along the top.
const UNSEEN_ROOM := "? ? ?"
## In the compact layout, the width the stage's corner marks take up: LIVE
## on the left, the unrest meter on the right.
const LIVE_MARGIN := 52
const UNREST_MARGIN := 176

## The wide shot of the room and the contestants in it.
var stage: StageView

var _room_labels: Array[Label] = []
var _caption: Label
var _number: Label
var _detail: Label
var _values: Array[int] = []
var _spinning := false
var _elapsed := 0.0
var _duration := 1.0
var _until_tick := 0.0
var _rng := RandomNumberGenerator.new()
var _compact := false
## Seconds a notice has left on the caption line, and what to put back.
var _notice_left := 0.0
var _caption_under_notice := ""
var _color_under_notice := BroadcastTheme.MUTED
var _number_size := NUMBER_SIZE
## The fade of a room's title, while it runs.
var _fade: Tween


## `compact` lays the caption, the number and the detail over the top of the
## stage, for a monitor closer to square. Otherwise the stage sits in the
## middle of one wide row, with the number to its left and the words to its
## right.
func _init(compact := false) -> void:
	_compact = compact
	_number_size = COMPACT_NUMBER_SIZE if compact else NUMBER_SIZE
	_rng.randomize()
	add_theme_stylebox_override("panel", BroadcastTheme.panel_style(8 if compact else 10))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	add_child(column)
	var rooms := HBoxContainer.new()
	rooms.alignment = BoxContainer.ALIGNMENT_CENTER
	rooms.add_theme_constant_override("separation", 8 if compact else 14)
	column.add_child(rooms)
	for index in range(Content.ROOMS_PER_EPISODE):
		if index > 0:
			var arrow := Label.new()
			arrow.text = "▶"
			arrow.add_theme_color_override("font_color", BroadcastTheme.MUTED)
			rooms.add_child(arrow)
		var room := Label.new()
		room.mouse_filter = Control.MOUSE_FILTER_STOP
		BroadcastTheme.headline(room, 13 if compact else 16, BroadcastTheme.MUTED, Color(0, 0, 0, 0.6))
		rooms.add_child(room)
		_room_labels.append(room)
	stage = StageView.new()
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_number = Label.new()
	_number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	BroadcastTheme.headline(_number, _number_size, BroadcastTheme.GOLD)
	if compact:
		# Everything shares one rectangle: the stage, with the words over its top.
		var stack := MarginContainer.new()
		stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
		column.add_child(stack)
		stack.add_child(stage)
		var words := VBoxContainer.new()
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.add_theme_constant_override("separation", 0)
		stack.add_child(words)
		# The caption keeps clear of the stage's own corner marks: LIVE on
		# the left, the unrest meter on the right.
		var clear := MarginContainer.new()
		clear.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clear.add_theme_constant_override("margin_left", LIVE_MARGIN)
		clear.add_theme_constant_override("margin_right", UNREST_MARGIN)
		words.add_child(clear)
		_caption = _side_label(clear, HORIZONTAL_ALIGNMENT_CENTER)
		# Tall enough for the largest number, so nothing below it moves.
		_number.custom_minimum_size = Vector2(0, 62)
		words.add_child(_number)
		_detail = _side_label(words, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		column.add_child(row)
		_number.custom_minimum_size = Vector2(260, 88)
		row.add_child(_number)
		row.add_child(stage)
		var words := VBoxContainer.new()
		words.custom_minimum_size.x = 300
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(words)
		_caption = _side_label(words, HORIZONTAL_ALIGNMENT_LEFT)
		_detail = _side_label(words, HORIZONTAL_ALIGNMENT_LEFT)


## Names the episode's rooms along the top and lights the one on air. Each
## name's tooltip is its rule. The rooms ahead are unknown until the group
## walks into them, except the last, which is always the Finale Stage. A
## room another desk will cut in on is marked.
func set_rooms(episode: Episode) -> void:
	for index in range(_room_labels.size()):
		var label := _room_labels[index]
		var data := episode.room_data(index)
		var cut := index == episode.cut_in_room()
		# With one man, the rooms ahead are on the plan: he can be warned.
		var seen := index <= episode.room or index == episode.room_count() - 1 or episode.solo
		var name := str(data["name"]) if seen else UNSEEN_ROOM
		var rule := str(data["text"]) if seen else "Nobody knows what's in there until the group walks in."
		label.text = "%s ⚠" % name if cut else name
		label.tooltip_text = "%s\n%s" % [rule, cut_in_text(episode)] if cut else rule
		var color := BroadcastTheme.GOLD if index == episode.room else (BroadcastTheme.MUTED.darkened(0.3) if index < episode.room else BroadcastTheme.MUTED)
		label.add_theme_color_override("font_color", BroadcastTheme.DANGER.lightened(0.25) if cut else color)


## The tooltip of the room name at `pixel` along the top (the room's rule),
## or "": the control room shows it where the pointer is on the wall.
func room_tip_at(pixel: Vector2) -> String:
	for label in _room_labels:
		if label.get_global_rect().has_point(pixel):
			return label.tooltip_text
	return ""


## What the coming cut-in is, in a line: who, and how hard.
static func cut_in_text(episode: Episode) -> String:
	var span := episode.cut_in_range()
	return "⚠ DESK %02d CUTS IN THERE: %d-%d TO SOMEONE AT RANDOM" % [int(episode.cut_in["desk"]), span.x, span.y]


## The group has walked into a room: its name and rule come up, and fade
## after ROOM_TITLE_SECONDS. The caption warns of another desk's cut-in in
## the next room, and says when this is the last.
func idle(episode: Episode) -> void:
	_spinning = false
	_notice_left = 0.0
	set_rooms(episode)
	var data := episode.room_data()
	_show(str(data["name"]), _room_size(), BroadcastTheme.GOLD)
	set_detail(str(data["text"]), BroadcastTheme.TEXT)
	_fade_title()
	var caption := PackedStringArray()
	if episode.is_last_room():
		caption.append("LAST ROOM")
	elif episode.cut_in_room() == episode.room + 1:
		caption.append(cut_in_text(episode).replace("THERE", "IN THE NEXT ROOM"))
	# What the room will do as the group leaves it.
	if not episode.threat_text().is_empty():
		caption.append("⚠ " + episode.threat_text().to_upper())
	_caption.text = "  ·  ".join(caption)
	_caption.add_theme_color_override("font_color", _idle_color(episode))


## Fades the room's title in, holds it, and fades it out.
func _fade_title() -> void:
	_number.modulate.a = 0.0
	_detail.modulate.a = 0.0
	_fade = create_tween()
	_fade.tween_property(_number, "modulate:a", 1.0, 0.4)
	_fade.parallel().tween_property(_detail, "modulate:a", 1.0, 0.4)
	_fade.tween_interval(ROOM_TITLE_SECONDS)
	_fade.tween_property(_number, "modulate:a", 0.0, 0.9)
	_fade.parallel().tween_property(_detail, "modulate:a", 0.0, 0.9)


## Anything else put on the monitor stays: a title still fading is stopped.
func _stop_fade() -> void:
	if _fade != null and _fade.is_valid():
		_fade.kill()
	_fade = null
	_number.modulate.a = 1.0
	_detail.modulate.a = 1.0


## Puts `text` on the caption line for a few seconds: what a contestant
## just did against the show. The usual caption comes back after.
func notice(text: String) -> void:
	if _notice_left <= 0.0:
		_caption_under_notice = _caption.text
		_color_under_notice = _caption.get_theme_color("font_color")
	_notice_left = NOTICE_SECONDS
	_caption.text = text
	_caption.add_theme_color_override("font_color", BroadcastTheme.MAGENTA.lightened(0.25))


## The group has stopped in a corridor: name what they've run into.
func corridor(encounter_name: String) -> void:
	_spinning = false
	_notice_left = 0.0
	_caption.text = "IN THE CORRIDOR"
	_caption.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	_show(encounter_name, _room_size() - (8 if encounter_name.length() > 24 else 0), BroadcastTheme.GOLD)
	set_detail("", BroadcastTheme.MUTED)


## Starts the reel over `values` (the damage the card could deal), slowing
## down across `seconds`. `risk` is the chance it kills someone.
func spin(caption: String, values: Array[int], risk: float, seconds: float) -> void:
	_values = values
	_stop_fade()
	_spinning = true
	_notice_left = 0.0
	_elapsed = 0.0
	_duration = maxf(0.05, seconds)
	_until_tick = 0.0
	_caption.text = caption
	_caption.add_theme_color_override("font_color", BroadcastTheme.TEXT)
	_number.add_theme_font_size_override("font_size", _number_size)
	_number.add_theme_color_override("font_color", BroadcastTheme.DANGER if risk > 0.0 else BroadcastTheme.TEXT)
	if risk > 0.0:
		set_detail("%d%% KILL CHANCE" % roundi(risk * 100.0), BroadcastTheme.DANGER)
	else:
		set_detail("", BroadcastTheme.MUTED)


## Stops the reel on a question mark: the held beat before the result.
func hush() -> void:
	_stop_fade()
	_spinning = false
	_number.text = "?"
	breath.emit(true)


func land(text: String, detail: String, color: Color) -> void:
	breath.emit(false)
	_spinning = false
	_show(text, _number_size if text.length() <= 6 else _room_size(), color)
	set_detail(detail, color)


func set_detail(text: String, color: Color) -> void:
	_stop_fade()
	_detail.text = text
	_detail.add_theme_color_override("font_color", color)


func _process(delta: float) -> void:
	if _notice_left > 0.0:
		_notice_left -= delta
		if _notice_left <= 0.0 and not _spinning:
			_caption.text = _caption_under_notice
			_caption.add_theme_color_override("font_color", _color_under_notice)
	if not _spinning or _values.is_empty():
		return
	_elapsed += delta
	_until_tick -= delta
	if _until_tick > 0.0:
		return
	var progress := clampf(_elapsed / _duration, 0.0, 1.0)
	_until_tick = lerpf(TICK_FAST, TICK_SLOW, progress * progress)
	var value := _values[_rng.randi_range(0, _values.size() - 1)]
	_number.text = "-%d" % value if value > 0 else "—"
	ticked.emit()


## The caption's colour while nothing is rolling: a warning if another desk
## cuts in on the next room.
func _idle_color(episode: Episode) -> Color:
	return BroadcastTheme.DANGER.lightened(0.4) if episode.cut_in_room() == episode.room + 1 or not episode.threat.is_empty() else BroadcastTheme.MUTED


## Font size for words (a room's name, MISS) rather than a number.
func _room_size() -> int:
	return 32 if _compact else 40


func _show(text: String, font_size: int, color: Color) -> void:
	_stop_fade()
	_number.text = text
	_number.add_theme_font_size_override("font_size", font_size)
	_number.add_theme_color_override("font_color", color)


func _side_label(parent: Control, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.horizontal_alignment = alignment
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	BroadcastTheme.headline(label, 15, BroadcastTheme.MUTED, Color(0, 0, 0, 0.85))
	parent.add_child(label)
	return label
