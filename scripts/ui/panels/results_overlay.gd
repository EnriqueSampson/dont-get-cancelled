class_name ResultsOverlay
extends ColorRect

## What comes up between episodes, all on one page: the ratings, the
## writers' pitch, the studio shop (after a shop night only), whatever has
## come up backstage, the casting call and the storyboard for the next
## episode, with one START at the foot. A season opens on the casting call
## and the storyboard, and ends on the ratings alone.

## The player has cast the next episode: `picks` are the newcomers chosen.
signal next_episode(picks: Array[Contestant])
## The season is over and the player is ready to go back to the Network.
signal season_over

const SponsorArt := preload("res://scripts/ui/sponsor_art.gd")

## What the producer has to say on these pages after a new showrunner's
## first episode, by page ("results", "cancelled", "casting"). ShowFlow
## sets it and clears it; {} for anyone else.
var producer_notes := {}

## How wide the page is, and a candidate's tile on the casting call: five
## to a row, so the biggest call (nine) is two rows.
const PAGE_WIDTH := 1080
const CANDIDATE_SIZE := Vector2(192, 158)
## How big a candidate's figure is drawn on their tile, and the height of
## the band across the top of the tile it stands in.
const CANDIDATE_FIGURE := 0.66
const CANDIDATE_BAND := 78.0


var _box: VBoxContainer
## The page scrolls if it ever gets taller than the window.
var _scroll: ScrollContainer
## The way on from a page (its big buttons), under the scrolling part so it
## is always on screen.
var _footer: HBoxContainer
## What the contestants have written on the shop's receipt, for the shop
## page after the ratings.
var _receipt := ""
## The ratings, as rows of who, how and how many.
var _ledger: GridContainer
var _season: Season
## Where the shop is rebuilt after a reroll or a cut.
var _shop: VBoxContainer
var _picks: Array[Contestant] = []
## The deck wall: every card in the deck laid out in rows, opened from the
## shop. null while it is shut. While it is open the page under it is
## hidden (those are its children, parked), not thrown away.
var _deck: VBoxContainer
var _parked: Array[Control] = []
## What a click on the wall does: "look" picks a card to see up close,
## "stitch" picks the card to sew into the one being kept.
var _deck_mode := "look"
## The deck index of the card being looked at (-1 for none), and how the
## wall is sorted: by "kind", "name" or "cost".
var _inspected := -1
var _deck_sort := "kind"
## The deck index of the card being kept in a stitch (-1 until it's chosen).
var _stitch_host := -1
## The deck index of the card to be sewn into it and destroyed (-1 until
## it's chosen). With both chosen, the shop shows what they would make.
var _stitch_donor := -1
## What the shop has for sale on this visit, and which of its cards have
## been bought. They change only when the player pays for new offers.
var _offers := {}
var _bought: Array[int] = []
## The writers' pitch, over the shop while there is one, and what became of
## it once it was answered.
var _pitch_box: VBoxContainer
var _pitch_result := ""
## The prop on offer has been bought, and the prop the player is choosing
## someone for ("" when they aren't).
var _gear_bought := false
## The shop's tool has been bought on this visit.
var _tool_bought := false
var _gear_pick := ""
## The ratings this page opens on ({} when it opens without them: a new
## season, or a season picked up again), and what came of a backstage
## choice made on it ({name, label, after}, or {}).
var _results := {}
var _backstage_result := {}
## The way on from the page, at its foot: disabled until the casting call's
## chairs are filled.
var _start: Button
## Where the page was scrolled to when the deck wall opened over it.
var _deck_scroll := 0


func _init() -> void:
	theme = BroadcastTheme.build()
	color = Color(0.02, 0.01, 0.04, 0.82)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(PAGE_WIDTH, 0)
	center.add_child(panel)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# The scrollbar's width is kept free whether it shows or not. If it
	# weren't, the page could flip for ever inside one frame: the bar
	# appears, the page narrows, the tiles reflow into shorter rows that
	# fit, the bar goes, the page widens, the rows grow again. That loop
	# overflows the engine's message queue and crashes it.
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	var frame := VBoxContainer.new()
	frame.add_theme_constant_override("separation", 8)
	panel.add_child(frame)
	frame.add_child(_scroll)
	_footer = HBoxContainer.new()
	_footer.add_theme_constant_override("separation", 10)
	frame.add_child(_footer)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 8)
	_scroll.add_child(_box)


## Keeps the page as tall as what's on it, up to the height of the window.
func _process(_delta: float) -> void:
	if visible:
		var footer := _footer.get_combined_minimum_size().y + 8.0 if _footer.visible and _footer.get_child_count() > 0 else 0.0
		_scroll.custom_minimum_size.y = minf(_box.get_combined_minimum_size().y, get_viewport_rect().size.y - 70.0 - footer)


## Shows the episode `results` (from Season.end_episode) and, depending on
## where that left the season, the shop or the final summary. `report` is
## what the Network made of a season that has just ended, and `note` is
## anything the contestants have written on the shop's receipt.
func show_results(season: Season, results: Dictionary, report: Dictionary = {}, note := "") -> void:
	_season = season
	_stitch_host = -1
	_stitch_donor = -1
	if season.state == Season.State.PLAYING:
		_results = results
		_receipt = note
		_begin_visit()
		_compose()
		visible = true
		return
	_results = {}
	_clear()
	_add_ratings(results)
	var stars := PackedStringArray()
	for contestant in season.group:
		if contestant.is_alive() and contestant.is_star():
			stars.append(contestant.display_name)
	var summary := "%d episodes aired  ·  %s viewers in total  ·  %d contestants lost" % [season.episode_index + (1 if season.state == Season.State.RENEWED else 0), LiveBadge.format_count(season.total_viewers), season.deaths]
	if not stars.is_empty():
		summary += "\nStill standing: %s. They keep asking who owns the network." % ", ".join(stars)
	_note(summary, BroadcastTheme.MUTED)
	if not report.is_empty():
		var entry: Dictionary = report["entry"]
		_note("The Network pays %d royalties for it%s." % [int(report["royalties"]), ", and will rerun it for %s an hour" % VitalsPanel.number(snappedf(float(entry["rate"]), 0.1)) if report["kept"] else ""], BroadcastTheme.SAFE)
		if int(report.get("daily_bonus", 0)) > 0:
			_note("That was today's broadcast: %d of those royalties are for showing up." % int(report["daily_bonus"]), BroadcastTheme.SAFE)
		if report.get("show_trust", false) and int(report["trust"]) > 0:
			_note("The contestants remember how you ran it: +%d trust." % int(report["trust"]), BroadcastTheme.MAGENTA.lightened(0.3))
	_button("BACK TO THE NETWORK ▶", func() -> void: season_over.emit())
	visible = true


## The top of the page: how the episode `results` added up, against its
## target, and what it means for the season.
func _add_ratings(results: Dictionary) -> void:
	var season := _season
	match season.state:
		Season.State.CANCELLED:
			_heading("CANCELLED", 54, BroadcastTheme.DANGER)
		Season.State.RENEWED:
			_heading("RENEWED FOR SEASON 2!", 48, BroadcastTheme.GOLD)
		_:
			_heading("THE RATINGS ARE IN", 40, BroadcastTheme.CYAN)
	var word := "cancelled" if season.state == Season.State.CANCELLED else "results"
	if producer_notes.has(word):
		_box.add_child(ShowFlow.CoachOverlay.note(str(producer_notes[word])))
	_ledger = GridContainer.new()
	_ledger.columns = 3
	_ledger.add_theme_constant_override("h_separation", 24)
	_ledger.add_theme_constant_override("v_separation", 3)
	_box.add_child(_ledger)
	for row: Dictionary in results["rows"]:
		var contestant: Contestant = row["contestant"]
		var gasp := float(row["gasp"])
		var how := "%s   ·   %s spectacle x %s" % [row["label"], VitalsPanel.number(float(row["spectacle"])), VitalsPanel.number(float(row["multiplier"]))]
		var hype := float(row.get("hype", 0.0))
		if hype > 0.0:
			how += " x %s %s" % [VitalsPanel.number(1.0 + gasp + hype), "gasp and ovation" if gasp > 0.0 else "ovation"]
		elif gasp > 0.0:
			how += " x %s gasp" % VitalsPanel.number(1.0 + gasp)
		if float(row.get("brink", 1.0)) > 1.0:
			how += " x %s money shot" % VitalsPanel.number(float(row["brink"]))
		_row(contestant.display_name, how, LiveBadge.format_count(int(row["viewers"])), BroadcastTheme.DANGER if not contestant.is_alive() else (BroadcastTheme.GOLD if float(row["multiplier"]) >= 3.0 else BroadcastTheme.TEXT))
	if int(results["bonus"]) > 0:
		_row("Packed House Seating Co.", "nobody died", "+%s" % LiveBadge.format_count(int(results["bonus"])), BroadcastTheme.SAFE, "packed")
	if int(results.get("head_start", 0)) > 0:
		_row("Already watching", "before it opened", "+%s" % LiveBadge.format_count(int(results["head_start"])), BroadcastTheme.SAFE)
	if int(results.get("unrest_bonus", 0)) > 0:
		_row("Riot Gear Rentals", "%d unrest" % season.episode.unrest(), "+%s" % LiveBadge.format_count(int(results["unrest_bonus"])), BroadcastTheme.SAFE, "riot")
	if int(results.get("fan_club", 0)) > 0:
		_row("Official Fan Club Ltd", "the stars still standing", "+%s" % LiveBadge.format_count(int(results["fan_club"])), BroadcastTheme.SAFE, "fanclub")
	if int(results.get("mutiny", 0)) > 0:
		_row("Pay-Per-View Uprisings", "the mutiny", "+%s" % LiveBadge.format_count(int(results["mutiny"])), BroadcastTheme.SAFE, "ppv")
	if int(results["encounters"]) > 0:
		_row("In the corridors", "", "+%s" % LiveBadge.format_count(int(results["encounters"])), BroadcastTheme.SAFE)
	if float(results.get("buzz", 1.0)) > 1.0:
		var moments: Dictionary = results.get("buzz_moments", {})
		var why := PackedStringArray()
		if float(results.get("buzz_start", 1.0)) > 1.0:
			why.append("started at x%.2f" % float(results["buzz_start"]))
		for kind: String in ["scare", "jackpot", "payoff", "warmup"]:
			var count := int(moments.get(kind, 0))
			if count > 0:
				why.append("%d %s" % [count, {"scare": ["scare", "scares"], "jackpot": ["jackpot", "jackpots"], "payoff": ["set-up paid off", "set-ups paid off"], "warmup": ["warm-up", "warm-ups"]}[kind][0 if count == 1 else 1]])
		_row("The buzz", ", ".join(why), "x %.2f" % float(results["buzz"]), BroadcastTheme.MAGENTA.lightened(0.2))
	if float(results.get("favourite_factor", 1.0)) < 1.0:
		_row("The audience's favourite died", "", "x %s" % VitalsPanel.number(float(results["favourite_factor"])), BroadcastTheme.DANGER)
	if float(results.get("dead_air_factor", 1.0)) < 1.0:
		_row("Dead air", "you pulled the plug", "x %s" % VitalsPanel.number(float(results["dead_air_factor"])), BroadcastTheme.DANGER)
	if float(results["order_factor"]) < 1.0:
		_row("Executive order broken", "", "x %s" % VitalsPanel.number(float(results["order_factor"])), BroadcastTheme.DANGER)
	if not season.episode.demand.is_empty():
		var met: bool = results.get("demand_met", false)
		_row("%s wanted" % season.episode.demand_sponsor, str(Content.DEMANDS[season.episode.demand]["text"]), "+$%d" % season.episode.demand_pays() if met else "not this time", BroadcastTheme.SAFE if met else BroadcastTheme.MUTED, _sponsor_named(season.episode.demand_sponsor))
	var target := int(results["target"])
	var tier: Dictionary = results.get("tier", {})
	_heading("%s VIEWERS  ·  TARGET %s%s" % [LiveBadge.format_count(int(results["total"])), LiveBadge.format_count(target), "  ·  %s!" % tier["name"] if not tier.is_empty() else ""], 26, BroadcastTheme.SAFE if results["passed"] else BroadcastTheme.DANGER)
	if not tier.is_empty() and season.state == Season.State.PLAYING:
		_note("%s: %s the target. The network sends its thanks: %s." % [tier["name"], "double" if float(tier["at"]) >= 2.0 else "half as much again as", tier["text"]], BroadcastTheme.GOLD)
		if not str(results.get("tool_gift", "")).is_empty():
			_note("In your kit now: %s. %s" % [str(Content.CARDS[str(results["tool_gift"])]["name"]).to_upper(), Content.CARDS[str(results["tool_gift"])]["text"]], BroadcastTheme.GOLD.darkened(0.15))
	if results.get("warning", false):
		_note("Short of the target. The network lets it go, once: this is your warning. The next episode's target is %d%% higher, and the next miss is the end." % roundi(Content.WARNING_TARGET_RISE * 100.0), BroadcastTheme.DANGER.lightened(0.2))
	if results.get("stay", false):
		_note("Short of the target, and still on air: the network has granted a stay of execution. %s." % ("That was the last one this season" if season.stays_left == 0 else "%d left this season" % season.stays_left), BroadcastTheme.GOLD)
	if results.get("broken", false):
		_note("Someone died on your watch. The Last Broadcast is over.", BroadcastTheme.DANGER)
	if results["outranked"]:
		_note("You hit the target, and every other desk still beat you. Last place clears their desk.", BroadcastTheme.DANGER)
	elif int(results["cancelled_desk"]) != 0:
		_note("Desk %02d came last and has been cancelled. You are %s of %d." % [int(results["cancelled_desk"]), _ordinal(int(results["rank"])), season.desks_running()], BroadcastTheme.MUTED)
	if season.state == Season.State.PLAYING:
		if season.is_solo():
			_note("+$%d budget  ·  he heals %d%% and sleeps off half his nerves  ·  his trust: %d" % [int(results["budget_earned"]), roundi(season.heal_between_episodes() * 100.0), int(season.solo_record.get("trust", 0))], BroadcastTheme.MUTED)
		else:
			_note("+$%d budget  ·  survivors heal %d%%  ·  stars grow defiant" % [int(results["budget_earned"]), roundi(season.heal_between_episodes() * 100.0)], BroadcastTheme.MUTED)


## Opens on the casting call and the storyboard, for a season's first
## episode.
func show_casting(season: Season) -> void:
	_season = season
	# A new season is nobody's first day.
	if not season.first_day:
		producer_notes = {}
	_results = {}
	_receipt = ""
	_begin_visit()
	_compose()
	visible = true


## A new season's first page: pick two of the three departments on offer,
## then on to the casting call and the storyboard.
func show_departments(season: Season) -> void:
	_season = season
	producer_notes = {}
	_show_departments()
	visible = true


func _show_departments() -> void:
	_clear()
	_heading("THIS SEASON'S DEPARTMENTS", 40, BroadcastTheme.CYAN)
	_note("Pick two. The shop and the writers lean toward their cards all season, and each flies a banner: a rule every one of its cards plays by until the finale.", BroadcastTheme.MUTED)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_box.add_child(row)
	var picks: Array[String] = _season.departments.duplicate()
	var sheets: Array[Button] = []
	var go := Button.new()
	var offers := _season.department_offers()
	var pool := _season.shop_pool()
	for department_id in offers:
		var department: Dictionary = Content.DEPARTMENTS[department_id]
		var sheet := Button.new()
		sheet.custom_minimum_size = Vector2(0, 230)
		sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sheet.focus_mode = Control.FOCUS_NONE
		sheet.toggle_mode = true
		sheet.button_pressed = picks.has(department_id)
		for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			var paper := StyleBoxFlat.new()
			paper.bg_color = Color("fffaf0") if state.begins_with("hover") else Color("f6f1e3")
			paper.set_corner_radius_all(2)
			paper.set_border_width_all(4 if state.contains("pressed") else 1)
			paper.border_color = BroadcastTheme.GOLD if state.contains("pressed") else Color(0, 0, 0, 0.3)
			paper.shadow_color = Color(0, 0, 0, 0.45)
			paper.shadow_size = 6
			paper.shadow_offset = Vector2(2, 4)
			sheet.add_theme_stylebox_override(state, paper)
		row.add_child(sheet)
		sheets.append(sheet)
		var column := VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
		column.add_theme_constant_override("separation", 4)
		sheet.add_child(column)
		var write := func(text: String, font: Font, font_size: int, colour: Color) -> void:
			var label := Label.new()
			label.text = text
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.add_theme_font_override("font", font)
			label.add_theme_font_size_override("font_size", font_size)
			label.add_theme_constant_override("line_spacing", -3)
			label.add_theme_color_override("font_color", colour)
			column.add_child(label)
		var own := str(Content.DECKS[_season.deck_kit].get("department", "")) == department_id
		write.call("YOUR DECK'S OWN" if own else "DEPARTMENT", DeskPanel.MARKER_FONT, 12, DeskPanel.INK.lerp(DeskPanel.SPENT, 0.4))
		write.call(str(department["name"]), DeskPanel.MARKER_FONT, 24, DeskPanel.RED_INK)
		write.call("BANNER: %s" % department["text"], DeskPanel.HAND_FONT, 16, DeskPanel.INK)
		# A few of the cards it would lean the shop toward.
		var cards := PackedStringArray()
		for card_id in pool:
			if cards.size() < 4 and Content.department_of(Content.kind_of(Content.CARDS[card_id])) == department_id:
				cards.append(str(Content.CARDS[card_id]["name"]))
		write.call("Cards like %s." % ", ".join(cards) if not cards.is_empty() else "Nothing of theirs is open to you yet.", DeskPanel.HAND_FONT, 14, DeskPanel.INK.lerp(DeskPanel.SPENT, 0.3))
		sheet.pressed.connect(func() -> void:
			SoundBoard.cue("card_pick")
			if picks.has(department_id):
				picks.erase(department_id)
			else:
				picks.append(department_id)
				# Two at most: the one picked first gives way.
				while picks.size() > Content.SEASON_DEPARTMENTS:
					picks.pop_front()
			for index in range(sheets.size()):
				sheets[index].set_pressed_no_signal(picks.has(offers[index]))
			go.disabled = picks.size() != Content.SEASON_DEPARTMENTS)
	go.text = "TO THE CASTING CALL ▶"
	go.custom_minimum_size = Vector2(0, 54)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.add_theme_font_size_override("font_size", 24)
	go.disabled = picks.size() != Content.SEASON_DEPARTMENTS
	go.pressed.connect(func() -> void:
		if _season.choose_departments(picks):
			_results = {}
			_receipt = ""
			_begin_visit()
			_compose())
	_footer.add_child(go)


## Opens the page between episodes for a season picked up between them.
## `note` is anything written on the shop's receipt.
func show_between(season: Season, note := "") -> void:
	_season = season
	_stitch_host = -1
	_stitch_donor = -1
	_results = {}
	_receipt = note
	_begin_visit()
	_compose()
	visible = true


## A new visit to the page: nothing answered on it yet, and the shop's
## offers drawn once, if it is open.
func _begin_visit() -> void:
	_pitch_result = ""
	_backstage_result = {}
	if _season.shop_open:
		_roll_offers()
	else:
		_offers = {}


## Builds the whole page. `keep_scroll` keeps it where it was scrolled to,
## for a page rebuilt by something done on it.
func _compose(keep_scroll := false) -> void:
	_clear(keep_scroll)
	# A page for reading and choosing: the music steps back.
	SoundBoard.hush_music(true)
	if not _results.is_empty():
		_add_ratings(_results)
	elif _season.episode_index > 0:
		_note("Episode %d is in the can. Episode %d is next: %s viewers to beat." % [_season.episode_index, _season.episode_index + 1, LiveBadge.format_count(_season.target())], BroadcastTheme.MUTED)
	if not _receipt.is_empty():
		_note(_receipt, BroadcastTheme.MAGENTA.lightened(0.3))
	_pitch_box = null
	if not _season.pitch.is_empty() or not _pitch_result.is_empty():
		_rule()
		_pitch_box = VBoxContainer.new()
		_pitch_box.add_theme_constant_override("separation", 6)
		_box.add_child(_pitch_box)
		_build_pitch()
	_shop = null
	if _season.shop_open and not _offers.is_empty():
		_rule()
		_shop = VBoxContainer.new()
		_shop.add_theme_constant_override("separation", 6)
		_box.add_child(_shop)
		_build_shop()
	if not _season.backstage_event.is_empty() or not _backstage_result.is_empty():
		_rule()
		_add_backstage()
	_start = Button.new()
	_start.custom_minimum_size = Vector2(0, 54)
	_start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_start.add_theme_font_size_override("font_size", 24)
	_start.pressed.connect(func() -> void:
		var picks := _picks.duplicate()
		_picks.clear()
		next_episode.emit(picks))
	if not _season.is_solo():
		_rule()
		_add_casting()
	_rule()
	_add_routes()
	_footer.add_child(_start)
	_update_start()


## Says on START what it waits for: newcomers still to pick, or nothing.
func _update_start() -> void:
	if _start == null or not is_instance_valid(_start):
		return
	var missing := 0 if _season.is_solo() else mini(_season.open_slots(), _season.casting_call().size()) - _picks.size()
	_start.disabled = missing > 0
	if missing > 0:
		_start.text = "PICK %d MORE NEWCOMER%s" % [missing, "" if missing == 1 else "S"]
	else:
		_start.text = "START THE FINALE ▶" if _season.is_finale() else "START THE EPISODE ▶"


## The names the page's parts had when they were pages of their own. Each
## builds the one page now.
func _show_shop() -> void:
	_compose()


func _show_casting() -> void:
	_compose()


func _show_routes() -> void:
	_compose()


func _show_backstage() -> void:
	_compose()


## A line between two parts of the page.
func _rule() -> void:
	if _box.get_child_count() == 0:
		return
	var line := HSeparator.new()
	line.add_theme_constant_override("separation", 14)
	_box.add_child(line)


# --- The shop ----------------------------------------------------------------------

## The writers' pitch: a card to take for free, or a pass for a little
## budget. Once answered it says what was done.
func _build_pitch() -> void:
	for child in _pitch_box.get_children():
		_pitch_box.remove_child(child)
		child.queue_free()
	if _season.pitch.is_empty():
		_note(_pitch_result, BroadcastTheme.MUTED, _pitch_box)
		return
	var heading := Label.new()
	heading.text = "THE WRITERS' PITCH  ·  ONE OF THESE, FREE"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BroadcastTheme.headline(heading, 22, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
	_pitch_box.add_child(heading)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	_pitch_box.add_child(row)
	for index in range(_season.pitch.size()):
		var card_id := _season.pitch[index]
		var data := Content.with_banners(Content.card(card_id), _season.departments)
		var button := DeskPanel.card(data, {"zoom": 1.15, "tag": "FREE", "usable": true})
		button.pressed.connect(func() -> void:
			if _season.take_pitch(index):
				SoundBoard.cue("buy")
				_pitch_result = "From the writers' pitch: %s, into the deck." % data["name"]
				_build_pitch()
				_build_shop())
		row.add_child(button)
	# Or, instead of a new card, the writers work on one already in the deck.
	var instead := VBoxContainer.new()
	instead.add_theme_constant_override("separation", 6)
	instead.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(instead)
	var punch := _chip(instead, "PUNCH UP A CARD ▶")
	punch.tooltip_text = "Instead of a new card, the writers improve one you have: +%d damage, more healing, or 1 airtime cheaper. A card is improved once." % Content.PUNCH_DAMAGE
	punch.pressed.connect(_open_pitch_wall.bind("punch"))
	var trim := _chip(instead, "CUT A CARD ▶")
	trim.tooltip_text = "Instead of a new card, the writers cut one from your deck, for free: a thinner deck draws its best cards more often."
	trim.disabled = _season.deck.size() <= Content.MIN_DECK
	if trim.disabled:
		trim.tooltip_text = "The deck can't go below %d cards." % Content.MIN_DECK
	trim.pressed.connect(_open_pitch_wall.bind("pitch_cut"))
	var pass_on := _chip(instead, "PASS  +$%d" % Content.PITCH_PASS)
	pass_on.tooltip_text = "Turn the writers down and keep their fee: a thin deck draws its best cards more often."
	pass_on.pressed.connect(func() -> void:
		if _season.pass_pitch():
			SoundBoard.cue("deal")
			_pitch_result = "You passed on the writers' pitch and kept $%d." % Content.PITCH_PASS
			_build_pitch()
			_build_shop())


## Opens the deck wall to answer the pitch with a card already in the deck:
## "punch" to punch one up, "pitch_cut" to cut one.
func _open_pitch_wall(mode: String) -> void:
	_show_deck()
	_deck_mode = mode
	_refresh()


## The pitch has been answered from the deck wall: say so, and go back to
## the page.
func _pitch_answered(result: String) -> void:
	_pitch_result = result
	_close_deck()


func _roll_offers() -> void:
	_offers = _season.shop_offers()
	# The held cards come first, then the new ones: one list, by index.
	var listed: Array = (_offers["held"] as Array).duplicate()
	listed.append_array(_offers["cards"])
	_offers["listed"] = listed
	_bought.clear()
	_gear_bought = false
	_gear_pick = ""
	_tool_bought = false


func _build_shop() -> void:
	if _shop == null or not is_instance_valid(_shop):
		return
	for child in _shop.get_children():
		_shop.remove_child(child)
		child.queue_free()
	var heading := Label.new()
	heading.text = "THE STUDIO SHOP  ·  BUDGET $%d" % _season.budget
	BroadcastTheme.headline(heading, 22, BroadcastTheme.GOLD, Color(0, 0, 0, 0.6))
	_shop.add_child(heading)
	if not _season.departments.is_empty():
		var banners := Label.new()
		banners.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		banners.text = "THIS SEASON:  %s" % "    ".join(_season.departments.map(func(department_id: String) -> String: return "%s (%s)" % [Content.DEPARTMENTS[department_id]["name"], Content.DEPARTMENTS[department_id]["text"]]))
		banners.add_theme_font_size_override("font_size", 13)
		banners.add_theme_color_override("font_color", BroadcastTheme.CYAN.lightened(0.2))
		_shop.add_child(banners)
	# A flow, not a row: with a sponsor and a prop on offer there can be more
	# tiles than fit across the page.
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	_shop.add_child(row)
	var cards: Array = _offers["listed"]
	var held_count := (_offers["held"] as Array).size()
	for index in range(cards.size()):
		var card_id := str(cards[index])
		var data := Content.with_banners(Content.card(card_id), _season.departments)
		var sold := _bought.has(index)
		var price_tag := "$%d" % _season.card_price(card_id)
		var button := DeskPanel.card(data, {"zoom": 1.15, "tag": "BOUGHT" if sold else ("ON HOLD %s" % price_tag if index < held_count else price_tag), "usable": not sold and _season.budget >= _season.card_price(card_id)})
		button.pressed.connect(func() -> void:
			if _season.buy_card(card_id):
				SoundBoard.cue("buy")
				_bought.append(index)
				_build_shop())
		if sold or (_season.spikes <= 0 and _season.hold_slots <= 0):
			row.add_child(button)
			continue
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 3)
		column.add_child(button)
		row.add_child(column)
		_add_card_tools(column, index, card_id, index < held_count)
	var sponsor_id := str(_offers["sponsor"])
	if not sponsor_id.is_empty():
		var data: Dictionary = Content.SPONSORS[sponsor_id]
		var signed := _season.sponsors.has(sponsor_id)
		var full := _season.sponsors.size() >= _season.sponsor_slots
		var price := _season.sponsor_price(sponsor_id)
		var can_sign := not signed and not full and _season.budget >= price
		var why := ""
		if full and not signed:
			# Say why on the tile itself: nobody hovers a button that's greyed out.
			why = "NO FREE AD SLOT: YOU HAVE %d OF %d." % [_season.sponsors.size(), _season.sponsor_slots]
		var button := _sponsor_tile(sponsor_id, "SIGNED" if signed else "$%d" % price, can_sign, why)
		row.add_child(button)
		if full and not signed:
			button.tooltip_text = "A season holds %d sponsor%s. %s" % [_season.sponsor_slots, "" if _season.sponsor_slots == 1 else "s", "Buy Regional Sales, National Sales and A Fourth Ad Slot on the Network's tree for more." if not _season.everything else "That is every slot there is."]
		button.pressed.connect(func() -> void:
			if _season.buy_sponsor(sponsor_id):
				SoundBoard.cue("buy")
				_build_shop())
	var gear_id := str(_offers.get("gear", ""))
	if not gear_id.is_empty():
		var data: Dictionary = Content.GEAR[gear_id]
		var takers := _season.group.filter(func(contestant: Contestant) -> bool: return _season.gear_refusal(gear_id, contestant).is_empty())
		var button := _tile(row, "PROP: %s  $%d\n%s" % [str(data["name"]).to_upper(), _season.gear_price(gear_id), data["text"]], Vector2(176, DeskPanel.CARD_SIZE.y * 1.15))
		button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		button.tooltip_text = "A prop goes to one survivor, who keeps it until they leave the show. One prop each."
		if _gear_bought:
			button.text = "HANDED OVER\n" + str(data["name"])
		elif takers.is_empty():
			button.text = "PROP: %s\nNOBODY TO GIVE IT TO.\nA prop goes to a survivor who isn't carrying one." % str(data["name"]).to_upper()
		button.disabled = _gear_bought or takers.is_empty() or _season.budget < _season.gear_price(gear_id)
		button.toggle_mode = true
		button.button_pressed = _gear_pick == gear_id
		button.pressed.connect(func() -> void:
			_gear_pick = "" if _gear_pick == gear_id else gear_id
			_build_shop())
	# A production tool for the kit: one use, dealt into every first hand.
	var tool_id := str(_offers.get("tool", ""))
	if not tool_id.is_empty():
		var full := _season.kit.size() >= Content.KIT_SIZE
		var tool := _tile(row, "TOOL: %s  $%d\n%s\nYour kit: %d of %d." % [str(Content.CARDS[tool_id]["name"]).to_upper(), _season.card_price(tool_id), _sentence(str(Content.CARDS[tool_id]["text"]).trim_prefix("Tool, one use: ")), _season.kit.size(), Content.KIT_SIZE], Vector2(176, DeskPanel.CARD_SIZE.y * 1.15))
		tool.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		tool.tooltip_text = "A tool is used once. It isn't shuffled into the deck: it's dealt into the first hand of every episode until you use it."
		tool.disabled = full or _season.budget < _season.card_price(tool_id) or _tool_bought
		if _tool_bought:
			tool.text = "IN YOUR KIT\n%s" % Content.CARDS[tool_id]["name"]
		elif full:
			tool.text = "TOOL: %s\nYOUR KIT IS FULL: %d OF %d." % [str(Content.CARDS[tool_id]["name"]).to_upper(), _season.kit.size(), Content.KIT_SIZE]
		tool.pressed.connect(func() -> void:
			if _season.buy_tool(tool_id):
				_tool_bought = true
				SoundBoard.cue("buy")
				_build_shop())
	# The One-Man Show's wardrobe: something for his look.
	var piece_id := str(_offers.get("wardrobe", ""))
	if not piece_id.is_empty():
		var owned := _season.wardrobe().has(piece_id)
		var piece := _tile(row, "WARDROBE: %s  $%d\nFor his look. Dress him from his file." % [str(Content.Solo.WARDROBE[piece_id]["name"]).to_upper(), _season.wardrobe_price(piece_id)] if not owned else "BOUGHT: %s\nDress him from his file." % str(Content.Solo.WARDROBE[piece_id]["name"]).to_upper(), Vector2(176, DeskPanel.CARD_SIZE.y * 1.15))
		piece.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		piece.disabled = owned or _season.budget < _season.wardrobe_price(piece_id)
		piece.pressed.connect(func() -> void:
			if _season.buy_wardrobe(piece_id):
				SoundBoard.cue("buy")
				_build_shop())
	var reroll := _tile(row, "NEW OFFERS\n%s" % ("FREE" if _season.reroll_price() == 0 else "$%d" % _season.reroll_price()), Vector2(96, 92))
	reroll.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	reroll.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	reroll.disabled = _season.budget < _season.reroll_price()
	reroll.pressed.connect(func() -> void:
		if _season.reroll():
			SoundBoard.cue("deal")
			_roll_offers()
			_build_shop())
	if not _gear_pick.is_empty():
		_build_gear_picker()
	_build_deck()


## `text` with a capital letter to start it.
static func _sentence(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1) if not text.is_empty() else text


## The shop tools under a card on offer (Your Desk's): spike it, and put it
## on hold or let it go. `from_hold` is a card that was on hold already.
func _add_card_tools(column: VBoxContainer, index: int, card_id: String, from_hold: bool) -> void:
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 3)
	column.add_child(tools)
	if _season.spikes > 0:
		var spike := _chip(tools, "SPIKE")
		spike.add_theme_font_size_override("font_size", 11)
		spike.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spike.disabled = _season.spikes_left() <= 0
		spike.tooltip_text = "Never offered again this season, in the shop or the pitch, and another card takes its place. %d spike%s left on this visit." % [_season.spikes_left(), "" if _season.spikes_left() == 1 else "s"]
		spike.pressed.connect(func() -> void:
			if _season.spike(card_id):
				SoundBoard.cue("deal")
				var listed: Array = _offers["listed"]
				for other in range(listed.size()):
					if str(listed[other]) == card_id and not _bought.has(other):
						listed[other] = _season.fresh_offer()
				_build_shop())
	if _season.hold_slots > 0:
		var holding := _season.held.has(card_id)
		var hold := _chip(tools, "LET GO" if holding else "HOLD")
		hold.add_theme_font_size_override("font_size", 11)
		hold.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hold.disabled = not holding and _season.held.size() >= _season.hold_slots
		hold.tooltip_text = ("On hold: it waits for you in every shop until you buy it. Let it go to free the hold." if holding else "Put it on hold: it waits for you in every shop until you buy it or let it go. %d of %d holds used." % [_season.held.size(), _season.hold_slots])
		hold.pressed.connect(func() -> void:
			if holding:
				_season.release(card_id)
			else:
				_season.hold(card_id)
			SoundBoard.cue("deal")
			_build_shop())
	if from_hold:
		column.tooltip_text = "On hold from an earlier visit."


## A sponsor on offer, the size of a card: its logo across the top, its name,
## what it does, and a sticker with `tag` (the price, or SIGNED). `why` is
## said in red in place of the sticker when it can't be signed.
func _sponsor_tile(sponsor_id: String, tag: String, usable: bool, why := "") -> Button:
	var data: Dictionary = Content.SPONSORS[sponsor_id]
	var button := Button.new()
	button.custom_minimum_size = Vector2(176, DeskPanel.CARD_SIZE.y * 1.15)
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = not usable
	button.tooltip_text = "A sponsor.  %s" % data["text"]
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	column.add_theme_constant_override("separation", 2)
	button.add_child(column)
	var logo := Control.new()
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo.custom_minimum_size.y = 62.0
	logo.draw.connect(func() -> void: SponsorArt.paint(logo, sponsor_id, Rect2(Vector2.ZERO, logo.size), not usable))
	column.add_child(logo)
	var title := Label.new()
	title.text = str(data["name"]).to_upper()
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_override("font", BroadcastTheme.HEADLINE_FONT)
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_constant_override("line_spacing", -3)
	column.add_child(title)
	var words := Label.new()
	words.text = str(data["text"])
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.size_flags_vertical = Control.SIZE_EXPAND_FILL
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.clip_text = true
	words.add_theme_font_size_override("font_size", 11)
	words.add_theme_constant_override("line_spacing", -2)
	column.add_child(words)
	var foot := Label.new()
	foot.text = why if not why.is_empty() else tag
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foot.add_theme_font_override("font", DeskPanel.MARKER_FONT if why.is_empty() else BroadcastTheme.HEADLINE_FONT)
	foot.add_theme_font_size_override("font_size", 14 if why.is_empty() else 11)
	column.add_child(foot)
	# The words go dark when the tile lights up under the pointer.
	var recolour := func() -> void:
		if not is_instance_valid(button):
			return
		var lit := button.is_hovered() and not button.disabled
		for label: Label in [title, words]:
			label.add_theme_color_override("font_color", BroadcastTheme.STUDIO if lit else (BroadcastTheme.TEXT if usable else BroadcastTheme.MUTED))
		foot.add_theme_color_override("font_color", BroadcastTheme.STUDIO if lit else (BroadcastTheme.DANGER.lightened(0.2) if not why.is_empty() else (BroadcastTheme.GOLD if usable else BroadcastTheme.MUTED)))
	button.mouse_entered.connect(recolour)
	button.mouse_exited.connect(recolour)
	recolour.call()
	return button


## Who gets the prop the player has clicked: a button for each survivor.
func _build_gear_picker() -> void:
	var data: Dictionary = Content.GEAR[_gear_pick]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_shop.add_child(row)
	var ask := Label.new()
	ask.text = "WHO GETS THE %s?" % str(data["name"]).to_upper()
	BroadcastTheme.headline(ask, 16, BroadcastTheme.GOLD, Color(0, 0, 0, 0.6))
	row.add_child(ask)
	for contestant: Contestant in _season.group:
		if not contestant.is_alive():
			continue
		var refusal := _season.gear_refusal(_gear_pick, contestant)
		var chip := _chip(row, "%s  ·  HP %d/%d%s" % [contestant.display_name, contestant.hp, contestant.max_hp, "  ·  %s" % contestant.perk_name() if contestant.perk != "plain" else ""])
		chip.disabled = not refusal.is_empty()
		chip.tooltip_text = refusal if not refusal.is_empty() else str(data["text"])
		chip.pressed.connect(func() -> void:
			if _season.buy_gear(_gear_pick, contestant):
				SoundBoard.cue("buy")
				_gear_bought = true
			_gear_pick = ""
			_build_shop())


## The way from the shop to the deck wall, and what can be done there.
func _build_deck() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_shop.add_child(row)
	var open := Button.new()
	open.text = "YOUR DECK  ·  %d CARDS ▶" % _season.deck.size()
	open.custom_minimum_size = Vector2(260, 44)
	open.add_theme_font_size_override("font_size", 18)
	open.focus_mode = Control.FOCUS_NONE
	open.pressed.connect(_show_deck)
	row.add_child(open)
	var about := Label.new()
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.add_theme_font_size_override("font_size", 13)
	about.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	var services := PackedStringArray(["Lay every card out and look at it."])
	if _season.cut_allowed():
		services.append("Cut one for free (%d left this season)." % _season.free_cuts if _season.free_cuts > 0 else "Cut one for $%d." % _season.cut_price())
	if _season.can_stitch:
		services.append("Sew two together for $%d." % _season.stitch_price())
	var missing := PackedStringArray()
	if not _season.cut_allowed():
		missing.append("The Cutting Room")
	if not _season.can_stitch:
		missing.append("Wardrobe")
	if not missing.is_empty():
		services.append("The Network's craft branch adds %s." % " and ".join(missing))
	about.text = "  ".join(services)
	row.add_child(about)


# --- The deck wall -----------------------------------------------------------------

## Opens the deck wall over the shop.
func _show_deck() -> void:
	if _deck != null:
		return
	_deck_scroll = _scroll.scroll_vertical
	for child in _box.get_children():
		if child is Control and (child as Control).visible:
			_parked.append(child)
			(child as Control).visible = false
	_footer.visible = false
	_deck = VBoxContainer.new()
	_deck.add_theme_constant_override("separation", 8)
	_box.add_child(_deck)
	_deck_mode = "look"
	_inspected = -1
	_stitch_host = -1
	_stitch_donor = -1
	_build_deck_wall()


## Shuts the deck wall and puts the page back.
func _close_deck() -> void:
	if _deck == null:
		return
	_deck_mode = "look"
	_stitch_host = -1
	_stitch_donor = -1
	# The page is built again under it: the deck and the budget have changed.
	_compose()
	_scroll.set_deferred("scroll_vertical", _deck_scroll)


## Rebuilds whichever of the deck wall and the shop is showing.
func _refresh() -> void:
	if _deck != null:
		_build_deck_wall()
	elif _shop != null and is_instance_valid(_shop):
		_build_shop()


## The deck's cards in the order the wall shows them, as deck indexes.
func _deck_order() -> Array:
	var order: Array = range(_season.deck.size())
	var key := func(index: int) -> Array:
		var data := Content.card(_season.deck[index])
		var kind := str(DeskPanel.mark(data)["kind"])
		match _deck_sort:
			"name":
				return [str(data["name"])]
			"cost":
				return [int(data["cost"]), str(data["name"])]
		return [kind, str(data["name"])]
	order.sort_custom(func(first: int, second: int) -> bool: return key.call(first) < key.call(second))
	return order


## The wall: every card in rows, and beside them whatever is being done to
## the one that has been picked.
func _build_deck_wall() -> void:
	for child in _deck.get_children():
		_deck.remove_child(child)
		child.queue_free()
	if maxi(_inspected, maxi(_stitch_host, _stitch_donor)) >= _season.deck.size():
		_inspected = -1
		_stitch_host = -1
		_stitch_donor = -1
		_deck_mode = "look"
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	_deck.add_child(top)
	var heading := Label.new()
	heading.text = "YOUR DECK  ·  %d CARDS  ·  BUDGET $%d" % [_season.deck.size(), _season.budget]
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	BroadcastTheme.headline(heading, 28, BroadcastTheme.GOLD, Color(0, 0, 0, 0.6))
	top.add_child(heading)
	var sort := _chip(top, "SORTED BY %s" % _deck_sort.to_upper())
	sort.tooltip_text = "Sort the wall by kind, by name or by what a card costs to play."
	sort.pressed.connect(func() -> void:
		_deck_sort = {"kind": "name", "name": "cost", "cost": "kind"}[_deck_sort]
		_build_deck_wall())
	var back := _chip(top, "BACK TO THE SHOP ▶")
	back.add_theme_font_size_override("font_size", 16)
	back.pressed.connect(_close_deck)
	var host: Dictionary = Content.card(_season.deck[_stitch_host]) if _stitch_host >= 0 else {}
	var hint := "Click a card to look at it."
	if _deck_mode == "stitch" and _stitch_host < 0:
		hint = "Stitching sews two of your cards into one. First, click the card to keep."
	elif _deck_mode == "stitch" and _stitch_donor < 0:
		hint = "Now click the card to sew into %s. That card is destroyed, and %s gains what its sticker says." % [host["name"], host["name"]]
	elif _deck_mode == "stitch":
		hint = "Check the new card on the right, then sew them together."
	elif _deck_mode == "punch":
		hint = "The writers will punch up one card for free. Click it to see what it becomes."
	elif _deck_mode == "pitch_cut":
		hint = "The writers will cut one card for free. Click it."
	_note(hint, BroadcastTheme.MUTED, _deck)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	_deck.add_child(body)
	var wall := HFlowContainer.new()
	wall.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wall.add_theme_constant_override("h_separation", 8)
	wall.add_theme_constant_override("v_separation", 8)
	body.add_child(wall)
	for index: int in _deck_order():
		var data := Content.card(_season.deck[index])
		var options := {}
		var refusal := ""
		if _deck_mode == "stitch" and index != _stitch_host:
			# What a card would add is on a sticker; why it can't be picked is
			# its tooltip.
			refusal = Content.stitch_refusal(data) if _stitch_host < 0 else Content.stitch_refusal(host, data)
			if not refusal.is_empty():
				options["usable"] = false
			elif _stitch_host >= 0:
				options["tag"] = ", ".join(Content.graft_phrases(host, data))
		if _deck_mode == "punch" and Content.punch_preview(_season.deck[index]).is_empty():
			refusal = "Already improved once." if data.has("stitched") else "Nothing to punch up: it costs nothing and rolls nothing."
			options["usable"] = false
		var button := DeskPanel.card(data, options)
		button.toggle_mode = true
		button.button_pressed = index == _stitch_host or index == _stitch_donor or (_deck_mode in ["look", "punch", "pitch_cut"] and index == _inspected)
		if not refusal.is_empty():
			button.tooltip_text = refusal
		button.pressed.connect(_on_deck_card.bind(index))
		wall.add_child(button)
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = 232
	side.add_theme_constant_override("separation", 6)
	body.add_child(side)
	_build_deck_side(side)


## Beside the wall: the picked card up close and what can be done with it,
## or the card a stitch would make.
func _build_deck_side(side: VBoxContainer) -> void:
	var close_up := func(data: Dictionary) -> void:
		var big := DeskPanel.card(data, {"zoom": 2.0})
		big.mouse_filter = Control.MOUSE_FILTER_IGNORE
		big.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		side.add_child(big)
	var say := func(text: String, color: Color) -> void:
		var label := Label.new()
		label.text = text
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 13)
		label.add_theme_color_override("font_color", color)
		side.add_child(label)
	var act := func(text: String, why_not: String, action: Callable) -> void:
		var button := Button.new()
		button.text = text
		button.custom_minimum_size.y = 40
		button.add_theme_font_size_override("font_size", 15)
		button.focus_mode = Control.FOCUS_NONE
		button.disabled = not why_not.is_empty()
		button.tooltip_text = why_not
		button.pressed.connect(action)
		side.add_child(button)
		if not why_not.is_empty():
			say.call(why_not, BroadcastTheme.MUTED)
	var thin := "The deck can't go below %d cards." % Content.MIN_DECK if _season.deck.size() <= Content.MIN_DECK else ""
	if _deck_mode == "stitch" and _stitch_host >= 0 and _stitch_donor >= 0:
		var made := Content.stitch_preview(_season.deck[_stitch_host], _season.deck[_stitch_donor])
		if not made.is_empty():
			close_up.call(made)
			say.call("%s is destroyed." % Content.card(_season.deck[_stitch_donor])["name"], BroadcastTheme.GOLD)
			act.call("SEW THEM TOGETHER  $%d" % _season.stitch_price(), "Not enough budget." if _season.budget < _season.stitch_price() else "", _confirm_stitch)
		act.call("PICK ANOTHER", "", func() -> void:
			_stitch_donor = -1
			_build_deck_wall())
		act.call("NEVER MIND", "", _cancel_stitch)
	elif _deck_mode == "stitch":
		if _stitch_host >= 0:
			close_up.call(Content.card(_season.deck[_stitch_host]))
			say.call("Keeping this one.", BroadcastTheme.GOLD)
		act.call("NEVER MIND", "", _cancel_stitch)
	elif _deck_mode == "punch" or _deck_mode == "pitch_cut":
		if _inspected >= 0:
			var picked := _season.deck[_inspected]
			if _deck_mode == "punch":
				close_up.call(Content.punch_preview(picked))
				act.call("PUNCH IT UP", "", func() -> void:
					var before := str(Content.card(picked)["name"])
					if _season.punch_up(_inspected):
						SoundBoard.cue("buy")
						_pitch_answered("The writers punched up %s." % before))
			else:
				close_up.call(Content.card(picked))
				act.call("CUT IT", "", func() -> void:
					var gone := str(Content.card(picked)["name"])
					if _season.pitch_cut(picked):
						SoundBoard.cue("card_back")
						_pitch_answered("The writers cut %s from the deck." % gone))
		else:
			say.call("Pick a card on the wall.", BroadcastTheme.MUTED)
		act.call("BACK TO THE PITCH", "", _close_deck)
	elif _inspected >= 0:
		var data := Content.card(_season.deck[_inspected])
		close_up.call(data)
		var copies := _season.deck.count(_season.deck[_inspected])
		say.call("%s.  " % DeskPanel.rarity_mark(data)["name"] + "%s.  %s to play.%s%s" % [DeskPanel.mark(data)["kind"], "Free" if int(data["cost"]) == 0 else "%d airtime" % int(data["cost"]), "  You have %d of these." % copies if copies > 1 else "", "  Stitched." if data.has("stitched") else ""], BroadcastTheme.TEXT)
		var cut_why := "The Network's craft branch adds The Cutting Room." if not _season.cut_allowed() else thin
		if cut_why.is_empty() and _season.budget < _season.cut_price():
			cut_why = "Not enough budget."
		act.call("CUT THIS CARD  FREE (%d LEFT)" % _season.free_cuts if _season.free_cuts > 0 else "CUT THIS CARD  $%d" % _season.cut_price(), cut_why, _cut_inspected)
		var stitch_why := "The Network's craft branch adds Wardrobe." if not _season.can_stitch else thin
		if stitch_why.is_empty():
			stitch_why = "Not enough budget." if _season.budget < _season.stitch_price() else Content.stitch_refusal(data)
		act.call("SEW A CARD INTO THIS  $%d" % _season.stitch_price(), stitch_why, _start_stitch)
	else:
		say.call("A thinner deck draws its best cards more often. A stitched card does two things for the airtime of one.", BroadcastTheme.MUTED)


## A click on a card on the wall.
func _on_deck_card(index: int) -> void:
	if index < 0 or index >= _season.deck.size():
		return
	if _deck_mode == "stitch":
		if index == _stitch_host:
			_cancel_stitch()
			return
		if _stitch_host < 0:
			# Only a card that can be kept, and only a card that can be sewn in.
			if Content.stitch_refusal(Content.card(_season.deck[index])).is_empty():
				_stitch_host = index
		elif Content.stitch_refusal(Content.card(_season.deck[_stitch_host]), Content.card(_season.deck[index])).is_empty():
			_stitch_donor = -1 if index == _stitch_donor else index
	elif _deck_mode == "punch" and Content.punch_preview(_season.deck[index]).is_empty():
		return
	else:
		_inspected = -1 if index == _inspected else index
	_refresh()


## Starts a stitch that keeps the card being looked at.
func _start_stitch() -> void:
	if _inspected < 0 or not _season.can_stitch or not Content.stitch_refusal(Content.card(_season.deck[_inspected])).is_empty():
		return
	_deck_mode = "stitch"
	_stitch_host = _inspected
	_stitch_donor = -1
	_refresh()


func _cancel_stitch() -> void:
	_deck_mode = "look"
	_inspected = _stitch_host
	_stitch_host = -1
	_stitch_donor = -1
	_refresh()


## Pays for the stitch the player has lined up.
func _confirm_stitch() -> void:
	var kept := _stitch_host - (1 if _stitch_donor >= 0 and _stitch_donor < _stitch_host else 0)
	if _stitch_host >= 0 and _stitch_donor >= 0 and _season.stitch(_stitch_host, _stitch_donor):
		SoundBoard.cue("buy")
		_inspected = kept
	_deck_mode = "look"
	_stitch_host = -1
	_stitch_donor = -1
	_refresh()


## Pays to take the card being looked at out of the deck for good.
func _cut_inspected() -> void:
	if _inspected >= 0 and _inspected < _season.deck.size() and _season.cut_card(_season.deck[_inspected]):
		SoundBoard.cue("card_back")
		_inspected = -1
	_refresh()


# --- Backstage ---------------------------------------------------------------------

## Whatever has come up backstage: what it is, and the choices; or, once
## one is made, what came of it.
func _add_backstage() -> void:
	if not _backstage_result.is_empty():
		_note("BACKSTAGE  ·  %s" % _backstage_result["name"], BroadcastTheme.MUTED)
		_heading(str(_backstage_result["label"]), 26, BroadcastTheme.GOLD)
		_note(str(_backstage_result["after"]), BroadcastTheme.TEXT)
		return
	var story := _season.backstage_story()
	_note("BACKSTAGE  ·  BEFORE EPISODE %d  ·  BUDGET $%d" % [_season.episode_index + 1, _season.budget], BroadcastTheme.MUTED)
	_heading(str(story["name"]), 26, BroadcastTheme.GOLD)
	_note(str(story["text"]), BroadcastTheme.TEXT)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_box.add_child(row)
	var options := _season.backstage_options()
	for index in range(options.size()):
		var option := options[index]
		var tile := _tile(row, "%s\n%s" % [option["label"], option["text"]], Vector2(0, 110))
		tile.add_theme_font_size_override("font_size", 14)
		tile.disabled = not option["enabled"]
		if tile.disabled:
			tile.tooltip_text = "Not enough budget."
		tile.pressed.connect(_on_backstage.bind(index))


## The player has picked a backstage option: the page says what came of it.
func _on_backstage(option: int) -> void:
	var label := str(_season.backstage_options()[option]["label"])
	var story := _season.backstage_story()
	var after := _season.resolve_backstage(option)
	if after.is_empty():
		return
	_backstage_result = {"name": story["name"], "label": label, "after": after}
	_compose(true)


# --- The casting call --------------------------------------------------------------

## Who comes back, and who joins: the green room and the stage door.
func _add_casting() -> void:
	_heading("CASTING CALL  ·  EPISODE %d" % (_season.episode_index + 1), 26, BroadcastTheme.CYAN)
	if producer_notes.has("casting"):
		_box.add_child(ShowFlow.CoachOverlay.note(str(producer_notes["casting"])))
	var returning := _season.group.filter(func(contestant: Contestant) -> bool: return contestant.is_alive())
	var candidates := _season.casting_call()
	var open := mini(_season.open_slots(), candidates.size())
	_picks = _picks.filter(func(contestant: Contestant) -> bool: return candidates.has(contestant))
	# Two places, kept apart: the green room, where the people coming back
	# are waiting (and where whoever you pick joins them), and the stage
	# door, where the newcomers are queueing.
	var lounge := PanelContainer.new()
	var lounge_style := BroadcastTheme.panel_style(10)
	lounge_style.bg_color = Color("16281d")
	lounge_style.border_color = Color("3f8a4f")
	lounge_style.shadow_size = 0
	lounge.add_theme_stylebox_override("panel", lounge_style)
	_box.add_child(lounge)
	var inside := VBoxContainer.new()
	inside.add_theme_constant_override("separation", 4)
	lounge.add_child(inside)
	var lounge_title := Label.new()
	lounge_title.text = "IN THE GREEN ROOM  ·  YOUR GROUP FOR EPISODE %d" % (_season.episode_index + 1)
	lounge_title.tooltip_text = "Survivors come back with less health than a newcomer, and every episode survived brings them closer to being a star (and to a grudge)."
	lounge_title.mouse_filter = Control.MOUSE_FILTER_STOP
	BroadcastTheme.headline(lounge_title, 18, Color("8fe0a0"), Color(0, 0, 0, 0.6))
	inside.add_child(lounge_title)
	var scene := GreenRoom.new()
	scene.seats = _season.group_size
	inside.add_child(scene)
	var chairs := HBoxContainer.new()
	chairs.add_theme_constant_override("separation", 0)
	inside.add_child(chairs)
	var door := Label.new()
	BroadcastTheme.headline(door, 20, BroadcastTheme.GOLD, Color(0, 0, 0, 0.6))
	_box.add_child(door)
	var pool := HFlowContainer.new()
	pool.add_theme_constant_override("h_separation", 8)
	pool.add_theme_constant_override("v_separation", 8)
	_box.add_child(pool)
	# A tile names a newcomer's perk; what it does is read here, for whoever
	# the pointer is on.
	var detail := Label.new()
	var idle := "Point at anyone to read what their perk does."
	detail.text = idle
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.custom_minimum_size.y = 36
	detail.add_theme_font_size_override("font_size", 13)
	detail.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	_box.add_child(detail)
	# Who is in each chair: the survivors, then whoever has been picked, then
	# nobody yet.
	var seat := func(title: String, about: String, ink: Color) -> VBoxContainer:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation", 1)
		chairs.add_child(column)
		for line: Array in [[title, 14, ink, true], [about, 12, BroadcastTheme.TEXT.darkened(0.15), false]]:
			if str(line[0]).is_empty():
				continue
			var label := Label.new()
			label.text = str(line[0])
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if line[3]:
				label.add_theme_font_override("font", BroadcastTheme.HEADLINE_FONT)
			label.add_theme_font_size_override("font_size", int(line[1]))
			label.add_theme_color_override("font_color", line[2])
			column.add_child(label)
		return column
	var update := func() -> void:
		door.text = "AT THE STAGE DOOR  ·  PICK %d NEWCOMER%s  ·  %d CHOSEN" % [open, "" if open == 1 else "S", _picks.size()] if open > 0 else "AT THE STAGE DOOR  ·  NO EMPTY CHAIRS: WRITE SOMEONE OUT TO MAKE ROOM"
		_update_start()
		for child in chairs.get_children():
			chairs.remove_child(child)
			child.queue_free()
		var sitting: Array[Dictionary] = []
		for contestant: Contestant in returning:
			sitting.append({"contestant": contestant, "new": false})
			var facts := PackedStringArray(["HP %d / %d" % [contestant.hp, contestant.max_hp], contestant.perk_name() if contestant.perk != "plain" else "no perk", "legend +%d%%" % roundi(Content.LEGEND_BONUS * contestant.legend * 100.0) if contestant.legend > 0 else "episodes survived: %d" % contestant.fame])
			if contestant.defiance > 0:
				facts.append("defiance %d" % contestant.defiance)
			if not contestant.gear.is_empty():
				facts.append("carries %s" % Content.GEAR[contestant.gear]["name"])
			var column: VBoxContainer = seat.call("%s%s" % ["★ " if contestant.is_star() else "", contestant.display_name.to_upper()], "  ·  ".join(facts), BroadcastTheme.GOLD if contestant.is_star() else BroadcastTheme.TEXT)
			# Pointing at someone in the green room says who they are, in the
			# same line under the stage door as a newcomer.
			var told := "  ".join(PackedStringArray([contestant.display_name, "%s: %s" % [contestant.perk_name(), Content.PERKS[contestant.perk]["text"]] if contestant.perk != "plain" else "No perk.", contestant.gear_text(), "Survived %d episode%s." % [contestant.fame, "" if contestant.fame == 1 else "s"] if contestant.fame > 0 else "", "A legend: +%d%% more." % roundi(Content.LEGEND_BONUS * contestant.legend * 100.0) if contestant.legend > 0 else ""])).strip_edges()
			column.mouse_filter = Control.MOUSE_FILTER_STOP
			column.mouse_entered.connect(func() -> void:
				detail.text = told
				detail.add_theme_color_override("font_color", BroadcastTheme.TEXT))
			column.mouse_exited.connect(func() -> void:
				detail.text = idle
				detail.add_theme_color_override("font_color", BroadcastTheme.MUTED))
			var row := HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 6)
			column.add_child(row)
			if contestant.defiance > 0:
				var price := _season.bribe_price(contestant)
				var bribe := _chip(row, "BRIBE  %s" % ("FREE" if price == 0 else "$%d" % price))
				bribe.tooltip_text = "Takes %d off their defiance. Each bribe costs them $%d more than their last, all season." % [_season.bribe_power, roundi(Content.BRIBE_STEP * (1.0 - _season.bribe_discount))]
				bribe.disabled = _season.budget < price
				bribe.pressed.connect(func() -> void:
					if _season.bribe(contestant):
						_compose(true))
			var out := _chip(row, "WRITE OUT")
			out.tooltip_text = "They go home alive, and a newcomer takes their place.%s" % (" The agency pays $%d for the contract." % _season.write_out_pay if _season.write_out_pay > 0 else "")
			out.pressed.connect(func() -> void:
				if _season.write_out(contestant):
					_compose(true))
		for pick: Contestant in _picks:
			sitting.append({"contestant": pick, "new": true})
			seat.call(pick.display_name.to_upper(), "NEW  ·  HP %d  ·  %s" % [pick.max_hp, pick.perk_name() if pick.perk != "plain" else "no perk"], BroadcastTheme.GOLD)
		for empty in range(_season.group_size - sitting.size()):
			# The sofa in the picture says it; the column keeps the seats lined up.
			seat.call("", "", BroadcastTheme.MUTED)
		scene.people = sitting
		scene.queue_redraw()
	for candidate: Contestant in candidates:
		var perk := "%s: %s" % [candidate.perk_name(), Content.PERKS[candidate.perk]["text"]] if candidate.perk != "plain" else "No perk."
		var tile := _tile(pool, "", CANDIDATE_SIZE)
		tile.size_flags_horizontal = Control.SIZE_FILL
		var described := ("%s\n%s" % [perk, "Already known to the audience." if candidate.fame > 0 else ""]).strip_edges()
		# The tile's own text is left empty: a picture across the top, and the
		# words under it.
		var column := VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		column.add_theme_constant_override("separation", 2)
		tile.add_child(column)
		var picture := FigurePicture.new()
		picture.contestant = candidate
		# Only what changes how they play: whether they got out of the show
		# before, and whether the audience already knows them. (Which open call
		# they came from only shaped their perk and their clothes.)
		var notes: Array = []
		if candidate.seasons > 0:
			notes.append(["GOT OUT OF %d SEASON%s" % [candidate.seasons, "" if candidate.seasons == 1 else "S"], BroadcastTheme.SAFE])
		if candidate.fame > 0:
			notes.append(["KNOWN TO THE AUDIENCE", BroadcastTheme.GOLD])
		picture.notes = notes
		column.add_child(picture)
		var words := Label.new()
		# The perk comes before the quirk, which can wrap.
		words.text = "%s\n%s   ·   HP %d\n%s" % [candidate.display_name.to_upper(), candidate.perk_name().to_upper() if candidate.perk != "plain" else "NO PERK", candidate.max_hp, candidate.quirk]
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.size_flags_vertical = Control.SIZE_EXPAND_FILL
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.clip_text = true
		words.add_theme_font_override("font", BroadcastTheme.HEADLINE_FONT)
		words.add_theme_font_size_override("font_size", 13)
		words.add_theme_constant_override("line_spacing", -3)
		column.add_child(words)
		# The tile turns bright when it is picked or pointed at; the words go dark.
		var recolour := func() -> void:
			words.add_theme_color_override("font_color", BroadcastTheme.STUDIO if tile.button_pressed or tile.is_hovered() else BroadcastTheme.TEXT)
		tile.mouse_entered.connect(recolour)
		tile.mouse_exited.connect(recolour)
		var about := "%s  ·  %s" % [candidate.display_name, described.replace("\n", "  ")]
		tile.mouse_entered.connect(func() -> void:
			detail.text = about
			detail.add_theme_color_override("font_color", BroadcastTheme.TEXT))
		tile.mouse_exited.connect(func() -> void:
			detail.text = idle
			detail.add_theme_color_override("font_color", BroadcastTheme.MUTED))
		tile.toggled.connect(func(_pressed: bool) -> void: recolour.call_deferred())
		recolour.call_deferred()
		tile.toggle_mode = true
		tile.button_pressed = _picks.has(candidate)
		tile.disabled = open == 0
		tile.toggled.connect(func(pressed: bool) -> void:
			if pressed and _picks.size() >= open:
				tile.set_pressed_no_signal(false)
				return
			if pressed:
				_picks.append(candidate)
			else:
				_picks.erase(candidate)
			update.call())
	if _season.can_recast:
		var again := Button.new()
		again.text = "SECOND AUDITIONS: SEND THESE BACK AND SEE A FRESH SET" if _season.recast_available() else "SECOND AUDITIONS: USED FOR THIS CALL"
		again.disabled = not _season.recast_available()
		again.add_theme_font_size_override("font_size", 13)
		again.focus_mode = Control.FOCUS_NONE
		again.pressed.connect(func() -> void:
			if _season.recast():
				_picks.clear()
				_compose(true))
		again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_box.add_child(again)
	update.call()


## The foot of the page: the storyboard. Three ideas for tonight's
## episode are pinned to a board, each a sheet of paper with the night's
## themes written on it and a sticky
## note saying how many viewers are already watching. One is picked. On the
## finale there is one sheet and no choice: the finale's rule, in full.
## Before that, the finale to come is named, so it can be planned for.
func _add_routes() -> void:
	var finale := _season.finale_data()
	var last := _season.is_finale()
	_heading("THE SEASON FINALE" if last else "THE STORYBOARD  ·  EPISODE %d" % (_season.episode_index + 1), 30, BroadcastTheme.DANGER.lightened(0.2) if last else BroadcastTheme.CYAN)
	if producer_notes.has("routes"):
		_box.add_child(ShowFlow.CoachOverlay.note(str(producer_notes["routes"])))
	if not last:
		_note("Three ideas for tonight are pinned up. Pick the one we shoot. A harder night starts with viewers already watching, and they count like any others. One is a shop night: the studio shop opens after it.", BroadcastTheme.MUTED)
	var board := PanelContainer.new()
	var cork := StyleBoxFlat.new()
	cork.bg_color = Color("4a3728")
	cork.border_color = Color("2a1d14")
	cork.set_border_width_all(4)
	cork.set_corner_radius_all(4)
	cork.set_content_margin_all(14)
	board.add_theme_stylebox_override("panel", cork)
	_box.add_child(board)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	board.add_child(row)
	var routes := _season.routes()
	var group := ButtonGroup.new()
	for index in range(routes.size()):
		var night: Dictionary = routes[index]
		var rules: Array[Dictionary] = []
		if last:
			rules.append(finale)
		else:
			for theme_id: String in night["themes"]:
				rules.append(Content.THEMES[theme_id])
		var danger := 2 if last else int(night["danger"])
		var ink: Color = DeskPanel.RED_INK if danger == 2 else (Color("a85a00") if danger == 1 else DeskPanel.INK)
		var sheet := Button.new()
		sheet.custom_minimum_size = Vector2(0, 210)
		sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sheet.focus_mode = Control.FOCUS_NONE
		sheet.toggle_mode = true
		sheet.button_group = group
		for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			var paper := StyleBoxFlat.new()
			paper.bg_color = Color("fffaf0") if state.begins_with("hover") else Color("f6f1e3")
			paper.set_corner_radius_all(2)
			paper.set_border_width_all(4 if state.contains("pressed") else 1)
			paper.border_color = BroadcastTheme.GOLD if state.contains("pressed") else Color(0, 0, 0, 0.3)
			paper.shadow_color = Color(0, 0, 0, 0.45)
			paper.shadow_size = 6
			paper.shadow_offset = Vector2(2, 4)
			sheet.add_theme_stylebox_override(state, paper)
		row.add_child(sheet)
		var column := VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
		column.add_theme_constant_override("separation", 3)
		sheet.add_child(column)
		var write := func(text: String, font: Font, font_size: int, colour: Color) -> Label:
			var label := Label.new()
			label.text = text
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.add_theme_font_override("font", font)
			label.add_theme_font_size_override("font_size", font_size)
			label.add_theme_constant_override("line_spacing", -3)
			label.add_theme_color_override("font_color", colour)
			column.add_child(label)
			return label
		write.call("EPISODE %d OF %d" % [_season.episode_index + 1, _season.episode_count()] if last else "IDEA %d  ·  %s" % [index + 1, night["name"]], DeskPanel.MARKER_FONT, 12, DeskPanel.INK.lerp(DeskPanel.SPENT, 0.4))
		write.call("  +  ".join(rules.map(func(rule: Dictionary) -> String: return str(rule["name"]))) if not rules.is_empty() else "THE SHOW AS USUAL", DeskPanel.MARKER_FONT, 22 if rules.size() < 2 else 18, ink)
		if rules.is_empty():
			write.call("No theme. Nothing extra to worry about, and nobody watching early.", DeskPanel.HAND_FONT, 15, DeskPanel.INK)
		for rule in rules:
			write.call(str(rule["text"]), DeskPanel.HAND_FONT, 15, DeskPanel.INK)
		if int(night["head_start"]) > 0:
			var sticky := PanelContainer.new()
			sticky.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sticky.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			var note_paper := StyleBoxFlat.new()
			note_paper.bg_color = Color("fff07a")
			note_paper.set_content_margin_all(4)
			note_paper.content_margin_left = 10
			note_paper.content_margin_right = 10
			note_paper.shadow_color = Color(0, 0, 0, 0.25)
			note_paper.shadow_size = 2
			sticky.add_theme_stylebox_override("panel", note_paper)
			var early := Label.new()
			early.text = "+%s viewers already watching" % LiveBadge.format_count(int(night["head_start"]))
			early.mouse_filter = Control.MOUSE_FILTER_IGNORE
			early.add_theme_font_override("font", DeskPanel.MARKER_FONT)
			early.add_theme_font_size_override("font_size", 13)
			early.add_theme_color_override("font_color", DeskPanel.RED_INK)
			sticky.add_child(early)
			column.add_child(sticky)
		if night.get("shop", false):
			var tag := PanelContainer.new()
			tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			var tag_paper := StyleBoxFlat.new()
			tag_paper.bg_color = Color("9fe3c0")
			tag_paper.set_content_margin_all(4)
			tag_paper.content_margin_left = 10
			tag_paper.content_margin_right = 10
			tag_paper.shadow_color = Color(0, 0, 0, 0.25)
			tag_paper.shadow_size = 2
			tag.add_theme_stylebox_override("panel", tag_paper)
			var open := Label.new()
			open.text = "SHOP NIGHT: the shop opens after it"
			open.mouse_filter = Control.MOUSE_FILTER_IGNORE
			open.add_theme_font_override("font", DeskPanel.MARKER_FONT)
			open.add_theme_font_size_override("font_size", 13)
			open.add_theme_color_override("font_color", DeskPanel.INK)
			tag.add_child(open)
			column.add_child(tag)
		var gap := Control.new()
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
		column.add_child(gap)
		# Which rooms the night goes through isn't on the board: the group
		# finds out as it walks in.
		# Tape across the top corners, and a stamp on the one being shot.
		sheet.draw.connect(func() -> void:
			for side: float in [0.0, 1.0]:
				sheet.draw_set_transform(Vector2(18.0 + side * (sheet.size.x - 36.0), 2.0), -0.5 + side, Vector2.ONE)
				sheet.draw_rect(Rect2(-22.0, -7.0, 44.0, 14.0), Color(0.93, 0.89, 0.7, 0.8))
			sheet.draw_set_transform(Vector2.ZERO)
			if sheet.button_pressed and not last:
				# A red tick in a ring, in the corner: this is the one.
				var corner := Vector2(sheet.size.x - 30.0, 34.0)
				sheet.draw_arc(corner, 15.0, 0.0, TAU, 28, DeskPanel.RED_INK, 2.5, true)
				sheet.draw_polyline(PackedVector2Array([corner + Vector2(-8.0, 0.0), corner + Vector2(-2.0, 7.0), corner + Vector2(10.0, -9.0)]), DeskPanel.RED_INK, 3.5, true))
		sheet.button_pressed = index == _season.route
		sheet.toggled.connect(func(_pressed: bool) -> void: sheet.queue_redraw())
		sheet.pressed.connect(func() -> void:
			SoundBoard.cue("card_pick")
			_pick_route(index))
	if not last:
		_note("The season finale will be %s.  %s" % [finale["name"], finale["text"]], BroadcastTheme.MAGENTA.lightened(0.3))


## Picks tonight's episode from the season's routes.
func _pick_route(index: int) -> void:
	_season.choose_route(index)


## The green room, with whoever is in the group standing about in it: one
## place for each chair the desk has. The survivors, then anyone just
## picked (marked NEW), then empty chairs.
class GreenRoom:
	extends Control

	## How many chairs there are, and who is in them so far:
	## [{contestant, new}].
	var seats := 3
	var people: Array[Dictionary] = []

	## How big the figures are drawn, and the band's height: tall enough
	## that nobody's head reaches its top edge.
	const FIGURE_SCALE := 0.68
	const HEIGHT := 112.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(0.0, HEIGHT)
		clip_contents = true

	func _draw() -> void:
		var wall: Color = StageView.PALETTES["green"][0]
		var floor_y := size.y - 16.0
		draw_rect(Rect2(Vector2.ZERO, size), wall)
		# A dado rail and somewhere to sit.
		draw_rect(Rect2(0.0, floor_y - 40.0, size.x, 3.0), wall.lightened(0.12))
		var sofa := Color("8c3344")
		var step := size.x / maxf(1.0, seats)
		for index in range(seats):
			var x := (index + 0.5) * step
			draw_rect(Rect2(x - 46.0, floor_y - 40.0, 92.0, 26.0), sofa.darkened(0.25))
			draw_rect(Rect2(x - 52.0, floor_y - 20.0, 104.0, 20.0), sofa)
			draw_rect(Rect2(x - 56.0, floor_y - 27.0, 10.0, 27.0), sofa.darkened(0.12))
			draw_rect(Rect2(x + 46.0, floor_y - 27.0, 10.0, 27.0), sofa.darkened(0.12))
		draw_rect(Rect2(0.0, floor_y, size.x, size.y - floor_y), StageView.PALETTES["green"][1])
		for index in range(seats):
			var x := (index + 0.5) * step
			if index >= people.size():
				continue
			var contestant: Contestant = people[index]["contestant"]
			draw_set_transform(Vector2(x, floor_y + 4.0), 0.0, Vector2(FIGURE_SCALE, FIGURE_SCALE))
			StageView.WardrobeArt.paint_figure(self, StageView.look_of(contestant), "calm", str(index + 1), BroadcastTheme.HEADLINE_FONT)
			draw_set_transform(Vector2.ZERO)
			# Beside the head, not over it.
			if people[index]["new"]:
				var tag := Rect2(x + 26.0, floor_y - 70.0, 34.0, 16.0)
				draw_rect(tag, BroadcastTheme.GOLD)
				draw_string(BroadcastTheme.HEADLINE_FONT, tag.position + Vector2(0.0, 12.5), "NEW", HORIZONTAL_ALIGNMENT_CENTER, tag.size.x, 11, BroadcastTheme.STUDIO)
			elif contestant.is_star():
				draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(x + 26.0, floor_y - 56.0), "★", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 18, BroadcastTheme.GOLD)


## A candidate as they will look on the stage, at the top of their tile,
## with a few words beside them: what type of contestant they are, and
## whether they have been on the show before.
class FigurePicture:
	extends Control

	var contestant: Contestant
	## Lines beside the figure: [text, colour].
	var notes: Array = []

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(0.0, CANDIDATE_BAND)

	func _draw() -> void:
		if contestant == null:
			return
		var middle := size.x * 0.5 if notes.is_empty() else 34.0
		draw_set_transform(Vector2(middle, CANDIDATE_BAND - 2.0), 0.0, Vector2(CANDIDATE_FIGURE, CANDIDATE_FIGURE))
		StageView.WardrobeArt.paint_figure(self, StageView.look_of(contestant), "calm", "", BroadcastTheme.HEADLINE_FONT)
		draw_set_transform(Vector2.ZERO)
		for index in range(notes.size()):
			var line: Array = notes[index]
			draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(66.0, 22.0 + index * 15.0), str(line[0]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 68.0, 11, line[1])


# --- Pieces ----------------------------------------------------------------------

## Empties the page. `keep_scroll` leaves it scrolled where it was, for a
## page about to be built again much as it was.
func _clear(keep_scroll := false) -> void:
	_deck = null
	_shop = null
	_parked.clear()
	for child in _box.get_children():
		_box.remove_child(child)
		child.queue_free()
	for child in _footer.get_children():
		_footer.remove_child(child)
		child.queue_free()
	_footer.visible = true
	if not keep_scroll:
		_scroll.scroll_vertical = 0


func _heading(text: String, font_size: int, color: Color) -> void:
	var heading := Label.new()
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.text = text
	BroadcastTheme.headline(heading, font_size, color)
	_box.add_child(heading)


## The id of the sponsor called `sponsor_name`, or "".
static func _sponsor_named(sponsor_name: String) -> String:
	for id: String in Content.SPONSORS:
		if str(Content.SPONSORS[id]["name"]) == sponsor_name:
			return id
	return ""


## One row of the ratings: who or what, how, and what it came to. A row
## about a sponsor (`sponsor_id`) opens with its logo.
func _row(first: String, second: String, third: String, color: Color, sponsor_id := "") -> void:
	var cells: Array[String] = [first, second, third]
	for index in range(cells.size()):
		var cell := Label.new()
		# A sponsor's row opens with its logo.
		if index == 0 and Content.SPONSORS.has(sponsor_id):
			var named := HBoxContainer.new()
			named.add_theme_constant_override("separation", 6)
			var logo := Control.new()
			logo.custom_minimum_size = Vector2(30, 18)
			logo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			logo.draw.connect(func() -> void: SponsorArt.paint(logo, sponsor_id, Rect2(Vector2.ZERO, logo.size)))
			named.add_child(logo)
			cell.text = first
			cell.add_theme_font_size_override("font_size", 15)
			cell.add_theme_color_override("font_color", color)
			named.add_child(cell)
			_ledger.add_child(named)
			continue
		cell.text = cells[index]
		cell.add_theme_font_size_override("font_size", 15)
		cell.add_theme_color_override("font_color", color if index != 1 else color.darkened(0.25))
		if index == 1:
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cell.clip_text = true
		if index == 2:
			cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_ledger.add_child(cell)


func _note(text: String, color: Color, into: Control = null) -> void:
	var note := Label.new()
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.text = text
	note.add_theme_color_override("font_color", color)
	(into if into != null else _box).add_child(note)


## A big wrapped button, for a card, a sponsor or a candidate.
func _tile(parent: Control, text: String, extent: Vector2) -> Button:
	var button := Button.new()
	button.custom_minimum_size = extent
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", 13)
	button.focus_mode = Control.FOCUS_NONE
	button.text = text
	parent.add_child(button)
	return button


## A small button at the end of a row.
func _chip(parent: Control, text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", 13)
	button.focus_mode = Control.FOCUS_NONE
	parent.add_child(button)
	return button


func _button(text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 54)
	button.add_theme_font_size_override("font_size", 24)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	_footer.add_child(button)


static func _ordinal(place: int) -> String:
	match place:
		1:
			return "1st"
		2:
			return "2nd"
		3:
			return "3rd"
	return "%dth" % place
