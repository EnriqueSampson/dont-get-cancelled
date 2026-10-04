class_name StoryOverlay
extends ColorRect

## A note, a memo or an ending: one beat of the story (scripts/game/story.gd)
## laid over the Network screen until the player puts it away. It also shows
## what is on Channel 13: a transmission, or the ledger of the spared.

signal closed
## Channel 13 has been put away (closed is for beats only).
signal transmission_closed

## Whether what is up is Channel 13 rather than a beat.
var transmission := false
## Whether what is up is the history of past seasons (it closes quietly).
var history := false
## Text longer than this many characters scrolls, in a box this tall.
const LONG_TEXT := 600
const SCROLL_HEIGHT := 360.0
## The ledger names the most recent this many; the rest are counted.
const LEDGER_NAMES := 60

var _from: Label
var _title: Label
var _text: Label
## The text scrolls when it is long (a ledger of many names), so the panel
## never runs off the screen.
var _scroll: ScrollContainer
var _close: Button


func _init() -> void:
	theme = BroadcastTheme.build()
	color = Color(0.02, 0.01, 0.04, 0.9)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	_from = Label.new()
	_from.add_theme_font_size_override("font_size", 13)
	_from.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	box.add_child(_from)
	_title = Label.new()
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	BroadcastTheme.headline(_title, 32, BroadcastTheme.MAGENTA.lightened(0.2), Color(0, 0, 0, 0.6))
	box.add_child(_title)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(_scroll)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.add_theme_font_size_override("font_size", 16)
	_scroll.add_child(_text)
	_close = Button.new()
	_close.custom_minimum_size = Vector2(0, 48)
	_close.add_theme_font_size_override("font_size", 20)
	_close.focus_mode = Control.FOCUS_NONE
	_close.pressed.connect(put_away)
	box.add_child(_close)


## Puts the note away and says so.
func put_away() -> void:
	visible = false
	if history:
		history = false
		return
	if transmission:
		transmission_closed.emit()
	else:
		closed.emit()


## Puts `text` in the body. Long text scrolls in a box of fixed height: a
## wrapping label can't be measured before its first layout, so its length
## decides. The bar's room is kept so the text never reflows under it.
func _say(text: String) -> void:
	_text.text = text
	var long := text.length() > LONG_TEXT
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE if long else ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.custom_minimum_size.y = SCROLL_HEIGHT if long else 0.0
	_scroll.scroll_vertical = 0


## Shows a beat from Story.BEATS.
func show_beat(beat: Dictionary) -> void:
	transmission = false
	history = false
	_from.text = "FROM: %s" % beat["from"]
	_title.text = str(beat["title"])
	_say(str(beat["text"]))
	_close.text = "THE END, FOR NOW" if beat.has("ending") or str(beat["id"]) == "rebel" else "PUT IT AWAY"
	visible = true


## Shows a Channel 13 transmission (Story.CHANNEL), the `number`th of
## `count` there are to find.
func show_transmission(item: Dictionary, number: int, count: int) -> void:
	transmission = true
	history = false
	_from.text = "CHANNEL 13  ·  TRANSMISSION %d OF %d" % [number, count]
	_title.text = str(item["title"])
	_say(str(item["text"]))
	_close.text = "CHANGE THE CHANNEL"
	visible = true


## Channel 13 with nothing new on it: who you have sent home alive.
func show_ledger(profile: Profile) -> void:
	transmission = true
	history = false
	var found := Story.channel_progress(profile)
	_from.text = "CHANNEL 13  ·  %d OF %d TRANSMISSIONS FOUND" % [found.x, found.y]
	_title.text = "STILL BREATHING"
	var names := "Nobody yet. Write someone out, or let a runner go, and they'll be here."
	if not profile.spared.is_empty():
		# The newest come first.
		var recent := profile.spared.slice(0, LEDGER_NAMES)
		names = ", ".join(recent) + ("." if profile.spared.size() <= LEDGER_NAMES else ", and %d more before them." % (profile.spared.size() - LEDGER_NAMES))
	_say("Nothing new tonight. The channel waits until they trust you more.\n\nThe people you sent home alive:\n%s" % names)
	_close.text = "CHANGE THE CHANNEL"
	visible = true


## The seasons this showrunner has aired, newest first: what they played
## with, how each episode went against its target, and how it ended. The
## full log of each is in a file beside the save (Profile.history_folder).
func show_history(profile: Profile) -> void:
	transmission = false
	history = true
	_from.text = "THE NETWORK  ·  YOUR LAST %d SEASONS" % profile.history.size()
	_title.text = "SEASON HISTORY"
	var lines := PackedStringArray()
	if profile.history.is_empty():
		lines.append("Nothing aired yet. Finish a season, renewed or cancelled, and it's written here.")
	for entry: Dictionary in profile.history:
		var made: Array = (entry.get("departments", []) as Array).map(func(id: Variant) -> String: return str((Content.DEPARTMENTS.get(str(id), {}) as Dictionary).get("name", id)).capitalize())
		var head := "%s  ·  %s  ·  %s deck%s%s" % [
			("Season %d" % int(entry["season"])) if str(entry.get("daily", "")).is_empty() else "The Daily, %s" % entry["daily"],
			"RENEWED" if entry.get("renewed", false) else "CANCELLED",
			str(Content.DECKS.get(str(entry.get("deck", "house")), Content.DECKS["house"])["short"]).capitalize(),
			"  ·  " + " + ".join(made) if not made.is_empty() else "",
			"  ·  sweeps %d" % int(entry["sweeps"]) if int(entry.get("sweeps", 0)) > 0 else ""]
		var episodes := PackedStringArray()
		for pair: Array in entry.get("episodes", []):
			episodes.append("%s / %s %s" % [LiveBadge.format_count(int(pair[0])), LiveBadge.format_count(int(pair[1])), "ok" if int(pair[0]) >= int(pair[1]) else "short"])
		lines.append("%s\n    %s  ·  %s viewers, %d dead, %d royalties" % [head, "   ".join(episodes), LiveBadge.format_count(int(entry.get("viewers", 0))), int(entry.get("deaths", 0)), int(entry.get("royalties", 0))])
	if not profile.history_folder().is_empty():
		lines.append("Every season's full log (each pitch, buy, cut and episode) is saved in %s." % ProjectSettings.globalize_path(profile.history_folder()))
	_say("\n\n".join(lines))
	_close.text = "PUT IT AWAY"
	visible = true
