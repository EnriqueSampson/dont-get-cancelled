class_name Season
extends RefCounted

## One run: a cast of 100, five episodes with rising viewer targets, a deck,
## sponsors and a budget, on one desk among several. Miss an episode's
## target, or finish an episode with the fewest viewers of any desk, and the
## show is cancelled.

enum State { PLAYING, CANCELLED, RENEWED }

## Your desk's number. The others are numbered around it.
const MY_DESK := 3

var state := State.PLAYING
var cast: Array[Contestant] = []
## The current group: last episode's survivors first, then the newcomers.
var group: Array[Contestant] = []
## The casting call for the next episode: who can be picked to fill the group.
var candidates: Array[Contestant] = []
var deck: Array[String] = Content.STARTING_DECK.duplicate()
var sponsors: Array = []
var budget := 0
var episode_index := 0
var total_viewers := 0
var deaths := 0
## The other desks: {desk, total, skill, alive}. `total` is their viewers
## this season; `skill` is how good their showrunner is.
var rivals: Array[Dictionary] = []
## What the Network has unlocked for this season, as content ids. With
## `everything` set (a season made without a profile: tests and the balance
## sim) the whole pool is in play instead.
var unlocks: Array[String] = []
var everything := true
## The season's format (Network.FORMATS) and what it and the Network's perks
## change about a season.
var format := "standard"
var sponsor_slots := Content.SPONSOR_SLOTS
var casting_extra := Content.CASTING_EXTRA
var opening_hand := Content.OPENING_HAND
var shop_cards := 3
var heal_bonus := 0.0
var target_scale := 1.0
## What the contestants make of you this season: mercy in the corridors, a
## runner let go, an episode nobody died in, someone sent home alive. It
## goes to Profile.trust when the season ends.
var trust := 0
## What the resistance has arranged (see Network's resistance nodes).
var friendly_acts := false
var bonus_cards: Array[String] = []
var calm := 0
var escape_pay := 1.0
## Contestants left at exactly 1 HP at the end of an episode, all season:
## the moments a rerun is remembered for.
var moments := 0
var episode: Episode
var rng := RandomNumberGenerator.new()
var _rerolls := 0


## With a `profile`, the season uses only what its Network has unlocked and
## starts with its perks; without one, everything is in play.
func _init(seed_value := 0, profile: Profile = null, format_id := "standard") -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	cast = CastGenerator.roll_cast(Content.CAST_SIZE, rng)
	format = format_id
	var rules: Dictionary = Network.FORMATS[format]
	target_scale = float(rules.get("target_scale", 1.0))
	for contestant in cast:
		contestant.fame = int(rules.get("fame", 0))
		contestant.defiance = int(rules.get("defiance", 0))
	if profile != null:
		everything = false
		unlocks = profile.unlocks()
		budget = int(profile.perk("budget"))
		sponsor_slots += int(profile.perk("sponsor_slots"))
		casting_extra += int(profile.perk("casting_extra"))
		opening_hand += int(profile.perk("hand"))
		shop_cards += int(profile.perk("shop_cards"))
		heal_bonus = profile.perk("heal")
		friendly_acts = profile.perk("friendly_acts") > 0.0
		calm = int(profile.perk("calm"))
		escape_pay += profile.perk("escape_pay")
		if profile.perk("bonus_bandage") > 0.0:
			bonus_cards.append("bandage")
	for index in range(Content.RIVAL_DESKS):
		rivals.append({"desk": index + 1 if index + 1 < MY_DESK else index + 2, "total": 0, "skill": rng.randf_range(0.9, 1.5), "alive": true})


## The season between episodes, for the save file: everything that isn't
## worked out again from the profile. Take it before begin_episode().
func to_dict() -> Dictionary:
	var people := func(list: Array[Contestant]) -> Array:
		return list.map(func(contestant: Contestant) -> Dictionary: return contestant.to_dict())
	return {
		"format": format, "episode_index": episode_index, "budget": budget, "total_viewers": total_viewers,
		"deaths": deaths, "trust": trust, "moments": moments, "deck": deck, "sponsors": sponsors,
		"stitched": _stitched_in_deck(),
		"rivals": rivals, "cast": people.call(cast), "group": people.call(group), "candidates": people.call(candidates),
		# As text: a save file's numbers can't hold all of a 64-bit state.
		"rng_seed": str(rng.seed), "rng_state": str(rng.state),
	}


## The stitched cards this season's deck holds, by id, for the save file.
func _stitched_in_deck() -> Dictionary:
	var held := {}
	for card_id in deck:
		if Content.stitched.has(card_id):
			held[card_id] = Content.stitched[card_id]
	return held


## A season picked up from to_dict(), on `profile`'s Network.
static func from_dict(data: Dictionary, profile: Profile) -> Season:
	var season := Season.new(1, profile, str(data["format"]))
	season.episode_index = int(data["episode_index"])
	season.budget = int(data["budget"])
	season.total_viewers = int(data["total_viewers"])
	season.deaths = int(data["deaths"])
	season.trust = int(data["trust"])
	season.moments = int(data["moments"])
	Content.restore_stitched(data.get("stitched", {}))
	season.deck.assign(data["deck"])
	season.sponsors = data["sponsors"]
	season.rivals.assign(data["rivals"])
	for pair: Array in [[season.cast, "cast"], [season.group, "group"], [season.candidates, "candidates"]]:
		var list: Array[Contestant] = pair[0]
		list.clear()
		for saved: Dictionary in data[pair[1]]:
			list.append(Contestant.from_dict(saved))
	season.rng.seed = int(str(data["rng_seed"]))
	season.rng.state = int(str(data["rng_state"]))
	return season


func episode_count() -> int:
	return Content.EPISODE_TARGETS.size()


func target() -> int:
	return roundi(Content.EPISODE_TARGETS[mini(episode_index, episode_count() - 1)] * target_scale)


## The ids in `pool` (Content.CARDS and the like) this season can use.
func pool_ids(pool: Dictionary) -> Array[String]:
	return Content.available(pool, unlocks, everything)


func is_finale() -> bool:
	return episode_index == episode_count() - 1


## Contestants still in the running: the cast, anyone waiting on a casting
## call or in the wings, and the current group's living.
func remaining() -> int:
	var count := cast.size() + candidates.size() + (episode.spares.size() if episode != null and state == State.PLAYING else 0)
	for contestant in group:
		if contestant.is_alive():
			count += 1
	return count


## The share of their health survivors get back between episodes.
func heal_between_episodes() -> float:
	return (0.6 if sponsors.has("gym") else Content.HEAL_BETWEEN_EPISODES) + heal_bonus


# --- Casting ----------------------------------------------------------------------

## Places in the next episode's group that survivors don't fill.
func open_slots() -> int:
	var open := Content.GROUP_SIZE
	for contestant in group:
		if contestant.is_alive():
			open -= 1
	return open


## The candidates for the next episode: a few more than there are places.
## Safe to call again; it only ever adds people (after a write-out, say).
func casting_call() -> Array[Contestant]:
	var wanted := open_slots() + casting_extra
	while candidates.size() < wanted and not cast.is_empty():
		candidates.append(cast.pop_back())
	return candidates


## Sends a surviving contestant home between episodes, alive, to make room
## for someone fresh.
func write_out(contestant: Contestant) -> bool:
	if state != State.PLAYING or not group.has(contestant) or not contestant.is_alive():
		return false
	group.erase(contestant)
	trust += 2 if contestant.is_star() else 1
	return true


## Pays a contestant to forget their grievances: their defiance goes to 0.
func bribe(contestant: Contestant) -> bool:
	if budget < Content.BRIBE_PRICE or contestant.defiance <= 0 or not group.has(contestant):
		return false
	budget -= Content.BRIBE_PRICE
	contestant.defiance = 0
	return true


## Starts the next episode with the survivors and `picks` from the casting
## call. Places `picks` doesn't fill go to the first candidates in line, and
## the candidates not taken go back to the cast.
func begin_episode(picks: Array[Contestant] = []) -> Episode:
	var next_group: Array[Contestant] = []
	for contestant in group:
		if contestant.is_alive():
			next_group.append(contestant)
	group = next_group
	casting_call()
	var open := open_slots()
	var chosen: Array[Contestant] = []
	for pick in picks:
		if candidates.has(pick) and not chosen.has(pick) and chosen.size() < open:
			chosen.append(pick)
	for candidate in candidates:
		if chosen.size() < open and not chosen.has(candidate):
			chosen.append(candidate)
	for candidate in candidates:
		if not chosen.has(candidate):
			cast.push_front(candidate)
	candidates.clear()
	group.append_array(chosen)
	for contestant in group:
		contestant.defiance = maxi(0, contestant.defiance - calm)
	var spares: Array[Contestant] = []
	while spares.size() < 2 and not cast.is_empty():
		spares.append(cast.pop_back())
	var rules: Dictionary = Network.FORMATS[format]
	# One of your sponsors, if you have any, wants something this episode.
	var demands: Array = Content.DEMANDS.keys()
	var demand := str(demands[rng.randi_range(0, demands.size() - 1)]) if not sponsors.is_empty() else ""
	var asking := str(Content.SPONSORS[sponsors[rng.randi_range(0, sponsors.size() - 1)]]["name"]) if not sponsors.is_empty() else ""
	var setup := {"order": _roll_order(), "encounters": _roll_encounters(), "spares": spares, "deaths_before": 0 if rules.has("no_fatigue") else deaths, "no_fatigue": rules.has("no_fatigue"), "hand": opening_hand, "airtime": int(rules.get("airtime", 0)), "airtime_why": str(rules["name"]).capitalize(), "bonus_cards": bonus_cards, "friendly_acts": friendly_acts, "escape_pay": escape_pay, "favourite": true, "demand": demand, "demand_sponsor": asking}
	episode = Episode.new(group, deck, sponsors, rng, Content.draw_rooms(rng, pool_ids(Content.ROOMS)), setup)
	return episode


## Scores the episode and moves the season on. Returns the episode results
## plus "passed", "budget_earned", "rank" (your place among the desks still
## running), "outranked" (you came last and were cancelled for it),
## "cancelled_desk" (the rival desk that came last instead, or 0) and
## "broken" (someone died in a format that forbids it).
func end_episode() -> Dictionary:
	var results := episode.results()
	var viewers: int = results["total"]
	total_viewers += viewers
	results["demand_met"] = episode.demand_met()
	var earned := roundi(viewers / 1000.0 * Content.BUDGET_PER_K_VIEWERS) + episode.budget_bonus + (episode.demand_pays() if episode.demand_met() else 0)
	budget += earned
	results["passed"] = viewers >= target()
	var heal_share := heal_between_episodes()
	var dead := episode.fallen.size()
	for contestant in group:
		if contestant.is_alive():
			if contestant.hp == 1:
				moments += 1
			contestant.fame += 1
			if contestant.is_star():
				contestant.defiance += 1
			contestant.hp = mini(contestant.max_hp, contestant.hp + ceili(contestant.max_hp * heal_share))
		elif contestant.hp <= 0:
			dead += 1
	deaths += dead
	trust = maxi(0, trust + episode.trust + (1 if dead == 0 else 0))
	if sponsors.has("obituary"):
		earned += 15 * dead
		budget += 15 * dead
	results["budget_earned"] = earned
	cast.append_array(episode.spares)
	episode.spares.clear()
	results["outranked"] = false
	results["cancelled_desk"] = 0
	if results["passed"]:
		_advance_rivals(results)
	results["rank"] = my_rank()
	_rerolls = 0
	# Some formats end the season the moment anyone dies.
	results["broken"] = dead > 0 and Network.FORMATS[format].has("no_deaths")
	if not results["passed"] or results["outranked"] or results["broken"]:
		state = State.CANCELLED
	elif is_finale():
		state = State.RENEWED
	else:
		episode_index += 1
	return results


# --- The other desks ---------------------------------------------------------------

## Your place among the desks still running, 1 being the most viewers.
func my_rank() -> int:
	var rank := 1
	for rival in rivals:
		if rival["alive"] and int(rival["total"]) > total_viewers:
			rank += 1
	return rank


func desks_running() -> int:
	var count := 1
	for rival in rivals:
		if rival["alive"]:
			count += 1
	return count


## Every other desk airs its episode and takes its casting from the shared
## cast; then whoever has the fewest viewers this season is cancelled.
func _advance_rivals(results: Dictionary) -> void:
	var last := {}
	for rival in rivals:
		if not rival["alive"]:
			continue
		rival["total"] = int(rival["total"]) + roundi(target() * float(rival["skill"]) * rng.randf_range(0.8, 1.25))
		for taken in range(rng.randi_range(1, 2)):
			if not cast.is_empty():
				cast.pop_back()
		if last.is_empty() or int(rival["total"]) < int(last["total"]):
			last = rival
	if last.is_empty():
		return
	if total_viewers < int(last["total"]):
		results["outranked"] = true
	else:
		last["alive"] = false
		results["cancelled_desk"] = int(last["desk"])


func _roll_order() -> String:
	if not Content.ORDER_EPISODES.has(episode_index):
		return ""
	var ids: Array = Content.ORDERS.keys()
	return str(ids[rng.randi_range(0, ids.size() - 1)])


## One encounter in the first two episodes, two after that, each in a
## different corridor (the keys are the rooms the group is leaving).
func _roll_encounters() -> Dictionary:
	var corridors: Array[int] = []
	for room in range(Content.ROOMS_PER_EPISODE - 1):
		corridors.append(room)
	var ids := pool_ids(Content.ENCOUNTERS)
	var rolled := {}
	for index in range(1 if episode_index < 2 else 2):
		if ids.is_empty():
			break
		var corridor: int = corridors.pop_at(rng.randi_range(0, corridors.size() - 1))
		rolled[corridor] = str(ids.pop_at(rng.randi_range(0, ids.size() - 1)))
	return rolled


# --- The shop ----------------------------------------------------------------------

## A few cards and one sponsor (one the season doesn't have yet) for sale.
func shop_offers() -> Dictionary:
	var card_ids := pool_ids(Content.CARDS)
	var cards: Array[String] = []
	for index in range(shop_cards):
		cards.append(card_ids[rng.randi_range(0, card_ids.size() - 1)])
	var open_sponsors: Array = pool_ids(Content.SPONSORS).filter(func(sponsor_id: String) -> bool: return not sponsors.has(sponsor_id))
	var sponsor := str(open_sponsors[rng.randi_range(0, open_sponsors.size() - 1)]) if not open_sponsors.is_empty() else ""
	return {"cards": cards, "sponsor": sponsor}


func buy_card(card_id: String) -> bool:
	var price := int(Content.CARDS[card_id]["price"])
	if budget < price:
		return false
	budget -= price
	deck.append(card_id)
	return true


func buy_sponsor(sponsor_id: String) -> bool:
	var price := int(Content.SPONSORS[sponsor_id]["price"])
	if budget < price or sponsors.size() >= sponsor_slots or sponsors.has(sponsor_id):
		return false
	budget -= price
	sponsors.append(sponsor_id)
	return true


## What the next reroll costs: more each time in one visit to the shop.
func reroll_price() -> int:
	return Content.REROLL_PRICE * (_rerolls + 1)


## Pays for a fresh set of offers. Call shop_offers() again after it.
func reroll() -> bool:
	if budget < reroll_price():
		return false
	budget -= reroll_price()
	_rerolls += 1
	return true


## Pays to stitch two cards in the deck together: the card at `donor_index`
## is destroyed and what it does is sewn into the one at `host_index`
## (Content.stitch). Returns whether it happened.
func stitch(host_index: int, donor_index: int) -> bool:
	if budget < Content.STITCH_PRICE or host_index == donor_index or mini(host_index, donor_index) < 0 or maxi(host_index, donor_index) >= deck.size() or deck.size() <= Content.MIN_DECK:
		return false
	var made := Content.stitch(deck[host_index], deck[donor_index])
	if made.is_empty():
		return false
	budget -= Content.STITCH_PRICE
	deck[host_index] = made
	deck.remove_at(donor_index)
	return true


## Pays to take one copy of a card out of the deck for good.
func cut_card(card_id: String) -> bool:
	if budget < Content.CUT_PRICE or deck.size() <= Content.MIN_DECK or not deck.has(card_id):
		return false
	budget -= Content.CUT_PRICE
	deck.erase(card_id)
	return true
