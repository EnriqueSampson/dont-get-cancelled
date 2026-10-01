extends SceneTree

## Plays many seasons with a cautious bot (never risks a kill, never heals)
## and reports viewers per episode against the targets. A human pushing their
## luck should beat this bot; the targets should still worry it.
##   godot --headless --path . --script res://tests/balance_sim.gd -- [seasons]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var seasons := int(args[0]) if not args.is_empty() else 200
	var reached: Array[int] = []
	var viewers: Array[Array] = []
	for episode_index in range(Content.EPISODE_TARGETS.size()):
		reached.append(0)
		viewers.append([])
	var renewed := 0
	for seed_value in range(1, seasons + 1):
		var season := Season.new(seed_value)
		var guard := 0
		while season.state == Season.State.PLAYING and guard < 50:
			guard += 1
			var index := season.episode_index
			reached[index] += 1
			var episode := season.begin_episode()
			_play_cautious(episode)
			var results := season.end_episode()
			viewers[index].append(int(results["total"]))
			_shop(season)
		if season.state == Season.State.RENEWED:
			renewed += 1
	for index in range(Content.EPISODE_TARGETS.size()):
		var list: Array = viewers[index]
		list.sort()
		var median := int(list[list.size() / 2]) if not list.is_empty() else 0
		var passed := list.filter(func(value: int) -> bool: return value >= Content.EPISODE_TARGETS[index]).size()
		print("episode %d  target %6d  reached %3d  median %6d  passed %3d" % [index + 1, Content.EPISODE_TARGETS[index], reached[index], median, passed])
	print("renewed %d of %d seasons" % [renewed, seasons])
	quit()


## Safe plays only: the worst roll must leave the target at 1 HP or more.
func _play_cautious(episode: Episode) -> void:
	while true:
		var played := true
		while played:
			played = false
			var best := _best_play(episode)
			if not best.is_empty():
				episode.play(int(best["hand"]), int(best["target"]))
				played = true
		if episode.is_last_room():
			return
		episode.next_room()


func _best_play(episode: Episode) -> Dictionary:
	var best := {}
	var best_value := 0.0
	for hand_index in range(episode.hand.size()):
		var data := episode.card(hand_index)
		if int(data["cost"]) > episode.airtime:
			continue
		if data.has("spotlight"):
			var biggest := _healthiest(episode)
			if biggest >= 0 and episode.contestants[biggest].spotlight <= 1.0:
				return {"hand": hand_index, "target": biggest}
			continue
		if data.has("room_bonus") and episode.room_bonus == 0.0:
			return {"hand": hand_index, "target": -1}
		if not data.has("min"):
			continue
		var worst := int(data["max"]) + (1 if episode.sponsors.has("splat") else 0)
		if str(data["target"]) == "all":
			var safe := true
			for contestant in episode.alive():
				safe = safe and contestant.hp - (worst + contestant.chill + (1 if contestant.perk == "fragile" else 0)) >= 1
			var value := (int(data["min"]) + int(data["max"])) * 0.5 * episode.alive().size() / float(data["cost"])
			if safe and value > best_value:
				best = {"hand": hand_index, "target": -1}
				best_value = value
		else:
			for target in range(episode.contestants.size()):
				var contestant := episode.contestants[target]
				if not contestant.is_alive():
					continue
				var damage_worst := worst + contestant.chill + (1 if contestant.perk == "fragile" else 0)
				if contestant.hp - damage_worst < 1:
					continue
				var value := (int(data["min"]) + int(data["max"])) * 0.5 * contestant.spotlight / maxf(0.5, float(data["cost"]))
				if value > best_value:
					best = {"hand": hand_index, "target": target}
					best_value = value
	return best


func _healthiest(episode: Episode) -> int:
	var best := -1
	for index in range(episode.contestants.size()):
		var contestant := episode.contestants[index]
		if contestant.is_alive() and (best < 0 or contestant.hp > episode.contestants[best].hp):
			best = index
	return best


func _shop(season: Season) -> void:
	if season.state != Season.State.PLAYING:
		return
	var offers := season.shop_offers()
	if not str(offers["sponsor"]).is_empty():
		season.buy_sponsor(str(offers["sponsor"]))
	for card_id in offers["cards"]:
		if Content.CARDS[card_id].has("min"):
			season.buy_card(card_id)
