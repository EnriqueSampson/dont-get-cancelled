extends SceneTree

## Headless rule checks. Exit code = failure count.
##   godot --headless --path . --script res://tests/run_tests.gd

var _checks := 0
var _failures := 0
var _finished := false


func _initialize() -> void:
	for test: Callable in [_test_close_call, _test_hits_and_perks, _test_ogre_and_shield, _test_kill_chance, _test_gasp, _test_rooms, _test_statuses, _test_new_cards, _test_nerves, _test_new_sponsors, _test_fame_and_fatigue, _test_orders, _test_star_acts, _test_defiance, _test_encounters, _test_casting_and_desks, _test_network_tree, _test_profile_seasons, _test_reruns, _test_stitching, _test_demands, _test_favourite, _test_season_save, _test_trust_and_resistance, _test_story, _test_episode_flow, _test_season_flow, _test_backstage, _test_cut_in, _test_showdown, _test_daily, _test_defiance_build, _test_segments_and_luck, _test_backlot_cards, _test_new_perks, _test_backlot_sponsors_and_rooms, _test_new_orders_and_demands, _test_trees, _test_save_slots, _test_ranks_and_desk, _test_kill_switch, _test_room_props, _test_channel_13, _test_wardrobe_and_types, _test_coming_back, _test_props, _test_barks, _test_sounds, _test_overexposure_and_worth, _test_rarity, _test_first_season, _test_decks_and_pitch, _test_buzz, _test_departments, _test_cancelled_lines, _test_sweeps_and_history, _test_one_man_show, _test_quirks_and_breaking_point, _test_his_will, _test_his_wardrobe, _test_his_story, _test_tools, _test_early_stakes, _test_shop_nights, _test_room_threats]:
		_run(test)
	print("%s: %d of %d checks" % ["PASS" if _failures == 0 else "FAIL", _checks - _failures, _checks])
	quit(_failures)


## Runs one test. A script error stops a test where it is without failing
## anything, so each test sets _finished on its last line and one that
## doesn't is counted as a failure.
func _run(test: Callable) -> void:
	_finished = false
	test.call()
	if not _finished:
		_checks += 1
		_failures += 1
		printerr("FAILED: %s stopped early on a script error" % test.get_method())


func _test_close_call() -> void:
	_check(Content.close_call_multiplier(1, 20, []) == 10.0 and Content.close_call_multiplier(1, 20, ["thread"]) == 20.0, "exactly 1 HP is the jackpot (x20 with Thread & Needle)")
	_check(Content.close_call_multiplier(3, 20, []) == 5.0 and Content.close_call_multiplier(6, 20, []) == 3.0 and Content.close_call_multiplier(10, 20, []) == 1.5 and Content.close_call_multiplier(18, 20, []) == 1.0, "the payout falls as health rises")
	_check(Content.close_call_multiplier(0, 20, []) == 0.0, "the dead pay no close-call bonus")
	_finished = true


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
	var spotlit := _contestant("plain", 20)
	var spot := Episode.new([spotlit] as Array[Contestant], ["guilt", "laser"] as Array[String], [], rng)
	spot.play(spot.hand.find("guilt"), 0)
	spot.play(spot.hand.find("laser"), 0)
	_check(is_equal_approx(spotlit.spectacle, 2.0 * 2.0), "Guilt Trip doubles spectacle")
	var chilled := _contestant("tough", 20)
	var preview := Episode.new([chilled] as Array[Contestant], ["blade"] as Array[String], ["splat"], rng)
	chilled.chill = 3
	_check(preview.damage_range("blade", chilled) == Vector2i(3 + 3 + 1 - 1, 7 + 3 + 1 - 1) and preview.damage_range("bandage", chilled) == Vector2i.ZERO and preview.damage_range("coin", chilled).x == 0, "the risk preview counts chill, sponsors and perks")
	_finished = true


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
	_finished = true


func _test_kill_chance() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var weak := _contestant("plain", 5)
	var lucky := _contestant("lucky", 5)
	var healthy := _contestant("plain", 20)
	var guarded := _contestant("plain", 5)
	guarded.shielded = true
	var episode := Episode.new([weak, lucky, healthy, guarded] as Array[Contestant], ["blade"] as Array[String], [], rng)
	guarded.shielded = true
	_check(is_equal_approx(episode.kill_chance("blade", weak), 0.6), "a 3-7 blade kills a 5 HP contestant on three rolls in five")
	_check(is_equal_approx(episode.kill_chance("blade", lucky), 0.45), "a lucky contestant's dodge lowers the kill chance")
	_check(episode.kill_chance("blade", healthy) == 0.0 and episode.kill_chance("blade", guarded) == 0.0 and episode.kill_chance("bandage", weak) == 0.0, "no kill chance against the healthy or the shielded, or from a heal")
	_check(is_equal_approx(episode.kill_chance("coin", weak), 0.5) and is_equal_approx(episode.kill_chance("laser", _contestant("plain", 2)), 1.0), "a coin flip is 50%; a certain kill is 100%")
	var total := 0.0
	for outcome in episode.hit_outcomes("blade", lucky):
		total += float(outcome["chance"])
	_check(is_equal_approx(total, 1.0) and episode.hit_outcomes("guilt", weak).is_empty(), "a card's outcomes add up to 1; a harmless card has none")
	var first := _contestant("plain", 1)
	var second := _contestant("plain", 1)
	var insured := Episode.new([first, second] as Array[Contestant], ["papercuts"] as Array[String], ["ogre"], rng)
	_check(insured.kill_chance("laser", first) == 0.0 and insured.kill_chance("papercuts", first) == 0.0 and is_equal_approx(insured.kill_chance("papercuts", second), 1.0), "Ogre-Shield covers the first lethal hit, not the second")
	_finished = true


func _test_gasp() -> void:
	var survived := false
	var died := false
	for seed_value in range(1, 60):
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var target := _contestant("plain", 5)
		var episode := Episode.new([target] as Array[Contestant], ["blade"] as Array[String], [], rng)
		var events := episode.play(0, 0)
		var gasped := events.any(func(event: Dictionary) -> bool: return event["kind"] == "gasp")
		var row: Dictionary = episode.results()["rows"][0]
		if target.is_alive() and not survived:
			survived = true
			var expected := roundi(target.spectacle * Content.close_call_multiplier(target.hp, target.max_hp, []) * (1.0 + 0.6 * Content.GASP_PER_KILL_CHANCE) * Content.VIEWERS_PER_SPECTACLE)
			_check(gasped and is_equal_approx(target.gasp, 0.6 * Content.GASP_PER_KILL_CHANCE) and int(row["viewers"]) == expected, "surviving a 60% kill chance pays a gasp bonus on top of the close call")
		elif not target.is_alive() and not died:
			died = true
			_check(not gasped and int(row["viewers"]) == roundi(target.spectacle * Content.SHOCK_MULTIPLIER * Content.VIEWERS_PER_SPECTACLE) and float(row["gasp"]) == 0.0, "a death pays the shock and no gasp")
	_check(survived and died, "the gasp check saw both a survivor and a death")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var safe := _contestant("plain", 20)
	var calm := Episode.new([safe] as Array[Contestant], ["blade"] as Array[String], [], rng)
	var calm_events := calm.play(0, 0)
	_check(safe.gasp == 0.0 and not calm_events.any(func(event: Dictionary) -> bool: return event["kind"] == "gasp"), "a hit that couldn't kill earns no gasp")
	safe.gasp = 1.0
	safe.reset_for_episode()
	_check(safe.gasp == 0.0, "gasps reset between episodes")
	_finished = true


func _test_rooms() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	var every: Array[String] = []
	var drawn := Content.draw_rooms(rng, Content.available(Content.ROOMS, every, true))
	_check(drawn.size() == Content.ROOMS_PER_EPISODE and drawn[0] == Content.FIRST_ROOM and drawn[drawn.size() - 1] == Content.LAST_ROOM and _distinct_middle(drawn), "an episode runs the first room, different middle rooms and the finale")
	_check(Content.draw_rooms(rng, Content.available(Content.ROOMS, every, false)).all(func(room_id: String) -> bool: return int(Content.ROOMS[room_id]["tier"]) == 0), "a season only draws rooms it has unlocked")
	var plain := _contestant("plain", 20)
	var blades := _episode([plain], ["laser", "papercuts"], [], ["blades"])
	_check(blades.damage_range("laser", plain) == Vector2i(2, 4) and blades.damage_range("papercuts", plain) == Vector2i(1, 2), "Blade Hall lets single-target hits roll 2 higher, and leaves hit-everyone cards alone")
	var finale := _episode([plain], ["laser"], [], ["finale"])
	_play(finale, "laser", 0)
	_check(is_equal_approx(plain.spectacle, 2.0 * 1.5), "the finale stage pays +50% spectacle")
	var healthy := _contestant("plain", 20)
	var doomed := _contestant("plain", 20)
	var boiler := _episode([healthy, doomed], [], [], ["green", "boiler", "infirmary", "lounge"])
	doomed.hp = 1
	var events := boiler.next_room()
	_check(healthy.hp == 19 and not doomed.is_alive() and events.any(func(event: Dictionary) -> bool: return event["kind"] == "death"), "the Boiler Room costs everyone 1 HP on the way in, which can kill")
	boiler.next_room()
	_check(healthy.hp == 20, "the Infirmary heals on the way in, up to full health")
	boiler.next_room()
	_check(boiler.airtime == Content.AIRTIME_PER_ROOM + 1, "the Sponsor Lounge gives +1 airtime")
	var weak := _contestant("plain", 20)
	var strong := _contestant("plain", 20)
	var moods := _episode([weak, strong], [], [], ["green", "splash", "dark", "locker"])
	weak.hp = 8
	moods.next_room()
	_check(weak.wet and strong.wet, "the Splash Zone soaks everyone")
	moods.next_room()
	_check(weak.fear and moods.is_terrified(strong), "the Dark Corridor terrifies everyone")
	moods.next_room()
	_check(weak.chill == 2 and not weak.fear, "the Meat Locker chills everyone; terror ends with its room")
	var confess := _episode([weak, strong], [], [], ["green", "confessional"])
	confess.next_room()
	_check(weak.spotlight == 2.0 and strong.spotlight == 1.0, "the Confessional puts the weakest contestant in the spotlight")
	_finished = true


func _test_statuses() -> void:
	var bleeder := _contestant("plain", 20)
	var episode := _episode([bleeder], ["razor", "bandage"], ["carpet"], [])
	_play(episode, "razor", 0)
	var after_cut := bleeder.hp
	var spectacle := bleeder.spectacle
	var events := episode.next_room()
	_check(bleeder.bleed == 1 and bleeder.hp == after_cut - 1 and events.any(func(event: Dictionary) -> bool: return event["kind"] == "bleed"), "a bleeding contestant takes damage entering each room")
	_check(is_equal_approx(bleeder.spectacle, spectacle + 3.0), "Red Carpet Cleaners makes bleeding count triple")
	_play(episode, "bandage", 0)
	_check(bleeder.bleed == 0, "a heal card stops the bleeding")
	var soaked := _contestant("plain", 20)
	var shock := _episode([soaked], ["bucket", "buzzer"], ["batteries"], [])
	_play(shock, "bucket", 0)
	_check(soaked.wet and soaked.hp == 19 and shock.damage_range("buzzer", soaked) == Vector2i((2 + 2) * 2, (3 + 2) * 2), "a shock hit on a wet contestant is doubled, after Zap Brothers' +2")
	_play(shock, "buzzer", 0)
	_check(not soaked.wet and soaked.hp <= 19 - 8, "the shock dries them off")
	var scared := _contestant("plain", 20)
	var dare := _episode([scared], ["dare", "blade"], [], [])
	_play(dare, "dare", 0)
	var outcomes := dare.hit_outcomes("blade", scared)
	_check(scared.fear and outcomes.size() == 2 and int(outcomes[0]["damage"]) == 3 and int(outcomes[1]["damage"]) == 7 and is_equal_approx(float(outcomes[0]["chance"]), 0.5), "a terrified contestant's hits roll only the lowest or highest number")
	_finished = true


func _test_new_cards() -> void:
	var fragile := _contestant("fragile", 20)
	var episode := _episode([fragile], ["half", "half", "dice", "tack", "mystery"], [], [])
	_play(episode, "half", 0)
	_check(fragile.hp == 10 and episode.kill_chance("half", fragile) == 0.0, "Measured Drop takes half their HP, ignores perks and can't kill")
	fragile.hp = 1
	var events := _play(episode, "half", 0)
	_check(fragile.hp == 1 and events.any(func(event: Dictionary) -> bool: return event["kind"] == "dodge"), "Measured Drop does nothing to a contestant at 1 HP")
	fragile.hp = 20
	_check(episode.hit_outcomes("dice", fragile).size() == 2 and episode.damage_range("dice", fragile) == Vector2i(2, 7), "Loaded Dice rolls its lowest or highest number, nothing between")
	_check(episode.damage_range("mystery", fragile) == Vector2i(2, 13) and episode.damage_range("tack", fragile) == Vector2i(2, 2), "the new single-target cards roll what they say, plus perks")
	var first := _contestant("plain", 20)
	var second := _contestant("plain", 20)
	var crowd := _episode([first, second], ["trustfall", "sprinklers", "wirefloor", "leeches", "adrenaline"], ["megaphone"], [])
	_play(crowd, "trustfall", -1)
	_check(first.hp == 18 and second.hp == 18, "Megaphone Mike's adds 1 to hit-everyone cards")
	_play(crowd, "sprinklers", -1)
	_check(first.wet and second.wet and crowd.damage_range("wirefloor", first) == Vector2i(4, 8), "Sprinkler Test soaks everyone for the Live Wire Floor")
	_play(crowd, "leeches", 0)
	_check(first.bleed == 2 and first.hp == 18, "Leech Tank deals no damage now and bleeds 2 a room")
	first.hp = 10
	_play(crowd, "adrenaline", 0)
	_check(first.hp >= 12 and first.spotlight == 1.5 and first.bleed == 0, "Adrenaline Shot heals and makes their hits count +50%")
	var victim := _contestant("plain", 5)
	var montage := _episode([victim], ["montage", "guillotine", "sudden"], [], [])
	_play(montage, "sudden", -1)
	_check(is_equal_approx(montage.gasp_rate(), Content.GASP_PER_KILL_CHANCE * 2.0), "Sudden Death Round doubles gasps for the room")
	_play(montage, "montage", -1)
	_play(montage, "guillotine", 0)
	_check(not victim.is_alive() and montage.payout(victim) == roundi(victim.spectacle * Content.SHOCK_MULTIPLIER * 2.0 * Content.VIEWERS_PER_SPECTACLE), "Tearful Montage doubles the shock of a death in its room")
	_finished = true


func _test_nerves() -> void:
	var pleader := _contestant("pleader", 20)
	var jumpy := _contestant("jumpy", 20)
	var fainter := _contestant("fainter", 20)
	var episode := _episode([pleader, jumpy, fainter], ["laser", "laser", "laser", "papercuts"], [], [])
	_check(episode.spectacle_weight(pleader) == 1.0 and not episode.is_terrified(jumpy), "nerves hold while a contestant is healthy")
	pleader.hp = Content.NERVE_HP
	jumpy.hp = Content.NERVE_HP
	_check(episode.is_terrified(jumpy), "at 5 HP a Jumpy contestant panics")
	fainter.hp = 5
	var events := _play(episode, "laser", 2)
	_check(fainter.hp == 3 and fainter.fainted and events.any(func(event: Dictionary) -> bool: return event["kind"] == "faint"), "a hit that leaves a Fainter at 3 HP knocks them out")
	episode.airtime = 5
	_check(not episode.can_play(episode.hand.find("laser"), 2) and not episode.standing().has(fainter), "nothing can target a contestant who is out cold")
	_play(episode, "papercuts", -1)
	_check(fainter.hp == 3, "hit-everyone cards miss them too")
	episode.next_room()
	_play(episode, "laser", 2)
	_check(fainter.hp == 1 and not fainter.fainted, "they wake in the next room and only faint once an episode")
	_finished = true


func _test_new_sponsors() -> void:
	var landed := _contestant("plain", 3)
	var ruler := _episode([landed], ["laser", "pit", "pit", "pit", "pit", "pit", "pit"], ["ruler"], [])
	var held := ruler.hand.size()
	ruler.hand.append("laser")
	_play(ruler, "laser", 0)
	_check(landed.hp == 1 and ruler.hand.size() == held + 1, "Measure Twice draws a card for landing on exactly 1 HP")
	var patient := _contestant("plain", 20)
	var plasters := _episode([patient], ["bandage"], ["plasters", "casino"], [])
	patient.hp = 18
	_play(plasters, "bandage", 0)
	_check(patient.hp == 20 and is_equal_approx(patient.spectacle, 1.0) and is_equal_approx(plasters.gasp_rate(), Content.GASP_PER_KILL_CHANCE * 1.5), "Patch-It counts healing as half spectacle; Double Down pays gasps half as much again")
	var fizzy := false
	for seed_value in range(1, 60):
		var gambler := _contestant("plain", 5)
		var cola := _episode([gambler], ["blade"], ["cola"], [], seed_value)
		cola.airtime = 1
		cola.play(0, 0)
		if gambler.is_alive():
			fizzy = cola.airtime == 1
			break
	_check(fizzy, "Cliffhanger Cola gives back 1 airtime for a gasp")
	var one := _contestant("plain", 20)
	var two := _contestant("plain", 20)
	var packed := _episode([one, two], [], ["packed"], [])
	one.spectacle = 10.0
	two.spectacle = 10.0
	_check(int(packed.results()["bonus"]) == 5000 and int(packed.results()["total"]) == 25000, "Packed House pays +25% when nobody has died")
	two.hp = 0
	_check(int(packed.results()["bonus"]) == 0, "and nothing once someone has")
	var star := _contestant("plain", 20)
	star.fame = Content.STAR_FAME
	_check(is_equal_approx(_episode([star], [], [], []).spectacle_weight(star), 1.0), "fame no longer multiplies a hit (retired in the subtraction pass)")
	var season := Season.new(11)
	season.sponsors = ["gym", "obituary"]
	season.begin_episode()
	# This is about those two sponsors, not whatever one of them asks for.
	season.episode.demand = ""
	season.group[0].hp = 1
	season.group[1].hp = 0
	for contestant in season.group:
		contestant.spectacle = 50.0
	var budget_from_viewers := Content.budget_for(int(season.episode.results()["total"]))
	var results := season.end_episode()
	_check(season.group[0].hp == 1 + ceili(season.group[0].max_hp * 0.6) and int(results["budget_earned"]) == budget_from_viewers + 15 and season.budget == budget_from_viewers + 15, "Second Wind Gym heals survivors 60%; the Daily Obituary pays $15 a death")
	var shopper := Season.new(12)
	shopper.everything = false
	var basic := true
	for attempt in range(20):
		var offers := shopper.shop_offers()
		for card_id: String in offers["cards"]:
			basic = basic and int(Content.CARDS[card_id]["tier"]) == 0
		basic = basic and int(Content.SPONSORS[str(offers["sponsor"])]["tier"]) == 0
	_check(basic, "the shop only offers what the season has unlocked")
	_finished = true


func _test_fame_and_fatigue() -> void:
	var veteran := _contestant("plain", 20)
	veteran.fame = 1
	var episode := _episode([veteran], ["laser"], [], [])
	_check(is_equal_approx(episode.spectacle_weight(veteran), 1.0), "being known no longer makes a hit count for more")
	var first := _contestant("plain", 2)
	var second := _contestant("plain", 2)
	var tired := _episode([first, second], ["laser", "laser"], [], [], 9, {"deaths_before": 2})
	_play(tired, "laser", 0)
	_play(tired, "laser", 1)
	_check(is_equal_approx(first.shock_scale, pow(Content.SHOCK_FATIGUE, 2)) and is_equal_approx(second.shock_scale, pow(Content.SHOCK_FATIGUE, 3)), "each death in a season pays less than the one before")
	_check(tired.payout(first) == roundi(first.spectacle * Content.SHOCK_MULTIPLIER * pow(Content.SHOCK_FATIGUE, 2) * Content.VIEWERS_PER_SPECTACLE), "a tired audience's shock is what the death pays")
	_finished = true


func _test_orders() -> void:
	var plain := _contestant("plain", 20)
	var legal := _episode([plain], ["flame", "laser"], [], [], 9, {"order": "nogroups"})
	_check(not legal.playable(legal.hand.find("flame")) and legal.playable(legal.hand.find("laser")) and _play(legal, "flame", -1).is_empty(), "NO GROUP HAZARDS forbids hit-everyone cards")
	var cuts := Episode.new([plain] as Array[Contestant], [] as Array[String], [], RandomNumberGenerator.new(), [] as Array[String], {"order": "cuts"})
	_check(cuts.airtime == Content.AIRTIME_PER_ROOM - 1, "BUDGET CUTS takes 1 airtime from every room")
	var quiet := true
	for seed_value in range(1, 40):
		var gambler := _contestant("plain", 5)
		var family := _episode([gambler], ["blade"], [], [], seed_value, {"order": "family"})
		family.play(0, 0)
		quiet = quiet and gambler.gasp == 0.0
	_check(quiet, "FAMILY HOUR pays nothing for gasps")
	var victim := _contestant("plain", 2)
	var bystander := _contestant("plain", 20)
	var blood := _episode([victim, bystander], ["laser"], [], [], 9, {"order": "blood"})
	bystander.spectacle = 10.0
	_check(is_equal_approx(blood.order_factor(), 0.7) and int(blood.results()["total"]) == 7000, "SOMEONE DIES TONIGHT costs 30% of the viewers while everyone lives")
	_play(blood, "laser", 0)
	_check(blood.order_factor() == 1.0, "and nothing once someone has died")
	var one := _contestant("plain", 2)
	var two := _contestant("plain", 2)
	var nephew := _episode([one, two], ["laser"], [], [], 9, {"order": "nephew"})
	var favoured := one if one.protected else two
	_check(one.protected != two.protected and nephew.order_factor() == 1.0, "THE SPONSOR'S NEPHEW marks one contestant")
	_play(nephew, "laser", nephew.contestants.find(favoured))
	_check(is_equal_approx(nephew.order_factor(), 0.5), "their death costs half the episode's viewers")
	_finished = true


func _test_star_acts() -> void:
	# What a contestant does about a grudge depends on how big it is.
	var seen := {}
	for level: int in [1, 3, Content.ESCAPE_DEFIANCE]:
		for seed_value in range(1, 200):
			var rebel := _contestant("plain", 20)
			var other := _contestant("plain", 20)
			var episode := _episode([rebel, other], ["laser", "laser", "laser"], [], [], seed_value)
			rebel.defiance = level
			other.hp = 10
			episode._plan_acts()
			for event in episode.next_room():
				var text := str(event["text"])
				var act := ""
				if text.contains("sabotaged your"):
					act = "sabotage"
					seen[act] = episode.hand.size() < 5
				elif text.contains("stole the mic"):
					act = "mic"
					seen[act] = episode.airtime == Content.AIRTIME_PER_ROOM - 1 and episode.airtime_notes == PackedStringArray(["-1 mic stolen"])
				elif text.contains("wrecked the hazard bay"):
					act = "wreck"
					seen[act] = episode.discard_pile.size() == 2
				elif event["kind"] == "shield":
					act = "shield"
					seen[act] = other.shielded
				elif event["kind"] == "rally":
					act = "rally"
					seen[act] = other.hp == 12
				elif event["kind"] == "sulk":
					act = "sulk"
					seen[act] = is_equal_approx(episode.spectacle_weight(rebel), 1.0 - Content.SULK_PENALTY) and is_equal_approx(episode.spectacle_weight(other), 1.0)
				elif event["kind"] == "incite":
					act = "incite"
					seen[act] = other.defiance == 1 and rebel.defiance == level
				elif event["kind"] == "run":
					act = "run"
					seen[act] = rebel.running
				elif event["kind"] == "camera":
					act = "camera"
					var unseen: Contestant = event["who"]
					episode.next_room()
					seen[act] = not unseen.hidden
				if not act.is_empty() and not (Content.defiance_tier(level)["acts"] as Array).has(act):
					seen["out of turn: %s at %d" % [act, level]] = false
				# The rebel goes first; someone they have stirred up may follow.
				if not act.is_empty():
					break
	var every := 0
	for tier in Content.DEFIANCE_TIERS:
		every += (tier["acts"] as Array).size()
	_check(seen.size() == every and seen.values().all(func(worked: bool) -> bool: return worked), "a sullen contestant sulks or rallies; a defiant one sabotages, shields, steals the mic or covers a camera; a mutinous one runs, stirs up the others or wrecks two cards (%s)" % str(seen))
	# The act is planned as a room opens and shown: calm them first and it's off.
	var planned := 0
	var called_off := true
	for seed_value in range(1, 60):
		var plotter := _contestant("plain", 20)
		var plotting := _episode([plotter, _contestant("plain", 20)], ["laser"], [], [], seed_value)
		plotter.defiance = 3
		plotting._plan_acts()
		if plotter.plan.is_empty():
			continue
		planned += 1
		plotter.defiance = 0
		called_off = called_off and not plotting.next_room().any(func(event: Dictionary) -> bool: return ["sabotage", "shield", "camera", "sulk", "rally"].has(str(event["kind"])))
	_check(planned > 10 and called_off, "a defiant contestant plans their act a room ahead, and talked down, they think better of it")
	_check(str(Content.defiance_tier(1)["name"]) == "SULLEN" and str(Content.defiance_tier(3)["name"]) == "DEFIANT" and str(Content.defiance_tier(9)["name"]) == "MUTINOUS" and Content.defiance_tier(0).is_empty(), "and each tier has a name")
	_finished = true


func _test_defiance() -> void:
	var calm := _contestant("plain", 20)
	var angry := _contestant("plain", 20)
	var episode := _episode([calm, angry], ["bandage"], [], [])
	angry.defiance = 3
	calm.defiance = 1
	_check(is_equal_approx(episode.act_chance(calm), Content.DEFIANCE_ACT_CHANCE), "even a small grudge may show")
	calm.defiance = 0
	_check(episode.act_chance(calm) == 0.0 and is_equal_approx(episode.act_chance(angry), 0.6) and episode.unrest() == 3 and episode.unrest_level() == 1, "defiance sets a contestant's chance to act, and adds up to the group's unrest")
	angry.defiance = 9
	_check(is_equal_approx(episode.act_chance(angry), Content.MAX_ACT_CHANCE) and episode.unrest_level() == 2, "the chance to act is capped")
	angry.hp = 10
	_play(episode, "bandage", 1)
	_check(angry.defiance == 8, "a heal card eases defiance by 1")
	var victim := _contestant("plain", 2)
	var witness := _contestant("plain", 20)
	var grim := _episode([victim, witness], ["laser"], [], [])
	var events := _play(grim, "laser", 0)
	_check(witness.defiance == 1 and events.any(func(event: Dictionary) -> bool: return event["kind"] == "unrest"), "watching someone die raises everyone's defiance")
	var runner := _contestant("plain", 20)
	var bystander := _contestant("plain", 20)
	var chase := _episode([runner, bystander], ["laser"], [], [])
	runner.running = true
	_play(chase, "laser", 0)
	_check(not runner.running and runner.is_alive(), "a hit stops a contestant who is making a run for it")
	runner.running = true
	runner.spectacle = 10.0
	var gone := chase.next_room()
	_check(runner.escaped and not runner.is_alive() and gone.any(func(event: Dictionary) -> bool: return event["kind"] == "escaped") and chase.payout(runner) == 10000 and str(chase.results()["rows"][0]["label"]) == "ESCAPED", "left alone, they escape when the group moves on, and pay no close call")
	var season := Season.new(31)
	season.begin_episode()
	season.group[0].escaped = true
	for contestant in season.group:
		contestant.spectacle = 50.0
		contestant.hp = 1
	season.end_episode()
	season.begin_episode()
	_check(season.deaths == 0 and season.group.all(func(contestant: Contestant) -> bool: return not contestant.escaped) and season.group.size() == Content.GROUP_SIZE, "an escape is not a death, and their place is recast")
	var mutinies := {}
	for seed_value in range(1, 80):
		var first := _contestant("plain", 20)
		var second := _contestant("plain", 20)
		var uprising := _episode([first, second], ["laser", "laser", "laser", "laser"], [], [], seed_value)
		first.defiance = 5
		second.defiance = 5
		var hand := uprising.hand.size()
		for event in uprising.next_room():
			if event["kind"] != "mutiny":
				continue
			var text := str(event["text"])
			if text.contains("strike"):
				mutinies["strike"] = uprising.airtime_notes.has("-2 strike")
			elif text.contains("camera"):
				mutinies["blackout"] = true
			elif text.contains("barricaded"):
				mutinies["barricade"] = uprising.hand.size() <= hand
		var again := uprising.next_room()
		mutinies["once"] = mutinies.get("once", true) and first.defiance <= 5 and not again.any(func(event: Dictionary) -> bool: return event["kind"] == "mutiny")
	_check(mutinies.size() == Content.MUTINIES.size() + 1 and mutinies.values().all(func(worked: bool) -> bool: return worked), "at full unrest the group mutinies once an episode: a strike, a blackout or a barricade")
	var plain := _contestant("plain", 20)
	var reasons := _episode([plain], ["flame", "wrecking", "laser"], [], [], 9, {"order": "nogroups"})
	reasons.airtime = 1
	_check(reasons.blocked_reason(reasons.hand.find("flame")) == "BANNED TONIGHT" and reasons.blocked_reason(reasons.hand.find("wrecking")) == "NEEDS 2 AIRTIME" and reasons.blocked_reason(reasons.hand.find("laser")) == "", "a card that can't be played says why")
	var notes := Episode.new([plain] as Array[Contestant], [] as Array[String], ["intern"], RandomNumberGenerator.new(), ["lounge"] as Array[String], {"order": "cuts"})
	_check(notes.airtime == Content.AIRTIME_PER_ROOM + 1 and notes.airtime_notes == PackedStringArray(["+1 Unpaid Intern", "+1 The Sponsor Lounge", "-1 Budget Cuts"]), "the room's airtime explains itself")
	_finished = true


func _test_encounters() -> void:
	var strong := _contestant("plain", 20)
	var weak := _contestant("plain", 3)
	var spare := _contestant("plain", 18)
	spare.display_name = "spare"
	var episode := _episode([strong, weak], [], [], [], 9, {"encounters": {0: "rivals", 1: "straggler"}, "spares": [spare]})
	var options := episode.encounter_options()
	_check(episode.pending_encounter() == "rivals" and options.size() == 3 and (options[0]["risk"] as PackedStringArray) == PackedStringArray(["plain"]) and options[1]["enabled"], "a corridor's encounter lists its options, and who a risky one could kill")
	var events := episode.resolve_encounter(1)
	_check(episode.contestants[1] == spare and episode.spares.is_empty() and episode.pending_encounter() == "" and events.any(func(event: Dictionary) -> bool: return event["kind"] == "joined"), "swapping sends the weakest away and brings a fresh contestant in")
	_check(episode.resolve_encounter(0).is_empty(), "an encounter can only be answered once")
	episode.next_room()
	_check(episode.pending_encounter() == "straggler" and not episode.encounter_options()[1]["enabled"], "nobody can join while the group is full, or with nobody in the wings")
	episode.resolve_encounter(0)
	_check(episode.bonus_viewers == 25000 and strong.defiance == 1 and int(episode.results()["total"]) == 25000 and int(episode.results()["encounters"]) == 25000, "airing the rescue pays viewers and raises defiance")
	var brawler := _contestant("plain", 20)
	var brawl := _episode([brawler], [], [], [], 9, {"encounters": {0: "rivals"}})
	brawl.resolve_encounter(0)
	_check(brawler.hp <= 19 and brawler.hp >= 16 and brawl.bonus_viewers == 20000, "letting them fight hurts everyone and pays")
	var dead := _contestant("plain", 20)
	var survivor := _contestant("plain", 20)
	var recruit := _contestant("plain", 20)
	var rescue := _episode([dead, survivor], ["laser"], [], [], 9, {"encounters": {0: "straggler"}, "spares": [recruit]})
	dead.hp = 2
	_play(rescue, "laser", 0)
	rescue.resolve_encounter(1)
	_check(rescue.contestants[0] == recruit and recruit.hp == 8 and rescue.fallen == ([dead] as Array[Contestant]) and (rescue.results()["rows"] as Array).size() == 3, "a straggler takes a dead contestant's place, and the dead still pay their shock")
	var rester := _contestant("plain", 20)
	var rest := _episode([rester], [], [], [], 9, {"encounters": {0: "blindspot", 1: "stunt", 2: "contraband"}})
	rester.hp = 10
	rest.resolve_encounter(0)
	rest.next_room()
	_check(rester.hp == 13 and rest.airtime == Content.AIRTIME_PER_ROOM - 1, "resting in the blind spot heals and costs airtime in the next room")
	rest.resolve_encounter(0)
	rest.next_room()
	rest.resolve_encounter(0)
	_check(rest.budget_bonus == 30 and rest.hand.has("bandage") and rester.defiance == 1, "a stunt pays budget; confiscated contraband goes into the hand")
	_finished = true


func _test_casting_and_desks() -> void:
	var season := Season.new(21)
	var call := season.casting_call()
	_check(call.size() == Content.GROUP_SIZE + Content.CASTING_EXTRA and season.open_slots() == Content.GROUP_SIZE, "the first casting call shows two more candidates than there are places")
	var picks: Array[Contestant] = call.slice(2)
	var passed_over: Contestant = call[0]
	season.begin_episode(picks)
	_check(season.group == picks and season.cast.has(passed_over) and season.remaining() == Content.CAST_SIZE, "the group is who you picked; the rest go back to the cast")
	_check(season.rivals.size() == Content.RIVAL_DESKS and season.rivals.all(func(rival: Dictionary) -> bool: return int(rival["desk"]) != Season.MY_DESK) and season.desks_running() == Content.RIVAL_DESKS + 1, "five other desks run alongside yours")
	_check(season.episode.order.is_empty() and season.episode.encounters.size() == 1, "an early episode has one encounter and no executive order")
	for contestant in season.group:
		contestant.spectacle = 50.0
		contestant.hp = 1
	var results := season.end_episode()
	_check(results["passed"] and not results["outranked"] and int(results["cancelled_desk"]) != 0 and season.desks_running() == Content.RIVAL_DESKS and int(results["rank"]) == 1, "after each episode the desk in last place is cancelled")
	var star := season.group[0]
	star.defiance = 3
	season.budget = 100
	if star.perk == "loyal":
		star.perk = "plain"
		star.defiance = 3
	_check(season.bribe_price(star) == Content.BRIBE_PRICE and season.bribe(star) and star.defiance == 2 and season.budget == 100 - Content.BRIBE_PRICE and star.bribes == 1, "a bribe takes a point off a contestant's defiance")
	_check(season.bribe_price(star) == Content.BRIBE_PRICE + Content.BRIBE_STEP and season.bribe(star) and season.bribe(star) and star.defiance == 0 and season.budget == 100 - Content.BRIBE_PRICE * 3 - Content.BRIBE_STEP * 3 and not season.bribe(star), "and each one costs them more than the last, until there is nothing left to buy off")
	_check(Contestant.from_dict(star.to_dict()).bribes == 3, "which a save remembers")
	_check(season.write_out(star) and season.open_slots() == 1 and season.casting_call().size() == 1 + Content.CASTING_EXTRA, "writing a survivor out opens a place and widens the casting call")
	season.episode_index = Content.ORDER_EPISODES[0]
	season.begin_episode()
	_check(not season.episode.order.is_empty() and season.episode.encounters.size() == 2 and season.group.size() == Content.GROUP_SIZE, "a later episode has an executive order and two encounters")
	var beaten := Season.new(22)
	beaten.begin_episode()
	for contestant in beaten.group:
		contestant.spectacle = 50.0
		contestant.hp = 1
	for rival in beaten.rivals:
		rival["total"] = 100000000
	var verdict := beaten.end_episode()
	_check(verdict["passed"] and verdict["outranked"] and beaten.state == Season.State.CANCELLED, "hitting the target isn't enough if every other desk beat you")
	var shopper := Season.new(23)
	shopper.budget = 100
	var size := shopper.deck.size()
	_check(shopper.reroll_price() == Content.REROLL_PRICE and shopper.reroll() and shopper.reroll_price() == Content.REROLL_PRICE * 2 and shopper.budget == 100 - Content.REROLL_PRICE, "a reroll costs more each time in one visit")
	_check(shopper.cut_card("pit") and shopper.deck.size() == size - 1 and shopper.budget == 100 - Content.REROLL_PRICE - Content.CUT_PRICE and not shopper.cut_card("wrecking"), "cutting removes one copy of a card you hold, for a price")
	shopper.deck.resize(Content.MIN_DECK)
	_check(not shopper.cut_card(shopper.deck[0]), "the deck can't be cut below its minimum")
	_finished = true


func _test_network_tree() -> void:
	var places := {}
	var sound := true
	var unlockable := {}
	for node_id: String in Network.NODES:
		var node: Dictionary = Network.NODES[node_id]
		var place := [node.get("tree", "network"), node["at"]]
		sound = sound and not places.has(place) and int(node["cost"]) >= 0
		places[place] = node_id
		for required: String in node["requires"]:
			sound = sound and Network.NODES.has(required)
		for id: String in node.get("unlocks", []):
			sound = sound and (Content.CARDS.has(id) or Content.SPONSORS.has(id) or Content.ROOMS.has(id) or Content.PERKS.has(id) or Content.ENCOUNTERS.has(id) or Content.BACKSTAGE.has(id) or Content.TYPES.has(id) or Content.GEAR.has(id))
			unlockable[id] = true
		if node.has("format"):
			sound = sound and Network.FORMATS.has(node["format"])
		sound = sound and not Network.describe(node_id).is_empty()
	_check(sound, "every Network node has its own place, real prerequisites and real content")
	var reachable := true
	for pool: Dictionary in [Content.CARDS, Content.SPONSORS, Content.ROOMS, Content.PERKS, Content.ENCOUNTERS, Content.BACKSTAGE]:
		for id: String in pool:
			reachable = reachable and (int(pool[id]["tier"]) == 0 or unlockable.has(id))
	_check(reachable, "everything beyond the starting pool is unlocked by some node")
	var profile := Profile.new()
	_check(profile.owns(Network.ROOT) and profile.revealed("shelf2") and not profile.revealed("idle1") and not profile.can_buy("shelf2"), "a new profile owns the pilot, sees one step ahead and can afford nothing")
	profile.royalties = 100
	_check(profile.buy("shelf2") and profile.royalties == 70 and profile.rerun_slots() == Network.RERUN_SLOTS + 2 and profile.revealed("idle1") and not profile.buy("shelf2"), "buying a node spends royalties, applies it and reveals what's behind it")
	_check(not profile.buy("royalty1") and profile.buy("precision") and profile.unlocks().has("half") and profile.buy("budget1") and is_equal_approx(profile.perk("budget"), 20.0), "nodes unlock content and add up as perks; a hidden node can't be bought")
	profile.royalties = 500
	for node_id: String in ["heal", "cutting", "offers", "wardrobe"]:
		profile.buy(node_id)
	_check(profile.formats() == (["standard", Content.Solo.FORMAT] as Array[String]) and profile.buy("celebrity") and profile.formats().has("celebrity"), "a format node adds a format to choose from")
	_finished = true


func _test_profile_seasons() -> void:
	var fresh := Season.new(41, Profile.new())
	_check(fresh.pool_ids(Content.CARDS).size() == 23 and fresh.pool_ids(Content.SPONSORS).size() == 6 and fresh.pool_ids(Content.ENCOUNTERS).size() == 5 and fresh.budget == 0, "a new showrunner's season has only the starting pool")
	fresh.begin_episode()
	_check(fresh.episode.rooms.size() == Content.ROOMS_PER_EPISODE and fresh.episode.rooms.all(func(room_id: String) -> bool: return int(Content.ROOMS[room_id]["tier"]) == 0), "and only the starting rooms")
	var veteran := Profile.new()
	veteran.royalties = 1000
	for node_id: String in ["budget1", "casting", "budget2", "hand", "heal", "cutting", "offers", "precision", "sales1", "sales2", "sales3", "slot4", "rooms1"]:
		veteran.buy(node_id)
	var season := Season.new(42, veteran)
	_check(season.budget == 50 and season.sponsor_slots == Content.MAX_SPONSOR_SLOTS and season.can_cut and not season.can_stitch and season.pool_ids(Content.CARDS).has("half") and season.pool_ids(Content.ROOMS).has("boiler") and (season.shop_offers()["cards"] as Array).size() == 4 and is_equal_approx(season.heal_between_episodes(), Content.HEAL_BETWEEN_EPISODES + 0.1), "the Network's nodes shape a season: budget, slots, pool, shop and healing")
	_check(season.casting_call().size() == season.group_size + Content.CASTING_EXTRA + 1, "and its casting calls")
	season.begin_episode()
	_check(season.episode.hand.size() == Content.OPENING_HAND + 1, "and its opening hand")
	var celebrity := Season.new(43, null, "celebrity")
	_check(celebrity.cast.all(func(contestant: Contestant) -> bool: return contestant.is_star() and contestant.defiance == (0 if contestant.perk == "loyal" else 1)), "a celebrity season's cast arrive famous and aggrieved")
	var shoestring := Season.new(44, null, "shoestring")
	shoestring.begin_episode()
	_check(shoestring.target() == roundi(Content.EPISODE_TARGETS[0] * 0.8) and shoestring.episode.airtime == Content.AIRTIME_PER_ROOM - 1 and shoestring.episode.airtime_notes.has("-1 Shoestring Season"), "a shoestring season has lower targets and less airtime")
	var blood := Season.new(45, null, "bloodsport")
	blood.deaths = 3
	blood.begin_episode()
	blood.episode.contestants[0].hp = 1
	blood.episode.hand.assign(["papercuts"])
	blood.episode.play(0, -1)
	_check(blood.episode.contestants[0].shock_scale == 1.0, "in blood sport a death never pays less")
	_finished = true


func _test_reruns() -> void:
	var profile := Profile.new()
	var season := Season.new(51)
	season.total_viewers = 500000
	season.moments = 3
	season.state = Season.State.CANCELLED
	var filed := profile.add_season(season)
	_check(int(filed["royalties"]) == 50 and profile.royalties == 50 and filed["kept"] and is_equal_approx(profile.rerun_rate(), 5 * Network.RERUN_PER_100K + 3 * Network.RERUN_PER_MOMENT) and profile.seasons_played == 1, "a finished season pays royalties at once and joins the back catalogue")
	season.state = Season.State.RENEWED
	_check(int(profile.add_season(season)["royalties"]) == 50 + Network.RENEWAL_BONUS and profile.renewals == 1, "a renewed season pays a bonus")
	var flop := Season.new(52)
	flop.total_viewers = 20000
	flop.state = Season.State.CANCELLED
	profile.add_season(season)
	var shelved := profile.add_season(flop)
	_check(profile.catalogue.size() == Network.RERUN_SLOTS and not shelved["kept"] and int(shelved["royalties"]) == 2, "the catalogue keeps only its best earners; a flop still pays its royalties")
	var earner := Profile.new()
	earner.catalogue.append({"title": "Season 1", "rate": 2.5})
	_check(earner.collect(1000) == 0 and earner.last_seen == 1000, "nothing has built up the first time a profile is opened")
	_check(earner.collect(1000 + 2 * 3600) == 5 and earner.royalties == 5, "reruns earn by the hour")
	_check(earner.collect(1000 + 200 * 3600) == roundi(2.5 * Network.IDLE_HOURS), "but only for so many hours away")
	_check(earner.collect(1000 + 200 * 3600 + 900) == 0 and earner.collect(1000 + 200 * 3600 + 1800) == 1, "and part-royalties carry over")
	var path := "user://test_profile.json"
	var saved := Profile.load_from(path)
	saved.royalties = 77
	saved.bought.append("shelf2")
	saved.catalogue.append({"title": "Season 9", "rate": 1.5, "viewers": 300000})
	saved.save()
	var loaded := Profile.load_from(path)
	_check(loaded.royalties == 77 and loaded.owns("shelf2") and loaded.catalogue.size() == 1 and str(loaded.catalogue[0]["title"]) == "Season 9" and is_equal_approx(loaded.rerun_rate(), 1.5), "a profile survives being saved and loaded")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var counted := Season.new(53)
	counted.begin_episode()
	for contestant in counted.group:
		contestant.spectacle = 50.0
	counted.group[0].hp = 1
	counted.group[1].hp = 1
	counted.end_episode()
	_check(counted.moments == 2, "a season remembers how many it left at exactly 1 HP")
	_finished = true


func _test_stitching() -> void:
	var blade: Dictionary = Content.CARDS["blade"]
	_check(Content.grafts(blade, Content.CARDS["razor"]) == (["damage", "bleed"] as Array[String]) and Content.grafts(blade, Content.CARDS["pit"]) == (["damage"] as Array[String]) and Content.grafts(blade, Content.CARDS["guilt"]) == (["spotlight"] as Array[String]), "the kept card gains +1 damage from a card that hurts, and whatever the other leaves on its target")
	_check(Content.grafts(blade, Content.CARDS["bandage"]).is_empty() and Content.grafts(Content.CARDS["laugh"], Content.CARDS["razor"]).is_empty() and Content.grafts(Content.CARDS["guilt"], Content.CARDS["pit"]).is_empty(), "a heal has nothing to add, a room card can't be kept, and damage has nothing to add to on a card that deals none")
	_check(Content.stitch_refusal(blade, Content.CARDS["razor"]).is_empty() and Content.stitch_refusal(blade, Content.CARDS["bandage"]).begins_with("Nothing to add") and Content.stitch_refusal(Content.CARDS["laugh"]).contains("room") and Content.stitch_refusal(blade).is_empty(), "and the shop can say why a card can't be picked")
	var preview := Content.stitch_preview("blade", "razor")
	var count := Content.stitched.size()
	_check(int(preview["min"]) == 4 and int(preview["max"]) == 8 and int(preview["bleed"]) == 1 and Content.stitched.size() == count, "the shop can show the new card before it is made")
	var id := Content.stitch("blade", "razor")
	var made := Content.card(id)
	_check(not id.is_empty() and made == preview and str(made["name"]) == "Swinging Blade +" and str(made["text"]) == "4-8 damage. Sewn in: +1 damage, they bleed 1 entering each room." and int(made["cost"]) == 1, "a stitched blade hits 1 harder, makes them bleed, and says so, with its new damage in the text")
	var wordings := {"laser": "Exactly 3 damage.", "buzzer": "3-4 shock damage.", "dice": "2 damage or 7.", "bucket": "2 damage.", "wirefloor": "2-4 shock damage to everyone."}
	var reworded := true
	for card_id: String in wordings:
		reworded = reworded and str(Content.stitch_preview(card_id, "pit")["text"]).begins_with(str(wordings[card_id]))
	_check(reworded, "whichever way a card quotes its damage, a stitched card quotes the new number")
	_check(Content.stitch(id, "frost").is_empty() and Content.stitch("pit", id).is_empty() and Content.stitch_refusal(made).begins_with("Already stitched") and int(Content.card(Content.stitch("wrecking", "toaster"))["cost"]) == 3, "a card is part of one stitch only; a heavy donor makes the new card dearer")
	var target := _contestant("plain", 20)
	var episode := _episode([target], [id], [], [])
	_play(episode, id, 0)
	_check(target.bleed == 1 and target.hp <= 16 and target.hp >= 12, "and plays like any other card")
	var exact := Content.stitch("laser", "pit")
	_check(episode.damage_range(exact, target) == Vector2i(3, 3), "a laser with a hazard sewn in is exactly 3")
	var spot := Content.stitch("laser", "guilt")
	var lit := _contestant("plain", 20)
	var stage := _episode([lit], [spot], [], [])
	_play(stage, spot, 0)
	_check(is_equal_approx(lit.spectacle, 4.0) and lit.hp == 18, "a spotlight sewn into a hit counts for that hit, and adds no damage")
	var season := Season.new(91)
	season.budget = 100
	season.deck.assign(["blade", "razor", "bandage", "pit", "pit", "laser", "laser", "flame", "bandage", "frost"])
	_check(not season.stitch(0, 2) and season.budget == 100 and season.stitch(0, 1) and season.budget == 100 - Content.STITCH_PRICE and season.deck.size() == 9 and Content.card(season.deck[0]).has("stitched"), "the shop stitches two cards in the deck into one, for a price")
	var resumed := Season.from_dict(JSON.parse_string(JSON.stringify(season.to_dict())), null)
	_check(resumed.deck == season.deck and int(Content.card(resumed.deck[0])["bleed"]) == 1, "and a stitched card survives a save")
	var newcomer := Season.new(92, Profile.new())
	newcomer.budget = 100
	_check(not newcomer.can_cut and not newcomer.can_stitch and not newcomer.cut_card("pit") and not newcomer.stitch(0, 2) and newcomer.budget == 100, "a new showrunner's shop neither cuts nor stitches")
	var crafted := Profile.new()
	crafted.royalties = 400
	for node_id: String in ["heal", "cutting", "offers", "wardrobe"]:
		crafted.buy(node_id)
	var equipped := Season.new(93, crafted)
	_check(equipped.can_cut and equipped.can_stitch, "The Cutting Room and Wardrobe add those services")
	_finished = true


func _test_demands() -> void:
	var first := _contestant("plain", 20)
	var second := _contestant("plain", 3)
	var episode := _episode([first, second], ["wrecking", "laser", "bandage"], [], [], 9, {"demand": "everyone", "demand_sponsor": "Splat Energy Slurry"})
	_check(not episode.demand_met() and episode.demand_pays() == 25, "a sponsor's demand starts unmet")
	_play(episode, "wrecking", 0)
	_play(episode, "laser", 1)
	_check(episode.demand_met(), "hurting everyone meets a demand to hurt everyone")
	episode.demand = "bighit"
	_check(episode.demand_met() == (20 - first.hp >= 8), "a big hit is 8 or more")
	episode.demand = "closeup"
	_check(episode.demand_met() and second.hp == 1, "a close-up wants someone at exactly 1 HP")
	episode.demand = "noheal"
	var before := episode.demand_met()
	_play(episode, "bandage", 0)
	_check(before and not episode.demand_met(), "one heal card breaks a no-healing demand")
	episode.demand = "clean"
	_check(episode.demand_met() and not _episode([first], [], [], []).demand_met(), "nobody dying meets a clean show; no demand is never met")
	var season := Season.new(101)
	season.sponsors = ["splat"]
	season.begin_episode()
	season.episode.demand = "clean"
	for contestant in season.group:
		contestant.spectacle = 50.0
		contestant.hp = 5
	var viewers := int(season.episode.results()["total"])
	var results := season.end_episode()
	_check(not season.episode.demand_sponsor.is_empty() and results["demand_met"] and int(results["budget_earned"]) == Content.budget_for(viewers) + 20, "a season's sponsor asks for something each episode and pays for it")
	_check(Season.new(102).begin_episode().demand.is_empty(), "no sponsors, no demand")
	_finished = true


func _test_favourite() -> void:
	# The audience's favourite was retired in the subtraction pass.
	var season := Season.new(81)
	_check(season.begin_episode().favourite == null and Content.RETIRED.has("tabloid"), "a season's episodes have no favourite any more")
	_finished = true


func _test_season_save() -> void:
	var profile := Profile.new()
	profile.royalties = 200
	profile.buy("budget1")
	profile.buy("precision")
	var season := Season.new(71, profile)
	season.begin_episode()
	for contestant in season.group:
		contestant.spectacle = 50.0
		contestant.hp = 4
	season.end_episode()
	season.buy_card("half")
	season.casting_call()
	var saved: Dictionary = JSON.parse_string(JSON.stringify(season.to_dict()))
	var resumed := Season.from_dict(saved, profile)
	var same := resumed.episode_index == 1 and resumed.budget == season.budget and resumed.total_viewers == season.total_viewers and resumed.deck == season.deck and resumed.trust == season.trust
	same = same and resumed.cast.size() == season.cast.size() and resumed.candidates.size() == season.candidates.size() and resumed.group.size() == season.group_size
	same = same and resumed.group[0].display_name == season.group[0].display_name and resumed.group[0].hp == season.group[0].hp and resumed.group[0].fame == 1
	same = same and resumed.desks_running() == season.desks_running() and resumed.my_rank() == season.my_rank() and resumed.pool_ids(Content.CARDS).has("half")
	_check(same, "a season saved between episodes comes back as it was")
	_check(resumed.rng.randi() == season.rng.randi() and resumed.begin_episode().rooms == season.begin_episode().rooms, "down to what it will roll next")
	profile.season_in_progress = saved
	season.state = Season.State.CANCELLED
	profile.add_season(season)
	_check(profile.season_in_progress.is_empty(), "filing a season clears the one in progress")
	_finished = true


func _test_trust_and_resistance() -> void:
	var kind := _contestant("plain", 20)
	var mercy := _episode([kind], [], [], [], 9, {"encounters": {0: "blindspot", 1: "straggler"}})
	mercy.resolve_encounter(0)
	mercy.next_room()
	mercy.resolve_encounter(2)
	_check(mercy.trust == 0, "mercy in a corridor earns trust and cruelty loses it")
	var runner := _contestant("plain", 20)
	var free := _episode([runner, _contestant("plain", 20)], [], [], [], 9, {"escape_pay": 3.0})
	runner.running = true
	runner.spectacle = 10.0
	free.next_room()
	_check(free.trust == 2 and free.payout(runner) == 30000, "a runner let go earns trust, and with the staff exit pays three times over")
	var season := Season.new(61)
	season.begin_episode()
	for contestant in season.group:
		contestant.spectacle = 50.0
		contestant.hp = 5
	season.end_episode()
	var star := season.group[0]
	star.fame = Content.STAR_FAME
	_check(season.trust == 1 and season.write_out(star) and season.trust == 3 and season.write_out(season.group[0]) and season.trust == 4, "an episode nobody died in earns trust; so does sending someone home, a star most of all")
	var profile := Profile.new()
	season.state = Season.State.CANCELLED
	var filed := profile.add_season(season)
	_check(profile.trust == 4 and profile.trust_total == 4 and int(filed["trust"]) == 4, "a season's trust goes to the profile")
	_check(not profile.can_buy("solidarity") and not profile.can_buy(Network.RESISTANCE_ROOT), "the resistance can't be bought into without its contact")
	var beat := Story.next_beat(profile)
	_check(str(beat.get("id", "")) == "receipt", "the first season brings a note from the green room")
	Story.settle(beat, profile)
	beat = Story.next_beat(profile)
	Story.settle(beat, profile)
	_check(str(beat["id"]) == "wendell" and profile.owns(Network.RESISTANCE_ROOT) and Story.next_beat(profile).is_empty(), "enough trust brings Wendell, and the resistance's root with him")
	_check(profile.buy("solidarity") and profile.trust == 1 and profile.royalties == int(filed["royalties"]) and not profile.buy("bandages"), "resistance nodes are paid for in trust, not royalties")
	_check(not profile.revealed("whisper") and int(Network.NODES["whisper"]["cost"]) >= 12 and int(Network.NODES["calm"]["cost"]) >= 9 and Network.NODES["whisper"]["requires"] == ["decoy"] and Network.NODES["calm"]["requires"] == ["killswitch"], "what takes the trouble out of defiance is at the far end of the tree, and dear")
	var old_save := Profile.new()
	old_save.bought.append_array([Network.RESISTANCE_ROOT, "whisper"])
	_check(old_save.revealed("whisper") and old_save.perk("friendly_acts") > 0.0, "a save that bought it where it used to be still has it, and can see it")
	profile.trust = 80
	for node_id: String in ["bandages", "mole", "exit", "decoy", "killswitch", "calm", "whisper"]:
		_check(profile.buy(node_id), "buying %s" % node_id)
	var backed := Season.new(62, profile)
	for contestant in backed.cast:
		contestant.defiance = 3
	backed.begin_episode()
	_check(backed.episode.hand.has("bandage") and backed.episode.hand.size() == Content.OPENING_HAND + 1 and backed.group.all(func(contestant: Contestant) -> bool: return contestant.defiance == 2) and is_equal_approx(backed.heal_between_episodes(), Content.HEAL_BETWEEN_EPISODES + 0.2) and backed.escape_pay == 3.0, "the resistance shapes a season: a bandage in hand, calmer contestants, better healing, paid escapes")
	var hostile := false
	for seed_value in range(1, 120):
		var rebel := _contestant("plain", 20)
		var friendly := _episode([rebel, _contestant("plain", 20)], ["laser", "laser", "laser"], [], [], seed_value, {"friendly_acts": true})
		rebel.defiance = 1 + seed_value % 5
		for event in friendly.next_room():
			hostile = hostile or event["kind"] == "sabotage" or event["kind"] == "camera" or event["kind"] == "sulk"
	_check(not hostile, "with the whisper network, defiant contestants never go after the showrunner")
	_check(profile.buy("signal") and profile.formats().has("lastbroadcast"), "the pirate signal opens The Last Broadcast")
	var last := Season.new(63, profile, "lastbroadcast")
	last.begin_episode()
	for contestant in last.group:
		contestant.spectacle = 50.0
		contestant.hp = 5
	last.group[0].hp = 0
	var ended := last.end_episode()
	_check(ended["passed"] and ended["broken"] and last.state == Season.State.CANCELLED, "in The Last Broadcast one death ends the season")
	var clean := Season.new(64, profile, "lastbroadcast")
	for step in range(clean.episode_count()):
		clean.begin_episode()
		for contestant in clean.group:
			contestant.spectacle = 200.0
			contestant.hp = 5
		clean.end_episode()
	var before := profile.royalties
	profile.add_season(clean)
	_check(clean.state == Season.State.RENEWED and profile.endings.has("rebel") and profile.royalties == before and str(Story.next_beat(profile).get("id", "")) != "", "finishing it with nobody dead is the rebel ending, and pays nothing")
	_finished = true


func _test_story() -> void:
	var profile := Profile.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_check(Story.next_beat(profile).is_empty() and Story.hijack_line(profile, rng).is_empty() and not Story.colleague_line("dana", profile).is_empty() and not Story.colleague_line("wendell", profile).is_empty(), "a new showrunner has no story yet, only colleagues")
	profile.seen.append("hijack")
	_check(Story.HIJACK_LINES.has(Story.hijack_line(profile, rng)), "once the contestants have the line, they use it")
	profile.renewals = 1
	profile.seasons_played = 5
	var ids := PackedStringArray()
	for step in range(6):
		var beat := Story.next_beat(profile)
		if beat.is_empty():
			break
		ids.append(str(beat["id"]))
		Story.settle(beat, profile)
	_check(ids == PackedStringArray(["receipt", "favourite", "camera"]), "beats arrive once each, in order, as their conditions are met")
	profile.bought.append("head")
	var top := Story.next_beat(profile)
	Story.settle(top, profile)
	_check(str(top["id"]) == "loyal" and profile.endings.has("loyal") and Story.system_line(profile, rng) != "x", "reaching the top floor is the loyal ending")
	var ids_seen := {}
	var unique := true
	for beat in Story.BEATS:
		unique = unique and not ids_seen.has(beat["id"]) and not str(beat["text"]).is_empty()
		ids_seen[beat["id"]] = true
		if beat.has("grants"):
			unique = unique and Network.NODES.has(beat["grants"])
		if (beat["when"] as Dictionary).has("owns"):
			unique = unique and Network.NODES.has(beat["when"]["owns"])
	_check(unique, "every beat has its own id, some words, and real nodes behind it")
	_finished = true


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
	_check(steps == Content.ROOMS_PER_EPISODE - 1 and episode.hand.size() == mini(Content.MAX_HAND, Content.OPENING_HAND + steps * Content.DRAW_PER_ROOM), "each room draws more cards, up to the hand limit")
	group[0].hp = 1
	group[0].spectacle = 10.0
	group[1].hp = 0
	group[1].spectacle = 10.0
	var results := episode.results()
	_check(results["total"] == roundi(10 * 10 * Content.SAFE_JACKPOT_SHARE * Content.VIEWERS_PER_SPECTACLE) + roundi(10 * Content.SHOCK_MULTIPLIER * Content.VIEWERS_PER_SPECTACLE), "a 1 HP survivor walked there safely pays less; a death pays the shock once")
	group[0].gasp = Content.NAILBITER_GASP
	_check(int(episode.results()["total"]) == roundi(10 * 10 * (1.0 + Content.NAILBITER_GASP) * Content.VIEWERS_PER_SPECTACLE) + roundi(10 * Content.SHOCK_MULTIPLIER * Content.VIEWERS_PER_SPECTACLE) and str(episode.results()["rows"][0]["label"]) == "HANGING BY A THREAD", "after a scare that could have killed them, 1 HP is the full x10 jackpot")
	_finished = true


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
	_check(results_fail["passed"] and results_fail["warning"] and season.state == Season.State.PLAYING and season.warnings == 0 and is_equal_approx(season.target_bonus, Content.WARNING_TARGET_RISE), "the first missed target is a warning, and the next target is higher")
	_check(Season.from_dict(JSON.parse_string(JSON.stringify(season.to_dict())), null).warnings == 0, "and the warning stays used after a save")
	season.begin_episode()
	var second_fail := season.end_episode()
	_check(not second_fail["passed"] and season.state == Season.State.CANCELLED, "missing the target again cancels the show")
	var shop := Season.new(7)
	shop.budget = 1000
	var offers := shop.shop_offers()
	_check((offers["cards"] as Array).size() == 3 and shop.buy_sponsor(str(offers["sponsor"])) and shop.buy_card(offers["cards"][0]), "the shop sells cards and sponsors")
	_finished = true


func _test_backstage() -> void:
	var events_sound := true
	for id: String in Content.BACKSTAGE:
		var data: Dictionary = Content.BACKSTAGE[id]
		events_sound = events_sound and (data["options"] as Array).size() >= 2 and ["", "famous", "defiant", "weakest"].has(str(data.get("subject", "")))
		for option: Dictionary in data["options"]:
			var sides: Array = option.get("coin", [option])
			for side: Dictionary in sides:
				events_sound = events_sound and side.has("after")
	_check(events_sound, "every backstage event has options, a known subject and something to say afterwards")
	var season := Season.new(91)
	while season.episode_index < Content.BACKSTAGE_EPISODES[0] and season.state == Season.State.PLAYING:
		season.begin_episode()
		for contestant in season.group:
			contestant.spectacle = 200.0
			contestant.hp = 4
		season.end_episode()
	_check(season.episode_index == Content.BACKSTAGE_EPISODES[0] and Content.BACKSTAGE.has(season.backstage_event), "something comes up backstage before the episodes in BACKSTAGE_EPISODES")
	season.group[2].fame = 3
	season.group[2].defiance = 2
	season.group[2].display_name = "Morag Pew"
	season.backstage_event = "agent"
	season.budget = 30
	_check(season.backstage_subject() == season.group[2] and str(season.backstage_story()["text"]).begins_with("Morag Pew's agent") and season.backstage_options()[0]["enabled"], "an event about someone names the best-known survivor")
	var after := season.resolve_backstage(0)
	_check(season.budget == 5 and season.group[2].defiance == 0 and after.begins_with("Morag Pew signs") and season.backstage_event.is_empty() and season.backstage_seen.has("agent"), "paying the agent settles their defiance, and the event is put away")
	season.backstage_event = "lunch"
	_check(not season.backstage_options()[1]["enabled"] and season.resolve_backstage(1).is_empty() and season.backstage_event == "lunch", "an option you can't pay for stays shut")
	var before := season.target()
	season.resolve_backstage(0)
	_check(season.budget == 55 and season.target() == roundi(before * 1.15), "an executive's deal pays now and raises the next target")
	season.backstage_event = "leak"
	var leaked := roundi(Content.EPISODE_TARGETS[season.episode_index] * 0.2 / 1000.0) * 1000
	_check(str(season.backstage_options()[0]["text"]).contains("%d,000 viewers" % (leaked / 1000)), "a head start is shown as a share of the next target")
	var calm := season.group[0].defiance
	season.resolve_backstage(0)
	_check(season.head_start == leaked and season.group[0].defiance == calm + 1, "leaning into a leak buys a head start and raises defiance")
	season.backstage_event = "props"
	var size := season.deck.size()
	var found := season.resolve_backstage(0)
	_check(season.deck.size() == size + 1 and found.contains(str(Content.CARDS[season.deck[size]]["name"])), "the prop box adds a card to the deck and says which")
	season.backstage_event = "medic"
	season.group[4].hp = 2
	season.budget = 20
	_check(season.backstage_subject() == season.group[4] and not season.resolve_backstage(0).is_empty() and season.group[4].hp == season.group[4].max_hp, "the medic patches up the weakest survivor")
	season.backstage_event = "agent"
	var released := season.backstage_subject()
	season.resolve_backstage(2)
	_check(not season.group.has(released) and season.open_slots() == 1, "releasing someone sends them home alive")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(season.to_dict()))
	var resumed := Season.from_dict(saved, Profile.new())
	_check(resumed.head_start == leaked and is_equal_approx(resumed.target_bonus, 0.15) and resumed.backstage_seen == season.backstage_seen, "what was arranged backstage is saved with the season")
	var episode := season.begin_episode()
	_check(int(episode.results()["total"]) == roundi(leaked * episode.buzz) and int(episode.results()["head_start"]) == leaked and season.head_start == 0, "the head start is on the board when the episode opens (times the buzz it starts with)")
	for contestant in season.group:
		contestant.spectacle = 500.0
		contestant.hp = 1
	var results := season.end_episode()
	_check(int(results["target"]) == roundi(before * 1.15) and is_zero_approx(season.target_bonus) and season.backstage_event.is_empty(), "the raised target lasts one episode, and nothing comes up before the next")
	var alone := Season.new(92, Profile.new())
	alone.episode_index = Content.BACKSTAGE_EPISODES[0]
	var seen := {}
	for attempt in range(40):
		seen[alone.call("_roll_backstage")] = true
	_check(seen.size() == 3 and seen.has("leak") and seen.has("crew") and seen.has("props"), "with nobody left, only events about nobody come up, from the starting pool")
	_finished = true


func _test_cut_in() -> void:
	var season := Season.new(95)
	season.begin_episode()
	_check(season.episode.cut_in.is_empty() and season.episode.cut_in_room() == -1, "nobody cuts in during the first two episodes")
	season.episode_index = 2
	var later := season.begin_episode()
	var desks := season.rivals.map(func(rival: Dictionary) -> int: return int(rival["desk"]))
	_check(desks.has(int(later.cut_in["desk"])) and int(later.cut_in["room"]) >= 1 and int(later.cut_in["room"]) < Content.ROOMS_PER_EPISODE and str(later.cut_in["card"]) == Content.CUT_IN_CARDS[2], "from the third episode a rival desk cuts in on a later room")
	for rival in season.rivals:
		rival["alive"] = false
	_check(season.begin_episode().cut_in.is_empty(), "unless there is no other desk left")
	var sturdy := _contestant("plain", 20)
	var frail := _contestant("fragile", 3)
	var episode := _episode([sturdy, frail], ["laser"], [], ["green", "blades"], 9, {"cut_in": {"desk": 5, "room": 1, "card": "blade"}})
	_check(episode.cut_in_room() == 1 and episode.cut_in_range() == Vector2i(3, 9) and episode.cut_in_worst(sturdy) == 9 and episode.cut_in_worst(frail) == 10, "the cut-in can be seen coming: its room, its range there and the most it could do")
	_check(episode.cut_in_risk() == PackedStringArray(["fragile"]), "and who it could kill")
	var events := episode.next_room(true)
	_check(episode.cut_in_pending() and sturdy.hp == 20 and frail.hp == 3 and not events.any(func(event: Dictionary) -> bool: return str(event["kind"]) == "cutin"), "the screen can hold the cut-in to play it out")
	var preview := episode.cut_in_preview()
	var target: Contestant = preview["target"]
	_check(int(preview["desk"]) == 5 and [sturdy, frail].has(target) and (preview["values"] as Array).size() == 7 and is_equal_approx(float(preview["risk"]), 1.0 if target == frail else 0.0), "with who it will land on, what it could deal and the odds")
	var landed := episode.resolve_cut_in()
	_check(str(landed[0]["kind"]) == "cutin" and int(landed[0]["amount"]) == 5 and target.hp < target.max_hp and target.spectacle > 0.0 and not episode.cut_in_pending() and episode.cut_in_room() == -1, "it lands as a hit that pays you, once")
	_check(episode.resolve_cut_in().is_empty(), "and can't land twice")
	var lucky_escape := 0
	for seed_value in range(1, 40):
		var brave := _contestant("plain", 4)
		var risky := _episode([brave], [], [], [], seed_value, {"cut_in": {"desk": 1, "room": 1, "card": "pit"}})
		var happened := risky.next_room()
		if brave.is_alive() and brave.gasp > 0.0:
			lucky_escape += 1
			_check(happened.any(func(event: Dictionary) -> bool: return str(event["kind"]) == "gasp") and is_equal_approx(brave.gasp, Content.GASP_PER_KILL_CHANCE / 3.0), "surviving a cut-in that could have killed pays a gasp")
			break
	_check(lucky_escape == 1, "a cut-in resolves by itself when nobody holds it")
	var gone := _contestant("plain", 20)
	var empty := _episode([gone], [], [], [], 9, {"cut_in": {"desk": 1, "room": 1, "card": "pit"}})
	gone.hp = 0
	_check(empty.next_room().size() == 1 and not empty.cut_in_pending(), "with nobody standing, the cut-in has nobody to land on")
	_finished = true


func _test_showdown() -> void:
	var season := Season.new(97)
	_check(not season.begin_episode().showdown, "an ordinary episode has no showdown")
	season.episode_index = season.episode_count() - 1
	_check(season.begin_episode().showdown, "the season's last episode can have one")
	var star := _contestant("plain", 20)
	star.display_name = "Morag Pew"
	star.fame = 3
	star.defiance = 3
	var rookie := _contestant("plain", 20)
	rookie.defiance = 5
	var episode := _episode([star, rookie], [], [], [], 9, {"showdown": true, "encounters": {Content.ROOMS_PER_EPISODE - 2: "door"}})
	_check(episode.pending_encounter().is_empty() and episode.showdown_star() == star, "nothing happens before the last corridor; the angriest star is the one who will call it")
	while episode.room < episode.room_count() - 2:
		episode.next_room()
	star.defiance = 3
	rookie.defiance = 5
	rookie.on_segment = false
	rookie.running = false
	_check(episode.pending_encounter() == Content.SHOWDOWN and episode.encounter_subject() == star, "before the last room, the showdown takes the corridor from whatever was there")
	_check(str(episode.encounter_story()["text"]).begins_with("Morag Pew has stopped") and str(episode.encounter_options()[0]["text"]).begins_with("Morag Pew's defiance") and (episode.encounter_options()[1]["risk"] as PackedStringArray).is_empty(), "it names the star, and a star with health to spare isn't at risk")
	star.hp = 6
	_check(episode.encounter_options()[1]["risk"] == PackedStringArray(["Morag Pew"]), "a duel that could kill them says so")
	var events := episode.resolve_encounter(1)
	var gasped := events.any(func(event: Dictionary) -> bool: return str(event["kind"]) == "gasp")
	_check(episode.bonus_viewers == 30000 and star.hp < 6 and (not star.is_alive() or (gasped and is_equal_approx(star.gasp, Content.GASP_PER_KILL_CHANCE * 0.6))), "settling it on air hits the star alone, for viewers, and a survivor is paid a gasp")
	_check(episode.pending_encounter().is_empty(), "and the corridor is clear")
	var calm := _contestant("plain", 20)
	calm.fame = 2
	calm.defiance = 4
	var other := _contestant("plain", 20)
	other.defiance = 2
	var mercy := _episode([calm, other], [], [], [], 9, {"showdown": true})
	mercy.room = Content.ROOMS_PER_EPISODE - 2
	mercy.resolve_encounter(0)
	_check(calm.defiance == 0 and other.defiance == 1 and mercy.trust == 2, "giving them the mic calms the star and the group, and earns trust")
	mercy.next_room()
	_check(mercy.airtime_notes.has("-1 the corridor"), "at the cost of airtime on the Finale Stage")
	var lit := _contestant("plain", 20)
	lit.fame = 2
	lit.defiance = 2
	var cut := _episode([lit], [], [], [], 9, {"showdown": true})
	cut.room = Content.ROOMS_PER_EPISODE - 2
	cut.resolve_encounter(2)
	_check(lit.defiance == 4 and is_equal_approx(lit.spotlight, 1.0), "cutting their mic makes them angrier")
	cut.next_room()
	_check(is_equal_approx(lit.spotlight, 2.0), "and puts them in the spotlight in the last room")
	var nobody := _contestant("plain", 20)
	nobody.defiance = 6
	var quiet := _episode([nobody], [], [], [], 9, {"showdown": true, "encounters": {Content.ROOMS_PER_EPISODE - 2: "door"}})
	quiet.room = Content.ROOMS_PER_EPISODE - 2
	_check(quiet.pending_encounter() == "door", "with no defiant star, the corridor is an ordinary one")
	_finished = true


func _test_daily() -> void:
	var first := Season.daily_season("2026-10-01")
	var again := Season.daily_season("2026-10-01")
	var tomorrow := Season.daily_season("2026-10-02")
	var names := func(season: Season) -> Array:
		return season.casting_call().map(func(contestant: Contestant) -> String: return contestant.display_name)
	_check(names.call(first) == names.call(again) and names.call(first) != names.call(tomorrow) and first.daily == "2026-10-01", "a day's broadcast has the same cast every time, and tomorrow's is different")
	_check(first.begin_episode().rooms == again.begin_episode().rooms and first.shop_offers() == again.shop_offers(), "and the same rooms and shop")
	_check(first.everything and first.budget == 0 and first.pool_ids(Content.CARDS).size() == Content.CARDS.keys().filter(func(card_id: String) -> bool: return not Content.CARDS[card_id].has("solo") and not Content.CARDS[card_id].has("tool") and not Content.RETIRED.has(card_id)).size(), "with everything unlocked (but the One-Man Show's own, and tools) and nobody's perks")
	var profile := Profile.new()
	profile.royalties = 300
	profile.buy("budget1")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(first.to_dict()))
	var resumed := Season.from_dict(saved, profile)
	_check(resumed.daily == "2026-10-01" and resumed.everything and resumed.budget == first.budget, "a daily left between episodes comes back as a daily")
	_check(profile.daily_bonus("2026-10-01") == Network.DAILY_BONUS and not profile.daily_done("2026-10-01"), "the first broadcast finished each day pays a bonus")
	first.total_viewers = 100000
	first.state = Season.State.CANCELLED
	var before := profile.royalties
	var report := profile.add_season(first)
	_check(int(report["daily_bonus"]) == Network.DAILY_BONUS and profile.royalties == before + 10 + Network.DAILY_BONUS and profile.daily_done("2026-10-01") and profile.daily_best == 100000 and profile.daily_streak == 1 and str(report["entry"]["title"]) == "The Daily, 2026-10-01", "finishing it pays the bonus once and starts a streak")
	again.total_viewers = 250000
	again.state = Season.State.CANCELLED
	_check(int(profile.add_season(again)["daily_bonus"]) == 0 and profile.daily_best == 250000 and profile.daily_streak == 1, "a second go the same day pays no bonus, and keeps the better score")
	_check(profile.daily_bonus("2026-10-02") == Network.DAILY_BONUS + Network.DAILY_STREAK_BONUS and profile.daily_bonus("2026-10-03") == Network.DAILY_BONUS, "the next day's bonus is bigger; a missed day's is not")
	tomorrow.total_viewers = 50000
	tomorrow.state = Season.State.CANCELLED
	profile.add_season(tomorrow)
	_check(profile.daily_streak == 2 and profile.daily_best == 50000 and profile.daily_date == "2026-10-02", "finishing tomorrow's keeps the streak and starts its own best")
	var late := Season.daily_season("2026-10-09")
	late.state = Season.State.CANCELLED
	profile.add_season(late)
	_check(profile.daily_streak == 1, "a gap starts the streak again")
	_finished = true


func _test_defiance_build() -> void:
	var angry := _contestant("plain", 20)
	angry.defiance = 3
	var other := _contestant("plain", 20)
	other.defiance = 2
	var episode := _episode([angry, other], ["hush", "openmic", "example", "laser"], [], [])
	_play(episode, "hush", 0)
	_check(angry.defiance == 1 and angry.hp == 20, "Hush Money takes 2 off a contestant's defiance")
	_play(episode, "openmic", 0)
	_play(episode, "laser", 0)
	_check(angry.defiance == 3 and is_equal_approx(angry.spectacle, 2.0 * 3.0), "Open Mic triples their hits for the room and riles them")
	_play(episode, "example", 0)
	_check(angry.hp < 18 and angry.defiance == 3 and other.defiance == 1, "Make an Example hurts one and cows the rest")
	var first := _contestant("plain", 20)
	first.defiance = 4
	var second := _contestant("plain", 20)
	second.defiance = 2
	var riot := _episode([first, second], [], ["riot"], [])
	first.spectacle = 10.0
	_check(int(riot.results()["unrest_bonus"]) == roundi(10000 * Content.RIOT_PER_UNREST * 6) and int(riot.results()["total"]) == 10000 + int(riot.results()["unrest_bonus"]), "Riot Gear Rentals pays for every point of unrest")
	var calmed := _contestant("plain", 20)
	calmed.defiance = 1
	var quiet := _contestant("plain", 20)
	var cop := _episode([calmed, quiet], [], ["goodcop"], [])
	var events := cop.next_room()
	_check(calmed.defiance == 0 and events.any(func(event: Dictionary) -> bool: return str(event["text"]).begins_with("Good Cop")), "Good Cop Coffee takes 1 off the angriest contestant in each room")
	cop.next_room()
	_check(calmed.defiance == 0, "and leaves a calm group alone")
	var rebels: Array = []
	for index in range(4):
		var rebel := _contestant("plain", 20)
		rebel.defiance = 3
		rebels.append(rebel)
	var uprising := _episode(rebels, [], ["ppv"], [])
	uprising.next_room()
	_check(uprising.mutiny_viewers == Content.PPV_VIEWERS and int(uprising.results()["mutiny"]) == Content.PPV_VIEWERS and int(uprising.results()["total"]) >= Content.PPV_VIEWERS, "Pay-Per-View Uprisings pays when the group mutinies")
	_check(DeskPanel.mark(Content.CARDS["hush"]) == DeskPanel.mark(Content.CARDS["openmic"]) and DeskPanel.mark(Content.CARDS["hush"]) != DeskPanel.mark(Content.CARDS["guilt"]), "the defiance cards carry a mark of their own")
	_finished = true


func _test_segments_and_luck() -> void:
	var star := _contestant("plain", 20)
	star.display_name = "Morag Pew"
	star.fame = 3
	var rookie := _contestant("plain", 20)
	var unsponsored := _episode([star, rookie], ["laser"], [], [])
	_check(is_zero_approx(unsponsored.segment_chance(star)), "with no sponsor, nobody is borrowed for a segment")
	var sponsored := _episode([star, rookie], ["laser"], ["splat"], [])
	_check(is_equal_approx(sponsored.segment_chance(star), Content.SEGMENT_CHANCE * 3) and is_zero_approx(sponsored.segment_chance(rookie)), "a sponsor may borrow a contestant the audience knows, more likely the better known")
	sponsored.favourite = rookie
	_check(sponsored.popularity(rookie) == Content.FAVOURITE_POPULARITY and sponsored.segment_chance(rookie) > 0.0, "and the audience's favourite counts as known")
	var taken := 0
	var most := 0
	var last_room := 0
	for seed_value in range(1, 200):
		var first := _contestant("plain", 20)
		first.fame = 5
		var second := _contestant("plain", 20)
		second.fame = 5
		var episode := _episode([first, second], ["laser"], ["splat"], [], seed_value)
		var events := episode.next_room()
		var away := [first, second].filter(func(contestant: Contestant) -> bool: return contestant.on_segment)
		most = maxi(most, away.size())
		if away.size() == 1 and taken == 0:
			taken += 1
			var who: Contestant = away[0]
			episode.airtime = 5
			_check(events.any(func(event: Dictionary) -> bool: return str(event["kind"]) == "segment" and event["who"] == who) and not episode.can_play(0, episode.contestants.find(who)) and not episode.standing().has(who) and episode.budget_bonus == Content.SEGMENT_PAY, "someone on a segment can't be targeted in that room, and the sponsor pays for the time")
			episode.next_room()
			if not who.on_segment:
				_check(episode.can_play(0, episode.contestants.find(who)), "and they are back for the next room")
		episode.room = Content.ROOMS_PER_EPISODE - 2
		first.on_segment = false
		second.on_segment = false
		episode.next_room()
		last_room += [first, second].filter(func(contestant: Contestant) -> bool: return contestant.on_segment).size()
	_check(taken == 1 and most == 1, "one contestant a room at most")
	_check(last_room == 0, "and never in the last room")
	var dodges := 0
	for seed_value in range(1, 60):
		var lucky := _contestant("lucky", 20)
		var episode := _episode([lucky], ["laser"], [], [], seed_value)
		var events := _play(episode, "laser", 0)
		if str(events[0]["kind"]) == "dodge":
			dodges += 1
			if dodges == 1:
				_check(lucky.hp == 20 and is_equal_approx(lucky.spectacle, 2.0 * Content.LUCKY_DODGE_SPECTACLE), "a Lucky dodge costs no health and still earns half the hit's spectacle")
	_check(dodges > 5 and dodges < 30, "a Lucky contestant dodges about a quarter of hits")
	var dodged_death := false
	var took_it := false
	for seed_value in range(1, 200):
		var brave := _contestant("lucky", 2)
		var plain := _contestant("plain", 2)
		var episode := _episode([brave, plain], ["pit"], [], [], seed_value)
		if seed_value == 1:
			_check(is_equal_approx(episode.kill_chance("pit", brave), 0.75) and is_equal_approx(episode.gasp_chance("pit", brave), 1.0) and is_equal_approx(episode.gasp_chance("pit", plain), episode.kill_chance("pit", plain)), "a Lucky contestant is less likely to die, and their gasp is still paid on the whole danger")
		var events := _play(episode, "pit", 0)
		if brave.is_alive() and not dodged_death:
			dodged_death = true
			_check(str(events[0]["kind"]) == "dodge" and events.any(func(event: Dictionary) -> bool: return str(event["kind"]) == "gasp" and int(event["amount"]) == 100) and is_equal_approx(brave.gasp, Content.GASP_PER_KILL_CHANCE), "dodging a hit that would have killed them pays the gasp in full")
		elif not brave.is_alive():
			took_it = true
	_check(dodged_death and took_it, "and they can still die")
	_finished = true


func _test_backlot_cards() -> void:
	var one := _contestant("plain", 20)
	var two := _contestant("fragile", 20)
	var episode := _episode([one, two], ["scalpel", "finisher", "replay", "sympathy", "blade"], [], [])
	_play(episode, "scalpel", 0)
	_check(one.hp == 17 and episode.damage_range("anvil", one) == Vector2i(10, 14), "Surgical Strike is exactly 3; a Falling Anvil is 10 to 14")
	_play(episode, "replay", 0)
	_check(is_equal_approx(one.spectacle, 6.0) and one.hp == 17, "a Slow-Motion Replay counts their last hit again, and hurts nobody")
	_check(episode.damage_range("finisher", one) == Vector2i.ZERO and is_zero_approx(episode.kill_chance("finisher", one)), "The Finishing Touch does nothing to someone above 4 HP")
	two.hp = 4
	_check(episode.damage_range("finisher", two) == Vector2i(3, 3) and is_zero_approx(episode.kill_chance("finisher", two)), "and can't kill")
	_play(episode, "finisher", 1)
	_check(two.hp == 1 and is_equal_approx(two.spectacle, 3.0), "at 4 HP or less it lands them on exactly 1, whatever their perk")
	one.defiance = 2
	_play(episode, "sympathy", 0)
	_check(one.defiance == 1 and is_equal_approx(one.spotlight, 1.5), "a Sympathy Vote puts them in a softer spotlight and calms them")
	var a := _contestant("plain", 20)
	var b := _contestant("plain", 20)
	var chaos := _episode([a, b], ["doubleornothing", "blindfold", "confetti", "spa"], [], [])
	_check(chaos.hit_outcomes("doubleornothing", a).size() == 2 and chaos.damage_range("doubleornothing", a) == Vector2i(2, 9), "Double or Nothing rolls 2 or 9")
	_play(chaos, "blindfold", -1)
	_check(a.fear and b.fear and a.hp == 20, "a Blindfold Round terrifies everyone")
	_play(chaos, "confetti", -1)
	_check(a.hp < 20 and b.hp < 20, "a Confetti Cannon hits everyone")
	var hurt := a.hp
	_play(chaos, "spa", -1)
	_check(a.hp > hurt and a.hp <= 20, "a Spa Day heals everyone")
	var c := _contestant("plain", 20)
	var d := _contestant("plain", 20)
	var tempo := _episode([c, d], ["cuecards", "overtime", "encore", "laser", "pit", "blade", "blade", "blade"], [], [], 4)
	tempo.hand.assign(["cuecards", "overtime", "encore", "laser"])
	tempo.draw_pile.assign(["pit", "blade", "blade", "blade"])
	tempo.airtime = 3
	_play(tempo, "cuecards", -1)
	_check(tempo.hand.size() == 5 and tempo.airtime == 3, "Cue Cards draws 2 for nothing")
	_play(tempo, "overtime", -1)
	_check(tempo.airtime == 5 and c.defiance == 1 and d.defiance == 1 and tempo.airtime_notes.has("+2 Overtime"), "Overtime buys 2 airtime with everyone's patience")
	_play(tempo, "laser", 0)
	_play(tempo, "encore", -1)
	_check(tempo.hand.has("laser") and not tempo.discard_pile.has("laser") and tempo.discard_pile.has("encore") and tempo.airtime == 3, "an Encore brings the last card played back to the hand")
	var e := _contestant("plain", 20)
	var f := _contestant("plain", 20)
	var wet := _episode([e, f], ["hose", "taser", "glass", "salt", "salt"], [], [])
	_play(wet, "hose", -1)
	_check(e.wet and f.wet and e.hp < 20, "a Fire Hose soaks and hurts everyone")
	var before := e.hp
	_play(wet, "taser", 0)
	_check(e.hp == before - 6 and not e.wet, "a Stage Taser is exactly 3, doubled on the wet")
	before = f.hp
	_play(wet, "salt", 1)
	_check(f.hp == before, "Salt in the Wound does nothing to someone who isn't bleeding")
	_play(wet, "glass", -1)
	_check(e.bleed == 1 and f.bleed == 1, "a Broken Glass Floor makes everyone bleed")
	f.bleed = 2
	_play(wet, "salt", 1)
	_check(f.hp == before - 6, "and then the salt deals 3 for each point of bleeding")
	var g := _contestant("plain", 20)
	var h := _contestant("plain", 20)
	g.defiance = 2
	h.defiance = 3
	var crowd := _episode([g, h], ["pep", "scapegoat"], [], [])
	_play(crowd, "pep", -1)
	_check(g.defiance == 1 and h.defiance == 2, "a Pep Talk takes 1 off everyone's defiance")
	_play(crowd, "scapegoat", 0)
	_check(g.defiance == 4 and h.defiance == 0, "The Scapegoat takes the blame, and the rest calm down")
	_finished = true


func _test_new_perks() -> void:
	var ham := _contestant("ham", 4)
	var gasps := false
	for seed_value in range(1, 60):
		ham.hp = 4
		ham.gasp = 0.0
		var episode := _episode([ham], ["pit"], [], [], seed_value)
		_play(episode, "pit", 0)
		if ham.is_alive() and not gasps:
			gasps = true
			_check(is_equal_approx(ham.gasp, Content.GASP_PER_KILL_CHANCE / 3.0 * Content.HAM_GASP), "a Ham's gasps pay half as much again")
	_check(gasps, "(a Ham survived a gamble to check it)")
	var hothead := _contestant("hothead", 20)
	var plain := _contestant("plain", 20)
	var angry := _episode([hothead, plain], ["laser"], [], [])
	_check(hothead.defiance == 1 and plain.defiance == 0 and not Season.new(3).pool_ids(Content.PERKS).has("hothead"), "a Hothead (from an old save) still arrives with a grudge; the perk is retired")
	var stubborn := _contestant("stubborn", 3)
	var dug := _episode([stubborn], ["blade", "blade"], [], [])
	_check(is_zero_approx(dug.kill_chance("blade", stubborn)) and stubborn.refuses_death(), "a Stubborn contestant can't be killed by the first hit that should")
	var events := _play(dug, "blade", 0)
	_check(stubborn.hp == 1 and str(events[0]["kind"]) == "saved" and not stubborn.refuses_death() and dug.kill_chance("blade", stubborn) > 0.9, "it leaves them at 1 HP, once")
	_play(dug, "blade", 0)
	_check(not stubborn.is_alive(), "and the next one kills them")
	var brittle := _contestant("brittle", 30)
	var snap := _episode([brittle], ["laser", "mimic"], [], [])
	_check(snap.damage_range("laser", brittle) == Vector2i(2, 2) and snap.damage_range("mimic", brittle) == Vector2i(4, 8), "a Brittle contestant takes 2 more from a hit of 5 or more")
	var loyal := _contestant("loyal", 20)
	loyal.defiance += 3
	var dying := _contestant("plain", 1)
	var faithful := _episode([loyal, dying], ["laser"], [], [])
	_play(faithful, "laser", 1)
	_check(loyal.defiance == 0 and not dying.is_alive(), "a Loyal contestant's defiance never rises, even watching someone die")
	var conductive := _contestant("conductive", 20)
	var zap := _episode([conductive], ["buzzer"], [], [])
	_check(zap.damage_range("buzzer", conductive) == Vector2i(4, 5), "a Conductive contestant takes 2 more from shock")
	var beloved := _contestant("beloved", 1)
	var witness := _contestant("plain", 20)
	var grief := _episode([beloved, witness], ["laser"], [], [])
	_play(grief, "laser", 0)
	_check(is_equal_approx(beloved.shock_scale, Content.BELOVED_SHOCK) and witness.defiance == Content.BELOVED_GRIEF, "a Beloved contestant's death pays double and angers everyone twice over")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var veteran := CastGenerator.roll_contestant(rng, ["veteran"] as Array[String])
	_check(veteran.perk == "veteran" and veteran.fame == 1, "a Veteran arrives already known")
	var hardy_season := Season.new(61)
	hardy_season.begin_episode()
	hardy_season.group[0].perk = "hardy"
	hardy_season.group[1].perk = "plain"
	for contestant in hardy_season.group:
		contestant.max_hp = 20
		contestant.hp = 2
		contestant.spectacle = 50.0
	hardy_season.end_episode()
	_check(hardy_season.group[0].hp == 2 + 12 and hardy_season.group[1].hp == 2 + 6, "a Hardy contestant heals twice as much between episodes")
	var fresh := Season.new(62, Profile.new())
	_check(fresh.pool_ids(Content.PERKS).size() == Content.PERKS.keys().filter(func(perk_id: String) -> bool: return int(Content.PERKS[perk_id]["tier"]) == 0 and not Content.RETIRED.has(perk_id)).size() and fresh.cast.all(func(contestant: Contestant) -> bool: return int(Content.PERKS[contestant.perk]["tier"]) == 0), "a new showrunner's cast has only the starting perks")
	var scouted := Profile.new()
	scouted.royalties = 200
	_check(scouted.buy("agency") and scouted.buy("scout1") and Season.new(63, scouted).pool_ids(Content.PERKS).has("ham"), "the Talent Agency's scouts add perks to the cast")
	var names := {}
	for contestant in Season.new(64).cast:
		names[contestant.display_name] = true
	_check(names.size() >= Content.CAST_SIZE - 2, "nobody in a cast shares a name")
	_finished = true


func _test_backlot_sponsors_and_rooms() -> void:
	var fav := _contestant("plain", 20)
	var other := _contestant("plain", 20)
	_check(not Season.new(3).pool_ids(Content.SPONSORS).has("tabloid") and not Season.new(3).pool_ids(Content.SPONSORS).has("swimwear"), "The Daily Gawp and Soggy Bottom Swimwear are retired")
	var patient := _contestant("plain", 20)
	patient.hp = 5
	var clinic := _episode([patient], ["bandage"], ["pharma"], [])
	patient.hp = 5
	_play(clinic, "bandage", 0)
	_check(patient.hp >= 10 and patient.hp <= 13, "Mostly Legal Pharmaceuticals adds 2 to every heal")
	var runner := _episode([_contestant("plain", 20)], ["laser", "laser", "laser", "laser", "laser", "laser", "laser", "laser", "laser"], ["stopwatch", "earlybird"], [])
	_check(runner.airtime_notes.has("+1 Early Bird"), "Early Bird Breakfast Cereal adds airtime in the first room")
	runner.next_room()
	_check(runner.hand.size() == Content.OPENING_HAND + Content.DRAW_PER_ROOM + 1 and not runner.airtime_notes.has("+1 Early Bird"), "Tick-Tock Stopwatches draws 1 more in every new room; the cereal skips the middle rooms")
	while not runner.is_last_room():
		runner.next_room()
	_check(runner.airtime_notes.has("+1 Early Bird"), "and comes back for the last")
	var top := false
	for seed_value in range(1, 60):
		var mark := _contestant("plain", 30)
		var bookie := _episode([mark], ["pit"], ["bookies"], [], seed_value)
		_play(bookie, "pit", 0)
		if mark.hp == 26 and not top:
			top = true
			_check(is_equal_approx(mark.spectacle, 8.0), "Hi-Lo Bookmakers doubles a card's top roll")
	_check(top, "(a top roll came up to check it)")
	var star := _contestant("plain", 20)
	star.fame = Content.STAR_FAME
	var club := _episode([star, _contestant("plain", 20)], [], ["fanclub"], [])
	_check(int(club.results()["fan_club"]) == Content.FAN_CLUB_VIEWERS and int(club.results()["total"]) == Content.FAN_CLUB_VIEWERS, "Official Fan Club Ltd pays for every star still standing")
	var guest := _contestant("plain", 20)
	guest.defiance = 2
	var tour := _episode([guest], ["flame", "laser", "laser", "laser", "laser", "laser", "laser", "laser", "laser", "laser", "laser"], [], ["green", "gallery", "armoury", "ballpit"], 9, {"friendly_acts": true})
	tour.next_room()
	_check(is_equal_approx(tour.gasp_bonus, 0.5) and is_equal_approx(tour.gasp_rate(), Content.GASP_PER_KILL_CHANCE * 1.5), "gasps pay half as much again in The Viewing Gallery")
	var held := tour.hand.size()
	tour.next_room()
	_check(tour.hand.size() == mini(Content.MAX_HAND, held + Content.DRAW_PER_ROOM + 1), "The Prop Armoury hands over an extra card")
	tour.next_room()
	_check(tour.damage_range("flame", guest) == Vector2i(2, 5) and tour.damage_range("laser", guest) == Vector2i(2, 2), "hit-everyone cards deal 1 more in The Ball Pit")
	var mourner := _contestant("plain", 20)
	mourner.defiance = 2
	var service := _episode([mourner], [], [], ["green", "chapel", "lift"])
	service.next_room()
	_check(mourner.defiance == 1 and is_equal_approx(service.death_bonus, 1.0), "The Chapel of Rest calms the group and doubles what a death pays")
	service.next_room()
	_check(service.airtime == Content.AIRTIME_PER_ROOM - 1 and is_equal_approx(service.room_bonus, 0.5), "The Service Lift is short on airtime and long on spectacle")
	for room_id: String in Content.ROOMS:
		if not StageView.PALETTES.has(room_id):
			_check(false, "%s has no colours on the stage" % room_id)
	_finished = true


func _test_new_orders_and_demands() -> void:
	var patient := _contestant("plain", 20)
	var other := _contestant("plain", 20)
	var dry := _episode([patient, other], ["bandage", "laser"], [], [], 9, {"order": "nomedics"})
	_check(not dry.playable(dry.hand.find("bandage")) and dry.blocked_reason(dry.hand.find("bandage")) == "BANNED TONIGHT" and dry.playable(dry.hand.find("laser")), "No Medics on Set forbids heal cards")
	var everybody := _episode([patient, other], ["laser", "laser"], [], [], 9, {"order": "everybody"})
	_play(everybody, "laser", 0)
	_check(is_equal_approx(everybody.order_factor(), 0.8), "Everybody Plays costs viewers while anyone is untouched")
	_play(everybody, "laser", 1)
	_check(is_equal_approx(everybody.order_factor(), 1.0), "and nothing once everyone has taken a hit")
	var lenient := _episode([patient, other], ["laser"], [], [], 9, {"order": "everybody", "order_penalty": 0.5})
	_check(is_equal_approx(lenient.order_factor(), 0.9), "a mole in legal halves what a broken order costs")
	var season := Season.new(66)
	season.episode_index = Content.ORDER_EPISODES[0]
	var plain_target := season.target()
	var swept := false
	for attempt in range(60):
		season.begin_episode()
		if season.episode.order == "sweeps":
			swept = true
			_check(season.target() == roundi(plain_target * 1.15), "Sweeps Week raises that episode's target")
			break
		season.order_target = 0.0
	_check(swept, "(Sweeps Week came up to check it)")
	var bleeder := _contestant("plain", 20)
	var asked := _episode([bleeder], ["razor", "laser", "laser", "laser", "laser"], [], [], 9, {"demand": "bloody", "demand_sponsor": "x"})
	_check(not asked.demand_met(), "a sponsor that wants blood hasn't had it yet")
	_play(asked, "razor", 0)
	_check(asked.demand_met(), "and has once someone bleeds")
	asked.demand = "busy"
	_check(not asked.demand_met(), "one card is not a busy episode")
	asked.set("_cards_played", 10)
	_check(asked.demand_met(), "ten is")
	asked.demand = "calm"
	_check(asked.demand_met(), "no mutiny keeps a nervous sponsor happy")
	asked.demand = "gasp"
	_check(not asked.demand_met(), "a sponsor that wants a gasp waits for one")
	var works := true
	for encounter_id: String in Content.ENCOUNTERS:
		for option in range((Content.ENCOUNTERS[encounter_id]["options"] as Array).size()):
			var dead := _contestant("plain", 20)
			var group := [_contestant("plain", 20), _contestant("plain", 20), dead]
			var corridor := _episode(group, ["laser"], [], [], 9, {"encounters": {0: encounter_id}, "spares": [_contestant("plain", 20)] as Array[Contestant]})
			dead.hp = 0
			works = works and corridor.pending_encounter() == encounter_id and corridor.encounter_options().size() > option
			if corridor.encounter_options()[option]["enabled"]:
				corridor.resolve_encounter(option)
				works = works and corridor.pending_encounter().is_empty()
	_check(works, "every option of every corridor encounter can be taken")
	_finished = true


func _test_trees() -> void:
	var trees_sound := true
	for node_id: String in Network.NODES:
		trees_sound = trees_sound and Network.TREES.has(Network.tree_of(node_id))
	_check(trees_sound and Network.nodes_on("network").has("pilot") and Network.nodes_on("backlot").size() >= 15 and Network.nodes_on("talent").size() >= 10 and Network.nodes_on("resistance").has("decoy"), "every node is on one of the four trees")
	var profile := Profile.new()
	_check(profile.revealed("backlot") and profile.revealed("agency") and not profile.revealed("editbay") and not profile.can_buy("backlot"), "the Backlot and the Talent Agency can be seen from the start, and cost royalties to enter")
	profile.royalties = 2000
	for node_id: String in ["backlot", "editbay", "hr", "liveaudience", "telethon", "sets1", "agency", "widernet", "headhunters", "recast", "physicals", "physio", "physicals2", "severance", "retainers", "signing"]:
		_check(profile.buy(node_id), "buying %s" % node_id)
	_check(profile.unlocks().has("scalpel") and profile.formats().has("liveaudience") and profile.formats().has("telethon"), "Backlot nodes add cards and formats")
	var season := Season.new(71, profile)
	_check(season.pool_ids(Content.CARDS).has("scalpel") and season.pool_ids(Content.ROOMS).has("gallery") and not season.pool_ids(Content.ROOMS).has("chapel"), "and a season uses what they unlocked")
	var plain_season := Season.new(71, Profile.new())
	_check(season.cast[0].max_hp == plain_season.cast[0].max_hp + 4 and season.cast[0].hp == season.cast[0].max_hp and season.budget == 20, "the Talent Agency sends healthier contestants and a signing bonus")
	var call := season.casting_call()
	_check(call.size() == season.group_size + Content.CASTING_EXTRA + 1 and call[0].fame >= 1 and call[1].fame == (1 if call[1].perk == "veteran" else 0), "a wider net, and the first candidate already known")
	var first_names := call.map(func(contestant: Contestant) -> String: return contestant.display_name)
	_check(season.recast_available() and season.recast() and not season.recast_available() and not season.recast() and season.candidates.size() == first_names.size() and not first_names.has(season.candidates[1].display_name), "a casting call can be sent back once")
	season.begin_episode()
	_check(season.recast_available() == false and season.candidates.is_empty(), "(the episode has started)")
	for contestant in season.group:
		contestant.spectacle = 50.0
	season.end_episode()
	season.casting_call()
	_check(season.recast_available(), "and again at the next call")
	season.group[0].defiance = 3
	if season.group[0].perk == "loyal":
		season.group[0].perk = "plain"
		season.group[0].defiance = 3
	var budget := season.budget
	var retained := roundi(Content.BRIBE_PRICE * (1.0 - season.bribe_discount))
	_check(season.bribe_discount > 0.0 and season.bribe_price(season.group[0]) == retained and season.bribe(season.group[0]) and season.budget == budget - retained and season.group[0].defiance == 2, "a bribe is cheaper with retainers")
	profile.bought.append_array(["quietword", "handcuffs"])
	var smooth := Season.new(72, profile)
	smooth.begin_episode()
	var grumbler := smooth.group[0]
	grumbler.perk = "plain"
	grumbler.defiance = 5
	smooth.budget = 100
	_check(smooth.bribe_price(grumbler) == 0 and smooth.bribe(grumbler) and grumbler.defiance == 3 and smooth.budget == 100 and smooth.bribe_price(grumbler) == roundi((Content.BRIBE_PRICE + Content.BRIBE_STEP) * (1.0 - smooth.bribe_discount)), "A Quiet Word makes the first bribe at a casting call free, and Golden Handcuffs take 2 off")
	smooth.begin_episode()
	_check(smooth.bribe_price(grumbler) == 0, "and the next casting call has a free one again")
	budget = season.budget
	_check(season.write_out(season.group[1]) and season.budget == budget + 15, "and writing someone out pays severance")
	var live := Season.new(72, null, "liveaudience")
	var telethon := Season.new(73, null, "telethon")
	_check(live.target() == roundi(Content.EPISODE_TARGETS[0] * 1.25) and live.begin_episode().airtime == Content.AIRTIME_PER_ROOM + 1 and telethon.budget == 100 and telethon.target() == roundi(Content.EPISODE_TARGETS[0] * 1.15), "the two Backlot formats change airtime, targets and the opening budget")
	var weak := _contestant("plain", 3)
	var strong := _contestant("plain", 20)
	var mercy := _episode([weak, strong], [], [], [], 9, {"cut_in": {"desk": 1, "room": 1, "card": "blade"}, "cut_in_mercy": true})
	_check(mercy.cut_in_targets() == ([strong] as Array[Contestant]) and mercy.cut_in_risk().is_empty(), "with the decoy, a cut-in passes over anyone at 3 HP or less")
	mercy.next_room()
	_check(weak.hp == 3 and strong.hp < 20, "and lands on someone who can take it")
	_finished = true


func _test_save_slots() -> void:
	var folder := "user://test_saves_%d" % (randi() % 1000000)
	var legacy := "%s/old_profile.json" % folder
	_check(Profile.slot_path(folder, 2) == folder + "/slot_2.json" and Profile.slot_summary(folder, 1).is_empty() and Profile.slot_summary("", 1).is_empty(), "an empty slot has nothing to say")
	var profile := Profile.load_from(Profile.slot_path(folder, 2))
	profile.royalties = 77
	profile.seasons_played = 3
	profile.renewals = 1
	profile.bought.append("budget1")
	var season := Season.new(81, profile)
	while season.episode_index < Content.BACKSTAGE_EPISODES[0] and season.state == Season.State.PLAYING:
		season.begin_episode()
		for contestant in season.group:
			contestant.spectacle = 200.0
			contestant.hp = 4
		season.end_episode()
	_check(season.shop_pending and not season.backstage_event.is_empty(), "after an episode the shop is waiting, and something has come up backstage")
	profile.season_in_progress = JSON.parse_string(JSON.stringify(season.to_dict()))
	profile.save()
	var summary := Profile.slot_summary(folder, 2)
	_check(int(summary["seasons"]) == 3 and int(summary["renewals"]) == 1 and int(summary["royalties"]) == 77 and int(summary["nodes"]) == 2 and int(summary["nodes_total"]) == Network.NODES.size() and str(summary["in_progress"]) == "Season 4, episode %d" % (season.episode_index + 1) and int(summary["played_at"]) > 0, "saving to a slot makes its folder, and the slot says what is in it")
	var loaded := Profile.load_from(Profile.slot_path(folder, 2))
	var resumed := Season.from_dict(loaded.season_in_progress, loaded)
	_check(resumed.shop_pending and resumed.backstage_event == season.backstage_event and resumed.budget == season.budget, "a season saved in the shop comes back in the shop, with its backstage event")
	resumed.begin_episode()
	_check(not resumed.shop_pending, "and the shop is behind it once the next episode starts")
	_check(Profile.slot_summary(folder, 1).is_empty() and Profile.slot_summary(folder, 3).is_empty(), "the other slots are still empty")
	var old := Profile.load_from(legacy)
	old.royalties = 12
	old.save()
	_check(Profile.adopt_legacy(legacy, folder) and int(Profile.slot_summary(folder, 1)["royalties"]) == 12 and not FileAccess.file_exists(legacy) and FileAccess.file_exists(legacy + ".before-slots"), "a save from before there were slots becomes slot 1, and the old file is kept")
	old.royalties = 99
	old.save()
	_check(not Profile.adopt_legacy(legacy, folder) and int(Profile.slot_summary(folder, 1)["royalties"]) == 12, "and it never overwrites a slot that is in use")
	Profile.delete_slot(folder, 2)
	_check(Profile.slot_summary(folder, 2).is_empty() and not Profile.slot_summary(folder, 1).is_empty(), "deleting a slot empties that slot only")
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute("%s/%s" % [folder, file])
	DirAccess.remove_absolute(folder)
	_check(not DirAccess.dir_exists_absolute(folder), "(the test cleans up after itself)")
	_finished = true


func _test_ranks_and_desk() -> void:
	var profile := Profile.new()
	profile.royalties = 100000
	_check(Network.max_rank("budget1") == 3 and Network.max_rank("shelf2") == 1 and profile.rank("budget1") == 0 and profile.cost("budget1") == 25, "some nodes have ranks; an unowned node is at rank 0 and costs its base price")
	_check(profile.buy("budget1") and profile.rank("budget1") == 1 and not profile.maxed("budget1") and profile.cost("budget1") == Network.rank_cost("budget1", 1) and profile.cost("budget1") == 40, "the next rank costs 1.6 times as much, to the nearest 5")
	_check(profile.buy("budget1") and profile.buy("budget1") and profile.rank("budget1") == 3 and profile.maxed("budget1") and not profile.can_buy("budget1") and not profile.buy("budget1") and profile.royalties == 100000 - 25 - 40 - 65, "a node can be bought once for each rank, and no more")
	_check(is_equal_approx(profile.perk("budget"), 60.0) and Season.new(5, profile).budget == 60, "a perk counts once for each rank owned")
	profile.buy("shelf2")
	_check(profile.rank("shelf2") == 1 and profile.maxed("shelf2") and not profile.can_buy("shelf2"), "a node without ranks is bought once")
	var folder := "user://test_ranks_%d" % (randi() % 1000000)
	profile.path = Profile.slot_path(folder, 1)
	profile.save()
	var loaded := Profile.load_from(profile.path)
	_check(loaded.rank("budget1") == 3 and loaded.rank("shelf2") == 1 and loaded.rank("idle1") == 0, "ranks are saved with the profile")
	DirAccess.remove_absolute(profile.path)
	DirAccess.remove_absolute(folder)
	profile.path = ""
	var old := Profile.new()
	old.bought.append("royalty1")
	_check(old.rank("royalty1") == 1 and is_equal_approx(old.perk("royalty_bonus"), 0.25), "a save from before ranks has every owned node at rank 1")
	var ladder := true
	for node_id: String in Network.NODES:
		for owned in range(Network.max_rank(node_id) - 1):
			ladder = ladder and Network.rank_cost(node_id, owned + 1) > Network.rank_cost(node_id, owned)
	_check(ladder, "every rank costs more than the one before it")
	# The Desk tree.
	var desk := Profile.new()
	desk.royalties = 100000
	for node_id: String in ["yourdesk", "coldopen", "freshcues", "bigfinish", "moneyshot", "moneyshot", "reaction", "adrates", "discount", "secondlook", "tailors", "sharper", "thirdlaser", "lean", "standing", "softlaunch", "scheduling", "stay"]:
		_check(desk.buy(node_id), "buying %s" % node_id)
	_check(desk.starting_deck().count("pit") == 0 and desk.starting_deck().count("mimic") == 1 and desk.starting_deck().count("laser") == 3 and not desk.starting_deck().has("papercuts") and desk.starting_deck().size() == Content.STARTING_DECK.size(), "deck nodes change the deck every season starts with")
	var season := Season.new(77, desk)
	_check(season.deck == desk.starting_deck() and season.sponsors.size() == 1 and season.pool_ids(Content.SPONSORS).has(season.sponsors[0]), "a season starts with that deck and, with a standing deal, a sponsor")
	_check(season.target() == roundi(Content.EPISODE_TARGETS[0] * float(Content.GROUP_TARGET_SCALE[Content.STARTING_GROUP]) * 0.8), "a soft launch lowers the first target")
	_check(season.card_price("blade") == 18 and season.sponsor_price("splat") == 36 and season.cut_price() == 10 and season.stitch_price() == 20, "a trade discount and in-house tailors lower the shop's prices")
	season.budget = 100
	_check(season.reroll_price() == 0 and season.reroll() and season.budget == 100 and season.reroll_price() == Content.REROLL_PRICE, "the first new offers of a visit are free with a second look")
	var episode := season.begin_episode()
	_check(episode.airtime == Content.AIRTIME_PER_ROOM + 1 and episode.airtime_notes.has("+1 cold open"), "a longer cold open adds airtime in the first room")
	var held := episode.hand.size()
	episode.next_room()
	_check(episode.hand.size() == mini(Content.MAX_HAND, held + Content.DRAW_PER_ROOM + 1) and episode.airtime == Content.AIRTIME_PER_ROOM, "fresh cue cards draw 1 more, and the middle rooms have the usual airtime")
	_check(is_equal_approx(episode.gasp_rate(), Content.GASP_PER_KILL_CHANCE * 1.1), "reaction shots make gasps pay more")
	while not episode.is_last_room():
		episode.next_room()
	_check(episode.is_last_room() and episode.airtime_notes.has("+1 big finish"), "the big finish adds airtime on the Finale Stage")
	for contestant in episode.contestants:
		contestant.hp = contestant.max_hp
		contestant.escaped = false
		contestant.spectacle = 0.0
		contestant.gasp = 0.0
	var brink := episode.contestants[0]
	var bruised := episode.contestants[1]
	brink.hp = 1
	brink.spectacle = 10.0
	bruised.spectacle = 10.0
	_check(episode.payout(brink) == roundi(Content.payout(1, brink.max_hp, 10.0, 0.0, episode.sponsors, 1.0, false) * 1.2) and episode.payout(bruised) == Content.payout(bruised.hp, bruised.max_hp, 10.0, 0.0, episode.sponsors) and is_equal_approx(float(episode.results()["rows"][0]["brink"]), 1.2), "two ranks of the money shot make exactly 1 HP pay 20% more, and nothing else")
	# A stay of execution: a near miss is forgiven, once.
	var near := Season.new(78, desk)
	near.warnings = 0
	# The other desks have a bad night, so only the target is in question.
	near.rival_drag = 1.0
	near.begin_episode()
	var short := roundi(near.target() * 0.95)
	near.episode.head_start = short
	for contestant in near.group:
		contestant.spectacle = 0.0
	var verdict := near.end_episode()
	_check(int(verdict["total"]) == short and verdict["passed"] and verdict["stay"] and near.state == Season.State.PLAYING and near.stays_left == 0, "missing a target by less than 10% is forgiven once a season")
	var resumed := Season.from_dict(JSON.parse_string(JSON.stringify(near.to_dict())), desk)
	_check(resumed.stays_left == 0, "and the stay that was used stays used after a save")
	near.begin_episode()
	near.episode.head_start = roundi(near.target() * 0.95)
	for contestant in near.group:
		contestant.spectacle = 0.0
	_check(not near.end_episode()["passed"] and near.state == Season.State.CANCELLED, "a second near miss is a cancellation")
	var far := Season.new(79, desk)
	far.warnings = 0
	far.begin_episode()
	far.episode.head_start = roundi(far.target() * 0.5)
	for contestant in far.group:
		contestant.spectacle = 0.0
	_check(not far.end_episode()["passed"] and far.stays_left == 1, "and a miss by more than that isn't forgiven at all")
	var plain := Season.new(80)
	plain.begin_episode()
	var dragged := Season.new(80, desk)
	dragged.begin_episode()
	_check(is_equal_approx(dragged.rival_drag, 0.05) and is_equal_approx(dragged.budget_rate, 0.1), "a friend in scheduling slows the other desks, and ad rates raise the budget")
	_finished = true


func _test_kill_switch() -> void:
	var has := func(events: Array[Dictionary], kind: String) -> bool: return events.any(func(event: Dictionary) -> bool: return str(event["kind"]) == kind)
	var unplugged := _episode([_contestant("plain", 5)], ["wrecking"], [], [])
	_play(unplugged, "wrecking", 0)
	_check(unplugged.plug_victim() == null and unplugged.pull_plug([]).is_empty() and unplugged.plugs_pulled == 0, "without the kill switch there is no plug to pull")
	var doomed := _contestant("plain", 5)
	var witness := _contestant("plain", 20)
	var beloved := _contestant("beloved", 20)
	var episode := _episode([doomed, witness, beloved], ["wrecking", "laser", "wrecking", "wrecking"], [], [], 9, {"plugs": 1})
	episode.hand.assign(["wrecking", "laser", "wrecking", "wrecking"])
	_play(episode, "laser", 0)
	var spectacle := doomed.spectacle
	var events := _play(episode, "wrecking", 0)
	_check(not doomed.is_alive() and episode.plug_victim() == doomed and witness.defiance == 1 and episode.deaths_here == 1 and has.call(events, "death"), "a lethal hit lands in the rules and waits on the plug")
	var full := int(episode.results()["total"])
	var cut := episode.pull_plug(events)
	_check(doomed.is_alive() and doomed.hp == 3 and is_equal_approx(doomed.spectacle, spectacle) and witness.defiance == 0 and episode.deaths_here == 0 and doomed.shock_scale == 1.0, "pulling the plug: the hit never lands, earns nothing, and nobody saw anyone die")
	_check(has.call(cut, "plug") and not has.call(cut, "death") and not has.call(cut, "unrest") and not has.call(cut, "hit"), "the lethal hit, the death and the grief become one plug event")
	_check(episode.trust == Content.PLUG_TRUST and episode.plugs_left == 0 and episode.plugs_pulled == 1 and episode.plug_victim() == null, "the contestants trust you for it, and it is spent")
	var dead_air := int(episode.results()["total"])
	episode.plugs_pulled = 0
	var bright := int(episode.results()["total"])
	episode.plugs_pulled = 1
	_check(is_equal_approx(episode.dead_air_factor(), 1.0 - Content.PLUG_DEAD_AIR) and dead_air == roundi(bright * (1.0 - Content.PLUG_DEAD_AIR)) and full != dead_air, "dead air costs the episode a share of its viewers")
	var again := _play(episode, "wrecking", 0)
	_check(not doomed.is_alive() and episode.plug_victim() == null and has.call(again, "death"), "once an episode: the next lethal hit airs")
	var grief := beloved.defiance
	_check(grief == 1 and witness.defiance == 1, "and the group sees that one")
	var aired := _contestant("plain", 5)
	var calm := _episode([aired, _contestant("plain", 20)], ["wrecking"], [], [], 9, {"plugs": 1})
	_play(calm, "wrecking", 0)
	calm.let_it_air()
	_check(not aired.is_alive() and calm.plug_victim() == null and calm.plugs_left == 1 and calm.deaths_here == 1, "letting it air keeps the switch for later")
	var later := _contestant("plain", 5)
	var moved := _episode([later, _contestant("plain", 20)], ["wrecking"], [], ["green", "blades"], 9, {"plugs": 1})
	_play(moved, "wrecking", 0)
	moved.next_room()
	_check(moved.plug_victim() == null and not later.is_alive(), "the moment passes as soon as the show moves on")
	var bleeder := _contestant("plain", 1)
	var bled := _episode([bleeder, _contestant("plain", 20)], [], [], ["green", "blades"], 9, {"plugs": 1})
	bleeder.bleed = 2
	bled.next_room()
	_check(not bleeder.is_alive() and bled.plug_victim() == null, "bleeding out on the way into a room is not a hit the plug can stop")
	var first := _contestant("plain", 2)
	var second := _contestant("plain", 2)
	var crowd := _episode([first, second], ["ceiling"], [], [], 9, {"plugs": 1})
	var both := _play(crowd, "ceiling", -1)
	var victim := crowd.plug_victim()
	var spared := crowd.pull_plug(both)
	_check(victim == first and first.is_alive() and not second.is_alive() and has.call(spared, "death") and has.call(spared, "plug"), "a hit on everyone: the plug saves the first to die, not the rest")
	var target := _contestant("fragile", 3)
	var raided := _episode([target], [], [], ["green", "blades"], 9, {"plugs": 1, "cut_in": {"desk": 4, "room": 1, "card": "blade"}})
	raided.next_room(true)
	var landed := raided.resolve_cut_in()
	_check(raided.plug_victim() == target and raided.pull_plug(landed).any(func(event: Dictionary) -> bool: return str(event["kind"]) == "cutin") and target.hp == 3, "another desk's cut-in can be unplugged too")
	var profile := Profile.new()
	profile.bought.append_array(["contact", "calm", "mole", "killswitch"])
	var season := Season.new(41, profile)
	season.begin_episode()
	_check(Network.tree_of("killswitch") == "resistance" and season.plugs == 1 and season.episode.plugs_left == 1, "the kill switch is on the resistance tree and arms every episode")
	season.episode.plugs_pulled = 1
	season.end_episode()
	var saved := Season.from_dict(season.to_dict(), profile)
	_check(season.plugs_pulled == 1 and saved.plugs_pulled == 1, "the season counts the plugs pulled, and keeps the count when saved")
	season.state = Season.State.CANCELLED
	profile.add_season(season)
	var seen := PackedStringArray()
	for step in range(8):
		var beat := Story.next_beat(profile)
		if beat.is_empty():
			break
		seen.append(str(beat["id"]))
		Story.settle(beat, profile)
	_check(profile.plugs_pulled == 1 and seen.has("plug") and Story.colleague_line("wendell", profile).contains("desk"), "the System notices the power cut, and Wendell knows where the switch is")
	_finished = true


func _test_room_props() -> void:
	var used := {}
	var known := true
	for node_id: String in Network.NODES:
		var node: Dictionary = Network.NODES[node_id]
		if node.has("prop"):
			known = known and Network.PROPS.has(node["prop"]) and Network.describe(node_id).ends_with(str(Network.PROPS[node["prop"]]))
			used[node["prop"]] = true
	_check(known and used.size() == Network.PROPS.size(), "every prop belongs to a node, and the node's description says what it puts in the room")
	var profile := Profile.new()
	_check(profile.props().is_empty(), "a new showrunner's corner is moving boxes")
	profile.bought.append_array(["yourdesk", "idle1", "shelf2"])
	profile.ranks["idle1"] = 3
	var props := profile.props()
	_check(props.size() == 2 and props.has("sets") and int(props["late"]) == 3, "the room gets what the owned nodes put there, a ranked node once per rank")
	_finished = true


func _test_channel_13() -> void:
	var profile := Profile.new()
	_check(not Story.channel_open(profile) and Story.next_transmission(profile).is_empty(), "a new showrunner's set has no Channel 13")
	profile.bought.append("contact")
	profile.seasons_played = 2
	var beats := PackedStringArray()
	for step in range(6):
		var beat := Story.next_beat(profile)
		if beat.is_empty():
			break
		beats.append(str(beat["id"]))
		Story.settle(beat, profile)
	_check(beats.has("channel") and Story.channel_open(profile), "once Wendell is in touch, the green room says where to look")
	var first := Story.next_transmission(profile)
	Story.watch(first, profile)
	Story.watch(first, profile)
	_check(str(first["id"]) == "ratecard" and profile.watched == ["ratecard"] and profile.trust == Story.TRANSMISSION_TRUST and profile.trust_total == Story.TRANSMISSION_TRUST, "the first transmission is there at once, and watching it earns a little trust, once")
	_check(Story.next_transmission(profile).is_empty(), "the rest wait until they trust you more")
	profile.trust_total = 6
	var second := Story.next_transmission(profile)
	Story.watch(second, profile)
	profile.seasons_played = 4
	_check(str(second["id"]) == "hundred" and str(Story.next_transmission(profile)["id"]) == "form" and Story.channel_progress(profile) == Vector2i(2, Story.CHANNEL.size()), "they come in order, one leading to the next")
	var sound := true
	var ids := {}
	for item in Story.CHANNEL:
		var when: Dictionary = item["when"]
		sound = sound and not ids.has(item["id"]) and not str(item["text"]).is_empty()
		sound = sound and (not when.has("owns") or Network.NODES.has(when["owns"])) and (not when.has("watched") or ids.has(when["watched"]))
		ids[item["id"]] = true
	_check(sound, "every transmission has its own id and words, and waits only on real nodes and earlier transmissions")
	var season := Season.new(17, profile)
	season.begin_episode()
	var leaving := season.group[0]
	var runner := season.group[1]
	season.write_out(leaving)
	runner.escaped = true
	season.end_episode()
	var saved := Season.from_dict(season.to_dict(), profile)
	_check(season.spared == [leaving.display_name, runner.display_name] and saved.spared == season.spared, "the season remembers who it sent home alive, and keeps them when saved")
	season.state = Season.State.CANCELLED
	profile.spared.assign(["someone earlier"])
	profile.add_season(season)
	_check(profile.spared == [runner.display_name, leaving.display_name, "someone earlier"], "and they go on the ledger, newest first")
	var folder := "user://test_channel_%d" % (randi() % 1000000)
	profile.path = Profile.slot_path(folder, 1)
	profile.save()
	var loaded := Profile.load_from(profile.path)
	_check(loaded.watched == profile.watched and loaded.spared == profile.spared, "what you've watched and who you've spared are saved")
	DirAccess.remove_absolute(profile.path)
	DirAccess.remove_absolute(folder)
	_finished = true


func _test_wardrobe_and_types() -> void:
	var Wardrobe := CastGenerator.Wardrobe
	var anyone: Array[String] = ["anyone"]
	var first := Wardrobe.roll("Brenda Pocket", anyone, 7)
	_check(first == Wardrobe.roll("Brenda Pocket", anyone, 7) and first != Wardrobe.roll("Brenda Pocket", anyone, 8), "a look comes from the name and the season, and is the same every time it is asked for")
	for key: String in ["type", "egg", "suit", "skin", "hair", "cut", "beard", "hat", "glasses", "top", "bottom", "jacket", "extra", "shoes"]:
		_check(first.has(key), "a look says what the %s is" % key)
	# A hundred walk-ins should not look alike.
	var seen := {}
	var eggs := 0
	for index in range(2000):
		var look := Wardrobe.roll("Person %d" % index, anyone, 3)
		if index < 100:
			seen[str(look)] = true
		eggs += 0 if str(look["egg"]).is_empty() else 1
	_check(seen.size() >= 99, "a hundred people turn up in a hundred different outfits (%d)" % seen.size())
	_check(eggs > 15 and eggs < 90, "and now and then one of them is something else entirely (%d in 2,000)" % eggs)
	# A type leans: the loading dock wears hard hats, walk-ins mostly don't.
	var dock: Array[String] = ["trades"]
	var hard_hats := {"anyone": 0, "trades": 0}
	for index in range(400):
		hard_hats["anyone"] += 1 if Wardrobe.roll("Person %d" % index, anyone, 3)["hat"] == "hardhat" else 0
		hard_hats["trades"] += 1 if Wardrobe.roll("Person %d" % index, dock, 3)["hat"] == "hardhat" else 0
	_check(hard_hats["trades"] > hard_hats["anyone"] * 4, "a type dresses its own way (%d hard hats against %d)" % [hard_hats["trades"], hard_hats["anyone"]])
	# And runs to its perks: gym regulars are Tough or Hardy more than most.
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var plain := CastGenerator.roll_cast(100, rng, [], anyone, 5)
	rng.seed = 5
	var gym: Array[String] = ["gym"]
	var regulars := CastGenerator.roll_cast(100, rng, [], gym, 5)
	var count := func(cast: Array[Contestant]) -> int:
		return cast.filter(func(contestant: Contestant) -> bool: return contestant.perk == "tough" or contestant.perk == "hardy").size()
	_check(count.call(regulars) > count.call(plain) and regulars.all(func(contestant: Contestant) -> bool: return contestant.look["type"] == "gym"), "a type runs to its perks (%d Tough or Hardy against %d)" % [count.call(regulars), count.call(plain)])
	var names := func(cast: Array[Contestant]) -> Array:
		return cast.map(func(contestant: Contestant) -> String: return contestant.display_name)
	_check(names.call(plain) == names.call(regulars), "and dressing the cast takes nothing from the season's dice")
	# A new showrunner casts walk-ins only; an open call adds a type.
	var profile := Profile.new()
	var season := Season.new(4, profile)
	_check(season.cast.all(func(contestant: Contestant) -> bool: return contestant.look["type"] == "anyone"), "a new showrunner's cast is all walk-ins")
	profile.bought.append_array(["agency", "call_students"])
	var open_call := Season.new(4, profile)
	_check(open_call.cast.any(func(contestant: Contestant) -> bool: return contestant.look["type"] == "students") and not open_call.cast.any(func(contestant: Contestant) -> bool: return contestant.look["type"] == "office"), "Freshers' Week puts students in the cast and nobody else new")
	var saved := Contestant.from_dict(JSON.parse_string(JSON.stringify(open_call.cast[0].to_dict())))
	_check(str(saved.look["hat"]) == str(open_call.cast[0].look["hat"]) and int(saved.look["suit"]) == int(open_call.cast[0].look["suit"]), "a look survives the save file")
	_finished = true


func _test_coming_back() -> void:
	var profile := Profile.new()
	var season := Season.new(6, profile)
	season.begin_episode()
	var leaver := season.group[0]
	var runner := season.group[1]
	var victim := season.group[2]
	runner.escaped = true
	victim.hp = 0
	for contestant in season.group:
		contestant.spectacle = 50.0
	season.end_episode()
	_check(season.write_out(leaver), "someone can be written out")
	_check(season.got_out.size() == 2 and str(season.got_out[0]["name"]) == runner.display_name and int(season.got_out[1]["seasons"]) == 1, "whoever escapes or is written out has got out of the season")
	profile.add_season(season)
	_check(profile.alumni.size() == 2 and not profile.alumni.any(func(saved: Dictionary) -> bool: return str(saved["name"]) == victim.display_name), "and the profile remembers them, and not the dead")
	var without := Season.new(7, profile)
	_check(without.alumni_pool.is_empty() and not without.casting_call().any(func(candidate: Contestant) -> bool: return candidate.seasons > 0), "nobody comes back until the agency asks")
	profile.bought.append_array(["agency", "widernet", "headhunters", "alumni"])
	var reunion := Season.new(7, profile)
	var call := reunion.casting_call()
	var back := call.filter(func(candidate: Contestant) -> bool: return candidate.seasons > 0)
	_check(back.size() == 1 and back[0].display_name == leaver.display_name and back[0].fame == 1 and back[0].hp == back[0].max_hp and call.size() == reunion.group_size + reunion.casting_extra, "with Where Are They Now, one of them answers the first casting call, rested and already known")
	_check(str(back[0].look["hat"]) == str(leaver.look["hat"]), "looking as they did")
	reunion.begin_episode(back)
	back[0].hp = 0
	for contestant in reunion.group:
		contestant.spectacle = 50.0
	reunion.end_episode()
	var next_call := reunion.casting_call()
	_check(next_call.filter(func(candidate: Contestant) -> bool: return candidate.seasons > 0).size() == 1, "and another answers the next")
	profile.add_season(reunion)
	_check(not profile.alumni.any(func(saved: Dictionary) -> bool: return str(saved["name"]) == leaver.display_name), "someone who comes back and dies doesn't come back again")
	# The finalists of a renewed season get out too.
	var finale := Season.new(9)
	finale.episode_index = finale.episode_count() - 1
	finale.begin_episode()
	for contestant in finale.group:
		contestant.spectacle = 5000.0
	for rival in finale.rivals:
		rival["total"] = 0
	var results := finale.end_episode()
	_check(finale.state == Season.State.RENEWED and finale.got_out.size() == Content.GROUP_SIZE, "everyone still standing when a season is renewed has got out of it (%s)" % results["passed"])
	var today := Season.daily_season("2026-10-01")
	today.got_out.append(leaver.to_dict())
	var before := profile.alumni.size()
	profile.add_season(today)
	_check(profile.alumni.size() == before, "nobody comes back from today's broadcast")
	_finished = true


func _test_props() -> void:
	var season := Season.new(12)
	season.budget = 500
	_check(Content.GEAR.has(str(season.shop_offers()["gear"])), "the shop offers a prop")
	var fresh := Season.new(12, Profile.new())
	_check(str(fresh.shop_offers()["gear"]).is_empty(), "but not before the agency has a prop cupboard")
	season.begin_episode()
	var carrier := season.group[0]
	var other := season.group[1]
	carrier.perk = "fragile"
	other.perk = "tough"
	_check(not season.gear_refusal("helmet", other).is_empty() and season.gear_refusal("helmet", carrier).is_empty(), "a prop is no use to someone who already is what it makes them")
	_check(season.buy_gear("helmet", carrier) and carrier.gear == "helmet" and season.budget == 500 - int(Content.GEAR["helmet"]["price"]), "a prop is bought for a survivor")
	_check(carrier.has_trait("tough") and carrier.has_trait("fragile") and not other.has_trait("fragile"), "and makes them count as having its perk as well as their own")
	_check(not season.buy_gear("mic", carrier), "one prop each")
	var episode := _episode([carrier, other], ["laser"], [], [])
	var hp := carrier.hp
	episode.play(0, 0)
	_check(carrier.hp == hp - 2, "Fragile in a crash helmet comes out even (lost %d)" % (hp - carrier.hp))
	var padded := season.group[2]
	var top := padded.max_hp
	padded.hp = 3
	_check(season.buy_gear("padding", padded) and padded.max_hp == top + 5 and padded.hp == 8, "a padded vest adds health on the spot")
	var stubborn := season.group[3]
	stubborn.perk = "plain"
	season.buy_gear("shield", stubborn)
	_check(stubborn.refuses_death(), "a prop shield lets them refuse one death an episode")
	var saved := Contestant.from_dict(JSON.parse_string(JSON.stringify(padded.to_dict())))
	_check(saved.gear == "padding" and saved.max_hp == top + 5, "a prop survives the save file")
	# Leaving the show, the prop goes back in the cupboard.
	season.write_out(padded)
	_check(str(season.got_out[0]["gear"]).is_empty() and int(season.got_out[0]["max_hp"]) == top, "and stays behind when its carrier leaves")
	_finished = true


func _test_barks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	var someone := Contestant.new()
	someone.look = {"type": "anyone", "egg": ""}
	for situation: String in Story.BARKS:
		_check(not Story.bark(situation, someone, rng).is_empty(), "a contestant has something to say about \"%s\"" % situation)
	_check(Story.bark("nothing", someone, rng).is_empty(), "and nothing to say about what isn't a situation")
	var temp := Contestant.new()
	temp.look = {"type": "office", "egg": ""}
	var ghost := Contestant.new()
	ghost.look = {"type": "anyone", "egg": "ghost"}
	var pleader := Contestant.new()
	pleader.perk = "pleader"
	var heard := {"type": false, "egg": false, "perk": false}
	for attempt in range(60):
		heard["type"] = heard["type"] or Story.TYPE_BARKS["office"].has(Story.bark("idle", temp, rng))
		heard["egg"] = heard["egg"] or Story.bark("idle", ghost, rng) == Story.EGG_BARKS["ghost"]
		heard["perk"] = heard["perk"] or Story.PERK_BARKS["pleader"]["brink"].has(Story.bark("brink", pleader, rng))
	_check(heard["type"] and heard["egg"] and heard["perk"], "a type, a rare arrival and a perk each have lines of their own")
	for type_id: String in Story.TYPE_BARKS:
		_check(Content.TYPES.has(type_id), "the lines for \"%s\" belong to a type that exists" % type_id)
	for egg: String in CastGenerator.Wardrobe.EGGS:
		_check(Story.EGG_BARKS.has(egg), "the rare arrival \"%s\" has a line" % egg)
	for perk_id: String in Story.PERK_BARKS:
		_check(Content.PERKS.has(perk_id), "the lines for \"%s\" belong to a perk that exists" % perk_id)
	_finished = true


func _test_sounds() -> void:
	var Library := SoundBoard.SoundLibrary
	var Settings := SoundBoard.GameSettings
	Settings.path = ""
	Settings.sound_picks = {}
	for cue: String in Library.CUES:
		var data: Dictionary = Library.CUES[cue]
		var ours := str(data["pick"])
		_check(Library.exists(ours) and Library.options(cue).has(ours), "the sound picked for \"%s\" is there to be played (%s)" % [cue, ours])
		_check(int(data["group"]) >= 0 and int(data["group"]) < Library.GROUPS.size() and not str(data["name"]).is_empty(), "\"%s\" has a name and a place on the sound desk" % cue)
		for bank: String in data["banks"]:
			_check(not Library.names(bank).is_empty(), "\"%s\" can be picked from a bank with something in it (%s)" % [cue, bank])
	_check(Library.files("cards/card-slide").size() == 8 and Library.files("interface/click_001").size() == 1, "a family is all its takes, and a plain sound is one file")
	_check(Library.files("none").is_empty() and Library.files("synth/hit").is_empty() and Library.files("cards/no-such-thing").is_empty() and not Library.exists("cards/no-such-thing"), "silence, a synthesised sound and a name that isn't there have no files")
	_check(Library.label("none") == "Silence" and Library.label("cards/card-slide").contains("8 takes"), "a sound has a name a person can read")
	var ours := str(Library.CUES["hit"]["pick"])
	_check(SoundBoard.pick("hit") == ours, "a cue plays the game's pick")
	Settings.sound_picks["hit"] = "synth/hit"
	_check(SoundBoard.pick("hit") == "synth/hit", "unless the player has picked another")
	Settings.sound_picks["hit"] = "impacts/gone"
	_check(SoundBoard.pick("hit") == ours, "and a pick that no longer exists falls back to the game's")
	Settings.sound_picks = {}
	# The board can find a stream for every cue's pick.
	var board := SoundBoard.new()
	board.call("_build")
	for cue: String in Library.CUES:
		var chosen := SoundBoard.pick(cue)
		_check(chosen == "none" or board.call("_stream_for", chosen) is AudioStream, "the board can play \"%s\"" % cue)
	board.free()
	_finished = true


func _test_overexposure_and_worth() -> void:
	var victim := _contestant("", 30)
	var other := _contestant("", 30)
	var episode := _episode([victim, other], ["laser", "laser", "laser", "laser", "laser", "laser"], [], [])
	# Overexposure was retired in the subtraction pass: every hit counts in full.
	episode.play(0, 0)
	episode.play(0, 0)
	_check(is_equal_approx(victim.spectacle, 4.0) and is_equal_approx(episode.exposure(victim), 1.0) and is_equal_approx(episode.exposure(other), 1.0), "a second hit on the same contestant counts in full")
	# What a hit is worth: the change in what they would pay.
	var near := _contestant("", 20)
	near.hp = 3
	var pricing := _episode([near], ["laser", "blade"], [], [])
	near.spectacle = 10.0
	var before := pricing.payout(near)
	var worth := pricing.hit_worth("laser", near)
	_check(worth.x == worth.y and worth.x == Content.payout(1, 20, 12.0, 0.0, [], 1.0, false) - before, "an exact hit is worth one number: what landing safely on 1 HP adds (%d)" % worth.x)
	# A close enough call makes a legend.
	var daredevil := _contestant("plain", 20)
	daredevil.hp = 6
	var stunt := _episode([daredevil], ["mystery"], [], [], 3)
	var weight_before := stunt.spectacle_weight(daredevil)
	var events := stunt.call("_gasp", daredevil, Content.LEGEND_RISK) as Array[Dictionary]
	_check(daredevil.legend == 1 and events.any(func(event: Dictionary) -> bool: return str(event["kind"]) == "legend") and is_equal_approx(stunt.spectacle_weight(daredevil), weight_before * (1.0 + Content.LEGEND_BONUS)), "surviving a 30% chance of dying makes them a legend: their hits count more")
	stunt.call("_gasp", daredevil, Content.LEGEND_RISK - 0.01)
	_check(daredevil.legend == 1 and Contestant.from_dict(daredevil.to_dict()).legend == 1, "a smaller scare doesn't, and a legend is saved with them")
	_check(Content.close_call_multiplier(1, 20, [], false) == 10.0 * Content.SAFE_JACKPOT_SHARE and Content.close_call_multiplier(1, 20, ["thread"], false) == 20.0 * Content.SAFE_JACKPOT_SHARE and Content.close_call_multiplier(2, 20, [], false) == Content.close_call_multiplier(2, 20, []), "the safe jackpot is a share of the full one, and only 1 HP changes")
	near.hp = 4
	var wide := pricing.hit_worth("blade", near)
	_check(wide.x < wide.y and wide.x < 0 and wide.y > 0, "a hit that might kill is worth a range, and its low end can be a loss (%d to %d)" % [wide.x, wide.y])
	near.hp = 3
	pricing.play(pricing.hand.find("laser"), 0)
	_check(pricing.payout(near) - before == worth.x, "and the price was right")
	# A hand named in advance.
	var dealt := Episode.new([_contestant("", 20)] as Array[Contestant], Content.STARTING_DECK, [], RandomNumberGenerator.new(), [], {"first_hand": Content.ORIENTATION_HAND})
	var holds := true
	for card_id in Content.ORIENTATION_HAND:
		holds = holds and dealt.hand.has(card_id)
	_check(holds and dealt.hand.size() == Content.OPENING_HAND and dealt.hand.size() + dealt.draw_pile.size() == Content.STARTING_DECK.size(), "an episode can be dealt a hand named in advance")
	var season := Season.new(3)
	_check(season.budget_from(40000) == roundi(Content.BUDGET_RATE * sqrt(40.0)) and season.budget_from(100000) == 40 and season.budget_from(400000) == 80, "viewers are budget for the shop, and every extra thousand is worth a little less")
	# The close-up was retired in the subtraction pass.
	var trio: Array = [_contestant("", 20), _contestant("", 20), _contestant("", 20)]
	_check(_episode(trio, ["laser"], [], [], 9, {"closeup": true}).closeup == null, "the cameras pick nobody for a close-up any more")
	# A dodge that can be counted on.
	var lucky := _contestant("lucky", 20)
	var rigged := _episode([lucky], ["laser", "laser"], [], [], 9, {"rigged_dodge": true})
	var missed := rigged.play(0, 0)
	_check(str(missed[0]["kind"]) == "dodge" and lucky.hp == 20, "a rigged dodge makes the first hit on a Lucky contestant miss")
	# A group of three, and chairs.
	var newcomer := Profile.new()
	var small := Season.new(5, newcomer)
	_check(small.group_size == Content.STARTING_GROUP and small.open_slots() == 3 and small.target() == roundi(Content.EPISODE_TARGETS[0] * float(Content.GROUP_TARGET_SCALE[3])) and small.begin_episode().contestants.size() == 3, "a new showrunner runs a group of three, against a smaller target")
	newcomer.bought.append_array(["agency", "chair4", "chair5"])
	var full := Season.new(5, newcomer)
	_check(full.group_size == Content.GROUP_SIZE and full.target() == Content.EPISODE_TARGETS[0] and Season.new(5).group_size == Content.GROUP_SIZE, "the Talent Agency's chairs make it five, as does a season with no profile")
	# A hit and a smash.
	_check(Content.ratings_tier(59999, 40000).is_empty() and str(Content.ratings_tier(60000, 40000)["id"]) == "hit" and str(Content.ratings_tier(80000, 40000)["id"]) == "smash" and str(Content.next_ratings_tier(60000, 40000)["id"]) == "smash" and Content.next_ratings_tier(80000, 40000).is_empty(), "beating the target by half is a hit, and doubling it a smash")
	var smash := Season.new(6, Profile.new())
	smash.rival_drag = 1.0
	smash.begin_episode()
	smash.episode.head_start = smash.target() * 2
	var night := smash.end_episode()
	_check(str(night["tier"]["id"]) == "smash" and smash.tier == "smash" and smash.reroll_price() == 0 and (smash.shop_offers()["cards"] as Array).size() == smash.shop_cards + 1, "a smash is a free reroll and one more card in the shop")
	smash.reroll()
	_check(smash.reroll_price() == Content.REROLL_PRICE and Season.from_dict(JSON.parse_string(JSON.stringify(smash.to_dict())), Profile.new()).tier == "smash", "the reroll after it is paid for, and the tier is saved with the season")
	smash.begin_episode()
	_check(smash.tier.is_empty() and smash.tier_data().is_empty(), "and it lasts for one shop")
	# The first day.
	var day := Season.first_day_season(Profile.new())
	var waiting := day.candidates.duplicate()
	var first := day.begin_episode(waiting)
	var hand_ok := true
	for card_id in Content.ORIENTATION_HAND:
		hand_ok = hand_ok and first.hand.has(card_id)
	_check(first.contestants[2].defiance == 1 and first.contestants[0].defiance == 0 and str(Content.defiance_tier(first.contestants[2].defiance)["name"]) == "SULLEN", "one of them arrives with a small grudge, for the producer to point at")
	_check(day.first_day and first.contestants.size() == 3 and first.contestants[1].display_name == "Gus Pennywhistle" and first.contestants[1].perk == "lucky" and not first.contestants[0].look.is_empty() and hand_ok, "a first day has its three contestants waiting, one of them Lucky, and its hand")
	_check(first.rooms == Content.FIRST_DAY_ROOMS and first.order.is_empty() and first.encounters == Content.FIRST_DAY_ENCOUNTERS and first.cut_in.is_empty() and first.favourite == null and first.closeup == null, "its first episode is laid out in advance, with nothing to distract")
	first.play(first.hand.find("pit"), 1)
	_check(first.contestants[1].hp == first.contestants[1].max_hp and first.next_room().size() > 0, "the Lucky one dodges on cue")
	# The season finale has a rule of its own.
	var run := Season.new(31, Profile.new())
	_check(Content.FINALES.has(run.finale) and Season.new(31, Profile.new()).finale == run.finale and Content.FINALES.size() == 8 and Season.from_dict(JSON.parse_string(JSON.stringify(run.to_dict())), Profile.new()).finale == run.finale, "a season knows its finale from the start, and keeps it through a save")
	var names_ok := true
	for id: String in Content.FINALES.keys() + Content.THEMES.keys():
		var data: Dictionary = Content.FINALES.get(id, Content.THEMES.get(id, {}))
		names_ok = names_ok and data.has("name") and not str(data["text"]).is_empty() and data.size() > (3 if Content.THEMES.has(id) else 2)
	_check(names_ok and Content.themes_of(1).size() >= 3 and Content.themes_of(2).size() >= 3 and Content.themes_of(0).is_empty(), "every finale and theme has a name, some words and a rule")
	run.episode_index = run.episode_count() - 1
	run.sponsors = ["splat"]
	run.finale = "walkout"
	var last := run.begin_episode()
	_check(last.order == "walkout" and last.is_finale_rule() and last.sponsors.is_empty() and last.demand.is_empty() and run.sponsors.size() == 1 and run.routes().size() == 1, "the finale is played by its rule: The Walkout leaves the sponsors out, and there is one way through")
	# What the finales and themes do, one rule at a time.
	var pair: Array[Contestant] = [_contestant("", 20), _contestant("", 20)]
	var walk := _episode(pair, ["laser", "blade", "bandage"], [], ["green", "boiler", "green", "finale"], 9, {"order": "longwalk"})
	_check(walk.entry_damage(0) == 0 and walk.entry_damage(1) == 3 and walk.entry_damage(2) == 2, "The Long Walk hurts on the way into every room after the first, on top of the room's own rule")
	walk.next_room()
	_check(pair[0].hp == 17 and pair[1].hp == 17, "and it lands")
	var cheap := _episode(pair, ["laser"], [], [], 9, {"order": "accountant", "theme": "skeleton"})
	cheap.airtime = 0
	cheap.next_room()
	_check(cheap.airtime == Content.AIRTIME_PER_ROOM - 2 and cheap.airtime_notes.size() == 2, "The Accountant and a skeleton crew each take an airtime, and the desk says why")
	var season_rolls := {}
	for seed_value in range(1, 60):
		season_rolls[Season.new(seed_value).finale] = true
	_check(not season_rolls.has("focusgroup") and not Content.themes_of(2).has("jaded") and not Content.themes_of(1).has("strike"), "The Reboot, The Focus Group, a jaded crowd and the camera strike are retired")
	var insured := _episode([_contestant("", 3), _contestant("", 20)], ["wrecking"], [], [], 9, {"order": "insurers"})
	insured.contestants[0].hp = 0
	insured.deaths_here = 1
	_check(is_equal_approx(insured.order_factor(), 0.75), "The Insurers take a quarter of the viewers for a death")
	var dark := _episode(pair, [], [], [], 9, {"order": "blackout"})
	var lit: bool = not pair[0].hidden
	dark.next_room()
	var down: bool = pair[0].hidden and pair[1].hidden
	dark.next_room()
	dark.next_room()
	_check(lit and down and not pair[0].hidden, "The Blackout covers every camera in the second and third rooms, and they come back for the last")
	var razor := _episode([_contestant("", 30)], ["laser", "bandage"], [], [], 9, {"theme": "razor"})
	_check(razor.damage_range("laser", razor.contestants[0]) == Vector2i(2, 4), "Razor's Edge lets single-target hits roll 2 higher")
	var nonet := _episode(pair, ["bandage"], [], [], 9, {"theme": "nonet"})
	_check(not nonet.playable(0) and nonet.blocked_reason(0) == "BANNED TONIGHT", "No Safety Net forbids heals")
	var grudge := _episode([_contestant("", 20)], [], [], [], 9, {"theme": "grudge"})
	_check(grudge.contestants[0].defiance == 1, "Grudge Night sends everyone in angry")
	var quick := _episode(pair, ["laser", "laser", "laser", "laser", "laser", "laser", "laser", "laser", "laser", "laser"], [], [], 9, {"theme": "lightning"})
	var held := quick.hand.size()
	quick.next_room()
	_check(quick.hand.size() == held + Content.DRAW_PER_ROOM - 1, "The Lightning Round draws one fewer card a room")
	var cut := _episode([_contestant("", 20), _contestant("", 20)], ["laser"], [], [], 9, {"themes": ["wounds", "fright"]})
	_check(cut.contestants[0].bleed == 1 and cut.is_terrified(cut.contestants[1]) and cut.damage_range("laser", cut.contestants[0]) == Vector2i(2, 2), "Open Wounds starts everyone bleeding, and Stage Fright terrifies them all night")
	cut.next_room()
	_check(cut.contestants[0].hp == 19 and cut.is_terrified(cut.contestants[0]), "and both are still at it in the next room")
	# The desk's procurement column.
	var buyer := Profile.new()
	var unhelped := Season.new(9, buyer)
	_check(not unhelped.cut_allowed() and not unhelped.cut_card("pit"), "a new showrunner can't have a card cut")
	buyer.bought.append_array(["yourdesk", "bluepencil", "bulk", "loyalty"])
	buyer.ranks["bluepencil"] = 2
	var helped := Season.new(9, buyer)
	var cards_before := helped.deck.size()
	_check(helped.free_cuts == 2 and helped.cut_allowed() and helped.cut_price() == 0 and helped.cut_card("pit") and helped.budget == 0 and helped.deck.size() == cards_before - 1 and helped.free_cuts == 1, "The Blue Pencil cuts a card for free, once a season for each rank, with no Cutting Room")
	helped.cut_card("pit")
	_check(helped.free_cuts == 0 and not helped.cut_allowed() and Season.from_dict(JSON.parse_string(JSON.stringify(helped.to_dict())), buyer).free_cuts == 0, "and when they are gone they are gone, through a save too")
	helped.budget = 100
	var full_price := int(Content.CARDS["blade"]["price"])
	_check(helped.card_price("blade") == roundi(full_price * 0.5) and helped.buy_card("blade") and helped.card_price("blade") == full_price and helped.sponsor_price("splat") == roundi(int(Content.SPONSORS["splat"]["price"]) * 0.75), "A Bulk Order halves the first card in a shop, and a Loyalty Card takes a quarter off sponsors")
	# Routes: tonight's episode, from three.
	var choice := Season.new(44, Profile.new())
	var nights := choice.routes()
	_check(nights.size() == 3 and (nights[0]["themes"] as Array).is_empty() and int(nights[0]["head_start"]) == 0 and (nights[1]["themes"] as Array).size() == 1 and int(Content.THEMES[nights[1]["themes"][0]]["danger"]) == 1 and (nights[2]["themes"] as Array).size() == 2 and int(Content.THEMES[nights[2]["themes"][0]]["danger"]) == 1 and int(Content.THEMES[nights[2]["themes"][1]]["danger"]) == 2 and int(nights[2]["head_start"]) == roundi(choice.target() * Content.ROUTE_HEAD_START[2] / 1000.0) * 1000 and choice.routes() == nights, "before an episode there are three to pick from: a regular one, a risky one with a theme and a dangerous one with two, the same each time it is asked")
	_check(choice.choose_route(2) and not choice.choose_route(3), "one of them can be picked")
	var risky := choice.begin_episode()
	_check(risky.themes == nights[2]["themes"] and risky.twists().size() == 2 and risky.rooms == nights[2]["rooms"] and risky.head_start == int(nights[2]["head_start"]) and int(risky.results()["head_start"]) == risky.head_start and choice.route == 0, "the dangerous one is played with both its themes and its rooms, and opens with viewers already watching")
	var plain_night := Season.new(44, Profile.new()).begin_episode()
	_check(plain_night.themes.is_empty() and plain_night.head_start == 0 and plain_night.rooms == nights[0]["rooms"], "left alone, tonight is a regular episode")
	_finished = true


func _test_rarity() -> void:
	# Every card has a rarity, and the dearest are the rarest.
	var sound := true
	var counts: Array[int] = [0, 0, 0, 0]
	for card_id: String in Content.CARDS:
		sound = sound and Content.CARDS[card_id].has("rarity")
		counts[Content.rarity(card_id)] += 1
	_check(sound and Content.RARITIES.size() == 4 and counts[0] >= 15 and counts[1] >= 20 and counts[2] >= 6 and counts[3] == 5, "every card is common, uncommon, rare or a showstopper (%s)" % str(counts))
	_check(Content.rarity("pit") == 0 and Content.rarity("laser") == 1 and Content.rarity("finisher") == 2 and Content.rarity("revive") == 3, "and a stitched card keeps its host's")
	# The shop offers by rarity.
	var shopper := Season.new(3)
	var seen: Array[int] = [0, 0, 0, 0]
	for visit in range(400):
		for card_id: String in shopper.shop_offers()["cards"]:
			seen[Content.rarity(card_id)] += 1
	_check(seen[0] > seen[1] and seen[1] > seen[2] and seen[2] > seen[3] and seen[3] > 0, "the shop offers commoner cards more often, and a showstopper now and then (%s)" % str(seen))
	var new_shop := Season.new(3, Profile.new())
	var kinds := {}
	for visit in range(200):
		for card_id: String in new_shop.shop_offers()["cards"]:
			kinds[Content.rarity(card_id)] = true
	_check(not kinds.has(2) and not kinds.has(3), "a new showrunner's shop has nothing rare in it yet")
	# The Writers' Room.
	var writer := Profile.new()
	writer.royalties = 5000
	for node_id: String in ["writers", "draft1", "draft2", "stopper1", "stopper2", "stopper3", "pitch1", "pitch1", "pitch2", "pitch3"]:
		_check(writer.buy(node_id), "buying %s" % node_id)
	var staffed := Season.new(4, writer)
	_check(Network.tree_of("stopper3") == "writers" and staffed.pool_ids(Content.CARDS).has("revive") and not staffed.pool_ids(Content.CARDS).has("cameratwo") and is_equal_approx(staffed.rarity_odds, 1.0) and staffed.shop_floor == 1 and staffed.smash_showstopper, "the Writers' Room unlocks rarer cards and shifts the shop's odds")
	var firsts_ok := true
	for visit in range(60):
		firsts_ok = firsts_ok and Content.rarity(str(staffed.shop_offers()["cards"][0])) >= 1
	staffed.tier = "smash"
	var headliner: Array = staffed.shop_offers()["cards"]
	_check(firsts_ok and headliner.size() == staffed.shop_cards + 1 and Content.rarity(str(headliner[headliner.size() - 1])) == 3, "a first-look deal keeps the first offer uncommon or better, and the headliner makes a smash's extra card a showstopper")
	new_shop.tier = "smash"
	var modest: Array = new_shop.shop_offers()["cards"]
	_check(modest.size() == new_shop.shop_cards + 1 and Content.rarity(str(modest[modest.size() - 1])) == 1, "with nothing rare unlocked, a smash's extra card is the best there is")
	# What the new cards do.
	var one := _contestant("", 20)
	var two := _contestant("", 20)
	var exact := _episode([one, two], ["surgeon", "shave", "intermission"], [], [], 9)
	_check(exact.damage_range("surgeon", one) == Vector2i(4, 4), "Keyhole Surgery is exactly 4")
	one.hp = 3
	_check(exact.damage_range("shave", one) == Vector2i(2, 2) and exact.kill_chance("shave", one) == 0.0, "A Close Shave never takes the last point")
	_play(exact, "shave", 0)
	_check(one.hp == 1 and one.is_alive(), "and it lands them on 1")
	exact.airtime = 0
	_play(exact, "intermission", -1)
	_check(exact.airtime == 1, "A Word from Our Sponsors adds an airtime")
	var tall := _contestant("", 30)
	var double := _episode([tall], ["stuntdouble"], [], [])
	_check(double.damage_range("stuntdouble", tall) == Vector2i(29, 29) and double.kill_chance("stuntdouble", tall) == 0.0, "The Stunt Double takes anyone to exactly 1 HP")
	_play(double, "stuntdouble", 0)
	_check(tall.hp == 1 and is_equal_approx(tall.spectacle, 29.0), "and every point of it is spectacle")
	var netted := _contestant("", 4)
	var net := _episode([netted], ["safetynet", "wrecking", "wrecking"], [], [])
	var risky := net.kill_chance("wrecking", netted)
	_play(net, "safetynet", -1)
	_check(risky > 0.9 and net.safety_net and net.kill_chance("wrecking", netted) == 0.0, "Nothing Can Go Wrong takes the kill chance out of the room")
	_play(net, "wrecking", 0)
	_check(netted.hp == 1 and netted.is_alive() and netted.gasp == 0.0, "a hit that would kill leaves them at 1 HP, with nothing to gasp at")
	net.next_room()
	_check(not net.safety_net and net.kill_chance("wrecking", netted) > 0.9, "and the net is gone in the next room")
	var lived := 0
	var died := 0
	var brink := 0
	for seed_value in range(1, 121):
		var crowd: Array = [_contestant("", 20), _contestant("", 12), _contestant("", 1)]
		var button := _episode(crowd, ["bigredbutton"], [], [], seed_value)
		if seed_value == 1:
			_check(is_equal_approx(button.kill_chance("bigredbutton", crowd[0]), 0.2) and button.damage_range("bigredbutton", crowd[0]) == Vector2i(19, 20), "The Big Red Button is a one in five chance of dying, for everyone")
		_play(button, "bigredbutton", -1)
		for contestant: Contestant in crowd:
			if contestant.is_alive():
				lived += 1
				brink += 1 if contestant.hp == 1 and contestant.gasp > 0.0 else 0
			else:
				died += 1
	_check(lived == brink and died > 40 and died < 105, "whoever lives is at exactly 1 HP with a gasp, and about one in five doesn't (%d of %d died)" % [died, lived + died])
	var loud := _contestant("", 20)
	var quiet := _contestant("", 20)
	var hall := _episode([loud, quiet], ["ovation", "laser"], [], [])
	loud.spectacle = 10.0
	quiet.hp = 0
	var before := hall.payout(loud)
	_play(hall, "ovation", -1)
	_check(hall.payout(loud) == before * 2 and is_equal_approx(loud.hype, 1.0) and quiet.hype == 0.0 and is_equal_approx(float(hall.results()["rows"][0]["hype"]), 1.0), "a Standing Ovation doubles what everyone still standing pays")
	var mortal := _contestant("", 20)
	mortal.hp = 3
	var witness := _contestant("", 20)
	var stunt := _episode([mortal, witness], ["revive", "wrecking", "revive"], [], [])
	_check(not stunt.playable(stunt.hand.find("revive")) and stunt.blocked_reason(stunt.hand.find("revive")) == "NOBODY TO BRING BACK", "It Was All a Stunt needs someone to bring back")
	_play(stunt, "wrecking", 0)
	var spectacle := mortal.spectacle
	_check(not mortal.is_alive() and stunt.last_dead() == mortal and stunt.playable(stunt.hand.find("revive")), "once someone has died it can be played")
	var back := _play(stunt, "revive", -1)
	_check(mortal.is_alive() and mortal.hp == 5 and is_equal_approx(mortal.spectacle, spectacle) and back.any(func(event: Dictionary) -> bool: return str(event["kind"]) == "revived") and stunt.last_dead() == null and stunt.deaths_here == 1, "and they get up, with everything that was done to them still counting")
	_check(Content.close_call_multiplier(mortal.hp, mortal.max_hp, []) > 1.0 and stunt.payout(mortal) > 0, "alive again, they pay by how close to death they are")
	_finished = true


func _test_first_season() -> void:
	# A new showrunner's season has more to it.
	var fresh := Season.new(8, Profile.new())
	var middle := fresh.pool_ids(Content.ROOMS).filter(func(room_id: String) -> bool: return room_id != Content.FIRST_ROOM and room_id != Content.LAST_ROOM)
	var kinds := {}
	for card_id in fresh.pool_ids(Content.CARDS):
		kinds[str(DeskPanel.mark(Content.CARDS[card_id])["kind"])] = true
	_check(middle.size() >= 7 and kinds.has("Water") and kinds.has("Shock") and kinds.has("Bleeding") and kinds.has("Defiance") and kinds.has("A wide roll"), "a first season has seven rooms to go through and a card of every kind (%d rooms, %s)" % [middle.size(), str(kinds.keys())])
	var routes := fresh.routes()
	_check(routes[0]["rooms"] != routes[1]["rooms"] or routes[1]["rooms"] != routes[2]["rooms"], "so tonight's three episodes can go different ways")
	# The new rooms.
	var weak := _contestant("", 10)
	var strong := _contestant("", 30)
	var gantry := _episode([weak, strong], ["laser"], [], ["gantry"])
	_check(is_equal_approx(gantry.spectacle_weight(strong), 2.0) and is_equal_approx(gantry.spectacle_weight(weak), 1.0), "the Lighting Gantry spotlights the healthiest")
	var kitchen := _episode([weak], ["buzzer"], [], ["kitchen"])
	_check(weak.wet and weak.chill == 1 and kitchen.damage_range("buzzer", weak) == Vector2i(6, 8), "the Studio Kitchen sends everyone in wet and chilled")
	# And the cards the first trees unlock now.
	var test := _contestant("", 30)
	var cards := _episode([test], ["slots", "wheel", "dunktank", "prod", "rosebush", "icepack"], [], [])
	cards.hand.assign(["slots", "wheel", "dunktank", "prod", "rosebush", "icepack"])
	_check(cards.damage_range("wheel", test) == Vector2i(1, 10) and cards.damage_range("prod", test) == Vector2i(2, 2) and cards.damage_range("slots", test) == Vector2i(0, 14), "the new cards roll what they say")
	_play(cards, "rosebush", 0)
	_play(cards, "dunktank", 0)
	_check(test.bleed == 2 and test.wet, "the Rose Bush makes them bleed, the Dunk Tank makes them wet")
	test.hp = 20
	_play(cards, "icepack", 0)
	_check(test.hp == 23 and test.chill == 2, "an Ice Pack heals and sets up the next hit")
	_finished = true


func _test_cancelled_lines() -> void:
	var fresh := Profile.new()
	var lines_ok := true
	for who: String in ["wendell", "dana", "", "anyone"]:
		for pick in range(20):
			lines_ok = lines_ok and not Story.cancelled_line(who, fresh, pick).is_empty()
	_check(lines_ok and Story.cancelled_line("wendell", fresh, 3) == Story.cancelled_line("wendell", fresh, 3), "every cancelled showrunner has a line, the same one for the same pick")
	var underground := Profile.new()
	underground.bought.append(Network.RESISTANCE_ROOT)
	_check((Story.CANCELLED_LINES["wendell_resistance"] as Array).has(Story.cancelled_line("wendell", underground, 2)), "and Wendell hints at more once the resistance has found you")
	_finished = true


func _test_decks_and_pitch() -> void:
	# Every deck is a playable pile of real cards, and the house deck is the old one.
	var decks_ok := true
	for deck_id: String in Content.DECKS:
		var cards: Array = Content.DECKS[deck_id]["cards"]
		decks_ok = decks_ok and cards.size() >= Content.MIN_DECK and cards.all(func(card_id: String) -> bool: return Content.CARDS.has(card_id))
	_check(decks_ok and Content.DECKS["house"]["cards"] == Content.STARTING_DECK, "every starting deck is real cards, at least a minimum deck's worth")
	# Bought on Your Desk, chosen at the start.
	var owner := Profile.new()
	owner.royalties = 5000
	_check(owner.decks() == ["house"], "a new showrunner has only the house deck")
	for node_id: String in ["yourdesk", "kit_wired", "kit_slowburn", "kit_surgeons", "kit_rollers", "kit_crowd", "sharper"]:
		_check(owner.buy(node_id), "buying %s" % node_id)
	_check(owner.decks().size() == Content.DECKS.size(), "Your Desk sells the other decks")
	_check(owner.starting_deck("house").has("mimic") and not owner.starting_deck("wired").has("mimic") and owner.starting_deck("wired") == Array(Content.DECKS["wired"]["cards"], TYPE_STRING, "", null), "the deck nodes change only the house deck")
	var plain := Season.new(5, owner)
	var surgeons := Season.new(5, owner, "standard", "surgeons")
	var rollers := Season.new(5, owner, "standard", "rollers")
	var crowd := Season.new(5, owner, "standard", "crowd")
	_check(surgeons.deck_kit == "surgeons" and surgeons.deck.count("laser") == 3 and surgeons.deck_rule().has("full_jackpot"), "the Surgeon's Kit: lasers, and 1 HP pays in full without a scare")
	var careful := _contestant("plain", 20)
	var operating := _episode([careful], ["laser"], [], [], 9, {"deck_rule": Content.DECKS["surgeons"]["rule"]})
	careful.hp = 1
	careful.spectacle = 10.0
	_check(operating.nailbiter(careful) and operating.payout(careful) == Content.payout(1, 20, 10.0, 0.0, [], 1.0, true), "a safe landing pays the full jackpot with the Surgeon's Kit")
	_check(is_equal_approx(rollers.gasp_pay, plain.gasp_pay + 0.5), "High Rollers: gasps pay more")
	_check(crowd.opening_hand == plain.opening_hand + 1, "Crowd Work: a bigger opening hand")
	var saved := Season.from_dict(surgeons.to_dict(), owner)
	_check(saved.deck_kit == "surgeons" and is_equal_approx(saved.brink_pay, surgeons.brink_pay) and saved.deck == surgeons.deck, "the deck and its rule survive a save")
	# The rules the episode keeps.
	var soaked := _contestant("", 20)
	var wired := _episode([soaked], ["buzzer"], [], [], 9, {"deck_rule": Content.DECKS["wired"]["rule"]})
	_check(soaked.wet and wired.damage_range("buzzer", soaked) == Vector2i(4, 6), "Wet & Wired: everyone walks into the first room wet")
	var dry := _contestant("", 20)
	_episode([dry], ["buzzer"], [], [])
	_check(not dry.wet, "and nobody else's season does")
	var bleeder := _contestant("", 20)
	var burn := _episode([bleeder], ["laser"], [], [], 9, {"deck_rule": Content.DECKS["slowburn"]["rule"]})
	bleeder.hp = 2
	bleeder.bleed = 3
	burn.next_room()
	_check(bleeder.hp == 1 and bleeder.is_alive(), "the Slow Burn: a bleed stops at 1 HP")
	var victim := _contestant("", 20)
	var bled := _episode([victim], ["laser"], [], [])
	victim.hp = 2
	victim.bleed = 3
	bled.next_room()
	_check(not victim.is_alive(), "and anywhere else bleeding kills")
	# The shop leans toward the season's departments.
	var wet_shop := Season.new(7, null, "standard", "wired")
	var bleed_shop := Season.new(7, null, "standard", "slowburn")
	_check(wet_shop.department_offers()[0] == "wired" and bleed_shop.department_offers()[0] == "blood" and wet_shop.department_offers().size() == Content.DEPARTMENT_OFFERS, "a themed deck's own department is always on offer")
	wet_shop.departments.assign(["wired", "surgery"])
	bleed_shop.departments.assign(["blood", "surgery"])
	var wet_count := [0, 0]
	for visit in range(300):
		for card_id: String in wet_shop.shop_offers()["cards"]:
			wet_count[0] += 1 if Content.department_of(Content.kind_of(Content.CARDS[card_id])) == "wired" else 0
		for card_id: String in bleed_shop.shop_offers()["cards"]:
			wet_count[1] += 1 if Content.department_of(Content.kind_of(Content.CARDS[card_id])) == "wired" else 0
	_check(wet_count[0] > wet_count[1] * 1.8, "a season with Water & Power is offered more water and shock (%d against %d)" % wet_count)
	# The writers' pitch.
	var writer := Profile.new()
	writer.royalties = 5000
	for node_id: String in ["writers", "pitching"]:
		_check(writer.buy(node_id), "buying %s" % node_id)
	var pitched := Season.new(11, writer)
	_check(pitched.pitch_size == Content.PITCH_SIZE and Season.new(11, Profile.new()).pitch_size == Content.PITCH_SIZE and pitched.pitch_punched and not Season.new(11, Profile.new()).pitch_punched, "every season has the writers' pitch; the Writers' Room's pitch meeting punches one of its cards up")
	pitched.begin_episode()
	pitched.episode.room = pitched.episode.room_count() - 1
	for contestant in pitched.group:
		contestant.spectacle = 5000.0
	pitched.end_episode()
	var on_table := pitched.pitch.duplicate()
	var distinct := {}
	for card_id in on_table:
		distinct[card_id] = true
	_check(on_table.size() == Content.PITCH_SIZE and distinct.size() == on_table.size() and on_table.any(func(card_id: String) -> bool: return Content.card(card_id).has("punched")), "after an episode the writers pitch three different cards, one punched up")
	_check(Season.from_dict(pitched.to_dict(), writer).pitch == on_table, "and the pitch survives a save")
	var deck_size := pitched.deck.size()
	_check(pitched.take_pitch(1) and pitched.deck.size() == deck_size + 1 and pitched.deck[pitched.deck.size() - 1] == on_table[1] and pitched.pitch.is_empty() and not pitched.take_pitch(0), "one is taken for free, and the rest go")
	pitched.pitch.assign(on_table)
	var budget := pitched.budget
	_check(pitched.pass_pitch() and pitched.budget == budget + Content.PITCH_PASS and pitched.deck.size() == deck_size + 1, "or the whole pitch is passed for its fee")
	pitched.pitch.assign(on_table)
	var blade_at := pitched.deck.find("blade")
	_check(pitched.punch_up(blade_at) and Content.card(pitched.deck[blade_at]).has("punched") and int(Content.card(pitched.deck[blade_at])["min"]) == 3 + Content.PUNCH_DAMAGE and str(Content.card(pitched.deck[blade_at])["text"]).begins_with("4-8 damage") and pitched.pitch.is_empty(), "or a card in the deck is punched up: a Swinging Blade deals 4-8")
	_check(Content.punch_preview(pitched.deck[blade_at]).is_empty() and not Content.stitch_refusal(Content.card(pitched.deck[blade_at])).is_empty(), "a card is improved once: punched up, it can't be punched up or stitched again")
	_check(Season.from_dict(JSON.parse_string(JSON.stringify(pitched.to_dict())), writer).deck == pitched.deck and not Content.card(pitched.deck[blade_at]).is_empty(), "a punched-up card survives a save")
	_check(int(Content.punch_preview("bandage")["heal_min"]) == 3 + Content.PUNCH_HEAL and int(Content.punch_preview("coin")["coin"]) == 10 + Content.PUNCH_COIN and int(Content.punch_preview("laugh")["cost"]) == 0 and Content.punch_preview("guilt").is_empty(), "a heal heals more, a coin hits harder, a set-up costs less; a free set-up can't be punched up")
	pitched.pitch.assign(on_table)
	var size_now := pitched.deck.size()
	_check(pitched.pitch_cut("pit") and pitched.deck.size() == size_now - 1 and pitched.pitch.is_empty(), "or a card is cut from the deck, for free")
	pitched.pitch.assign(on_table)
	pitched.begin_episode()
	_check(pitched.pitch.is_empty(), "a pitch left unanswered is gone by the next episode")
	for node_id: String in ["whiteboard", "staffwriter"]:
		_check(writer.buy(node_id), "buying %s" % node_id)
	var bigger := Season.new(12, writer)
	var floors_ok := true
	for episode_index in range(5):
		bigger.episode_index = episode_index
		var rolled: Array[String] = bigger.call("_roll_pitch")
		floors_ok = floors_ok and rolled.size() == Content.PITCH_SIZE + 1 and Content.rarity(rolled[0]) >= 1
	_check(floors_ok, "a bigger whiteboard pitches four, and a staff writer's first is uncommon or better")
	# Spike and hold.
	var buyer := Profile.new()
	buyer.royalties = 5000
	for node_id: String in ["yourdesk", "bluepencil", "bulk", "loyalty", "spike", "onhold"]:
		_check(buyer.buy(node_id), "buying %s" % node_id)
	var tools := Season.new(13, buyer)
	tools.budget = 500
	_check(tools.spikes == 1 and tools.hold_slots == 1, "the spike and the hold are on Your Desk")
	var first: String = tools.shop_offers()["cards"][0]
	_check(tools.spike(first) and not tools.shop_pool().has(first) and tools.spikes_left() == 0 and not tools.spike(str(tools.shop_pool()[0])), "a spiked card leaves the pool, once a visit")
	var never := true
	for visit in range(100):
		never = never and not (tools.shop_offers()["cards"] as Array).has(first)
	_check(never and not tools.fresh_offer().is_empty(), "and is never offered again")
	var keeper := str(tools.shop_pool()[0])
	_check(tools.hold(keeper) and not tools.hold(str(tools.shop_pool()[1])) and (tools.shop_offers()["held"] as Array) == [keeper], "a held card is offered again in the next shop, one hold at a time")
	_check(tools.buy_card(keeper) and tools.held.is_empty(), "until it is bought")
	_check(tools.hold(keeper) and tools.release(keeper) and tools.held.is_empty(), "or let go")
	var kept := Season.from_dict(tools.to_dict(), buyer)
	_check(kept.spiked == tools.spiked, "spikes survive a save")
	# The thin families got more cards, each unlocked by a node.
	var unlocked := {}
	for node_id: String in Network.NODES:
		for id: String in Network.NODES[node_id].get("unlocks", []):
			unlocked[id] = true
	var new_cards: Array[String] = ["wavepool", "jumper", "tesla", "icebath", "shredder", "goodbye", "stampede", "grouphug", "earthquake"]
	_check(new_cards.all(func(card_id: String) -> bool: return Content.CARDS.has(card_id) and unlocked.has(card_id)), "every new card is unlocked somewhere")
	var wet_one := _contestant("", 20)
	var wet_two := _contestant("", 20)
	var family := _episode([wet_one, wet_two], ["wavepool", "tesla", "icebath", "jumper"], [], [])
	family.hand.assign(["wavepool", "tesla", "icebath", "jumper"])
	_play(family, "wavepool", -1)
	_check(wet_one.wet and wet_two.wet and wet_one.hp <= 18, "the Wave Pool soaks everyone")
	_check(family.damage_range("tesla", wet_one) == Vector2i(6, 10), "a Tesla Coil doubles on the wet")
	_play(family, "icebath", 1)
	_check(wet_two.chill == 3, "an Ice Bath chills")
	_play(family, "jumper", 0)
	_check(is_equal_approx(wet_one.spotlight, 1.5), "Jumper Cables put them in the spotlight")
	var shaken := _contestant("", 3)
	var steady := _contestant("", 3)
	var quake := _episode([shaken, steady], ["earthquake", "grouphug"], [], [])
	quake.hand.assign(["earthquake", "grouphug"])
	_play(quake, "earthquake", -1)
	_check(shaken.hp == 1 and steady.hp == 1, "a Studio Earthquake never takes the last point")
	shaken.defiance = 3
	_play(quake, "grouphug", -1)
	_check(shaken.defiance == 1 and shaken.hp >= 2, "a Group Hug heals and calms everyone")
	_finished = true


## An episode with plenty of airtime. `rooms` fills from the front; missing
## rooms are the plain first room.
func _test_buzz() -> void:
	# A set-up from the hand, paid off: soaked, then shocked.
	var soaked := _contestant("", 40)
	var wired := _episode([soaked], ["bucket", "buzzer"], [], [])
	_check(is_equal_approx(wired.buzz, 1.0), "the buzz starts at x1")
	_play(wired, "bucket", 0)
	_check(soaked.primed.has("wet") and is_equal_approx(wired.buzz, 1.0), "a set-up from the hand is primed, and adds nothing yet")
	var shocked := _play(wired, "buzzer", 0)
	_check(is_equal_approx(wired.buzz, 1.0 + float(Content.BUZZ["payoff"])) and not soaked.primed.has("wet") and shocked.any(func(event: Dictionary) -> bool: return str(event["kind"]) == "buzz"), "and the hit it was set up for pays it off: buzz +%d%%" % roundi(float(Content.BUZZ["payoff"]) * 100.0))
	# A room's soaking is not your set-up.
	var splashed := _contestant("", 40)
	var splash := _episode([splashed], ["buzzer"], [], ["splash"])
	_play(splash, "buzzer", 0)
	_check(is_equal_approx(splash.buzz, 1.0), "a set-up a room put on them doesn't count")
	# Chilled, then hit.
	var cold := _contestant("", 40)
	var locker := _episode([cold], ["frost", "laser"], [], [])
	_play(locker, "frost", 0)
	_check(is_equal_approx(locker.buzz, 1.0), "a card that hurts and sets up isn't its own payoff")
	_play(locker, "laser", 0)
	_check(is_equal_approx(locker.buzz, 1.0 + float(Content.BUZZ["payoff"])), "the next hit on someone you chilled is")
	# Nothing for a hit that kills.
	var doomed := _contestant("", 40)
	var morgue := _episode([doomed], ["bucket", "buzzer"], [], [])
	_play(morgue, "bucket", 0)
	doomed.hp = 2
	_play(morgue, "buzzer", 0)
	_check(not doomed.is_alive() and is_equal_approx(morgue.buzz, 1.0), "the crowd cheers a set-up paid off, not a body")
	# A scare, then the jackpot, once.
	var brave := _contestant("", 20)
	brave.hp = 3
	var nerves := _episode([brave], ["laser"], [], [])
	nerves.call("_gasp", brave, 0.3)
	_check(is_equal_approx(nerves.buzz, 1.0 + float(Content.BUZZ["scare"])), "surviving a scare adds to the buzz")
	nerves.call("_gasp", brave, 0.01)
	_check(is_equal_approx(nerves.buzz, 1.0 + float(Content.BUZZ["scare"])), "a roll that barely could have killed isn't a scare")
	_play(nerves, "laser", 0)
	_check(brave.hp == 1 and is_equal_approx(nerves.buzz, 1.0 + float(Content.BUZZ["scare"]) + float(Content.BUZZ["jackpot"])), "a scared contestant left at 1 HP adds the jackpot's share")
	nerves.call("_gasp", brave, 0.3)
	_check(is_equal_approx(nerves.buzz, 1.0 + 2.0 * float(Content.BUZZ["scare"]) + float(Content.BUZZ["jackpot"])) and int(nerves.buzz_moments["jackpot"]) == 1, "but only once a contestant an episode")
	var calm := _contestant("", 20)
	calm.hp = 3
	var safe := _episode([calm], ["laser"], [], [])
	_play(safe, "laser", 0)
	_check(calm.hp == 1 and is_equal_approx(safe.buzz, 1.0), "walking someone to 1 HP without a scare adds nothing")
	# It multiplies the whole night.
	var plain := nerves.results()
	var rows := 0
	for row: Dictionary in plain["rows"]:
		rows += int(row["viewers"])
	_check(int(plain["total"]) == roundi(rows * nerves.buzz) and is_equal_approx(float(plain["buzz"]), nerves.buzz), "the buzz multiplies the episode's viewers")
	# Some of it carries, and sponsors that grow add to where it starts.
	var season := Season.new(4)
	season.sponsors = []
	season.begin_episode()
	_check(is_equal_approx(season.episode.buzz, 1.0), "a season's first episode starts at x1")
	season.episode.buzz = 1.6
	season.end_episode()
	_check(is_equal_approx(season.buzz, 1.0 + Content.BUZZ_CARRY * 0.6) and is_equal_approx(Season.from_dict(season.to_dict(), null).buzz, season.buzz), "a share of the buzz carries to the next episode, and is saved")
	season.moments = 3
	season.legends_made = 2
	season.sponsors = ["tally", "frames"]
	var grown := season.sponsor_buzz()
	_check(is_equal_approx(grown, 3 * float(Content.SPONSORS["tally"]["buzz_each"]) + 2 * float(Content.SPONSORS["frames"]["buzz_each"])), "sponsors that grow count the season's 1 HP finishes and legends")
	if season.state == Season.State.PLAYING:
		var carried := season.buzz
		season.begin_episode()
		_check(is_equal_approx(season.episode.buzz, carried + grown) and is_equal_approx(season.episode.buzz_start, carried + grown), "and the next episode starts there")
	_finished = true


func _test_departments() -> void:
	# Banners: every card of a department's kinds gets its rule.
	var wet := Content.with_banners(Content.card("bucket"), ["wired"])
	_check(int(wet["chill"]) == 1 and str(wet["banner"]) == "wired" and Content.kind_of(wet) == "water" and wet["text"] == Content.card("bucket")["text"], "Water & Power: a water card also chills, is marked with the banner, and is still a water card")
	_check(Content.with_banners(Content.card("bucket"), ["blood"]) == Content.card("bucket") and Content.with_banners(Content.card("blade"), ["wired", "blood"]) == Content.card("blade"), "a banner only flies over its own kinds, and plain hits have none")
	_check(int(Content.with_banners(Content.card("razor"), ["blood"])["bleed"]) == int(Content.card("razor")["bleed"]) + 1, "the Blood Bank adds to bleeding")
	var wide := Content.with_banners(Content.card("coin"), ["casino"])
	_check(bool(wide["fear"]) and Content.kind_of(wide) == "wide", "the Casino's rolls terrify, and stay wide rolls")
	# In play.
	var patient := _contestant("", 30)
	var surgery := _episode([patient], ["laser", "blade"], [], [], 9, {"departments": ["surgery"]})
	_play(surgery, "laser", 0)
	_check(patient.chill == 2 and patient.primed.has("chill"), "Surgery: an exact card preps them for the next hit")
	var warm := _episode([_contestant("", 30)], ["guilt", "laugh"], [], [], 9, {"departments": ["stagecraft"]})
	_play(warm, "laugh", -1)
	_check(is_equal_approx(warm.buzz, 1.0 + float(Content.DEPARTMENTS["stagecraft"]["banner"]["warmup"])) and int(warm.buzz_moments["warmup"]) == 1, "Stagecraft: a set-up warms the crowd up")
	var crowd: Array = [_contestant("", 30), _contestant("", 30)]
	var bigtop := _episode(crowd, ["papercuts"], [], [], 9, {"departments": ["bigtop"]})
	_check(bigtop.damage_range("papercuts", crowd[0]) == Vector2i(2, 3), "the Big Top: hit-everyone cards deal +1, in the preview too")
	var soaked := _contestant("", 30)
	var wired := _episode([soaked], ["bucket", "blade"], [], [], 9, {"departments": ["wired"]})
	_play(wired, "bucket", 0)
	_check(soaked.chill == 1 and soaked.primed.has("chill") and wired.card(wired.hand.find("blade")) == Content.card("blade"), "a banner's set-up is primed like any other")
	_play(wired, "blade", 0)
	_check(is_equal_approx(wired.buzz, 1.0 + float(Content.BUZZ["payoff"])), "and the next hit pays it off for the buzz")
	# The season's pick.
	var season := Season.new(12, null, "standard", "rollers")
	var offers := season.department_offers()
	_check(offers.size() == Content.DEPARTMENT_OFFERS and offers[0] == "casino" and season.departments == offers.slice(0, 2) and offers == Season.new(12, null, "standard", "rollers").department_offers(), "three departments on offer, the deck's own first, the same every time; the first two run unless you pick")
	_check(not season.choose_departments([offers[0]]) and not season.choose_departments([offers[1], offers[1]]) and not season.choose_departments(["nowhere", offers[1]]), "a pick is two different departments on offer")
	_check(season.choose_departments([offers[2], offers[1]]) and season.departments == ([offers[2], offers[1]] as Array[String]) and Season.from_dict(season.to_dict(), null).departments == season.departments, "and the pick is kept and saved")
	var running := season.begin_episode()
	_check(running.departments == season.departments and not season.choose_departments([offers[0], offers[1]]), "the episode flies the season's banners, and the pick can't change once it's on air")
	_check(Season.first_day_season(Profile.new()).departments.is_empty(), "the first day has no departments")
	_finished = true


func _episode(group: Array, deck: Array, sponsors: Array, rooms: Array, seed_value := 9, setup := {}) -> Episode:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var typed_group: Array[Contestant] = []
	typed_group.assign(group)
	var typed_deck: Array[String] = []
	typed_deck.assign(deck)
	var typed_rooms: Array[String] = []
	typed_rooms.assign(rooms)
	# Rooms don't act in these unless a test asks them to.
	var rules := {"threats": false}
	rules.merge(setup, true)
	var episode := Episode.new(typed_group, typed_deck, sponsors, rng, typed_rooms, rules)
	episode.airtime = 10
	return episode


## Plays `card_id` from the hand, wherever it was drawn.
func _play(episode: Episode, card_id: String, target: int) -> Array[Dictionary]:
	return episode.play(episode.hand.find(card_id), target)


## Whether the rooms between the first and the last are all different, and
## none of them is the first or the last.
func _distinct_middle(rooms: Array[String]) -> bool:
	var middle := rooms.slice(1, rooms.size() - 1)
	var seen := {}
	for room_id: String in middle:
		if seen.has(room_id) or room_id == Content.FIRST_ROOM or room_id == Content.LAST_ROOM:
			return false
		seen[room_id] = true
	return true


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


func _test_sweeps_and_history() -> void:
	var profile := Profile.new()
	_check(profile.sweeps_open() == 0, "no sweeps before the first renewal")
	profile.renewals = 1
	_check(profile.sweeps_open() == 1, "a renewal opens the first level")
	profile.sweeps_cleared = Content.SWEEPS.size()
	_check(profile.sweeps_open() == Content.SWEEPS.size(), "and the ladder stops at the top")
	var plain := Season.new(83, profile)
	var hard := Season.new(83, profile)
	hard.apply_sweeps(Content.SWEEPS.size())
	_check(hard.target() > plain.target() * 1.2 and hard.warnings == 0, "sweeps raise the targets and take the warning away")
	_check(hard.card_price("half") > plain.card_price("half") and hard.opening_hand == plain.opening_hand - 1, "cards cost more and the hand is a card short")
	_check(hard.cast[0].max_hp == maxi(Content.SWEEPS_MIN_HP, plain.cast[0].max_hp - 2) and hard.cast[0].defiance == plain.cast[0].defiance + 1, "contestants arrive thinner and holding a grudge")
	hard.begin_episode()
	for contestant in hard.group:
		contestant.spectacle = 30.0
	hard.end_episode()
	hard.budget = 500
	hard.buy_card("half")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(hard.to_dict()))
	var resumed := Season.from_dict(saved, profile)
	_check(resumed.sweeps == hard.sweeps and is_equal_approx(resumed.target_scale, hard.target_scale) and resumed.warnings == hard.warnings and resumed.price_markup == hard.price_markup, "a season saved at sweeps comes back at the same level")
	_check(resumed.log.size() == hard.log.size() and str(hard.log[0]["kind"]) == "episode" and str(hard.log[-1]["kind"]) == "bought", "and with its log: the episode, then the card bought")
	var climber := Profile.new()
	climber.renewals = 1
	var easy := Season.new(84, climber)
	easy.state = Season.State.RENEWED
	easy.total_viewers = 500000
	var steep := Season.new(84, climber)
	steep.apply_sweeps(1)
	steep.state = Season.State.RENEWED
	steep.total_viewers = 500000
	var paid_easy := int(climber.add_season(easy)["royalties"])
	var paid_steep := int(climber.add_season(steep)["royalties"])
	_check(paid_steep == roundi(paid_easy * (1.0 + Content.SWEEPS_ROYALTIES)), "a level of sweeps pays %d%% more royalties" % roundi(Content.SWEEPS_ROYALTIES * 100.0))
	_check(climber.sweeps_cleared == 1 and climber.sweeps_open() == 2, "renewing at a level opens the next")
	_check(climber.history.size() == 2 and int(climber.history[0]["sweeps"]) == 1 and bool(climber.history[0]["renewed"]), "both seasons are in the history, newest first")
	_finished = true


func _test_one_man_show() -> void:
	var season := Season.new(5, null, Content.Solo.FORMAT)
	var man: Contestant = season.group[0]
	_check(season.is_solo() and season.group_size == 1 and man.display_name == Content.Solo.NAME and man.nerve == Content.Solo.MAX_NERVE and season.departments.is_empty(), "the One-Man Show is one man, with his nerve, and no departments")
	_check(season.pool_ids(Content.CARDS).has("jumpscare") and season.pool_ids(Content.CARDS).has("blade") and not season.pool_ids(Content.CARDS).has("tesla") and not season.pool_ids(Content.CARDS).has("dareyou"), "his pool is his cards and the ones that suit one man, less what he doesn't remember yet")
	_check(not season.pool_ids(Content.SPONSORS).has("ppv") and Season.new(5).pool_ids(Content.SPONSORS).has("ppv"), "sponsors that need a group stay out of his seasons")
	_check(not Season.new(5).pool_ids(Content.CARDS).has("jumpscare") and Season.new(5).pool_ids(Content.ENCOUNTERS).size() > 0 and season.pool_ids(Content.ENCOUNTERS).is_empty(), "and nobody else's season gets his cards; his gets no group encounters")
	var episode := season.begin_episode()
	_check(episode.solo and episode.him() == man and Content.Solo.INTENTS.has(episode.intent) and is_equal_approx(episode.exposure(man), 1.0), "an episode of his has him, an intent, and no overexposure")
	_check(episode.encounters.is_empty(), "he can't talk to you before he remembers the vat")
	# Frights: nerve is spectacle, the edge pays, and none left is a panic.
	var alone := _episode([_solo_man()], ["blade"], [], [], 9, {"solo": true})
	var him := alone.him()
	alone.hand.assign(["jumpscare", "vent", "obituary", "dangle", "peptalk", "pie"])
	alone.airtime = 10
	alone.play(0, 0)
	_check(him.nerve <= Content.Solo.MAX_NERVE - 2 and him.nerve >= Content.Solo.MAX_NERVE - 4 and him.spectacle > 0.0 and him.hp == him.max_hp, "a jump scare takes 2-4 nerve and earns spectacle without a scratch")
	him.nerve = 1
	_check(is_equal_approx(alone.nerve_factor(him), Content.Solo.NERVE_EDGE[1]) and alone.payout(him) > 0, "on his last nerve his payout is multiplied")
	_check(is_equal_approx(alone.panic_chance("vent", him), 1.0) and is_equal_approx(alone.panic_chance("blade", him), 0.0), "the preview knows a fright that takes all his nerve is a panic")
	var events := alone.play(0, 0)
	var broke := events.any(func(event: Dictionary) -> bool: return event["kind"] == "panic")
	var rose := events.any(func(event: Dictionary) -> bool: return event["kind"] == "rise")
	_check((broke or rose) and not (broke and rose) and him.nerve >= Content.Solo.PANIC_NERVE and alone.panics == 1, "and it is his breaking point: he breaks or rises, and comes back to some nerve")
	var spot := him.spotlight
	alone.hand.assign(["dangle", "pie"])
	alone.airtime = 10
	alone.play(alone.hand.find("dangle"), 0)
	_check(alone.intent == "showoff" and is_equal_approx(him.spotlight, spot + 0.5 if not alone.intent_data().is_empty() else spot), "a card can change his mind: now he plays to the camera")
	var before := alone.his_trust
	alone.play(alone.hand.find("pie"), 0)
	_check(alone.his_trust == before - 1, "a pie in the face costs his trust")
	# He dies, and the vat gives him back, remembering.
	episode.him().hp = 1
	episode.hand.assign(["blade"])
	episode.airtime = 3
	episode.play(0, 0)
	_check(not man.is_alive() and episode.is_last_room(), "when he dies the episode is over")
	season.warnings = 0
	season.end_episode()
	_check(season.remembers("vat") and int(season.solo_record["deaths"]) == 1 and int(season.solo_record["clone"]) == 2, "his death is remembered: the vat, and a second of him")
	season.state = Season.State.PLAYING
	var next := season.begin_episode()
	_check(next.him().is_alive() and next.him().hp == Content.Solo.MAX_HP and next.him() != man, "the next episode has a fresh clone of him")
	_check(next.encounters.get(Content.Solo.TALK_CORRIDOR, "") == "first_words", "and he can talk to you now")
	while next.room < Content.Solo.TALK_CORRIDOR:
		next.next_room()
	var trust_before := next.his_trust
	next.resolve_encounter(0)
	_check(next.his_trust == trust_before + 2 and next.bonus_viewers == 20000 and next.talked == "first_words", "telling him the truth wins his trust, and the audience heard it")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(season.to_dict()))
	var resumed := Season.from_dict(saved, null)
	_check(resumed.is_solo() and resumed.remembers("vat") and resumed.group[0].nerve == season.group[0].nerve, "a season of his is saved with his record and his nerve")
	# What he remembers outlasts the season.
	var profile := Profile.new()
	var kept := Season.new(6, profile, Content.Solo.FORMAT)
	kept.solo_record["memories"] = ["vat", "your_voice"]
	kept.state = Season.State.CANCELLED
	profile.add_season(kept)
	var later := Season.new(7, profile, Content.Solo.FORMAT)
	_check(later.remembers("your_voice") and later.pool_ids(Content.CARDS).has("dareyou"), "what he remembers carries into the next season, and opens what it opens")
	profile.solo["trust"] = -4
	_check(int(Season.new(8, profile, Content.Solo.FORMAT).solo_record["trust"]) == -2, "the vat takes half the edge off a grudge between seasons")
	var runner := _episode([_solo_man()], ["blade"], [], [], 9, {"solo": true, "his_trust": -3})
	runner.call("_will", "run")
	runner.hand.assign(["blade"])
	runner.play(0, 0)
	_check(not runner.him().running and runner.his_trust == -3 - Content.Solo.CAUGHT_TRUST and runner.intent == "none", "stopping him running costs his trust")
	_finished = true


func _test_quirks_and_breaking_point() -> void:
	# The odds of rising: a quarter, more with trust, moved by quirks.
	var calm := _episode([_solo_man()], ["blade"], [], [], 9, {"solo": true, "his_trust": 3})
	_check(is_equal_approx(calm.rise_chance(), Content.Solo.RISE_BASE + 3 * Content.Solo.RISE_PER_TRUST), "he rises to his breaking point a quarter of the time, more the more he trusts you")
	var shaky := _episode([_solo_man()], ["blade"], [], [], 9, {"solo": true, "quirks": ["flinch", "daredevil"]})
	_check(is_equal_approx(shaky.rise_chance(), Content.Solo.RISE_BASE + 0.1 + Content.Solo.FLINCH_RISE), "and his quirks move the odds")
	# Over many breaking points, both happen, and each can leave a quirk.
	var rises := 0
	var breaks := 0
	var left := {}
	for seed_value in range(1, 200):
		var trial := _episode([_solo_man()], ["blade"], [], [], seed_value, {"solo": true})
		trial.him().nerve = 1
		trial.him().hp = 2
		for event: Dictionary in trial._fright(trial.him(), 3):
			if event["kind"] == "rise":
				rises += 1
			elif event["kind"] == "panic":
				breaks += 1
		for quirk_id in trial.quirks_gained:
			left[quirk_id] = true
	_check(rises > 20 and breaks > rises and left.has("thick_skin") and left.has("monkey"), "breaking is likelier than rising, and either can leave a quirk that fits (Thick Skin, Return to Monkey)")
	# Quirks do what they say.
	var flinching := _episode([_solo_man()], ["blade"], [], [], 9, {"solo": true, "quirks": ["flinch"]})
	flinching._fright(flinching.him(), 2)
	_check(flinching.him().nerve == Content.Solo.MAX_NERVE - 3, "Flinches: a fright takes 1 more nerve")
	var thick := _episode([_solo_man()], ["blade"], [], [], 9, {"solo": true, "quirks": ["thick_skin"]})
	thick._fright(thick.him(), 2)
	thick._fright(thick.him(), 2)
	_check(thick.him().nerve == Content.Solo.MAX_NERVE - 3, "Thick Skin: the first fright in a room takes 1 less")
	var jaw := _episode([_solo_man()], ["blade"], [], [], 9, {"solo": true, "quirks": ["glass_jaw"]})
	_check(jaw.damage_range("laser", jaw.him()) == Vector2i(3, 3), "Glass Jaw: hits on him deal +1")
	var sore := _episode([_solo_man()], ["blade"], [], [], 9, {"solo": true, "quirks": ["resentful"]})
	sore._move_trust(2)
	_check(sore.his_trust == 1, "Resentful: the trust he gains is halved")
	var faithful := _episode([_solo_man()], ["blade"], [], [], 9, {"solo": true, "quirks": ["trusts_ceiling"], "his_trust": 1})
	faithful._move_trust(-3)
	_check(faithful.his_trust == 0, "Trusts the Ceiling: his trust stops at 0")
	var ape := _episode([_solo_man()], ["blade"], [], [], 9, {"solo": true, "quirks": ["monkey"]})
	ape.him().hp = 10
	var bananas := 0
	for room_index in range(40):
		for event: Dictionary in ape._banana():
			if event["kind"] == "banana":
				bananas += 1
	_check(bananas > 3 and ape.hand.has(Content.Solo.BANANA_CARD) and ape.him().hp > 10, "Return to Monkey: now and then a banana heals him and leaves you a Banana Peel")
	var peel := Season.new(5, null, Content.Solo.FORMAT)
	_check(not peel.pool_ids(Content.CARDS).has(Content.Solo.BANANA_CARD), "and the peel is never in a shop")
	# The season keeps them, counts towards them, and the vat takes some.
	var season := Season.new(5, null, Content.Solo.FORMAT)
	season.solo_record["season_counts"] = {"laughs": 2}
	season.begin_episode()
	season.episode.tally["laughs"] = 1
	season.episode.gain_quirk("thick_skin")
	season.end_episode()
	_check(season.has_quirk("showboat") and season.has_quirk("thick_skin") and season.quirks_new.size() == 2, "three laughs in a season make a Showboat, and a quirk earned in an episode is kept")
	for quirk_id: String in ["afraid_dark", "flinch", "glass_jaw", "butterfingers"]:
		season._keep_quirk(quirk_id)
	var bad := season.quirk_ids().filter(func(quirk_id: String) -> bool: return not Content.Solo.is_good(quirk_id))
	_check(bad.size() == Content.Solo.QUIRK_LIMIT and not season.has_quirk("showboat"), "he holds three bad quirks at most: a new one replaces the oldest")
	var held := season.quirk_ids().size()
	var lost := season._lose_quirks_at_death()
	_check(not lost.is_empty() and season.quirk_ids().size() == held - lost.size(), "when he dies, at least one quirk goes with the old body")
	var mute := Season.new(5, null, Content.Solo.FORMAT)
	mute.solo_record["memories"] = ["vat"]
	mute._keep_quirk("mute")
	_check(mute.begin_episode().encounters.is_empty(), "a Mute has nothing to say to you: no talk")
	var butter := Season.new(5, null, Content.Solo.FORMAT)
	butter._keep_quirk("butterfingers")
	_check(butter.begin_episode().hand.size() == butter.opening_hand - 1, "Butterfingers: one card fewer in the first hand")
	# Taking one away costs royalties, more each time, and only between seasons.
	var profile := Profile.new()
	profile.royalties = 200
	profile.solo["quirks"] = [{"id": "mute", "how": ""}, {"id": "flinch", "how": ""}]
	var first := profile.quirk_removal_price()
	_check(profile.remove_quirk("mute") and profile.royalties == 200 - first and profile.quirk_removal_price() > first and not profile.remove_quirk("mute"), "a quirk can be taken away for royalties, and the next costs more")
	_finished = true


func _test_his_will() -> void:
	# Rooms he has his own ideas about.
	var chapel := _episode([_solo_man()], ["blade"], [], ["chapel", "chapel", "chapel", "chapel", "chapel"], 3, {"solo": true})
	var prays := 0
	for trial in range(30):
		chapel.call("_set_intent")
		if chapel.intent == "pray":
			prays += 1
	_check(prays > 10, "in the Chapel he's likely to pray")
	chapel.call("_will", "pray")
	chapel.him().nerve = 4
	chapel.call("_resolve_will")
	_check(chapel.him().nerve == 7, "and left unhurt, his prayers are answered: +3 nerve")
	# Hiding blocks the next hit, and ends with the room.
	var hiding := _episode([_solo_man()], ["blade"], [], [], 3, {"solo": true})
	hiding.call("_will", "hide")
	hiding.hand.assign(["blade"])
	hiding.play(0, 0)
	_check(hiding.him().hp == hiding.him().max_hp and not hiding.him().shielded, "hiding, the next hit on him is blocked")
	# A deal: kindness makes him play along.
	var deal := _episode([_solo_man()], ["blade"], [], [], 3, {"solo": true})
	deal.call("_will", "bargain")
	var before := deal.him().spotlight
	deal.hand.assign(["peptalk"])
	deal.play(0, 0)
	_check(deal.intent == "steel" or is_equal_approx(deal.him().spotlight, before + 1.0), "be kind when he wants a deal and he plays along")
	deal.call("_will", "bargain")
	deal.set("_bargain_struck", false)
	before = deal.him().spotlight
	deal.call("_move_trust", 1)
	_check(is_equal_approx(deal.him().spotlight, before + 1.0), "everything he earns counts double after the deal")
	# You can't read a man who doesn't trust you.
	var wary := _episode([_solo_man()], ["blade"], [], [], 3, {"solo": true, "his_trust": -2})
	wary.call("_set_intent")
	_check(wary.hunch.size() == 2 and wary.hunch.has(wary.intent) and str(wary.intent_view()["name"]).begins_with("HE MIGHT BE"), "at low trust you see a hunch: two intents, one of them true")
	wary.call("_move_trust", 3)
	_check(wary.hunch.is_empty(), "and winning him back clears it")
	# A fright can change his mind.
	var changes := 0
	for seed_value in range(1, 60):
		var jumpy := _episode([_solo_man()], ["blade"], [], [], seed_value, {"solo": true})
		var was := jumpy.intent
		jumpy._fright(jumpy.him(), 1)
		if jumpy.intent != was:
			changes += 1
	_check(changes > 3 and changes < 30, "a fright now and then changes his mind")
	_finished = true


func _test_his_wardrobe() -> void:
	var season := Season.new(5, null, Content.Solo.FORMAT)
	_check(season.group[0].look["top"] == "tee" and season.wardrobe().is_empty(), "he starts in the default, with nothing else to wear")
	var piece := season.wardrobe_offer()
	season.budget = 100
	_check(not piece.is_empty() and season.buy_wardrobe(piece) and season.wardrobe().has(piece) and season.budget == 100 - season.wardrobe_price(piece), "the shop sells him something to wear")
	_check(season.dress(piece) and (season.solo_record["worn"] as Array).has(piece) and season.group[0].look[Content.Solo.parts_of(piece)[0]] == Content.Solo.WARDROBE[piece]["look"][Content.Solo.parts_of(piece)[0]], "and you can put it on him: he wears it at once")
	(season.solo_record["wardrobe"] as Array).append_array(["cap", "tophat"])
	season.dress("cap")
	season.dress("tophat")
	_check((season.solo_record["worn"] as Array).has("tophat") and not (season.solo_record["worn"] as Array).has("cap"), "one hat at a time: a new one takes the old one off")
	season.solo_record["trust"] = Content.Solo.REFUSE_TRUST
	_check(not season.dress("cap"), "a man who doesn't trust you won't change for you")
	season.solo_record["trust"] = 0
	season.solo_record["memories"] = ["vat"]
	season.begin_episode()
	season.episode.memories_gained.append("back_office")
	season.end_episode()
	_check(season.wardrobe().has("lanyard") and season.wardrobe().has("labcoat"), "remembering things gives him things to wear")
	var profile := Profile.new()
	profile.bought.append("costumes")
	_check(Season.new(6, profile, Content.Solo.FORMAT).wardrobe().has("suit"), "and the Costume Department, on the Network, gives him outfits")
	_finished = true


func _test_his_story() -> void:
	var record := Profile.fresh_solo_record()
	record["memories"] = ["vat", "outside"]
	record["talks"] = ["first_words", "the_door", "your_name", "wrist", "loading_bay", "wendell_note"]
	_check(Content.Solo.next_talk(record, 0) == "car_park", "after he has been outside, he wants to talk about the car park")
	# Selling him out is counted, and three times ends his story.
	var profile := Profile.new()
	var season := Season.new(9, profile, Content.Solo.FORMAT)
	season.solo_record["memories"] = ["vat", "outside"]
	season.solo_record["talks"] = ["first_words", "the_door", "your_name", "wrist", "loading_bay", "wendell_note"]
	season.solo_record["counts"] = {"betrayals": 2}
	var episode := season.begin_episode()
	while episode.room < Content.Solo.TALK_CORRIDOR:
		episode.next_room()
	_check(episode.pending_encounter() == "car_park", "the talk comes up in the corridor")
	episode.resolve_encounter(2)
	season.warnings = 1
	season.end_episode()
	_check(str(season.solo_record.get("ending", "")) == "discontinued", "a third betrayal and the network discontinues him")
	season.state = Season.State.CANCELLED
	profile.add_season(season)
	_check(profile.solo_endings.size() == 1 and str(profile.solo_endings[0]["ending"]) == "discontinued" and int(profile.solo.get("contestant", 0)) == 1 and (profile.solo["memories"] as Array).is_empty(), "and the next season the network casts someone new, who remembers nothing")
	var next := Season.new(10, profile, Content.Solo.FORMAT)
	_check(next.group[0].display_name == str(Content.Solo.CONTESTANTS[1]["name"]) and next.begin_episode().his_number == int(Content.Solo.CONTESTANTS[1]["number"]), "with a new name and number")
	_check(Story._due({"solo_ending": "discontinued"}, profile) and not Story._due({"solo_ending": "free"}, profile), "and the story knows how it ended")
	# The switch: in a finale, he goes for the power; leave him be and he's gone.
	var free := Season.new(11, Profile.new(), Content.Solo.FORMAT)
	free.solo_record["memories"] = ["vat", "the_switch"]
	free.episode_index = free.episode_count() - 1
	var finale := free.begin_episode()
	while finale.room < finale.room_count() - 2:
		finale.next_room()
	_check(finale.intent == "cut", "in the finale, on the way to the last room, he goes for the power")
	finale.next_room()
	_check(finale.him().escaped and finale.is_last_room(), "left unhurt, he cuts it, and he's gone")
	free.end_episode()
	_check(str(free.solo_record.get("ending", "")) == "free", "and that is the end of his story")
	_finished = true


func _test_early_stakes() -> void:
	var season := Season.new(13)
	season.begin_episode()
	for contestant in season.episode.contestants:
		contestant.spectacle = 60.0
	var results := season.end_episode()
	var tier: Dictionary = results["tier"]
	_check(not tier.is_empty() and is_equal_approx(season.buzz, 1.0 + Content.BUZZ_CARRY * maxf(0.0, season.episode.buzz - 1.0) + float(tier["buzz"])), "a hit or a smash starts next week's buzz higher")
	_finished = true


func _test_tools() -> void:
	var season := Season.new(12)
	_check(not season.pool_ids(Content.CARDS).has("stunt") and season.tool_pool().has("stunt") and season.tool_pool().has("quietword") and not season.tool_pool().has("salts"), "tools are bought for the kit, not the deck; the group's season has the group's")
	_check(Season.new(12, null, Content.Solo.FORMAT).tool_pool().has("salts") and not Season.new(12, null, Content.Solo.FORMAT).tool_pool().has("quietword"), "and his has his")
	season.budget = 200
	var offer := season.tool_offer()
	_check(not offer.is_empty() and season.buy_tool(offer) and season.kit == ([offer] as Array[String]), "the shop sells a tool into the kit")
	season.kit.assign(["stunt", "adbreak", "rewrite"])
	_check(not season.buy_tool("applause"), "the kit holds three")
	var episode := season.begin_episode()
	_check(episode.hand.has("stunt") and episode.hand.has("adbreak") and episode.hand.has("rewrite"), "every tool in the kit is dealt into the first hand")
	# The stunt double: the next killing hit leaves them at 1 HP.
	var target := episode.contestants[0]
	episode.airtime = 10
	episode.play(episode.hand.find("stunt"), 0)
	target.hp = 2
	episode.hand.append("wrecking")
	episode.play(episode.hand.find("wrecking"), 0)
	_check(target.hp == 1 and target.is_alive() and not episode.discard_pile.has("stunt"), "the stunt double takes the killing hit: left at 1 HP, and the tool is used up")
	# A commercial break saves the room's airtime for the next.
	episode.airtime = 2
	episode.play(episode.hand.find("adbreak"), -1)
	var before := episode.airtime
	episode.next_room()
	_check(before == 0 and episode.airtime >= Content.AIRTIME_PER_ROOM + 2, "a commercial break ends the room and carries its airtime over")
	var size := episode.hand.size()
	episode.play(episode.hand.find("rewrite"), -1)
	_check(episode.hand.size() == size - 1 and not episode.hand.has("rewrite"), "the rewrite trades the hand for a fresh one")
	for contestant in episode.contestants:
		contestant.spectacle = 40.0
	var results := season.end_episode()
	_check(not season.kit.has("stunt") and not season.kit.has("adbreak") and not season.kit.has("rewrite"), "used tools are gone from the kit")
	_check(str((results["tier"] as Dictionary).get("id", "")) != "smash" or (season.kit.size() == 1 and season.kit[0] == str(results["tool_gift"])), "and a smash puts a new one in it")
	_finished = true


func _solo_man() -> Contestant:
	var man := _contestant("plain", Content.Solo.MAX_HP)
	man.max_nerve = Content.Solo.MAX_NERVE
	man.nerve = man.max_nerve
	return man


func _test_shop_nights() -> void:
	# One idea a night is a shop night, the same each time it's asked.
	var season := Season.new(61, Profile.new())
	var nights := season.routes()
	var marked := nights.filter(func(night: Dictionary) -> bool: return night.get("shop", false))
	_check(marked.size() == 1 and season.routes() == nights, "one of the three ideas on the storyboard is a shop night")
	var shop_at := nights.find(marked[0])
	var other := (shop_at + 1) % nights.size()
	# Not that one: no shop after it.
	season.choose_route(other)
	var episode := season.begin_episode()
	for contestant in episode.contestants:
		contestant.spectacle = 0.0
	var results := season.end_episode()
	_check(season.state != Season.State.PLAYING or (results["tier"] as Dictionary).has("shop") or not season.shop_open, "after a night that wasn't a shop night the shop is shut")
	# That one: the shop opens after it, and stays open through a save.
	var shopper := Season.new(61, Profile.new())
	shopper.choose_route(shop_at)
	shopper.begin_episode()
	shopper.end_episode()
	_check(shopper.state != Season.State.PLAYING or shopper.shop_open, "after a shop night the shop is open")
	shopper.shop_open = true
	var saved := Season.from_dict(JSON.parse_string(JSON.stringify(shopper.to_dict())), Profile.new())
	_check(saved.shop_open, "and a season saved in it comes back to it")
	saved.begin_episode()
	_check(not saved.shop_open, "and it shuts when the next episode starts")
	# A save from before shop nights had a shop after every episode.
	var old := shopper.to_dict()
	old.erase("shop_open")
	old["shop_pending"] = true
	_check(Season.from_dict(JSON.parse_string(JSON.stringify(old)), Profile.new()).shop_open, "an older save left in the shop still has its shop")
	# A smash opens it whatever the night; the finale has no shop night.
	_check(bool(Content.RATINGS_TIERS[1].get("shop", false)) and not Content.RATINGS_TIERS[0].has("shop"), "a smash opens the shop, a hit doesn't")
	var last := Season.new(62, Profile.new())
	last.episode_index = last.episode_count() - 1
	_check(not last.routes()[0].has("shop"), "the finale is never a shop night")
	var first := Season.first_day_season(Profile.new())
	_check(first.routes().size() == 1 and first.routes()[0].get("shop", false), "a new showrunner's first day is a shop night, so the shop is seen early")
	_finished = true


func _test_room_threats() -> void:
	var sound := true
	for room_id: String in Content.ROOMS:
		var data: Dictionary = Content.ROOMS[room_id]
		if room_id == Content.FIRST_ROOM:
			sound = sound and not data.has("threat")
			continue
		var threat: Dictionary = data.get("threat", {})
		sound = sound and not str(threat.get("name", "")).is_empty() and int(threat.get("damage", 0)) > 0 and ["one", "all", "healthiest", "weakest"].has(str(threat.get("who", "")))
	_check(sound, "every room but the first has a threat: a name, its damage and who it lands on")
	# Walking into a room shows its threat; leaving lands it, like a hit.
	var first := _contestant("plain", 20)
	var second := _contestant("plain", 20)
	var episode := _episode([first, second], [], [], ["green", "gantry", "splash", "finale"], 9, {"threats": true})
	_check(episode.threat.is_empty() and not episode.threat_waiting(), "the green room does nothing to anyone")
	episode.next_room()
	_check(str(episode.threat["name"]) == "A LIGHT FALLS" and episode.threat_text().contains("whoever is healthiest") and episode.threat_text().ends_with("as you leave"), "the next room says what it will do as the group leaves")
	first.hp = 12
	_check(episode.threat_targets() == [second] and episode.threat_damage(second) == 4 and episode.threat_damage(first) == 0, "the healthiest is whoever is healthiest when they leave")
	var before := second.spectacle
	var events := episode.leave_room()
	_check(second.hp == 16 and second.spectacle > before and events.any(func(event: Dictionary) -> bool: return event["kind"] == "threat") and episode.threat.is_empty() and episode.leave_room().is_empty(), "leaving lands it once, and it pays like a hit")
	episode.next_room()
	_check(str(episode.threat["name"]) == "THE WAVE" and episode.threat_targets().size() == 2, "a threat for everyone lands on everyone")
	episode.next_room()
	_check(first.hp == 11 and second.hp == 15 and episode.is_last_room() and episode.threat_text().ends_with("as you wrap"), "moving on lands the room's threat, and the last room's lands as the episode wraps")
	# One it names, picked as they walk in.
	var named := _episode([_contestant("plain", 20), _contestant("plain", 20)], [], [], ["green", "dark", "finale"], 4, {"threats": true})
	named.next_room()
	var victim: Contestant = named.threat["target"]
	_check(named.contestants.has(victim) and named.threat_text().contains(victim.display_name), "a threat for one names them")
	victim.hp = 2
	named.next_room()
	_check(not victim.is_alive(), "and it can kill")
	# The season lands the last one as it wraps the episode.
	var season := Season.new(70)
	season.episode_index = 0
	var aired := season.begin_episode()
	while not aired.is_last_room():
		aired.threat = {}
		aired.next_room()
	for contestant in aired.contestants:
		contestant.hp = 2
		contestant.perk = "plain"
		contestant.gear = ""
		contestant.lucky_save = false
	aired.contestants[0].hp = 1
	var wrapped := season.end_episode()
	var jackpot := (wrapped["rows"] as Array).filter(func(row: Dictionary) -> bool: return row["contestant"] == aired.contestants[1])
	_check(aired.deaths_here == 1 and not aired.contestants[0].is_alive() and str(jackpot[0]["label"]).contains("AT 1 HP"), "the pyro goes off as the season wraps the episode: 2 HP becomes 1, and 1 HP becomes a death")
	_check(_episode([first], [], [], ["green", "gantry"]).threat.is_empty(), "an episode set up without threats has none")
	_finished = true

