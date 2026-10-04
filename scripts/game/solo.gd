extends RefCounted

## The One-Man Show: a prototype format (Network.FORMATS["oneman"]) to find
## out whether one contestant is a better game than a group. It is data only;
## Episode and Season read it when the season's format is FORMAT.
##
## One man, the same every season: contestant 47. You play him on two meters,
## his body (health: exactly 1 HP is the jackpot, as ever) and his nerve
## (frights take it; at 0 he panics and does something of his own). The edge
## of each pays: see NERVE_EDGE. He has a will: each room he means to do
## something (INTENTS), shown before it happens, and how he feels about you
## (his trust, -5 to 5) decides what. When he dies, the network makes
## another one, and he remembers a little more (MEMORIES), which opens new
## parts of the game. Once he remembers the vat, he can talk to you between
## rooms (TALKS), and the audience hears every word.
##
## No class_name: reach it as Content.Solo.

const FORMAT := "oneman"
const NAME := "Eli Marsh"
const QUIRK := "Contestant 47. Sure it's his first time."
const MAX_HP := 24
const MAX_NERVE := 10
## Nerve a panic leaves him with, and the share of what he lost that a night's
## sleep gives back between episodes.
const PANIC_NERVE := 4
const NERVE_BETWEEN := 0.5
## What his payout is multiplied by with this little nerve left (and alive).
const NERVE_EDGE := {1: 2.5, 2: 1.6, 3: 1.25}
## Spectacle per point of nerve a fright takes (a point of damage earns 1).
const FRIGHT_SPECTACLE := 0.8
## A panic's breakdown earns this much spectacle.
const BREAKDOWN_SPECTACLE := 8.0
const TRUST_MIN := -5
const TRUST_MAX := 5
## Trust he loses when you stop him running.
const CAUGHT_TRUST := 1
## A season's targets against the standard season's for a group of five.
const TARGET_SCALE := 0.45
## What he looks like out of the vat: the default, a plain blue shirt and
## black hair (Wardrobe ids and WardrobeArt colour indexes). What he wears
## is meant to change with upgrades and the story (Season.solo_record's
## "look", laid over this), not with the dice.
const LOOK := {"type": "anyone", "egg": "", "suit": 6, "skin": 1, "hair": 5, "cut": "flat", "beard": "", "hat": "", "hat_c": 0, "glasses": "", "top": "tee", "top_c": 0, "bottom": "trousers", "bottom_c": 2, "jacket": "", "jacket_c": 0, "extra": "", "extra_c": 0, "shoes": 2}

## What a season of his starts with.
const STARTING_DECK: Array[String] = ["blade", "blade", "pit", "laser", "jumpscare", "jumpscare", "vent", "peptalk", "pie", "bandage"]
## The standard cards that also make sense with one man (the rest of his
## pool is the cards marked "solo" in Content.CARDS).
const SHARED_CARDS: Array[String] = ["blade", "pit", "laser", "frost", "bandage", "guilt", "finisher", "medic", "adrenaline", "mimic", "wrecking", "salt", "razor", "coin", "dice", "shave"]

## His intents: {name, text, and when he picks it}. "enter" effects happen as
## the room opens, "leave" effects as he walks out of it (Episode._resolve_will).
## "weight" is how likely it is among those he could pick, given his nerve,
## health share and trust ("nerve_at_most", "hp_share_at_most",
## "trust_at_least", "trust_at_most").
const INTENTS := {
	"none": {"name": "GETTING THROUGH IT", "text": "Head down, one foot in front of the other.", "weight": 1},
	"steel": {"name": "STEELING HIMSELF", "text": "+3 nerve when he leaves this room.", "weight": 2, "nerve_at_most": 6, "trust_at_least": 0},
	"showoff": {"name": "PLAYING TO THE CAMERA", "text": "Everything he earns this room counts +50%.", "weight": 2, "trust_at_least": 1},
	"freeze": {"name": "FREEZING UP", "text": "-2 nerve when he leaves this room, unless you settle him first.", "weight": 2, "nerve_at_most": 4},
	"patch": {"name": "PATCHING HIMSELF UP", "text": "+4 HP when he leaves this room, unless you hurt him again first.", "weight": 2, "hp_share_at_most": 0.4},
	"talk": {"name": "WANTS A WORD", "text": "Leave him unhurt this room and he'll trust you more (+1). Hurt him and he won't (-1).", "weight": 1, "trust_at_least": 1},
	"dare": {"name": "DARES YOU", "text": "Play something that could kill him this room and he's yours (+2 trust). Don't, and he's disappointed (-1).", "weight": 2, "trust_at_least": 2},
	"sulk": {"name": "WON'T LOOK AT THE CAMERA", "text": "Everything he earns this room counts half, until something wins him back (a card that raises his trust).", "weight": 2, "trust_at_most": -1},
	"pocket": {"name": "POCKETING YOUR PROPS", "text": "He takes a card from your hand when he leaves this room.", "weight": 2, "trust_at_most": -2},
	"run": {"name": "MAKING A RUN FOR IT", "text": "Unless something hurts him this room, he gets out of the episode.", "weight": 3, "trust_at_most": -3},
}

## What he says as a room opens, for each intent.
const INTENT_LINES := {
	"none": "Just get through it. Just get through it.",
	"steel": "Okay. Okay. I can do this.",
	"showoff": "Is this thing on? Hi, Mum!",
	"freeze": "I can't. I can't move.",
	"patch": "Hang on. I'm bleeding. Hang on.",
	"talk": "Are you there? Can we talk?",
	"dare": "Go on, then. Do your worst.",
	"sulk": "I'm not doing this for you any more.",
	"pocket": "What's this? Mine now.",
	"run": "That door. That door's open.",
}

## The rooms' rules as they read with one man in them (Episode.room_data):
## the same rules, minus the ones that are about a group.
const ROOM_TEXT := {
	"green": "No rule here.",
	"splash": "He enters wet: his next shock hit is doubled.",
	"dark": "Pitch black: he's terrified (hits roll lowest or highest only), and it costs him 1 nerve on the way in.",
	"boiler": "He takes 1 damage on the way in.",
	"infirmary": "He heals 2 on the way in.",
	"confessional": "He's in the spotlight: his hits count double.",
	"locker": "He enters chilled: his next hit deals +2.",
	"ballpit": "A ball pit. Nothing in here can hurt him. He doesn't believe it.",
	"chapel": "Deaths here pay double.",
	"kitchen": "He enters wet and chilled: his next hit deals +1, and the next shock hit is doubled.",
	"gantry": "He's in the spotlight: his hits count double.",
	"press": "The press is in. They'd love a quote.",
}
## Nerve a room that terrifies him on the way in costs him.
const DARK_NERVE := 1

## The desks either side of yours, watching him with you: Wendell (Desk 02),
## who is on the contestants' side, and Dana (Desk 05), who is on the
## network's. What each says depends on how he is (Episode.desk_mood).
const DESKS := {
	"wendell": {"name": "WENDELL, DESK 02", "lines": {
		"calm": "Nice lad. Try not to break him, would you.",
		"hurt": "He's bleeding on my monitor. Ease off a little.",
		"edge": "He's shaking. Give him a minute.",
		"brink": "One more and he's gone. Is it worth it?",
		"trusts": "He listens to you. Don't waste that.",
		"wary": "He's stopped looking at your camera. I don't blame him.",
		"back": "He doesn't know he's done this before. I'm not going to tell him.",
	}},
	"dana": {"name": "DANA, DESK 05", "lines": {
		"calm": "Fresh meat. Lucky you.",
		"hurt": "That's a lot of red. Ratings love red.",
		"edge": "He's about to crack. That's the money shot.",
		"brink": "Hold him right there. Right there.",
		"trusts": "He trusts you. Use it.",
		"wary": "Lost him, have you? Mine never get a say.",
		"back": "Same face as last week. Cheaper than casting.",
	}},
}

## What he does when his nerve runs out, one at random.
const PANICS := {
	"bolt": {"name": "HE BOLTS", "text": "He runs for the far door. This room is over: your airtime is gone."},
	"sob": {"name": "HE BREAKS DOWN", "text": "He sobs into the camera. The audience can't look away (+%d spectacle), and he won't forgive you for it (trust -1)."},
	"lash": {"name": "HE LASHES OUT", "text": "He smashes the props: two cards are torn out of your hand."},
	"freeze": {"name": "HE CURLS UP", "text": "He curls up in a corner. Nothing reaches him for the rest of the room."},
}

## What he remembers, for good, and what it opens: {name, text, and what
## earns it}. Season.end_episode and the talks give them.
const MEMORIES := {
	"vat": {"name": "THE VAT", "text": "He woke up wet, in the dark, in a tank with his number on it. He remembers dying, and he remembers your voice. From now on he can talk to you once an episode, between two rooms. The audience hears all of it."},
	"back_office": {"name": "THE BACK OFFICE", "text": "Behind the set in the second room there's an office with his face in the files, and a workbench where the props are made. From now on the shop can stitch two of your cards into one."},
	"your_voice": {"name": "YOUR VOICE", "text": "He knows your voice now, and he'll do things because you asked. Dare Him is in the shop from now on."},
	"the_number": {"name": "THE NUMBER", "text": "The number on his wrist goes up by one every time. He has seen worse than anything in the next room: +2 nerve for good."},
	"loading_bay": {"name": "THE LOADING BAY", "text": "There's a loading bay behind the last room. In the next finale he'll make a run for it on the way to the last room. Let him go and the finale is lost; stop him and he'll know you did."},
	"outside": {"name": "OUTSIDE", "text": "He got out. There was a car park, and rain, and then there was the vat again. But for eleven minutes he was outside, and he knows you let him go."},
}
## Trust he has to reach for YOUR VOICE, if no talk has given it first.
const VOICE_TRUST := 4

## What he says in the corridor, in order: the first whose "needs" are met
## and that hasn't been had is the one each episode, and "chat" when none is
## left. "needs" lists memories he must have, talks already had ("talk:id")
## and "trust:N" for trust of at least N. Each is an encounter: {name, text,
## options}, with option effects "trust", "nerve", "viewers", "budget" and
## "memory".
const TALKS := {
	"first_words": {"needs": ["vat"], "name": "HE CAN HEAR YOU", "text": "\"You. The voice in the ceiling. You were there last time.\" He looks straight down the lens. \"Wasn't I dead?\"", "options": [
		{"label": "TELL HIM THE TRUTH", "text": "\"You were. They made another one.\" Trust +2. Nerve -3. The audience heard every word: +20,000 viewers.", "his_trust": 2, "nerve": -3, "viewers": 20000},
		{"label": "LIE TO HIM", "text": "\"Bad dream. Keep moving.\" Nerve +2. Trust -1.", "nerve": 2, "his_trust": -1},
		{"label": "PLAY IT UP", "text": "\"How did it feel? Tell the folks at home.\" +40,000 viewers. Trust -2.", "viewers": 40000, "his_trust": -2},
	]},
	"the_door": {"needs": ["talk:first_words"], "name": "THE DOOR", "text": "\"There's a door behind the set in the second room. It isn't on the map. It isn't on anything.\" He's whispering. \"Should I try it?\"", "options": [
		{"label": "SEND HIM THROUGH", "text": "He finds the back office. Nerve -2. Trust +1.", "nerve": -2, "his_trust": 1, "memory": "back_office"},
		{"label": "NOT TONIGHT", "text": "\"Not with the cameras on.\" Nerve +1.", "nerve": 1},
		{"label": "REPORT IT", "text": "The network sends a man with a padlock, and a thank-you: +$30. Trust -3.", "budget": 30, "his_trust": -3},
	]},
	"your_name": {"needs": ["talk:first_words", "trust:2"], "name": "WHAT DO I CALL YOU", "text": "\"I've been calling you 'the ceiling'. What's your name?\"", "options": [
		{"label": "TELL HIM", "text": "He says it back, quietly, like it matters. Trust +2. He'll know your voice from now on.", "his_trust": 2, "memory": "your_voice"},
		{"label": "THE SHOWRUNNER", "text": "\"Showrunner, then.\" He doesn't push.", "nerve": 1},
		{"label": "NOBODY", "text": "\"Right.\" Trust -1. Nerve -1.", "his_trust": -1, "nerve": -1},
	]},
	"wrist": {"needs": ["vat", "talk:first_words", "deaths:2"], "name": "THE NUMBER ON HIS WRIST", "text": "He holds his wrist up to the camera. \"It says 0047. Yesterday it said 0046. Didn't it?\"", "options": [
		{"label": "IT DID", "text": "He goes very quiet, then very calm. Trust +1. Nerve -2, but +2 for good.", "his_trust": 1, "nerve": -2, "memory": "the_number"},
		{"label": "YOU'RE TIRED", "text": "\"Yeah. Tired.\" Nerve +2. Trust -1.", "nerve": 2, "his_trust": -1},
		{"label": "SHOW THE AUDIENCE", "text": "Close-up on the wrist. +30,000 viewers. Trust -2.", "viewers": 30000, "his_trust": -2},
	]},
	"loading_bay": {"needs": ["back_office", "your_voice"], "name": "THE LOADING BAY", "text": "\"The files in that office have a floor plan. There's a loading bay behind the last room.\" A long pause. \"If I make a run for it in the finale, will you look away?\"", "options": [
		{"label": "I'LL LOOK AWAY", "text": "\"Thank you.\" Trust +2. He'll run in the next finale.", "his_trust": 2, "memory": "loading_bay"},
		{"label": "DON'T", "text": "\"They'll only make another one of you.\" Nerve -2.", "nerve": -2},
		{"label": "I'LL STOP YOU", "text": "He nods, like he expected it. Trust -3.", "his_trust": -3},
	]},
	"chat": {"needs": ["vat"], "name": "A WORD IN HIS EAR", "text": "\"Talk to me. Anything. It's quiet in these corridors.\"", "options": [
		{"label": "TELL HIM A JOKE", "text": "It's not a good joke. He laughs anyway. Nerve +2. Trust +1.", "nerve": 2, "his_trust": 1},
		{"label": "TELL HIM TO FOCUS", "text": "\"Eyes front.\" Nerve +1.", "nerve": 1},
		{"label": "TEASE HIM FOR THE CAMERA", "text": "+15,000 viewers. Trust -1.", "viewers": 15000, "his_trust": -1},
	]},
}
## The corridor (the room he is leaving) where the talk happens.
const TALK_CORRIDOR := 1


## The talk he has for you, given his record ({memories, talks, deaths}) and
## trust, or "" if he can't talk to you yet.
static func next_talk(record: Dictionary, trust: int) -> String:
	for talk_id: String in TALKS:
		if talk_id == "chat" or (record.get("talks", []) as Array).has(talk_id):
			continue
		if _met(TALKS[talk_id]["needs"], record, trust):
			return talk_id
	return "chat" if _met(TALKS["chat"]["needs"], record, trust) else ""


static func _met(needs: Array, record: Dictionary, trust: int) -> bool:
	for need: String in needs:
		if need.begins_with("talk:"):
			if not (record.get("talks", []) as Array).has(need.substr(5)):
				return false
		elif need.begins_with("trust:"):
			if trust < int(need.substr(6)):
				return false
		elif need.begins_with("deaths:"):
			if int(record.get("deaths", 0)) < int(need.substr(7)):
				return false
		elif not (record.get("memories", []) as Array).has(need):
			return false
	return true


## His payout multiplier for having `nerve` left.
static func nerve_edge(nerve: int) -> float:
	return float(NERVE_EDGE.get(nerve, 1.0)) if nerve > 0 else 1.0
