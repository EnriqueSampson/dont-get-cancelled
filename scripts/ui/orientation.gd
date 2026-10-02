extends RefCounted

## The orientation: the System walks a new showrunner through their first
## episode, a step at a time. It is data (STEPS) and the little it takes to
## keep a place in it. ShowFlow runs it: it shows each step on the coach
## panel (scripts/ui/panels/coach_overlay.gd), holds the desk to what the
## step asks for, and tells this when that has been done.
##
## The episode it runs on is dealt Content.ORIENTATION_HAND, so the cards a
## step names are in the hand.
##
## Loaded with `const Tutor := preload(...)`: it has no class_name, and
## `Orientation` is already one of Godot's own names.

## Each step: {text, wants, ...}.
##   "wants": what ends the step. "ok" is the button on the panel (labelled
##     "button"); "play" is the card "card" played on one of "on"; "next"
##     is the next-room button.
##   "on" (a "play" step): "healthiest" (whoever has the most HP), "other"
##     (anyone but the first contestant hit) or "any".
##   "after": the step waits for this before it shows, and the desk is free
##     meanwhile: "room" (the group has walked into the second room) or
##     "last" (the last room).
##   "point": the monitor it is about, which gets a gold rim: "ratings" or
##     "vitals".
## In a text, {target} is tonight's target, {rooms} how many rooms there
## are, {first} the first contestant hit, {who} the one to hit now, {left}
## the airtime left and {spent} the airtime a room gives.
const STEPS: Array[Dictionary] = [
	{"wants": "ok", "button": "GO ON", "point": "ratings", "text": "Welcome to the desk, showrunner. I'm the System. I'll walk you through your first episode, then leave you alone. Mostly.\n\nTonight the network wants {target} viewers. The count is on the RATINGS monitor. Fall short and we're cancelled."},
	{"wants": "ok", "button": "GO ON", "point": "vitals", "text": "Each of these monitors is a contestant. Hurting them is the show: every point of damage is SPECTACLE, and it stays with them.\n\nThe gold number is what that contestant brings in if we stopped right now."},
	{"wants": "ok", "button": "GO ON", "point": "vitals", "text": "That number is their spectacle times how close to death they are at the end. Healthy is x1. Exactly 1 HP is x10.\n\nA dead one pays once, and badly. So: hurt them a lot, kill them never."},
	{"wants": "play", "card": "blade", "on": "healthiest", "text": "Let's make some television.\n\nClick SWINGING BLADE on your desk, then click {who}. They can take it."},
	{"wants": "ok", "button": "GO ON", "point": "vitals", "text": "Lovely. {first}'s gold number went up, and it won't come down.\n\nBut the audience tires of one face: each further hit on the same contestant in the same room counts a quarter less. So spread it around."},
	{"wants": "play", "card": "pit", "on": "other", "text": "Play PIT OF MILD REGRET on someone who isn't {first}."},
	{"wants": "ok", "button": "GO ON", "text": "The dots beside AIRTIME are what you can spend in this room: {spent}. A card costs the dots in its corner. You have {left} left.\n\nAirtime refills in every room, and you draw new cards. {rooms} rooms tonight."},
	{"wants": "play", "card": "laser", "on": "any", "point": "vitals", "text": "Before you play a card, point at it and read the monitors: each says what the hit would do, and what it's WORTH in viewers.\n\nPoint at PRECISION LASER, find who it's worth most on, and play it."},
	{"wants": "next", "text": "That will do for one room. Press NEXT ROOM."},
	{"wants": "ok", "button": "GO ON", "after": "room", "text": "New room: full airtime, new cards. Every room has its own rule, on the PROGRAMME monitor under its name.\n\nA good episode: hurt everyone early, while it's safe. In the last room, bring them as low as you dare. BANDAGE DRONE buys a little back."},
	{"wants": "ok", "button": "TAKE THE DESK", "point": "ratings", "text": "One more thing. Every viewer is also money: the RATINGS monitor says what tonight pays into the shop. The target keeps us on air. Clearing it by a mile buys better cards.\n\nThe desk is yours. H opens the handbook."},
	{"wants": "ok", "button": "UNDERSTOOD", "after": "last", "text": "The last room. Whatever they're at when you press WRAP EPISODE is what counts, so take your time and read the monitors.\n\nI'll be watching the numbers. I always am."},
]

var index := 0
## The contestant the first card was played on (a slot), or -1.
var first_slot := -1


func done() -> bool:
	return index >= STEPS.size()


func step() -> Dictionary:
	return STEPS[index] if not done() else {}


## What ends the step on show: "ok", "play", "next", or "" when there is none.
func wants() -> String:
	return str(step().get("wants", ""))


## The card the step wants played ("" for any other kind of step).
func card() -> String:
	return str(step().get("card", ""))


func point() -> String:
	return str(step().get("point", ""))


func button() -> String:
	return str(step().get("button", ""))


## Whether the step is still waiting for its moment: nothing is on show
## and the desk is free.
func waiting(episode: Episode) -> bool:
	match str(step().get("after", "")):
		"room":
			return episode.room < 1
		"last":
			return not episode.is_last_room()
	return false


## Whether the desk is held to what the step asks for.
func holds(episode: Episode) -> bool:
	return not done() and not waiting(episode)


## The contestants (slots) a "play" step lets its card be played on.
func slots(episode: Episode) -> Array[int]:
	var out: Array[int] = []
	var hand_index := episode.hand.find(card())
	if wants() != "play" or hand_index < 0 or not episode.playable(hand_index):
		return out
	var open: Array[int] = []
	for slot in range(episode.contestants.size()):
		if episode.can_play(hand_index, slot):
			open.append(slot)
	match str(step().get("on", "any")):
		"healthiest":
			var best := -1
			for slot in open:
				if best < 0 or episode.contestants[slot].hp > episode.contestants[best].hp:
					best = slot
			if best >= 0:
				out.append(best)
		"other":
			for slot in open:
				if slot != first_slot:
					out.append(slot)
			if out.is_empty():
				out = open
		_:
			out = open
	return out


## Moves past any step that can't be done as things stand: its card isn't in
## the hand, can't be afforded, or has nobody to be played on.
func settle(episode: Episode) -> void:
	while not done() and not waiting(episode) and wants() == "play" and slots(episode).is_empty():
		index += 1


## The step on show has been done. `slot` is who a card was played on.
func advance(slot := -1) -> void:
	if wants() == "play" and first_slot < 0:
		first_slot = slot
	index += 1


## The step's words, with the night's names and numbers filled in.
func text(episode: Episode, target: int) -> String:
	var open := slots(episode)
	var first := episode.contestants[first_slot].display_name.to_upper() if first_slot >= 0 and first_slot < episode.contestants.size() else "THE FIRST ONE"
	return str(step().get("text", "")).format({
		"target": LiveBadge.format_count(target),
		"rooms": episode.rooms.size(),
		"first": first,
		"who": episode.contestants[open[0]].display_name.to_upper() if not open.is_empty() else "someone",
		"left": episode.airtime,
		"spent": Content.AIRTIME_PER_ROOM,
	})
