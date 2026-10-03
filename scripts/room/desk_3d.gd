class_name Desk3D
extends Node3D

## The playable things on the desk, in 3D: the hand as cue cards propped
## toward the chair, the airtime readout and the next-room button. It has the
## same interface as DeskPanel (show_hand and the three signals), so ShowFlow
## can't tell them apart. The room feeds it the pointer as a ray.

signal card_pressed(hand_index: int)
## -1 when the pointer leaves the cards.
signal card_hovered(hand_index: int)
signal next_pressed

const CARD_SIZE := Vector2(0.115, 0.14)
const CARD_GAP := 0.012
## Cards and the button lean back to face the chair (radians).
const TILT := -0.42
## How far things turn in to face the chair, as a share of the full angle.
const FAN := 0.75
## Metres from the chair to the desk's row, for working out that angle.
const REACH := 0.95
const BUTTON_SIZE := Vector2(0.17, 0.13)
## The row is centred a little left of the desk's middle to leave room for
## the button on the right.
const ROW_CENTRE := -0.02
const BUTTON_X := 0.605
const AIRTIME_X := -0.655
## How wide the block of airtime notes under the dots is, in metres.
const NOTES_WIDTH := 0.13
const LIFT := 0.014
const TEXT_PIXEL := 0.00042
## An index card's ruling: how far down the card the red line is, as a
## share of its height, and how many blue lines there are below it.
const HEADING := 0.37
const RULES := 7

## The ruling, drawn once and laid over every card.
static var _ruled: StandardMaterial3D

var _cards: Array[Node3D] = []
var _rims: Array[StandardMaterial3D] = []
## Each card's stock, and the colour it is when nothing is pointing at it.
var _stocks: Array[StandardMaterial3D] = []
var _papers: Array[Color] = []
## Each card's edge when it isn't the one in hand: its rarity's colour.
var _edges: Array[Color] = []
var _enabled: Array[bool] = []
var _airtime: Label3D
## Airtime as a row of dots, and behind each a soft disc that shows when a
## card would spend it.
const DOT_STEP := 0.024
const MAX_DOTS := 10
var _dot_row: Node3D
var _dots: Array[Label3D] = []
var _halos: Array[Label3D] = []
var _airtime_count := 0
var _spend := 0
var _pulse := 0.0
## What has changed this room's airtime: a stolen mic, a sponsor, an order.
var _notes: Label3D
## The orientation: the one card it wants played (an id), whether it wants
## the next-room button, and whether everything else waits meanwhile.
var coached_card := ""
var coach_next := false
var coach_lock := false
var _button: Node3D
var _button_body: StandardMaterial3D
var _button_label: Label3D
var _hovered := -1
var _selected := -1
var _locked := false
var _button_hot := false
## The last pointer ray, so a rebuilt hand knows what's under the pointer.
var _has_pointer := false
var _origin := Vector3.ZERO
var _direction := Vector3.FORWARD


func _init() -> void:
	_airtime = _text("", 34, BroadcastTheme.CYAN, 0.16)
	# Above the middle of the row, clear of a full hand's first card.
	_airtime.position = Vector3(AIRTIME_X, CARD_SIZE.y * 0.5 + 0.05, 0.0)
	_face(_airtime)
	add_child(_airtime)
	_dot_row = Node3D.new()
	_dot_row.position = Vector3(AIRTIME_X, CARD_SIZE.y * 0.5 + 0.03, 0.0)
	_face(_dot_row)
	add_child(_dot_row)
	for index in range(MAX_DOTS):
		var halo := _text("●", 96, BroadcastTheme.GOLD, 0.08)
		halo.position.z = -0.001
		halo.visible = false
		_dot_row.add_child(halo)
		_halos.append(halo)
		var dot := _text("●", 56, BroadcastTheme.CYAN, 0.04)
		_dot_row.add_child(dot)
		_dots.append(dot)
	set_process(false)
	# What changes airtime, in plain type a size up from the rest of the desk,
	# outlined so it reads over the desk and through the room's grade.
	# The block starts at the left of the airtime dots and reads rightward,
	# so it stays on the screen.
	_notes = _text("", 34, Color("f3e9d2"), NOTES_WIDTH, ThemeDB.fallback_font)
	_notes.outline_size = 12
	_notes.outline_modulate = Color(0.02, 0.01, 0.04, 0.9)
	_notes.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_notes.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_notes.line_spacing = -2.0
	_notes.position = Vector3(AIRTIME_X - 0.085 + NOTES_WIDTH * 0.5, CARD_SIZE.y * 0.5 - 0.004, 0.0)
	_face(_notes)
	add_child(_notes)
	_button = Node3D.new()
	_button.position = Vector3(BUTTON_X, BUTTON_SIZE.y * 0.5, 0.0)
	_face(_button)
	add_child(_button)
	_button.add_child(_slab(BUTTON_SIZE + Vector2(0.008, 0.008), -0.003, _flat(BroadcastTheme.GOLD.darkened(0.25))))
	_button_body = _flat(BroadcastTheme.STUDIO_LIGHT)
	_button.add_child(_slab(BUTTON_SIZE, 0.0, _button_body))
	_button_label = _text("", 44, BroadcastTheme.TEXT, BUTTON_SIZE.x * 0.9)
	_button_label.position.z = 0.0035
	_button.add_child(_button_label)


## Rebuilds the hand. `selected` is the card waiting for a target (-1 for
## none); `locked` disables everything while a roll plays out.
func show_hand(episode: Episode, selected: int, locked: bool) -> void:
	_selected = selected
	_locked = locked
	_airtime.text = "AIRTIME" if episode.airtime > 0 else "AIRTIME\nNONE"
	_airtime_count = mini(episode.airtime, MAX_DOTS)
	_light_dots()
	var notes := episode.desk_notes()
	notes.insert(0, "refills every room")
	_notes.text = "\n".join(notes)
	_button_label.text = "WRAP\nEPISODE" if episode.is_last_room() else "NEXT ROOM\n▶"
	for card in _cards:
		remove_child(card)
		card.queue_free()
	_cards.clear()
	_rims.clear()
	_stocks.clear()
	_papers.clear()
	_edges.clear()
	_enabled.clear()
	var count := episode.hand.size()
	var step := CARD_SIZE.x + CARD_GAP
	for hand_index in range(count):
		var data := episode.card(hand_index)
		var cost := int(data["cost"])
		var wanted := coach_lock and episode.hand[hand_index] == coached_card
		var enabled := not locked and episode.playable(hand_index) and (wanted or not coach_lock)
		var card := Node3D.new()
		card.position = Vector3(ROW_CENTRE + (hand_index - (count - 1) * 0.5) * step, CARD_SIZE.y * 0.5, 0.0)
		_face(card)
		add_child(card)
		var rim := _flat(Color.BLACK)
		card.add_child(_slab(CARD_SIZE + Vector2(0.006, 0.006), -0.003, rim))
		# An index card: coloured stock for the kind of card it is, ruled, and
		# written on by hand. No two are propped quite straight.
		card.rotation.z += (((hand_index * 37) % 5) - 2) * 0.012
		var paper := DeskPanel.stock(data, enabled)
		var stock := _flat(paper)
		card.add_child(_slab(CARD_SIZE, 0.0, stock))
		card.add_child(_ruling())
		var ink := DeskPanel.INK if enabled else DeskPanel.INK.lerp(DeskPanel.SPENT, 0.55)
		# What it costs and its mark across the top, the name in marker under
		# them, and what it does in the rest of the card.
		var price := _text("●".repeat(cost) if cost > 0 else "FREE", 24, ink, CARD_SIZE.x * 0.5, DeskPanel.HAND_FONT)
		price.position = Vector3(-CARD_SIZE.x * 0.5 + 0.019, CARD_SIZE.y * 0.5 - 0.009, 0.0035)
		card.add_child(price)
		var glyph := _text(str(DeskPanel.mark(data)["glyph"]), 24, ink, CARD_SIZE.x * 0.3, DeskPanel.HAND_FONT)
		glyph.position = Vector3(CARD_SIZE.x * 0.5 - 0.012, CARD_SIZE.y * 0.5 - 0.009, 0.0035)
		card.add_child(glyph)
		# Its rarity: stars across the top, and the colour of its edge.
		var rarity := DeskPanel.rarity_mark(data)
		if int(rarity["stars"]) > 0:
			var stars := _text("★".repeat(int(rarity["stars"])), 24, (rarity["ink"] as Color) if enabled else ink, CARD_SIZE.x * 0.4, DeskPanel.HAND_FONT)
			stars.position = Vector3(0.0, CARD_SIZE.y * 0.5 - 0.009, 0.0035)
			card.add_child(stars)
		_edges.append((rarity["edge"] as Color) if int(rarity["stars"]) > 0 else Color("07060c"))
		var title := _text(str(data["name"]).to_upper(), 29, ink, CARD_SIZE.x * 0.94, DeskPanel.MARKER_FONT)
		# The name sits on the red line, however many lines it takes.
		title.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		title.line_spacing = -8.0
		title.position = Vector3(0.0, CARD_SIZE.y * (0.5 - HEADING) + 0.001, 0.0035)
		card.add_child(title)
		var label := _text(str(data["text"]), 27, ink, CARD_SIZE.x * 0.9, DeskPanel.HAND_FONT)
		label.line_spacing = -6.0
		label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		label.position = Vector3(0.0, CARD_SIZE.y * (0.5 - HEADING) - 0.003, 0.0035)
		card.add_child(label)
		# A department's banner over it, stamped above its foot.
		if data.has("banner"):
			var banner := _text(str(Content.DEPARTMENTS[data["banner"]]["short"]).to_upper(), 19, DeskPanel.BANNER_INK if enabled else ink, CARD_SIZE.x * 0.94, DeskPanel.MARKER_FONT)
			banner.position = Vector3(0.0, -CARD_SIZE.y * 0.5 + 0.034, 0.0035)
			card.add_child(banner)
		# A card that can't be played says why on a strip of tape along its
		# foot, in red.
		var reason := episode.blocked_reason(hand_index)
		if wanted and enabled:
			# The orientation's card: a yellow sticker says so.
			card.add_child(_slab(Vector2(CARD_SIZE.x * 0.62, 0.02), 0.003, _flat(Color("fff07a")), -CARD_SIZE.y * 0.5 + 0.014))
			var sticker := _text("PLAY ME", 21, DeskPanel.RED_INK, CARD_SIZE.x, DeskPanel.MARKER_FONT)
			sticker.position = Vector3(0.0, -CARD_SIZE.y * 0.5 + 0.014, 0.006)
			card.add_child(sticker)
		elif not reason.is_empty():
			card.add_child(_slab(Vector2(CARD_SIZE.x * 1.04, 0.02), 0.003, _flat(Color("efe2b0")), -CARD_SIZE.y * 0.5 + 0.012))
			var why := _text(reason, 19, DeskPanel.RED_INK, CARD_SIZE.x, DeskPanel.MARKER_FONT)
			why.position = Vector3(0.0, -CARD_SIZE.y * 0.5 + 0.012, 0.006)
			card.add_child(why)
		_stocks.append(stock)
		_papers.append(paper)
		_cards.append(card)
		_rims.append(rim)
		_enabled.append(enabled)
	_hovered = -1
	if _has_pointer:
		pointer_moved(_origin, _direction)
	_restyle()


## Lights the airtime a card costing `cost` would spend (0 for none).
func show_cost(cost: int) -> void:
	_spend = cost
	set_process(cost > 0)
	_light_dots()


func _process(delta: float) -> void:
	_pulse += delta
	_light_dots()


## Lays the dots out and lights the ones the card in hand would spend: the
## last ones, in gold, or all of them in red if there aren't enough.
func _light_dots() -> void:
	var short := _spend > _airtime_count
	var beat := 0.5 + 0.5 * sin(_pulse * 6.0)
	for index in range(MAX_DOTS):
		var dot := _dots[index]
		var halo := _halos[index]
		dot.visible = index < _airtime_count
		var lit := dot.visible and _spend > 0 and (short or index >= _airtime_count - _spend)
		halo.visible = lit
		var x := (index - (_airtime_count - 1) * 0.5) * DOT_STEP
		dot.position.x = x
		halo.position.x = x
		if not lit:
			dot.modulate = BroadcastTheme.CYAN
			dot.scale = Vector3.ONE
			continue
		var glow := BroadcastTheme.DANGER if short else BroadcastTheme.GOLD
		# A saturated dot in a pale ring: a dim gold disc over the navy desk
		# mixes to brown, so the ring is lightened and kept fairly opaque.
		dot.modulate = glow.lightened(0.15 * beat)
		dot.scale = Vector3.ONE * (1.0 + 0.15 * beat)
		halo.modulate = Color(glow.lightened(0.55), 0.3 + 0.3 * beat)
		halo.scale = Vector3.ONE * (0.9 + 0.2 * beat)


## The pointer moved along this world-space ray.
func pointer_moved(origin: Vector3, direction: Vector3) -> void:
	_has_pointer = true
	_origin = origin
	_direction = direction
	var index := _card_under(origin, direction)
	var hot := Monitor.ray_to_rect(_button, BUTTON_SIZE * 0.5, origin, direction) >= 0.0
	if index == _hovered and hot == _button_hot:
		return
	var changed := index != _hovered
	_hovered = index
	_button_hot = hot
	_restyle()
	if changed:
		card_hovered.emit(index)


func pointer_left() -> void:
	_has_pointer = false
	if _hovered >= 0:
		_hovered = -1
		card_hovered.emit(-1)
	_button_hot = false
	_restyle()


## A click along this ray. Returns whether the desk took it.
func pointer_pressed(origin: Vector3, direction: Vector3) -> bool:
	var index := _card_under(origin, direction)
	if index >= 0:
		if _enabled[index]:
			card_pressed.emit(index)
		return true
	if Monitor.ray_to_rect(_button, BUTTON_SIZE * 0.5, origin, direction) >= 0.0:
		if not _locked and (coach_next or not coach_lock):
			next_pressed.emit()
		return true
	return false


func _card_under(origin: Vector3, direction: Vector3) -> int:
	for index in range(_cards.size()):
		if Monitor.ray_to_rect(_cards[index], CARD_SIZE * 0.5, origin, direction) >= 0.0:
			return index
	return -1


## Lifts and lights the hovered and selected cards, and the button.
func _restyle() -> void:
	for index in range(_cards.size()):
		var raised := index == _selected or (index == _hovered and _enabled[index])
		_cards[index].position.y = CARD_SIZE.y * 0.5 + (LIFT if raised else 0.0)
		# The card in hand has a gold edge; the one under the pointer brightens.
		_stocks[index].albedo_color = _papers[index].lightened(0.35) if raised else _papers[index]
		if index == _selected:
			_rims[index].albedo_color = BroadcastTheme.GOLD
		else:
			_rims[index].albedo_color = BroadcastTheme.GOLD if coach_lock and _enabled[index] else _edges[index]
	var waits := _locked or (coach_lock and not coach_next)
	_button_body.albedo_color = BroadcastTheme.STUDIO if waits else (BroadcastTheme.GOLD.darkened(0.45) if _button_hot else (BroadcastTheme.GOLD.darkened(0.2) if coach_next else BroadcastTheme.STUDIO_LIGHT))
	_button_label.modulate = BroadcastTheme.MUTED.darkened(0.3) if waits else BroadcastTheme.TEXT


## Leans `thing` back and turns it in toward the chair, like a held hand of
## cards, so text near the ends of the desk isn't seen at a slant.
func _face(thing: Node3D) -> void:
	thing.rotation = Vector3(TILT, -atan2(thing.position.x, REACH) * FAN, 0.0)


## The lines of an index card, as a sheet just in front of its stock.
func _ruling() -> MeshInstance3D:
	if _ruled == null:
		var image := Image.create(256, 312, false, Image.FORMAT_RGBA8)
		image.fill(Color(0, 0, 0, 0))
		var red := roundi(image.get_height() * HEADING)
		var gap := (image.get_height() - red - 8.0) / (RULES + 1.0)
		for x in range(6, image.get_width() - 6):
			for thick in range(3):
				image.set_pixel(x, red + thick, DeskPanel.RED_RULE)
			for rule in range(1, RULES + 1):
				for thick in range(2):
					image.set_pixel(x, red + roundi(rule * gap) + thick, DeskPanel.BLUE_RULE)
		_ruled = StandardMaterial3D.new()
		_ruled.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_ruled.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ruled.albedo_texture = ImageTexture.create_from_image(image)
	var sheet := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = CARD_SIZE
	sheet.mesh = quad
	sheet.material_override = _ruled
	sheet.position.z = 0.0024
	return sheet


func _flat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	return material


func _slab(extent: Vector2, depth: float, material: Material, height := 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(extent.x, extent.y, 0.004)
	var slab := MeshInstance3D.new()
	slab.mesh = mesh
	slab.material_override = material
	slab.position = Vector3(0.0, height, depth)
	return slab


## Text `width` metres wide, wrapped and centred, in the headline font
## unless another is given.
func _text(text: String, font_size: int, color: Color, width: float, font: Font = BroadcastTheme.HEADLINE_FONT) -> Label3D:
	var label := Label3D.new()
	label.font = font
	label.font_size = font_size
	label.pixel_size = TEXT_PIXEL
	label.width = width / TEXT_PIXEL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.outline_size = 0
	label.shaded = false
	label.modulate = color
	label.text = text
	return label
