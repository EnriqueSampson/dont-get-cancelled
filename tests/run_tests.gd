extends SceneTree

## Headless rule checks. Exit code = failure count.
##   godot --headless --path . --script res://tests/run_tests.gd

var _checks := 0
var _failures := 0


func _initialize() -> void:
	_test_close_call()
	_test_hits_and_perks()
	_test_ogre_and_shield()
	_test_episode_flow()
	_test_season_flow()
	print("%s: %d of %d checks" % ["PASS" if _failures == 0 else "FAIL", _checks - _failures, _checks])
	quit(_failures)


func _test_close_call() -> void:
	_check(Content.close_call_multiplier(1, 20, []) == 10.0 and Content.close_call_multiplier(1, 20, ["thread"]) == 20.0, "exactly 1 HP is the jackpot (x20 with Thread & Needle)")
	_check(Content.close_call_multiplier(3, 20, []) == 5.0 and Content.close_call_multiplier(6, 20, []) == 3.0 and Content.close_call_multiplier(10, 20, []) == 1.5 and Content.close_call_multiplier(18, 20, []) == 1.0, "the payout falls as health rises")
	_check(Content.close_call_multiplier(0, 20, []) == 0.0, "the dead pay no close-call bonus")


func _test_hits_and_perks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var plain := _contestant("plain", 20)
	var tough := _contestant("tough", 20)
	var fragile := _contestant("fragile", 20)
	var episode := Episode.new([plain, tough, fragile] as Array[Contestant], ["laser", "laser", "laser"] as Array[String], [], rng)
	episode.play(0, 0)
	episode.play(0, 1)
	episode.play(0, 2)
	_check(plain.hp == 18 and tough.hp == 19 and fragile.hp == 17, "a laser does exactly 2; tough takes 1 less, fragile 1 more")
	_check(is_equal_approx(plain.spectacle, 2.0) and episode.airtime == 0, "damage becomes spectacle, cards spend airtime")
	var dramatic := _contestant("dramatic", 20)
	var spot := Episode.new([dramatic] as Array[Contestant], ["guilt", "laser"] as Array[String], [], rng)
	spot.play(spot.hand.find("guilt"), 0)
	spot.play(spot.hand.find("laser"), 0)
	_check(is_equal_approx(dramatic.spectacle, 2.0 * 2.0 * 1.5), "Guilt Trip doubles spectacle; dramatic adds half again")
	var chilled := _contestant("tough", 20)
	var preview := Episode.new([chilled] as Array[Contestant], ["blade"] as Array[String], ["splat"], rng)
	chilled.chill = 3
	_check(preview.damage_range("blade", chilled) == Vector2i(3 + 3 + 1 - 1, 7 + 3 + 1 - 1) and preview.damage_range("bandage", chilled) == Vector2i.ZERO and preview.damage_range("coin", chilled).x == 0, "the risk preview counts chill, sponsors and perks")


func _test_ogre_and_shield() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	var target := _contestant("plain", 3)
	var episode := Episode.new([target] as Array[Contestant], ["wrecking", "wrecking"] as Array[String], ["ogre"], rng)
	episode.airtime = 10
	var events := episode.play(0, 0)
	_check(target.hp == 1 and events.any(func(event: Dictionary) -> bool: return event["kind"] == "saved"), "Ogre-Shield turns a lethal hit into 1 HP")
	episode.play(0, 0)
	_check(not target.is_alive(), "Ogre-Shield works once per episode")
	var shielded := _contestant("plain", 20)
	shielded.shielded = true
	var guarded := Episode.new([shielded] as Array[Contestant], ["blade"] as Array[String], [], rng)
	shielded.shielded = true
	guarded.play(0, 0)
	_check(shielded.hp == 20 and not shielded.shielded, "a shield blocks one hit")


func _test_episode_flow() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var group: Array[Contestant] = [_contestant("plain", 20), _contestant("plain", 20)]
	var episode := Episode.new(group, Content.STARTING_DECK, [], rng)
	_check(episode.hand.size() == Content.OPENING_HAND and episode.airtime == Content.AIRTIME_PER_ROOM, "an episode opens with a hand and airtime")
	var steps := 0
	while not episode.is_last_room():
		episode.next_room()
		steps += 1
	_check(steps == Content.ROOMS.size() - 1 and episode.hand.size() == mini(Content.MAX_HAND, Content.OPENING_HAND + steps * Content.DRAW_PER_ROOM), "each room draws more cards, up to the hand limit")
	group[0].hp = 1
	group[0].spectacle = 10.0
	group[1].hp = 0
	group[1].spectacle = 10.0
	var results := episode.results()
	_check(results["total"] == 10 * 10 * Content.VIEWERS_PER_SPECTACLE + roundi(10 * Content.SHOCK_MULTIPLIER * Content.VIEWERS_PER_SPECTACLE), "a 1 HP survivor pays x10; a death pays the shock once")


func _test_season_flow() -> void:
	var season := Season.new(42)
	_check(season.cast.size() == Content.CAST_SIZE, "a season rolls a cast of 100")
	var episode := season.begin_episode()
	_check(episode.contestants.size() == Content.GROUP_SIZE and season.remaining() == Content.CAST_SIZE, "the first group comes from the cast")
	for contestant in episode.contestants:
		contestant.spectacle = 50.0
		contestant.hp = 1
	var results := season.end_episode()
	_check(results["passed"] and season.episode_index == 1 and season.budget > 0, "beating the target moves to the next episode with a budget")
	_check(season.group[0].fame == 1 and season.group[0].hp > 1, "survivors gain fame and heal between episodes")
	var next := season.begin_episode()
	_check(next.contestants[0] == season.group[0] and next.contestants.size() == Content.GROUP_SIZE, "survivors return; the group refills from the cast")
	var results_fail := season.end_episode()
	_check(not results_fail["passed"] and season.state == Season.State.CANCELLED, "missing the target cancels the show")
	var shop := Season.new(7)
	shop.budget = 1000
	var offers := shop.shop_offers()
	_check((offers["cards"] as Array).size() == 3 and shop.buy_sponsor(str(offers["sponsor"])) and shop.buy_card(offers["cards"][0]), "the shop sells cards and sponsors")


func _contestant(perk: String, hp: int) -> Contestant:
	var contestant := Contestant.new()
	contestant.display_name = perk
	contestant.perk = perk
	contestant.max_hp = hp
	contestant.hp = hp
	return contestant


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAILED: " + description)
