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
## Which of the shop's deck services is selected ("cut" or "stitch"), and
## the deck index of the card being kept in a stitch (-1 until it's chosen).
var _deck_mode := "cut"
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
	_heading("%s VIEWERS  ·  TARGET %s" % [LiveBadge.format_count(int(results["total"])), LiveBadge.format_count(target)], 26, BroadcastTheme.SAFE if results["passed"] else BroadcastTheme.DANGER)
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
		var button := _tile(row, "%s  $%d\n%s" % [str(data["name"]).to_upper(), _season.card_price(card_id), data["text"]], Vector2(190, 92))
		if _bought.has(index):
			button.text = "BOUGHT\n" + str(data["name"])
		button.disabled = _bought.has(index) or _season.budget < _season.card_price(card_id)
		DeskPanel.dress(button, data)
		button.pressed.connect(func() -> void:
			if _season.buy_card(card_id):
				SoundBoard.cue("buy")
				_bought.append(index)
				_build_shop())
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


## The deck, card by card, with whichever of the shop's two services the
## Network has unlocked: cut a card, or stitch two together.
func _build_deck() -> void:
	var modes: Array[String] = []
	if _season.can_cut:
		modes.append("cut")
	if _season.can_stitch:
		modes.append("stitch")
	if not modes.has(_deck_mode):
		_deck_mode = modes[0] if not modes.is_empty() else ""
	# A stitch half picked doesn't outlive a change of service or of deck.
	if _deck_mode != "stitch" or maxi(_stitch_host, _stitch_donor) >= _season.deck.size():
		_stitch_host = -1
		_stitch_donor = -1
	var services := HBoxContainer.new()
	services.add_theme_constant_override("separation", 6)
	_shop.add_child(services)
	for mode in modes:
		var toggle := Button.new()
		toggle.text = "CUT A CARD  $%d" % _season.cut_price() if mode == "cut" else "STITCH TWO CARDS  $%d" % _season.stitch_price()
		toggle.toggle_mode = true
		toggle.button_pressed = mode == _deck_mode
		toggle.add_theme_font_size_override("font_size", 13)
		toggle.focus_mode = Control.FOCUS_NONE
		toggle.pressed.connect(func() -> void:
			_deck_mode = mode
			_stitch_host = -1
			_stitch_donor = -1
			_build_shop())
		services.add_child(toggle)
	var hint := Label.new()
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", BroadcastTheme.MUTED)
	services.add_child(hint)
	var price := _season.cut_price() if _deck_mode == "cut" else _season.stitch_price()
	var can_pay := not _deck_mode.is_empty() and _season.budget >= price and _season.deck.size() > Content.MIN_DECK
	var host: Dictionary = Content.card(_season.deck[_stitch_host]) if _stitch_host >= 0 else {}
	if _deck_mode.is_empty():
		hint.text = "YOUR DECK  ·  %d cards.  This shop can't cut or stitch cards yet: the Network's craft branch adds The Cutting Room and Wardrobe." % _season.deck.size()
	elif _deck_mode == "cut":
		hint.text = "Click a card to take it out of the deck for good: a thinner deck draws its best cards more often.  %d cards." % _season.deck.size()
	elif _stitch_host < 0:
		hint.text = "Stitching sews two of your cards into one. First, click the card to keep."
	elif _stitch_donor < 0:
		hint.text = "Now click the card to sew into %s. That card is destroyed, and %s gains what is written under it." % [host["name"], host["name"]]
	else:
		hint.text = "Check the new card below, then sew them together."
	if not _deck_mode.is_empty() and not can_pay:
		hint.text = "Not enough budget: it costs $%d." % price if _season.budget < price else "The deck can't go below %d cards." % Content.MIN_DECK
	var deck := HFlowContainer.new()
	deck.add_theme_constant_override("h_separation", 4)
	deck.add_theme_constant_override("v_separation", 4)
	_shop.add_child(deck)
	var order: Array = range(_season.deck.size())
	order.sort_custom(func(first: int, second: int) -> bool: return str(Content.card(_season.deck[first])["name"]) < str(Content.card(_season.deck[second])["name"]))
	for index: int in order:
		var data := Content.card(_season.deck[index])
		var chip := Button.new()
		chip.text = str(data["name"])
		chip.tooltip_text = str(data["text"])
		chip.focus_mode = Control.FOCUS_NONE
		chip.disabled = not can_pay
		DeskPanel.dress(chip, data, 13)
		if _deck_mode == "stitch" and can_pay:
			# Why a card can't be picked is its tooltip; what a card would add
			# is written on it.
			var refusal := Content.stitch_refusal(data) if _stitch_host < 0 else ("" if index == _stitch_host else Content.stitch_refusal(host, data))
			chip.disabled = not refusal.is_empty()
			if not refusal.is_empty():
				chip.tooltip_text = refusal
			elif index == _stitch_host:
				chip.text = "KEEPING: %s" % data["name"]
				chip.tooltip_text = "Click again to pick a different card to keep."
			elif _stitch_host >= 0:
				chip.text = "%s\n%s" % [data["name"], ", ".join(Content.graft_phrases(host, data))]
		if index == _stitch_host or index == _stitch_donor:
			chip.toggle_mode = true
			chip.button_pressed = true
		chip.pressed.connect(_on_deck_card.bind(index))
		deck.add_child(chip)
	if _deck_mode == "stitch" and _stitch_host >= 0 and _stitch_donor >= 0:
		_build_stitch_preview()


## What the two chosen cards would become, and the button that pays for it.
func _build_stitch_preview() -> void:
	var made := Content.stitch_preview(_season.deck[_stitch_host], _season.deck[_stitch_donor])
	if made.is_empty():
		return
	var donor := Content.card(_season.deck[_stitch_donor])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_shop.add_child(row)
	var about := Label.new()
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.add_theme_font_size_override("font_size", 14)
	about.add_theme_color_override("font_color", BroadcastTheme.GOLD)
	about.text = "YOU GET  %s  ·  %s airtime\n%s\n%s is destroyed." % [str(made["name"]).to_upper(), "no" if int(made["cost"]) == 0 else str(int(made["cost"])), made["text"], donor["name"]]
	row.add_child(about)
	var sew := _chip(row, "SEW THEM TOGETHER  $%d" % _season.stitch_price())
	sew.add_theme_font_size_override("font_size", 15)
	sew.pressed.connect(_confirm_stitch)
	var again := _chip(row, "PICK AGAIN")
	again.pressed.connect(func() -> void:
		_stitch_donor = -1
		_build_shop())


func _on_deck_card(index: int) -> void:
	if index < 0 or index >= _season.deck.size():
		return
	if _deck_mode == "cut":
		_season.cut_card(_season.deck[index])
	elif _deck_mode == "stitch":
		if index == _stitch_host:
			_stitch_host = -1
			_stitch_donor = -1
		elif _stitch_host < 0:
			# Only a card that can be kept, and only a card that can be sewn in.
			if Content.stitch_refusal(Content.card(_season.deck[index])).is_empty():
				_stitch_host = index
		elif Content.stitch_refusal(Content.card(_season.deck[_stitch_host]), Content.card(_season.deck[index])).is_empty():
			_stitch_donor = -1 if index == _stitch_donor else index
	_build_shop()


## Pays for the stitch the player has lined up.
func _confirm_stitch() -> void:
	if _stitch_host >= 0 and _stitch_donor >= 0:
		_season.stitch(_stitch_host, _stitch_donor)
	_stitch_host = -1
	_stitch_donor = -1
	_build_shop()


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
		go.text = "START THE EPISODE ▶" if _picks.size() == open else "PICK %d MORE" % (open - _picks.size())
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
	go.pressed.connect(func() -> void:
		var picks := _picks.duplicate()
		_picks.clear()
		next_episode.emit(picks))
	_box.add_child(go)
	update.call()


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


func _note(text: String, color: Color) -> void:
	var note := Label.new()
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.text = text
	note.add_theme_color_override("font_color", color)
	_box.add_child(note)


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
