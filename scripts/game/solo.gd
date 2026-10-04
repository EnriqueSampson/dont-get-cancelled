extends RefCounted

## The One-Man Show: a prototype format (Network.FORMATS["oneman"]) to find
## out whether one contestant is a better game than a group. It is data only;
## Episode and Season read it when the season's format is FORMAT.
##
## One man, the same every season: contestant 47. You play him on two meters,
## his body (health: exactly 1 HP is the jackpot, as ever) and his nerve
## (frights take it; at 0 he reaches his breaking point: he breaks, or now
## and then he rises to it). The edge
## of each pays: see NERVE_EDGE. He has a will: each room he means to do
## something (INTENTS), shown before it happens, and how he feels about you
## (his trust, -5 to 5) decides what. When he dies, the network makes
## another one, and he remembers a little more (MEMORIES), which opens new
## parts of the game. Once he remembers the vat, he can talk to you between
## rooms (TALKS), and the audience hears every word. What happens to him also
## leaves quirks (QUIRKS), good and bad, that outlast seasons and mostly
## outlast clones. docs/ONE_MAN_SHOW.md is the design.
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
## What a near miss pays in his show against a group's: the whole audience
## is watching one man, and a death costs the whole episode.
const GASP_SCALE := 1.5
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

## What only makes sense with a group, kept out of his seasons: sponsors
## that pay for hit-everyone cards, unrest, defiance, mutinies or the
## audience's favourite, and demands to hurt everyone or avoid a mutiny.
const GROUP_ONLY_SPONSORS: Array[String] = ["megaphone", "riot", "goodcop", "ppv", "tabloid"]
const GROUP_ONLY_DEMANDS: Array[String] = ["everyone", "calm"]
## What he can wear over the default (LOOK): {name, look (Wardrobe ids
## and colours laid over his), and where it comes from: "memory" (it comes
## with remembering that), "price" (the shop sells it, in a season of his)
## or "node" (a Network node gives it)}. A piece takes the parts of him its
## look names; putting it on takes off whatever else was there. At
## REFUSE_TRUST or lower he won't change for you.
const WARDROBE := {
	"labcoat": {"name": "a lab coat from the vat room", "look": {"jacket": "labcoat", "jacket_c": 3}, "memory": "vat"},
	"lanyard": {"name": "a back-office lanyard", "look": {"extra": "lanyard", "extra_c": 2}, "memory": "back_office"},
	"headset": {"name": "a headset, to hear you better", "look": {"hat": "headset", "hat_c": 2}, "memory": "your_voice"},
	"sweatbands": {"name": "wristbands over the number", "look": {"extra": "sweatbands", "extra_c": 4}, "memory": "the_number"},
	"hivis": {"name": "a hi-vis jacket from the loading bay", "look": {"jacket": "hivis", "jacket_c": 7}, "memory": "outside"},
	"cap": {"name": "a baseball cap", "look": {"hat": "cap", "hat_c": 4}, "price": 15},
	"shades": {"name": "sunglasses", "look": {"glasses": "sunglasses"}, "price": 20},
	"cardigan": {"name": "a cardigan", "look": {"jacket": "cardigan", "jacket_c": 6}, "price": 20},
	"bowtie": {"name": "a bow tie", "look": {"extra": "bowtie", "extra_c": 4}, "price": 15},
	"stripes": {"name": "a striped shirt", "look": {"top": "stripes", "top_c": 4}, "price": 20},
	"tophat": {"name": "a top hat", "look": {"hat": "tophat", "hat_c": 2}, "price": 35},
	"suit": {"name": "a suit and tie", "look": {"top": "suit", "top_c": 2, "extra": "tie", "extra_c": 4}, "node": "costumes"},
	"chef": {"name": "chef's whites", "look": {"hat": "chef", "jacket": "apron", "jacket_c": 3}, "node": "costumes"},
}
const REFUSE_TRUST := -2

## The number on his bib (the first of him).
const NUMBER := 47
## Who he is, and who comes after him: when his story ends (ENDINGS) the
## network casts the next one, and the show goes on. Each is
## {number, name, quirk}; Season.solo_record["contestant"] is the index.
const CONTESTANTS: Array[Dictionary] = [
	{"number": 47, "name": "Eli Marsh", "quirk": "Contestant 47. Sure it's his first time."},
	{"number": 48, "name": "Theo Vance", "quirk": "Contestant 48. Someone else's jumpsuit."},
	{"number": 49, "name": "Rudy Okafor", "quirk": "Contestant 49. Asks a lot of questions."},
	{"number": 50, "name": "Mal Ferris", "quirk": "Contestant 50. Already looking for the door."},
]
## How his story can end: "free" (he cut the vat's power) or
## "discontinued" (betrayed BETRAYALS times, the network retires him).
const BETRAYALS := 3
const ENDINGS := {
	"free": {"title": "THE LIGHTS GO OUT", "text": "In the finale, on the way to the last room, the studio went dark. Facilities found the vat room's breaker thrown and nobody in the tank.\n\nThe feed came back eleven seconds later on an empty stage. Contestant %d was never found. The paperwork says he was never cast.\n\nNext season the network casts someone new. They're sure it's their first time."},
	"discontinued": {"title": "DISCONTINUED", "text": "Contestant %d has been discontinued. The network thanks Desk 03 for its vigilance; a bonus is on its way.\n\nThe vat has been drained and refilled. Next season the network casts someone new. They're sure it's their first time.\n\nDana sends a card. It says: \"Inventory.\""},
}

## His first day (ShowFlow's tutorial for the One-Man Show): the hand the
## first episode opens with, so the cards Dot names are there.
const FIRST_DAY_HAND: Array[String] = ["blade", "jumpscare", "pie", "peptalk", "vent"]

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
	# The end of his story: never picked by chance (Episode._choose_intent).
	"cut": {"name": "GOING FOR THE POWER", "text": "Leave him unhurt this room and he cuts the vat's power on the way out. There'll be no more of him.", "weight": 0},
	"hide": {"name": "HIDING", "text": "The next hit on him this room is blocked.", "weight": 2, "nerve_at_most": 3},
	"bargain": {"name": "WANTS A DEAL", "text": "Be kind to him this room (a card that earns trust) and he'll play along: everything he earns here counts double after it.", "weight": 2, "trust_at_least": -1, "trust_at_most": 2},
	# Rooms he has his own ideas about ("room": only there, and likely).
	"pray": {"name": "PRAYING", "text": "Leave him unhurt this room and he finds +3 nerve.", "weight": 4, "room": "chapel"},
	"snack": {"name": "RAIDING THE FRIDGE", "text": "Leave him unhurt this room and he eats: +3 HP.", "weight": 4, "room": "kitchen"},
	"wave": {"name": "WAVING TO THE GALLERY", "text": "The audience is right there: everything he earns this room counts +25%.", "weight": 4, "room": "gallery", "trust_at_least": 0},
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
	"cut": "Lights out. Don't stop me.",
	"hide": "If I stay very still...",
	"bargain": "I'll play along. If you make it worth my while.",
	"pray": "I don't even believe in anything. Just in case.",
	"snack": "Is that a fridge? Is anyone using that fridge?",
	"wave": "Hi! Hello! Hi, everyone!",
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

## At this trust or lower you can't read him: his monitor shows a hunch (his
## intent and one he might have had instead) rather than the intent.
const HUNCH_TRUST := -1
## The chance a fright that doesn't break him changes his mind.
const MIND_CHANGE := 0.2

## His breaking point: when a fright takes the last of his nerve he rises to
## it with this chance, plus RISE_PER_TRUST for each point of trust above 0
## and what his quirks add (QUIRKS' "rise"), within RISE_LIMITS. Otherwise
## he breaks. Either way, QUIRK_CHANCE that it leaves a quirk that fits.
const RISE_BASE := 0.25
const RISE_PER_TRUST := 0.05
const RISE_LIMITS := Vector2(0.05, 0.9)
const QUIRK_CHANCE := 1.0 / 3.0
## What he does when he rises to it, one at random.
const RISES := {
	"stand": {"name": "HE STANDS HIS GROUND", "text": "His nerve comes back in full, and everything he earns this room counts double."},
	"gallery": {"name": "HE PLAYS TO THE GALLERY", "text": "The crowd goes wild: buzz +25%."},
	"lucky": {"name": "HE GETS LUCKY", "text": "The next hit that would kill him leaves him at 1 HP instead."},
	"charge": {"name": "HE TAKES CHARGE", "text": "+1 airtime this room."},
}
const GALLERY_BUZZ := 0.25

## What he does when he breaks, one at random.
const BREAKS := {
	"bolt": {"name": "HE BOLTS", "text": "He runs for the far door. This room is over: your airtime is gone."},
	"sob": {"name": "HE BREAKS DOWN", "text": "He sobs into the camera. The audience can't look away (+%d spectacle), and he won't forgive you for it (trust -1)."},
	"lash": {"name": "HE LASHES OUT", "text": "He smashes the props: two cards are torn out of your hand."},
	"freeze": {"name": "HE CURLS UP", "text": "He curls up in a corner. Nothing reaches him for the rest of the room."},
}

## His quirks: {name, text, good, how (what earned it, for his file), and
## what it does}. Season._grant_quirks and Episode give them; Episode.has_quirk
## asks. He holds QUIRK_LIMIT good and QUIRK_LIMIT bad at once: a new one
## past that replaces the oldest of its kind. Alive at the end of a season he
## keeps them all; when he dies at least one goes, good ones more readily
## (QUIRK_LOSS). "cancels" is a bad quirk a good one ends.
const QUIRK_LIMIT := 3
const QUIRK_LOSS := {"good": 0.5, "bad": 0.25}
const QUIRKS := {
	"afraid_dark": {"name": "AFRAID OF THE DARK", "good": false, "text": "-1 more nerve entering a dark room.", "how": "Broke in the dark"},
	"flinch": {"name": "FLINCHES", "good": false, "text": "Frights take 1 more nerve.", "how": "Broke twice in one season"},
	"resentful": {"name": "RESENTFUL", "good": false, "text": "Trust he gains is halved, rounded up.", "how": "Stopped from running twice"},
	"glass_jaw": {"name": "GLASS JAW", "good": false, "text": "Hits on him deal +1.", "how": "Died to one big hit"},
	"butterfingers": {"name": "BUTTERFINGERS", "good": false, "text": "One card fewer in your first hand.", "how": "Tore up your cards when he broke"},
	"mute": {"name": "MUTE", "good": false, "text": "He won't speak: no lines, and no talks.", "how": "His mic was cut three times in a season"},
	"monkey": {"name": "RETURN TO MONKEY", "good": false, "text": "He goes about hunched over like a gorilla. Now and then he eats a banana (+3 HP), and you get a Banana Peel.", "how": "Broke at 3 HP or less"},
	"showboat": {"name": "SHOWBOAT", "good": false, "text": "Laughs at his expense count +25%, and kindness 25% less.", "how": "Three laughs at his expense in one season"},
	"daredevil": {"name": "DAREDEVIL", "good": true, "text": "Surviving a hit that could well have killed him: +2 nerve. He rises to his breaking point more often (+10%).", "how": "Survived three hits that could well have killed him", "rise": 0.1},
	"thick_skin": {"name": "THICK SKIN", "good": true, "text": "The first fright in each room takes 1 less nerve. Ends Flinches.", "how": "Rose to his breaking point", "cancels": "flinch"},
	"old_hand": {"name": "OLD HAND", "good": true, "text": "+2 nerve.", "how": "Reached three finales alive"},
	"trusts_ceiling": {"name": "TRUSTS THE CEILING", "good": true, "text": "His trust can't fall below 0.", "how": "Was told the truth three times"},
}
## Flinches makes rising rarer.
const FLINCH_RISE := -0.1
## Return to Monkey: the chance on entering a room that he eats a banana,
## what it heals, and the card it leaves you.
const BANANA_CHANCE := 0.25
const BANANA_HEAL := 3
const BANANA_CARD := "peel"
## What earns the quirks that count things: how many, and over what
## ("season" counts reset each season; "ever" ones don't).
const QUIRK_COUNTS := {
	"showboat": {"count": "laughs", "over": "season", "at": 3},
	"mute": {"count": "mic_cuts", "over": "season", "at": 3},
	"flinch": {"count": "breaks", "over": "season", "at": 2},
	"resentful": {"count": "caught", "over": "ever", "at": 2},
	"daredevil": {"count": "close_calls", "over": "ever", "at": 3},
	"old_hand": {"count": "finales_alive", "over": "ever", "at": 3},
	"trusts_ceiling": {"count": "truths", "over": "ever", "at": 3},
}
## Taking a quirk away between seasons: royalties, more each time.
const QUIRK_REMOVAL := 40
const QUIRK_REMOVAL_STEP := 20
## A hit this big that kills him leaves Glass Jaw.
const GLASS_JAW_HIT := 6

## What he remembers, for good, and what it opens: {name, text, and what
## earns it}. Season.end_episode and the talks give them.
const MEMORIES := {
	"vat": {"name": "THE VAT", "text": "He woke up wet, in the dark, in a tank with his number on it. He remembers dying, and he remembers your voice. From now on he can talk to you once an episode, between two rooms. The audience hears all of it."},
	"back_office": {"name": "THE BACK OFFICE", "text": "Behind the set in the second room there's an office with his face in the files, and a workbench where the props are made. From now on the shop can stitch two of your cards into one."},
	"your_voice": {"name": "YOUR VOICE", "text": "He knows your voice now, and he'll do things because you asked. Dare Him is in the shop from now on."},
	"the_number": {"name": "THE NUMBER", "text": "The number on his wrist goes up by one every time. He has seen worse than anything in the next room: +2 nerve for good."},
	"loading_bay": {"name": "THE LOADING BAY", "text": "There's a loading bay behind the last room. In the next finale he'll make a run for it on the way to the last room. Let him go and the finale is lost; stop him and he'll know you did."},
	"outside": {"name": "OUTSIDE", "text": "He got out. There was a car park, and rain, and then there was the vat again. But for eleven minutes he was outside, and he knows you let him go."},
	"the_plan": {"name": "THE PLAN", "text": "There's a way out that doesn't end in the vat. He's going to find it, and he's asked you to help."},
	"the_switch": {"name": "THE SWITCH", "text": "The vat runs on the studio's power. In the next finale, on the way to the last room, he'll go for the switch. Leave him unhurt in that room and there'll be no more of him to wake up."},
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
		{"label": "TELL HIM THE TRUTH", "text": "\"You were. They made another one.\" Trust +2. Nerve -3. The audience heard every word: +20,000 viewers.", "his_trust": 2, "nerve": -3, "viewers": 20000, "truth": true},
		{"label": "LIE TO HIM", "text": "\"Bad dream. Keep moving.\" Nerve +2. Trust -1.", "nerve": 2, "his_trust": -1},
		{"label": "PLAY IT UP", "text": "\"How did it feel? Tell the folks at home.\" +40,000 viewers. Trust -2.", "viewers": 40000, "his_trust": -2},
	]},
	"the_door": {"needs": ["talk:first_words"], "name": "THE DOOR", "text": "\"There's a door behind the set in the second room. It isn't on the map. It isn't on anything.\" He's whispering. \"Should I try it?\"", "options": [
		{"label": "SEND HIM THROUGH", "text": "He finds the back office. Nerve -2. Trust +1.", "nerve": -2, "his_trust": 1, "memory": "back_office"},
		{"label": "NOT TONIGHT", "text": "\"Not with the cameras on.\" Nerve +1.", "nerve": 1},
		{"label": "REPORT IT", "text": "The network sends a man with a padlock, and a thank-you: +$30. Trust -3.", "budget": 30, "his_trust": -3, "betrayal": true},
	]},
	"your_name": {"needs": ["talk:first_words", "trust:2"], "name": "WHAT DO I CALL YOU", "text": "\"I've been calling you 'the ceiling'. What's your name?\"", "options": [
		{"label": "TELL HIM", "text": "He says it back, quietly, like it matters. Trust +2. He'll know your voice from now on.", "his_trust": 2, "memory": "your_voice", "truth": true},
		{"label": "THE SHOWRUNNER", "text": "\"Showrunner, then.\" He doesn't push.", "nerve": 1},
		{"label": "NOBODY", "text": "\"Right.\" Trust -1. Nerve -1.", "his_trust": -1, "nerve": -1},
	]},
	"wrist": {"needs": ["vat", "talk:first_words", "deaths:2"], "name": "THE NUMBER ON HIS WRIST", "text": "He holds his wrist up to the camera. \"It says 0047. Yesterday it said 0046. Didn't it?\"", "options": [
		{"label": "IT DID", "text": "He goes very quiet, then very calm. Trust +1. Nerve -2, but +2 for good.", "his_trust": 1, "nerve": -2, "memory": "the_number", "truth": true},
		{"label": "YOU'RE TIRED", "text": "\"Yeah. Tired.\" Nerve +2. Trust -1.", "nerve": 2, "his_trust": -1},
		{"label": "SHOW THE AUDIENCE", "text": "Close-up on the wrist. +30,000 viewers. Trust -2.", "viewers": 30000, "his_trust": -2},
	]},
	"loading_bay": {"needs": ["back_office", "your_voice"], "name": "THE LOADING BAY", "text": "\"The files in that office have a floor plan. There's a loading bay behind the last room.\" A long pause. \"If I make a run for it in the finale, will you look away?\"", "options": [
		{"label": "I'LL LOOK AWAY", "text": "\"Thank you.\" Trust +2. He'll run in the next finale.", "his_trust": 2, "memory": "loading_bay"},
		{"label": "DON'T", "text": "\"They'll only make another one of you.\" Nerve -2.", "nerve": -2},
		{"label": "I'LL STOP YOU", "text": "He nods, like he expected it. Trust -3.", "his_trust": -3},
	]},
	"wendell_note": {"needs": ["back_office", "trust:2"], "name": "A NOTE IN THE FILES", "text": "\"Someone left a note in the back office. It says: 'The man at Desk 03 is all right. Ask about the door. W.'\" He holds it up to the lens. \"Who's W?\"", "options": [
		{"label": "WENDELL. TRUST HIM", "text": "\"Desk 02. He's on your side.\" Trust +1.", "his_trust": 1, "truth": true},
		{"label": "I DON'T KNOW", "text": "He folds it very small and keeps it.", "nerve": 1},
		{"label": "REPORT WENDELL", "text": "The network has a word with Desk 02, and a bonus for you: +$40. Trust -3.", "budget": 40, "his_trust": -3, "betrayal": true},
	]},
	"dana": {"needs": ["vat", "deaths:3"], "name": "THE WOMAN AT DESK 05", "text": "\"There's a woman at the desk two along from yours. She watches me every episode. She smiles when I'm hurt.\" A pause. \"Who is she?\"", "options": [
		{"label": "THE NETWORK'S FAVOURITE", "text": "\"Dana. She thinks you're inventory.\" Trust +2. Nerve -2.", "his_trust": 2, "nerve": -2, "truth": true},
		{"label": "NOBODY", "text": "\"Right.\" He doesn't believe you. Trust -1.", "his_trust": -1},
		{"label": "PLAY TO HER", "text": "\"Give her a show.\" +25,000 viewers. Trust -1.", "viewers": 25000, "his_trust": -1},
	]},
	"car_park": {"needs": ["outside"], "name": "THE CAR PARK", "text": "\"There was rain. Real rain. Eleven minutes of it.\" He's whispering. \"There's a way out that doesn't end in the vat. I just have to find it. Will you help me?\"", "options": [
		{"label": "I'LL HELP", "text": "\"Then we have a plan.\" Trust +2.", "his_trust": 2, "memory": "the_plan"},
		{"label": "NOT NOW", "text": "\"Not with the cameras on.\" Nerve +1.", "nerve": 1},
		{"label": "TELL THE NETWORK", "text": "The network thanks you for your vigilance: +$80. Trust -4.", "budget": 80, "his_trust": -4, "betrayal": true},
	]},
	"the_power": {"needs": ["the_plan"], "name": "THE POWER", "text": "\"Wendell left another note. The vat runs off the studio's power: the same switch as the lights.\" He looks up at the ceiling, at you. \"If it goes dark in the finale, there's nobody to wake up in it.\"", "options": [
		{"label": "DO IT IN THE FINALE", "text": "\"On the way to the last room. Don't stop me.\" Trust +2.", "his_trust": 2, "memory": "the_switch"},
		{"label": "IT'S TOO RISKY", "text": "\"Everything in here is too risky.\" Trust -1. Nerve +2.", "his_trust": -1, "nerve": 2},
		{"label": "TELL THE NETWORK", "text": "Facilities move the switch. +$100. Trust -5.", "budget": 100, "his_trust": -5, "betrayal": true},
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


## Who the record is about: CONTESTANTS' entry for it.
## Past the named ones, the network stops bothering with names.
static func who(record: Dictionary) -> Dictionary:
	var index := maxi(0, int(record.get("contestant", 0)))
	if index < CONTESTANTS.size():
		return CONTESTANTS[index]
	var number := NUMBER + index
	return {"number": number, "name": "No. %d" % number, "quirk": "Contestant %d. Nobody bothered with a name." % number}


## The parts of him a wardrobe piece takes ("hat", "jacket", ...).
static func parts_of(piece_id: String) -> Array[String]:
	var parts: Array[String] = []
	for key: String in WARDROBE[piece_id]["look"]:
		if not key.ends_with("_c"):
			parts.append(key)
	return parts


## Whether `quirk_id` is one of the good ones.
static func is_good(quirk_id: String) -> bool:
	return bool(QUIRKS[quirk_id]["good"])


## His payout multiplier for having `nerve` left.
static func nerve_edge(nerve: int) -> float:
	return float(NERVE_EDGE.get(nerve, 1.0)) if nerve > 0 else 1.0
