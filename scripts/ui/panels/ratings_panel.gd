class_name RatingsPanel
extends PanelContainer

## The ratings monitor: tonight's viewers against the network's target, and
## where the season stands. The count rolls up to each new value.

const COUNT_SECONDS := 0.6

var _episode: Label
var _cast: Label
## The executive order in force, if any.
var _order: Label
var _viewers: Label
var _target: Label
var _bar: ProgressBar
var _fill := StyleBoxFlat.new()
var _shown := 0.0
var _goal := 1
var _tween: Tween


## `stacked` lays it out top to bottom for a narrow monitor; otherwise it is
## one wide strip.
func _init(stacked := false) -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_stylebox_override("panel", BroadcastTheme.panel_style(6 if stacked else 10))
	var row: BoxContainer = VBoxContainer.new() if stacked else HBoxContainer.new()
	row.add_theme_constant_override("separation", 6 if stacked else 22)
	add_child(row)
	var left := VBoxContainer.new()
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(left)
	_episode = Label.new()
	BroadcastTheme.headline(_episode, 20, BroadcastTheme.TEXT, Color(0, 0, 0, 0.6))
	left.add_child(_episode)
	_cast = Label.new()
	_cast.add_theme_font_size_override("font_size", 13)
	_cast.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	left.add_child(_cast)
	_order = Label.new()
	_order.mouse_filter = Control.MOUSE_FILTER_STOP
	_order.add_theme_font_size_override("font_size", 13)
	_order.add_theme_color_override("font_color", BroadcastTheme.MAGENTA.lightened(0.25))
	_order.visible = false
	left.add_child(_order)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(right)
	var counts: BoxContainer = VBoxContainer.new() if stacked else HBoxContainer.new()
	right.add_child(counts)
	_viewers = Label.new()
	_viewers.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	BroadcastTheme.headline(_viewers, 26 if stacked else 30, BroadcastTheme.TEXT)
	counts.add_child(_viewers)
	_target = Label.new()
	_target.size_flags_vertical = Control.SIZE_SHRINK_END
	BroadcastTheme.headline(_target, 18, BroadcastTheme.GOLD, Color(0, 0, 0, 0.6))
	counts.add_child(_target)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size.y = 12
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0, 0, 0, 0.6)
	back.set_corner_radius_all(3)
	_bar.add_theme_stylebox_override("background", back)
	_fill.set_corner_radius_all(3)
	_bar.add_theme_stylebox_override("fill", _fill)
	right.add_child(_bar)


func show_season(season: Season) -> void:
	_episode.text = "EPISODE %d / %d%s" % [season.episode_index + 1, season.episode_count(), "  ·  FINALE" if season.is_finale() else ""]
	_cast.text = "%d contestants left  ·  desk %d of %d" % [season.remaining(), season.my_rank(), season.desks_running()]
	var order: Dictionary = season.episode.order_data() if season.episode != null else {}
	_order.visible = not order.is_empty()
	if not order.is_empty():
		_order.text = "ORDER: %s" % order["name"]
		_order.tooltip_text = str(order["text"])


## Sets tonight's count against `target`. With `animate` it rolls up from
## the number on screen.
func set_viewers(viewers: int, target: int, animate := true) -> void:
	_goal = maxi(1, target)
	_target.text = "TARGET %s" % LiveBadge.format_count(target)
	_bar.max_value = _goal
	if _tween != null:
		_tween.kill()
	if animate and is_inside_tree() and not is_equal_approx(_shown, viewers):
		_tween = create_tween()
		_tween.tween_method(_set_shown, _shown, float(viewers), COUNT_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_set_shown(viewers)


func _set_shown(value: float) -> void:
	_shown = value
	var reached := value >= _goal
	_viewers.text = "%s VIEWERS" % LiveBadge.format_count(roundi(value))
	_viewers.add_theme_color_override("font_color", BroadcastTheme.SAFE if reached else BroadcastTheme.TEXT)
	_bar.value = minf(value, _goal)
	_fill.bg_color = BroadcastTheme.SAFE if reached else BroadcastTheme.GOLD
