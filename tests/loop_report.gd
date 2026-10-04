extends SceneTree

## A look at the core loop with a bot that can play every card, not only
## the ones that hurt. At each decision it tries every play in hand on
## copies of the episode (with fresh dice: no peeking at the real ones, and
## the same fresh dice for every play, so they are compared fairly),
## finishes the room with a simple greedy player, and takes the play whose
## copies end best on average, or stops if nothing beats stopping. That way
## set-ups (water before shock, a spotlight before a hit), heals and room
## cards are judged by what they lead to.
##
## It reports what balance_sim.gd can't:
##   - renewals and each episode's median against its target;
##   - every card's worth: how often it is in hand, how often it is played,
##     what it adds straight away in viewers per point of airtime, and its
##     edge: how much better the room ends with it played now than if the
##     greedy player had carried on instead (what a set-up is worth);
##   - how close the choices are: how often the best play only just beats
##     the next best (an interesting decision) or wins by a mile (an
##     obvious one), and how often the bot plays something that can kill;
##   - where the viewers come from: the 1 HP jackpot, the gasp, deaths,
##     bonuses;
##   - how much seasons differ: the kinds of card the deck ends with, and
##     how much two seasons' final decks overlap.
## It buys like a player who learns: cards it has found worth more than
## what the deck holds, and cuts its worst. It is slow (a few seconds a
## season), so the default is 30 seasons.
##   godot --headless --path . --script res://tests/loop_report.gd -- [seasons] [fresh] [nopitch] [risky|dangerous] [shops] [deck id] [k=N] [sweeps=N] [oneman] [carry]
## "k" is how many copies each play is tried on (default 6). "risk" is the
## most chance of killing someone the bot will take on a play (0 to 1,
## default 1: it weighs every risk by what it pays and costs).

## What a living contestant is roughly worth in each later episode, in
## viewers, when a copy kills them: an episode draws about 300,000 with a
## group of three, so about 100,000 a head (balance_sim.gd still guesses
## 40,000, from when targets were a third of what they are).
const FUTURE_WORTH := 80000.0
## A play has to beat stopping by this many viewers to be worth making.
const MIN_GAIN := 500.0
## How close two plays' values have to be, as a share of the best play's
## gain, to count as a close call.
const CLOSE := 0.1

var _fresh := false
var _pitch := false
## What the bot did with the writers' pitches: {take, cut, punch, pass}.
var _pitches := {}
var _route := 0
## Takes the shop night whenever there is one ("shops"), instead of the
## route `_route` names.
var _shopper := false
var _deck := "house"
var _tries := 6
var _risk := 1.0
var _rng := RandomNumberGenerator.new()
var _episodes_left := 0

## What has been learned about each card: {in_hand, played, gain (viewers
## it added straight away), airtime, edge (over the greedy player)}.
var _cards := {}
## Decisions: how many, how many with two or more plays worth making, and
## how the best one compared with the next best.
var _decisions := 0
var _contested := 0
var _gaps: Array[int] = [0, 0, 0, 0]
var _close_options := 0
var _risky_plays := 0
var _plays := 0
var _set_ups := 0
## Where the viewers came from, added up over every episode.
## The buzz each episode ended on, added up, and its moments by kind.
var _buzz_total := 0.0
## The cards each season added to its starting deck.
var _added: Array[Array] = []
var _buzz_episodes := 0
var _buzz_moments := {}
var _sources := {"brink": 0.0, "alive": 0.0, "gasp": 0.0, "dead": 0.0, "escaped": 0.0, "extras": 0.0, "buzz": 0.0}
var _final_decks: Array[Dictionary] = []
## Where the deaths happened.
var _death_causes := {"its own plays": 0, "corridor": 0, "walking in": 0}


## The sweeps level every season is played at ("sweeps=N").
var _sweeps := 0
## The season format ("oneman" for the One-Man Show).
var _format := "standard"
## With "carry", one profile played season after season (so the One-Man
## Show's man remembers), instead of a fresh one each time.
var _carried: Profile
## Every quirk he has held at the end of a season, in a carried run.
var _quirks_seen := {}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var seasons := 30
	for arg in args:
		if arg.is_valid_int():
			seasons = int(arg)
		elif arg.begins_with("k="):
			_tries = maxi(1, int(arg.substr(2)))
		elif arg.begins_with("risk="):
			_risk = clampf(float(arg.substr(5)), 0.0, 1.0)
		elif arg.begins_with("sweeps="):
			_sweeps = int(arg.substr(7))
		elif Content.DECKS.has(arg):
			_deck = arg
	_fresh = args.has("fresh")
	if args.has(Content.Solo.FORMAT):
		_format = Content.Solo.FORMAT
	if args.has("carry"):
		_carried = Profile.new()
	_pitch = not args.has("nopitch")
	_route = 2 if args.has("dangerous") else (1 if args.has("risky") else 0)
	_shopper = args.has("shops")
	_rng.seed = 12345
	_run(seasons)
	quit()


func _run(seasons: int) -> void:
	var count := Content.EPISODE_TARGETS.size()
	var viewers: Array[Array] = []
	var targets: Array[int] = []
	var passed: Array[int] = []
	for index in range(count):
		viewers.append([])
		targets.append(0)
		passed.append(0)
	var renewed := 0
	var deaths := 0
	var episodes := 0
	var started := Time.get_ticks_msec()
	for seed_value in range(1, seasons + 1):
		var season := Season.new(seed_value, _carried if _carried != null else (Profile.new() if _fresh else null), _format, _deck)
		season.apply_sweeps(_sweeps)
		if not _pitch:
			season.pitch_size = 0
		var starting := season.deck.duplicate()
		var guard := 0
		while season.state == Season.State.PLAYING and guard < 20:
			guard += 1
			var index := season.episode_index
			episodes += 1
			season.choose_route(_route)
			if _shopper:
				var nights := season.routes()
				for night_index in range(nights.size()):
					if nights[night_index].get("shop", false):
						season.choose_route(night_index)
			var episode := season.begin_episode()
			_episodes_left = season.episode_count() - 1 - season.episode_index
			_play_episode(episode)
			var target := season.target()
			_count_sources(episode)
			var results := season.end_episode()
			viewers[index].append(int(results["total"]))
			targets[index] = target
			if int(results["total"]) >= target:
				passed[index] += 1
			_shop(season)
			_backstage(season)
			_bribes(season)
		deaths += season.deaths
		if _carried != null:
			_carried.add_season(season)
			for entry: Dictionary in _carried.solo.get("quirks", []):
				_quirks_seen[str(entry["id"])] = true
		if season.state == Season.State.RENEWED:
			renewed += 1
		_final_decks.append(_kinds(season.deck))
		# What the season added: the final deck less the cards it started with.
		var added: Array[String] = season.deck.duplicate()
		for card_id in starting:
			added.erase(card_id)
		_added.append(added)
		printerr("season %d of %d done (%s)" % [seed_value, seasons, "renewed" if season.state == Season.State.RENEWED else "cancelled"])
	_report(seasons, renewed, deaths, episodes, viewers, targets, passed, Time.get_ticks_msec() - started)
	if _carried != null and _format == Content.Solo.FORMAT:
		print("HIS RECORD after %d seasons: clone %d, %d deaths, %d breaking points, %d escapes, trust %d, remembers %s, talks had %s" % [seasons, int(_carried.solo["clone"]), int(_carried.solo["deaths"]), int(_carried.solo["panics"]), int(_carried.solo["escapes"]), int(_carried.solo["trust"]), _carried.solo["memories"], _carried.solo["talks"]])
		print("HIS QUIRKS at the end: %s  ·  ever earned: %s" % [(_carried.solo["quirks"] as Array).map(func(entry: Dictionary) -> String: return str(entry["id"])), _quirks_seen.keys()])
		print("HIS STORIES that ended: %s" % [_carried.solo_endings])


# --- Playing ------------------------------------------------------------------------

func _play_episode(episode: Episode) -> void:
	var guard := 0
	while guard < 200:
		guard += 1
		var choice := _decide(episode)
		if choice.is_empty():
			if episode.is_last_room():
				return
			var before := episode.deaths_here
			_corridor(episode)
			_death_causes["corridor"] += episode.deaths_here - before
			before = episode.deaths_here
			episode.next_room()
			_death_causes["walking in"] += episode.deaths_here - before
			continue
		var before := episode.deaths_here
		episode.play(int(choice["hand"]), int(choice["target"]))
		_death_causes["its own plays"] += episode.deaths_here - before


## Every play worth trying now, as {hand, target}: one per card id (two
## copies of a card are the same play) and per contestant it can reach.
func _candidates(episode: Episode) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var seen := {}
	for hand_index in range(episode.hand.size()):
		var card_id := episode.hand[hand_index]
		if seen.has(card_id) or not episode.playable(hand_index):
			continue
		seen[card_id] = true
		if str(episode.card(hand_index)["target"]) == "one":
			for slot in range(episode.contestants.size()):
				if episode.can_play(hand_index, slot) and _safe_enough(episode, card_id, [episode.contestants[slot]]):
					out.append({"hand": hand_index, "target": slot})
		elif episode.can_play(hand_index, -1) and _safe_enough(episode, card_id, episode.standing()):
			out.append({"hand": hand_index, "target": -1})
	return out


## Whether a play's chance of killing anyone it reaches is within the bot's
## risk appetite.
func _safe_enough(episode: Episode, card_id: String, reached: Array[Contestant]) -> bool:
	if _risk >= 1.0:
		return true
	for contestant in reached:
		if episode.kill_chance(card_id, contestant) > _risk:
			return false
	return true


## The bot's next play, or {} to move on. Records what it learned.
func _decide(episode: Episode) -> Dictionary:
	var candidates := _candidates(episode)
	for card_id in _unique(episode.hand):
		_card(card_id)["in_hand"] += 1
	if candidates.is_empty():
		return {}
	var stop := _score(episode, episode)
	var seeds: Array[int] = []
	for attempt in range(_tries):
		seeds.append(_rng.randi())
	# What the room comes to if the greedy player takes over from here.
	var greedy := 0.0
	for seed_value in seeds:
		var copy := _clone(episode, seed_value)
		_greedy_room(copy)
		greedy += _score(copy, episode) / _tries
	var values: Array[float] = []
	var direct: Array[float] = []
	for candidate in candidates:
		var total := 0.0
		var straight := 0.0
		for seed_value in seeds:
			var copy := _clone(episode, seed_value)
			copy.play(int(candidate["hand"]), int(candidate["target"]))
			straight += _score(copy, episode) - stop
			_greedy_room(copy)
			total += _score(copy, episode)
		values.append(total / _tries)
		direct.append(straight / _tries)
	var order: Array[int] = []
	for index in range(values.size()):
		order.append(index)
	order.sort_custom(func(first: int, second: int) -> bool: return values[first] > values[second])
	var best := order[0]
	var gain := values[best] - stop
	_decisions += 1
	if gain < MIN_GAIN:
		return {}
	# How the best play compares with the next best that is also worth making.
	if order.size() > 1 and values[order[1]] - stop >= MIN_GAIN:
		_contested += 1
		var gap := (values[best] - values[order[1]]) / gain
		_gaps[0 if gap < 0.05 else (1 if gap < 0.15 else (2 if gap < 0.35 else 3))] += 1
		for index in order.slice(1):
			if values[best] - values[index] <= gain * CLOSE:
				_close_options += 1
	var chosen := candidates[best]
	var card_id := episode.hand[int(chosen["hand"])]
	var data := Content.card(card_id)
	var record := _card(card_id)
	record["played"] += 1
	record["gain"] += direct[best]
	record["edge"] += values[best] - greedy
	record["airtime"] += maxi(1, int(data["cost"]))
	_plays += 1
	if not (data.has("min") or data.has("coin") or data.has("half") or data.has("finish") or data.has("per_bleed")):
		_set_ups += 1
	var reached: Array[Contestant] = []
	if int(chosen["target"]) >= 0:
		reached.append(episode.contestants[int(chosen["target"])])
	elif str(data["target"]) == "all":
		reached = episode.standing()
	for contestant in reached:
		if episode.kill_chance(card_id, contestant) > 0.0:
			_risky_plays += 1
			break
	return chosen


## What a state is worth: the episode's viewers as they stand, with every
## living contestant counted at the HP they will have after the damage they
## can't avoid in the rooms still ahead (see _doom), and less what anyone
## who dies (or will) since `before` would have earned in later episodes.
func _score(state: Episode, before: Episode) -> float:
	var value := float(state.results()["total"])
	for index in range(state.contestants.size()):
		var contestant := state.contestants[index]
		var was_alive := index < before.contestants.size() and before.contestants[index].hp > 0
		if not contestant.is_alive():
			if was_alive and contestant.hp <= 0:
				value -= _later(contestant)
			continue
		var doom := _doom(state, contestant)
		if doom <= 0:
			continue
		var hp := contestant.hp - doom
		var now := float(state.payout(contestant))
		var later := float(Content.payout(maxi(0, hp), contestant.max_hp, contestant.spectacle, contestant.gasp + contestant.hype, state.sponsors, contestant.shock_scale, state.nailbiter(contestant)))
		value += later - now
		if hp <= 0 and was_alive:
			value -= _later(contestant)
	return value


## What a contestant would have earned in the episodes after this one.
func _later(contestant: Contestant) -> float:
	return _episodes_left * FUTURE_WORTH


## Damage `contestant` can't avoid: the room's threat, and in the rooms
## still ahead bleeding, what
## rooms do on the way in, and the most a cut-in still to come could do (as
## balance_sim.gd's bots plan for).
func _doom(episode: Episode, contestant: Contestant) -> int:
	# What this room will do to them as they leave it, as it stands.
	var doom := episode.threat_damage(contestant)
	for index in range(episode.room + 1, episode.room_count()):
		doom += contestant.bleed + episode.entry_damage(index)
	if episode.cut_in_room() >= 0:
		doom += episode.cut_in_worst(contestant) - contestant.bleed - episode.entry_damage(episode.cut_in_room())
	return doom


## Finishes the room on a copy with a simple greedy player: the hit that
## adds the most viewers on average per airtime, kill chance counted, until
## nothing adds any.
func _greedy_room(copy: Episode) -> void:
	for step in range(12):
		var best := {}
		var best_value := 0.0
		for hand_index in range(copy.hand.size()):
			var data := copy.card(hand_index)
			if not copy.playable(hand_index) or not (data.has("min") or data.has("coin") or data.has("half") or data.has("finish") or data.has("per_bleed")):
				continue
			var slots: Array[int] = [-1]
			if str(data["target"]) == "one":
				slots.clear()
				for slot in range(copy.contestants.size()):
					if copy.can_play(hand_index, slot):
						slots.append(slot)
			for slot in slots:
				var hit: Array[Contestant] = copy.standing()
				if slot >= 0:
					hit.assign([copy.contestants[slot]])
				if not _safe_enough(copy, copy.hand[hand_index], hit):
					continue
				var value := _expected_gain(copy, copy.hand[hand_index], hit) / maxf(0.5, float(data["cost"]))
				if value > best_value:
					best_value = value
					best = {"hand": hand_index, "target": slot}
		if best.is_empty() or copy.play(int(best["hand"]), int(best["target"])).is_empty():
			return


## Viewers a hit adds on average, close call and gasp counted, less what a
## death throws away.
func _expected_gain(episode: Episode, card_id: String, hit: Array[Contestant]) -> float:
	var gain := 0.0
	for contestant in hit:
		var now := float(Content.payout(contestant.hp, contestant.max_hp, contestant.spectacle, contestant.gasp, episode.sponsors, 1.0, episode.nailbiter(contestant)))
		var weight := episode.spectacle_weight(contestant)
		var risk := episode.gasp_chance(card_id, contestant)
		for outcome in episode.hit_outcomes(card_id, contestant):
			var damage := int(outcome["damage"])
			var hp := contestant.hp - damage
			var gasp := contestant.gasp + (risk * episode.gasp_rate() if hp > 0 else 0.0)
			gain += float(outcome["chance"]) * (Content.payout(maxi(0, hp), contestant.max_hp, contestant.spectacle + damage * weight, gasp, episode.sponsors, 1.0, gasp >= Content.NAILBITER_GASP or episode.deck_rule.has("full_jackpot")) - now)
			if hp <= 0:
				gain -= float(outcome["chance"]) * _later(contestant)
	return gain


## A corridor: the first option that can't kill anyone, else the last.
func _corridor(episode: Episode) -> void:
	var options := episode.encounter_options()
	if options.is_empty():
		return
	var pick := options.size() - 1
	for index in range(options.size()):
		if options[index]["enabled"] and (options[index]["risk"] as PackedStringArray).is_empty():
			pick = index
			break
	episode.resolve_encounter(pick)


# --- Between episodes ------------------------------------------------------------------

## A card's learned worth: viewers per airtime when played, or -1 if it has
## never been played.
func _worth(card_id: String) -> float:
	var record := _card(card_id)
	return float(record["gain"]) / float(record["airtime"]) if int(record["played"]) > 0 else -1.0


## Buys like a player who learns: the sponsor, then any card worth more than
## the deck's middle card (or never tried yet), then cuts the worst card it
## knows if the shop will.
func _shop(season: Season) -> void:
	if season.state != Season.State.PLAYING:
		return
	var worths: Array[float] = []
	for card_id in season.deck:
		worths.append(_worth(card_id))
	worths.sort()
	var middle := worths[worths.size() / 2] if not worths.is_empty() else 0.0
	if not season.pitch.is_empty():
		var pick := -1
		var pick_worth := middle
		for index in range(season.pitch.size()):
			var worth := _worth(season.pitch[index])
			if worth > pick_worth or (worth < 0.0 and pick < 0):
				pick = index
				pick_worth = maxf(worth, pick_worth)
		if pick >= 0:
			season.take_pitch(pick)
			_note_pitch("take")
		else:
			# Nothing worth adding: cut the weakest card it has seen played,
			# or punch up the strongest it can.
			var worst := ""
			var worst_worth := INF
			var best := -1
			var best_worth := -INF
			for index in range(season.deck.size()):
				var card_id := season.deck[index]
				var worth := _worth(card_id)
				if worth >= 0.0 and int(_card(card_id)["played"]) >= 3 and worth < worst_worth:
					worst = card_id
					worst_worth = worth
				if worth > best_worth and not Content.punch_preview(card_id).is_empty():
					best = index
					best_worth = worth
			if not worst.is_empty() and worst_worth < middle * 0.5 and season.pitch_cut(worst):
				_note_pitch("cut")
			elif best >= 0 and season.punch_up(best):
				_note_pitch("punch")
			else:
				season.pass_pitch()
				_note_pitch("pass")
	# The shop (and its cutting room) is open only after a shop night.
	if not season.shop_open:
		return
	var offers := season.shop_offers()
	if not str(offers["sponsor"]).is_empty():
		season.buy_sponsor(str(offers["sponsor"]))
	for card_id: String in offers["cards"]:
		if _worth(card_id) > middle or _worth(card_id) < 0.0:
			season.buy_card(card_id)
	if season.can_cut and season.deck.size() > Content.MIN_DECK + 2:
		var worst := ""
		var worst_worth := INF
		for card_id in season.deck:
			var worth := _worth(card_id)
			if worth >= 0.0 and int(_card(card_id)["played"]) >= 3 and worth < worst_worth:
				worst = card_id
				worst_worth = worth
		if not worst.is_empty() and worst_worth < middle * 0.5:
			season.cut_card(worst)


func _backstage(season: Season) -> void:
	var options := season.backstage_options()
	if options.is_empty():
		return
	var effects: Array = Content.BACKSTAGE[season.backstage_event]["options"]
	var pick := -1
	for index in range(options.size()):
		if options[index]["enabled"] and not effects[index].has("subject_out"):
			pick = index
	season.resolve_backstage(pick)


func _bribes(season: Season) -> void:
	if season.state != Season.State.PLAYING:
		return
	var keep := int(Content.DEFIANCE_TIERS[1]["from"]) - 1
	for contestant in season.group:
		while contestant.is_alive() and contestant.defiance > keep and season.bribe(contestant):
			pass


# --- Measuring ------------------------------------------------------------------------

func _card(card_id: String) -> Dictionary:
	if not _cards.has(card_id):
		_cards[card_id] = {"in_hand": 0, "played": 0, "gain": 0.0, "airtime": 0, "edge": 0.0}
	return _cards[card_id]


func _unique(list: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for item in list:
		if not out.has(item):
			out.append(item)
	return out


## Where an episode's viewers come from, before an executive order or a
## dead favourite takes its share.
func _count_sources(episode: Episode) -> void:
	var results := episode.results()
	var before := 0.0
	for row: Dictionary in results["rows"]:
		var contestant: Contestant = row["contestant"]
		var viewers := float(row["viewers"])
		before += viewers
		if contestant.escaped:
			_sources["escaped"] += viewers
		elif contestant.hp <= 0:
			_sources["dead"] += viewers
		else:
			var plain := float(Content.payout(contestant.hp, contestant.max_hp, contestant.spectacle, 0.0, episode.sponsors, 1.0, episode.nailbiter(contestant))) * float(row["brink"])
			_sources["gasp"] += viewers - plain
			_sources["brink" if contestant.hp == 1 else "alive"] += plain
	for key: String in ["bonus", "encounters", "head_start", "unrest_bonus", "mutiny", "fan_club"]:
		_sources["extras"] += float(results[key])
		before += float(results[key])
	# The buzz multiplies all of it.
	_sources["buzz"] += before * (float(results["buzz"]) - 1.0)
	_buzz_total += float(results["buzz"])
	_buzz_episodes += 1
	var moments: Dictionary = results["buzz_moments"]
	for kind: String in moments:
		_buzz_moments[kind] = int(_buzz_moments.get(kind, 0)) + int(moments[kind])


## The kinds of card in a deck, counted.
func _kinds(deck: Array[String]) -> Dictionary:
	var out := {}
	for card_id in deck:
		var kind := Content.kind_of(Content.card(card_id))
		out[kind] = int(out.get(kind, 0)) + 1
	out["_cards"] = deck.duplicate()
	return out


func _report(seasons: int, renewed: int, deaths: int, episodes: int, viewers: Array[Array], targets: Array[int], passed: Array[int], took: int) -> void:
	print("== loop report: %d seasons, %s, deck %s%s%s, %d tries a play, takes up to %d%% kill chance (%.1f s a season) ==" % [seasons, "new showrunner" if _fresh else "everything unlocked", _deck, ", pitch" if _pitch else "", [", regular route", ", risky route", ", dangerous route"][_route] + (", shop nights" if _shopper else ""), _tries, roundi(_risk * 100.0), took / 1000.0 / maxi(1, seasons)])
	print("renewed %d of %d  ·  %.2f deaths an episode (%s)" % [renewed, seasons, deaths / float(maxi(1, episodes)), ", ".join(_death_causes.keys().map(func(key: String) -> String: return "%s %d" % [key, int(_death_causes[key])]))])
	for index in range(viewers.size()):
		var list: Array = viewers[index]
		if list.is_empty():
			continue
		list.sort()
		print("  episode %d  target %6d  played %3d  median %7d  (%.1fx the target)  passed %3d" % [index + 1, targets[index], list.size(), int(list[list.size() / 2]), float(list[list.size() / 2]) / maxf(1.0, targets[index]), passed[index]])
	print("")
	print("CHOICES: %d decisions, %d plays (%d%% set-ups, heals or room cards; %d%% could kill)" % [_decisions, _plays, roundi(100.0 * _set_ups / maxi(1, _plays)), roundi(100.0 * _risky_plays / maxi(1, _plays))])
	print("  with two or more plays worth making: %d (%d%% of decisions)" % [_contested, roundi(100.0 * _contested / maxi(1, _decisions))])
	print("  best beat the next best by <5%%: %d  ·  5-15%%: %d  ·  15-35%%: %d  ·  >35%%: %d" % _gaps)
	print("  other plays within %d%% of the best, per contested decision: %.2f" % [roundi(CLOSE * 100.0), _close_options / float(maxi(1, _contested))])
	print("")
	var total := 0.0
	for key: String in _sources:
		total += float(_sources[key])
	var parts := PackedStringArray()
	for key: String in ["brink", "alive", "gasp", "dead", "escaped", "extras", "buzz"]:
		parts.append("%s %d%%" % [{"brink": "at 1 HP", "alive": "alive above 1 HP", "gasp": "gasps", "dead": "deaths", "escaped": "escapes", "extras": "bonuses", "buzz": "the buzz"}[key], roundi(100.0 * float(_sources[key]) / maxf(1.0, total))])
	print("VIEWERS COME FROM: " + "  ·  ".join(parts))
	var per := func(kind: String) -> String: return "%.2f" % (int(_buzz_moments.get(kind, 0)) / float(maxi(1, _buzz_episodes)))
	print("BUZZ: x%.2f at the end of an episode on average  ·  per episode: scares %s, jackpots %s, set-ups paid off %s, warm-ups %s" % [_buzz_total / float(maxi(1, _buzz_episodes)), per.call("scare"), per.call("jackpot"), per.call("payoff"), per.call("warmup")])
	print("")
	print("CARDS (in hand = decisions it was there for; play rate; viewers it adds straight away per airtime; edge = viewers per play over letting the greedy player carry on):")
	var ids: Array = _cards.keys()
	ids.sort_custom(func(first: String, second: String) -> bool: return _worth(first) > _worth(second))
	for card_id: String in ids:
		var record: Dictionary = _cards[card_id]
		if int(record["in_hand"]) < 5:
			continue
		var data := Content.card(card_id)
		var plays := int(record["played"])
		print("  %-26s %-6s cost %d  in hand %5d  played %4d (%3d%%)  worth %7s  edge %7s" % [str(data["name"]), Content.kind_of(data), int(data["cost"]), int(record["in_hand"]), plays, roundi(100.0 * plays / maxi(1, int(record["in_hand"]))), "%d" % roundi(_worth(card_id)) if plays > 0 else "never", "%d" % roundi(float(record["edge"]) / plays) if plays > 0 else "-"])
	print("")
	var kinds := {}
	for deck in _final_decks:
		for kind: String in deck:
			if kind != "_cards":
				kinds[kind] = float(kinds.get(kind, 0.0)) + float(deck[kind]) / _final_decks.size()
	var kind_parts := PackedStringArray()
	for kind: String in kinds:
		kind_parts.append("%s %.1f" % [kind, float(kinds[kind])])
	print("FINAL DECKS, average cards of each kind: " + "  ·  ".join(kind_parts))
	if not _pitches.is_empty():
		print("  the writers' pitch: took a card %d, punched one up %d, cut one %d, passed %d" % [int(_pitches.get("take", 0)), int(_pitches.get("punch", 0)), int(_pitches.get("cut", 0)), int(_pitches.get("pass", 0))])
	var overlap := 0.0
	var pairs := 0
	for first in range(_final_decks.size()):
		for second in range(first + 1, _final_decks.size()):
			overlap += _jaccard(_final_decks[first]["_cards"], _final_decks[second]["_cards"])
			pairs += 1
	print("  two seasons' final decks share %d%% of their distinct cards on average (100%% = the same deck)" % roundi(100.0 * overlap / maxi(1, pairs)))
	var added := 0.0
	var added_pairs := 0
	for first in range(_added.size()):
		for second in range(first + 1, _added.size()):
			if not _added[first].is_empty() and not _added[second].is_empty():
				added += _jaccard(_added[first], _added[second])
				added_pairs += 1
	print("  and the cards two seasons added along the way share %d%%" % roundi(100.0 * added / maxi(1, added_pairs)))


func _jaccard(first: Array, second: Array) -> float:
	var a := {}
	var b := {}
	for card_id: String in first:
		a[card_id] = true
	for card_id: String in second:
		b[card_id] = true
	var both := 0
	for card_id: String in a:
		if b.has(card_id):
			both += 1
	var either := a.size() + b.size() - both
	return float(both) / maxf(1.0, either)


# --- Copying an episode -------------------------------------------------------------------

## A copy of `episode` that can be played forward without touching the real
## one: every variable is copied, every contestant is copied once (and
## every reference to them points at the copy), and its dice are fresh,
## seeded with `seed_value`.
func _clone(episode: Episode, seed_value: int) -> Episode:
	var map := {}
	var copy := Episode.new([] as Array[Contestant], [] as Array[String], [], RandomNumberGenerator.new(), [] as Array[String], {})
	for property: Dictionary in episode.get_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0:
			continue
		var name := str(property["name"])
		copy.set(name, _copy(episode.get(name), map))
	var dice := RandomNumberGenerator.new()
	dice.seed = seed_value
	copy.set("_rng", dice)
	return copy


func _copy(value: Variant, map: Dictionary) -> Variant:
	if value is Contestant:
		return _copy_contestant(value, map)
	if value is RandomNumberGenerator:
		return value
	if value is Array:
		var array: Array = value
		var out: Array = array.duplicate()
		for index in range(out.size()):
			out[index] = _copy(array[index], map)
		return out
	if value is Dictionary:
		var dictionary: Dictionary = value
		var out := {}
		for key: Variant in dictionary:
			out[_copy(key, map)] = _copy(dictionary[key], map)
		return out
	return value


func _copy_contestant(contestant: Contestant, map: Dictionary) -> Contestant:
	if map.has(contestant):
		return map[contestant]
	var copy := Contestant.new()
	map[contestant] = copy
	# The perk and the prop last: a Loyal contestant's defiance can't be set
	# upward once they are in place.
	var last: Array[String] = ["perk", "gear"]
	for property: Dictionary in contestant.get_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0 or last.has(str(property["name"])):
			continue
		copy.set(str(property["name"]), _copy(contestant.get(str(property["name"])), map))
	for name in last:
		copy.set(name, contestant.get(name))
	return copy


## Counts what the bot did with each writers' pitch.
func _note_pitch(what: String) -> void:
	_pitches[what] = int(_pitches.get(what, 0)) + 1
