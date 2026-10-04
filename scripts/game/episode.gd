class_name Episode
extends RefCounted

## One episode: a group of contestants walks a gauntlet of rooms while the
## showrunner plays hazard cards on them. Pure rules, no UI: every action
## returns events ({kind, who, amount, text}) for the screen to show.
##
## Kinds: "hit", "bleed", "dodge", "blocked", "death", "saved", "gasp",
## "heal", "status", "faint", "bonus", "draw", "sabotage", "shield",
## "rally", "camera", "joined", "segment", "run", "escaped", "unrest",
## "mutiny", "cutin", "plug", "closeup", "sulk", "incite", "revived",
## "legend", "buzz", and in the One-Man Show "nerve", "panic", "will" and
## "memory".

## What the buzz says when each kind of set-up is paid off (%s: who).
const PAYOFFS := {
	"chill": "%s, chilled, then hit",
	"wet": "%s, soaked, then shocked",
	"bleed": "Salt in %s's wound",
	"fear": "%s, terrified, then hit",
}

var contestants: Array[Contestant] = []
var sponsors: Array = []
var hand: Array[String] = []
var draw_pile: Array[String] = []
var discard_pile: Array[String] = []
## Room ids (Content.ROOMS) in the order the contestants walk them.
var rooms: Array[String] = []
var room := 0
var airtime := 0
## Extra spectacle share for every hit this room (Laugh Track, the finale).
var room_bonus := 0.0
## Extra share on gasps earned this room (Sudden Death Round).
var gasp_bonus := 0.0
## Extra share on the shock of deaths this room (Tearful Montage).
var death_bonus := 0.0
## The executive order in force this episode (Content.ORDERS), or "".
var order := ""
## What a sponsor wants from this episode (Content.DEMANDS) and which
## sponsor is asking, or "" for no demand.
var demand := ""
var demand_sponsor := ""
## What has happened so far that a demand might care about.
var _heals_played := 0
var _biggest_hit := 0
var _hurt := {}
var _cards_played := 0
var _gasps := 0
var _made_bleed := false
## What the resistance has arranged: the share of an executive order's
## penalty that still applies, and whether a cut-in passes over anyone at
## CUT_IN_MERCY_HP or less.
var _order_penalty := 1.0
var _cut_in_mercy := false
## What the showrunner's own desk adds: airtime in the first and last
## rooms, cards drawn in each new room, and the share that exactly 1 HP
## and a gasp pay on top.
var _first_airtime := 0
var _last_airtime := 0
var _draw_bonus := 0
var _brink_pay := 0.0
var _gasp_pay := 0.0
## The buzz: what the whole episode's viewers are multiplied by, built from
## moments (Content.BUZZ). It starts where last week's left it.
var buzz := 1.0
## Where it started tonight.
var buzz_start := 1.0
## Contestants made legends tonight (Content.LEGEND_RISK).
var legends_made := 0
## The season's departments (Content.DEPARTMENTS): their banners fly over
## every card of their kinds.
var departments: Array[String] = []
## How many of each moment have added to the buzz tonight, by kind.
var buzz_moments := {}
## The audience's favourite this episode, or null: worth more to hurt, and
## costly to kill.
var favourite: Contestant
## The contestant the cameras have picked for this room's close-up: their
## hits counted more there. Retired in the subtraction pass: always null.
var closeup: Contestant
## The night's themes (ids in Content.THEMES): none on a regular night, one
## on a risky one, two on a dangerous one.
var themes: Array[String] = []
var _closeups := false
var _closeup_from := 0
## The first hit on a Lucky contestant misses, for sure (the first day).
var _rigged_dodge := false
## The rule of the deck the season started with (Content.DECKS), or {}.
var deck_rule := {}
## Another desk's cut-in this episode, as {desk, room, card}: on the way into
## that room its showrunner plays that card on one of your contestants. {}
## for none.
var cut_in := {}
## Who the cut-in is about to land on, from entering its room until
## resolve_cut_in().
var _cut_in_target: Contestant
## What the room the group is in is about to do to them (its "threat" in
## Content.ROOMS): {name, damage, who, target}, shown from the moment they
## walk in and landing as they leave (leave_room()). "target" is the
## contestant a threat for "one" has picked. {} for a room with none, or
## once it has landed. Off for an episode set up with "threats": false.
var threat := {}
var _threats := true
## Encounter ids (Content.ENCOUNTERS), keyed by the room the group is leaving.
var encounters := {}
## The season's last episode: a defiant star may call a showdown before the
## last room (Content.SHOWDOWN).
var showdown := false
## Spotlight promised to contestants for the next room.
var _next_spotlight := {}
## Fresh contestants an encounter can bring in.
var spares: Array[Contestant] = []
## Contestants who died and were then replaced. They still pay their shock.
var fallen: Array[Contestant] = []
## Viewers and budget picked up in encounters.
var bonus_viewers := 0
## Viewers a mutiny brought in (Pay-Per-View Uprisings).
var mutiny_viewers := 0
var budget_bonus := 0
## Viewers already watching when the episode opened (a backstage choice).
var head_start := 0
## What the contestants made of this episode's choices: up for mercy in a
## corridor or letting a runner go, down for cruelty. See Profile.trust.
var trust := 0
## Deaths on this desk before the episode and during it: each one pays less
## than the last (Content.SHOCK_FATIGUE).
var deaths_before := 0
var deaths_here := 0
## What has changed this room's airtime from the usual, for the desk to show:
## "+1 Sponsor Lounge", "-1 mic stolen".
var airtime_notes := PackedStringArray()
var _encounter_done := false
var _mutinied := false
## Airtime an encounter added to, or took from, the next room.
var _airtime_shift := 0
## What the season's format does to every room's airtime, and its name.
var _format_airtime := 0
var _format_name := ""
var _no_fatigue := false
var _friendly_acts := false
var _escape_pay := 1.0
var _ogre_used := false
## The resistance's kill switch: how many more times this episode the
## showrunner can pull the plug on a hit that is about to kill, and how many
## times they have (each costs Content.PLUG_DEAD_AIR of the viewers).
var plugs_left := 0
var plugs_pulled := 0
## The death the plug can still stop, from the action just taken, with what
## it changed so pull_plug() can take it back: {target, damage, earned,
## last_hit, hurt, biggest, grief, witnesses, events}. {} if there is none.
var _doomed := {}
## Who has died this episode, in order: the last of them is who a revival
## brings back.
var _dead: Array[Contestant] = []
## Nothing Can Go Wrong: for this room a hit that would kill leaves them at
## 1 HP.
var safety_net := false
## The One-Man Show (Content.Solo): one man, played on his body and his
## nerve. How far he trusts you (Solo.TRUST_MIN to TRUST_MAX), what he means
## to do this room (an id in Solo.INTENTS), how often he has panicked
## tonight, what he remembers, and what he has remembered tonight (for the
## season to keep). The talk he has for you is in `encounters`.
var solo := false
## The number on his bib (Solo.CONTESTANTS).
var his_number := 47
var his_trust := 0
var intent := ""
var panics := 0
var memories: Array[String] = []
var memories_gained: Array[String] = []
## Production tools played tonight (Content.CARDS' "tool"): gone from the
## season's kit when it ends.
var tools_used: Array[String] = []
## The talk he had with you tonight, if any (an id in Solo.TALKS).
var talked := ""
## His quirks (ids in Solo.QUIRKS), those he picked up tonight, and what
## happened tonight that quirks are earned by counting (Solo.QUIRK_COUNTS:
## "laughs", "mic_cuts", "breaks", "caught", "close_calls", "truths", and
## "killing_hit", the damage of a hit that killed him).
var quirks: Array[String] = []
var quirks_gained: Array[String] = []
var tally := {}
var _thick_used := false
## When you can't read him (Solo.HUNCH_TRUST): his intent and one he might
## have had instead, in no particular order; [] when his intent is plain.
var hunch: Array[String] = []
## A card set his mind this room (it won't change by itself), and a deal
## he offered has been struck.
var _will_by_card := false
var _bargain_struck := false
## What this room has seen, for his intent: whether he was hurt, whether
## something that could kill him was played, whether he was settled.
var _hurt_here := false
var _dared_here := false
var _settled_here := false
var _rng: RandomNumberGenerator


## With no `room_ids`, every room is the plain first room. `setup` carries
## what the season decides: "order", "encounters", "spares", "deaths_before",
## "no_fatigue", "hand" (cards to open with), "airtime" (a change to every
## room's airtime, with "airtime_why" to explain it), "bonus_cards" (extra
## cards in the opening hand), "friendly_acts" (defiant contestants never
## act against your hand, airtime or cameras), "escape_pay" (what an
## escaped contestant's spectacle is multiplied by) and "favourite"
## (whether the audience picks one), and "demand" with "demand_sponsor"
## (what a sponsor wants this episode, and which one), "head_start"
## (viewers already watching when it opens), "cut_in" (another desk's
## hazard: {desk, room, card}), "showdown" (a star may call one before
## the last room), "order_penalty" (the share of an executive order's
## penalty that applies), "cut_in_mercy" (a cut-in passes over the nearly
## dead), the desk's "airtime_first", "airtime_last", "draw_bonus",
## "brink_pay" and "gasp_pay", and "plugs" (how often the plug can be
## pulled this episode), "closeup" (whether the cameras pick someone for a
## close-up in each room, from room "closeup_from" on) and "rigged_dodge"
## (the first hit on a Lucky contestant is a dodge for certain), and "themes"
## (the route's themes, ids in Content.THEMES; "theme" is one of them).
func _init(group: Array[Contestant], deck: Array[String], sponsor_ids: Array, rng: RandomNumberGenerator, room_ids: Array[String] = [], setup: Dictionary = {}) -> void:
	contestants = group
	solo = bool(setup.get("solo", false))
	his_number = int(setup.get("number", Content.Solo.NUMBER))
	his_trust = int(setup.get("his_trust", 0))
	memories.assign(setup.get("memories", []))
	quirks.assign(setup.get("quirks", []))
	sponsors = sponsor_ids
	_rng = rng
	order = str(setup.get("order", ""))
	themes.assign(setup.get("themes", []))
	if setup.has("theme") and not str(setup["theme"]).is_empty():
		themes.append(str(setup["theme"]))
	encounters = setup.get("encounters", {})
	spares.assign(setup.get("spares", []))
	deaths_before = int(setup.get("deaths_before", 0))
	_no_fatigue = bool(setup.get("no_fatigue", false))
	_format_airtime = int(setup.get("airtime", 0))
	_format_name = str(setup.get("airtime_why", ""))
	_friendly_acts = bool(setup.get("friendly_acts", false))
	_escape_pay = float(setup.get("escape_pay", 1.0))
	head_start = int(setup.get("head_start", 0))
	cut_in = setup.get("cut_in", {})
	showdown = bool(setup.get("showdown", false))
	_order_penalty = float(setup.get("order_penalty", 1.0))
	_cut_in_mercy = bool(setup.get("cut_in_mercy", false))
	_first_airtime = int(setup.get("airtime_first", 0))
	_last_airtime = int(setup.get("airtime_last", 0))
	_draw_bonus = int(setup.get("draw_bonus", 0))
	_brink_pay = float(setup.get("brink_pay", 0.0))
	_gasp_pay = float(setup.get("gasp_pay", 0.0))
	buzz = float(setup.get("buzz", 1.0))
	departments.assign(setup.get("departments", []))
	buzz_start = buzz
	plugs_left = int(setup.get("plugs", 0))
	# The close-up was retired in the subtraction pass.
	_closeups = false
	_closeup_from = int(setup.get("closeup_from", 0))
	_rigged_dodge = bool(setup.get("rigged_dodge", false))
	_threats = bool(setup.get("threats", true))
	deck_rule = setup.get("deck_rule", {})
	rooms = room_ids.duplicate()
	while rooms.size() < Content.ROOMS_PER_EPISODE:
		rooms.append(Content.FIRST_ROOM)
	for contestant in contestants:
		contestant.reset_for_episode()
		contestant.defiance += int(twist_sum("defiance"))
	if order_data().has("protect") and not contestants.is_empty():
		contestants[_rng.randi_range(0, contestants.size() - 1)].protected = true
	demand = str(setup.get("demand", ""))
	demand_sponsor = str(setup.get("demand_sponsor", ""))
	if setup.get("favourite", false) and not contestants.is_empty():
		favourite = contestants[_rng.randi_range(0, contestants.size() - 1)]
	draw_pile = deck.duplicate()
	_shuffle(draw_pile)
	# A hand named in advance is dealt first, card by card, from the pile.
	for card_id: String in setup.get("first_hand", []):
		if draw_pile.has(card_id):
			draw_pile.erase(card_id)
			hand.append(card_id)
	_draw(maxi(0, int(setup.get("hand", Content.OPENING_HAND)) - hand.size()))
	for card_id: String in setup.get("bonus_cards", []):
		hand.append(card_id)
	_enter_room()
	_pick_closeup()
	_plan_acts()
	# A night that opens with wounds: they start to tell in the second room.
	for contestant in contestants:
		contestant.bleed += int(twist_sum("bleed"))


func room_count() -> int:
	return rooms.size()


func is_last_room() -> bool:
	# With one man, the episode is over when he is.
	return room >= room_count() - 1 or (solo and alive().is_empty())


## A room's name, rule text and effects; the current room by default.
func room_data(index := -1) -> Dictionary:
	var id := rooms[room if index < 0 else index]
	# With one man, the rules read as being about him.
	if solo and Content.Solo.ROOM_TEXT.has(id):
		var data: Dictionary = Content.ROOMS[id].duplicate()
		data["text"] = Content.Solo.ROOM_TEXT[id]
		return data
	return Content.ROOMS[id]


func alive() -> Array[Contestant]:
	var out: Array[Contestant] = []
	for contestant in contestants:
		if contestant.is_alive():
			out.append(contestant)
	return out


## Contestants a card can reach: alive and not out cold.
func standing() -> Array[Contestant]:
	var out: Array[Contestant] = []
	for contestant in contestants:
		if contestant.can_be_hit():
			out.append(contestant)
	return out


func card(hand_index: int) -> Dictionary:
	return _card(hand[hand_index]) if hand_index >= 0 and hand_index < hand.size() else {}


## A card as it plays this season: with the banners of the season's
## departments it falls under (Content.with_banners).
func _card(card_id: String) -> Dictionary:
	return Content.with_banners(Content.card(card_id), departments)


## The executive order's rules, or the season finale's, or {} in an
## ordinary episode.
func order_data() -> Dictionary:
	return Content.ORDERS.get(order, Content.FINALES.get(order, {}))


## Whether the rule from upstairs is a season finale's.
func is_finale_rule() -> bool:
	return Content.FINALES.has(order)


## The night's themes, from Content.THEMES: none on a regular night.
func themes_data() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in themes:
		if Content.THEMES.has(id):
			out.append(Content.THEMES[id])
	return out


## Every rule bending this episode: the order or finale, and the themes.
func twists() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not order_data().is_empty():
		out.append(order_data())
	out.append_array(themes_data())
	return out


## Whether any of them has `key`.
func twist_has(key: String) -> bool:
	return twists().any(func(data: Dictionary) -> bool: return data.has(key))


## `key` added up over all of them.
func twist_sum(key: String) -> float:
	var total := 0.0
	for data in twists():
		total += float(data.get(key, 0.0))
	return total


## What everyone takes on the way into a room: the room's own rule, and
## after the first room whatever the night's rules add.
func entry_damage(room_index := -1) -> int:
	var index := room if room_index < 0 else room_index
	return int(room_data(index).get("enter_damage", 0)) + (int(twist_sum("enter_damage")) if index > 0 else 0)


## Whether the card at `hand_index` can be played at all right now: there is
## airtime for it, and no executive order against it.
func playable(hand_index: int) -> bool:
	var data := card(hand_index)
	if data.is_empty() or int(data["cost"]) > airtime:
		return false
	if data.has("revive") and last_dead() == null:
		return false
	return not _banned(data)


## The last contestant to die this episode who is still on the floor to be
## brought back, or null.
func last_dead() -> Contestant:
	for index in range(_dead.size() - 1, -1, -1):
		if contestants.has(_dead[index]) and not _dead[index].is_alive() and not _dead[index].escaped:
			return _dead[index]
	return null


## Whether the executive order forbids a card.
func _banned(data: Dictionary) -> bool:
	for rules in twists():
		if str(rules.get("ban_target", "")) == str(data["target"]) or (rules.has("ban_heal") and data.has("heal_min")):
			return true
	return false


## Why the card at `hand_index` can't be played right now, in a few words
## for the card itself, or "" if it can.
func blocked_reason(hand_index: int) -> String:
	var data := card(hand_index)
	if data.is_empty() or playable(hand_index):
		return ""
	if _banned(data):
		return "BANNED TONIGHT"
	if int(data["cost"]) <= airtime and data.has("revive"):
		return "NOBODY TO BRING BACK"
	return "NEEDS %d AIRTIME" % int(data["cost"])


func can_play(hand_index: int, target_index := -1) -> bool:
	var data := card(hand_index)
	if not playable(hand_index):
		return false
	if str(data["target"]) == "one":
		return target_index >= 0 and target_index < contestants.size() and contestants[target_index].can_be_hit()
	return not standing().is_empty()


## Plays a card from the hand. `target_index` matters for single-target cards.
func play(hand_index: int, target_index := -1) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not can_play(hand_index, target_index):
		return events
	_doomed = {}
	var card_id := hand[hand_index]
	var data := _card(card_id)
	airtime -= int(data["cost"])
	hand.remove_at(hand_index)
	_cards_played += 1
	if data.has("recall") and not discard_pile.is_empty():
		var again: String = discard_pile.pop_back()
		hand.append(again)
		events.append({"kind": "draw", "who": null, "amount": 1, "text": "%s: %s is back in your hand" % [data["name"], Content.card(again)["name"]]})
	# A tool is used up; anything else goes to the discards.
	if data.has("once"):
		tools_used.append(card_id)
	else:
		discard_pile.append(card_id)
	if data.has("adbreak"):
		_airtime_shift += airtime
		events.append({"kind": "bonus", "who": null, "amount": airtime, "text": "%s: %d airtime saved for the next room" % [data["name"], airtime]})
		airtime = 0
	if data.has("rewrite"):
		var redraw := hand.size()
		discard_pile.append_array(hand)
		hand.clear()
		_draw(redraw)
		events.append({"kind": "draw", "who": null, "amount": redraw, "text": "%s: a fresh hand of %d" % [data["name"], redraw]})
	if data.has("draw"):
		_draw(int(data["draw"]))
		events.append({"kind": "draw", "who": null, "amount": int(data["draw"]), "text": "%s: drew %d" % [data["name"], int(data["draw"])]})
	if data.has("airtime"):
		_shift_airtime(int(data["airtime"]), str(data["name"]))
		events.append({"kind": "bonus", "who": null, "amount": int(data["airtime"]), "text": "%s: +%d airtime" % [data["name"], int(data["airtime"])]})
	if data.has("rile_all"):
		for contestant in alive():
			contestant.defiance += int(data["rile_all"])
		events.append({"kind": "unrest", "who": null, "amount": int(data["rile_all"]), "text": "%s: everyone's defiance rises" % data["name"]})
	if data.has("refresh"):
		for contestant in contestants:
			contestant.hits_here = 0
		events.append({"kind": "bonus", "who": null, "amount": 0, "text": "%s: the audience has forgotten who it has seen" % data["name"]})
	if data.has("warmup"):
		buzz += float(data["warmup"])
		buzz_moments["warmup"] = int(buzz_moments.get("warmup", 0)) + 1
		events.append({"kind": "bonus", "who": null, "amount": 0, "text": "%s warms the crowd up: buzz +%d%%, now x%s" % [data["name"], roundi(float(data["warmup"]) * 100.0), String.num(buzz, 2)]})
	if data.has("safety_net"):
		safety_net = true
		events.append({"kind": "bonus", "who": null, "amount": 0, "text": "%s: nobody can die in this room" % data["name"]})
	if data.has("hype"):
		for contestant in alive():
			contestant.hype += float(data["hype"])
			events.append({"kind": "status", "who": contestant, "amount": 0, "text": "OVATION"})
		events.append({"kind": "bonus", "who": null, "amount": 0, "text": "%s: everyone still standing pays +%d%%" % [data["name"], roundi(float(data["hype"]) * 100.0)]})
	if data.has("revive"):
		var back := last_dead()
		if back != null:
			back.hp = mini(back.max_hp, int(data["revive"]))
			back.fainted = false
			back.running = false
			back.shock_scale = 1.0
			_dead.erase(back)
			events.append({"kind": "revived", "who": back, "amount": back.hp, "text": "%s gets up. It was all part of the show." % back.display_name})
	var targets: Array[Contestant] = []
	match str(data["target"]):
		"one":
			targets.append(contestants[target_index])
		"all":
			targets = standing()
	# The odds are taken before anything lands, so the gasp matches the preview.
	var risks: Array[float] = []
	for target in targets:
		risks.append(gasp_chance(card_id, target))
	if data.has("room_bonus"):
		room_bonus += float(data["room_bonus"])
		events.append({"kind": "bonus", "who": null, "amount": 0, "text": "%s: +%d%% spectacle this room" % [data["name"], roundi(float(data["room_bonus"]) * 100.0)]})
	if data.has("gasp_bonus"):
		gasp_bonus += float(data["gasp_bonus"])
		events.append({"kind": "bonus", "who": null, "amount": 0, "text": "%s: gasps pay +%d%% this room" % [data["name"], roundi(float(data["gasp_bonus"]) * 100.0)]})
	if data.has("death_bonus"):
		death_bonus += float(data["death_bonus"])
		events.append({"kind": "bonus", "who": null, "amount": 0, "text": "%s: deaths pay +%d%% this room" % [data["name"], roundi(float(data["death_bonus"]) * 100.0)]})
	for index in range(targets.size()):
		var target := targets[index]
		if data.has("stunt"):
			target.lucky_save = true
			events.append({"kind": "status", "who": target, "amount": 0, "text": "STUNT DOUBLE READY"})
		if data.has("closeup"):
			closeup = target
			events.append({"kind": "closeup", "who": target, "amount": 0, "text": "The cameras close in on %s" % target.display_name})
		if data.has("spotlight"):
			target.spotlight += float(data["spotlight"])
			events.append({"kind": "bonus", "who": target, "amount": 0, "text": "%s is in the spotlight" % target.display_name})
		if data.has("replay"):
			if target.last_hit > 0.0:
				target.spectacle += target.last_hit * float(data["replay"])
				events.append({"kind": "bonus", "who": target, "amount": 0, "text": "%s: %s's last hit, one more time" % [data["name"], target.display_name]})
				events.append({"kind": "status", "who": target, "amount": 0, "text": "REPLAY"})
			else:
				events.append({"kind": "status", "who": target, "amount": 0, "text": "NOTHING TO REPLAY"})
		if data.has("calm") or data.has("rile"):
			target.defiance = maxi(0, target.defiance - int(data.get("calm", 0)) + int(data.get("rile", 0)))
			events.append({"kind": "status", "who": target, "amount": 0, "text": "RILED" if data.has("rile") else "CALMER"})
		if data.has("heal_min"):
			events.append_array(_heal(target, _rng.randi_range(int(data["heal_min"]), int(data["heal_max"]))))
			_heals_played += 1
			# A kindness, however small, takes the edge off.
			target.defiance = maxi(0, target.defiance - 1)
		if solo:
			events.append_array(_sway(target, data))
			_dared_here = _dared_here or risks[index] > 0.0
		var rolls := _rolls(data, target)
		if not rolls.is_empty():
			events.append_array(_hit(target, rolls[_rng.randi_range(0, rolls.size() - 1)], data))
		if solo and data.has("fright_min") and target.is_alive():
			events.append_array(_fright(target, _rng.randi_range(int(data["fright_min"]), int(data["fright_max"]))))
		if target.is_alive():
			events.append_array(_afflict(target, data))
		if data.has("cow"):
			for witness in alive():
				if witness != target:
					witness.defiance = maxi(0, witness.defiance - int(data["cow"]))
			events.append({"kind": "bonus", "who": null, "amount": 0, "text": "%s: the others take the hint" % data["name"]})
		events.append_array(_gasp(target, risks[index]))
	return events


## What surviving a hit that had `risk` (0 to 1) of killing them earns
## `target`: the gasp, and anything a sponsor adds to it.
func _gasp(target: Contestant, risk: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if risk <= 0.0 or not target.is_alive() or gasp_rate() <= 0.0:
		return events
	var scare := risk * gasp_rate() * (Content.HAM_GASP if target.has_trait("ham") else 1.0)
	target.gasp += scare
	_gasps += 1
	var percent := roundi(risk * 100.0)
	events.append({"kind": "gasp", "who": target, "amount": percent, "text": "%s survived a %d%% chance of dying" % [target.display_name, percent]})
	if scare >= Content.NAILBITER_GASP:
		events.append(_add_buzz("scare", target, "%s survived a scare" % target.display_name))
	events.append_array(_jackpot_buzz(target))
	if solo and risk >= Content.LEGEND_RISK:
		_count("close_calls")
		if has_quirk("daredevil"):
			var steadied := mini(2, target.max_nerve - target.nerve)
			target.nerve += steadied
			events.append({"kind": "nerve", "who": target, "amount": steadied, "text": "Daredevil: +%d NERVE" % steadied})
	# A close enough call makes them a legend for the rest of the season.
	if risk >= Content.LEGEND_RISK:
		target.legend += 1
		legends_made += 1
		events.append({"kind": "legend", "who": target, "amount": target.legend, "text": "%s is a legend now: their hits count +%d%% for the rest of the season" % [target.display_name, roundi(Content.LEGEND_BONUS * target.legend * 100.0)]})
	if sponsors.has("cola"):
		airtime += 1
		airtime_notes.append("+1 Cliffhanger Cola")
		events.append({"kind": "bonus", "who": null, "amount": 1, "text": "Cliffhanger Cola: +1 airtime"})
	return events


## Damage `card_id` could deal to `target` (x = least, y = most), after the
## room, statuses, sponsors and perks; (0, 0) for cards that don't hurt. For
## the press-your-luck preview.
func damage_range(card_id: String, target: Contestant) -> Vector2i:
	var data := _card(card_id)
	var rolls := _rolls(data, target)
	if rolls.is_empty():
		return Vector2i.ZERO
	var low := 9999
	var high := 0
	for rolled in rolls:
		var damage := _modified(rolled, target, data) if rolled > 0 else 0
		low = mini(low, damage)
		high = maxi(high, damage)
	return Vector2i(low, high)


## Every way `card_id` can land on `target`, as {chance, damage}; damage 0 is
## a miss, a dodge or a block. Empty for cards that don't hurt. Ignores
## Ogre-Shield.
func hit_outcomes(card_id: String, target: Contestant) -> Array[Dictionary]:
	var data := _card(card_id)
	var outcomes: Array[Dictionary] = []
	var rolls := _rolls(data, target)
	if rolls.is_empty():
		return outcomes
	if target.shielded or not target.can_be_hit():
		outcomes.append({"chance": 1.0, "damage": 0})
		return outcomes
	var lands := 1.0 - Content.LUCKY_DODGE_CHANCE if target.has_trait("lucky") else 1.0
	if lands < 1.0:
		outcomes.append({"chance": 1.0 - lands, "damage": 0})
	for rolled in rolls:
		outcomes.append({"chance": lands / float(rolls.size()), "damage": _modified(rolled, target, data) if rolled > 0 else 0})
	return outcomes


## Chance (0 to 1) that playing `card_id` now kills `target`: the number on
## the preview, and what the gasp bonus pays for. Ogre-Shield catches the
## first lethal hit of an episode, so while it's unused a hit-everyone card
## can only kill someone after an earlier contestant's hit was lethal.
func kill_chance(card_id: String, target: Contestant) -> float:
	if target.refuses_death() or safety_net:
		return 0.0
	var own := _lethal_chance(card_id, target)
	if own <= 0.0 or not sponsors.has("ogre") or _ogre_used:
		return own
	if str(_card(card_id)["target"]) != "all":
		return 0.0
	var none_before := 1.0
	for other in standing():
		if other == target:
			break
		none_before *= 1.0 - _lethal_chance(card_id, other)
	return own * (1.0 - none_before)


## What a gasp is paid on: the chance the hit had of killing `target` once
## it was on its way. That is kill_chance(), except for a Lucky contestant:
## the crowd gasps at the hit, not at the odds of a dodge, so being Lucky
## makes them safer without making their gasps smaller.
func gasp_chance(card_id: String, target: Contestant) -> float:
	var chance := kill_chance(card_id, target)
	return chance / (1.0 - Content.LUCKY_DODGE_CHANCE) if target.has_trait("lucky") else chance


## What the audience's patience does to `target`'s next hit: 1 for someone
## not yet hit in this room, less for each hit they have taken here.
## Overexposure was retired in the subtraction pass: always 1.
func exposure(_target: Contestant) -> float:
	return 1.0


## What playing `card_id` on `target` now would add to the episode's
## viewers, as (least, most) over everything the roll could do: the change
## in what they would pay if the episode ended there. A roll that kills is
## in there too, and can make the least a loss.
func hit_worth(card_id: String, target: Contestant) -> Vector2i:
	var now := payout(target)
	var weight := spectacle_weight(target)
	var least := 0
	var most := 0
	var first := true
	# What their death would pay, were this hit to be it.
	var shock := (1.0 if _no_fatigue else pow(Content.SHOCK_FATIGUE, deaths_before + deaths_here)) * (1.0 + death_bonus) * (Content.BELOVED_SHOCK if target.has_trait("beloved") else 1.0)
	# Surviving a roll that could have killed pays a gasp on top.
	var gasp := target.gasp
	if kill_chance(card_id, target) > 0.0:
		gasp += gasp_chance(card_id, target) * gasp_rate() * (Content.HAM_GASP if target.has_trait("ham") else 1.0)
	for outcome in hit_outcomes(card_id, target):
		var damage := int(outcome["damage"])
		var hp := maxi(0, target.hp - damage)
		if damage >= target.hp and (target.refuses_death() or safety_net):
			hp = 1
		var scared := (gasp if damage > 0 else target.gasp) >= Content.NAILBITER_GASP or deck_rule.has("full_jackpot")
		var after := Content.payout(hp, target.max_hp, target.spectacle + mini(damage, target.hp) * weight, (gasp if damage > 0 else target.gasp) + target.hype, sponsors, 1.0, scared) if hp > 0 else Content.payout(0, target.max_hp, target.spectacle + target.hp * weight, 0.0, sponsors, shock)
		if hp == 1:
			after = roundi(after * (1.0 + _brink_pay))
		least = after - now if first else mini(least, after - now)
		most = after - now if first else maxi(most, after - now)
		first = false
	return Vector2i(least, most)


## Spectacle `target` earns per point of damage right now.
func spectacle_weight(target: Contestant) -> float:
	# Only what the player builds: a spotlight from a card or the room, and a
	# legend from a risk survived. The multipliers that just happened (fame,
	# the close-up, the favourite, overexposure, perks and sponsors that only
	# multiplied) were retired in the subtraction pass.
	return (target.spotlight + room_bonus) * (1.0 + Content.LEGEND_BONUS * target.legend)


## Share a gasp adds to a contestant's payout per point of kill chance.
func gasp_rate() -> float:
	if twist_has("no_gasp"):
		return 0.0
	return Content.GASP_PER_KILL_CHANCE * (1.5 if sponsors.has("casino") else 1.0) * (1.0 + gasp_bonus) * (1.0 + _gasp_pay) * (Content.Solo.GASP_SCALE if solo else 1.0)


## Whether hits on `target` roll only the lowest or highest number.
func is_terrified(target: Contestant) -> bool:
	return target.fear or (target.has_trait("jumpy") and target.hp <= Content.NERVE_HP)


## Moves everyone to the next room: two fresh cards, bleeding and the room's
## rule take effect, contestants may act against the showrunner, and another
## desk may cut in. Returns what happened. With `hold_cut_in`, a cut-in is
## left waiting (cut_in_pending()) for the screen to play out with
## resolve_cut_in().
func next_room(hold_cut_in := false) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if is_last_room():
		return events
	if solo:
		events.append_array(_resolve_will())
	# Anyone who made a run for it and wasn't stopped is gone.
	for contestant in contestants:
		if contestant.running and contestant.is_alive():
			contestant.escaped = true
			trust += 2
			events.append({"kind": "escaped", "who": contestant, "amount": 0, "text": "%s got away" % contestant.display_name})
		contestant.running = false
	# Whoever is still here as they leave gets what the room promised.
	events.append_array(leave_room())
	room += 1
	_encounter_done = false
	var drawn := maxi(0, Content.DRAW_PER_ROOM + int(room_data().get("draw", 0)) + (1 if sponsors.has("stopwatch") else 0) + _draw_bonus + int(twist_sum("draw")))
	_draw(drawn)
	events.append({"kind": "draw", "who": null, "amount": drawn, "text": "Entering %s" % room_data()["name"]})
	events.append_array(_enter_room())
	if sponsors.has("goodcop"):
		var angriest: Contestant = null
		for contestant in alive():
			if contestant.defiance > 0 and (angriest == null or contestant.defiance > angriest.defiance):
				angriest = contestant
		if angriest != null:
			angriest.defiance -= 1
			events.append({"kind": "bonus", "who": null, "amount": 0, "text": "Good Cop Coffee Co.: %s calms down a little" % angriest.display_name})
	events.append_array(_sponsor_segment())
	events.append_array(_mutiny())
	events.append_array(_defiant_acts())
	_plan_acts()
	# A night the cameras go down: nobody's vitals in the rooms it names.
	for data in twists():
		if (data.get("blind_rooms", []) as Array).has(room) and not alive().is_empty():
			for contestant in alive():
				contestant.hidden = true
			events.append({"kind": "bonus", "who": null, "amount": 0, "text": "%s: every camera is down in here" % str(data["name"]).capitalize()})
	events.append_array(_pick_closeup())
	# The plug is for a hit you watch land, not for the walk in.
	_doomed = {}
	if not cut_in.is_empty() and int(cut_in["room"]) == room:
		var targets := cut_in_targets()
		if not targets.is_empty():
			_cut_in_target = targets[_rng.randi_range(0, targets.size() - 1)]
			if not hold_cut_in:
				events.append_array(resolve_cut_in())
	return events


# --- Another desk cuts in --------------------------------------------------------

## The room another desk will cut in on, if it is still ahead; else -1.
func cut_in_room() -> int:
	return int(cut_in["room"]) if not cut_in.is_empty() and int(cut_in["room"]) > room else -1


## Who a cut-in could land on: everyone standing, or, with the resistance's
## decoy, everyone standing who isn't nearly dead.
func cut_in_targets() -> Array[Contestant]:
	var targets := standing()
	if _cut_in_mercy:
		targets = targets.filter(func(contestant: Contestant) -> bool: return contestant.hp > Content.CUT_IN_MERCY_HP)
	return targets


## The most the coming cut-in could do to `contestant` as they stand,
## counting what its room does on the way in; 0 with no cut-in ahead.
func cut_in_worst(contestant: Contestant) -> int:
	if cut_in_room() < 0:
		return 0
	var data: Dictionary = Content.card(str(cut_in["card"]))
	var rule := room_data(cut_in_room())
	var worst := 0
	for rolled in _rolls(data, contestant, cut_in_room()):
		worst = maxi(worst, _modified(rolled, contestant, data))
	return worst + contestant.bleed + int(rule.get("enter_chill", 0)) + entry_damage(cut_in_room())


## What the coming cut-in's card rolls before anything is added to it
## (x = least, y = most), in its room.
func cut_in_range() -> Vector2i:
	if cut_in_room() < 0:
		return Vector2i.ZERO
	var data: Dictionary = Content.card(str(cut_in["card"]))
	return Vector2i(int(data["min"]), int(data["max"]) + int(room_data(cut_in_room()).get("single_max", 0)) + int(twist_sum("single_max")))


## The living contestants the coming cut-in could kill, by name.
func cut_in_risk() -> PackedStringArray:
	var names := PackedStringArray()
	for contestant in alive():
		if cut_in_could_kill(contestant):
			names.append(contestant.display_name)
	return names


## Whether the coming cut-in could kill `contestant` as they stand.
func cut_in_could_kill(contestant: Contestant) -> bool:
	if cut_in_room() < 0 or contestant.refuses_death() or (_cut_in_mercy and contestant.hp <= Content.CUT_IN_MERCY_HP):
		return false
	return cut_in_worst(contestant) >= contestant.hp


## Whether a cut-in has picked its target and is waiting to land.
func cut_in_pending() -> bool:
	return _cut_in_target != null


## The waiting cut-in, for the screen: {desk, card, target, values (what it
## could deal), risk (its chance of killing them)}.
func cut_in_preview() -> Dictionary:
	var card_id := str(cut_in["card"])
	var values: Array[int] = []
	for outcome in hit_outcomes(card_id, _cut_in_target):
		if not values.has(int(outcome["damage"])):
			values.append(int(outcome["damage"]))
	return {"desk": int(cut_in["desk"]), "card": card_id, "target": _cut_in_target, "values": values, "risk": kill_chance(card_id, _cut_in_target)}


## Lands the waiting cut-in: a roll you didn't choose. It pays you like any
## other hit, gasp included. Returns what happened.
func resolve_cut_in() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if _cut_in_target == null:
		return events
	_doomed = {}
	var target := _cut_in_target
	_cut_in_target = null
	var card_id := str(cut_in["card"])
	var data := _card(card_id)
	var risk := gasp_chance(card_id, target)
	events.append({"kind": "cutin", "who": target, "amount": int(cut_in["desk"]), "text": "Desk %02d cuts in: %s on %s" % [int(cut_in["desk"]), data["name"], target.display_name]})
	var rolls := _rolls(data, target)
	events.append_array(_hit(target, rolls[_rng.randi_range(0, rolls.size() - 1)], data))
	events.append_array(_gasp(target, risk))
	return events


# --- The kill switch -----------------------------------------------------------------

## The small print beside the airtime: what has changed it this room, and
## whether the kill switch is armed.
func desk_notes() -> PackedStringArray:
	var notes := airtime_notes.duplicate()
	if plugs_left > 0:
		notes.append("Kill switch armed")
	return notes


## Who is about to die on air from the action just taken, if the plug can
## still be pulled on it; else null.
func plug_victim() -> Contestant:
	return _doomed.get("target") if not _doomed.is_empty() else null


## Lets the death just dealt air: the plug stays where it is.
func let_it_air() -> void:
	_doomed = {}


## Pulls the plug on the death the last action dealt (plug_victim()): the
## power to the floor is cut and the hit never lands. They keep the HP they
## had, the hit earns nothing, nobody saw anyone die, and the contestants
## give Content.PLUG_TRUST for it. The episode will lose
## Content.PLUG_DEAD_AIR of its viewers to dead air (see dead_air_factor()).
## `events` are what the action returned: they come back with the lethal
## hit, the death and the grief taken out and a "plug" event in their place.
func pull_plug(events: Array[Dictionary]) -> Array[Dictionary]:
	var target := plug_victim()
	if target == null:
		return events
	var undo := _doomed
	_doomed = {}
	plugs_left -= 1
	plugs_pulled += 1
	trust += Content.PLUG_TRUST
	target.hp += int(undo["damage"])
	target.spectacle = maxf(0.0, target.spectacle - float(undo["earned"]))
	target.last_hit = float(undo["last_hit"])
	target.hits_here = int(undo["hits_here"])
	target.shock_scale = 1.0
	if not undo["hurt"]:
		_hurt.erase(target)
	_biggest_hit = int(undo["biggest"])
	deaths_here -= 1
	for witness: Contestant in undo["witnesses"]:
		witness.defiance = maxi(0, witness.defiance - int(undo["grief"]))
	var out: Array[Dictionary] = []
	var replaced := false
	for event in events:
		if not (undo["events"] as Array).any(func(gone: Dictionary) -> bool: return is_same(gone, event)):
			out.append(event)
		elif not replaced:
			replaced = true
			out.append({"kind": "plug", "who": target, "amount": 0, "text": "Plug pulled: %s is spared. Dead air: -%d%% viewers" % [target.display_name, roundi(Content.PLUG_DEAD_AIR * 100.0)]})
	return out


## The share of the episode's viewers left after the dead air of every plug
## pulled: 1 if none was.
func dead_air_factor() -> float:
	return pow(1.0 - Content.PLUG_DEAD_AIR, plugs_pulled)


## How well known a contestant is to the audience: the episodes they have
## survived, and more if they are this episode's favourite.
func popularity(contestant: Contestant) -> int:
	return contestant.fame + (Content.FAVOURITE_POPULARITY if contestant == favourite else 0)


## A contestant's chance of being borrowed for a sponsor's segment on the
## way into a room: 0 with no sponsor to borrow them.
func segment_chance(contestant: Contestant) -> float:
	if sponsors.is_empty() or solo:
		return 0.0
	return minf(Content.MAX_SEGMENT_CHANCE, Content.SEGMENT_CHANCE * popularity(contestant))


## A sponsor may borrow one popular contestant for a segment: they are off
## the floor for this room, so nothing can be aimed at them, and the sponsor
## pays for the time. Never in the last room, and one contestant at most:
## the most popular is asked first.
func _sponsor_segment() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if sponsors.is_empty() or is_last_room():
		return events
	var wanted := alive()
	wanted.sort_custom(func(first: Contestant, second: Contestant) -> bool: return popularity(first) > popularity(second))
	for contestant in wanted:
		if _rng.randf() >= segment_chance(contestant):
			continue
		contestant.on_segment = true
		budget_bonus += Content.SEGMENT_PAY
		var sponsor := str(Content.SPONSORS[sponsors[_rng.randi_range(0, sponsors.size() - 1)]]["name"])
		events.append({"kind": "segment", "who": contestant, "amount": Content.SEGMENT_PAY, "text": "%s is filming a segment for %s: off limits this room. +$%d" % [contestant.display_name, sponsor, Content.SEGMENT_PAY]})
		break
	return events


## The group's defiance, added up.
func unrest() -> int:
	var total := 0
	for contestant in alive():
		total += contestant.defiance
	return total


## Which of Content.UNREST_LEVELS the group's unrest has reached (0 is calm).
func unrest_level() -> int:
	var level := 0
	for index in range(Content.UNREST_LEVELS.size()):
		if unrest() >= Content.UNREST_LEVELS[index]:
			level = index
	return level


## A contestant's chance of acting against the show on entering a room.
func act_chance(contestant: Contestant) -> float:
	if contestant.defiance < Content.DEFIANCE_TO_ACT:
		return 0.0
	return minf(Content.MAX_ACT_CHANCE, Content.DEFIANCE_ACT_CHANCE * contestant.defiance)


## Final tally: each contestant's state, spectacle, multiplier and viewers,
## plus "bonus" (sponsor money on top), "encounters" (viewers picked up in
## corridors), "head_start" (viewers who were watching before it began),
## "unrest_bonus", "mutiny" and "fan_club" (what those sponsors paid),
## "order_factor" (what an executive order kept of it all),
## "favourite_factor", "dead_air_factor" (what pulling the plug kept) and
## the "total".
func results() -> Dictionary:
	var rows: Array[Dictionary] = []
	var total := 0
	var everyone: Array[Contestant] = contestants.duplicate()
	everyone.append_array(fallen)
	for contestant in everyone:
		var multiplier := Content.shock_multiplier(sponsors) * contestant.shock_scale
		var label := "DIED ON AIR"
		if contestant.escaped:
			multiplier = _escape_pay
			label = "ESCAPED"
		elif contestant.is_alive():
			multiplier = Content.close_call_multiplier(contestant.hp, contestant.max_hp, sponsors, nailbiter(contestant))
			label = Content.close_call_label(multiplier) if contestant.hp != 1 or nailbiter(contestant) else "SAFELY AT 1 HP"
		if solo and contestant.is_alive() and nerve_factor(contestant) > 1.0:
			label += "  ·  ON HIS LAST NERVE x%s" % VitalsPanel.number(nerve_factor(contestant))
		var viewers := payout(contestant)
		total += viewers
		rows.append({"nerve": nerve_factor(contestant), "contestant": contestant, "brink": brink_factor(contestant), "spectacle": contestant.spectacle, "multiplier": multiplier, "gasp": contestant.gasp if contestant.is_alive() else 0.0, "hype": contestant.hype if contestant.is_alive() else 0.0, "label": label, "viewers": viewers})
	var bonus := 0
	if sponsors.has("packed") and deaths_here == 0 and alive().size() == contestants.size():
		bonus = roundi(total * 0.25)
	var unrest_bonus := roundi(total * Content.RIOT_PER_UNREST * unrest()) if sponsors.has("riot") else 0
	var fan_club := 0
	if sponsors.has("fanclub"):
		for contestant in alive():
			if contestant.is_star():
				fan_club += Content.FAN_CLUB_VIEWERS
	var factor := order_factor() * favourite_factor() * dead_air_factor() * buzz
	return {"rows": rows, "bonus": bonus, "encounters": bonus_viewers, "head_start": head_start, "unrest_bonus": unrest_bonus, "mutiny": mutiny_viewers, "fan_club": fan_club, "order_factor": order_factor(), "favourite_factor": favourite_factor(), "dead_air_factor": dead_air_factor(), "buzz": buzz, "buzz_start": buzz_start, "buzz_moments": buzz_moments.duplicate(), "total": roundi((total + bonus + bonus_viewers + head_start + unrest_bonus + mutiny_viewers + fan_club) * factor)}


## Whether the sponsor's demand is met as things stand (false with no demand).
func demand_met() -> bool:
	match demand:
		"noheal":
			return _heals_played == 0
		"closeup":
			return alive().any(func(contestant: Contestant) -> bool: return contestant.hp == 1)
		"clean":
			return deaths_here == 0
		"bighit":
			return _biggest_hit >= 8
		"everyone":
			return contestants.all(func(contestant: Contestant) -> bool: return _hurt.has(contestant))
		"calm":
			return not _mutinied
		"gasp":
			return _gasps > 0
		"busy":
			return _cards_played >= 10
		"bloody":
			return _made_bleed
	return false


## What meeting the demand pays into the budget, or 0 with no demand.
func demand_pays() -> int:
	return int(Content.DEMANDS[demand]["pays"]) if not demand.is_empty() else 0


## The share of the episode's viewers left once the audience has had its
## say: 1 unless their favourite is dead.
func favourite_factor() -> float:
	return 1.0 - Content.FAVOURITE_PENALTY if favourite != null and favourite.hp <= 0 else 1.0


## The share of the episode's viewers an executive order lets you keep: 1
## unless the order has been broken.
func order_factor() -> float:
	var data := order_data()
	var broken := data.has("need_death") and deaths_here == 0
	if data.has("need_all_hurt"):
		broken = not contestants.all(func(contestant: Contestant) -> bool: return _hurt.has(contestant))
	if data.has("protect"):
		for contestant in contestants + fallen:
			if contestant.protected and contestant.hp <= 0:
				broken = true
	var factor := 1.0 - float(data["penalty"]) * _order_penalty if broken else 1.0
	# A finale the insurers are watching: every death costs a share.
	return factor * pow(1.0 - twist_sum("death_cost") * _order_penalty, deaths_here)


## Viewers `contestant` would bring in if the episode ended now. Someone who
## escaped pays for what was done to them, with no close call on top.
func payout(contestant: Contestant) -> int:
	if contestant.escaped:
		return roundi(contestant.spectacle * _escape_pay * Content.VIEWERS_PER_SPECTACLE)
	var viewers := Content.payout(contestant.hp, contestant.max_hp, contestant.spectacle, contestant.gasp + contestant.hype, sponsors, contestant.shock_scale, nailbiter(contestant))
	return roundi(viewers * brink_factor(contestant) * nerve_factor(contestant))


## What his nerve's edge multiplies his payout by: 1 for anyone not in the
## One-Man Show, or not alive.
func nerve_factor(contestant: Contestant) -> float:
	return Content.Solo.nerve_edge(contestant.nerve) if solo and contestant.is_alive() else 1.0


## Whether `contestant` at 1 HP pays the full jackpot: after a scare
## (Contestant.nailbiter), or always with the Surgeon's Kit.
func nailbiter(contestant: Contestant) -> bool:
	return contestant.nailbiter() or deck_rule.has("full_jackpot")


## What a contestant's payout is multiplied by for sitting at exactly 1 HP
## with the Desk tree's Money Shot: 1 for anyone else.
func brink_factor(contestant: Contestant) -> float:
	return 1.0 + _brink_pay if contestant.is_alive() and contestant.hp == 1 else 1.0


## Sets the room up: airtime, the room's bonuses, statuses that last a room,
## then bleeding and whatever the room does to people on the way in.
func _enter_room() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var rule := room_data()
	room_bonus = float(rule.get("room_bonus", 0.0))
	gasp_bonus = float(rule.get("gasp_bonus", 0.0))
	death_bonus = float(rule.get("death_bonus", 0.0))
	airtime_notes.clear()
	safety_net = false
	airtime = Content.AIRTIME_PER_ROOM
	if sponsors.has("intern"):
		_shift_airtime(1, "Unpaid Intern")
	if sponsors.has("earlybird") and (room == 0 or is_last_room()):
		_shift_airtime(1, "Early Bird")
	if room == 0:
		_shift_airtime(_first_airtime, "cold open")
	if is_last_room():
		_shift_airtime(_last_airtime, "big finish")
	_shift_airtime(int(rule.get("airtime", 0)), str(rule["name"]).capitalize())
	for data in twists():
		_shift_airtime(int(data.get("airtime", 0)), str(data["name"]).capitalize())
	_shift_airtime(_format_airtime, _format_name)
	_shift_airtime(_airtime_shift, "the corridor")
	airtime = maxi(1, airtime)
	_airtime_shift = 0
	for contestant in contestants:
		contestant.spotlight = 1.0
		contestant.hits_here = 0
		contestant.fear = false
		contestant.fainted = false
		contestant.hidden = false
		contestant.on_segment = false
	if solo:
		_hurt_here = false
		_dared_here = false
		_settled_here = false
		_thick_used = false
		intent = ""
		_set_intent()
		events.append_array(_banana())
	for promised: Contestant in _next_spotlight:
		if promised.is_alive():
			promised.spotlight += float(_next_spotlight[promised])
			events.append({"kind": "bonus", "who": promised, "amount": 0, "text": "%s is in the spotlight" % promised.display_name})
	_next_spotlight.clear()
	for contestant in alive():
		if contestant.bleed > 0:
			events.append_array(_wound(contestant, contestant.bleed, "bleed", 3.0 if sponsors.has("carpet") else 1.0))
	for contestant in alive():
		if entry_damage() > 0:
			events.append_array(_wound(contestant, entry_damage(), "hit"))
		if not contestant.is_alive():
			continue
		if rule.has("enter_heal"):
			var healed := mini(contestant.max_hp - contestant.hp, int(rule["enter_heal"]))
			contestant.hp += healed
			if healed > 0:
				events.append({"kind": "heal", "who": contestant, "amount": healed, "text": "+%d HP" % healed})
		if rule.has("enter_wet") or (room == 0 and deck_rule.has("soak_first")):
			contestant.wet = true
		if rule.has("enter_fear") or twist_has("fear"):
			contestant.fear = true
			if solo and rule.has("enter_fear"):
				events.append_array(_fright(contestant, Content.Solo.DARK_NERVE + (1 if has_quirk("afraid_dark") else 0)))
		if rule.has("enter_chill"):
			contestant.chill += int(rule["enter_chill"])
		if rule.has("enter_calm"):
			contestant.defiance = maxi(0, contestant.defiance - int(rule["enter_calm"]))
	var weakest := _weakest()
	var strongest: Contestant = null
	for contestant in alive():
		if strongest == null or contestant.hp > strongest.hp:
			strongest = contestant
	if rule.has("spotlight_highest") and strongest != null:
		strongest.spotlight += 1.0
		events.append({"kind": "bonus", "who": strongest, "amount": 0, "text": "%s is in the spotlight" % strongest.display_name})
	if rule.has("spotlight_lowest") and weakest != null:
		weakest.spotlight += 1.0
		events.append({"kind": "bonus", "who": weakest, "amount": 0, "text": "%s is in the spotlight" % weakest.display_name})
	_roll_threat()
	return events


# --- Rooms that act ------------------------------------------------------------------

## The room's threat, as the group walks in: a threat for "one" picks its
## victim now, and says so.
func _roll_threat() -> void:
	threat = {}
	var data: Dictionary = room_data().get("threat", {})
	var people := standing()
	if not _threats or data.is_empty() or people.is_empty():
		return
	threat = data.duplicate()
	if str(data["who"]) == "one":
		threat["target"] = people[_rng.randi_range(0, people.size() - 1)]


## Whether the room still has something waiting for the group as it leaves.
func threat_waiting() -> bool:
	return not threat_targets().is_empty()


## Who the room's threat would land on if the group left now: the one it
## picked, everyone, or whoever is healthiest or weakest at that moment.
func threat_targets() -> Array[Contestant]:
	var out: Array[Contestant] = []
	if threat.is_empty():
		return out
	var people := alive()
	match str(threat["who"]):
		"one":
			var named: Contestant = threat.get("target")
			if named != null and people.has(named):
				out.append(named)
		"all":
			out = people
		"healthiest", "weakest":
			var pick: Contestant = null
			for contestant in people:
				if pick == null or (contestant.hp > pick.hp if str(threat["who"]) == "healthiest" else contestant.hp < pick.hp):
					pick = contestant
			if pick != null:
				out.append(pick)
	return out


## The health the room's threat would take off `contestant` if the group
## left now. In the One-Man Show a room's threat frightens him instead (see
## threat_fright()).
func threat_damage(contestant: Contestant) -> int:
	return int(threat["damage"]) if not solo and threat_targets().has(contestant) else 0


## The nerve the room's threat would take off him if he left now: the
## One-Man Show's rooms go for his nerve, not his body.
func threat_fright(contestant: Contestant) -> int:
	return int(threat["damage"]) if solo and threat_targets().has(contestant) else 0


## The threat in a few words: "THE PENDULUM: 3 to the healthiest as you
## leave". "" for none.
func threat_text() -> String:
	if threat.is_empty():
		return ""
	var whom := "everyone"
	match str(threat["who"]):
		"one":
			var named: Contestant = threat.get("target")
			whom = named.display_name if named != null else "nobody"
		"healthiest":
			whom = "whoever is healthiest"
		"weakest":
			whom = "whoever is weakest"
	var when := "as you wrap" if is_last_room() else "as you leave"
	if solo:
		return "%s: %d of his nerve %s" % [threat["name"], int(threat["damage"]), when]
	return "%s: %d to %s %s" % [threat["name"], int(threat["damage"]), whom, when]


## The group leaves the room, and the room does what it said it would: the
## damage lands like a hit (it pays, and it can kill). Returns what
## happened. Called by next_room() and by Season.end_episode() if nobody
## has yet; calling it again does nothing.
func leave_room() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var data := threat
	var targets := threat_targets()
	threat = {}
	if targets.is_empty():
		return events
	events.append({"kind": "threat", "who": null, "amount": int(data["damage"]), "text": str(data["name"])})
	for target in targets:
		events.append_array(_fright(target, int(data["damage"])) if solo else _wound(target, int(data["damage"]), "hit"))
	# It was on the monitor all along: there's no plug to pull on it.
	_doomed = {}
	return events


## The cameras settle on someone for the room: anyone still standing, and
## not whoever had the last room's close-up if there is anyone else.
func _pick_closeup() -> Array[Dictionary]:
	var last := closeup
	closeup = null
	if not _closeups or room < _closeup_from or twist_has("no_closeup"):
		return []
	var open := alive().filter(func(contestant: Contestant) -> bool: return not contestant.on_segment and not contestant.hidden)
	if open.size() > 1:
		open.erase(last)
	if open.is_empty():
		return []
	closeup = open[_rng.randi_range(0, open.size() - 1)]
	return [{"kind": "closeup", "who": closeup, "amount": 0, "text": "The cameras close in on %s" % closeup.display_name}]


## Changes this room's airtime and notes why, for the desk to show.
func _shift_airtime(amount: int, why: String) -> void:
	if amount == 0:
		return
	airtime = maxi(0, airtime + amount)
	airtime_notes.append("%s%d %s" % ["+" if amount > 0 else "", amount, why])


## The raw numbers `data` can roll against `target`, each equally likely,
## in the current room or in `room_index`. Empty for cards that don't hurt;
## a 0 is a miss.
func _rolls(data: Dictionary, target: Contestant, room_index := -1) -> Array[int]:
	var rolls: Array[int] = []
	if data.has("half"):
		rolls.append(floori(target.hp / 2.0))
	elif data.has("finish"):
		rolls.append(target.hp - 1 if target.hp > 1 and target.hp <= int(data["finish"]) else 0)
	elif data.has("brink"):
		# Ten rolls: so many leave them at exactly 1 HP, the rest take it all.
		var spared := clampi(roundi(float(data["brink"]) * 10.0), 0, 10)
		for roll in range(10):
			rolls.append(target.hp - 1 if roll < spared else target.hp)
	elif data.has("per_bleed"):
		rolls.append(target.bleed * int(data["per_bleed"]))
	elif data.has("coin"):
		rolls.append(0)
		rolls.append(int(data["coin"]))
	elif data.has("min"):
		var low := int(data["min"])
		var high := int(data["max"])
		if str(data["target"]) == "one":
			high += int(room_data(room_index).get("single_max", 0)) + int(twist_sum("single_max"))
		if low != high and (data.has("extremes") or is_terrified(target)):
			rolls.append(low)
			rolls.append(high)
		else:
			for rolled in range(low, high + 1):
				rolls.append(rolled)
	return rolls


## A roll after chill, sponsors, perks and water. A hit always does at least
## 1. "half" cards ignore all of it.
func _modified(rolled: int, target: Contestant, data: Dictionary) -> int:
	if data.has("half") or data.has("finish") or data.has("brink"):
		return rolled
	var damage := rolled + target.chill + int(data.get("plus", 0)) + (1 if sponsors.has("splat") else 0) + (1 if solo and has_quirk("glass_jaw") else 0)
	if str(data["target"]) == "all":
		damage += (1 if sponsors.has("megaphone") else 0) + int(room_data().get("all_bonus", 0))
	if data.has("shock"):
		damage += (2 if sponsors.has("batteries") else 0) + (Content.CONDUCTIVE_EXTRA if target.has_trait("conductive") else 0)
	# Someone Fragile in a crash helmet is both: it comes out even.
	if target.has_trait("tough"):
		damage -= 1
	if target.has_trait("fragile"):
		damage += 1
	damage = maxi(1, damage)
	if target.has_trait("brittle") and damage >= Content.BRITTLE_FROM:
		damage += Content.BRITTLE_EXTRA
	if data.has("shock") and target.wet:
		damage *= 2
	# An insured hit never takes the last point.
	return mini(damage, maxi(0, target.hp - 1)) if data.has("insured") else damage


## Chance one hit from `card_id` would take `target` to 0, before Ogre-Shield.
func _lethal_chance(card_id: String, target: Contestant) -> float:
	var chance := 0.0
	for outcome in hit_outcomes(card_id, target):
		if int(outcome["damage"]) >= target.hp:
			chance += float(outcome["chance"])
	return chance


## Lands one rolled hit from the card `data`: misses, blocks and dodges first,
## then the damage.
func _hit(target: Contestant, rolled: int, data: Dictionary) -> Array[Dictionary]:
	if not target.is_alive():
		return []
	if rolled <= 0:
		return [{"kind": "dodge", "who": target, "amount": 0, "text": "%s: nothing happens. The audience boos." % data["name"]}]
	if target.shielded:
		target.shielded = false
		return [{"kind": "blocked", "who": target, "amount": 0, "text": "Shielded by a fellow contestant!"}]
	if target.has_trait("lucky") and (_rigged_dodge or _rng.randf() < Content.LUCKY_DODGE_CHANCE):
		_rigged_dodge = false
		# The crowd loves a near miss: part of the hit counts anyway.
		target.spectacle += _modified(rolled, target, data) * Content.LUCKY_DODGE_SPECTACLE * spectacle_weight(target)
		return [{"kind": "dodge", "who": target, "amount": 0, "text": "Dodged! (Lucky) The crowd loved it."}]
	var damage := _modified(rolled, target, data)
	if damage <= 0:
		return [{"kind": "dodge", "who": target, "amount": 0, "text": "%s: nothing left to take. The audience boos." % data["name"]}]
	var payoff := _payoff(target, data)
	if not data.has("half") and not data.has("finish") and not data.has("brink"):
		target.chill = 0
	if data.has("shock"):
		target.wet = false
	# Hi-Lo Bookmakers pay out on a card's top roll, if it has more than one.
	var rolls := _rolls(data, target)
	var top_roll := sponsors.has("bookies") and rolls.size() > 1 and rolled == int(rolls.max())
	var events := _wound(target, damage, "hit", 2.0 if top_roll else 1.0)
	# The crowd cheers a set-up paid off, not a body.
	if not payoff.is_empty() and target.is_alive():
		target.primed.erase(payoff)
		events.append(_add_buzz("payoff", target, str(PAYOFFS[payoff]) % target.display_name))
	return events


## The set-up from the hand (Contestant.primed) that the hit `data` on
## `target` is about to pay off, or "".
func _payoff(target: Contestant, data: Dictionary) -> String:
	if data.has("shock") and target.wet and target.primed.has("wet"):
		return "wet"
	if target.chill > 0 and target.primed.has("chill") and not data.has("half") and not data.has("finish") and not data.has("brink"):
		return "chill"
	if data.has("per_bleed") and target.bleed > 0 and target.primed.has("bleed"):
		return "bleed"
	if target.primed.has("fear") and is_terrified(target) and data.has("min") and int(data["min"]) != int(data["max"]):
		return "fear"
	return ""


## Adds one `kind` of moment (Content.BUZZ) to the buzz, for `who`, and
## returns the event that says so.
func _add_buzz(kind: String, who: Contestant, why: String) -> Dictionary:
	var share := float(Content.BUZZ[kind])
	buzz += share
	buzz_moments[kind] = int(buzz_moments.get(kind, 0)) + 1
	return {"kind": "buzz", "who": who, "amount": roundi(share * 100.0), "text": "%s: buzz +%d%%, now x%s" % [why, roundi(share * 100.0), String.num(buzz, 2)]}


## The first time a scared contestant is left at exactly 1 HP tonight, the
## buzz takes the jackpot's share.
func _jackpot_buzz(target: Contestant) -> Array[Dictionary]:
	if not target.is_alive() or target.hp != 1 or target.jackpot_buzzed or not nailbiter(target):
		return []
	target.jackpot_buzzed = true
	return [_add_buzz("jackpot", target, "%s at 1 HP after a scare" % target.display_name)]


## Takes `damage` off `target` as an event of `kind` ("hit" or "bleed"),
## with everything that follows: Ogre-Shield, death, fainting, a card for
## landing on 1 HP. `weight` scales the spectacle it earns.
func _wound(target: Contestant, damage: int, kind: String, weight := 1.0) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if damage >= target.hp and target.lucky_save:
		target.lucky_save = false
		damage = target.hp - 1
		events.append({"kind": "saved", "who": target, "amount": 0, "text": "%s gets lucky: left at 1 HP" % target.display_name})
	elif damage >= target.hp and target.refuses_death():
		target.dug_in = true
		damage = target.hp - 1
		events.append({"kind": "saved", "who": target, "amount": 0, "text": "%s is too stubborn to die: left at 1 HP" % target.display_name})
	elif damage >= target.hp and sponsors.has("ogre") and not _ogre_used:
		_ogre_used = true
		damage = target.hp - 1
		events.append({"kind": "saved", "who": target, "amount": 0, "text": "Ogre-Shield Insurance: left at 1 HP"})
	elif damage >= target.hp and safety_net and kind == "hit":
		damage = target.hp - 1
		events.append({"kind": "saved", "who": target, "amount": 0, "text": "Nothing can go wrong: left at 1 HP"})
	elif damage >= target.hp and kind == "bleed" and deck_rule.has("bleed_mercy"):
		damage = target.hp - 1
		events.append({"kind": "saved", "who": target, "amount": 0, "text": "The slow burn: %s stops bleeding at 1 HP" % target.display_name})
	if damage <= 0:
		return events
	# What this hit changes, in case the plug is pulled on it.
	var undo := {"target": target, "damage": damage, "last_hit": target.last_hit, "hurt": _hurt.has(target), "biggest": _biggest_hit, "witnesses": [], "events": []}
	var earned := damage * spectacle_weight(target) * weight
	undo["earned"] = earned
	undo["hits_here"] = target.hits_here
	target.spectacle += earned
	if kind == "hit":
		target.last_hit = earned
		target.hits_here += 1
	target.hp -= damage
	_hurt[target] = true
	_hurt_here = true
	if kind == "hit":
		_biggest_hit = maxi(_biggest_hit, damage)
	var wounded := {"kind": kind, "who": target, "amount": damage, "text": "-%d" % damage}
	events.append(wounded)
	if not target.is_alive():
		var beloved := target.has_trait("beloved")
		target.shock_scale = (1.0 if _no_fatigue else pow(Content.SHOCK_FATIGUE, deaths_before + deaths_here)) * (1.0 + death_bonus) * (Content.BELOVED_SHOCK if beloved else 1.0)
		deaths_here += 1
		_dead.append(target)
		if solo:
			tally["killing_hit"] = damage
		events.append({"kind": "death", "who": target, "amount": 0, "text": "%s has died on live TV" % target.display_name})
		undo["grief"] = Content.BELOVED_GRIEF if beloved else 1
		# Everyone else saw it.
		if not alive().is_empty():
			for witness in alive():
				var before := witness.defiance
				witness.defiance += int(undo["grief"])
				if witness.defiance > before:
					undo["witnesses"].append(witness)
			events.append({"kind": "unrest", "who": null, "amount": 1, "text": "The group watched %s die. Everyone's defiance rises." % target.display_name})
		# A hit you're watching land can still be stopped, once an episode.
		if kind == "hit" and plugs_left > 0 and _doomed.is_empty():
			undo["events"] = [wounded] + events.slice(events.find(wounded) + 1)
			_doomed = undo
		return events
	if kind != "hit":
		return events
	if target.running:
		target.running = false
		events.append({"kind": "status", "who": target, "amount": 0, "text": "CAUGHT"})
		# He knows who stopped him.
		if solo:
			intent = "none"
			_count("caught")
			events.append_array(_move_trust(-Content.Solo.CAUGHT_TRUST))
	if target.hp == 1 and sponsors.has("ruler"):
		_draw(1)
		events.append({"kind": "draw", "who": null, "amount": 1, "text": "Measure Twice Tape Co.: drew a card"})
	events.append_array(_jackpot_buzz(target))
	if target.has_trait("fainter") and not target.has_fainted and target.hp <= Content.FAINT_HP:
		target.fainted = true
		target.has_fainted = true
		events.append({"kind": "faint", "who": target, "amount": 0, "text": "%s has fainted" % target.display_name})
	return events


func _heal(target: Contestant, amount: int) -> Array[Dictionary]:
	var healed := mini(target.max_hp - target.hp, amount + (Content.PHARMA_HEAL if sponsors.has("pharma") else 0))
	target.hp += healed
	target.bleed = 0
	if sponsors.has("plasters"):
		target.spectacle += healed * 0.5 * spectacle_weight(target)
	return [{"kind": "heal", "who": target, "amount": healed, "text": "+%d HP" % healed}]


## Puts the card's statuses on a living target.
func _afflict(target: Contestant, data: Dictionary) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	for setup: String in ["chill", "wet", "bleed", "fear"]:
		if data.has(setup) and not target.primed.has(setup):
			target.primed.append(setup)
	if data.has("chill"):
		target.chill += int(data["chill"])
		events.append({"kind": "status", "who": target, "amount": 0, "text": "CHILLED"})
	if data.has("bleed"):
		_made_bleed = true
		target.bleed += int(data["bleed"])
		events.append({"kind": "status", "who": target, "amount": 0, "text": "BLEEDING"})
	if data.has("wet"):
		target.wet = true
		events.append({"kind": "status", "who": target, "amount": 0, "text": "WET"})
	if data.has("fear"):
		target.fear = true
		events.append({"kind": "status", "who": target, "amount": 0, "text": "TERRIFIED"})
	return events


## The living contestant with the least health, or null.
func _weakest() -> Contestant:
	var weakest: Contestant = null
	for contestant in alive():
		if weakest == null or contestant.hp < weakest.hp:
			weakest = contestant
	return weakest


## When unrest reaches its last level the group mutinies, once an episode:
## they strike (2 less airtime), cover every camera, or barricade the hazard
## bay (2 cards lost). It lets off steam: everyone's defiance drops.
func _mutiny() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if _mutinied or unrest() < Content.UNREST_LEVELS[Content.UNREST_LEVELS.size() - 1]:
		return events
	_mutinied = true
	var text := ""
	match Content.MUTINIES[_rng.randi_range(0, Content.MUTINIES.size() - 1)]:
		"strike":
			_shift_airtime(-2, "strike")
			text = "The group is on strike: 2 less airtime in this room"
		"blackout":
			for contestant in alive():
				contestant.hidden = true
			text = "They have covered every camera: no vitals in this room"
		"barricade":
			for lost in range(mini(2, hand.size())):
				discard_pile.append(hand.pop_at(_rng.randi_range(0, hand.size() - 1)))
			text = "They have barricaded the hazard bay: 2 cards lost"
	for contestant in alive():
		contestant.defiance = maxi(0, contestant.defiance - Content.MUTINY_RELIEF)
	if sponsors.has("ppv"):
		mutiny_viewers += Content.PPV_VIEWERS
		text += ". Pay-Per-View Uprisings: +%d viewers" % Content.PPV_VIEWERS
	events.append({"kind": "mutiny", "who": null, "amount": 0, "text": text})
	return events


## Each contestant with enough defiance may do one thing against the show.
## What each defiant contestant means to do on the way into the next room:
## whether they'll act (act_chance()) and what (from how far it has gone: a
## sulk, a stolen mic, a run for the door), decided as this room opens and
## shown on their monitor, so it can be seen coming and headed off. None
## from the last room: there is no next one.
func _plan_acts() -> void:
	for contestant in contestants:
		contestant.plan = ""
	if is_last_room() and room > 0:
		return
	for rebel in alive():
		if _rng.randf() >= act_chance(rebel):
			continue
		var acts: Array = Content.defiance_tier(rebel.defiance)["acts"]
		rebel.plan = str(acts[_rng.randi_range(0, acts.size() - 1)])


func _defiant_acts() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	for rebel in alive():
		var act := rebel.plan
		rebel.plan = ""
		# Talked down since they planned it, or off on a sponsor's segment:
		# nothing happens.
		if act.is_empty() or rebel.on_segment or act_chance(rebel) <= 0.0:
			continue
		# Nobody runs from the last room: they turn on the others instead.
		if act == "run" and is_last_room():
			act = "incite"
		# With friends in the green room, nobody goes after the showrunner.
		if _friendly_acts and ["sulk", "sabotage", "mic", "camera", "wreck"].has(act):
			act = "rally"
		match act:
			"sabotage":
				if not hand.is_empty():
					var lost: String = hand.pop_at(_rng.randi_range(0, hand.size() - 1))
					discard_pile.append(lost)
					events.append({"kind": "sabotage", "who": rebel, "amount": 0, "text": "%s sabotaged your %s" % [rebel.display_name, Content.card(lost)["name"]]})
			"shield":
				var others: Array[Contestant] = alive().filter(func(other: Contestant) -> bool: return other != rebel and not other.shielded)
				if not others.is_empty():
					var protected: Contestant = others[_rng.randi_range(0, others.size() - 1)]
					protected.shielded = true
					events.append({"kind": "shield", "who": protected, "amount": 0, "text": "%s is shielding %s" % [rebel.display_name, protected.display_name]})
			"rally":
				for other in alive():
					other.hp = mini(other.max_hp, other.hp + 2)
				events.append({"kind": "rally", "who": rebel, "amount": 2, "text": "%s rallied the group: everyone heals 2" % rebel.display_name})
			"mic":
				_shift_airtime(-1, "mic stolen")
				events.append({"kind": "sabotage", "who": rebel, "amount": 0, "text": "%s stole the mic: 1 less airtime in this room" % rebel.display_name})
			"camera":
				var living := alive()
				var unseen: Contestant = living[_rng.randi_range(0, living.size() - 1)]
				unseen.hidden = true
				events.append({"kind": "camera", "who": unseen, "amount": 0, "text": "%s covered the camera on %s" % [rebel.display_name, unseen.display_name]})
			"sulk":
				rebel.spotlight = maxf(0.0, rebel.spotlight - Content.SULK_PENALTY)
				events.append({"kind": "sulk", "who": rebel, "amount": 0, "text": "%s is sulking: their hits count %d%% less in this room" % [rebel.display_name, roundi(Content.SULK_PENALTY * 100.0)]})
			"incite":
				for other in alive():
					if other != rebel:
						other.defiance += 1
				events.append({"kind": "incite", "who": rebel, "amount": 1, "text": "%s is stirring up the others: everyone else's defiance rises by 1" % rebel.display_name})
			"wreck":
				var wrecked := PackedStringArray()
				for lost in range(mini(2, hand.size())):
					var card_id: String = hand.pop_at(_rng.randi_range(0, hand.size() - 1))
					discard_pile.append(card_id)
					wrecked.append(str(Content.card(card_id)["name"]))
				if not wrecked.is_empty():
					events.append({"kind": "sabotage", "who": rebel, "amount": 0, "text": "%s wrecked the hazard bay: %s lost" % [rebel.display_name, " and ".join(wrecked)]})
			"run":
				rebel.running = true
				events.append({"kind": "run", "who": rebel, "amount": 0, "text": "%s is making a run for it: land a hit on them in this room, or they're gone" % rebel.display_name})
	return events


# --- Encounters ------------------------------------------------------------------

## The encounter waiting in the corridor out of this room, or "" if there is
## none or it has been dealt with. Before the last room of a season's last
## episode, a defiant star's showdown takes the corridor.
func pending_encounter() -> String:
	if _encounter_done or is_last_room():
		return ""
	if showdown and room == room_count() - 2 and showdown_star() != null:
		return Content.SHOWDOWN
	return str(encounters.get(room, ""))


## Who would call the showdown: the angriest living star with enough
## defiance to act, or null.
func showdown_star() -> Contestant:
	var star: Contestant = null
	for contestant in alive():
		if contestant.is_star() and contestant.defiance >= Content.SHOWDOWN_DEFIANCE and (star == null or contestant.defiance > star.defiance):
			star = contestant
	return star


## The contestant the pending encounter is about, or null.
func encounter_subject() -> Contestant:
	return showdown_star() if pending_encounter() == Content.SHOWDOWN else null


## The pending encounter's name and story, with its subject's name filled in.
func encounter_story() -> Dictionary:
	var data := Content.encounter(pending_encounter())
	return {"name": str(data["name"]), "text": _named(str(data["text"]))}


func _named(text: String) -> String:
	var subject := encounter_subject()
	return text.replace("{name}", subject.display_name) if subject != null else text


## The pending encounter's options, as {label, text, enabled, risk}. `risk`
## names the contestants an option could kill.
func encounter_options() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var id := pending_encounter()
	if id.is_empty():
		return out
	var subject := encounter_subject()
	for option: Dictionary in Content.encounter(id)["options"]:
		var enabled := true
		if option.has("trade"):
			enabled = not spares.is_empty() and not alive().is_empty()
		if option.has("join"):
			enabled = not spares.is_empty() and alive().size() < contestants.size()
		var outcomes: Array = [option]
		outcomes.append_array(option.get("coin", []))
		var risk := PackedStringArray()
		for effects: Dictionary in outcomes:
			if not effects.has("damage"):
				continue
			for contestant in standing():
				if int(effects["damage"][1]) >= contestant.hp and not contestant.refuses_death() and not risk.has(contestant.display_name):
					risk.append(contestant.display_name)
		if option.has("subject_damage") and subject != null and int(option["subject_damage"][1]) >= subject.hp and not subject.refuses_death():
			risk.append(subject.display_name)
		out.append({"label": option["label"], "text": _named(str(option["text"])), "enabled": enabled, "risk": risk})
	return out


## Takes one of the pending encounter's options. Returns what happened.
func resolve_encounter(option_index: int) -> Array[Dictionary]:
	var options := encounter_options()
	if option_index < 0 or option_index >= options.size() or not options[option_index]["enabled"]:
		return []
	var effects: Dictionary = Content.encounter(pending_encounter())["options"][option_index]
	var subject := encounter_subject()
	if Content.Solo.TALKS.has(pending_encounter()):
		talked = pending_encounter()
		if effects.has("truth"):
			_count("truths")
	_encounter_done = true
	_doomed = {}
	return _apply_effects(effects, subject)


## Applies an encounter option's effects. `subject` is who the encounter is
## about, if it is about anyone.
func _apply_effects(effects: Dictionary, subject: Contestant = null) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if effects.has("coin"):
		var sides: Array = effects["coin"]
		return _apply_effects(sides[_rng.randi_range(0, sides.size() - 1)], subject)
	trust += int(effects.get("trust", 0))
	if solo:
		events.append_array(_solo_effects(effects))
	if effects.has("viewers"):
		bonus_viewers += int(effects["viewers"])
		events.append({"kind": "bonus", "who": null, "amount": int(effects["viewers"]), "text": "+%d viewers" % int(effects["viewers"])})
	if effects.has("budget"):
		budget_bonus += int(effects["budget"])
		events.append({"kind": "bonus", "who": null, "amount": int(effects["budget"]), "text": "+$%d" % int(effects["budget"])})
	if effects.has("damage"):
		var span: Array = effects["damage"]
		for contestant in standing():
			events.append_array(_wound(contestant, _rng.randi_range(int(span[0]), int(span[1])), "hit"))
	if effects.has("heal"):
		for contestant in alive():
			events.append_array(_heal(contestant, int(effects["heal"])))
	if effects.has("heal_lowest") and _weakest() != null:
		events.append_array(_heal(_weakest(), int(effects["heal_lowest"])))
	if effects.has("defiance"):
		for contestant in alive():
			contestant.defiance = maxi(0, contestant.defiance + int(effects["defiance"]))
	if subject != null:
		subject.defiance = maxi(0, subject.defiance + int(effects.get("subject_defiance", 0)))
		if effects.has("subject_spotlight"):
			_next_spotlight[subject] = float(_next_spotlight.get(subject, 0.0)) + float(effects["subject_spotlight"])
		if effects.has("subject_damage") and subject.is_alive():
			var span: Array = effects["subject_damage"]
			var deadly := 0
			for damage in range(int(span[0]), int(span[1]) + 1):
				if damage >= subject.hp:
					deadly += 1
			# Ogre-Shield would catch it, so there is nothing to gasp at.
			var risk := 0.0 if subject.refuses_death() or (sponsors.has("ogre") and not _ogre_used) else deadly / float(int(span[1]) - int(span[0]) + 1)
			events.append_array(_wound(subject, _rng.randi_range(int(span[0]), int(span[1])), "hit"))
			events.append_array(_gasp(subject, risk))
	if effects.has("airtime"):
		_airtime_shift += int(effects["airtime"])
	if effects.has("card") and hand.size() < Content.MAX_HAND:
		hand.append(str(effects["card"]))
	if effects.has("trade") and not spares.is_empty() and _weakest() != null:
		var newcomer: Contestant = spares.pop_back()
		newcomer.reset_for_episode()
		contestants[contestants.find(_weakest())] = newcomer
		events.append({"kind": "joined", "who": newcomer, "amount": 0, "text": "%s joins the group" % newcomer.display_name})
	if effects.has("join") and not spares.is_empty():
		for index in range(contestants.size()):
			if contestants[index].is_alive():
				continue
			var newcomer: Contestant = spares.pop_back()
			newcomer.reset_for_episode()
			newcomer.hp = ceili(newcomer.max_hp * 0.4)
			newcomer.fame = maxi(newcomer.fame, 1)
			fallen.append(contestants[index])
			contestants[index] = newcomer
			events.append({"kind": "joined", "who": newcomer, "amount": 0, "text": "%s joins the group" % newcomer.display_name})
			break
	return events


func _draw(count: int) -> void:
	for index in range(count):
		if hand.size() >= Content.MAX_HAND:
			return
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				return
			draw_pile = discard_pile.duplicate()
			discard_pile.clear()
			_shuffle(draw_pile)
		hand.append(draw_pile.pop_back())


func _shuffle(cards: Array[String]) -> void:
	for index in range(cards.size() - 1, 0, -1):
		var swap := _rng.randi_range(0, index)
		var held := cards[index]
		cards[index] = cards[swap]
		cards[swap] = held


# --- The One-Man Show ---------------------------------------------------------------

## Him: the one contestant, or null in an episode with nobody in it.
func him() -> Contestant:
	return contestants[0] if not contestants.is_empty() else null


## What he picks to do on entering a room, from the intents his nerve,
## health and trust allow (Solo.INTENTS). In a finale, once he knows about
## the loading bay (and until he has been outside), he runs on the way to
## the last room.
func _choose_intent(avoid := "") -> String:
	var man := him()
	if man == null or not man.is_alive():
		return "none"
	# The end of his story: in a finale, on the way to the last room, he goes
	# for the power.
	if showdown and memories.has("the_switch") and room == room_count() - 2:
		return "cut"
	# Once: after he has been outside, he knows the vat is waiting there too.
	if showdown and memories.has("loading_bay") and not memories.has("outside") and room == room_count() - 2:
		return "run"
	var ids: Array[String] = []
	var weights: Array[float] = []
	var total := 0.0
	for id: String in Content.Solo.INTENTS:
		var data: Dictionary = Content.Solo.INTENTS[id]
		if data.has("nerve_at_most") and man.nerve > int(data["nerve_at_most"]):
			continue
		if data.has("hp_share_at_most") and man.hp > man.max_hp * float(data["hp_share_at_most"]):
			continue
		if data.has("trust_at_least") and his_trust < int(data["trust_at_least"]):
			continue
		if data.has("trust_at_most") and his_trust > int(data["trust_at_most"]):
			continue
		# Running out of the last room would be running into the car park.
		if id == "run" and is_last_room():
			continue
		if data.has("room") and str(data["room"]) != rooms[room]:
			continue
		if id == avoid or float(data["weight"]) <= 0.0:
			continue
		ids.append(id)
		weights.append(float(data["weight"]))
		total += float(data["weight"])
	var roll := _rng.randf() * total
	for index in range(ids.size()):
		roll -= weights[index]
		if roll <= 0.0:
			return ids[index]
	return "none"


## Sets what he means to do this room, undoing what the last intent did on
## the way in and doing what the new one does.
func _will(intent_id: String) -> void:
	var man := him()
	if man == null:
		return
	match intent:
		"showoff":
			man.spotlight -= 0.5
		"sulk":
			man.spotlight += 0.5
		"wave":
			man.spotlight -= 0.25
		"run":
			man.running = false
		"hide":
			man.shielded = false
	intent = intent_id
	match intent:
		"showoff":
			man.spotlight += 0.5
		"sulk":
			man.spotlight -= 0.5
		"wave":
			man.spotlight += 0.25
		"run":
			man.running = true
		"hide":
			man.shielded = true


## How he is, for the other desks to say something about (Solo.DESKS):
## "brink", "edge", "hurt", "wary", "trusts", "back" (a clone who has died
## before) or "calm".
func desk_mood(clone := 1) -> String:
	var man := him()
	if man == null or not man.is_alive():
		return "calm"
	if man.hp <= 3:
		return "brink"
	if man.nerve <= 2:
		return "edge"
	if man.hp < man.max_hp * 0.5:
		return "hurt"
	if his_trust < 0:
		return "wary"
	if his_trust >= 3:
		return "trusts"
	return "back" if clone > 1 else "calm"


## The intent's name and what it does: {} for none.
func intent_data() -> Dictionary:
	return Content.Solo.INTENTS.get(intent, {})


## What his monitor shows of his intent: the intent itself, or when you
## can't read him, a hunch ({name, text}). {} for none.
func intent_view() -> Dictionary:
	if hunch.size() < 2:
		return intent_data()
	return {"name": "HE MIGHT BE %s, OR %s" % [Content.Solo.INTENTS[hunch[0]]["name"], Content.Solo.INTENTS[hunch[1]]["name"]], "text": "You can't read him: he doesn't trust you. One of them is true.", "trust_at_most": -1}


## Picks what he means to do on entering a room, and the hunch you get when
## you can't read him.
func _set_intent() -> void:
	_will(_choose_intent())
	hunch.clear()
	_will_by_card = false
	_bargain_struck = false
	if his_trust <= Content.Solo.HUNCH_TRUST:
		var decoy := _choose_intent(intent)
		if decoy != intent:
			hunch.assign([intent, decoy])
			if _rng.randf() < 0.5:
				hunch.reverse()


## What one card does to him besides the hit: his will, his nerve, his
## trust, and what the audience gets out of a laugh or a tear.
func _sway(target: Contestant, data: Dictionary) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if data.has("will"):
		_will(str(data["will"]))
		hunch.clear()
		_will_by_card = true
		events.append({"kind": "will", "who": target, "amount": 0, "text": "%s: %s" % [target.display_name, intent_data().get("name", "")]})
	if data.has("settle"):
		var settled := mini(int(data["settle"]), target.max_nerve - target.nerve)
		target.nerve += settled
		_settled_here = true
		events.append({"kind": "nerve", "who": target, "amount": settled, "text": "+%d NERVE" % settled})
	if data.has("will") and str(data["will"]) == "none" and int(data.get("his_trust", 0)) < 0:
		_count("mic_cuts")
	if data.has("his_trust"):
		events.append_array(_move_trust(int(data["his_trust"])))
	if data.has("laughs"):
		_count("laughs")
	for key: String in ["laughs", "heart"]:
		if data.has(key):
			# A Showboat lives for the laughs, and the tears land less.
			var showboat := (1.25 if key == "laughs" else 0.75) if has_quirk("showboat") else 1.0
			target.spectacle += float(data[key]) * spectacle_weight(target) * showboat
			events.append({"kind": "bonus", "who": target, "amount": 0, "text": "%s: the audience %s" % [data["name"], "roars" if key == "laughs" else "is in tears"]})
	return events


## Moves his trust by `amount`, within Solo's bounds. Winning him back ends
## a sulk.
func _move_trust(amount: int) -> Array[Dictionary]:
	var before := his_trust
	if amount > 0 and has_quirk("resentful"):
		amount = ceili(amount / 2.0)
	var floor_at := 0 if has_quirk("trusts_ceiling") else Content.Solo.TRUST_MIN
	his_trust = clampi(his_trust + amount, mini(floor_at, his_trust), Content.Solo.TRUST_MAX)
	if his_trust == before:
		return []
	if amount > 0 and intent == "sulk":
		_will("none")
	var events: Array[Dictionary] = [{"kind": "will", "who": him(), "amount": his_trust - before, "text": "TRUST %s%d" % ["+" if his_trust > before else "", his_trust - before]}]
	# Kindness strikes the deal he offered.
	if amount > 0 and intent == "bargain" and not _bargain_struck and him() != null:
		_bargain_struck = true
		him().spotlight += 1.0
		events.append({"kind": "will", "who": him(), "amount": 0, "text": "DEAL: he plays along"})
	if his_trust > Content.Solo.HUNCH_TRUST:
		hunch.clear()
	return events


## A fright lands: it takes `amount` of his nerve, and what it took is
## spectacle. With none left, he panics; on his last nerve, the first time,
## the buzz goes up as it does for the 1 HP jackpot.
func _fright(target: Contestant, amount: int) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	amount = fright_amount(amount)
	_thick_used = _thick_used or has_quirk("thick_skin")
	var lost := mini(amount, target.nerve)
	target.nerve -= lost
	target.spectacle += lost * Content.Solo.FRIGHT_SPECTACLE * spectacle_weight(target)
	events.append({"kind": "nerve", "who": target, "amount": -lost, "text": "-%d NERVE" % lost})
	if target.nerve <= 0:
		events.append_array(_breaking_point(target))
	elif target.nerve == 1 and not target.edge_buzzed:
		target.edge_buzzed = true
		events.append(_add_buzz("jackpot", target, "%s on his last nerve" % target.display_name))
	# A fright can change his mind, unless a card has made it up for him.
	if target.is_alive() and target.nerve > 0 and not _will_by_card and _rng.randf() < Content.Solo.MIND_CHANGE:
		var changed := _choose_intent(intent)
		if changed != intent:
			_will(changed)
			hunch.clear()
			events.append({"kind": "will", "who": target, "amount": 0, "text": "He changed his mind: %s" % intent_data()["name"]})
	return events


## A fright's nerve after his quirks: Flinches adds 1, and Thick Skin takes 1
## off the first in each room.
func fright_amount(amount: int) -> int:
	return maxi(0, amount + (1 if has_quirk("flinch") else 0) - (1 if has_quirk("thick_skin") and not _thick_used else 0))


## The chance (0 to 1) that he rises to his breaking point rather than
## breaking: Solo.RISE_BASE, more for trust, and what his quirks add.
func rise_chance() -> float:
	var chance := Content.Solo.RISE_BASE + Content.Solo.RISE_PER_TRUST * maxi(0, his_trust)
	for quirk_id in quirks:
		chance += float(Content.Solo.QUIRKS[quirk_id].get("rise", 0.0))
	if has_quirk("flinch"):
		chance += Content.Solo.FLINCH_RISE
	return clampf(chance, Content.Solo.RISE_LIMITS.x, Content.Solo.RISE_LIMITS.y)


## His nerve has gone: he rises to it (Solo.RISES) or he breaks
## (Solo.BREAKS), either of which may leave a quirk. Unless he stood his
## ground, he comes back to a little nerve.
func _breaking_point(target: Contestant) -> Array[Dictionary]:
	panics += 1
	var events: Array[Dictionary] = []
	target.nerve = mini(target.max_nerve, Content.Solo.PANIC_NERVE)
	if _rng.randf() < rise_chance():
		var ids: Array = Content.Solo.RISES.keys()
		var act := str(ids[_rng.randi_range(0, ids.size() - 1)])
		var data: Dictionary = Content.Solo.RISES[act]
		match act:
			"stand":
				target.nerve = target.max_nerve
				target.spotlight += 1.0
			"gallery":
				buzz += Content.Solo.GALLERY_BUZZ
			"lucky":
				target.lucky_save = true
			"charge":
				airtime += 1
		events.append({"kind": "rise", "who": target, "amount": 0, "text": "%s: %s" % [data["name"], data["text"]]})
		if _rng.randf() < Content.Solo.QUIRK_CHANCE:
			events.append_array(gain_quirk("thick_skin"))
		return events
	_count("breaks")
	var ids: Array = Content.Solo.BREAKS.keys()
	var act := str(ids[_rng.randi_range(0, ids.size() - 1)])
	var data: Dictionary = Content.Solo.BREAKS[act]
	var text := str(data["text"])
	match act:
		"bolt":
			airtime = 0
		"sob":
			target.spectacle += Content.Solo.BREAKDOWN_SPECTACLE * spectacle_weight(target)
			text = text % roundi(Content.Solo.BREAKDOWN_SPECTACLE)
			_move_trust(-1)
		"lash":
			for torn in range(mini(2, hand.size())):
				discard_pile.append(hand.pop_at(_rng.randi_range(0, hand.size() - 1)))
		"freeze":
			target.fainted = true
	events.append({"kind": "panic", "who": target, "amount": 0, "text": "%s: %s" % [data["name"], text]})
	# What it leaves him with, if anything: something that fits how he broke.
	var fits: Array[String] = []
	if room_data().has("enter_fear"):
		fits.append("afraid_dark")
	if act == "lash":
		fits.append("butterfingers")
	if target.hp <= 3:
		fits.append("monkey")
	if not fits.is_empty() and _rng.randf() < Content.Solo.QUIRK_CHANCE:
		events.append_array(gain_quirk(fits[_rng.randi_range(0, fits.size() - 1)]))
	return events


## Whether he has `quirk_id`.
func has_quirk(quirk_id: String) -> bool:
	return quirks.has(quirk_id)


## Gives him a quirk tonight (the season keeps it): the event that says so,
## or nothing if he has it already. A good one ends the bad one it cancels.
func gain_quirk(quirk_id: String) -> Array[Dictionary]:
	if quirks.has(quirk_id):
		return []
	quirks.append(quirk_id)
	quirks_gained.append(quirk_id)
	var data: Dictionary = Content.Solo.QUIRKS[quirk_id]
	if data.has("cancels"):
		quirks.erase(str(data["cancels"]))
	return [{"kind": "quirk", "who": him(), "amount": 1 if data["good"] else -1, "text": "NEW QUIRK: %s" % data["name"]}]


## Counts one more of what quirks are earned by (Solo.QUIRK_COUNTS).
func _count(what: String) -> void:
	tally[what] = int(tally.get(what, 0)) + 1


## Return to Monkey: on entering a room, now and then, he eats a banana, and
## leaves you the peel.
func _banana() -> Array[Dictionary]:
	var man := him()
	if not has_quirk("monkey") or man == null or not man.is_alive() or _rng.randf() >= Content.Solo.BANANA_CHANCE:
		return []
	var events := _heal(man, Content.Solo.BANANA_HEAL)
	if hand.size() < Content.MAX_HAND:
		hand.append(Content.Solo.BANANA_CARD)
	events.append({"kind": "banana", "who": man, "amount": 0, "text": "He eats a banana. You get the peel."})
	return events


## The chance (0 to 1) that `card_id` panics him now: that its fright takes
## all the nerve he has left.
func panic_chance(card_id: String, target: Contestant) -> float:
	var data := _card(card_id)
	if not solo or not data.has("fright_min") or not target.is_alive():
		return 0.0
	var low := fright_amount(int(data["fright_min"]))
	var high := fright_amount(int(data["fright_max"]))
	var panicking := 0
	for amount in range(low, high + 1):
		if amount >= target.nerve:
			panicking += 1
	return panicking / float(high - low + 1)


## What his intent does as he leaves the room.
func _resolve_will() -> Array[Dictionary]:
	var man := him()
	var events: Array[Dictionary] = []
	if man == null or not man.is_alive():
		return events
	match intent:
		"steel":
			var steeled := mini(3, man.max_nerve - man.nerve)
			man.nerve += steeled
			events.append({"kind": "nerve", "who": man, "amount": steeled, "text": "He steels himself: +%d NERVE" % steeled})
		"freeze":
			if not _settled_here:
				var lost := mini(2, man.nerve)
				man.nerve -= lost
				events.append({"kind": "nerve", "who": man, "amount": -lost, "text": "He froze up: -%d NERVE" % lost})
				if man.nerve <= 0:
					events.append_array(_breaking_point(man))
		"patch":
			if not _hurt_here:
				events.append_array(_heal(man, 4))
				events.append({"kind": "will", "who": man, "amount": 0, "text": "He patched himself up"})
		"hide":
			man.shielded = false
		"cut":
			if not _hurt_here:
				man.escaped = true
				tally["freed"] = 1
				events.append({"kind": "escaped", "who": man, "amount": 0, "text": "He cut the power. The vat is dark, and he's gone."})
			else:
				events.append_array(_move_trust(-2))
				events.append({"kind": "will", "who": man, "amount": 0, "text": "He stopped. He knows you stopped him."})
		"pray":
			if not _hurt_here:
				var found := mini(3, man.max_nerve - man.nerve)
				man.nerve += found
				events.append({"kind": "nerve", "who": man, "amount": found, "text": "His prayers are answered: +%d NERVE" % found})
		"snack":
			if not _hurt_here:
				events.append_array(_heal(man, 3))
				events.append({"kind": "will", "who": man, "amount": 0, "text": "He ate something from the fridge"})
		"talk":
			events.append_array(_move_trust(-1 if _hurt_here else 1))
		"dare":
			events.append_array(_move_trust(2 if _dared_here else -1))
		"pocket":
			if not hand.is_empty():
				var taken: String = hand.pop_at(_rng.randi_range(0, hand.size() - 1))
				events.append({"kind": "will", "who": man, "amount": 0, "text": "He pocketed %s" % Content.card(taken)["name"]})
	return events


## What a talk's answer does to him: his trust, his nerve, and anything he
## remembers because of it.
func _solo_effects(effects: Dictionary) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var man := him()
	if man == null:
		return events
	if effects.has("his_trust"):
		events.append_array(_move_trust(int(effects["his_trust"])))
	if effects.has("betrayal"):
		_count("betrayals")
	if effects.has("nerve") and man.is_alive():
		var change := clampi(int(effects["nerve"]), -man.nerve, man.max_nerve - man.nerve)
		man.nerve += change
		events.append({"kind": "nerve", "who": man, "amount": change, "text": "%s%d NERVE" % ["+" if change >= 0 else "", change]})
		if man.nerve <= 0:
			events.append_array(_breaking_point(man))
	if effects.has("memory") and not memories.has(str(effects["memory"])):
		memories.append(str(effects["memory"]))
		memories_gained.append(str(effects["memory"]))
		events.append({"kind": "memory", "who": man, "amount": 0, "text": "HE REMEMBERS: %s" % Content.Solo.MEMORIES[str(effects["memory"])]["name"]})
	return events
