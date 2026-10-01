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
## Highest content tier this season can see (the Network tree will set it).
var tier := Content.TOP_TIER
var episode: Episode
var rng := RandomNumberGenerator.new()
var _rerolls := 0


func _init(seed_value := 0) -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	cast = CastGenerator.roll_cast(Content.CAST_SIZE, rng)
	for index in range(Content.RIVAL_DESKS):
		rivals.append({"desk": index + 1 if index + 1 < MY_DESK else index + 2, "total": 0, "skill": rng.randf_range(0.9, 1.5), "alive": true})


func episode_count() -> int:
	return Content.EPISODE_TARGETS.size()


func target() -> int:
	return Content.EPISODE_TARGETS[mini(episode_index, episode_count() - 1)]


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
	var wanted := open_slots() + Content.CASTING_EXTRA
	while candidates.size() < wanted and not cast.is_empty():
		candidates.append(cast.pop_back())
	return candidates


## Sends a surviving contestant home between episodes, alive, to make room
## for someone fresh.
func write_out(contestant: Contestant) -> bool:
	if state != State.PLAYING or not group.has(contestant) or not contestant.is_alive():
		return false
	group.erase(contestant)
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
	var spares: Array[Contestant] = []
	while spares.size() < 2 and not cast.is_empty():
		spares.append(cast.pop_back())
	var setup := {"order": _roll_order(), "encounters": _roll_encounters(), "spares": spares, "deaths_before": deaths}
	episode = Episode.new(group, deck, sponsors, rng, Content.draw_rooms(rng, tier), setup)
	return episode


## Scores the episode and moves the season on. Returns the episode results
## plus "passed", "budget_earned", "rank" (your place among the desks still
## running), "outranked" (you came last and were cancelled for it) and
## "cancelled_desk" (the rival desk that came last instead, or 0).
func end_episode() -> Dictionary:
	var results := episode.results()
	var viewers: int = results["total"]
	total_viewers += viewers
	var earned := roundi(viewers / 1000.0 * Content.BUDGET_PER_K_VIEWERS) + episode.budget_bonus
	budget += earned
	results["passed"] = viewers >= target()
	var heal_share := 0.6 if sponsors.has("gym") else Content.HEAL_BETWEEN_EPISODES
	var dead := episode.fallen.size()
	for contestant in group:
		if contestant.is_alive():
			contestant.fame += 1
			if contestant.is_star():
				contestant.defiance += 1
			contestant.hp = mini(contestant.max_hp, contestant.hp + ceili(contestant.max_hp * heal_share))
		elif contestant.hp <= 0:
			dead += 1
	deaths += dead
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
	if not results["passed"] or results["outranked"]:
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
	var ids: Array = Content.ENCOUNTERS.keys()
	var rolled := {}
	for index in range(1 if episode_index < 2 else 2):
		var corridor: int = corridors.pop_at(rng.randi_range(0, corridors.size() - 1))
		rolled[corridor] = str(ids.pop_at(rng.randi_range(0, ids.size() - 1)))
	return rolled


# --- The shop ----------------------------------------------------------------------

## Three cards and one sponsor (one the season doesn't have yet) for sale.
func shop_offers() -> Dictionary:
	var card_ids := Content.unlocked(Content.CARDS, tier)
	var cards: Array[String] = []
	for index in range(3):
		cards.append(card_ids[rng.randi_range(0, card_ids.size() - 1)])
	var open_sponsors: Array = Content.unlocked(Content.SPONSORS, tier).filter(func(sponsor_id: String) -> bool: return not sponsors.has(sponsor_id))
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
	if budget < price or sponsors.size() >= Content.SPONSOR_SLOTS or sponsors.has(sponsor_id):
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


## Pays to take one copy of a card out of the deck for good.
func cut_card(card_id: String) -> bool:
	if budget < Content.CUT_PRICE or deck.size() <= Content.MIN_DECK or not deck.has(card_id):
		return false
	budget -= Content.CUT_PRICE
	deck.erase(card_id)
	return true
