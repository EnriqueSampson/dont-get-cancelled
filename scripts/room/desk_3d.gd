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
const LIFT := 0.014
const TEXT_PIXEL := 0.00042

var _cards: Array[Node3D] = []
var _rims: Array[StandardMaterial3D] = []
var _enabled: Array[bool] = []
var _airtime: Label3D
## What has changed this room's airtime: a stolen mic, a sponsor, an order.
var _notes: Label3D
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
	_airtime.position = Vector3(AIRTIME_X, CARD_SIZE.y * 0.5 + 0.04, 0.0)
	_face(_airtime)
	add_child(_airtime)
	_notes = _text("", 20, BroadcastTheme.MAGENTA.lightened(0.25), 0.17)
	_notes.position = Vector3(AIRTIME_X, CARD_SIZE.y * 0.5 - 0.012, 0.0)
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
	_airtime.text = "AIRTIME\n" + ("●".repeat(episode.airtime) if episode.airtime > 0 else "NONE")
	_notes.text = "\n".join(episode.airtime_notes)
	_button_label.text = "WRAP\nEPISODE" if episode.is_last_room() else "NEXT ROOM\n▶"
	for card in _cards:
		remove_child(card)
		card.queue_free()
	_cards.clear()
	_rims.clear()
	_enabled.clear()
	var count := episode.hand.size()
	var step := CARD_SIZE.x + CARD_GAP
	for hand_index in range(count):
		var data: Dictionary = Content.card(episode.hand[hand_index])
		var cost := int(data["cost"])
		var enabled := not locked and episode.playable(hand_index)
		var card := Node3D.new()
		card.position = Vector3(ROW_CENTRE + (hand_index - (count - 1) * 0.5) * step, CARD_SIZE.y * 0.5, 0.0)
		_face(card)
		add_child(card)
		var rim := _flat(Color.BLACK)
		card.add_child(_slab(CARD_SIZE + Vector2(0.008, 0.008), -0.003, rim))
		var body := BroadcastTheme.STUDIO_LIGHT if enabled else BroadcastTheme.STUDIO
		card.add_child(_slab(CARD_SIZE, 0.0, _flat(BroadcastTheme.MAGENTA.darkened(0.25) if hand_index == selected else body)))
		# The name under the band, and what it does in the rest of the card.
		var ink := BroadcastTheme.TEXT if enabled else BroadcastTheme.MUTED.darkened(0.3)
		var title := _text(str(data["name"]).to_upper(), 32, (BroadcastTheme.GOLD if enabled else ink) if hand_index != selected else BroadcastTheme.TEXT, CARD_SIZE.x * 0.92)
		title.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		title.position = Vector3(0.0, CARD_SIZE.y * 0.5 - 0.019, 0.0035)
		card.add_child(title)
		var label := _text(str(data["text"]), 25, ink, CARD_SIZE.x * 0.88)
		label.position = Vector3(0.0, -0.022, 0.0035)
		# A band along the top in the colour of the card's kind, with its glyph.
		var mark := DeskPanel.mark(data)
		var kind: Color = mark["color"]
		card.add_child(_slab(Vector2(CARD_SIZE.x, 0.013), 0.003, _flat(kind if enabled else kind.darkened(0.6)), CARD_SIZE.y * 0.5 - 0.0065))
		var glyph := _text(str(mark["glyph"]), 26, Color("07060c"), CARD_SIZE.x)
		glyph.position = Vector3(0.0, CARD_SIZE.y * 0.5 - 0.0065, 0.006)
		card.add_child(glyph)
		# What it costs, at the left end of the band: a pip for each airtime.
		var price := _text("●".repeat(cost) if cost > 0 else "FREE", 22, Color("07060c"), CARD_SIZE.x)
		price.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		price.position = Vector3(0.006, CARD_SIZE.y * 0.5 - 0.0065, 0.006)
		card.add_child(price)
		card.add_child(label)
		# A card that can't be played says why, in a band along its foot.
		var reason := episode.blocked_reason(hand_index)
		if not reason.is_empty():
			card.add_child(_slab(Vector2(CARD_SIZE.x, 0.022), 0.003, _flat(BroadcastTheme.DANGER.darkened(0.55)), -CARD_SIZE.y * 0.5 + 0.011))
			var why := _text(reason, 22, BroadcastTheme.TEXT, CARD_SIZE.x * 0.96)
			why.position = Vector3(0.0, -CARD_SIZE.y * 0.5 + 0.011, 0.006)
			card.add_child(why)
		_cards.append(card)
		_rims.append(rim)
		_enabled.append(enabled)
	_hovered = -1
	if _has_pointer:
		pointer_moved(_origin, _direction)
	_restyle()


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
		if not _locked:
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
		if index == _selected:
			_rims[index].albedo_color = BroadcastTheme.GOLD
		elif index == _hovered and _enabled[index]:
			_rims[index].albedo_color = Color.WHITE
		else:
			_rims[index].albedo_color = BroadcastTheme.GOLD.darkened(0.25) if _enabled[index] else BroadcastTheme.PANEL_EDGE.darkened(0.3)
	_button_body.albedo_color = BroadcastTheme.STUDIO if _locked else (BroadcastTheme.GOLD.darkened(0.45) if _button_hot else BroadcastTheme.STUDIO_LIGHT)
	_button_label.modulate = BroadcastTheme.MUTED.darkened(0.3) if _locked else BroadcastTheme.TEXT


## Leans `thing` back and turns it in toward the chair, like a held hand of
## cards, so text near the ends of the desk isn't seen at a slant.
func _face(thing: Node3D) -> void:
	thing.rotation = Vector3(TILT, -atan2(thing.position.x, REACH) * FAN, 0.0)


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


## Headline text `width` metres wide, wrapped and centred.
func _text(text: String, font_size: int, color: Color, width: float) -> Label3D:
	var label := Label3D.new()
	label.font = BroadcastTheme.HEADLINE_FONT
	label.font_size = font_size
	label.pixel_size = TEXT_PIXEL
	label.width = width / TEXT_PIXEL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.outline_size = 0
	label.shaded = false
	label.modulate = color
	label.text = text
	return label
