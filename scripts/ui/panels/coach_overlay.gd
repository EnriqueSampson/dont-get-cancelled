extends Control

## The coach: a note from Dot, the showrunner's producer, on their first
## day. It sits in the top right corner over the sponsors' monitor (a new
## showrunner has no sponsors yet) and says one step at a time, with a
## button to go on when the step is only something to read, and a way out
## of the whole thing. It decides nothing: ShowFlow gives it each step
## (scripts/ui/orientation.gd) and listens.
##
## Loaded with `const CoachOverlay := preload(...)`: it has no class_name.

signal ok_pressed
signal skip_pressed

const Tutor := preload("res://scripts/ui/orientation.gd")
const WIDTH := 306.0

var _box: PanelContainer
var _count: Label
var _text: Label
var _ok: Button
var _doing: Label


## Dot's face, as WardrobeArt draws anyone's. She talks while she is new on
## screen and blinks now and then.
class Face:
	extends Control

	var look: Dictionary = Tutor.PRODUCER["look"]
	## Seconds since she last had something new to say.
	var said := 0.0
	var _time := 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(38, 40)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_time += delta
		said += delta
		if is_visible_in_tree():
			queue_redraw()

	func _draw() -> void:
		var talking := said < 2.2
		var anim := {"talk": absf(sin(_time * 11.0)) if talking else 0.0, "blink": fmod(_time, 3.7) < 0.12, "glance": 0.0}
		draw_set_transform(Vector2(size.x * 0.5, size.y * 0.5 + 4.0), 0.0, Vector2(1.25, 1.25))
		StageView.WardrobeArt.paint_head(self, Vector2.ZERO, look, "calm", Callable(), anim)
		draw_set_transform(Vector2.ZERO)


var _face: Face


## A strip with Dot's face and `text` beside it, for a page that has room
## for her (the ratings, the casting call).
static func note(text: String) -> Control:
	var strip := PanelContainer.new()
	var style := BroadcastTheme.panel_style(8)
	style.bg_color = Color(BroadcastTheme.STUDIO, 0.9)
	style.border_color = BroadcastTheme.CYAN
	style.shadow_size = 0
	strip.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	strip.add_child(row)
	row.add_child(Face.new())
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 0)
	row.add_child(column)
	var tag := Label.new()
	tag.text = "%s  ·  %s" % [Tutor.PRODUCER["name"], Tutor.PRODUCER["role"]]
	BroadcastTheme.headline(tag, 14, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
	column.add_child(tag)
	var words := Label.new()
	words.text = text
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_theme_font_size_override("font_size", 14)
	words.add_theme_color_override("font_color", BroadcastTheme.TEXT)
	column.add_child(words)
	return strip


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
	top.add_theme_constant_override("separation", 8)
	column.add_child(top)
	_face = Face.new()
	top.add_child(_face)
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.add_theme_constant_override("separation", -2)
	top.add_child(names)
	var tag := Label.new()
	tag.text = str(Tutor.PRODUCER["name"])
	BroadcastTheme.headline(tag, 19, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
	names.add_child(tag)
	var role := Label.new()
	role.text = "%s  ·  YOUR FIRST DAY" % Tutor.PRODUCER["role"]
	role.add_theme_font_size_override("font_size", 11)
	role.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	names.add_child(role)
	_count = Label.new()
	_count.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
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
	skip.text = "I've done this before"
	skip.tooltip_text = "Dot leaves you to it, and doesn't come back."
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


## Moves the box: `top` pixels down from the top of the screen, and `width`
## wide. A wider box is a shorter one.
func place(top: float, width: float) -> void:
	_box.custom_minimum_size.x = width
	_text.custom_minimum_size.x = width - 28.0
	_box.offset_top = top
	_box.offset_left = _box.offset_right - width


## Shows a step: its words, where it is in the first day, and either the
## button that moves on (`button`) or what the player is to do (`doing`).
func show_step(text: String, place: String, button: String, doing: String) -> void:
	if text != _text.text:
		_face.said = 0.0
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
