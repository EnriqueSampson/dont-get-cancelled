class_name Season
extends RefCounted

## One run: a cast of 100, five episodes with rising viewer targets, a deck,
## sponsors and a budget. Miss an episode's target and the show is cancelled.

enum State { PLAYING, CANCELLED, RENEWED }

var state := State.PLAYING
var cast: Array[Contestant] = []
## The current group: last episode's survivors first, topped up from the cast.
var group: Array[Contestant] = []
var deck: Array[String] = Content.STARTING_DECK.duplicate()
var sponsors: Array = []
var budget := 0
var episode_index := 0
var total_viewers := 0
var deaths := 0
var episode: Episode
var rng := RandomNumberGenerator.new()


func _init(seed_value := 0) -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	cast = CastGenerator.roll_cast(Content.CAST_SIZE, rng)


func episode_count() -> int:
	return Content.EPISODE_TARGETS.size()


func target() -> int:
	return Content.EPISODE_TARGETS[mini(episode_index, episode_count() - 1)]


func is_finale() -> bool:
	return episode_index == episode_count() - 1


## Contestants still in the running: the cast plus the current group's living.
func remaining() -> int:
	var count := cast.size()
	for contestant in group:
		if contestant.is_alive():
			count += 1
	return count


func begin_episode() -> Episode:
	var next_group: Array[Contestant] = []
	for contestant in group:
		if contestant.is_alive():
			next_group.append(contestant)
	while next_group.size() < Content.GROUP_SIZE and not cast.is_empty():
		next_group.append(cast.pop_back())
	group = next_group
	episode = Episode.new(group, deck, sponsors, rng)
	return episode


## Scores the episode and moves the season on. Returns the episode results
## plus "passed" and "budget_earned".
func end_episode() -> Dictionary:
	var results := episode.results()
	var viewers: int = results["total"]
	total_viewers += viewers
	var earned := roundi(viewers / 1000.0 * Content.BUDGET_PER_K_VIEWERS)
	budget += earned
	results["passed"] = viewers >= target()
	results["budget_earned"] = earned
	for contestant in group:
		if contestant.is_alive():
			contestant.fame += 1
			if contestant.is_star():
				contestant.defiance += 1
			contestant.hp = mini(contestant.max_hp, contestant.hp + ceili(contestant.max_hp * Content.HEAL_BETWEEN_EPISODES))
		else:
			deaths += 1
	if not results["passed"]:
		state = State.CANCELLED
	elif is_finale():
		state = State.RENEWED
	else:
		episode_index += 1
	return results


## Three cards and one sponsor (one the season doesn't have yet) for sale.
func shop_offers() -> Dictionary:
	var card_ids: Array = Content.CARDS.keys()
	var cards: Array[String] = []
	for index in range(3):
		cards.append(card_ids[rng.randi_range(0, card_ids.size() - 1)])
	var open_sponsors: Array = Content.SPONSORS.keys().filter(func(sponsor_id: String) -> bool: return not sponsors.has(sponsor_id))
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
