extends Control

## The flat screen: every panel laid out in 2D. The control room
## (scenes/ControlRoom.tscn) mounts the same panels on monitors; this one
## stays for comparison and for machines the room is too heavy for.
## ShowFlow runs the game either way.

var flow: ShowFlow


func _ready() -> void:
	theme = BroadcastTheme.build()
	flow = ShowFlow.new()
	add_child(flow)
	_build()
	flow.start()


func _build() -> void:
	var backdrop := StudioBackdrop.new()
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	column.add_child(top)
	var brand := VBoxContainer.new()
	brand.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(brand)
	var title := Label.new()
	title.text = "DON'T GET CANCELLED"
	BroadcastTheme.headline(title, 30, BroadcastTheme.GOLD)
	brand.add_child(title)
	brand.add_child(LiveBadge.new())
	var help := Label.new()
	help.text = "H  handbook"
	help.add_theme_font_size_override("font_size", 12)
	help.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	brand.add_child(help)
	flow.ratings = RatingsPanel.new()
	top.add_child(flow.ratings)
	flow.sponsors = SponsorPanel.new()
	top.add_child(flow.sponsors)

	flow.programme = ProgrammePanel.new()
	column.add_child(flow.programme)

	var stage := HBoxContainer.new()
	stage.add_theme_constant_override("separation", 12)
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(stage)
	for slot in range(ShowFlow.SLOT_COUNT):
		var panel := VitalsPanel.new()
		stage.add_child(panel)
		flow.vitals.append(panel)

	var desk := DeskPanel.new()
	column.add_child(desk)
	flow.desk = desk

	flow.system = SystemLowerThird.new()
	flow.system.custom_minimum_size.y = 44
	column.add_child(flow.system)

	flow.encounter = EncounterOverlay.new()
	add_child(flow.encounter)
	flow.overlay = ResultsOverlay.new()
	add_child(flow.overlay)
	flow.network = NetworkOverlay.new()
	add_child(flow.network)
	flow.story = StoryOverlay.new()
	add_child(flow.story)
	flow.handbook = HandbookOverlay.new()
	add_child(flow.handbook)
