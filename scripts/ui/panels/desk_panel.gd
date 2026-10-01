class_name DeskPanel
extends HBoxContainer

## The desk: airtime, the hand of cards and the button that moves the show on.

signal card_pressed(hand_index: int)
## -1 when the mouse leaves a card.
signal card_hovered(hand_index: int)
signal next_pressed

var _airtime: Label
## What has changed this room's airtime: a stolen mic, a sponsor, an order.
var _notes: Label
var _hand: HBoxContainer
var _next: Button


## A card's mark: a glyph and a colour for the kind of card it is, as
## {glyph, color}. Both desks put it on the card.
static func mark(data: Dictionary) -> Dictionary:
	if data.has("heal_min"):
		return {"glyph": "✚", "color": BroadcastTheme.SAFE}
	if data.has("shock"):
		return {"glyph": "⚡", "color": Color("ffe14a")}
	if data.has("wet"):
		return {"glyph": "≈", "color": Color("4fb4ff")}
	if data.has("bleed") or data.has("per_bleed"):
		return {"glyph": "♦", "color": BroadcastTheme.DANGER}
	if data.has("calm") or data.has("rile") or data.has("cow"):
		return {"glyph": "⚑", "color": BroadcastTheme.MAGENTA.lightened(0.25)}
	if str(data["target"]) == "none" or data.has("spotlight") or data.has("fear") or data.has("replay"):
		return {"glyph": "★", "color": BroadcastTheme.GOLD}
	if data.has("coin") or data.has("extremes") or int(data.get("max", 0)) - int(data.get("min", 0)) >= 8:
		return {"glyph": "?", "color": BroadcastTheme.MAGENTA}
	if data.has("half") or data.has("finish") or int(data.get("min", 0)) == int(data.get("max", 1)):
		return {"glyph": "◎", "color": BroadcastTheme.CYAN}
	if str(data["target"]) == "all":
		return {"glyph": "✱", "color": Color("ff9a3d")}
	return {"glyph": "▲", "color": BroadcastTheme.TEXT}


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
	_next.custom_minimum_size = Vector2(170, 120)
	_next.add_theme_font_size_override("font_size", 22)
	_next.focus_mode = Control.FOCUS_NONE
	_next.pressed.connect(func() -> void: next_pressed.emit())
	add_child(_next)


## Rebuilds the hand. `selected` is the card waiting for a target (-1 for
## none); `locked` disables everything while a roll plays out.
func show_hand(episode: Episode, selected: int, locked: bool) -> void:
	_airtime.text = "AIRTIME  " + ("●".repeat(episode.airtime) if episode.airtime > 0 else "NONE")
	_notes.text = "\n".join(episode.airtime_notes)
	_notes.visible = not episode.airtime_notes.is_empty()
	_next.text = "WRAP\nEPISODE" if episode.is_last_room() else "NEXT ROOM\n▶"
	_next.disabled = locked
	for child in _hand.get_children():
		_hand.remove_child(child)
		child.queue_free()
	for hand_index in range(episode.hand.size()):
		var data: Dictionary = Content.card(episode.hand[hand_index])
		var cost := int(data["cost"])
		var button := Button.new()
		# Narrow enough for a full hand of eight to fit the desk.
		button.custom_minimum_size = Vector2(108, 120)
		button.toggle_mode = true
		button.button_pressed = hand_index == selected
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.add_theme_font_size_override("font_size", 12)
		for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			var style := BroadcastTheme.button_style(state)
			style.content_margin_left = 8
			style.content_margin_right = 8
			button.add_theme_stylebox_override(state, style)
		var reason := episode.blocked_reason(hand_index)
		button.text = "%s %s\n%s\n%s" % [mark(data)["glyph"], str(data["name"]).to_upper(), "●".repeat(cost) if cost > 0 else "FREE", data["text"] if reason.is_empty() else "— %s —" % reason]
		button.tooltip_text = str(data["text"])
		button.disabled = locked or not reason.is_empty()
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(func() -> void: card_pressed.emit(hand_index))
		button.mouse_entered.connect(func() -> void: card_hovered.emit(hand_index))
		button.mouse_exited.connect(func() -> void: card_hovered.emit(-1))
		_hand.add_child(button)
