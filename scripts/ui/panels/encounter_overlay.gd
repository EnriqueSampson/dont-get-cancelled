class_name EncounterOverlay
extends ColorRect

## What comes up when the group runs into something in a corridor: what it
## is, and the choices. It sits low on the screen so the stage above it,
## which shows the corridor, stays in view.

signal chosen(option: int)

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
	for child in _box.get_children():
		_box.remove_child(child)
		child.queue_free()
	var data: Dictionary = Content.ENCOUNTERS[episode.pending_encounter()]
	var where := Label.new()
	where.text = "IN THE CORRIDOR"
	where.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	where.add_theme_font_size_override("font_size", 13)
	where.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	_box.add_child(where)
	var heading := Label.new()
	heading.text = str(data["name"])
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BroadcastTheme.headline(heading, 34, BroadcastTheme.GOLD)
	_box.add_child(heading)
	var story := Label.new()
	story.text = str(data["text"])
	story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_box.add_child(story)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_box.add_child(row)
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
