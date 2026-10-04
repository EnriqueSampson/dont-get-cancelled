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
## The buzz, beside the target, once there is any.
var _buzz: Label
var _bar: ProgressBar
## What tonight's viewers are worth in the shop after the show.
var _budget: Label
## The season being shown: it says what viewers are worth in its shop.
var _season: Season
var _padding := 10
var _stacked := false
var _fill := StyleBoxFlat.new()
var _shown := 0.0
var _goal := 1
var _tween: Tween


## `stacked` lays it out top to bottom for a narrow monitor; otherwise it is
## one wide strip.
func _init(stacked := false) -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stacked = stacked
	_padding = 6 if stacked else 10
	add_theme_stylebox_override("panel", BroadcastTheme.panel_style(_padding))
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
	var chasing := HBoxContainer.new()
	chasing.size_flags_vertical = Control.SIZE_SHRINK_END
	chasing.add_theme_constant_override("separation", 10 if stacked else 16)
	counts.add_child(chasing)
	_target = Label.new()
	_target.size_flags_vertical = Control.SIZE_SHRINK_END
	BroadcastTheme.headline(_target, 18, BroadcastTheme.GOLD, Color(0, 0, 0, 0.6))
	chasing.add_child(_target)
	_buzz = Label.new()
	_buzz.size_flags_vertical = Control.SIZE_SHRINK_END
	_buzz.mouse_filter = Control.MOUSE_FILTER_STOP
	_buzz.tooltip_text = "The buzz multiplies everything tonight: scares survived, a scared contestant left at 1 HP, and set-ups from your hand paid off all add to it."
	BroadcastTheme.headline(_buzz, 15 if stacked else 18, BroadcastTheme.MAGENTA.lightened(0.25), Color(0, 0, 0, 0.6))
	_buzz.visible = false
	chasing.add_child(_buzz)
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
	_budget = Label.new()
	_budget.add_theme_font_size_override("font_size", 12)
	_budget.tooltip_text = "Viewers are money for the shop between episodes, and the first ones are worth the most: four times the viewers is twice the money. Half as much again is A HIT and double is A SMASH: the shop gives something for each."
	_budget.mouse_filter = Control.MOUSE_FILTER_STOP
	right.add_child(_budget)


## The orientation is pointing at this monitor: its rim is gold.
func coach(on: bool) -> void:
	var style := BroadcastTheme.panel_style(_padding)
	if on:
		style.border_color = BroadcastTheme.GOLD
		style.set_border_width_all(4)
	add_theme_stylebox_override("panel", style)


func show_season(season: Season) -> void:
	_episode.text = "EPISODE %d / %d%s%s" % [season.episode_index + 1, season.episode_count(), "  ·  FINALE" if season.is_finale() else "", "  ·  SWEEPS %d" % season.sweeps if season.sweeps > 0 else ""]
	# Who's left and where the desk stands are a hover away.
	_cast.text = "%d contestants left  ·  desk %d of %d" % [season.remaining(), season.my_rank(), season.desks_running()]
	_cast.visible = false
	_episode.mouse_filter = Control.MOUSE_FILTER_STOP
	_episode.tooltip_text = _cast.text
	_season = season
	# What is bending tonight's rules: an order or the finale's, and a theme.
	var lines := PackedStringArray()
	var tips := PackedStringArray()
	if season.episode != null:
		var order := season.episode.order_data()
		if not order.is_empty():
			lines.append("%s: %s" % ["FINALE" if season.episode.is_finale_rule() else "ORDER", order["name"]])
			tips.append(str(order["text"]))
		var themes := season.episode.themes_data()
		if not themes.is_empty():
			lines.append("TONIGHT: %s" % " + ".join(themes.map(func(theme: Dictionary) -> String: return str(theme["name"]))))
			for theme in themes:
				tips.append("%s.  %s" % [theme["name"], theme["text"]])
	_order.visible = not lines.is_empty()
	_order.text = "  ·  ".join(lines)
	_order.tooltip_text = "\n".join(tips)


## Sets tonight's count against `target`. With `animate` it rolls up from
## the number on screen.
func set_viewers(viewers: int, target: int, animate := true) -> void:
	_goal = maxi(1, target)
	_target.text = "TARGET %s" % LiveBadge.format_count(target)
	# The buzz multiplies the whole night: it sits beside what it is chasing.
	var buzz := _season.episode.buzz if _season != null and _season.episode != null else 1.0
	_buzz.visible = buzz > 1.0
	_buzz.text = "BUZZ x%.2f" % buzz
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
	# Past the target there is a name to play for: a hit, then a smash.
	var tier := Content.ratings_tier(roundi(value), _goal)
	var next := Content.next_ratings_tier(roundi(value), _goal)
	var chase := "%s TO GO" % LiveBadge.short_count(maxi(1, roundi(_goal - value)))
	if reached:
		chase = "%s AT %s" % [next["name"], LiveBadge.short_count(roundi(_goal * float(next["at"])))] if not next.is_empty() else ""
		if not tier.is_empty():
			chase = "%s!%s" % [tier["name"], "  %s" % chase if not chase.is_empty() else ""]
	# One line under the count: how far to the next name. What it pays the
	# shop is on its tooltip.
	_budget.text = chase
	_budget.tooltip_text = "Pays $%d to the shop. Viewers are money for the shop between episodes, and the first ones are worth the most: four times the viewers is twice the money. Half as much again is A HIT and double is A SMASH." % (_season.budget_from(roundi(value)) if _season != null else Content.budget_for(roundi(value)))
	_budget.add_theme_color_override("font_color", BroadcastTheme.SAFE.darkened(0.1) if reached else BroadcastTheme.GOLD.darkened(0.15))
	_fill.bg_color = BroadcastTheme.SAFE if reached else BroadcastTheme.GOLD
