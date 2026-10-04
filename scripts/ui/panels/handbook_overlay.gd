class_name HandbookOverlay
extends ColorRect

## The showrunner's handbook: the rules on a few pages, opened with H from
## anywhere. Every number is read from Content and Network, so the pages
## stay true when the game is retuned.

var _tabs: HBoxContainer
var _body: VBoxContainer
var _scroll: ScrollContainer
var _page := 0


func _init() -> void:
	theme = BroadcastTheme.build()
	color = Color(0.02, 0.01, 0.04, 0.93)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["margin_left", "margin_right"]:
		margin.add_theme_constant_override(side, 120)
	for side: String in ["margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 34)
	add_child(margin)
	var panel := PanelContainer.new()
	margin.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "THE SHOWRUNNER'S HANDBOOK"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	BroadcastTheme.headline(title, 30, BroadcastTheme.GOLD)
	header.add_child(title)
	var close := Button.new()
	close.text = "CLOSE  (H)"
	close.add_theme_font_size_override("font_size", 14)
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(func() -> void: visible = false)
	header.add_child(close)
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 6)
	column.add_child(_tabs)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 6)
	_scroll.add_child(_body)


## Opens the handbook, or closes it if it is open.
func toggle() -> void:
	visible = not visible
	if visible:
		_show_page(_page)


func _show_page(index: int) -> void:
	var all := pages()
	_page = clampi(index, 0, all.size() - 1)
	for child in _tabs.get_children():
		_tabs.remove_child(child)
		child.queue_free()
	for tab in range(all.size()):
		var button := Button.new()
		button.text = str(all[tab]["title"])
		button.toggle_mode = true
		button.button_pressed = tab == _page
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 14)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_show_page.bind(tab))
		_tabs.add_child(button)
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	for section: Dictionary in all[_page]["sections"]:
		var heading := Label.new()
		heading.text = str(section["heading"])
		BroadcastTheme.headline(heading, 20, BroadcastTheme.CYAN, Color(0, 0, 0, 0.6))
		_body.add_child(heading)
		for line: String in section["lines"]:
			var text := Label.new()
			text.text = line
			text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			text.add_theme_font_size_override("font_size", 15)
			_body.add_child(text)
	_scroll.scroll_vertical = 0


## The handbook, as [{title, sections: [{heading, lines}]}].
static func pages() -> Array[Dictionary]:
	var percent := func(share: float) -> int: return roundi(share * 100.0)
	var targets := PackedStringArray()
	for target in Content.EPISODE_TARGETS:
		targets.append(LiveBadge.format_count(target))
	var perks: Array[String] = []
	for perk_id: String in Content.PERKS:
		if perk_id != "plain":
			perks.append("%s.  %s" % [str(Content.PERKS[perk_id]["name"]).to_upper(), Content.PERKS[perk_id]["text"]])
	var order_episodes := PackedStringArray()
	for index in Content.ORDER_EPISODES:
		order_episodes.append(str(index + 1))
	var backstage_episodes := PackedStringArray()
	for index in Content.BACKSTAGE_EPISODES:
		backstage_episodes.append(str(index + 1))
	var first_cut_in := 1
	while first_cut_in <= Content.CUT_IN_CARDS.size() and Content.CUT_IN_CARDS[first_cut_in - 1].is_empty():
		first_cut_in += 1
	var mutiny_at: int = Content.UNREST_LEVELS[Content.UNREST_LEVELS.size() - 1]
	return [
		{"title": "THE JOB", "sections": [
			{"heading": "HURT THEM FOR RATINGS. KEEP THEM ALIVE FOR NEXT WEEK.", "lines": [
				"Every point of damage a contestant takes is spectacle. When the episode ends, each contestant brings in their spectacle x %s viewers x how close to death they finished:" % LiveBadge.format_count(Content.VIEWERS_PER_SPECTACLE),
				"        exactly 1 HP, after a scare   x10   HANGING BY A THREAD\n        exactly 1 HP, walked there safely   x%s\n        15%% of their health or less   x5\n        30%% or less   x3\n        50%% or less   x1.5\n        healthier than that   x1" % VitalsPanel.number(10.0 * Content.SAFE_JACKPOT_SHARE),
				"The jackpot needs a held breath.  1 HP pays the full x10 only if they have survived a roll tonight that could have killed them (a gasp). Walked down to 1 HP without one, they pay x%s." % VitalsPanel.number(10.0 * Content.SAFE_JACKPOT_SHARE),
				"A contestant's multiplier is on everything they have taken, so a big hit early and a close finish late pay together: 8 damage is eight times the spectacle of 1. The gold number on a monitor is what that contestant would bring in if the episode ended now, and under it is how far down their next multiplier is.",
				"Point at a card and each monitor says what it would do: the damage it could deal, what it would leave them at, and the chance it kills them. What that's worth is for you to judge.",
			]},
			{"heading": "VIEWERS ARE MONEY", "lines": [
				"The target is what keeps the show on air. Viewers, under it or over it, are also budget for the shop between episodes, and the first ones are worth the most: %s viewers pay $%d, %s pay $%d and %s pay $%d. The ratings monitor shows what tonight pays as it goes." % [LiveBadge.format_count(50000), Content.budget_for(50000), LiveBadge.format_count(200000), Content.budget_for(200000), LiveBadge.format_count(500000), Content.budget_for(500000)],
				"Beating the target by a lot has a name. %s" % "  ".join(Content.RATINGS_TIERS.map(func(tier: Dictionary) -> String: return "%s is %d%% of the target: %s." % [tier["name"], percent.call(float(tier["at"])), tier["text"]])),
			]},
			{"heading": "THE GASP", "lines": [
				"A hit that could have killed and didn't is a gasp. It adds %d%% to that contestant's payout for every 1%% chance they had of dying, as long as they finish the episode alive. Hover a card to see the chance before you play it." % roundi(Content.GASP_PER_KILL_CHANCE),
				"Legends.  Survive a hit that had a %d%% or better chance of killing them, and a contestant is a legend for the rest of the season: their hits count %d%% more, and again for every such hit they survive. Their monitor says LEGEND." % [percent.call(Content.LEGEND_RISK), percent.call(Content.LEGEND_BONUS)],
			]},
			{"heading": "THE BUZZ", "lines": [
				"The buzz multiplies the whole episode's viewers. It starts at x1 and the audience adds to it as the night goes on: +%d%% for every scare survived (a gasp worth the jackpot), +%d%% the first time a scared contestant is left at exactly 1 HP, and +%d%% for every set-up you played from your hand (chilled, wet, bleeding, terrified) that a hit then pays off: a shock on someone you soaked, a hit on someone you chilled, Salt in the Wound on someone you cut, a wide roll on someone you terrified. A set-up a room put on them doesn't count, and nothing counts for a hit that kills." % [percent.call(float(Content.BUZZ["scare"])), percent.call(float(Content.BUZZ["jackpot"])), percent.call(float(Content.BUZZ["payoff"]))],
				"The ratings monitor shows the buzz beside the target. %s" % ("The audience is still talking about it next week: each episode's buzz starts at %d%% of what the last one ended on above x1." % percent.call(Content.BUZZ_CARRY) if Content.BUZZ_CARRY > 0.0 else "It starts again at x1 every episode."),
			]},
			{"heading": "DEATHS", "lines": [
				"A death pays the contestant's spectacle once, at x%s, and then they are gone, with everything they would have earned in later episodes. Each death in a season pays %d%% of what the one before it paid." % [VitalsPanel.number(Content.SHOCK_MULTIPLIER), percent.call(Content.SHOCK_FATIGUE)],
				"The kill switch.  If someone has fitted one under your desk, a fatal roll stops before it airs, once an episode, and asks. Pull the plug and the hit never lands, but the episode loses %d%% of its viewers to dead air." % percent.call(Content.PLUG_DEAD_AIR),
			]},
			{"heading": "GETTING CANCELLED", "lines": [
				"Miss an episode's target and the network gives you a warning, once a season: you stay on air, and the next episode's target is %d%% higher. Miss again, or miss the finale, and the show is cancelled. After every episode the desk with the fewest viewers this season is cancelled too, and that can be yours." % percent.call(Content.WARNING_TARGET_RISE),
				"Sweeps.  Once you have been renewed, the Network screen offers sweeps: a season with hardships on, each level adding one to the ones below it (%s), and each paying %d%% more royalties. Renew at a level and the next one opens, and you earn its reward for good: a perk every season has from then on (%s)." % [", ".join(Content.SWEEPS.map(func(level: Dictionary) -> String: return str(level["name"]).to_lower())), percent.call(Content.SWEEPS_ROYALTIES), ", ".join(Content.SWEEPS.map(func(level: Dictionary) -> String: return "%s: %s" % [str(level["reward"]["name"]).capitalize(), level["reward"]["text"]]))],
				"Season history.  Every season you finish is written down: its deck, its departments, each episode against its target, every card bought, cut and pitched. SEASON HISTORY on the Network screen lists them, and each season's full log is saved as a file beside your save.",
			]},
		]},
		{"title": "THE DESK", "sections": [
			{"heading": "AIRTIME AND CARDS", "lines": [
				"An episode is %d rooms. Each room gives you %d airtime, and cards cost airtime. You open with %d cards and draw %d in each new room, up to %d in hand." % [Content.ROOMS_PER_EPISODE, Content.AIRTIME_PER_ROOM, Content.OPENING_HAND, Content.DRAW_PER_ROOM, Content.MAX_HAND],
				"Rooms that act.  Every room after the first has a threat: what it does as the group leaves it (the Finale Stage's, as you wrap). THE PENDULUM: 3 to whoever is healthiest; THE PYRO: 1 to everyone. It comes up on the programme monitor as you walk in and stays on its victim's monitor, and it lands like a hit: it pays, and it can kill. A threat for one person names them as you walk in; one for the healthiest or the weakest lands on whoever that is when you leave. In the One-Man Show the rooms go for his nerve instead of his body.",
				"Click a card, then a contestant: their monitor, or their figure on the programme monitor. Right-click puts the card back. A card you can't play says why along its foot.",
				"Airtime is what you spend in a room: the dots beside AIRTIME. A card costs the dots in its corner, so a room is usually three cards, or fewer dear ones. It comes back in full in the next room.",
				"Hover a card to see what it would do to each contestant: the damage it could deal, what it would leave them at, and the chance it kills them.",
				"Tools.  A grey card with ⚙ is a production tool: it costs nothing to play and is used once. Tools aren't in your deck; they're in your kit (%d at most), and every tool in it is dealt into the first hand of every episode until you use it. The shop sells one a visit, and A SMASH gives you one. The Stunt Double saves someone from the next hit that would kill them; a Commercial Break ends the room and carries its airtime over; the Rewrite trades your hand for a fresh one; the Applause Sign adds to the buzz." % Content.KIT_SIZE,
				"A new showrunner's first day goes straight to the desk: three contestants are waiting, and Dot, your producer, talks you through the episode. Once it is over (or you send her away) she doesn't come back.",
			]},
			{"heading": "ROOMS", "lines": [
				"Every room has a rule, and the next room's rule is on the programme monitor before you send them in. NEXT ROOM moves the group on; airtime you haven't spent is lost.",
			]},
			{"heading": "WHAT CARDS LEAVE BEHIND", "lines": [
				"BLEEDING.  They take that much damage on entering each room. A heal stops it.",
				"WET.  Their next shock hit is doubled.",
				"CHILLED.  Their next hit deals that much more.",
				"TERRIFIED.  For the room, hits on them roll only the lowest or the highest number.",
				"SPOTLIGHT.  For the room, their hits count for more.",
			]},
		]},
		{"title": "THE CAST", "sections": [
			{"heading": "PERKS", "lines": perks},
			{"heading": "SURVIVORS AND STARS", "lines": [
				"Survivors heal %d%% of their health between episodes and come back better known. After %d episodes they are a star, and stars grow defiant." % [percent.call(Content.HEAL_BETWEEN_EPISODES), Content.STAR_FAME],
				"A new showrunner's group is %d contestants. The Talent Agency adds a fourth chair and a fifth, and the network raises its targets a little for each." % Content.STARTING_GROUP,
				"Before each episode you pick the newcomers from a casting call. A survivor can be written out, which sends them home alive, or bribed to let some of their defiance go.",
			]},
			{"heading": "WHO TURNS UP", "lines": [
				"Everyone arrives in their own clothes, and a casting call shows you each candidate as they will look on the stage. Now and then somebody odd walks in.",
				"The Talent Agency's open calls add types of contestant: students, office temps, gym regulars, the loading dock, the bingo hall, drama school. A type dresses a certain way and runs to certain perks, so what someone is wearing tells you something. A candidate's type is on their tile.",
				"With Where Are They Now, people who got out of an earlier season alive come back: the finalists of a renewed season, anyone you wrote out, anyone who escaped. One answers each casting call, up to %d a season, rested and already known to the audience. If they die this time, they don't come back again." % Content.ALUMNI_PER_SEASON,
			]},
			{"heading": "PROPS", "lines": [
				"Once the Talent Agency has a prop cupboard, the shop offers one prop a visit. Buy it and hand it to a survivor: they carry it until they leave the show, and you can see it on them. One prop each.",
				"Most props make their carrier count as having a perk on top of their own: a crash helmet makes them Tough, a foam sword Dramatic, a prop shield Stubborn. A padded vest adds %d health." % int(Content.GEAR["padding"]["max_hp"]),
			]},
			{"heading": "SPONSOR SEGMENTS", "lines": [
				"Once you have a sponsor, it may borrow a popular contestant for a segment as the group enters a room (never the last one). They are off the floor for that room, so nothing can be aimed at them, and the sponsor pays $%d for the time. It takes one contestant a room at most. The chance is %d%% for every episode they have survived, up to %d%%." % [Content.SEGMENT_PAY, percent.call(Content.SEGMENT_CHANCE), percent.call(Content.MAX_SEGMENT_CHANCE)],
			]},
		]},
		{"title": "DEFIANCE", "sections": [
			{"heading": "THE GRUDGE", "lines": [
				"Defiance is a contestant's grudge against the show. Stars gain 1 for every episode they survive. Everyone gains 1 when they watch someone die. A heal card takes 1 off, and some choices in the corridors move it either way.",
				"From %d defiance, each point is a %d%% chance per room (%d%% at most) that the contestant does something about it. What they do depends on how far it has gone, and their monitor names it:" % [Content.DEFIANCE_TO_ACT, percent.call(Content.DEFIANCE_ACT_CHANCE), percent.call(Content.MAX_ACT_CHANCE)],
				"\n".join(Content.DEFIANCE_TIERS.map(func(tier: Dictionary) -> String: return "        %s, from %d: they %s." % [tier["name"], int(tier["from"]), tier["text"]])),
				"They decide as a room opens, and their monitor says what they're planning for the way into the next one (NEXT ROOM: SABOTAGE A CARD), or QUIET FOR NOW. Bring their defiance below %d before you leave the room and they think better of it." % Content.DEFIANCE_TO_ACT,
				"Someone who makes a run for it is gone unless a hit lands on them in that room. Nobody runs from the last room.",
				"Bribes.  At a casting call, a bribe takes 1 off a survivor's defiance. Their first costs $%d and each one after it $%d more, for the rest of the season. The Talent Agency's contracts make it cheaper." % [Content.BRIBE_PRICE, Content.BRIBE_STEP],
			]},
			{"heading": "UNREST AND MUTINY", "lines": [
				"Unrest is the group's defiance added up: the meter in the corner of the programme monitor. At %d the group mutinies, once an episode: a strike (2 less airtime), a blackout (every camera covered) or a barricade (2 cards lost). It lets off steam: everyone's defiance drops by %d." % [mutiny_at, Content.MUTINY_RELIEF],
			]},
			{"heading": "THE SHOWDOWN", "lines": [
				"In a season's last episode, a star with a grudge may stop the group before the Finale Stage and ask for the microphone. What happens next is your call.",
			]},
		]},
		{"title": "THE SEASON", "sections": [
			{"heading": "FOUR EPISODES", "lines": [
				"Targets: %s viewers." % "  ·  ".join(targets),
				"Corridors.  Between rooms the group may run into something, and you choose what the show does with it. An option that could kill someone names them.",
				"Tonight's episode.  After every casting call but the last, three ideas for the night are pinned to the storyboard, and you pick the one to shoot. A regular one; a risky one, with a theme that makes the night harder and %d%% of the target already watching when it opens; and a dangerous one, with a risky theme and a nastier one on top, and %d%%. Which rooms it goes through you find out as the group walks in: the programme monitor names a room once you're in it, and the last is always the Finale Stage." % [percent.call(Content.ROUTE_HEAD_START[1]), percent.call(Content.ROUTE_HEAD_START[2])],
				"Themes.  %s" % "  ".join(Content.THEMES.values().map(func(theme: Dictionary) -> String: return "%s: %s" % [str(theme["name"]).capitalize(), theme["text"]])),
				"Executive orders.  Episode%s %s come%s with a rule from upstairs, for the whole episode." % ["s" if order_episodes.size() != 1 else "", " and ".join(order_episodes), "" if order_episodes.size() != 1 else "s"],
				"The season finale has a rule of its own, bigger than an order. It is picked when the season starts and every casting call names it, so there are three episodes to get ready for it.",
				"Finales.  %s" % "  ".join(Content.FINALES.values().map(func(finale: Dictionary) -> String: return "%s: %s" % [str(finale["name"]).capitalize(), finale["text"]])),
				"Cut-ins.  From episode %d another desk plays a hazard on one of your contestants, picked at random, as the group enters the room marked ⚠. It pays you like any hit. Keep everyone above its range, or take the gasp." % first_cut_in,
			]},
			{"heading": "MONEY", "lines": [
				"Shop nights.  Everything between episodes is on one page: the ratings, the writers' pitch, anything backstage, the casting call and the storyboard. The studio shop is on it only after a shop night: one of the ideas on each week's storyboard is one (marked in green), and A SMASH opens the shop whatever the night. Budget keeps until then.",
				"An episode's viewers are the shop's budget, with every extra thousand worth a little less than the last: four times the viewers is twice the money. The shop sells cards and sponsors, and draws new offers for $%d and up." % Content.REROLL_PRICE,
				"Rarity.  A card is common, uncommon (★), rare (★★) or a showstopper (★★★): its stars are on the card and its edge is coloured. The shop offers the commoner ones far more often (%s). A rare card changes how a room is played. A showstopper changes how an episode is played: bring someone back from the dead, drop anyone to exactly 1 HP, double what everyone pays. The Writers' Room unlocks the newest of them, and the extra card a SMASH puts in the shop is rare or better." % ", ".join(Content.RARITIES.map(func(rarity: Dictionary) -> String: return "%s %d" % [str(rarity["name"]).to_lower(), roundi(float(rarity["weight"]))])),
				"Departments.  Every season runs two departments, picked from three on its first page (a themed starting deck's own is always one of them). The shop and the writers' pitch lean toward their cards: each is %d times as likely to be offered as a card from anywhere else, and plain hits belong to nobody. Each department flies a banner, a rule every one of its cards plays by all season, said at the foot of the card.  %s" % [roundi(1.0 + Content.DEPARTMENT_LEAN), "  ".join(Content.DEPARTMENTS.values().map(func(department: Dictionary) -> String: return "%s: %s" % [str(department["name"]).capitalize(), department["text"]]))],
				"Starting decks.  A season starts with a deck: the house deck, or one bought on Your Desk's tree and picked beside the format before the season starts. Each has a theme and a rule of its own.  %s" % "  ".join(Content.DECKS.values().map(func(kit: Dictionary) -> String: return "%s: %s" % [str(kit["name"]).capitalize(), kit["text"]])),
				"The writers' pitch.  After every episode, at the top of the page, the writers pitch %d cards. Do one thing with it, for free: take one of the cards into your deck; punch up a card you already have (+%d damage, %d more healing, or 1 airtime cheaper; a card is improved once, punched up or stitched); or cut a card from the deck. Or pass and keep $%d. A pitch left unanswered is gone by the next episode. The Writers' Room's pitch meeting has one of the cards come already punched up." % [Content.PITCH_SIZE, Content.PUNCH_DAMAGE, Content.PUNCH_HEAL, Content.PITCH_PASS],
				"Shop tools.  With The Spike (Your Desk), once a visit you can spike a card on offer: another takes its place, and the spiked card is never offered again that season, in the shop or the pitch. And a card on offer can be put on hold: it is offered first in every shop until you buy it or let it go.",
				"Your deck.  YOUR DECK in the shop lays every card out on a wall. Click one to see it up close; cutting and stitching are buttons under it, and each says why when it can't be used.",
				"Cutting.  The Blue Pencil, a reward on the sweeps ladder, cuts one card a season for free. Once the Network has The Cutting Room, the shop takes a card out of your deck for good for $%d. A thinner deck draws its best cards more often. The deck can't go below %d cards." % [Content.CUT_PRICE, Content.MIN_DECK],
				"Stitching.  The Cutting Room also has the shop sew two of your cards into one for $%d. You pick the card to keep and the card to sew into it. The second is destroyed, and the first gains +%d damage if both deal damage, plus anything the second leaves on its target: bleeding, wet, chill, terror, shock, a spotlight. A card can be part of one stitch only." % [Content.STITCH_PRICE, Content.STITCH_DAMAGE],
				"Sponsors.  A new showrunner's season holds %d, and the Network's sales branch adds ad slots, up to %d. Each sponsor changes a rule in your favour, and each episode one of them wants something from the show and pays if it gets it." % [Content.SPONSOR_SLOTS, Content.MAX_SPONSOR_SLOTS],
				"Backstage.  Before episodes %s, something comes up behind the scenes." % " and ".join(backstage_episodes),
			]},
		]},
		{"title": "THE NETWORK", "sections": [
			{"heading": "ROYALTIES AND RERUNS", "lines": [
				"Every season you finish, cancelled or renewed, pays royalties at once: %s for every 10,000 viewers, and %d more for a renewal." % [VitalsPanel.number(Network.ROYALTIES_PER_10K), Network.RENEWAL_BONUS],
				"Your best seasons stay in the back catalogue and earn royalties by the hour while you are away, for up to %d hours. A rerun is remembered for its viewers and for every contestant it left at exactly 1 HP." % roundi(Network.IDLE_HOURS),
			]},
			{"heading": "THE TREES", "lines": [
				"Royalties buy nodes on five trees, a tab each. You can see one step ahead of what you own. A box's colour says what it adds: an upgrade, cards, sponsors, places, or a format. The trees open more kinds of thing, not more power: what makes every season easier is earned on the sweeps ladder.",
				"The Network.  The business: reruns, what the shop can do to a deck, a second ad slot, and the first cards, sponsors, rooms and formats.",
				"The Backlot.  What the show hasn't used yet: more cards, rooms, corridors, backstage events, sponsors and formats.",
				"The Talent Agency.  Who turns up to be hurt: new perks and open calls in the cast, props, a wider casting call, and more chairs at the desk.",
				"The Writers' Room.  Rare cards, showstoppers, and a better writers' pitch.",
				"Your Desk.  The decks you can start a season with, and the spike and the hold in the shop.",
				"Your corner.  A lot of what the trees sell turns up in the control room: press S to turn round and see it. A new showrunner's sets are worn and their corner is still in boxes; Your Desk gets the sets serviced.",
				"Ranks.  A box with pips (●●○) can be bought once for each pip. Every rank adds its effect again and costs %d%% more than the last." % roundi((Network.RANK_GROWTH - 1.0) * 100.0),
			]},
			{"heading": "TODAY'S BROADCAST", "lines": [
				"One season a day is the same for every showrunner, with everything unlocked. The first one you finish each day pays %d royalties on top, and more for every day in a row." % Network.DAILY_BONUS,
			]},
			{"heading": "IF YOU HAVE TO LEAVE", "lines": [
				"A season is saved as each episode starts. Close the game mid-episode and you pick that episode up again from its casting call.",
			]},
		]},
		{"title": "ONE-MAN SHOW", "sections": [
			{"heading": "ONE MAN", "lines": [
				"A prototype format, on the Network beside the standard season. One contestant, the same man every season (contestant %d to start with): no casting call, no group. Everything you play, you play on him." % Content.Solo.NUMBER,
				"Body and nerve.  His health works as it always has: exactly 1 HP is the jackpot. His nerve (%d) is the second meter: frights take it, kindness and pep talks give it back, and a night's sleep gives back half of what he lost. On his last nerve his viewers count x%s, with 2 left x%s, with 3 left x%s, on top of whatever his health is paying." % [Content.Solo.MAX_NERVE, VitalsPanel.number(Content.Solo.NERVE_EDGE[1]), VitalsPanel.number(Content.Solo.NERVE_EDGE[2]), VitalsPanel.number(Content.Solo.NERVE_EDGE[3])],
				"His breaking point.  A fright that takes the last of his nerve brings him to it, and he breaks or he rises. He rises %d%% of the time, %d%% more for every point of trust, and his quirks move it; the preview says the odds. Breaking: he bolts (the room is over), breaks down (the audience can't look away, and he won't forgive you), lashes out (two cards torn out of your hand) or curls up (nothing reaches him this room). Rising: he stands his ground (full nerve, and he counts double this room), plays to the gallery (buzz +%d%%), gets lucky (the next killing hit leaves him at 1 HP) or takes charge (+1 airtime). Then he's back to %d nerve, or full if he stood his ground." % [roundi(Content.Solo.RISE_BASE * 100.0), roundi(Content.Solo.RISE_PER_TRUST * 100.0), roundi(Content.Solo.GALLERY_BUZZ * 100.0), Content.Solo.PANIC_NERVE],
				"Quirks.  What happens to him leaves quirks, good and bad: breaking in the dark, three laughs at his expense in a season, surviving hits that could well have killed him. He holds %d of each kind; a new one pushes out the oldest. He keeps them all through a season he survives; when he dies, at least one goes with the old body, and the bad ones are stickier. A bad one can be taken away on the Network between seasons, for royalties." % Content.Solo.QUIRK_LIMIT,
				"His will.  As each room opens he means to do something, and his monitor says what: steel himself, play to the camera, freeze up, patch himself up, hide, ask for a word, offer a deal, dare you, sulk, pocket your props, or run; and some rooms give him ideas of their own (the Chapel, the Studio Kitchen, the Viewing Gallery). Most of it happens as he leaves the room, so you have the room to work with it or against it. Some cards change his mind, and so, now and then, does a fright. When he doesn't trust you (trust %d or less) you can't read him: you get a hunch, two things he might mean, one of them true." % Content.Solo.HUNCH_TRUST,
				"Trust.  How he feels about you, from %d to %d, and it lasts from season to season. Laughs at his expense cost it; kindness earns it. A man who trusts you plays to the camera and dares you; one who doesn't sulks, steals from you and runs." % [Content.Solo.TRUST_MIN, Content.Solo.TRUST_MAX],
				"The rooms ahead are on the plan, so you can see what's coming for him.",
			]},
			{"heading": "THE VAT", "lines": [
				"When he dies, the episode is over. The next one starts with another of him, fresh from the vat, and he remembers a little more each time. What he remembers lasts, and opens things: a word with you between rooms (the audience hears it), the back office (the shop can stitch), your voice (a new card), the number on his wrist (more nerve).",
				"His wardrobe.  He starts in the default: a plain blue shirt and black hair. Some of what he remembers comes with something to wear, the shop sells him a piece in every season of his, and the Costume Department (the Backlot) gives him outfits. Dress him from his file; a man who doesn't trust you (trust %d or less) won't change for you." % Content.Solo.REFUSE_TRUST,
				"How it ends.  His story can end two ways: he gets out for good, or you sell him out to the network once too often (%d times). Either way, the next season the network casts someone new, who remembers nothing." % Content.Solo.BETRAYALS,
				"Wendell (Desk 02) and Dana (Desk 05) are watching him too, and they'll tell you what they think: on the ticker over his wall, and in notes between seasons.",
			]},
		]},
		{"title": "CREDITS", "sections": [
			{"heading": "MUSIC", "lines": [
				"\"Lobby Time\", \"Happy Happy Game Show\" and \"Local Forecast - Elevator\" by Kevin MacLeod (incompetech.com). Licensed under Creative Commons: By Attribution 4.0 License. http://creativecommons.org/licenses/by/4.0/",
			]},
			{"heading": "SOUND", "lines": [
				"Interface Sounds, Impact Sounds, Casino Audio, Music Jingles and Voiceover Pack by Kenney (kenney.nl). Public domain (CC0).",
				"Applause, cheers and drum rolls from BigSoundBank.com by Joseph Sardin. Public domain (CC0).",
				"More applause and crowd from OpenGameArt.org, including \"OoOoOoOoOoOoOo\" by AuraVoice. Public domain (CC0).",
				"Gasps, boos and groans from Freesound.org, by Dvideoguy, laft2k, dr_skitz, RadioCounseling, jayfrosting, CaptainVideo890, HowardV, valeriebbb96, mrrap4food, phmiller42, WhisperPotato and ShangusBurger. Public domain (CC0).",
				"Every sound can be changed on the sound desk: Esc, then SOUND DESK.",
			]},
			{"heading": "THE ROOMS", "lines": [
				"Models from Kenney's Furniture Kit, Platformer Kit, Food Kit, Graveyard Kit, Factory Kit, Space Station Kit, Blaster Kit and Mini Arena. Public domain (CC0).",
			]},
			{"heading": "TYPE", "lines": [
				"Anton by Vernon Adams. SIL Open Font License.",
				"Permanent Marker by Font Diner. Apache License 2.0.",
				"Patrick Hand by Patrick Wagesreiter. SIL Open Font License.",
			]},
		]},
	]
