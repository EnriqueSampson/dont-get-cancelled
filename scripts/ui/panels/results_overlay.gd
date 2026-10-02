class_name ResultsOverlay
extends ColorRect

## What comes up between episodes, a page at a time: the ratings and the
## shop, whatever has come up backstage, then the casting call for the next
## episode. A season opens on the casting call alone and ends on the ratings
## alone.

## The player has cast the next episode: `picks` are the newcomers chosen.
signal next_episode(picks: Array[Contestant])
## The season is over and the player is ready to go back to the Network.
signal season_over

## What the producer has to say on these pages after a new showrunner's
## first episode, by page ("results", "cancelled", "casting"). ShowFlow
## sets it and clears it; {} for anyone else.
var producer_notes := {}

## How wide the page is, and a candidate's tile on the casting call: five
## to a row, so the biggest call (nine) is two rows.
const PAGE_WIDTH := 1080
const CANDIDATE_SIZE := Vector2(192, 240)
## How big a candidate's figure is drawn on their tile, and the height of
## the band across the top of the tile it stands in.
const CANDIDATE_FIGURE := 0.66
const CANDIDATE_BAND := 78.0


var _box: VBoxContainer
## The page scrolls if it ever gets taller than the window.
var _scroll: ScrollContainer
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
## The prop on offer has been bought, and the prop the player is choosing
## someone for ("" when they aren't).
var _gear_bought := false
var _gear_pick := ""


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
	panel.add_child(_scroll)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 8)
	_scroll.add_child(_box)


## Keeps the page as tall as what's on it, up to the height of the window.
func _process(_delta: float) -> void:
	if visible:
		_scroll.custom_minimum_size.y = minf(_box.get_combined_minimum_size().y, get_viewport_rect().size.y - 70.0)


## Shows the episode `results` (from Season.end_episode) and, depending on
## where that left the season, the shop or the final summary. `report` is
## what the Network made of a season that has just ended, and `note` is
## anything the contestants have written on the shop's receipt.
func show_results(season: Season, results: Dictionary, report: Dictionary = {}, note := "") -> void:
	_season = season
	_stitch_host = -1
	_stitch_donor = -1
	_clear()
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
		if gasp > 0.0:
			how += " x %s gasp" % VitalsPanel.number(1.0 + gasp)
		if float(row.get("brink", 1.0)) > 1.0:
			how += " x %s money shot" % VitalsPanel.number(float(row["brink"]))
		_row(contestant.display_name, how, LiveBadge.format_count(int(row["viewers"])), BroadcastTheme.DANGER if not contestant.is_alive() else (BroadcastTheme.GOLD if float(row["multiplier"]) >= 3.0 else BroadcastTheme.TEXT))
	if int(results["bonus"]) > 0:
		_row("Packed House Seating Co.", "nobody died", "+%s" % LiveBadge.format_count(int(results["bonus"])), BroadcastTheme.SAFE)
	if int(results.get("head_start", 0)) > 0:
		_row("Already watching", "before it opened", "+%s" % LiveBadge.format_count(int(results["head_start"])), BroadcastTheme.SAFE)
	if int(results.get("unrest_bonus", 0)) > 0:
		_row("Riot Gear Rentals", "%d unrest" % season.episode.unrest(), "+%s" % LiveBadge.format_count(int(results["unrest_bonus"])), BroadcastTheme.SAFE)
	if int(results.get("fan_club", 0)) > 0:
		_row("Official Fan Club Ltd", "the stars still standing", "+%s" % LiveBadge.format_count(int(results["fan_club"])), BroadcastTheme.SAFE)
	if int(results.get("mutiny", 0)) > 0:
		_row("Pay-Per-View Uprisings", "the mutiny", "+%s" % LiveBadge.format_count(int(results["mutiny"])), BroadcastTheme.SAFE)
	if int(results["encounters"]) > 0:
		_row("In the corridors", "", "+%s" % LiveBadge.format_count(int(results["encounters"])), BroadcastTheme.SAFE)
	if float(results.get("favourite_factor", 1.0)) < 1.0:
		_row("The audience's favourite died", "", "x %s" % VitalsPanel.number(float(results["favourite_factor"])), BroadcastTheme.DANGER)
	if float(results.get("dead_air_factor", 1.0)) < 1.0:
		_row("Dead air", "you pulled the plug", "x %s" % VitalsPanel.number(float(results["dead_air_factor"])), BroadcastTheme.DANGER)
	if float(results["order_factor"]) < 1.0:
		_row("Executive order broken", "", "x %s" % VitalsPanel.number(float(results["order_factor"])), BroadcastTheme.DANGER)
	if not season.episode.demand.is_empty():
		var met: bool = results.get("demand_met", false)
		_row("%s wanted" % season.episode.demand_sponsor, str(Content.DEMANDS[season.episode.demand]["text"]), "+$%d" % season.episode.demand_pays() if met else "not this time", BroadcastTheme.SAFE if met else BroadcastTheme.MUTED)
	var target := int(results["target"])
	var tier: Dictionary = results.get("tier", {})
	_heading("%s VIEWERS  ·  TARGET %s%s" % [LiveBadge.format_count(int(results["total"])), LiveBadge.format_count(target), "  ·  %s!" % tier["name"] if not tier.is_empty() else ""], 26, BroadcastTheme.SAFE if results["passed"] else BroadcastTheme.DANGER)
	if not tier.is_empty() and season.state == Season.State.PLAYING:
		_note("%s: %s the target. The network sends its thanks: %s." % [tier["name"], "double" if float(tier["at"]) >= 2.0 else "half as much again as", tier["text"]], BroadcastTheme.GOLD)
	if results.get("stay", false):
		_note("Short of the target, and still on air: the network has granted a stay of execution. %s." % ("That was the last one this season" if season.stays_left == 0 else "%d left this season" % season.stays_left), BroadcastTheme.GOLD)
	if results.get("broken", false):
		_note("Someone died on your watch. The Last Broadcast is over.", BroadcastTheme.DANGER)
	if results["outranked"]:
		_note("You hit the target, and every other desk still beat you. Last place clears their desk.", BroadcastTheme.DANGER)
	elif int(results["cancelled_desk"]) != 0:
		_note("Desk %02d came last and has been cancelled. You are %s of %d." % [int(results["cancelled_desk"]), _ordinal(int(results["rank"])), season.desks_running()], BroadcastTheme.MUTED)
	if season.state == Season.State.PLAYING:
		_note("+$%d budget  ·  survivors heal %d%%  ·  stars grow defiant" % [int(results["budget_earned"]), roundi(season.heal_between_episodes() * 100.0)], BroadcastTheme.MUTED)
		_add_shop(note)
	else:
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


## Opens on the casting call alone, for a season's first episode.
func show_casting(season: Season) -> void:
	_season = season
	# A new season is nobody's first day.
	if not season.first_day:
		producer_notes = {}
	_show_casting()
	visible = true


## Opens wherever a season picked up between episodes had got to: the shop
## if it hadn't been left yet, then whatever has come up backstage, then
## the casting call. `note` is anything written on the shop's receipt.
func show_between(season: Season, note := "") -> void:
	_season = season
	_stitch_host = -1
	_stitch_donor = -1
	if season.shop_pending:
		_clear()
		_heading("BACK IN THE SHOP", 40, BroadcastTheme.CYAN)
		_note("Episode %d is in the can. Episode %d is next: %s viewers to beat." % [season.episode_index, season.episode_index + 1, LiveBadge.format_count(season.target())], BroadcastTheme.MUTED)
		_add_shop(note)
	elif not season.backstage_event.is_empty():
		_show_backstage()
	else:
		_show_casting()
	visible = true


## The shop and the way on from it, at the foot of whatever page is open.
func _add_shop(note: String) -> void:
	_shop = VBoxContainer.new()
	_shop.add_theme_constant_override("separation", 6)
	_box.add_child(_shop)
	_roll_offers()
	_build_shop()
	if not note.is_empty():
		_note(note, BroadcastTheme.MAGENTA.lightened(0.3))
	if _season.backstage_event.is_empty():
		_button("TO THE CASTING CALL ▶", _show_casting)
	else:
		_button("BACKSTAGE ▶", _show_backstage)


# --- The shop ----------------------------------------------------------------------

func _roll_offers() -> void:
	_offers = _season.shop_offers()
	_bought.clear()
	_gear_bought = false
	_gear_pick = ""


func _build_shop() -> void:
	for child in _shop.get_children():
		_shop.remove_child(child)
		child.queue_free()
	var heading := Label.new()
	heading.text = "THE STUDIO SHOP  ·  BUDGET $%d" % _season.budget
	BroadcastTheme.headline(heading, 22, BroadcastTheme.GOLD, Color(0, 0, 0, 0.6))
	_shop.add_child(heading)
	# A flow, not a row: with a sponsor and a prop on offer there can be more
	# tiles than fit across the page.
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	_shop.add_child(row)
	var cards: Array = _offers["cards"]
	for index in range(cards.size()):
		var card_id := str(cards[index])
		var data: Dictionary = Content.card(card_id)
		var sold := _bought.has(index)
		var button := DeskPanel.card(data, {"zoom": 1.15, "tag": "BOUGHT" if sold else "$%d" % _season.card_price(card_id), "usable": not sold and _season.budget >= _season.card_price(card_id)})
		button.pressed.connect(func() -> void:
			if _season.buy_card(card_id):
				SoundBoard.cue("buy")
				_bought.append(index)
				_build_shop())
		row.add_child(button)
	var sponsor_id := str(_offers["sponsor"])
	if not sponsor_id.is_empty():
		var data: Dictionary = Content.SPONSORS[sponsor_id]
		var signed := _season.sponsors.has(sponsor_id)
		var full := _season.sponsors.size() >= _season.sponsor_slots
		var button := _tile(row, "SIGNED\n" + str(data["name"]) if signed else "SPONSOR: %s  $%d\n%s" % [str(data["name"]).to_upper(), _season.sponsor_price(sponsor_id), data["text"]], Vector2(190, 92))
		button.disabled = signed or full or _season.budget < _season.sponsor_price(sponsor_id)
		if full and not signed:
			# Say why on the tile itself: nobody hovers a button that's greyed out.
			button.text = "SPONSOR: %s\nNO FREE AD SLOT: YOU HAVE %d OF %d.\n%s" % [str(data["name"]).to_upper(), _season.sponsors.size(), _season.sponsor_slots, "The Network's sales branch adds slots." if _season.sponsor_slots < Content.MAX_SPONSOR_SLOTS and not _season.everything else "That is every slot there is."]
			button.tooltip_text = "A season holds %d sponsor%s. %s" % [_season.sponsor_slots, "" if _season.sponsor_slots == 1 else "s", "Buy Regional Sales, National Sales and A Fourth Ad Slot on the Network's tree for more." if not _season.everything else ""]
		button.pressed.connect(func() -> void:
			if _season.buy_sponsor(sponsor_id):
				SoundBoard.cue("buy")
				_build_shop())
	var gear_id := str(_offers.get("gear", ""))
	if not gear_id.is_empty():
		var data: Dictionary = Content.GEAR[gear_id]
		var takers := _season.group.filter(func(contestant: Contestant) -> bool: return _season.gear_refusal(gear_id, contestant).is_empty())
		var button := _tile(row, "PROP: %s  $%d\n%s" % [str(data["name"]).to_upper(), _season.gear_price(gear_id), data["text"]], Vector2(190, 92))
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
	var reroll := _tile(row, "NEW OFFERS\n%s" % ("FREE" if _season.reroll_price() == 0 else "$%d" % _season.reroll_price()), Vector2(96, 92))
	reroll.size_flags_horizontal = Control.SIZE_SHRINK_END
	reroll.disabled = _season.budget < _season.reroll_price()
	reroll.pressed.connect(func() -> void:
		if _season.reroll():
			SoundBoard.cue("deal")
			_roll_offers()
			_build_shop())
	if not _gear_pick.is_empty():
		_build_gear_picker()
	_build_deck()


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
	if _season.can_cut:
		services.append("Cut one for $%d." % _season.cut_price())
	if _season.can_stitch:
		services.append("Sew two together for $%d." % _season.stitch_price())
	var missing := PackedStringArray()
	if not _season.can_cut:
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
	for child in _box.get_children():
		if child is Control and (child as Control).visible:
			_parked.append(child)
			(child as Control).visible = false
	_deck = VBoxContainer.new()
	_deck.add_theme_constant_override("separation", 8)
	_box.add_child(_deck)
	_deck_mode = "look"
	_inspected = -1
	_stitch_host = -1
	_stitch_donor = -1
	_build_deck_wall()


## Shuts the deck wall and puts the shop back.
func _close_deck() -> void:
	if _deck == null:
		return
	_box.remove_child(_deck)
	_deck.queue_free()
	_deck = null
	for child in _parked:
		if is_instance_valid(child):
			child.visible = true
	_parked.clear()
	_deck_mode = "look"
	_stitch_host = -1
	_stitch_donor = -1
	_build_shop()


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
		var button := DeskPanel.card(data, options)
		button.toggle_mode = true
		button.button_pressed = index == _stitch_host or index == _stitch_donor or (_deck_mode == "look" and index == _inspected)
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
	elif _inspected >= 0:
		var data := Content.card(_season.deck[_inspected])
		close_up.call(data)
		var copies := _season.deck.count(_season.deck[_inspected])
		say.call("%s.  %s to play.%s%s" % [DeskPanel.mark(data)["kind"], "Free" if int(data["cost"]) == 0 else "%d airtime" % int(data["cost"]), "  You have %d of these." % copies if copies > 1 else "", "  Stitched." if data.has("stitched") else ""], BroadcastTheme.TEXT)
		var cut_why := "The Network's craft branch adds The Cutting Room." if not _season.can_cut else thin
		if cut_why.is_empty() and _season.budget < _season.cut_price():
			cut_why = "Not enough budget."
		act.call("CUT THIS CARD  $%d" % _season.cut_price(), cut_why, _cut_inspected)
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

## The page between the shop and the casting call, when something has come
## up backstage: what it is, and the choices.
func _show_backstage() -> void:
	_season.shop_pending = false
	_clear()
	var story := _season.backstage_story()
	_note("BACKSTAGE  ·  BEFORE EPISODE %d  ·  BUDGET $%d" % [_season.episode_index + 1, _season.budget], BroadcastTheme.MUTED)
	_heading(str(story["name"]), 36, BroadcastTheme.GOLD)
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


## The player has picked a backstage option: say what came of it.
func _on_backstage(option: int) -> void:
	var label := str(_season.backstage_options()[option]["label"])
	var story := _season.backstage_story()
	var after := _season.resolve_backstage(option)
	if after.is_empty():
		return
	_clear()
	_note("BACKSTAGE  ·  %s" % story["name"], BroadcastTheme.MUTED)
	_heading(label, 36, BroadcastTheme.GOLD)
	_note(after, BroadcastTheme.TEXT)
	_button("TO THE CASTING CALL ▶", _show_casting)


# --- The casting call --------------------------------------------------------------

## The second page: who comes back, and who joins.
func _show_casting() -> void:
	_season.shop_pending = false
	# A page for reading and choosing: the music steps back.
	SoundBoard.hush_music(true)
	_clear()
	_heading("CASTING CALL  ·  EPISODE %d" % (_season.episode_index + 1), 40, BroadcastTheme.CYAN)
	if producer_notes.has("casting"):
		_box.add_child(ShowFlow.CoachOverlay.note(str(producer_notes["casting"])))
	var returning := _season.group.filter(func(contestant: Contestant) -> bool: return contestant.is_alive())
	if not returning.is_empty():
		_note("RETURNING. They have less health than a newcomer, but every episode survived makes their hits count %d%% more." % roundi(Content.FAME_BONUS * 100.0), BroadcastTheme.MUTED)
	for contestant: Contestant in returning:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		_box.add_child(row)
		var about := Label.new()
		about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		about.text = "%s%s   HP %d / %d   %s   hits count x%s%s" % ["★ " if contestant.is_star() else "", contestant.display_name, contestant.hp, contestant.max_hp, contestant.perk_name() if contestant.perk != "plain" else "no perk", VitalsPanel.number(1.0 + Content.FAME_BONUS * contestant.fame), "   defiance %d" % contestant.defiance if contestant.defiance > 0 else ""]
		if not contestant.gear.is_empty():
			about.text += "   carries %s" % Content.GEAR[contestant.gear]["name"]
		about.tooltip_text = "\n".join(PackedStringArray([str(Content.PERKS[contestant.perk]["text"]), contestant.gear_text()])).strip_edges()
		about.mouse_filter = Control.MOUSE_FILTER_STOP
		about.add_theme_font_size_override("font_size", 15)
		about.add_theme_color_override("font_color", BroadcastTheme.GOLD if contestant.is_star() else BroadcastTheme.TEXT)
		row.add_child(about)
		if contestant.defiance > 0:
			var bribe := _chip(row, "BRIBE  $%d" % _season.bribe_price())
			bribe.tooltip_text = "Their defiance goes back to 0."
			bribe.disabled = _season.budget < _season.bribe_price()
			bribe.pressed.connect(func() -> void:
				if _season.bribe(contestant):
					_show_casting())
		var out := _chip(row, "WRITE OUT")
		out.tooltip_text = "They go home alive, and a newcomer takes their place.%s" % (" The agency pays $%d for the contract." % _season.write_out_pay if _season.write_out_pay > 0 else "")
		out.pressed.connect(func() -> void:
			if _season.write_out(contestant):
				_show_casting())
	var candidates := _season.casting_call()
	var open := mini(_season.open_slots(), candidates.size())
	_picks = _picks.filter(func(contestant: Contestant) -> bool: return candidates.has(contestant))
	var prompt := Label.new()
	BroadcastTheme.headline(prompt, 22, BroadcastTheme.GOLD, Color(0, 0, 0, 0.6))
	_box.add_child(prompt)
	var pool := HFlowContainer.new()
	pool.add_theme_constant_override("h_separation", 8)
	pool.add_theme_constant_override("v_separation", 8)
	_box.add_child(pool)
	var go := Button.new()
	go.custom_minimum_size = Vector2(0, 54)
	go.add_theme_font_size_override("font_size", 24)
	var update := func() -> void:
		prompt.text = "PICK %d NEWCOMER%s  ·  %d CHOSEN" % [open, "" if open == 1 else "S", _picks.size()] if open > 0 else "THE GROUP IS FULL"
		go.text = ("THE SEASON FINALE ▶" if _season.is_finale() else "TONIGHT'S EPISODE ▶") if _picks.size() == open else "PICK %d MORE" % (open - _picks.size())
		go.disabled = _picks.size() != open
	for candidate: Contestant in candidates:
		var perk := "%s: %s" % [candidate.perk_name(), Content.PERKS[candidate.perk]["text"]] if candidate.perk != "plain" else "No perk."
		var type_id := str(StageView.look_of(candidate).get("type", "anyone"))
		var type := str(Content.TYPES[type_id]["name"]) if type_id != "anyone" else ""
		var tile := _tile(pool, "", CANDIDATE_SIZE)
		tile.size_flags_horizontal = Control.SIZE_FILL
		tile.tooltip_text = ("%s\n%s%s" % [perk, "%s. %s\n" % [type, Content.TYPES[type_id]["text"]] if not type.is_empty() else "", "Already known to the audience: their hits count %d%% more from the start." % roundi(Content.FAME_BONUS * candidate.fame * 100.0) if candidate.fame > 0 else ""]).strip_edges()
		# The tile's own text is left empty: a picture across the top, and the
		# words under it.
		var column := VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		column.add_theme_constant_override("separation", 2)
		tile.add_child(column)
		var picture := FigurePicture.new()
		picture.contestant = candidate
		picture.notes = PackedStringArray([type.to_upper(), "BACK AGAIN" if candidate.seasons > 0 else "", "GOT OUT OF %d SEASON%s" % [candidate.seasons, "" if candidate.seasons == 1 else "S"] if candidate.seasons > 0 else "", "ALREADY KNOWN" if candidate.fame > 0 else ""])
		column.add_child(picture)
		var words := Label.new()
		words.text = "%s\nHP %d   ·   %s\n%s" % [candidate.display_name.to_upper(), candidate.max_hp, candidate.quirk, perk]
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
				_show_casting())
		_box.add_child(again)
	# The casting call leads to the choice of tonight's episode, and that to
	# the episode. The picks are kept until then, in case of a change of mind.
	go.pressed.connect(_show_routes)
	_box.add_child(go)
	update.call()


## The page after the casting call: tonight's episode, picked from the
## season's routes. A regular one, and harder ones with a theme that open
## with viewers already watching. Each says which rooms it goes through.
## On the finale there is no choice: the page is the finale's rule, said in
## full. Before that, the finale to come is named, so it can be planned for.
func _show_routes() -> void:
	_clear()
	var finale := _season.finale_data()
	var last := _season.is_finale()
	_heading("THE SEASON FINALE" if last else "TONIGHT'S EPISODE  ·  EPISODE %d" % (_season.episode_index + 1), 40, BroadcastTheme.DANGER.lightened(0.2) if last else BroadcastTheme.CYAN)
	if producer_notes.has("routes"):
		_box.add_child(ShowFlow.CoachOverlay.note(str(producer_notes["routes"])))
	if not last:
		_note("Pick one. A harder night starts with viewers already watching: they count toward the target and the shop like any others.", BroadcastTheme.MUTED)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_box.add_child(row)
	var routes := _season.routes()
	var group := ButtonGroup.new()
	for index in range(routes.size()):
		var night: Dictionary = routes[index]
		var rule: Dictionary = finale if last else Content.THEMES.get(str(night["theme"]), {})
		var danger := int(night["danger"])
		var tint: Color = BroadcastTheme.DANGER.lightened(0.2) if last or danger == 2 else (BroadcastTheme.GOLD if danger == 1 else BroadcastTheme.SAFE)
		var tile := _tile(row, "", Vector2(0, 300))
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var column := VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
		column.add_theme_constant_override("separation", 4)
		tile.add_child(column)
		var words: Array[Label] = []
		var inks: Array[Color] = []
		var write := func(text: String, font_size: int, ink: Color, headline: bool) -> void:
			var label := Label.new()
			label.text = text
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if headline:
				label.add_theme_font_override("font", BroadcastTheme.HEADLINE_FONT)
			label.add_theme_font_size_override("font_size", font_size)
			column.add_child(label)
			words.append(label)
			inks.append(ink)
		write.call("EPISODE %d OF %d" % [_season.episode_index + 1, _season.episode_count()] if last else str(night["name"]), 15, BroadcastTheme.MUTED, true)
		write.call(str(rule["name"]) if not rule.is_empty() else "THE SHOW AS USUAL", 30 if last else 26, tint, true)
		write.call(str(rule["text"]) if not rule.is_empty() else "No theme. Nothing extra to worry about, and nobody watching early.", 15, BroadcastTheme.TEXT, false)
		if int(night["head_start"]) > 0:
			write.call("+%s VIEWERS ALREADY WATCHING" % LiveBadge.format_count(int(night["head_start"])), 18, BroadcastTheme.SAFE, true)
		var gap := Control.new()
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
		column.add_child(gap)
		# Every episode starts in the Green Room and ends on the Finale Stage:
		# what differs is the two rooms between.
		write.call("BY WAY OF", 13, BroadcastTheme.MUTED, true)
		for room_id: String in night["rooms"]:
			if room_id == Content.FIRST_ROOM or room_id == Content.LAST_ROOM:
				continue
			var room: Dictionary = Content.ROOMS[room_id]
			write.call("%s.  %s" % [str(room["name"]).capitalize(), room["text"]], 12, BroadcastTheme.MUTED.lightened(0.25), false)
		# The tile turns bright when it is the one picked; the words go dark.
		var recolour := func() -> void:
			if not is_instance_valid(tile):
				return
			for word in range(words.size()):
				words[word].add_theme_color_override("font_color", BroadcastTheme.STUDIO if tile.button_pressed or tile.is_hovered() else inks[word])
		tile.mouse_entered.connect(recolour)
		tile.mouse_exited.connect(recolour)
		tile.toggled.connect(func(_pressed: bool) -> void: recolour.call_deferred())
		tile.toggle_mode = true
		tile.button_group = group
		tile.button_pressed = index == _season.route
		tile.disabled = false
		recolour.call()
		tile.pressed.connect(func() -> void:
			SoundBoard.cue("click")
			_pick_route(index))
	if not last:
		_note("The season finale will be %s.  %s" % [finale["name"], finale["text"]], BroadcastTheme.MAGENTA.lightened(0.3))
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	_box.add_child(foot)
	var back := Button.new()
	back.text = "◀  THE CASTING CALL"
	back.custom_minimum_size = Vector2(260, 54)
	back.add_theme_font_size_override("font_size", 18)
	back.pressed.connect(_show_casting)
	foot.add_child(back)
	var go := Button.new()
	go.text = "START THE FINALE ▶" if last else "START THE EPISODE ▶"
	go.custom_minimum_size = Vector2(0, 54)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.add_theme_font_size_override("font_size", 24)
	go.pressed.connect(func() -> void:
		var picks := _picks.duplicate()
		_picks.clear()
		next_episode.emit(picks))
	foot.add_child(go)


## Picks tonight's episode from the season's routes.
func _pick_route(index: int) -> void:
	_season.choose_route(index)


## A candidate as they will look on the stage, at the top of their tile,
## with a few words beside them: what type of contestant they are, and
## whether they have been on the show before.
class FigurePicture:
	extends Control

	var contestant: Contestant
	var notes := PackedStringArray()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(0.0, CANDIDATE_BAND)

	func _draw() -> void:
		if contestant == null:
			return
		var said := Array(notes).filter(func(note: String) -> bool: return not note.is_empty())
		var middle := size.x * 0.5 if said.is_empty() else 34.0
		draw_set_transform(Vector2(middle, CANDIDATE_BAND - 2.0), 0.0, Vector2(CANDIDATE_FIGURE, CANDIDATE_FIGURE))
		StageView.WardrobeArt.paint_figure(self, StageView.look_of(contestant), "calm", "", BroadcastTheme.HEADLINE_FONT)
		draw_set_transform(Vector2.ZERO)
		for index in range(said.size()):
			draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(66.0, 26.0 + index * 15.0), str(said[index]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 68.0, 11, BroadcastTheme.CYAN if index == 0 and not str(notes[0]).is_empty() else BroadcastTheme.GOLD)


# --- Pieces ----------------------------------------------------------------------

func _clear() -> void:
	_deck = null
	_parked.clear()
	for child in _box.get_children():
		_box.remove_child(child)
		child.queue_free()


func _heading(text: String, font_size: int, color: Color) -> void:
	var heading := Label.new()
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.text = text
	BroadcastTheme.headline(heading, font_size, color)
	_box.add_child(heading)


## One row of the ratings: who or what, how, and what it came to.
func _row(first: String, second: String, third: String, color: Color) -> void:
	var cells: Array[String] = [first, second, third]
	for index in range(cells.size()):
		var cell := Label.new()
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
	button.pressed.connect(action)
	_box.add_child(button)


static func _ordinal(place: int) -> String:
	match place:
		1:
			return "1st"
		2:
			return "2nd"
		3:
			return "3rd"
	return "%dth" % place
