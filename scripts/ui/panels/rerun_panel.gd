class_name RerunPanel
extends PanelContainer

## The small set in the corner that plays your back catalogue: one finished
## season at a time, with what it earns, and what the whole shelf earns.
## Once the green room has told you about it, the set also gets Channel 13
## (tune()).

const SECONDS_PER_SHOW := 5.0

var _profile: Profile
var _heading: Label
var _show: Label
var _detail: Label
var _total: Label
var _time := 0.0
var _index := -1
## On Channel 13: the reruns stop cycling until it is turned back.
var _thirteen := false


func _init() -> void:
	add_theme_stylebox_override("panel", BroadcastTheme.panel_style(10))
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 6)
	add_child(column)
	_heading = Label.new()
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BroadcastTheme.headline(_heading, 16, BroadcastTheme.MUTED, Color(0, 0, 0, 0.6))
	column.add_child(_heading)
	_show = Label.new()
	_show.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BroadcastTheme.headline(_show, 30, BroadcastTheme.GOLD)
	column.add_child(_show)
	_detail = Label.new()
	_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.add_theme_font_size_override("font_size", 14)
	column.add_child(_detail)
	_total = Label.new()
	_total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_total.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_total.add_theme_font_size_override("font_size", 13)
	_total.add_theme_color_override("font_color", BroadcastTheme.SAFE)
	column.add_child(_total)


func show_profile(profile: Profile) -> void:
	_profile = profile
	_index = -1
	_time = SECONDS_PER_SHOW
	if not _thirteen:
		_show_reruns()


## Turns the set to Channel 13, showing `title`, or (`on` false) back to
## the reruns.
func tune(on: bool, title: String) -> void:
	_thirteen = on
	if not on:
		_time = SECONDS_PER_SHOW
		_show_reruns()
		return
	_heading.text = "CHANNEL 13"
	_heading.add_theme_color_override("font_color", BroadcastTheme.MAGENTA.lightened(0.2))
	_show.text = "WE'RE STILL HERE"
	_detail.text = title
	_total.text = "a transmission from the green room"


func _show_reruns() -> void:
	_heading.text = "RERUNS"
	_heading.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	if _profile == null:
		return
	var tuned := "  ·  click the set: CH 13" if Story.channel_open(_profile) else ""
	_total.text = "%s royalties an hour from %d of %d shelves%s" % [VitalsPanel.number(snappedf(_profile.rerun_rate(), 0.1)), _profile.catalogue.size(), _profile.rerun_slots(), tuned]


func _process(delta: float) -> void:
	if _profile == null or _thirteen:
		return
	_time += delta
	if _time < SECONDS_PER_SHOW:
		return
	_time = 0.0
	if _profile.catalogue.is_empty():
		_show.text = "NOTHING ON"
		_detail.text = "Finish a season and it plays here, earning while you're away."
		return
	_index = (_index + 1) % _profile.catalogue.size()
	var entry := _profile.catalogue[_index]
	_show.text = "%s%s" % [str(entry["title"]).to_upper(), "  ★" if entry.get("renewed", false) else ""]
	_detail.text = "%s viewers  ·  %s an hour" % [LiveBadge.format_count(int(entry.get("viewers", 0))), VitalsPanel.number(snappedf(float(entry["rate"]), 0.1))]
