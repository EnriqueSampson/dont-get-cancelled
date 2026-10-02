class_name EncounterOverlay
extends ColorRect

## What comes up when the group runs into something in a corridor: what it
## is, and the choices. It sits low on the screen so the stage above it,
## which shows the corridor, stays in view. With the kill switch it also
## asks, when a hit is about to kill, whether to pull the plug.

signal chosen(option: int)
## The answer to show_plug(): true to pull the plug, false to let it air.
signal plug_decided(pull: bool)

## Whether what is up is the kill switch's question, not a corridor.
var plug := false
var _box: VBoxContainer


func _init() -> void:
	theme = BroadcastTheme.build()
	color = Color(0.02, 0.01, 0.04, 0.55)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", 300)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)
	var center := CenterContainer.new()
	margin.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(900, 0)
	center.add_child(panel)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 8)
	panel.add_child(_box)


## Shows `episode`'s pending encounter and its options.
func show_encounter(episode: Episode) -> void:
	var data := episode.encounter_story()
	var row := _open("IN THE CORRIDOR", str(data["name"]), str(data["text"]), BroadcastTheme.GOLD)
	plug = false
	var options := episode.encounter_options()
	for index in range(options.size()):
		var option := options[index]
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(column)
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 96)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.add_theme_font_size_override("font_size", 14)
		button.focus_mode = Control.FOCUS_NONE
		button.text = "%s\n%s" % [option["label"], option["text"]]
		button.disabled = not option["enabled"]
		button.pressed.connect(func() -> void: chosen.emit(index))
		column.add_child(button)
		var risk: PackedStringArray = option["risk"]
		var warning := Label.new()
		warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warning.add_theme_font_size_override("font_size", 12)
		if not option["enabled"]:
			warning.text = "Not possible right now."
			warning.add_theme_color_override("font_color", BroadcastTheme.MUTED)
		elif not risk.is_empty():
			warning.text = "COULD KILL: %s" % ", ".join(risk)
			warning.add_theme_color_override("font_color", BroadcastTheme.DANGER)
		column.add_child(warning)
	visible = true


## Asks whether to pull the plug on the hit that is about to kill `victim`.
func show_plug(episode: Episode, victim: Contestant) -> void:
	var row := _open("THE KILL SWITCH", "%s IS ABOUT TO DIE ON AIR" % victim.display_name.to_upper(), "The roll is fatal. Under the desk, left of your knee, is a switch that cuts the power to the floor. The hit never lands, and nobody sees anything but a test card.", BroadcastTheme.DANGER)
	plug = true
	var choices: Array[Array] = [
		[false, "LET IT AIR", "%s dies on live TV. The shock pays." % victim.display_name],
		[true, "PULL THE PLUG", "The hit never lands. Dead air costs %d%% of this episode's viewers. You can do this once an episode." % roundi(Content.PLUG_DEAD_AIR * 100.0)],
	]
	for choice in choices:
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 96)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.add_theme_font_size_override("font_size", 14)
		button.focus_mode = Control.FOCUS_NONE
		button.text = "%s\n%s" % [choice[1], choice[2]]
		var pull: bool = choice[0]
		button.pressed.connect(func() -> void: plug_decided.emit(pull))
		row.add_child(button)
	var left := Label.new()
	left.text = "Plugs left this episode: %d" % episode.plugs_left
	left.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_theme_font_size_override("font_size", 12)
	left.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	_box.add_child(left)
	visible = true


## Clears the box and puts up where it is, a heading and the story, in
## `color`. Returns the row the choices go in.
func _open(where_text: String, heading_text: String, story_text: String, color: Color) -> HBoxContainer:
	for child in _box.get_children():
		_box.remove_child(child)
		child.queue_free()
	var where := Label.new()
	where.text = where_text
	where.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	where.add_theme_font_size_override("font_size", 13)
	where.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	_box.add_child(where)
	var heading := Label.new()
	heading.text = heading_text
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BroadcastTheme.headline(heading, 34, color)
	_box.add_child(heading)
	var story := Label.new()
	story.text = story_text
	story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_box.add_child(story)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_box.add_child(row)
	return row
