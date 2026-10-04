extends RefCounted

## The first day: Dot, the showrunner's producer, walks a new showrunner
## through their first episode, a mechanic at a time, as the episode comes
## to each. It is data (STEPS, NOTES) and the little it takes to keep a
## place in it. ShowFlow runs it: it shows each step on the coach panel
## (scripts/ui/panels/coach_overlay.gd), holds the desk to what the step
## asks for, and tells this when that has been done. Once the episode is
## over she has a word on the ratings page and the casting call (NOTES),
## and then she is gone for good.
##
## The episode it runs on is Season.first_day_season()'s first: the cast,
## the hand, the rooms and the corridor are fixed (Content.FIRST_DAY_*), so
## the cards and the people a step names are there, and the Lucky
## contestant's first dodge is certain.
##
## Loaded with `const Tutor := preload(...)`: it has no class_name, and
## `Orientation` is already one of Godot's own names.

## Who is talking. The look is a contestant's look (Wardrobe), drawn by
## WardrobeArt like anyone else's; the headset is hers alone.
const PRODUCER := {"name": "DOT", "role": "LEAD PRODUCER", "look": {
	"type": "anyone", "egg": "", "suit": 3, "skin": 1, "hair": 2, "cut": "bob", "beard": "", "hat": "headset", "hat_c": 0,
	"glasses": "round", "top": "shirt", "top_c": 4, "bottom": "trousers", "bottom_c": 1, "jacket": "cardigan", "jacket_c": 6,
	"extra": "lanyard", "extra_c": 2, "shoes": 0,
}}

## Each step: {text, wants, ...}.
##   "wants": what ends the step. "ok" is the button on the panel (labelled
##     "button"); "play" is the card "card" played on one of "on"; "next"
##     is the next-room button; "choice" is any answer in the corridor.
##   "on" (a "play" step): "healthiest" (whoever has the most HP), "lucky"
##     (someone Lucky), "other" (anyone but the first contestant hit) or
##     "any".
##   "follows": the step is about the "play" step before it, and is passed
##     over if that one was.
##   "where": where the step is said: at the "desk" (the default) or in
##     the "corridor", over whatever has stopped the group there.
##   "after" (at the desk): the step waits for this before it shows, and
##     the desk is free meanwhile: "room" (the group has walked into the
##     second room) or "last" (the last room).
##   "point": the monitor it is about, which gets a gold rim: "ratings",
##     "vitals" (all of them) or "defiant" (anyone with a grudge).
##   "if": the step is passed over unless this holds: "defiance" (somebody
##     alive has some).
## In a text, {target} is tonight's target, {first} the first contestant
## hit, {who} the one to hit now, {left} the airtime left, {spent} the
## airtime a room gives, {closeup} who the cameras have picked, {rule} the
## room's rule, {threat} what the room will do as they leave it, and
## {grudge} and {tier} the first contestant with defiance
## and what their monitor calls it.
const STEPS: Array[Dictionary] = [
	{"wants": "ok", "button": "GO ON", "point": "ratings", "text": "Welcome to your first day! I'm Dot, your producer. I'll get you through tonight's episode, and then I've got six other desks to mind.\n\nThe network wants {target} viewers tonight. The count is on the RATINGS monitor. Miss it and we're cancelled."},
	{"wants": "ok", "button": "GO ON", "point": "vitals", "text": "These three are yours: a monitor each. Hurting them is the show. Every point of damage is SPECTACLE, and it stays with them.\n\nThe gold number is what each one brings in if we stopped right now."},
	{"wants": "ok", "button": "GO ON", "point": "vitals", "text": "That number is their spectacle times how close to death they are at the end. Healthy is x1. Exactly 1 HP is x10, if they've had a real scare on the way; walk them there safely and it's x5.\n\nA dead one pays once, and badly. So: hurt them a lot, scare them properly, kill them never."},
	{"wants": "play", "card": "blade", "on": "healthiest", "text": "Let's make some television.\n\nClick SWINGING BLADE on your desk, then click {who}. They can take it."},
	{"wants": "ok", "button": "GO ON", "text": "Lovely! {first}'s gold number went up, and it won't come down.\n\nThe dots by AIRTIME are what you can spend in a room: {spent}. A card costs the dots in its corner, and they light up when you point at it. You've got {left} left. They refill in every room."},
	{"wants": "play", "card": "pit", "on": "lucky", "text": "Now {who}. See LUCKY under the name? That's a perk. Most contestants have one, and pointing at a monitor explains it.\n\nPlay PIT OF MILD REGRET on {who} and watch."},
	{"wants": "ok", "button": "GO ON", "follows": true, "text": "A miss! Lucky contestants dodge one hit in four, and the airtime is spent all the same. (I had props loosen that one, so you'd see it.)\n\nPerks change who you want to hit, and with what."},
	{"wants": "play", "card": "laser", "on": "any", "point": "vitals", "text": "Before you play a card, point at it and read the monitors: each says what the hit would do to them, and what it could leave them at. What that's worth is your call.\n\nPlay PRECISION LASER on whoever you think should have it."},
	{"wants": "next", "text": "That's this room spent. Press NEXT ROOM."},
	{"wants": "ok", "button": "GO ON", "after": "room", "text": "New room: full airtime, new cards. Every room has a rule, and a threat: what it does to someone as you leave. Both come up on the PROGRAMME monitor, and the threat stays on its victim's monitor. This one: {rule}\nIts threat: {threat}.\n\nPlan for it. Someone just above the threat is someone it lands at 1 HP."},
	{"wants": "ok", "button": "GO ON", "point": "defiant", "if": "defiance", "text": "See {tier} ● under {grudge}'s name? That's defiance: a grudge against the show. A small one is a sulk. Let it grow and it's sabotage, then a run for the door.\n\nWatching someone die feeds it. A heal card takes a point off. So does a bribe, after the show."},
	{"wants": "ok", "button": "TAKE THE DESK", "text": "From here it's your show. One tip: hurt everyone early, while they're healthy and it's safe. Save the careful work for the last room.\n\nI'll be right here. Pretend I'm not."},
	{"wants": "choice", "where": "corridor", "text": "The corridor. Now and then something is waiting between rooms, and you decide what the show does about it.\n\nNo wrong answers. Well. Some. Read what each one costs."},
	{"wants": "ok", "button": "UNDERSTOOD", "after": "last", "point": "vitals", "text": "Last room. The pyro goes off as you wrap: 1 to everyone. What they're at after that is what counts, so bring them to 2 and let it finish the job. A card that MIGHT kill pays a GASP if they live.\n\nGone too far? BANDAGE DRONE buys a little back."},
]

## What Dot says on the page after the episode, by part of it: the ratings,
## the ratings of a show that was cancelled, the casting call, and the
## choice of tonight's episode. ResultsOverlay shows them.
const NOTES := {
	"results": "And we're clear! Everything between episodes is on this one page, top to bottom. The writers pitch something free: a new card, or a fix for one you've got. Every viewer is budget, and tonight was a shop night, so the studio shop is open: it opens after one idea on the storyboard each week, and after A SMASH (double the target).",
	"cancelled": "Ah. Well. It happens to the best of us, and to most of the rest. The Network will have you back: every season you air earns royalties as reruns, and royalties buy you a better start.",
	"casting": "Survivors come back next week: better known, so their hits count for more, but not fully healed. Anyone with a grudge can be bribed down a point here: cheap the first time, dearer every time after. Empty chairs are filled from the stage door.",
	"routes": "Last thing, and then I'm off. You choose what kind of night it is: a harder one starts with viewers already watching, and it earns them. The green note marks the shop night. The line under the board is the season finale's rule, so you've three episodes to get ready for it. You don't need me any more.",
}

## His first day, in the One-Man Show: Dot again, the first time you play
## it. Same rules as STEPS. {intent} is what he means to do in this room.
const SOLO_STEPS: Array[Dictionary] = [
	{"wants": "ok", "button": "GO ON", "point": "vitals", "text": "Welcome to the One-Man Show. I'm Dot; I'm on this one too.\n\nOne contestant: him. Same man every season. The network wants {target} viewers tonight, and everything you play, you play on him."},
	{"wants": "ok", "button": "GO ON", "point": "vitals", "text": "Two meters. BODY is his health: exactly 1 HP when you wrap pays the most, as ever, and 0 is the end of him.\n\nNERVE is the second. Frights take it, and the lower it goes the more he's worth: x2.5 on his last nerve. Ride both edges and he's the best thing on television."},
	{"wants": "play", "card": "blade", "on": "any", "text": "Let's start. Click SWINGING BLADE. No aiming needed: there's only him."},
	{"wants": "play", "card": "jumpscare", "on": "any", "point": "vitals", "text": "Now a fright. JUMP SCARE takes nerve, not health, and the nerve it takes is spectacle too.\n\nPoint at a card first: his monitor says what it would do."},
	{"wants": "ok", "button": "GO ON", "point": "vitals", "text": "See what he's saying? He has a will of his own. In this room he means to be {intent}: his monitor says what that does, and most of it happens as he leaves the room.\n\nWork with it, or against it. Some cards change his mind."},
	{"wants": "ok", "button": "GO ON", "point": "vitals", "text": "What he wants depends on how he feels about you: his TRUST. Laughs at his expense, like PIE IN THE FACE, cost it. Kindness, like A PEP TALK, earns it.\n\nLow, he sulks, steals your cards and runs. High, he plays to the camera and dares you."},
	{"wants": "next", "text": "That's this room. Press NEXT ROOM. The room ahead is always on the plan, so you can see what's coming for him."},
	{"wants": "ok", "button": "GO ON", "after": "room", "text": "If a fright takes the last of his nerve, he reaches his breaking point. Usually he breaks: bolts, sobs, smashes the props. Now and then he rises to it, and that's the best television there is.\n\nThe preview tells you the odds before you play."},
	{"wants": "ok", "button": "GO ON", "point": "vitals", "text": "Click him, any time, for his FILE. What happens to him leaves QUIRKS, good and bad, and they stay with him.\n\nAnd when he dies, the network makes another one. He remembers a little more each time. Try not to find out tonight."},
	{"wants": "ok", "button": "TAKE THE DESK", "text": "Your show. Bring him in low on both meters, and alive.\n\nI'll be right here. Pretend I'm not."},
	{"wants": "ok", "button": "UNDERSTOOD", "after": "last", "point": "vitals", "text": "Last room. The pyro costs him 1 nerve as you wrap, and what he's at after that is what counts. Exactly 1 HP on his last nerve is the dream.\n\nGone too far? BANDAGE DRONE and A PEP TALK buy a little back."},
]
## What she says on the pages after his first episode.
const SOLO_NOTES := {
	"results": "And we're clear. Everything between episodes is on this one page. The writers pitch something free, and tonight was a shop night, so the shop is open: one idea on the storyboard each week is one. His trust and his nerve carry into next week; his health mostly comes back overnight.",
	"cancelled": "Ah. Well. The network will make another one of him, and another season. Every season you air earns royalties as reruns.",
	"routes": "Last thing. You choose what kind of night it is: a harder one starts with viewers already watching, and the green note marks the shop night. The line under the board is the finale's rule. You don't need me any more.",
}
## The profile's record that each first day has been had (Profile.seen).
const SEEN := "orientation"
const SOLO_SEEN := "solo_orientation"

var index := 0
## The contestant the first card was played on (a slot), or -1.
var first_slot := -1
## The first day being run: Dot's for the group (STEPS) or his (SOLO_STEPS).
var steps: Array[Dictionary] = STEPS
var notes: Dictionary = NOTES
var seen := SEEN


func _init(solo := false) -> void:
	if solo:
		steps = SOLO_STEPS
		notes = SOLO_NOTES
		seen = SOLO_SEEN


func done() -> bool:
	return index >= steps.size()


func step() -> Dictionary:
	return steps[index] if not done() else {}


## What ends the step on show: "ok", "play", "next", "choice", or "" when
## there is none.
func wants() -> String:
	return str(step().get("wants", ""))


## The card the step wants played ("" for any other kind of step).
func card() -> String:
	return str(step().get("card", ""))


func point() -> String:
	return str(step().get("point", ""))


func button() -> String:
	return str(step().get("button", ""))


## Where the step is said: "desk" or "corridor".
func where() -> String:
	return str(step().get("where", "desk"))


## Whether the step is still waiting for its moment. `place` is where the
## show is: "desk", "corridor", or anything else while neither is in
## front of the player.
func waiting(episode: Episode, place: String) -> bool:
	if where() != place:
		return true
	match str(step().get("after", "")):
		"room":
			return episode.room < 1
		"last":
			return not episode.is_last_room()
	return false


## Whether there is a step to show.
func showing(episode: Episode, place: String) -> bool:
	return not done() and not waiting(episode, place)


## Whether the desk is held to what the step asks for.
func holds(episode: Episode, place: String) -> bool:
	return place == "desk" and showing(episode, place)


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
		"lucky":
			for slot in open:
				if episode.contestants[slot].has_trait("lucky"):
					out.append(slot)
		"other":
			for slot in open:
				if slot != first_slot:
					out.append(slot)
			if out.is_empty():
				out = open
		_:
			out = open
	return out


## Moves past any step that can't be done as things stand: a card that
## isn't in the hand, can't be afforded or has nobody to be played on (and
## what follows from it), and a word about a corridor once there are no
## corridors left.
func settle(episode: Episode, place: String) -> void:
	while not done():
		if where() == "corridor" and place == "desk" and episode.is_last_room():
			index += 1
		elif place == "desk" and not waiting(episode, place) and str(step().get("if", "")) == "defiance" and _grudge(episode) == null:
			index += 1
		elif place == "desk" and not waiting(episode, place) and wants() == "play" and slots(episode).is_empty():
			index += 1
			while not done() and step().get("follows", false):
				index += 1
		else:
			return


## The first living contestant with a grudge, or null.
func _grudge(episode: Episode) -> Contestant:
	for contestant in episode.alive():
		if contestant.defiance > 0:
			return contestant
	return null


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
		"first": first,
		"who": episode.contestants[open[0]].display_name.to_upper() if not open.is_empty() else "someone",
		"left": episode.airtime,
		"spent": Content.AIRTIME_PER_ROOM,
		"closeup": episode.closeup.display_name.to_upper() if episode.closeup != null else "someone",
		"rule": str(episode.room_data()["text"]),
		"threat": episode.threat_text() if not episode.threat_text().is_empty() else "nothing at all, for once",
		"grudge": _grudge(episode).display_name.to_upper() if _grudge(episode) != null else "someone",
		"tier": str(Content.defiance_tier(_grudge(episode).defiance if _grudge(episode) != null else 1).get("name", "DEFIANCE")),
		"intent": str(episode.intent_data().get("name", "getting through it")).to_lower(),
	})
