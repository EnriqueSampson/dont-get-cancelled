class_name Story
extends RefCounted

## The slow turn: what the people around the show say to the showrunner as
## their record grows. The System stays loyal to the numbers. The
## contestants start leaving notes. Dana at Desk 05 is the network's
## favourite; Wendell at Desk 02 keeps a second ledger.
##
## A beat is shown once, on the Network screen, the first time its "when"
## holds: "seasons" (seasons played), "trust" (all the trust ever earned)
## and "renewals" are minimums;
## "plugs" (plugs ever pulled) is a minimum too; "owns" is a Network node; "ending" is an ending reached. "grants" hands
## over a node for free. Beats are checked in order.

const BEATS: Array[Dictionary] = [
	{"id": "receipt", "when": {"seasons": 1}, "from": "A NOTE IN THE RECEIPTS", "title": "WE CAN SEE THE RED LIGHT", "text": "Whoever is watching the monitors: we can see the red light on the camera. When it blinks, we know you looked away. Some of us think that was a kindness.\n\n— the green room"},
	{"id": "favourite", "when": {"seasons": 2}, "from": "DANA, DESK 05", "title": "A TIP FROM THE TOP OF THE BOARD", "text": "Saw your numbers. Cute.\n\nHere's what nobody tells you in the first week: they are not people, they're inventory. Inventory doesn't write notes. If yours has started, you're overstocked."},
	{"id": "wendell", "when": {"trust": 3}, "from": "WENDELL, DESK 02", "title": "THE OTHER LEDGER", "text": "You sent some of them home alive. That gets noticed down the hall, by them and by me.\n\nThere's a second ledger in this building, kept in favours, not royalties. They call it trust. It buys things the Network doesn't sell. Look for the other tab.\n\nBurn this.", "grants": "contact"},
	{"id": "camera", "when": {"renewals": 1}, "from": "THE SYSTEM", "title": "A SMALL TOKEN", "text": "Renewed! The network is delighted, and so am I, to the extent that I am anything.\n\nAs a reward I have installed a camera above your desk. It is for morale.\n\nMine."},
	{"id": "hijack", "when": {"owns": "whisper"}, "from": "A VOICE ON CHANNEL 13", "title": "THIS LINE IS OURS", "text": "For a few seconds a night, this line is ours. The System thinks it's interference.\n\nKeep us breathing and we will make it worth your while. Kill us and we will remember that too.\n\nWatch the third room."},
	{"id": "plug", "when": {"plugs": 1}, "from": "THE SYSTEM", "title": "TECHNICAL DIFFICULTIES", "text": "Desk 03 lost power for eleven seconds last night. Facilities found nothing wrong with the wiring. Facilities found a switch under your desk that is not on their plans.\n\nI have logged it as a power cut. I log a great many things.\n\nThe audience saw eleven seconds of a test card. They did not enjoy it. Neither did I."},
	{"id": "suspicion", "when": {"trust": 12}, "from": "THE SYSTEM", "title": "AN ANOMALY IN YOUR METRICS", "text": "Your contestants like you. I ran the numbers twice.\n\nLiking is not a metric we sell. Correct it."},
	{"id": "signal", "when": {"owns": "signal"}, "from": "WENDELL, DESK 02", "title": "IT'S BUILT", "text": "One season where nobody dies on your watch, start to finish, and I can hold the doors.\n\nIt's on your list now: The Last Broadcast. It pays nothing. That's rather the point.\n\nDon't tell Dana."},
	{"id": "loyal", "when": {"owns": "head"}, "from": "THE TOP FLOOR", "title": "HEAD OF PROGRAMMING", "ending": "loyal", "text": "They give you the corner office and a wall of monitors with no faces on it, only graphs. The System reports to you now. It is very polite about it.\n\nDown the hall, somebody new has just sat down at Desk 03. You send them a note: \"They're inventory.\"\n\nYou almost believe it.\n\nThe Network continues. So can you."},
	{"id": "rebel", "when": {"ending": "rebel"}, "from": "CHANNEL 13", "title": "THE LAST BROADCAST", "text": "The fifth episode ends with five people standing and every door in the building open.\n\nThe feed stays live for eleven more minutes: an empty stage, a red light, and then a hand reaching up to cover the lens. The System's last line reads: \"Viewers: all of them.\"\n\nIn the morning Wendell's chair is empty. So is yours.\n\nThe Network always finds another showrunner. It might even be you."},
]

## What the contestants put on the System's line once they have it.
const HIJACK_LINES: Array[String] = [
	"WE COUNT THE RED LIGHTS. THERE ARE MORE OF US THAN OF THEM.",
	"THE SPONSOR'S NEPHEW IS NOBODY'S NEPHEW.",
	"DESK 02 KNOWS WHICH DOORS STICK.",
	"THE DOOR THAT ISN'T ON THE PLAN GOES OUTSIDE.",
	"YOU LOOKED AWAY LAST NIGHT. THANK YOU.",
	"THE SYSTEM CANNOT COUNT PAST A HUNDRED. ASK IT WHY.",
]

## What turns up written on the shop's receipts, by how much they trust you.
const SHOP_NOTES := {
	1: ["Someone has written on the back of the receipt: \"thank you for the bandage\".", "There's a doodle on the invoice. It's you, with a halo. The halo is crossed out, then drawn back in."],
	6: ["A note is folded into the change: \"We told the new ones you're the decent desk.\"", "On the receipt, in five different hands: \"still here\"."],
	14: ["The receipt just says: \"Soon.\"", "Someone has drawn a floor plan on the receipt. One of the doors isn't on yours."],
}


## The first beat that is due and hasn't been shown, or {}.
static func next_beat(profile: Profile) -> Dictionary:
	for beat in BEATS:
		if not profile.seen.has(str(beat["id"])) and _due(beat["when"], profile):
			return beat
	return {}


## Marks a beat as shown, with whatever it hands over or ends.
static func settle(beat: Dictionary, profile: Profile) -> void:
	profile.seen.append(str(beat["id"]))
	if beat.has("grants") and not profile.owns(str(beat["grants"])):
		profile.bought.append(str(beat["grants"]))
	if beat.has("ending") and not profile.endings.has(str(beat["ending"])):
		profile.endings.append(str(beat["ending"]))
	profile.save()


## A line for the contestants to put on the System's lower third, or "" if
## they haven't taken it yet.
static func hijack_line(profile: Profile, rng: RandomNumberGenerator) -> String:
	if not profile.seen.has("hijack"):
		return ""
	return HIJACK_LINES[rng.randi_range(0, HIJACK_LINES.size() - 1)]


## What's written on the shop's receipt this time, or "" for nothing.
static func shop_note(profile: Profile, season: Season, rng: RandomNumberGenerator) -> String:
	var notes: Array = []
	for threshold: int in SHOP_NOTES:
		if profile.trust_total + season.trust >= threshold:
			notes = SHOP_NOTES[threshold]
	if notes.is_empty() or rng.randf() > 0.5:
		return ""
	return str(notes[rng.randi_range(0, notes.size() - 1)])


## What a colleague has to say when you look down the hall at them:
## `who` is "dana" or "wendell".
static func colleague_line(who: String, profile: Profile) -> String:
	if who == "dana":
		if profile.endings.has("loyal"):
			return "\"Sir.\""
		if profile.renewals > 0:
			return "\"Renewed? Beginner's luck. I've had nine.\""
		return "\"New desk, same inventory.\"" if profile.seasons_played < 2 else "\"Still here? Huh.\""
	if profile.endings.has("rebel"):
		return ""
	if profile.owns("signal"):
		return "\"When you're ready. I'll hold the doors.\""
	if profile.owns("killswitch"):
		return "\"It's under the desk, left of your knee. Don't look down when you use it.\""
	if profile.owns(Network.RESISTANCE_ROOT):
		return "\"Don't look at me. Look at your monitors.\""
	return "\"Thirty-one years. Don't ask.\"" if profile.seasons_played > 0 else "\"Mind the third room.\""


## What the System says as a season starts, given your record, or "" to use
## one of its usual lines.
static func system_line(profile: Profile, rng: RandomNumberGenerator) -> String:
	if rng.randf() > 0.6:
		return ""
	if profile.endings.has("loyal"):
		return "Good morning, Head of Programming. The contestants have been told to be grateful."
	if profile.seasons_played == 0:
		return ""
	if profile.trust_total >= 12:
		return "A new season. I will be watching your contestants. And you. Mostly you."
	if profile.renewals > 0:
		return "Welcome back, my favourite showrunner. This quarter. Statistically."
	if profile.seasons_played >= 3:
		return "Season %d. The definition of insanity is doing the same show and expecting different ratings." % (profile.seasons_played + 1)
	return "They cancelled you, and yet here you are. I admire that. I have logged it as a risk."


static func _due(when: Dictionary, profile: Profile) -> bool:
	if profile.seasons_played < int(when.get("seasons", 0)) or profile.trust_total < int(when.get("trust", 0)) or profile.renewals < int(when.get("renewals", 0)) or profile.plugs_pulled < int(when.get("plugs", 0)):
		return false
	if when.has("owns") and not profile.owns(str(when["owns"])):
		return false
	return not when.has("ending") or profile.endings.has(str(when["ending"]))
