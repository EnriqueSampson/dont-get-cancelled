class_name StoryOverlay
extends ColorRect

## A note, a memo or an ending: one beat of the story (scripts/game/story.gd)
## laid over the Network screen until the player puts it away.

signal closed

var _from: Label
var _title: Label
var _text: Label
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
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_font_size_override("font_size", 16)
	box.add_child(_text)
	_close = Button.new()
	_close.custom_minimum_size = Vector2(0, 48)
	_close.add_theme_font_size_override("font_size", 20)
	_close.focus_mode = Control.FOCUS_NONE
	_close.pressed.connect(func() -> void:
		visible = false
		closed.emit())
	box.add_child(_close)


## Shows a beat from Story.BEATS.
func show_beat(beat: Dictionary) -> void:
	_from.text = "FROM: %s" % beat["from"]
	_title.text = str(beat["title"])
	_text.text = str(beat["text"])
	_close.text = "THE END, FOR NOW" if beat.has("ending") or str(beat["id"]) == "rebel" else "PUT IT AWAY"
	visible = true
