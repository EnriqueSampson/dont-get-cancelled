class_name Episode
extends RefCounted

## One episode: a group of contestants walks a gauntlet of rooms while the
## showrunner plays hazard cards on them. Pure rules, no UI: every action
## returns events ({kind, who, amount, text}) for the screen to show.
##
## Kinds: "hit", "dodge", "blocked", "death", "saved", "heal", "bonus",
## "draw", "sabotage", "shield".

var contestants: Array[Contestant] = []
var sponsors: Array = []
var hand: Array[String] = []
var draw_pile: Array[String] = []
var discard_pile: Array[String] = []
var room := 0
var airtime := 0
## Extra spectacle share for every hit this room (Laugh Track).
var room_bonus := 0.0
var _ogre_used := false
var _rng: RandomNumberGenerator


func _init(group: Array[Contestant], deck: Array[String], sponsor_ids: Array, rng: RandomNumberGenerator) -> void:
	contestants = group
	sponsors = sponsor_ids
	_rng = rng
	for contestant in contestants:
		contestant.reset_for_episode()
	draw_pile = deck.duplicate()
	_shuffle(draw_pile)
	_draw(Content.OPENING_HAND)
	airtime = _airtime_per_room()


func room_count() -> int:
	return Content.ROOMS.size()


func is_last_room() -> bool:
	return room >= room_count() - 1


func alive() -> Array[Contestant]:
	var out: Array[Contestant] = []
	for contestant in contestants:
		if contestant.is_alive():
			out.append(contestant)
	return out


func card(hand_index: int) -> Dictionary:
	return Content.CARDS[hand[hand_index]] if hand_index >= 0 and hand_index < hand.size() else {}


func can_play(hand_index: int, target_index := -1) -> bool:
	var data := card(hand_index)
	if data.is_empty() or int(data["cost"]) > airtime:
		return false
	if str(data["target"]) == "one":
		return target_index >= 0 and target_index < contestants.size() and contestants[target_index].is_alive()
	return not alive().is_empty()


## Plays a card from the hand. `target_index` matters for single-target cards.
func play(hand_index: int, target_index := -1) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not can_play(hand_index, target_index):
		return events
	var card_id := hand[hand_index]
	var data: Dictionary = Content.CARDS[card_id]
	airtime -= int(data["cost"])
	hand.remove_at(hand_index)
	discard_pile.append(card_id)
	var targets: Array[Contestant] = []
	match str(data["target"]):
		"one":
			targets.append(contestants[target_index])
		"all":
			targets = alive()
	if data.has("room_bonus"):
		room_bonus += float(data["room_bonus"])
		events.append({"kind": "bonus", "who": null, "amount": 0, "text": "%s: +%d%% spectacle this room" % [data["name"], roundi(float(data["room_bonus"]) * 100.0)]})
	for target in targets:
		if data.has("spotlight"):
			target.spotlight += float(data["spotlight"])
			events.append({"kind": "bonus", "who": target, "amount": 0, "text": "%s is in the spotlight" % target.display_name})
		if data.has("heal_min"):
			var healed := mini(target.max_hp - target.hp, _rng.randi_range(int(data["heal_min"]), int(data["heal_max"])))
			target.hp += healed
			events.append({"kind": "heal", "who": target, "amount": healed, "text": "+%d HP" % healed})
		if data.has("coin"):
			var heads := _rng.randf() < 0.5
			events.append_array(_hit(target, int(data["coin"]) if heads else 0, str(data["name"])))
		elif data.has("min"):
			events.append_array(_hit(target, _rng.randi_range(int(data["min"]), int(data["max"])), str(data["name"])))
		if data.has("chill") and target.is_alive():
			target.chill += int(data["chill"])
	return events


## Damage `card_id` could deal to `target` (x = least, y = most), after
## chill, sponsors and perks; (0, 0) for cards that don't hurt. For the
## press-your-luck preview.
func damage_range(card_id: String, target: Contestant) -> Vector2i:
	var data: Dictionary = Content.CARDS[card_id]
	if not data.has("min") and not data.has("coin"):
		return Vector2i.ZERO
	var low := int(data.get("min", 0))
	var high := int(data.get("max", data.get("coin", 0)))
	var extra := target.chill + (1 if sponsors.has("splat") else 0)
	if target.perk == "tough":
		extra -= 1
	elif target.perk == "fragile":
		extra += 1
	if data.has("coin"):
		return Vector2i(0, maxi(1, high + extra))
	return Vector2i(maxi(1, low + extra), maxi(1, high + extra))


## Moves everyone to the next room: new airtime, two fresh cards, and stars
## may act against the showrunner. Returns what happened.
func next_room() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if is_last_room():
		return events
	room += 1
	room_bonus = 0.0
	airtime = _airtime_per_room()
	for contestant in contestants:
		contestant.spotlight = 1.0
	_draw(Content.DRAW_PER_ROOM)
	events.append({"kind": "draw", "who": null, "amount": Content.DRAW_PER_ROOM, "text": "Entering %s" % Content.ROOMS[room]})
	events.append_array(_stars_act())
	return events


## Final tally: each contestant's state, spectacle, multiplier and viewers.
func results() -> Dictionary:
	var rows: Array[Dictionary] = []
	var total := 0
	for contestant in contestants:
		var multiplier := 0.0
		var label := ""
		if contestant.is_alive():
			multiplier = Content.close_call_multiplier(contestant.hp, contestant.max_hp, sponsors)
			label = Content.close_call_label(multiplier)
		else:
			multiplier = Content.SHOCK_MULTIPLIER * (2.0 if sponsors.has("coffins") else 1.0)
			label = "DIED ON AIR"
		var viewers := roundi(contestant.spectacle * multiplier * Content.VIEWERS_PER_SPECTACLE)
		total += viewers
		rows.append({"contestant": contestant, "spectacle": contestant.spectacle, "multiplier": multiplier, "label": label, "viewers": viewers})
	return {"rows": rows, "total": total}


func _hit(target: Contestant, rolled: int, source: String) -> Array[Dictionary]:
	if not target.is_alive():
		return []
	if rolled <= 0:
		return [{"kind": "dodge", "who": target, "amount": 0, "text": "%s: nothing happens. The audience boos." % source}]
	if target.shielded:
		target.shielded = false
		return [{"kind": "blocked", "who": target, "amount": 0, "text": "Shielded by a fellow contestant!"}]
	if target.perk == "lucky" and _rng.randf() < 0.25:
		return [{"kind": "dodge", "who": target, "amount": 0, "text": "Dodged! (Lucky)"}]
	var damage := rolled + target.chill
	target.chill = 0
	if sponsors.has("splat"):
		damage += 1
	if target.perk == "tough":
		damage -= 1
	elif target.perk == "fragile":
		damage += 1
	damage = maxi(1, damage)
	var events: Array[Dictionary] = []
	if damage >= target.hp and sponsors.has("ogre") and not _ogre_used:
		_ogre_used = true
		damage = target.hp - 1
		events.append({"kind": "saved", "who": target, "amount": 0, "text": "Ogre-Shield Insurance: left at 1 HP"})
	var weight := target.spotlight + room_bonus
	if target.perk == "dramatic":
		weight *= 1.5
	target.spectacle += damage * weight
	target.hp -= damage
	events.append({"kind": "hit", "who": target, "amount": damage, "text": "-%d" % damage})
	if not target.is_alive():
		events.append({"kind": "death", "who": target, "amount": 0, "text": "%s has died on live TV" % target.display_name})
	return events


func _stars_act() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	for star in alive():
		if not star.is_star() or star.defiance < Content.DEFIANCE_TO_ACT or _rng.randf() >= Content.DEFIANCE_ACT_CHANCE:
			continue
		var others: Array[Contestant] = alive().filter(func(other: Contestant) -> bool: return other != star and not other.shielded)
		if _rng.randf() < 0.5 and not hand.is_empty():
			var lost: String = hand.pop_at(_rng.randi_range(0, hand.size() - 1))
			discard_pile.append(lost)
			events.append({"kind": "sabotage", "who": star, "amount": 0, "text": "%s sabotaged your %s" % [star.display_name, Content.CARDS[lost]["name"]]})
		elif not others.is_empty():
			var protected: Contestant = others[_rng.randi_range(0, others.size() - 1)]
			protected.shielded = true
			events.append({"kind": "shield", "who": protected, "amount": 0, "text": "%s is shielding %s" % [star.display_name, protected.display_name]})
	return events


func _airtime_per_room() -> int:
	return Content.AIRTIME_PER_ROOM + (1 if sponsors.has("intern") else 0)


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
