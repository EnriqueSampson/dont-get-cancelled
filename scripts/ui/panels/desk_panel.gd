class_name DeskPanel
extends HBoxContainer

## The desk: airtime, the hand of cards and the button that moves the show on.
## It also holds what every card in the game is made from (card(), mark(),
## dress()), so the hand, the shop and the deck wall all show the same cards.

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
## The ink a department's banner is stamped in.
const BANNER_INK := Color("1f4fa8")
## A card that can't be played, or a price that can't be paid: the card
## stock goes this far toward grey.
const SPENT := Color("77757d")
## How a card's rarity shows, by Content.RARITIES index: the colour of its
## edge (none for a common card), the ink its stars are written in on the
## card's stock, and how many stars.
const RARITY_MARKS: Array[Dictionary] = [
	{"edge": Color(0, 0, 0, 0.35), "ink": Color("17161d"), "stars": 0},
	{"edge": Color("6aa8ff"), "ink": Color("2a5ab0"), "stars": 1},
	{"edge": Color("f0a020"), "ink": Color("a86200"), "stars": 2},
	{"edge": Color("ff3d8b"), "ink": Color("c4186a"), "stars": 3},
]
const RED_RULE := Color(0.86, 0.26, 0.26, 0.75)
const BLUE_RULE := Color(0.25, 0.42, 0.8, 0.3)
## A card in the hand, in pixels. Narrow enough for a full hand of eight to
## fit the desk. Other places show it bigger (card()'s "zoom").
const CARD_SIZE := Vector2(108, 146)
## On a card that size: how far down the red line is before the card has
## been laid out, and how far apart the blue ones are.
const HEADING_HEIGHT := 54.0
const RULE_GAP := 13.0

var _airtime: Label
var _dots: Dots
## What has changed this room's airtime: a stolen mic, a sponsor, an order.
var _notes: Label
var _hand: HBoxContainer
var _next: Button
## The orientation: the one card it wants played (an id), whether it wants
## the next-room button, and whether everything else waits meanwhile.
var coached_card := ""
var coach_next := false
var coach_lock := false


## How each kind of card (Content.kind_of) is marked.
const KIND_MARKS := {
	"heal": {"glyph": "✚", "color": BroadcastTheme.SAFE, "stock": Color("b9f2b0"), "kind": "A heal"},
	"shock": {"glyph": "⚡", "color": Color("ffe14a"), "stock": Color("fff27a"), "kind": "Shock"},
	"water": {"glyph": "≈", "color": Color("4fb4ff"), "stock": Color("9fe3f5"), "kind": "Water"},
	"bleed": {"glyph": "♦", "color": BroadcastTheme.DANGER, "stock": Color("ffa59a"), "kind": "Bleeding"},
	"defiance": {"glyph": "⚑", "color": Color("ff6da8"), "stock": Color("ff9fd0"), "kind": "Defiance"},
	"setup": {"glyph": "★", "color": BroadcastTheme.GOLD, "stock": Color("f3d58a"), "kind": "A set-up"},
	"wide": {"glyph": "?", "color": BroadcastTheme.MAGENTA, "stock": Color("e3acff"), "kind": "A wide roll"},
	"exact": {"glyph": "◎", "color": BroadcastTheme.CYAN, "stock": Color("a8d8ff"), "kind": "Exact damage"},
	"all": {"glyph": "✱", "color": Color("ff9a3d"), "stock": Color("ffbf80"), "kind": "Hits everyone"},
	"plain": {"glyph": "▲", "color": BroadcastTheme.TEXT, "stock": Color("f6f1e3"), "kind": "A plain hit"},
	"tool": {"glyph": "⚙", "color": Color("9aa3b5"), "stock": Color("d9dde6"), "kind": "A tool, one use"},
	# The One-Man Show's.
	"fright": {"glyph": "!", "color": Color("b48cff"), "stock": Color("d6c7ff"), "kind": "A fright"},
	"laugh": {"glyph": "♪", "color": Color("ff8a3d"), "stock": Color("ffd7a8"), "kind": "A laugh at his expense"},
	"heart": {"glyph": "♥", "color": Color("ff5f8f"), "stock": Color("ffc9d6"), "kind": "Kindness"},
	"nudge": {"glyph": "→", "color": BroadcastTheme.CYAN, "stock": Color("c8f0f0"), "kind": "Changes his mind"},
}


## A card's mark, as {glyph, color, stock, kind}: a glyph and a colour for
## the kind of card it is, the colour of the index card it is written on,
## and the kind in words. A plain hit is on cream; every other kind has a
## colour of its own, so a hand or a deck can be read at a glance.
static func mark(data: Dictionary) -> Dictionary:
	return KIND_MARKS[Content.kind_of(data)]


## A card's rarity marks, from RARITY_MARKS, with the rarity's "name".
static func rarity_mark(data: Dictionary) -> Dictionary:
	var index := clampi(int(data.get("rarity", 0)), 0, RARITY_MARKS.size() - 1)
	var out: Dictionary = RARITY_MARKS[index].duplicate()
	out["name"] = str(Content.RARITIES[index]["name"]).capitalize()
	return out


## The colour of a card's stock as it is shown: greyer when it can't be
## used, a little brighter under the pointer.
static func stock(data: Dictionary, usable: bool, lit := false) -> Color:
	var paper: Color = mark(data)["stock"]
	if not usable:
		return paper.lerp(SPENT, 0.62)
	return paper.lightened(0.35) if lit else paper


## Makes a button look like an index card for `data`: its stock for a
## background, ink for its text, handwriting for its font. For a button
## whose text is all there is to it (a chip with a card's name on it).
static func dress(button: Button, data: Dictionary, font_size := 14) -> void:
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = stock(data, state != "disabled", state.begins_with("hover"))
		style.set_corner_radius_all(3)
		# A rarer card has a coloured edge; the one in hand has a gold one.
		var rare := int(rarity_mark(data)["stars"]) > 0
		style.set_border_width_all(4 if state.contains("pressed") else (3 if rare else 1))
		var edge: Color = rarity_mark(data)["edge"]
		style.border_color = BroadcastTheme.GOLD if state.contains("pressed") else (edge if state != "disabled" else edge.lerp(SPENT, 0.5))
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


## An index card for `data` (a card from Content.card), as a button.
## `options`, all optional: "zoom" (1 is the hand's size), "reason" (why it
## can't be used: written on it in red), "usable" (false greys it out and
## disables it; by default a card with a reason isn't usable), "tag" (a
## price or a word on a sticker at its foot).
static func card(data: Dictionary, options := {}) -> Button:
	var zoom := float(options.get("zoom", 1.0))
	var reason := str(options.get("reason", ""))
	var usable: bool = options.get("usable", reason.is_empty())
	var button := Button.new()
	button.custom_minimum_size = CARD_SIZE * zoom
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = not usable
	button.tooltip_text = "%s.  %s.  %s" % [rarity_mark(data)["name"], mark(data)["kind"], data["text"]]
	if data.has("banner"):
		button.tooltip_text += "\n%s's banner: %s" % [str(Content.DEPARTMENTS[data["banner"]]["name"]).capitalize(), Content.DEPARTMENTS[data["banner"]]["text"]]
	dress(button, data)
	button.add_child(_face(data, reason, usable, zoom, str(options.get("tag", ""))))
	return button


## Airtime as a row of dots. The ones a card would spend glow and pulse;
## if there aren't enough for it, they all go red.
class Dots:
	extends Control

	const RADIUS := 6.0
	const STEP := 17.0

	var count := 0:
		set(value):
			count = value
			custom_minimum_size = Vector2(maxf(1, count) * STEP, RADIUS * 2.0 + 10.0)
			queue_redraw()
	## How many of them the card in hand would spend (0 for none).
	var spend := 0:
		set(value):
			spend = value
			set_process(spend > 0)
			queue_redraw()
	var _time := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_process(false)

	func _process(delta: float) -> void:
		_time += delta
		queue_redraw()

	func _draw() -> void:
		var short := spend > count
		var pulse := 0.5 + 0.5 * sin(_time * 6.0)
		for index in range(count):
			var centre := Vector2(RADIUS + 2.0 + index * STEP, size.y * 0.5)
			# The dots that would go are the last ones.
			var lit := spend > 0 and (short or index >= count - spend)
			if not lit:
				draw_circle(centre, RADIUS, BroadcastTheme.CYAN)
				continue
			var glow := BroadcastTheme.DANGER if short else BroadcastTheme.GOLD
			for ring in range(3):
				draw_circle(centre, RADIUS + 2.0 + ring * 2.0 + pulse * 2.0, Color(glow, 0.22 - ring * 0.06))
			draw_circle(centre, RADIUS + pulse, glow.lightened(0.25 + 0.3 * pulse))


## An index card's ruling: a red line under the heading and blue lines to
## write on.
class Ruling:
	extends Control

	## The card's name: the red line goes under it, wherever it ends.
	var heading: Control
	var zoom := 1.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var red := HEADING_HEIGHT * zoom
		if heading != null and heading.size.y > 0.0:
			red = heading.global_position.y - global_position.y + heading.size.y + 1.0
		draw_line(Vector2(2.0, red), Vector2(size.x - 2.0, red), RED_RULE, 1.5 * zoom)
		var line := red + RULE_GAP * zoom
		while line < size.y - 4.0:
			draw_line(Vector2(2.0, line), Vector2(size.x - 2.0, line), BLUE_RULE, 1.0)
			line += RULE_GAP * zoom


## What is written on an index card: what it costs and its mark across the
## top, its name in marker above the red line, what it does in pen on the
## lines below, and at its foot why it can't be played (in red) or a
## sticker with `tag` on it.
static func _face(data: Dictionary, reason: String, usable: bool, zoom: float, tag: String) -> Control:
	var cost := int(data["cost"])
	var ink := INK if usable else INK.lerp(SPENT, 0.55)
	var face := Control.new()
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ruling := Ruling.new()
	ruling.zoom = zoom
	face.add_child(ruling)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, roundi(5 * zoom))
	column.add_theme_constant_override("separation", 0)
	face.add_child(column)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.custom_minimum_size.y = 15.0 * zoom
	column.add_child(top)
	var price := _written("●".repeat(cost) if cost > 0 else "FREE", HAND_FONT, roundi(12 * zoom), ink)
	price.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	top.add_child(price)
	# Its rarity in stars, between what it costs and its kind.
	var rarity := rarity_mark(data)
	if int(rarity["stars"]) > 0:
		var stars := _written("★".repeat(int(rarity["stars"])), HAND_FONT, roundi(12 * zoom), (rarity["ink"] as Color) if usable else ink)
		stars.autowrap_mode = TextServer.AUTOWRAP_OFF
		top.add_child(stars)
		var even := Control.new()
		even.mouse_filter = Control.MOUSE_FILTER_IGNORE
		even.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(even)
	top.add_child(_written(str(mark(data)["glyph"]), HAND_FONT, roundi(12 * zoom), ink))
	# The heading sits on the red line, however many lines the name takes.
	var title := _written(str(data["name"]).to_upper(), MARKER_FONT, roundi(11 * zoom), ink)
	title.add_theme_constant_override("line_spacing", roundi(-6 * zoom))
	title.custom_minimum_size.y = 30.0 * zoom
	title.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	column.add_child(title)
	ruling.heading = title
	title.resized.connect(ruling.queue_redraw)
	title.item_rect_changed.connect(ruling.queue_redraw)
	var body := _written(str(data["text"]), HAND_FONT, roundi(12 * zoom), ink)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	body.add_theme_constant_override("line_spacing", roundi(-4 * zoom))
	body.custom_minimum_size.y = 4.0
	body.clip_text = true
	column.add_child(body)
	# A department's banner over it, stamped along the foot.
	if data.has("banner"):
		column.add_child(_written(str(Content.DEPARTMENTS[data["banner"]]["short"]).to_upper(), MARKER_FONT, roundi(10 * zoom), BANNER_INK if usable else ink))
	if not reason.is_empty():
		column.add_child(_written(reason, MARKER_FONT, roundi(10 * zoom), RED_INK))
	if not tag.is_empty():
		# A sticker, the way a shop marks a price.
		var sticker := PanelContainer.new()
		sticker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sticker.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var paper := StyleBoxFlat.new()
		paper.bg_color = Color("fff07a") if usable else Color("d8d2b0")
		paper.set_corner_radius_all(2)
		paper.set_content_margin_all(1)
		paper.content_margin_left = 7
		paper.content_margin_right = 7
		paper.shadow_color = Color(0, 0, 0, 0.3)
		paper.shadow_size = 2
		sticker.add_theme_stylebox_override("panel", paper)
		# A price is a few characters on a small sticker; anything longer is a
		# strip across the card, wrapped.
		var short := tag.length() <= 8
		var words := _written(tag, MARKER_FONT if short else HAND_FONT, roundi((12 if short else 11) * zoom), RED_INK if usable else ink)
		if short:
			words.autowrap_mode = TextServer.AUTOWRAP_OFF
		else:
			sticker.size_flags_horizontal = Control.SIZE_FILL
			words.add_theme_constant_override("line_spacing", roundi(-4 * zoom))
		sticker.add_child(words)
		column.add_child(sticker)
	return face


static func _written(text: String, font: Font, font_size: int, ink: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", ink)
	return label


func _init() -> void:
	add_theme_constant_override("separation", 14)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 150
	add_child(left)
	var meter := HBoxContainer.new()
	meter.add_theme_constant_override("separation", 8)
	left.add_child(meter)
	_airtime = Label.new()
	BroadcastTheme.headline(_airtime, 22, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
	meter.add_child(_airtime)
	_dots = Dots.new()
	_dots.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter.add_child(_dots)
	_notes = Label.new()
	_notes.add_theme_font_size_override("font_size", 12)
	_notes.add_theme_color_override("font_color", BroadcastTheme.MAGENTA.lightened(0.25))
	left.add_child(_notes)
	var hint := Label.new()
	hint.text = "A card costs the ● in its corner. Airtime refills in every room. Hover a card to see what it's worth on each contestant."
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
	_next.custom_minimum_size = Vector2(170, CARD_SIZE.y)
	_next.add_theme_font_size_override("font_size", 22)
	_next.focus_mode = Control.FOCUS_NONE
	_next.pressed.connect(func() -> void: next_pressed.emit())
	add_child(_next)


## Lights the airtime a card costing `cost` would spend (0 for none).
func show_cost(cost: int) -> void:
	_dots.spend = cost


## Rebuilds the hand. `selected` is the card waiting for a target (-1 for
## none); `locked` disables everything while a roll plays out.
func show_hand(episode: Episode, selected: int, locked: bool) -> void:
	_airtime.text = "AIRTIME" if episode.airtime > 0 else "AIRTIME  NONE"
	_dots.count = episode.airtime
	_notes.text = "\n".join(episode.desk_notes())
	_notes.visible = not _notes.text.is_empty()
	_next.text = "WRAP\nEPISODE" if episode.is_last_room() else "NEXT ROOM\n▶"
	_next.disabled = locked or (coach_lock and not coach_next)
	_next.add_theme_color_override("font_color", BroadcastTheme.GOLD if coach_next else BroadcastTheme.TEXT)
	for child in _hand.get_children():
		_hand.remove_child(child)
		child.queue_free()
	for hand_index in range(episode.hand.size()):
		var data := episode.card(hand_index)
		var reason := episode.blocked_reason(hand_index)
		var wanted := coach_lock and episode.hand[hand_index] == coached_card
		var button := card(data, {"reason": reason, "usable": not locked and reason.is_empty() and (wanted or not coach_lock), "tag": "PLAY ME" if wanted and not locked else ""})
		button.toggle_mode = true
		button.button_pressed = hand_index == selected
		button.tooltip_text = str(data["text"])
		button.pressed.connect(func() -> void: card_pressed.emit(hand_index))
		button.mouse_entered.connect(func() -> void: card_hovered.emit(hand_index))
		button.mouse_exited.connect(func() -> void: card_hovered.emit(-1))
		_hand.add_child(button)
