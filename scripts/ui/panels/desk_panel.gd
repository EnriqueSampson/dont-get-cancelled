class_name DeskPanel
extends HBoxContainer

## The desk: airtime, the hand of cards and the button that moves the show on.

signal card_pressed(hand_index: int)
## -1 when the mouse leaves a card.
signal card_hovered(hand_index: int)
signal next_pressed

## The cards are index cards, the kind a writers' room pins to a board: a
## red line under the heading, blue rules below it, coloured stock for the
## kind of card. They are written by hand: the name in marker, the rest in
## pen.
const MARKER_FONT: FontFile = preload("res://assets/fonts/PermanentMarker-Regular.ttf")
const HAND_FONT: FontFile = preload("res://assets/fonts/PatrickHand-Regular.ttf")
const INK := Color("17161d")
const RED_INK := Color("c4281c")
## A card that can't be played, or a price that can't be paid: the card
## stock goes this far toward grey.
const SPENT := Color("77757d")
const RED_RULE := Color(0.86, 0.26, 0.26, 0.75)
const BLUE_RULE := Color(0.25, 0.42, 0.8, 0.3)
## On the flat screen's cards: how far down the red line is before the
## card has been laid out, and how far apart the blue ones are, in pixels.
const HEADING_HEIGHT := 54.0
const RULE_GAP := 13.0

var _airtime: Label
## What has changed this room's airtime: a stolen mic, a sponsor, an order.
var _notes: Label
var _hand: HBoxContainer
var _next: Button


## A card's mark, as {glyph, color, stock}: a glyph and a colour for the
## kind of card it is, and the colour of the cue card it is written on. A
## plain hit is on cream; every other kind has a colour of its own, so a
## hand or a deck can be read at a glance.
static func mark(data: Dictionary) -> Dictionary:
	if data.has("heal_min"):
		return {"glyph": "✚", "color": BroadcastTheme.SAFE, "stock": Color("b9f2b0")}
	if data.has("shock"):
		return {"glyph": "⚡", "color": Color("ffe14a"), "stock": Color("fff27a")}
	if data.has("wet"):
		return {"glyph": "≈", "color": Color("4fb4ff"), "stock": Color("9fe3f5")}
	if data.has("bleed") or data.has("per_bleed"):
		return {"glyph": "♦", "color": BroadcastTheme.DANGER, "stock": Color("ffa59a")}
	if data.has("calm") or data.has("rile") or data.has("cow"):
		return {"glyph": "⚑", "color": BroadcastTheme.MAGENTA.lightened(0.25), "stock": Color("ff9fd0")}
	if str(data["target"]) == "none" or data.has("spotlight") or data.has("fear") or data.has("replay"):
		return {"glyph": "★", "color": BroadcastTheme.GOLD, "stock": Color("f3d58a")}
	if data.has("coin") or data.has("extremes") or int(data.get("max", 0)) - int(data.get("min", 0)) >= 8:
		return {"glyph": "?", "color": BroadcastTheme.MAGENTA, "stock": Color("e3acff")}
	if data.has("half") or data.has("finish") or int(data.get("min", 0)) == int(data.get("max", 1)):
		return {"glyph": "◎", "color": BroadcastTheme.CYAN, "stock": Color("a8d8ff")}
	if str(data["target"]) == "all":
		return {"glyph": "✱", "color": Color("ff9a3d"), "stock": Color("ffbf80")}
	return {"glyph": "▲", "color": BroadcastTheme.TEXT, "stock": Color("f6f1e3")}


## The colour of a card's stock as it is shown: greyer when it can't be
## used, a little brighter under the pointer.
static func stock(data: Dictionary, usable: bool, lit := false) -> Color:
	var paper: Color = mark(data)["stock"]
	if not usable:
		return paper.lerp(SPENT, 0.62)
	return paper.lightened(0.35) if lit else paper


## Makes a button look like an index card for `data`: its stock for a
## background, ink for its text, handwriting for its font. For a button
## whose text is all there is to it (the shop's offers, the deck's chips).
static func dress(button: Button, data: Dictionary, font_size := 14) -> void:
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = stock(data, state != "disabled", state.begins_with("hover"))
		style.set_corner_radius_all(3)
		style.set_border_width_all(3 if state.contains("pressed") else 1)
		style.border_color = BroadcastTheme.GOLD if state.contains("pressed") else Color(0, 0, 0, 0.35)
		style.set_content_margin_all(7)
		style.shadow_color = Color(0, 0, 0, 0.35)
		style.shadow_size = 3
		style.shadow_offset = Vector2(1, 2)
		button.add_theme_stylebox_override(state, style)
	button.add_theme_font_override("font", HAND_FONT)
	button.add_theme_font_size_override("font_size", font_size)
	for colour: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(colour, INK)
	button.add_theme_color_override("font_disabled_color", INK.lerp(SPENT, 0.55))


func _init() -> void:
	add_theme_constant_override("separation", 14)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 150
	add_child(left)
	_airtime = Label.new()
	BroadcastTheme.headline(_airtime, 22, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
	left.add_child(_airtime)
	_notes = Label.new()
	_notes.add_theme_font_size_override("font_size", 12)
	_notes.add_theme_color_override("font_color", BroadcastTheme.MAGENTA.lightened(0.25))
	left.add_child(_notes)
	var hint := Label.new()
	hint.text = "Hover a card for the odds. Right-click to put it back."
	hint.custom_minimum_size.x = 150
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	left.add_child(hint)
	_hand = HBoxContainer.new()
	_hand.add_theme_constant_override("separation", 8)
	_hand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_hand)
	_next = Button.new()
	_next.custom_minimum_size = Vector2(170, 146)
	_next.add_theme_font_size_override("font_size", 22)
	_next.focus_mode = Control.FOCUS_NONE
	_next.pressed.connect(func() -> void: next_pressed.emit())
	add_child(_next)


## Rebuilds the hand. `selected` is the card waiting for a target (-1 for
## none); `locked` disables everything while a roll plays out.
func show_hand(episode: Episode, selected: int, locked: bool) -> void:
	_airtime.text = "AIRTIME  " + ("●".repeat(episode.airtime) if episode.airtime > 0 else "NONE")
	_notes.text = "\n".join(episode.desk_notes())
	_notes.visible = not _notes.text.is_empty()
	_next.text = "WRAP\nEPISODE" if episode.is_last_room() else "NEXT ROOM\n▶"
	_next.disabled = locked
	for child in _hand.get_children():
		_hand.remove_child(child)
		child.queue_free()
	for hand_index in range(episode.hand.size()):
		var data: Dictionary = Content.card(episode.hand[hand_index])
		var cost := int(data["cost"])
		var reason := episode.blocked_reason(hand_index)
		var usable := not locked and reason.is_empty()
		var button := Button.new()
		# Narrow enough for a full hand of eight to fit the desk.
		button.custom_minimum_size = Vector2(108, 146)
		button.toggle_mode = true
		button.button_pressed = hand_index == selected
		dress(button, data)
		button.tooltip_text = str(data["text"])
		button.disabled = not usable
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(func() -> void: card_pressed.emit(hand_index))
		button.mouse_entered.connect(func() -> void: card_hovered.emit(hand_index))
		button.mouse_exited.connect(func() -> void: card_hovered.emit(-1))
		button.add_child(_face(data, cost, reason, usable))
		_hand.add_child(button)


## An index card's ruling: a red line under the heading and blue lines to
## write on.
class Ruling:
	extends Control

	## The card's name: the red line goes under it, wherever it ends.
	var heading: Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var red := HEADING_HEIGHT
		if heading != null and heading.size.y > 0.0:
			red = heading.global_position.y - global_position.y + heading.size.y + 1.0
		draw_line(Vector2(2.0, red), Vector2(size.x - 2.0, red), RED_RULE, 1.5)
		var line := red + RULE_GAP
		while line < size.y - 4.0:
			draw_line(Vector2(2.0, line), Vector2(size.x - 2.0, line), BLUE_RULE, 1.0)
			line += RULE_GAP


## What is written on an index card: what it costs and its mark across the
## top, its name in marker above the red line, what it does in pen on the
## lines below, and, if it can't be played, why, in red.
func _face(data: Dictionary, cost: int, reason: String, usable: bool) -> Control:
	var ink := INK if usable else INK.lerp(SPENT, 0.55)
	var card := Control.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ruling := Ruling.new()
	card.add_child(ruling)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
	column.add_theme_constant_override("separation", 0)
	card.add_child(column)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(top)
	top.custom_minimum_size.y = 15.0
	var price := _written("●".repeat(cost) if cost > 0 else "FREE", HAND_FONT, 12, ink)
	price.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	top.add_child(price)
	top.add_child(_written(str(mark(data)["glyph"]), HAND_FONT, 12, ink))
	# The heading sits on the red line, however many lines the name takes.
	var title := _written(str(data["name"]).to_upper(), MARKER_FONT, 11, ink)
	title.add_theme_constant_override("line_spacing", -6)
	title.custom_minimum_size.y = 30.0
	title.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	column.add_child(title)
	ruling.heading = title
	title.resized.connect(ruling.queue_redraw)
	title.item_rect_changed.connect(ruling.queue_redraw)
	var body := _written(str(data["text"]), HAND_FONT, 12, ink)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	body.add_theme_constant_override("line_spacing", -4)
	body.custom_minimum_size.y = 4.0
	body.clip_text = true
	column.add_child(body)
	if not reason.is_empty():
		column.add_child(_written(reason, MARKER_FONT, 10, RED_INK))
	return card


func _written(text: String, font: Font, font_size: int, ink: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", ink)
	return label
