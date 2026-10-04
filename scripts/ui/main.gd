extends Control

## The flat screen: every panel laid out in 2D. The control room
## (scenes/ControlRoom.tscn) mounts the same panels on monitors; this one
## stays for comparison and for machines the room is too heavy for.
## ShowFlow runs the game either way.

var flow: ShowFlow
## Everything but the overlays. It is shrunk to fit when the panels need
## more room than the window has.
var _layout: MarginContainer


func _ready() -> void:
	theme = BroadcastTheme.build()
	flow = ShowFlow.new()
	add_child(flow)
	_build()
	flow.start()


## Keeps the whole layout on screen: if the panels' minimum size is bigger
## than the window, the layout is scaled down to fit instead of running
## off the bottom.
func _process(_delta: float) -> void:
	if _layout == null:
		return
	var view := get_viewport_rect().size
	var need := _layout.get_combined_minimum_size()
	var factor := minf(1.0, minf(view.x / maxf(1.0, need.x), view.y / maxf(1.0, need.y)))
	_layout.scale = Vector2(factor, factor)
	_layout.size = view / factor


func _build() -> void:
	var backdrop := StudioBackdrop.new()
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	_layout = margin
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
	help.text = "H  handbook    Esc  menu"
	# The controls are in the menu (Esc, CONTROLS).
	help.visible = false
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
	# Over the corridor's question, under every page.
	flow.coach = ShowFlow.CoachOverlay.new()
	# Wide and high, to stay clear of the contestants' monitors under it.
	flow.coach.place(8.0, 360.0)
	add_child(flow.coach)
	flow.overlay = ResultsOverlay.new()
	add_child(flow.overlay)
	flow.network = NetworkOverlay.new()
	# No corner to turn round to on the flat screen: the Network offers Channel 13.
	flow.network.offer_channel = true
	add_child(flow.network)
	flow.story = StoryOverlay.new()
	add_child(flow.story)
	flow.file = ShowFlow.FileOverlay.new()
	add_child(flow.file)
	flow.menu = ShowFlow.MenuOverlay.new()
	add_child(flow.menu)
	flow.handbook = HandbookOverlay.new()
	add_child(flow.handbook)
