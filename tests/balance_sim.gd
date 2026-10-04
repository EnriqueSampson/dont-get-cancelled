extends SceneTree

## Plays many seasons with three bots and reports viewers per episode against
## the targets:
##   cautious  takes the best-paying play that can't kill anyone;
##   gambler   takes the best-paying play on average, kill chance included,
##             counting what a contestant would be worth in later episodes;
##   butcher   hits the weakest contestant as hard as it can.
## The gambler should out-earn the cautious bot, and the butcher should get
## cancelled. None of them heals. Between episodes they buy the sponsor
## and any card that hurts, and then bribe (see _bribes).
##   godot --headless --path . --script res://tests/balance_sim.gd -- [seasons] [fresh] [chairs4|chairs5]
## With "fresh", every season is a new showrunner's: only the starting pool,
## no Network perks, and a group of three ("chairs4" and "chairs5" give that
## profile the Talent Agency's chairs). With "risky" or "dangerous", the
## bots always take that route to an episode, not the regular one. Without it, everything is unlocked. With "plug", every
## season has the resistance's kill switch: the cautious bot pulls the plug
## on every death it can, the gambler only to save someone already known,
## and the butcher never. Name a deck (an id in Content.DECKS: "wired",
## "slowburn", ...) to start every season with it. The writers' pitch comes
## after every episode (the bots take the first card in it that hurts, or
## pass); "nopitch" turns it off. "sweeps=N" plays every season at that
## level of the sweeps ladder (Content.SWEEPS).

const BOTS: Array[String] = ["cautious", "gambler", "butcher"]
## Roughly what a living contestant brings in per later episode, in viewers.
const FUTURE_WORTH := 40000.0


## Episodes still to come after the one being played.
var _episodes_left := 0
## Whether seasons are played from a new profile, and with the kill switch.
var _fresh := false
var _plug := false
## The Talent Agency's chairs the fresh profile has bought.
var _chairs: Array[String] = []
## Which of the routes on offer the bots take.
var _route := 0
## The deck every season starts with, and whether the writers pitch.
var _deck := "house"
var _pitch := false
var _sweeps := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var seasons := int(args[0]) if not args.is_empty() else 200
	_fresh = args.has("fresh")
	_plug = args.has("plug")
	_route = 2 if args.has("dangerous") else (1 if args.has("risky") else 0)
	_pitch = not args.has("nopitch")
	for arg in args:
		if Content.DECKS.has(arg):
			_deck = arg
		elif arg.begins_with("sweeps="):
			_sweeps = int(arg.substr(7))
	if args.has("chairs4") or args.has("chairs5"):
		_chairs.append_array(["agency", "chair4"])
	if args.has("chairs5"):
		_chairs.append("chair5")
	for bot in BOTS:
		_run(bot, seasons)
	quit()


func _run(bot: String, seasons: int) -> void:
	var reached: Array[int] = []
	# Counted against each season's own target: a backstage deal can move it.
	var passed: Array[int] = []
	var viewers: Array[Array] = []
	for episode_index in range(Content.EPISODE_TARGETS.size()):
		reached.append(0)
		passed.append(0)
		viewers.append([])
	var renewed := 0
	var hits: Array[int] = []
	var smashes: Array[int] = []
	var targets: Array[int] = []
	for episode_index in range(Content.EPISODE_TARGETS.size()):
		hits.append(0)
		smashes.append(0)
		targets.append(0)
	var deaths := 0
	var left_over := 0
	var plugs := 0
	var episodes := 0
	for seed_value in range(1, seasons + 1):
		var profile: Profile = null
		if _fresh:
			profile = Profile.new()
			profile.bought.append_array(_chairs)
		var season := Season.new(seed_value, profile, "standard", _deck)
		season.apply_sweeps(_sweeps)
		season.plugs = 1 if _plug else 0
		if not _pitch:
			season.pitch_size = 0
		var guard := 0
		while season.state == Season.State.PLAYING and guard < 50:
			guard += 1
			var index := season.episode_index
			reached[index] += 1
			episodes += 1
			season.choose_route(_route)
			var episode := season.begin_episode()
			_episodes_left = season.episode_count() - 1 - season.episode_index
			_play_episode(episode, bot)
			var target := season.target()
			var results := season.end_episode()
			viewers[index].append(int(results["total"]))
			if int(results["total"]) >= target:
				passed[index] += 1
			targets[index] = target
			match str((results["tier"] as Dictionary).get("id", "")):
				"hit":
					hits[index] += 1
				"smash":
					smashes[index] += 1
			_shop(season)
			_backstage(season, bot)
			_bribes(season, bot)
		deaths += season.deaths
		plugs += season.plugs_pulled
		left_over += season.budget
		if season.state == Season.State.RENEWED:
			renewed += 1
	print("== %s ==" % bot)
	for index in range(Content.EPISODE_TARGETS.size()):
		var list: Array = viewers[index]
		list.sort()
		var median := int(list[list.size() / 2]) if not list.is_empty() else 0
		print("episode %d  target %6d  reached %3d  median %6d  passed %3d  hit %3d  smash %3d" % [index + 1, targets[index], reached[index], median, passed[index], hits[index], smashes[index]])
	print("renewed %d of %d seasons  ·  %.1f deaths per episode  ·  $%d unspent a season%s" % [renewed, seasons, deaths / float(maxi(1, episodes)), left_over / maxi(1, seasons), "  ·  %.2f plugs pulled per episode" % (plugs / float(maxi(1, episodes))) if _plug else ""])


func _play_episode(episode: Episode, bot: String) -> void:
	while true:
		var best := _best_play(episode, bot)
		var plays := 0
		while not best.is_empty():
			# A play that does nothing would be chosen again for ever.
			plays += 1
			var events := episode.play(int(best["hand"]), int(best["target"]))
			if events.is_empty() or plays > 200:
				printerr("%s is stuck on %s (hand %s, airtime %d)" % [bot, best, episode.hand, episode.airtime])
				break
			_decide_plug(episode, bot, events)
			best = _best_play(episode, bot)
		if episode.is_last_room():
			return
		# In a corridor the cautious bot takes the last, quiet option; the
		# others take the first, if it's open to them.
		var options := episode.encounter_options()
		if not options.is_empty():
			var bold: bool = bot != "cautious" and options[0]["enabled"] and (bot == "butcher" or (options[0]["risk"] as PackedStringArray).is_empty())
			_decide_plug(episode, bot, episode.resolve_encounter(0 if bold else options.size() - 1))
		var walked := episode.next_room()
		_decide_plug(episode, bot, walked)


## Whether to pull the plug on a death the bot just dealt: the cautious bot
## always does, the gambler for someone the audience already knows or
## favours, the butcher never.
func _decide_plug(episode: Episode, bot: String, events: Array[Dictionary]) -> void:
	var victim := episode.plug_victim()
	if victim == null:
		return
	if bot == "cautious" or (bot == "gambler" and (victim.fame > 0 or victim == episode.favourite)):
		episode.pull_plug(events)
	else:
		episode.let_it_air()


## The bot's next play as {hand, target, cost}, or {} to move on. Before a
## hit, the cautious bot and the gambler set it up with Guilt Trip and Laugh
## Track when they hold them.
func _best_play(episode: Episode, bot: String) -> Dictionary:
	var best := {}
	var best_value := 0.0
	for hand_index in range(episode.hand.size()):
		var card_id := episode.hand[hand_index]
		var data := episode.card(hand_index)
		var cost := int(data["cost"])
		# playable() also rules out cards an executive order forbids.
		if not episode.playable(hand_index) or not _hurts(data):
			continue
		var targets: Array[int] = [-1]
		if str(data["target"]) == "one":
			targets.clear()
			for slot in range(episode.contestants.size()):
				if episode.standing().has(episode.contestants[slot]):
					targets.append(slot)
		for target in targets:
			var hit: Array[Contestant] = episode.standing()
			if target >= 0:
				hit.assign([episode.contestants[target]])
			var value := (_carnage(episode, card_id, hit) if bot == "butcher" else _expected_gain(episode, card_id, hit, bot == "gambler")) / maxf(0.5, float(cost))
			if value > best_value:
				best = {"hand": hand_index, "target": target, "cost": cost}
				best_value = value
	if best.is_empty() or bot == "butcher":
		return best
	for hand_index in range(episode.hand.size()):
		var data := episode.card(hand_index)
		var cost := int(data["cost"])
		if not episode.playable(hand_index):
			continue
		if data.has("spotlight") and int(best["target"]) >= 0 and episode.contestants[int(best["target"])].spotlight <= 1.0:
			return {"hand": hand_index, "target": int(best["target"]), "cost": cost}
		if data.has("room_bonus") and episode.room_bonus == 0.0 and episode.airtime >= cost + int(best["cost"]):
			return {"hand": hand_index, "target": -1, "cost": cost}
	return best


## Viewers the play adds on average, counting the close call, the gasp and
## what a death throws away. Negative if `allow_risk` is off and it could kill.
func _expected_gain(episode: Episode, card_id: String, hit: Array[Contestant], allow_risk: bool) -> float:
	var gain := 0.0
	for contestant in hit:
		var risk := episode.kill_chance(card_id, contestant)
		if risk > 0.0 and not allow_risk:
			return -1.0
		var doom := _doom(episode, contestant)
		var now := float(Content.payout(contestant.hp - doom, contestant.max_hp, contestant.spectacle, contestant.gasp, episode.sponsors, 1.0, episode.nailbiter(contestant)))
		var weight := episode.spectacle_weight(contestant)
		for outcome in episode.hit_outcomes(card_id, contestant):
			var damage := int(outcome["damage"])
			# With no kill chance, a lethal roll is one Ogre-Shield will catch.
			if damage >= contestant.hp and risk == 0.0:
				damage = contestant.hp - 1
			var hp := contestant.hp - damage
			var gasp := contestant.gasp + (episode.gasp_chance(card_id, contestant) * episode.gasp_rate() if hp > 0 else 0.0)
			gain += float(outcome["chance"]) * (Content.payout(hp - doom if hp > 0 else 0, contestant.max_hp, contestant.spectacle + damage * weight, gasp, episode.sponsors, 1.0, gasp >= Content.NAILBITER_GASP or episode.deck_rule.has("full_jackpot")) - now)
			if hp <= 0:
				# A death also throws away what they'd have earned later, as a
				# better-known contestant each time.
				gain -= float(outcome["chance"]) * _episodes_left * FUTURE_WORTH
	return gain


## Damage `contestant` can't avoid in the rooms still ahead: their bleeding
## and anything a room does on the way in. The bots plan to land 1 HP above
## it. While another desk's cut-in is still to come, they also keep everyone
## above the most it could do: it lands on someone at random.
func _doom(episode: Episode, contestant: Contestant) -> int:
	# What this room will do to them as they leave it, as it stands.
	var doom := episode.threat_damage(contestant)
	for index in range(episode.room + 1, episode.room_count()):
		doom += contestant.bleed + episode.entry_damage(index)
	if episode.cut_in_room() >= 0:
		# cut_in_worst() counts that room's bleeding and entry damage, as the
		# loop above already has.
		doom += episode.cut_in_worst(contestant) - contestant.bleed - episode.entry_damage(episode.cut_in_room())
	return doom


## What the butcher wants: a likely kill first, then the biggest hit on the
## weakest contestant.
func _carnage(episode: Episode, card_id: String, hit: Array[Contestant]) -> float:
	var value := 0.0
	for contestant in hit:
		value += episode.kill_chance(card_id, contestant) * 100.0 + episode.damage_range(card_id, contestant).y + 20.0 / contestant.hp
	return value


func _shop(season: Season) -> void:
	if season.state != Season.State.PLAYING:
		return
	if not season.pitch.is_empty():
		var taken := false
		for index in range(season.pitch.size()):
			if _hurts(Content.CARDS[season.pitch[index]]):
				taken = season.take_pitch(index)
				break
		if not taken:
			season.pass_pitch()
	# The shop is open only after a shop night.
	if not season.shop_open:
		return
	var offers := season.shop_offers()
	if not str(offers["sponsor"]).is_empty():
		season.buy_sponsor(str(offers["sponsor"]))
	for card_id in offers["cards"]:
		if _hurts(Content.CARDS[card_id]):
			season.buy_card(card_id)


## Before the next casting call the bots pay off grudges with what the shop
## left them: the cautious bot every point it can, the gambler only what
## would have someone Defiant or worse, the butcher nothing.
func _bribes(season: Season, bot: String) -> void:
	if season.state != Season.State.PLAYING or bot == "butcher":
		return
	var keep := 0 if bot == "cautious" else int(Content.DEFIANCE_TIERS[1]["from"]) - 1
	for contestant in season.group:
		while contestant.is_alive() and contestant.defiance > keep and season.bribe(contestant):
			pass


## Backstage, the cautious bot takes the last option that keeps everyone
## (usually the quiet one) and the others the first they can pay for.
func _backstage(season: Season, bot: String) -> void:
	var options := season.backstage_options()
	if options.is_empty():
		return
	var effects: Array = Content.BACKSTAGE[season.backstage_event]["options"]
	var pick := -1
	for index in range(options.size()):
		if options[index]["enabled"] and not effects[index].has("subject_out") and (pick < 0 or bot == "cautious"):
			pick = index
	season.resolve_backstage(pick)


## Whether a card deals damage. The bots ignore the rest, except Guilt Trip
## and Laugh Track.
func _hurts(data: Dictionary) -> bool:
	return data.has("min") or data.has("coin") or data.has("half")
