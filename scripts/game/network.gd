class_name Network
extends RefCounted

## The Network: what a showrunner builds between seasons. Finished seasons go
## into a back catalogue and earn royalties as reruns, including while the
## game is closed. Royalties buy nodes on the tree below, which add cards,
## sponsors, rooms, encounters and backstage events to the pool, improve every season's start,
## grow the catalogue, and open new season formats. It is horizontal: it
## opens more kinds of thing, not more power. What makes every season
## easier is earned on the sweeps ladder instead (Content.SWEEPS).
##
## A node: "name", "text", "cost", "requires" (node ids that must be owned),
## "at" (column and row on the tree) and one or more of "unlocks" (content
## ids), "perks" ({name: amount}, see Profile.perk) and "format" (an id in
## FORMATS). A node that unlocks content can carry a perk too; its "text"
## then says what the perk is.
##
## A node with "prop" also puts something in the room (an id in PROPS):
## your corner, behind the chair, fills up as the trees do.
##
## A node with "ranks" can be bought that many times. Its perks count once
## per rank, and each rank costs RANK_GROWTH times the one before (see
## rank_cost()). A node with "deck" changes the deck every season starts
## with: {"add": [card ids], "remove": [card ids]} (the house deck only), and
## a node with "starter" offers another deck to start with (an id in
## Content.DECKS). A node is revealed once everything it requires is owned; until
## then the tree shows only that something is there.
##
## There are six trees (TREES). A node belongs to the one named by its
## "tree", or to the Network if it names none. The Backlot and the Talent
## Agency are bought into with royalties, from their roots. The resistance
## is paid for in trust, which the contestants give for mercy, and stays
## out of sight until the story hands over its root (see Story).

const ROOT := "pilot"
## Nodes from before the tree was cut down (October 2026), for the saves
## that own them. MERGED: a node folded into another, which a save that
## owned it owns now. REFUNDED: a node that made every season easier (its
## perk is a reward on the sweeps ladder now, Content.SWEEPS), with what
## its first rank cost: a save that owned it gets those royalties back, for
## every rank (Profile.load_from).
const MERGED := {
	"medical": "precision", "labour": "sharp", "chaos2": "chaos", "electric": "water", "cooler": "water",
	"sales3": "sales2", "rooms2": "rooms1", "rooms3": "rooms1", "corridors": "rooms1", "wardrobe": "cutting",
	"finishing": "editbay", "rigging": "party", "union": "bar", "glaziers": "brigade", "sets2": "sets1", "sets3": "sets1",
	"passages2": "passages1", "canteen": "passages1", "primetime": "classifieds", "draft2": "draft1",
	"stopper2": "stopper1", "stopper3": "stopper1", "whiteboard": "pitching", "scout2": "scout1", "scout4": "scout3",
	"recast": "widernet", "call_office": "call_students", "call_gym": "call_students", "call_trades": "call_students",
	"call_bingo": "call_students", "call_showbiz": "call_students", "props2": "props1", "props3": "props1", "onhold": "spike",
}
const REFUNDED := {
	"royalty1": 70, "budget1": 25, "casting": 40, "budget2": 65, "hand": 100, "heal": 35, "offers": 50, "slot4": 150,
	"pitch1": 60, "pitch2": 110, "pitch3": 180, "staffwriter": 110, "headhunters": 60, "physicals": 50, "physio": 70,
	"physicals2": 100, "severance": 35, "retainers": 50, "signing": 60, "quietword": 70, "handcuffs": 100, "coldopen": 90,
	"freshcues": 120, "bigfinish": 150, "moneyshot": 60, "reaction": 70, "adrates": 45, "discount": 60, "secondlook": 70,
	"tailors": 80, "sharper": 50, "thirdlaser": 70, "lean": 60, "standing": 140, "bluepencil": 50, "bulk": 70,
	"loyalty": 90, "softlaunch": 50, "scheduling": 60, "stay": 150,
}
## The resistance tree's root, given by a story beat rather than bought.
const RESISTANCE_ROOT := "contact"
## Seasons the back catalogue holds, and hours of rerun income that build up
## while you're away, before any node adds to them.
const RERUN_SLOTS := 3
const IDLE_HOURS := 8.0
## A finished season pays this many royalties per 10,000 viewers at once,
## and a renewed one a bonus on top.
const ROYALTIES_PER_10K := 1.0
const RENEWAL_BONUS := 20
## As a rerun it then earns, per hour: this much per 100,000 viewers, plus
## this much for every contestant it ever left at exactly 1 HP.
const RERUN_PER_100K := 0.25
const RERUN_PER_MOMENT := 0.4
## Each rank of a ranked node costs this much more than the one before.
const RANK_GROWTH := 1.6
## Today's broadcast: one season a day that is the same for every
## showrunner (Season.daily_season). The first one finished each day pays
## this on top, plus DAILY_STREAK_BONUS for every day in a row before it,
## up to DAILY_STREAK_MAX of them.
const DAILY_BONUS := 15
const DAILY_STREAK_BONUS := 5
const DAILY_STREAK_MAX := 5

const COLUMNS: Array[String] = ["SYNDICATION", "CRAFT", "HAZARDS", "MALPRACTICE", "WATERWORKS", "SALES", "FACILITIES"]

## The trees, in tab order: the name on the tab and over the tree, the
## headings over its columns, what its nodes cost ("royalties" or "trust"),
## and what the screen says about it while nothing is pointed at.
const TREES := {
	"network": {"tab": "THE NETWORK", "name": "THE NETWORK", "columns": COLUMNS, "currency": "royalties", "about": ""},
	"backlot": {"tab": "THE BACKLOT", "name": "THE BACKLOT", "columns": ["THE EDIT", "CHAOS", "COMFORTS", "WET WORK", "CROWD CONTROL", "SETS", "CORRIDORS", "AD SALES"], "currency": "royalties", "about": "The Backlot is where the show keeps what it hasn't used yet: more cards, rooms, corridors, sponsors and formats. It costs royalties, like the Network."},
	"talent": {"tab": "THE TALENT AGENCY", "name": "THE TALENT AGENCY", "columns": ["SCOUTING", "CASTING", "OPEN CALLS", "PROPS", "THE STAGE"], "currency": "royalties", "about": "The Talent Agency decides who turns up to be hurt: new perks in the cast, new open calls, props, and more chairs at the desk. It costs royalties, like the Network."},
	"writers": {"tab": "THE WRITERS' ROOM", "name": "THE WRITERS' ROOM", "columns": ["SECOND DRAFTS", "SHOWSTOPPERS", "THE PITCH MEETING"], "currency": "royalties", "about": "The Writers' Room is where better cards come from. Rare cards change how a room is played, and a showstopper changes how an episode is played. The shop offers them less often than the rest, and they cost more. The pitch meeting makes the writers' pitch after every episode better."},
	"desk": {"tab": "YOUR DESK", "name": "YOUR DESK", "columns": ["THE SHOP", "STARTING DECKS", "MORE DECKS"], "currency": "royalties", "about": "Your desk is how you play: the decks you can start a season with, and what you can do in the shop. What makes every season easier isn't bought here: it's earned on the sweeps ladder."},
	"resistance": {"tab": "THE OTHER LEDGER", "name": "THE RESISTANCE", "columns": [], "currency": "trust", "about": "Trust is what the contestants give you for mercy: a quiet choice in a corridor, an episode nobody dies in, someone sent home alive, a runner you let go."},
}

const NODES := {
	"pilot": {"name": "THE PILOT", "text": "The show that started it all. It's yours now.", "cost": 0, "requires": [], "at": Vector2i(3, 0)},
	# Syndication: the catalogue and what it earns while you're away.
	"shelf2": {"name": "A SECOND SHELF", "text": "Room for 2 more seasons in the back catalogue.", "cost": 30, "requires": ["pilot"], "at": Vector2i(0, 1), "perks": {"rerun_slots": 2}},
	"idle1": {"name": "LATE-NIGHT SLOTS", "text": "Reruns keep earning for 4 more hours while you're away.", "ranks": 3, "cost": 45, "requires": ["shelf2"], "at": Vector2i(0, 2), "perks": {"idle_hours": 4}, "prop": "late"},
	"shelf3": {"name": "THE VAULT", "text": "Room for 3 more seasons in the back catalogue.", "cost": 110, "requires": ["idle1"], "at": Vector2i(0, 3), "perks": {"rerun_slots": 3}, "prop": "safe"},
	# Craft: what the shop can do to a deck, and new kinds of season.
	"cutting": {"name": "THE CUTTING ROOM", "text": "The shop will cut a card out of your deck for good, or stitch two of your cards into one, for a price.", "cost": 40, "requires": ["pilot"], "at": Vector2i(1, 1), "perks": {"shop_cut": 1, "shop_stitch": 1}, "prop": "coffee"},
	"celebrity": {"name": "CELEBRITY SEASON", "text": "A new format.", "cost": 70, "requires": ["cutting"], "at": Vector2i(1, 2), "format": "celebrity"},
	"shoestring": {"name": "SHOESTRING SEASON", "text": "A new format.", "cost": 70, "requires": ["celebrity"], "at": Vector2i(1, 3), "format": "shoestring"},
	# Cards.
	"precision": {"name": "PRECISION DEPARTMENT", "cost": 30, "requires": ["pilot"], "at": Vector2i(2, 1), "unlocks": ["half", "trustfall", "icepack", "wind"]},
	"sharp": {"name": "SHARP OBJECTS", "cost": 60, "requires": ["precision"], "at": Vector2i(2, 2), "unlocks": ["leeches", "rosebush", "shredder", "example", "openmic", "riot", "goodcop", "ppv"]},
	"chaos": {"name": "STANDARDS & MALPRACTICE", "cost": 35, "requires": ["pilot"], "at": Vector2i(3, 1), "unlocks": ["slots", "wheel", "dare", "sudden"], "prop": "neon"},
	"shock": {"name": "SHOCK VALUE", "cost": 70, "requires": ["chaos"], "at": Vector2i(3, 2), "unlocks": ["guillotine", "montage"]},
	"bloodsport": {"name": "BLOOD SPORT", "text": "A new format.", "cost": 100, "requires": ["shock"], "at": Vector2i(3, 3), "format": "bloodsport"},
	"water": {"name": "WATERWORKS", "text": "And the water cooler, where the backstage stories start.", "cost": 45, "requires": ["pilot"], "at": Vector2i(4, 1), "unlocks": ["dunktank", "prod", "wavepool", "jumper", "toaster", "wirefloor", "tesla", "fanmail", "lunch", "phone", "medic"], "prop": "cooler"},
	# Sponsors.
	"sales1": {"name": "REGIONAL SALES", "text": "A second ad slot: every season can hold 2 sponsors.", "cost": 30, "requires": ["pilot"], "at": Vector2i(5, 1), "unlocks": ["ruler", "megaphone", "plasters", "frames"], "perks": {"sponsor_slots": 1}, "prop": "poster"},
	"sales2": {"name": "NATIONAL SALES", "cost": 70, "requires": ["sales1"], "at": Vector2i(5, 2), "unlocks": ["casino", "packed", "gym", "cola", "batteries", "carpet", "obituary", "agent"], "prop": "contract"},
	# Rooms and corridors.
	"rooms1": {"name": "THE OTHER WINGS", "cost": 50, "requires": ["pilot"], "at": Vector2i(6, 1), "unlocks": ["kitchen", "gantry", "press", "dark", "door", "tour", "catering"]},
	# The top of the ladder. Owning it is the loyal ending.
	"head": {"name": "HEAD OF PROGRAMMING", "text": "The top floor. All royalties are doubled, and the System reports to you.", "cost": 400, "requires": ["shelf3", "sharp", "sales2"], "at": Vector2i(3, 4), "centre": true, "perks": {"royalty_bonus": 1.0}, "prop": "office"},
	# The Backlot: more of everything the show is made of.
	"backlot": {"tree": "backlot", "name": "THE BACKLOT", "text": "A gate at the end of the car park, and a key. Everything behind it is yours to use.", "cost": 30, "requires": ["pilot"], "at": Vector2i(3, 0), "centre": true, "prop": "crate"},
	"editbay": {"tree": "backlot", "name": "THE EDIT BAY", "cost": 45, "requires": ["backlot"], "at": Vector2i(0, 1), "unlocks": ["scalpel", "replay", "finisher", "sympathy"]},
	"costumes": {"tree": "backlot", "name": "THE COSTUME DEPARTMENT", "text": "For the One-Man Show: two outfits for him, a suit and tie, and chef's whites. Dress him from his file.", "cost": 50, "requires": ["editbay"], "at": Vector2i(0, 2), "wardrobe": ["suit", "chef"]},
	"party": {"tree": "backlot", "name": "THE PARTY CUPBOARD", "cost": 50, "requires": ["backlot"], "at": Vector2i(1, 1), "unlocks": ["doubleornothing", "confetti", "anvil", "blindfold", "stampede"]},
	"bar": {"tree": "backlot", "name": "THE GREEN ROOM BAR", "cost": 45, "requires": ["backlot"], "at": Vector2i(2, 1), "unlocks": ["spa", "cuecards", "overtime", "encore"]},
	"brigade": {"tree": "backlot", "name": "THE FIRE BRIGADE", "cost": 50, "requires": ["backlot"], "at": Vector2i(3, 1), "unlocks": ["hose", "taser", "icebath", "glass", "salt", "goodbye"]},
	"hr": {"tree": "backlot", "name": "HUMAN RESOURCES", "cost": 45, "requires": ["backlot"], "at": Vector2i(4, 1), "unlocks": ["pep", "scapegoat", "grouphug"], "prop": "plant"},
	"liveaudience": {"tree": "backlot", "name": "LIVE STUDIO AUDIENCE", "text": "A new format.", "cost": 80, "requires": ["hr"], "at": Vector2i(4, 2), "format": "liveaudience"},
	"telethon": {"tree": "backlot", "name": "THE TELETHON", "text": "A new format.", "cost": 80, "requires": ["liveaudience"], "at": Vector2i(4, 3), "format": "telethon"},
	"sets1": {"tree": "backlot", "name": "THE NORTH WING", "cost": 60, "requires": ["backlot"], "at": Vector2i(5, 1), "unlocks": ["gallery", "armoury", "ballpit", "lift", "chapel"]},
	"passages1": {"tree": "backlot", "name": "THE PUBLIC ENTRANCE", "cost": 60, "requires": ["backlot"], "at": Vector2i(6, 1), "unlocks": ["fan", "vending", "understudy", "powercut", "escalator", "audit", "visit", "merch", "stunts"]},
	"classifieds": {"tree": "backlot", "name": "THE CLASSIFIEDS", "cost": 60, "requires": ["backlot"], "at": Vector2i(7, 1), "unlocks": ["pharma", "swimwear", "earlybird", "tabloid", "stopwatch", "bookies", "fanclub"]},
	# The Writers' Room: rarer cards, and a better pitch.
	"writers": {"tree": "writers", "name": "THE WRITERS' ROOM", "text": "A room with a whiteboard, no windows and a card for every idea anyone has had.", "cost": 40, "requires": ["pilot"], "at": Vector2i(1, 0), "centre": true},
	"draft1": {"tree": "writers", "name": "SECOND DRAFTS", "text": "Rare cards.", "cost": 60, "requires": ["writers"], "at": Vector2i(0, 1), "unlocks": ["surgeon", "intermission", "shave", "earthquake"]},
	"stopper1": {"tree": "writers", "name": "THE SEASON ARC", "text": "Showstoppers.", "cost": 140, "requires": ["writers"], "at": Vector2i(1, 1), "unlocks": ["stuntdouble", "safetynet", "bigredbutton", "ovation", "revive"]},
	"pitching": {"tree": "writers", "name": "THE PITCH MEETING", "text": "Every writers' pitch has 1 more card to choose from, and one of them comes already punched up.", "cost": 80, "requires": ["writers"], "at": Vector2i(2, 1), "perks": {"pitch_punched": 1, "pitch_extra": 1}},
	# The Talent Agency: who turns up.
	"agency": {"tree": "talent", "name": "THE TALENT AGENCY", "text": "A small office with a big rolodex. They know everyone who would sign anything.", "cost": 30, "requires": ["pilot"], "at": Vector2i(2, 0), "centre": true, "prop": "phone"},
	"scout1": {"tree": "talent", "name": "OPEN MIC NIGHTS", "cost": 35, "requires": ["agency"], "at": Vector2i(0, 1), "unlocks": ["ham", "hothead", "hardy", "veteran"]},
	"scout3": {"tree": "talent", "name": "HARD CASES", "cost": 60, "requires": ["scout1"], "at": Vector2i(0, 2), "unlocks": ["stubborn", "brittle", "loyal", "conductive", "beloved"]},
	"widernet": {"tree": "talent", "name": "A WIDER NET", "text": "Every casting call shows 1 more candidate, and once a call you can send them back and see a fresh set.", "cost": 45, "requires": ["agency"], "at": Vector2i(1, 1), "perks": {"casting_extra": 1, "recast": 1}},
	"alumni": {"tree": "talent", "name": "WHERE ARE THEY NOW", "text": "People who got out of an earlier season alive (finalists of a renewed season, anyone written out, anyone who escaped) turn up at later casting calls, one a call, already known to the audience.", "cost": 60, "requires": ["widernet"], "at": Vector2i(1, 2), "perks": {"alumni": 1}},
	"call_students": {"tree": "talent", "name": "OPEN CALLS", "text": "Six new open calls, each with its own clothes and its own leanings: students (Lucky, Fainters), office temps (Loyal, Jumpy), the gym (Tough, Hardy), the loading dock (Tough, Conductive), the bingo hall (Veterans, Stubborn, Fragile) and drama school (Hams, Beloved).", "cost": 40, "requires": ["agency"], "at": Vector2i(2, 1), "unlocks": ["students", "office", "gym", "trades", "bingo", "showbiz"], "prop": "legal"},
	"props1": {"tree": "talent", "name": "THE PROP CUPBOARD", "text": "The shop offers one prop a visit. Hand it to a survivor and it is theirs until they leave the show.", "cost": 50, "requires": ["agency"], "at": Vector2i(3, 1), "unlocks": ["helmet", "padding", "lanyard", "mic", "charm", "sword", "shield"]},
	"chair4": {"tree": "talent", "name": "A FOURTH CHAIR", "text": "Your group is 4 contestants, not 3. The network expects a little more of a fuller stage.", "cost": 40, "requires": ["agency"], "at": Vector2i(4, 1), "perks": {"chairs": 1}},
	"chair5": {"tree": "talent", "name": "A FIFTH CHAIR", "text": "Your group is 5 contestants. The network expects a little more again.", "cost": 80, "requires": ["chair4"], "at": Vector2i(4, 2), "perks": {"chairs": 1}},
	# Your desk: the shop's tools, and the decks a season can start with.
	"yourdesk": {"tree": "desk", "name": "YOUR DESK", "text": "Desk 03. A chair, a wall of monitors and a drawer that sticks. Everything on it can be better.", "cost": 40, "requires": ["pilot"], "at": Vector2i(1, 0), "centre": true, "prop": "sets"},
	"spike": {"tree": "desk", "name": "THE SPIKE", "text": "Once every visit to the shop, spike a card on offer: it is never offered again this season, in the shop or the pitch, and another takes its place. And put a card on hold: it waits for you in every shop until you buy it or let it go.", "cost": 60, "requires": ["yourdesk"], "at": Vector2i(0, 1), "perks": {"spikes": 1, "hold": 1}, "prop": "clock"},
	"kit_wired": {"tree": "desk", "name": "WET & WIRED", "text": "A new deck to start a season with.", "cost": 40, "requires": ["yourdesk"], "at": Vector2i(1, 1), "starter": "wired"},
	"kit_slowburn": {"tree": "desk", "name": "THE SLOW BURN", "text": "A new deck to start a season with.", "cost": 50, "requires": ["kit_wired"], "at": Vector2i(1, 2), "starter": "slowburn"},
	"kit_surgeons": {"tree": "desk", "name": "THE SURGEON'S KIT", "text": "A new deck to start a season with.", "cost": 50, "requires": ["yourdesk"], "at": Vector2i(2, 1), "starter": "surgeons"},
	"kit_rollers": {"tree": "desk", "name": "HIGH ROLLERS", "text": "A new deck to start a season with.", "cost": 60, "requires": ["kit_surgeons"], "at": Vector2i(2, 2), "starter": "rollers"},
	"kit_crowd": {"tree": "desk", "name": "CROWD WORK", "text": "A new deck to start a season with.", "cost": 60, "requires": ["kit_slowburn"], "at": Vector2i(1, 3), "starter": "crowd"},
	# The resistance: bought with trust.
	"contact": {"tree": "resistance", "name": "DESK 02", "text": "Wendell has been here longer than the System. He knows which doors stick.", "cost": 0, "requires": [], "at": Vector2i(1, 0)},
	# Help first. The two nodes that take the trouble out of defiance come
	# last, and cost the most: they switch off a part of the game.
	"solidarity": {"tree": "resistance", "name": "SOLIDARITY", "text": "Survivors heal 20% more between episodes.", "cost": 3, "requires": ["contact"], "at": Vector2i(0, 1), "perks": {"heal": 0.2}},
	"bandages": {"tree": "resistance", "name": "SMUGGLED BANDAGES", "text": "Every episode opens with an extra Bandage Drone in hand.", "cost": 3, "requires": ["contact"], "at": Vector2i(1, 1), "perks": {"bonus_bandage": 1}},
	"mole": {"tree": "resistance", "name": "A MOLE IN LEGAL", "text": "Breaking an executive order costs half as much.", "cost": 4, "requires": ["contact"], "at": Vector2i(2, 1), "perks": {"order_mercy": 0.5}},
	"decoy": {"tree": "resistance", "name": "THE DECOY", "text": "When another desk cuts in, the group closes ranks: the hazard never lands on anyone at 3 HP or less.", "cost": 5, "requires": ["solidarity"], "at": Vector2i(0, 2), "perks": {"cut_in_mercy": 1}},
	"exit": {"tree": "resistance", "name": "THE STAFF EXIT", "text": "A contestant who escapes pays three times their spectacle: the audience loves a getaway.", "cost": 5, "requires": ["bandages"], "at": Vector2i(1, 2), "perks": {"escape_pay": 2.0}},
	"killswitch": {"tree": "resistance", "name": "THE KILL SWITCH", "text": "A switch under your desk that cuts the power to the floor. Once an episode, when a hit is about to kill someone, you can pull the plug: the hit never lands, and the episode loses 15% of its viewers to dead air.", "cost": 6, "requires": ["mole"], "at": Vector2i(2, 2), "perks": {"plugs": 1}},
	"whisper": {"tree": "resistance", "name": "THE WHISPER NETWORK", "text": "Defiant contestants stop going after you: no more sulking, sabotaged or wrecked cards, stolen mics or covered cameras. They rally each other instead.", "cost": 14, "requires": ["decoy"], "at": Vector2i(0, 3), "perks": {"friendly_acts": 1}, "prop": "radio"},
	"signal": {"tree": "resistance", "name": "THE PIRATE SIGNAL", "text": "A new format.", "cost": 8, "requires": ["solidarity", "exit", "mole"], "at": Vector2i(1, 3), "format": "lastbroadcast"},
	"calm": {"tree": "resistance", "name": "A WORD IN THE GREEN ROOM", "text": "Everyone's defiance drops by 1 at the start of every episode.", "cost": 10, "requires": ["killswitch"], "at": Vector2i(2, 3), "perks": {"calm": 1}},
}

## What a node with "prop" puts in the room, as the end of a sentence for
## its description. "sets" and "office" change the wall of monitors; the
## rest stand in your corner. A ranked node's prop counts its ranks: Late-
## Night Slots adds a set for each.
const PROPS := {
	"sets": "In the room: the moving boxes go, and someone finally services the wall of sets.",
	"office": "In the room: new sets in black and gold, and your title on the wall behind you.",
	"late": "Behind you: another small set for the late-night reruns.",
	"legal": "Behind you: a filing cabinet for the lawyers.",
	"safe": "Behind you: a safe for the master tapes.",
	"coffee": "Behind you: a coffee machine.",
	"cooler": "Behind you: a water cooler.",
	"poster": "Behind you: your first sponsor's poster.",
	"crate": "Behind you: a crate of props from the backlot.",
	"plant": "Behind you: a pot plant, from Human Resources.",
	"phone": "Behind you: a phone with the agency on speed dial.",
	"neon": "Behind you: a neon sign that says 1 HP.",
	"clock": "Behind you: a clock on network time.",
	"contract": "Behind you: the standing deal, framed.",
	"radio": "Behind you: a radio that only gets Channel 13.",
}

## Season formats. "fame" and "defiance" are what every contestant starts
## with; "airtime" changes airtime in every room; "target_scale" scales the
## viewer targets; "no_fatigue" stops deaths paying less each time;
## "royalties" scales what the season earns the Network; "no_deaths" ends
## the season the moment an episode finishes with anyone dead; "budget" is
## what the season starts with on top.
const FORMATS := {
	"standard": {"name": "THE STANDARD SEASON", "text": "A hundred nobodies, four episodes."},
	"celebrity": {"name": "CELEBRITY SEASON", "text": "Everyone arrives famous: their hits count 40% more from the first episode, and they arrive with a grudge. Royalties +25%.", "fame": 2, "defiance": 1, "royalties": 1.25},
	"shoestring": {"name": "SHOESTRING SEASON", "text": "1 less airtime in every room, and targets 20% lower. Royalties +50%.", "airtime": -1, "target_scale": 0.8, "royalties": 1.5},
	"lastbroadcast": {"name": "THE LAST BROADCAST", "text": "Nobody dies on your watch: finish an episode with anyone dead and the season is over. Targets are halved, and it pays no royalties. Get all four episodes out and the doors open.", "no_deaths": true, "target_scale": 0.5, "royalties": 0.0},
	"liveaudience": {"name": "LIVE STUDIO AUDIENCE", "text": "They clap when the sign says so: +1 airtime in every room. They also expect a show: targets 25% higher. Royalties +25%.", "airtime": 1, "target_scale": 1.25, "royalties": 1.25},
	"telethon": {"name": "THE TELETHON", "text": "The phones are open: the season starts with $100. The pledges come with a number: targets 15% higher.", "budget": 100, "target_scale": 1.15},
	# A prototype, open to everyone while it's being tried (Profile.formats).
	"oneman": {"name": "THE ONE-MAN SHOW", "text": "One contestant, the same man every season, played on his body and his nerve. He has a will of his own, and he remembers. (A prototype.)", "solo": true},
	"bloodsport": {"name": "BLOOD SPORT", "text": "The audience never tires of a death, and the contestants know it: everyone starts with 2 defiance. Royalties +25%.", "no_fatigue": true, "defiance": 2, "royalties": 1.25},
}


## What a node does, in a sentence: its own text, or the names of what it
## adds to the pool.
static func describe(node_id: String) -> String:
	var node: Dictionary = NODES[node_id]
	var room := " %s" % PROPS[node["prop"]] if node.has("prop") else ""
	if node.has("format"):
		return "New format: %s%s" % [FORMATS[node["format"]]["text"], room]
	if node.has("starter"):
		return "New deck to start a season with: %s %d cards.%s" % [Content.DECKS[node["starter"]]["text"], (Content.DECKS[node["starter"]]["cards"] as Array).size(), room]
	var unlocks: Array = node.get("unlocks", [])
	if unlocks.is_empty():
		return str(node["text"]) + room
	var names := PackedStringArray()
	for id: String in node.get("unlocks", []):
		for pool: Dictionary in [Content.CARDS, Content.SPONSORS, Content.ROOMS, Content.PERKS, Content.ENCOUNTERS, Content.BACKSTAGE, Content.TYPES, Content.GEAR]:
			if pool.has(id):
				names.append(str(pool[id]["name"]).capitalize())
	return "Adds %s.%s%s" % [", ".join(names), " %s" % node["text"] if node.has("text") else "", room]


## How many times a node can be bought.
static func max_rank(node_id: String) -> int:
	return int(NODES[node_id].get("ranks", 1))


## What a node's next rank costs when `owned` ranks of it are owned already,
## to the nearest 5 (the resistance's trust costs are small and left alone).
static func rank_cost(node_id: String, owned: int) -> int:
	var base := int(NODES[node_id]["cost"])
	if owned <= 0 or tree_of(node_id) == "resistance":
		return base
	return roundi(base * pow(RANK_GROWTH, owned) / 5.0) * 5


## The tree a node is on: a key of TREES.
static func tree_of(node_id: String) -> String:
	return str(NODES[node_id].get("tree", "network"))


## The nodes on `tree`, in the order they are listed.
static func nodes_on(tree: String) -> Array[String]:
	var ids: Array[String] = []
	for node_id: String in NODES:
		if tree_of(node_id) == tree:
			ids.append(node_id)
	return ids


## What kind of thing a node adds: "cards", "sponsors", "rooms",
## "encounters", "backstage", "format" (a format or a deck) or "perk".
static func kind(node_id: String) -> String:
	var node: Dictionary = NODES[node_id]
	if node.has("format") or node.has("starter"):
		return "format"
	var unlocks: Array = node.get("unlocks", [])
	if unlocks.is_empty():
		return "perk"
	if Content.PERKS.has(unlocks[0]) or Content.TYPES.has(unlocks[0]) or Content.GEAR.has(unlocks[0]):
		return "perk"
	if Content.CARDS.has(unlocks[0]):
		return "cards"
	if Content.SPONSORS.has(unlocks[0]):
		return "sponsors"
	if Content.BACKSTAGE.has(unlocks[0]):
		return "backstage"
	return "rooms" if Content.ROOMS.has(unlocks[0]) else "encounters"
