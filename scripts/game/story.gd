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
## "plugs" (plugs ever pulled) is a minimum too; "owns" is a Network node;
## "watched" is a Channel 13 transmission already seen;
## "walk" is how the control room plays an ending out before its note
## (EndingWalk: you get up from the desk); "ending" is an ending reached. "grants" hands
## over a node for free. The One-Man Show's: "solo_memory" (he remembers
## it), "solo_deaths", "solo_seasons" and "solo_betrayals" (minimums), and
## "solo_ending" (one of his stories has ended that way). Beats are checked
## in order.

const BEATS: Array[Dictionary] = [
	{"id": "receipt", "when": {"seasons": 1}, "from": "A NOTE IN THE RECEIPTS", "title": "WE CAN SEE THE RED LIGHT", "text": "Whoever is watching the monitors: we can see the red light on the camera. When it blinks, we know you looked away. Some of us think that was a kindness.\n\n— the green room"},
	{"id": "favourite", "when": {"seasons": 2}, "from": "DANA, DESK 05", "title": "A TIP FROM THE TOP OF THE BOARD", "text": "Saw your numbers. Cute.\n\nHere's what nobody tells you in the first week: they are not people, they're inventory. Inventory doesn't write notes. If yours has started, you're overstocked."},
	{"id": "wendell", "when": {"trust": 3}, "from": "WENDELL, DESK 02", "title": "THE OTHER LEDGER", "text": "You sent some of them home alive. That gets noticed down the hall, by them and by me.\n\nThere's a second ledger in this building, kept in favours, not royalties. They call it trust. It buys things the Network doesn't sell. Look for the other tab.\n\nBurn this.", "grants": "contact"},
	{"id": "channel", "when": {"owns": "contact", "seasons": 2}, "from": "THE GREEN ROOM", "title": "ONE CHANNEL TOO MANY", "text": "The set behind your chair, the one with the reruns. It gets one more channel than it should.\n\nTurn around and click it. Nobody sells ads on Channel 13, so nobody upstairs ever looks at it.\n\nWe'll leave things there as you earn them."},
	{"id": "camera", "when": {"renewals": 1}, "from": "THE SYSTEM", "title": "A SMALL TOKEN", "text": "Renewed! The network is delighted, and so am I, to the extent that I am anything.\n\nAs a reward I have installed a camera above your desk. It is for morale.\n\nMine."},
	{"id": "hijack", "when": {"owns": "solidarity"}, "from": "A VOICE ON CHANNEL 13", "title": "THIS LINE IS OURS", "text": "For a few seconds a night, this line is ours. The System thinks it's interference.\n\nKeep us breathing and we will make it worth your while. Kill us and we will remember that too.\n\nWatch the third room."},
	{"id": "plug", "when": {"plugs": 1}, "from": "THE SYSTEM", "title": "TECHNICAL DIFFICULTIES", "text": "Desk 03 lost power for eleven seconds last night. Facilities found nothing wrong with the wiring. Facilities found a switch under your desk that is not on their plans.\n\nI have logged it as a power cut. I log a great many things.\n\nThe audience saw eleven seconds of a test card. They did not enjoy it. Neither did I."},
	{"id": "suspicion", "when": {"trust": 12}, "from": "THE SYSTEM", "title": "AN ANOMALY IN YOUR METRICS", "text": "Your contestants like you. I ran the numbers twice.\n\nLiking is not a metric we sell. Correct it."},
	{"id": "signal", "when": {"owns": "signal"}, "from": "WENDELL, DESK 02", "title": "IT'S BUILT", "text": "One season where nobody dies on your watch, start to finish, and I can hold the doors.\n\nIt's on your list now: The Last Broadcast. It pays nothing. That's rather the point.\n\nDon't tell Dana."},
	{"id": "loyal", "when": {"owns": "head"}, "from": "THE TOP FLOOR", "title": "HEAD OF PROGRAMMING", "ending": "loyal", "walk": "loyal", "text": "They give you the corner office and a wall of monitors with no faces on it, only graphs. The System reports to you now. It is very polite about it.\n\nDown the hall, somebody new has just sat down at Desk 03. You send them a note: \"They're inventory.\"\n\nYou almost believe it.\n\nThe Network continues. So can you."},
	# The One-Man Show: Wendell and Dana on him, and how his story ends.
	{"id": "solo_vat", "when": {"solo_deaths": 1}, "from": "WENDELL, DESK 02", "title": "THE TANK", "text": "I watched the tank open on the feed last night. They hose them down before the cameras come back.\n\nHe came out of it asking for a voice in the ceiling. I think he meant you.\n\n— W."},
	{"id": "solo_dana", "when": {"solo_seasons": 2}, "from": "DANA, DESK 05", "title": "ONE CONTESTANT", "text": "One contestant. One! Cheapest show in the building, and the network loves a margin.\n\nDon't get attached. The vat doesn't."},
	{"id": "solo_door", "when": {"solo_memory": "back_office"}, "from": "WENDELL, DESK 02", "title": "THE BACK OFFICE", "text": "I left him a note in the back office. If you're who I think you are, you won't make me regret it.\n\nThe files in there go back further than either of us."},
	{"id": "solo_report", "when": {"solo_betrayals": 1}, "from": "DANA, DESK 05", "title": "GOOD INSTINCT", "text": "Heard you reported your boy. Good instinct.\n\nUpstairs noticed. Upstairs always notices. Do it again and they'll start to think of you as management."},
	{"id": "solo_plan", "when": {"solo_memory": "the_plan"}, "from": "WENDELL, DESK 02", "title": "THE SWITCH", "text": "He asked me about the power. I told him the truth: the vat runs off the same breaker as the studio lights. Nobody upstairs has ever thought that through.\n\nWhen he goes for it, look away. That's all I ask.\n\n— W."},
	{"id": "solo_free", "when": {"solo_ending": "free"}, "from": "THE VAT ROOM", "title": "THE LIGHTS GO OUT", "text": "In the finale, on the way to the last room, the studio went dark. Facilities found the vat room's breaker thrown and nobody in the tank.\n\nThe feed came back eleven seconds later on an empty stage. He was never found. The paperwork says he was never cast.\n\nNext season the network casts someone new. They're sure it's their first time."},
	{"id": "solo_discontinued", "when": {"solo_ending": "discontinued"}, "from": "THE NETWORK", "title": "DISCONTINUED", "text": "Your contestant has been discontinued. The network thanks Desk 03 for its vigilance.\n\nThe vat has been drained and refilled. Next season the network casts someone new. They're sure it's their first time.\n\nDana sends a card. It says: \"Inventory.\""},
	{"id": "rebel", "when": {"ending": "rebel"}, "from": "CHANNEL 13", "title": "THE LAST BROADCAST", "walk": "rebel", "text": "The fifth episode ends with five people standing and every door in the building open.\n\nThe feed stays live for eleven more minutes: an empty stage, a red light, and then a hand reaching up to cover the lens. The System's last line reads: \"Viewers: all of them.\"\n\nIn the morning Wendell's chair is empty. So is yours.\n\nThe Network always finds another showrunner. It might even be you."},
]

## Channel 13: the channel the set in your corner shouldn't get. The
## contestants leave a transmission there each time you have earned one,
## in order, by the same "when" as a beat. Watching a new one gives
## TRANSMISSION_TRUST. With nothing new to see, the channel shows who you
## sent home alive (Profile.spared).
const CHANNEL: Array[Dictionary] = [
	{"id": "ratecard", "when": {}, "title": "THIS CHANNEL ISN'T ON THE RATE CARD", "text": "You found it. Good.\n\nThe System doesn't watch Channel 13 because nothing on it can be sold. That makes it the only quiet place in the building.\n\nWe'll put things here as you earn them. Not with royalties. With us."},
	{"id": "hundred", "when": {"trust": 6}, "title": "COUNT US", "text": "There are always exactly a hundred of us. Every season, a hundred.\n\nSome of us have been cast four times. Each time the paperwork says it's our first, and each time we're healed up and handed a number.\n\nWe remember. The forms don't."},
	{"id": "form", "when": {"seasons": 4, "watched": "hundred"}, "title": "THE WRONG FORM", "text": "Half the cast \"signed the wrong form\". Ask the System which form was the right one.\n\nIt won't say, because there isn't one. Nobody in here applied."},
	{"id": "ledger", "when": {"trust": 10}, "title": "THIRTY-ONE YEARS", "text": "This one's from Desk 02.\n\nThirty-one years, and I have never met a viewer. Not a letter, not a call, not a complaint. The numbers go up anyway, every night, to the nearest person.\n\nI stopped asking where they come from. I'd like you to start.\n\n— W."},
	{"id": "names", "when": {"trust": 14, "watched": "ledger"}, "title": "ASK IT FOR A NAME", "text": "Ask the System how many people watched last night and it gives you a number. Ask it for one of their names.\n\nWe did, through the vent in the green room. It talked about the weather.\n\nThere is no weather in here. Whatever the System is counting, it isn't an audience. Maybe it's us."},
	{"id": "door", "when": {"owns": "signal"}, "title": "THE DOOR THAT ISN'T ON THE PLAN", "text": "It goes outside. We've seen daylight under it.\n\nWendell has had the key for years and never used it: a door is no use with a hundred people still on the floor and a System counting them.\n\nOne season where nobody dies on your watch. Then everyone goes, at once, on air."},
	{"id": "office", "when": {"ending": "loyal"}, "title": "WE SAW THE PROMOTION", "text": "Congratulations on the corner office. The graphs must be lovely.\n\nThis channel stays on. It doesn't need a sponsor and it doesn't need you to believe in it.\n\nWe'll be here when you change your mind."},
	{"id": "after", "when": {"ending": "rebel"}, "title": "ALL OF THEM", "text": "The doors were open for eleven minutes before anyone upstairs noticed.\n\nThe System's last count was \"all of them\". It was the first true number it ever gave you: for eleven minutes, everybody was watching.\n\nThank you for the light. Leave the channel on."},
]
## What a transmission is worth the first time it is watched.
const TRANSMISSION_TRUST := 1

## What the contestants put on the System's line once they have it.
const HIJACK_LINES: Array[String] = [
	"WE COUNT THE RED LIGHTS. THERE ARE MORE OF US THAN OF THEM.",
	"THE SPONSOR'S NEPHEW IS NOBODY'S NEPHEW.",
	"DESK 02 KNOWS WHICH DOORS STICK.",
	"THE DOOR THAT ISN'T ON THE PLAN GOES OUTSIDE.",
	"YOU LOOKED AWAY LAST NIGHT. THANK YOU.",
	"THE SYSTEM CANNOT COUNT PAST A HUNDRED. ASK IT WHY.",
]

## Whether the set in your corner gets Channel 13 yet: once the green room
## has told you about it.
static func channel_open(profile: Profile) -> bool:
	return profile.seen.has("channel")


## The next transmission on Channel 13 that is due and hasn't been watched,
## or {} if there is nothing new.
static func next_transmission(profile: Profile) -> Dictionary:
	if not channel_open(profile):
		return {}
	for transmission in CHANNEL:
		if not profile.watched.has(str(transmission["id"])) and _due(transmission["when"], profile):
			return transmission
	return {}


## How many transmissions there are to find, and how many have been watched.
static func channel_progress(profile: Profile) -> Vector2i:
	return Vector2i(profile.watched.size(), CHANNEL.size())


## Marks a transmission as watched: the contestants trust you a little more
## for coming to look.
static func watch(transmission: Dictionary, profile: Profile) -> void:
	if profile.watched.has(str(transmission["id"])):
		return
	profile.watched.append(str(transmission["id"]))
	profile.trust += TRANSMISSION_TRUST
	profile.trust_total += TRANSMISSION_TRUST
	profile.save()


## What contestants say out loud on the stage, by what has just happened
## to them: walking into a room ("enter"), nothing in particular ("idle"),
## taking a hit ("hit"), being left at 1 HP ("brink"), surviving a hit that
## could have killed them ("gasp"), watching someone die ("witness"), being
## healed ("heal"), a hit missing ("dodge"), acting against the show
## ("defiant"). Short: they go in a speech bubble.
const BARKS := {
	"enter": ["Is that thing switched on?", "Nobody mentioned this room.", "Where's the exit, out of interest?", "Hello, Mum.", "I was told there'd be snacks.", "Ooh. Cameras.", "Smells like a lawsuit.", "Do we get a break?"],
	"idle": ["My agent said this was a quiz.", "Do we get paid in vouchers?", "Is it always this quiet before?", "I should have read the waiver.", "I think I left the oven on.", "Does my hair look all right?", "I'm sure it's fine.", "Who's winning?", "Can I phone a friend?", "Is there a toilet?"],
	"hit": ["Ow.", "OW.", "That's going in my review.", "I felt that.", "Not the face!", "Was that necessary?", "I'm fine. I'm fine.", "Who signed off on that?", "Mind the bib!"],
	"brink": ["I'd like to go home now.", "Tell my cat I love her.", "Is there a medic? Any medic?", "I can see the lights.", "Still here. Just.", "Help. Politely.", "One more and I'm writing in."],
	"gasp": ["Still here!", "Did you SEE that?", "I felt the wind off it.", "Put that in the highlights.", "Never in doubt.", "Ha! Missed. Mostly."],
	"witness": ["Oh no.", "Was that... allowed?", "They owed me a fiver.", "Somebody call somebody.", "I'm next, aren't I.", "We were just talking.", "Right. Okay. Right."],
	"heal": ["Oh, that's better.", "Is that free?", "Thanks. I think.", "What's in this?"],
	"dodge": ["Missed!", "Too slow.", "Whoa!", "Not today."],
	"defiant": ["I'm calling my agent.", "We want a union rep.", "I didn't sign up for this.", "Turn the cameras off.", "No. No more.", "Read clause nine. I have."],
}
## What each type of contestant (Content.TYPES) says to fill a silence.
const TYPE_BARKS := {
	"office": ["Per my last email...", "Can we take this offline?", "I have a four o'clock.", "Is this billable?"],
	"gym": ["Feel the burn.", "This counts as cardio.", "Hydrate, people.", "Form is everything."],
	"bingo": ["In my day this was a quiz.", "Speak up, dear.", "Is there tea?", "I've had worse at the dentist."],
	"showbiz": ["Is this my light?", "From the top?", "My good side, please.", "I'm available for panto."],
	"trades": ["That's not load-bearing.", "Who wired this?", "That'll want a permit.", "I'd have used bigger bolts."],
	"students": ["Is this on the exam?", "I've got a nine o'clock.", "Free pizza after, right?", "This is going in my dissertation."],
}
## What the rare arrivals (Wardrobe.EGGS) say to fill a silence.
const EGG_BARKS := {
	"cone": "It's a hat.", "crown": "One is not amused.", "tinfoil": "They're listening.", "propeller": "Where's my grown-up?",
	"bag": "You can't see me.", "crew": "I'm not meant to be in shot.", "mascot": "Stay fresh! Stay Splat!", "cinema": "When does the film start?",
	"ghost": "Boo.", "desk": "I used to push that button.", "tux": "Where is the gala?", "pirate": "Arr. Contractually.",
}
## What someone with a perk says instead, some of the time: {perk:
## {situation: [lines]}}.
const PERK_BARKS := {
	"pleader": {"brink": ["Please. Please. Please.", "I'll do anything. Adverts, even."]},
	"ham": {"gasp": ["And the crowd goes WILD.", "Thank you! I'm here all week!"], "hit": ["Did the camera get that?"]},
	"hothead": {"hit": ["RIGHT. That's IT.", "Who did that? WHO?"], "idle": ["What are you looking at?"]},
	"loyal": {"hit": ["Thank you, Network.", "Great note. Great note."], "idle": ["I love this show."]},
	"veteran": {"enter": ["Different floor plan last time.", "They've repainted."]},
	"stubborn": {"brink": ["Is that all you've got?", "I've had worse."]},
	"lucky": {"dodge": ["Every time.", "I don't know how I do it."]},
	"fainter": {"brink": ["I feel a bit..."]},
	"jumpy": {"idle": ["What was that?", "Did you hear that?"]},
	"dramatic": {"hit": ["I am SLAIN.", "Avenge me!"]},
}


## What a contestant says about `situation` (a key of BARKS): now and then
## a line of their perk's, their type's or, for a rare arrival, their own.
static func bark(situation: String, contestant: Contestant, rng: RandomNumberGenerator) -> String:
	var mine: Array = PERK_BARKS.get(contestant.perk, {}).get(situation, [])
	if not mine.is_empty() and rng.randf() < 0.45:
		return str(mine[rng.randi_range(0, mine.size() - 1)])
	if situation == "idle" or situation == "enter":
		var egg := str(contestant.look.get("egg", ""))
		if EGG_BARKS.has(egg) and rng.randf() < 0.6:
			return str(EGG_BARKS[egg])
		var typed: Array = TYPE_BARKS.get(str(contestant.look.get("type", "")), [])
		if situation == "idle" and not typed.is_empty() and rng.randf() < 0.5:
			return str(typed[rng.randi_range(0, typed.size() - 1)])
	var lines: Array = BARKS.get(situation, [])
	return str(lines[rng.randi_range(0, lines.size() - 1)]) if not lines.is_empty() else ""


## What's written on the shop's receipts, by how much they trust you.
const SHOP_NOTES := {
	1: ["Someone has written on the back of the receipt: \"thank you for the bandage\".", "There's a doodle on the invoice. It's you, with a halo. The halo is crossed out, then drawn back in."],
	6: ["A note is folded into the change: \"We told the new ones you're the decent desk.\"", "Five people have written the same two words on the receipt, each in their own handwriting: \"still here\"."],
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


## What a showrunner says once their desk has been cancelled, slumped over it
## for the rest of the season: tired, funny, or a little ominous. By who
## they are ("wendell", "dana" or "anyone"), and for Wendell a second set once
## the resistance has found you.
const CANCELLED_LINES := {
	"wendell": [
		"\"Thirty-two years next season. They always renew the old ones. Eventually.\"",
		"\"Don't wake me for the finale. Wake me for the one after.\"",
		"\"I've been cancelled before. The first time, nobody else came back.\"",
		"\"Third room. Always the third room. I'll tell you why next season.\"",
	],
	"wendell_resistance": [
		"\"Cancelled is quieter. You can hear the building think.\"",
		"\"Check under your desk sometime. Not tonight.\"",
		"\"Keep the trust you've got. You'll want it more than royalties.\"",
	],
	"dana": [
		"\"This is a strategic pause.\"",
		"\"Next season I'm bringing five chairs and a tighter edit. Write that down.\"",
		"\"I had all of them at 1 HP. The audience didn't even blink.\"",
		"\"Do you hear the System hum when it's disappointed? I can, now.\"",
	],
	"anyone": [
		"\"Next season. Next season for sure.\"",
		"\"I'm not crying. The monitor's just very bright.\"",
		"\"They let me keep the chair. That's something.\"",
		"\"Has anyone seen my contestants? I had five this morning.\"",
		"\"Don't trust the finale. It's never the finale they tell you.\"",
		"\"Someone's been broadcasting on Channel 13. Not me. Someone.\"",
		"\"Budget meeting at nine. Nobody comes back from the budget meeting.\"",
		"\"I'm drafting a pitch. So far it's mostly me, asleep.\"",
		"\"Do the contestants go home, after? Nobody ever says.\"",
		"\"The board blinked my name twice before it went grey. I don't like that.\"",
		"\"Tell the network I'll do a cooking segment. I'll do anything.\"",
		"\"I heard the top floor's chair is always empty. I heard that's on purpose.\"",
	],
}


## A cancelled showrunner's line: `who` is "wendell", "dana" or anyone else,
## `pick` any number that stays the same for that desk all season.
static func cancelled_line(who: String, profile: Profile, pick: int) -> String:
	var key := who if CANCELLED_LINES.has(who) else "anyone"
	if who == "wendell" and profile != null and profile.owns(Network.RESISTANCE_ROOT) and pick % 2 == 0:
		key = "wendell_resistance"
	var lines: Array = CANCELLED_LINES[key]
	return str(lines[absi(pick) % lines.size()])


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
	if when.has("watched") and not profile.watched.has(str(when["watched"])):
		return false
	var record := profile.solo
	if when.has("solo_memory") and not (record.get("memories", []) as Array).has(str(when["solo_memory"])):
		return false
	if int(record.get("deaths", 0)) < int(when.get("solo_deaths", 0)) or int(record.get("seasons", 0)) < int(when.get("solo_seasons", 0)):
		return false
	if int((record.get("counts", {}) as Dictionary).get("betrayals", 0)) < int(when.get("solo_betrayals", 0)):
		return false
	if when.has("solo_ending") and not profile.solo_endings.any(func(entry: Dictionary) -> bool: return str(entry["ending"]) == str(when["solo_ending"])):
		return false
	return not when.has("ending") or profile.endings.has(str(when["ending"]))
