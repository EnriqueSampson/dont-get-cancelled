extends Control

## The coach: the System's note during the orientation, in the top right
## corner over the sponsors' monitor (a new showrunner has no sponsors yet).
## It says one step at a time, with a button to go on when the step is only
## something to read, and a way out of the whole thing. It decides nothing:
## ShowFlow gives it each step (scripts/ui/orientation.gd) and listens.
##
## Loaded with `const CoachOverlay := preload(...)`: it has no class_name.

signal ok_pressed
signal skip_pressed

const WIDTH := 306.0

var _box: PanelContainer
var _count: Label
var _text: Label
var _ok: Button
var _doing: Label


func _init() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_box = PanelContainer.new()
	var style := BroadcastTheme.panel_style(14)
	style.bg_color = Color(BroadcastTheme.STUDIO, 0.97)
	style.border_color = BroadcastTheme.CYAN
	style.shadow_color = Color(0, 0, 0, 0.6)
	style.shadow_size = 14
	_box.add_theme_stylebox_override("panel", style)
	_box.custom_minimum_size.x = WIDTH
	_box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_box.offset_top = 30.0
	_box.offset_right = -20.0
	_box.offset_left = -20.0 - WIDTH
	# The box is as tall as its words, and no taller once they are fewer.
	_box.minimum_size_changed.connect(func() -> void: _box.reset_size.call_deferred())
	add_child(_box)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	_box.add_child(column)
	var top := HBoxContainer.new()
	column.add_child(top)
	var tag := Label.new()
	tag.text = "SYSTEM  ·  ORIENTATION"
	tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	BroadcastTheme.headline(tag, 17, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
	top.add_child(tag)
	_count = Label.new()
	_count.add_theme_font_size_override("font_size", 12)
	_count.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	top.add_child(_count)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = WIDTH - 28.0
	_text.add_theme_font_size_override("font_size", 13)
	_text.add_theme_color_override("font_color", BroadcastTheme.TEXT)
	column.add_child(_text)
	# What the step is waiting for, when it isn't the button.
	_doing = Label.new()
	_doing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	BroadcastTheme.headline(_doing, 14, BroadcastTheme.GOLD, Color(0, 0, 0, 0.6))
	column.add_child(_doing)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	column.add_child(row)
	var skip := Button.new()
	skip.text = "Skip the orientation"
	skip.flat = true
	skip.focus_mode = Control.FOCUS_NONE
	skip.add_theme_font_size_override("font_size", 12)
	skip.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	skip.pressed.connect(func() -> void:
		SoundBoard.cue("click")
		skip_pressed.emit())
	row.add_child(skip)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(gap)
	_ok = Button.new()
	_ok.focus_mode = Control.FOCUS_NONE
	_ok.add_theme_font_size_override("font_size", 16)
	_ok.pressed.connect(func() -> void:
		SoundBoard.cue("click")
		ok_pressed.emit())
	row.add_child(_ok)


## Shows a step: its words, where it is in the orientation, and either the
## button that moves on (`button`) or what the player is to do (`doing`).
func show_step(text: String, place: String, button: String, doing: String) -> void:
	_text.text = text
	_count.text = place
	_ok.text = "  %s  ▶  " % button
	_ok.visible = not button.is_empty()
	_doing.text = doing
	_doing.visible = not doing.is_empty()
	visible = true
	_box.reset_size.call_deferred()


func current_text() -> String:
	return _text.text
