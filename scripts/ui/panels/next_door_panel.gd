extends VBoxContainer

## The One-Man Show's right-hand screen in the control room: the room he
## walks into next and the ones after it, and under that whatever the room
## puts in `holder` (the sponsors and the System, borrowed from the group
## wall). No class_name: ControlRoom preloads it.

var holder: VBoxContainer
var _camera: Label
var _name: Label
var _rule: Label
var _then: Label


func _init() -> void:
	add_theme_constant_override("separation", 4)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var margin := MarginContainer.new()
	for side: String in ["left", "right", "top"]:
		margin.add_theme_constant_override("margin_%s" % side, 12)
	margin.add_child(box)
	add_child(margin)
	_camera = _label(box, 13, BroadcastTheme.MUTED)
	_camera.text = "NEXT DOOR"
	_name = _label(box, 26, BroadcastTheme.GOLD, BroadcastTheme.HEADLINE_FONT)
	_rule = _label(box, 16, BroadcastTheme.TEXT)
	_then = _label(box, 13, BroadcastTheme.MUTED)
	var line := ColorRect.new()
	line.color = BroadcastTheme.MUTED.darkened(0.5)
	line.custom_minimum_size.y = 2
	add_child(line)
	holder = VBoxContainer.new()
	holder.add_theme_constant_override("separation", 0)
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(holder)


## Shows the room after the one he's in, and the rest of the night.
func show_episode(episode: Episode) -> void:
	if episode == null:
		return
	if episode.is_last_room():
		_name.text = "NO MORE DOORS"
		_rule.text = "This is the last room. What he's worth when you wrap is what the episode pays."
		_then.text = ""
		return
	var ahead := episode.room_data(episode.room + 1)
	_name.text = str(ahead["name"])
	_rule.text = str(ahead["text"])
	var later := PackedStringArray()
	for index in range(episode.room + 2, episode.room_count()):
		later.append(str(episode.room_data(index)["name"]).capitalize())
	_then.text = "then: %s" % " · ".join(later) if not later.is_empty() else "then: the end of the night"


func _label(parent: Control, font_size: int, colour: Color, font: Font = null) -> Label:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	if font != null:
		label.add_theme_font_override("font", font)
	parent.add_child(label)
	return label
