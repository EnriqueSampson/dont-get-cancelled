class_name SystemLowerThird
extends PanelContainer

## The System's voice as a TV lower third: a "SYSTEM" tag and a line that
## types itself out. Give it lines to cycle through, or say() one now.

const CHARS_PER_SECOND := 45.0
const HOLD_SECONDS := 6.0
## When stacked, the line gets this many rows. A longer line is shown a page
## at a time, each page holding this long before the next types out.
const STACKED_LINES := 3
const PAGE_SECONDS := 2.4

## In game: hidden until the System speaks, and hidden again after the hold.
@export var auto_hide := false
## Puts the SYSTEM tag above the line instead of beside it, for a narrow
## space such as a monitor in the control room.
@export var stacked := false

var _tag: Label
var _line: Label
var _lines: Array[String] = []
var _next_index := 0
var _full_text := ""
## What is still to come of a line too long to show at once.
var _pages: Array[String] = []
var _typed := 0.0
var _hold := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(BroadcastTheme.STUDIO, 0.92)
	style.border_color = BroadcastTheme.CYAN
	style.border_width_left = 6
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	add_theme_stylebox_override("panel", style)
	var row: BoxContainer = VBoxContainer.new() if stacked else HBoxContainer.new()
	row.add_theme_constant_override("separation", 2 if stacked else 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	_tag = Label.new()
	_tag.text = "SYSTEM"
	BroadcastTheme.headline(_tag, 16 if stacked else 20, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
	row.add_child(_tag)
	_line = Label.new()
	_line.add_theme_font_size_override("font_size", 14 if stacked else 16)
	_line.add_theme_color_override("font_color", BroadcastTheme.TEXT)
	_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if stacked:
		_line.max_lines_visible = STACKED_LINES
	row.add_child(_line)
	if auto_hide:
		visible = false


## Cycles through `lines` in a random order, one every few seconds.
func set_lines(lines: Array[String]) -> void:
	_lines = lines.duplicate()
	_lines.shuffle()
	_next_index = 0
	_advance()


## Says `text` now (it holds, then the cycle resumes). When stacked, a line
## too long for the space is shown in pages.
func say(text: String) -> void:
	_tag.text = "SYSTEM"
	_tag.add_theme_color_override("font_color", BroadcastTheme.CYAN)
	_pages = _paginate(text)
	_show_page()
	if auto_hide:
		visible = true


## Someone else has the line: says `text` under another name, until the
## System next speaks.
func hijack(text: String, who: String) -> void:
	say(text)
	_tag.text = who
	_tag.add_theme_color_override("font_color", BroadcastTheme.MAGENTA)


## The text on show: the whole line, or the page of it being shown.
func current_text() -> String:
	return _full_text


func _process(delta: float) -> void:
	if _typed < _full_text.length():
		_typed = minf(_full_text.length(), _typed + CHARS_PER_SECOND * delta)
		_line.text = _full_text.left(int(_typed))
		return
	_hold -= delta
	if _hold > 0.0:
		return
	if not _pages.is_empty():
		_show_page()
	elif not _lines.is_empty():
		_advance()
	elif auto_hide:
		visible = false


func _advance() -> void:
	if _lines.is_empty():
		return
	say(_lines[_next_index % _lines.size()])
	_next_index += 1


func _show_page() -> void:
	_full_text = _pages.pop_front()
	_typed = 0.0
	_hold = PAGE_SECONDS if not _pages.is_empty() else HOLD_SECONDS
	_line.text = ""


## Splits `text` into pages that each fit the stacked line's rows. A page
## that isn't the last ends in an ellipsis. Not stacked, it's one page.
func _paginate(text: String) -> Array[String]:
	var pages: Array[String] = []
	var width := _line.size.x - 4.0
	if not stacked or width < 40.0:
		pages.append(text)
		return pages
	var font := _line.get_theme_font("font")
	var font_size := _line.get_theme_font_size("font_size")
	var limit := font.get_height(font_size) * STACKED_LINES + 1.0
	var page := ""
	for word in text.split(" "):
		var longer := word if page.is_empty() else page + " " + word
		if not page.is_empty() and font.get_multiline_string_size(longer + " …", HORIZONTAL_ALIGNMENT_LEFT, width, font_size).y > limit:
			pages.append(page + " …")
			page = word
		else:
			page = longer
	pages.append(page)
	return pages
