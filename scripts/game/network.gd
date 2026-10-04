class_name Network
extends RefCounted

## The Network: what a showrunner builds between seasons. Finished seasons go
## into a back catalogue and earn royalties as reruns, including while the
## game is closed. Royalties buy nodes on the tree below, which add cards,
## sponsors, rooms, encounters and backstage events to the pool, improve every season's start,
## grow the catalogue, and open new season formats.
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

const COLUMNS: Array[String] = ["SYNDICATION", "PRODUCTION", "CRAFT", "HAZARDS", "MALPRACTICE", "WATERWORKS", "SALES", "FACILITIES"]

## The trees, in tab order: the name on the tab and over the tree, the
## headings over its columns, what its nodes cost ("royalties" or "trust"),
## and what the screen says about it while nothing is pointed at.
const TREES := {
	"network": {"tab": "THE NETWORK", "name": "THE NETWORK", "columns": COLUMNS, "currency": "royalties", "about": ""},
	"backlot": {"tab": "THE BACKLOT", "name": "THE BACKLOT", "columns": ["PRECISION", "CHAOS", "FIRST AID", "WET WORK", "CROWD CONTROL", "SETS", "CORRIDORS", "AD SALES"], "currency": "royalties", "about": "The Backlot is where the show keeps what it hasn't used yet: more cards, rooms, corridors, sponsors and formats. It costs royalties, like the Network."},
	"talent": {"tab": "THE TALENT AGENCY", "name": "THE TALENT AGENCY", "columns": ["SCOUTING", "CASTING", "CARE", "CONTRACTS", "OPEN CALLS", "STREET CASTING", "PROPS", "THE STAGE"], "currency": "royalties", "about": "The Talent Agency decides who turns up to be hurt: new perks in the cast, better casting calls, healthier newcomers. It costs royalties, like the Network."},
	"writers": {"tab": "THE WRITERS' ROOM", "name": "THE WRITERS' ROOM", "columns": ["SECOND DRAFTS", "SHOWSTOPPERS", "THE SLUSH PILE", "THE PITCH MEETING"], "currency": "royalties", "about": "The Writers' Room is where better cards come from. Rare cards change how a room is played, and a showstopper changes how an episode is played. The shop offers them less often than the rest, and they cost more. The pitch meeting and the column under it make the writers' pitch after every episode better."},
	"desk": {"tab": "YOUR DESK", "name": "YOUR DESK", "columns": ["THE DESK", "THE ROLL", "THE BOOKS", "THE DECK", "THE SAFETY NET", "PROCUREMENT", "STARTING DECKS"], "currency": "royalties", "about": "Your desk is how you play: airtime, what a close call pays, what the shop charges and lets you do, the decks you can start a season with, and what happens when you fall just short. Some of it can be bought more than once."},
	"resistance": {"tab": "THE OTHER LEDGER", "name": "THE RESISTANCE", "columns": [], "currency": "trust", "about": "Trust is what the contestants give you for mercy: a quiet choice in a corridor, an episode nobody dies in, someone sent home alive, a runner you let go."},
}

const NODES := {
	"pilot": {"name": "THE PILOT", "text": "The show that started it all. It's yours now.", "cost": 0, "requires": [], "at": Vector2i(3, 0)},
	# Syndication: the catalogue and what it earns.
	"shelf2": {"name": "A SECOND SHELF", "text": "Room for 2 more seasons in the back catalogue.", "cost": 30, "requires": ["pilot"], "at": Vector2i(0, 1), "perks": {"rerun_slots": 2}},
	"idle1": {"name": "LATE-NIGHT SLOTS", "text": "Reruns keep earning for 4 more hours while you're away.", "ranks": 3, "cost": 45, "requires": ["shelf2"], "at": Vector2i(0, 2), "perks": {"idle_hours": 4}, "prop": "late"},
	"royalty1": {"name": "BETTER LAWYERS", "text": "All royalties +25%.", "ranks": 3, "cost": 70, "requires": ["idle1"], "at": Vector2i(0, 3), "perks": {"royalty_bonus": 0.25}, "prop": "legal"},
	"shelf3": {"name": "THE VAULT", "text": "Room for 3 more seasons in the back catalogue.", "cost": 110, "requires": ["royalty1"], "at": Vector2i(0, 4), "perks": {"rerun_slots": 3}, "prop": "safe"},
	# Production: how every season starts.
	"budget1": {"name": "PETTY CASH", "text": "Every season starts with $20 more.", "ranks": 3, "cost": 25, "requires": ["pilot"], "at": Vector2i(1, 1), "perks": {"budget": 20}},
	"casting": {"name": "OPEN AUDITIONS", "text": "Every casting call shows 1 more candidate.", "cost": 40, "requires": ["budget1"], "at": Vector2i(1, 2), "perks": {"casting_extra": 1}},
	"budget2": {"name": "SLUSH FUND", "text": "Every season starts with $30 more.", "cost": 65, "requires": ["casting"], "at": Vector2i(1, 3), "perks": {"budget": 30}},
	"hand": {"name": "FASTER RUNNERS", "text": "Every episode opens with 1 more card in hand.", "cost": 100, "requires": ["budget2"], "at": Vector2i(1, 4), "perks": {"hand": 1}},
	# Craft: the people around the show, and new kinds of season.
	"heal": {"name": "CRAFT SERVICES", "text": "Survivors heal 10% more between episodes.", "ranks": 2, "cost": 35, "requires": ["pilot"], "at": Vector2i(2, 1), "perks": {"heal": 0.1}, "prop": "coffee"},
	"cutting": {"name": "THE CUTTING ROOM", "text": "The shop will cut a card out of your deck for good, for a price.", "cost": 40, "requires": ["heal"], "at": Vector2i(2, 2), "perks": {"shop_cut": 1}},
	"offers": {"name": "PREFERRED VENDOR", "text": "The shop offers 1 more card.", "cost": 50, "requires": ["cutting"], "at": Vector2i(2, 3), "perks": {"shop_cards": 1}},
	"wardrobe": {"name": "WARDROBE", "text": "The shop will stitch two of your cards into one, for a price.", "cost": 60, "requires": ["offers"], "at": Vector2i(2, 4), "perks": {"shop_stitch": 1}},
	"celebrity": {"name": "CELEBRITY SEASON", "text": "A new format.", "cost": 80, "requires": ["wardrobe"], "at": Vector2i(2, 5), "format": "celebrity"},
	"shoestring": {"name": "SHOESTRING SEASON", "text": "A new format.", "cost": 80, "requires": ["hand"], "at": Vector2i(1, 5), "format": "shoestring"},
	# Cards.
	"precision": {"name": "PRECISION DEPARTMENT", "cost": 30, "requires": ["pilot"], "at": Vector2i(3, 1), "unlocks": ["half", "trustfall"]},
	"medical": {"name": "THE MEDICAL WING", "cost": 40, "requires": ["precision"], "at": Vector2i(3, 2), "unlocks": ["icepack", "wind"]},
	"sharp": {"name": "SHARP OBJECTS", "cost": 55, "requires": ["medical"], "at": Vector2i(3, 3), "unlocks": ["leeches", "rosebush", "shredder"]},
	"labour": {"name": "LABOUR RELATIONS", "cost": 70, "requires": ["sharp"], "at": Vector2i(3, 4), "unlocks": ["example", "openmic", "riot", "goodcop", "ppv"]},
	"chaos": {"name": "STANDARDS & MALPRACTICE", "cost": 30, "requires": ["pilot"], "at": Vector2i(4, 1), "unlocks": ["slots", "wheel"]},
	"chaos2": {"name": "LIVE WITHOUT A NET", "cost": 55, "requires": ["chaos"], "at": Vector2i(4, 2), "unlocks": ["dare", "sudden"]},
	"shock": {"name": "SHOCK VALUE", "cost": 80, "requires": ["chaos2"], "at": Vector2i(4, 3), "unlocks": ["guillotine", "montage"]},
	"bloodsport": {"name": "BLOOD SPORT", "text": "A new format.", "cost": 120, "requires": ["shock"], "at": Vector2i(4, 4), "format": "bloodsport"},
	"water": {"name": "WATERWORKS", "cost": 35, "requires": ["pilot"], "at": Vector2i(5, 1), "unlocks": ["dunktank", "prod", "wavepool", "jumper"]},
	"electric": {"name": "THE ELECTRICIANS", "cost": 60, "requires": ["water"], "at": Vector2i(5, 2), "unlocks": ["toaster", "wirefloor", "tesla"]},
	"cooler": {"name": "THE WATER COOLER", "cost": 45, "requires": ["electric"], "at": Vector2i(5, 3), "unlocks": ["fanmail", "lunch", "phone", "medic"], "prop": "cooler"},
	# Sponsors.
	"sales1": {"name": "REGIONAL SALES", "text": "A second ad slot: every season can hold 2 sponsors.", "cost": 30, "requires": ["pilot"], "at": Vector2i(6, 1), "unlocks": ["ruler", "megaphone", "plasters", "frames"], "perks": {"sponsor_slots": 1}, "prop": "poster"},
	"sales2": {"name": "NATIONAL SALES", "text": "A third ad slot.", "cost": 55, "requires": ["sales1"], "at": Vector2i(6, 2), "unlocks": ["casino", "packed", "gym"], "perks": {"sponsor_slots": 1}},
	"sales3": {"name": "GLOBAL SALES", "cost": 85, "requires": ["sales2"], "at": Vector2i(6, 3), "unlocks": ["cola", "batteries", "carpet", "obituary", "agent"]},
	"slot4": {"name": "A FOURTH AD SLOT", "text": "Every season can hold a fourth sponsor.", "cost": 150, "requires": ["sales3"], "at": Vector2i(6, 4), "perks": {"sponsor_slots": 1}},
	# Rooms and corridors.
	"rooms1": {"name": "THE EAST WING", "cost": 30, "requires": ["pilot"], "at": Vector2i(7, 1), "unlocks": ["kitchen", "gantry"]},
	"rooms2": {"name": "THE WEST WING", "cost": 50, "requires": ["rooms1"], "at": Vector2i(7, 2), "unlocks": ["press"]},
	"rooms3": {"name": "THE BASEMENT", "cost": 70, "requires": ["rooms2"], "at": Vector2i(7, 3), "unlocks": ["dark"]},
	"corridors": {"name": "THE BACK CORRIDORS", "cost": 60, "requires": ["rooms3"], "at": Vector2i(7, 4), "unlocks": ["door", "tour", "catering"]},
	# The top of the ladder. Owning it is the loyal ending.
	"head": {"name": "HEAD OF PROGRAMMING", "text": "The top floor. All royalties are doubled, and the System reports to you.", "cost": 400, "requires": ["royalty1", "budget2", "sales3"], "at": Vector2i(3, 5), "centre": true, "perks": {"royalty_bonus": 1.0}, "prop": "office"},
	# The Backlot: more of everything the show is made of.
	"backlot": {"tree": "backlot", "name": "THE BACKLOT", "text": "A gate at the end of the car park, and a key. Everything behind it is yours to use.", "cost": 30, "requires": ["pilot"], "at": Vector2i(3, 0), "centre": true, "prop": "crate"},
	"editbay": {"tree": "backlot", "name": "THE EDIT BAY", "cost": 40, "requires": ["backlot"], "at": Vector2i(0, 1), "unlocks": ["scalpel", "replay"]},
	"finishing": {"tree": "backlot", "name": "FINISHING SCHOOL", "cost": 65, "requires": ["editbay"], "at": Vector2i(0, 2), "unlocks": ["finisher", "sympathy"]},
	"party": {"tree": "backlot", "name": "THE PARTY CUPBOARD", "cost": 40, "requires": ["backlot"], "at": Vector2i(1, 1), "unlocks": ["doubleornothing", "confetti"]},
	"rigging": {"tree": "backlot", "name": "HEAVY RIGGING", "cost": 60, "requires": ["party"], "at": Vector2i(1, 2), "unlocks": ["anvil", "blindfold", "stampede"]},
	"bar": {"tree": "backlot", "name": "THE GREEN ROOM BAR", "cost": 40, "requires": ["backlot"], "at": Vector2i(2, 1), "unlocks": ["spa", "cuecards"]},
	"union": {"tree": "backlot", "name": "UNION OVERTIME", "cost": 65, "requires": ["bar"], "at": Vector2i(2, 2), "unlocks": ["overtime", "encore"]},
	"brigade": {"tree": "backlot", "name": "THE FIRE BRIGADE", "cost": 40, "requires": ["backlot"], "at": Vector2i(3, 1), "unlocks": ["hose", "taser", "icebath"]},
	"glaziers": {"tree": "backlot", "name": "THE GLAZIERS", "cost": 55, "requires": ["brigade"], "at": Vector2i(3, 2), "unlocks": ["glass", "salt", "goodbye"]},
	"hr": {"tree": "backlot", "name": "HUMAN RESOURCES", "cost": 50, "requires": ["backlot"], "at": Vector2i(4, 1), "unlocks": ["pep", "scapegoat", "grouphug"], "prop": "plant"},
	"costumes": {"tree": "backlot", "name": "THE COSTUME DEPARTMENT", "text": "For the One-Man Show: two outfits for him, a suit and tie, and chef's whites. Dress him from his file.", "cost": 50, "requires": ["finishing"], "at": Vector2i(0, 3), "wardrobe": ["suit", "chef"]},
	"liveaudience": {"tree": "backlot", "name": "LIVE STUDIO AUDIENCE", "text": "A new format.", "cost": 90, "requires": ["hr"], "at": Vector2i(4, 2), "format": "liveaudience"},
	"telethon": {"tree": "backlot", "name": "THE TELETHON", "text": "A new format.", "cost": 90, "requires": ["liveaudience"], "at": Vector2i(4, 3), "format": "telethon"},
	"sets1": {"tree": "backlot", "name": "THE NORTH WING", "cost": 45, "requires": ["backlot"], "at": Vector2i(5, 1), "unlocks": ["gallery", "armoury"]},
	"sets2": {"tree": "backlot", "name": "THE ANNEX", "cost": 65, "requires": ["sets1"], "at": Vector2i(5, 2), "unlocks": ["ballpit", "lift"]},
	"sets3": {"tree": "backlot", "name": "THE CHAPEL", "cost": 70, "requires": ["sets2"], "at": Vector2i(5, 3), "unlocks": ["chapel"]},
	"passages1": {"tree": "backlot", "name": "THE PUBLIC ENTRANCE", "cost": 45, "requires": ["backlot"], "at": Vector2i(6, 1), "unlocks": ["fan", "vending", "understudy"]},
	"passages2": {"tree": "backlot", "name": "THE FUSE BOX", "cost": 60, "requires": ["passages1"], "at": Vector2i(6, 2), "unlocks": ["powercut", "escalator"]},
	"canteen": {"tree": "backlot", "name": "THE STAFF CANTEEN", "cost": 60, "requires": ["passages2"], "at": Vector2i(6, 3), "unlocks": ["audit", "visit", "merch", "stunts"]},
	"classifieds": {"tree": "backlot", "name": "THE CLASSIFIEDS", "cost": 50, "requires": ["backlot"], "at": Vector2i(7, 1), "unlocks": ["pharma", "swimwear", "earlybird"]},
	"primetime": {"tree": "backlot", "name": "PRIME TIME", "cost": 80, "requires": ["classifieds"], "at": Vector2i(7, 2), "unlocks": ["tabloid", "stopwatch", "bookies", "fanclub"]},
	# The Writers' Room: rarer cards, and how often the shop has them.
	"writers": {"tree": "writers", "name": "THE WRITERS' ROOM", "text": "A room with a whiteboard, no windows and a card for every idea anyone has had.", "cost": 40, "requires": ["pilot"], "at": Vector2i(1, 0), "centre": true, "unlocks": ["cameratwo"]},
	"draft1": {"tree": "writers", "name": "SECOND DRAFTS", "text": "Rare cards.", "cost": 60, "requires": ["writers"], "at": Vector2i(0, 1), "unlocks": ["surgeon", "intermission"]},
	"draft2": {"tree": "writers", "name": "THE PUNCH-UP", "text": "Rare cards.", "cost": 80, "requires": ["draft1"], "at": Vector2i(0, 2), "unlocks": ["shave", "earthquake"]},
	"stopper1": {"tree": "writers", "name": "THE SEASON ARC", "text": "Showstoppers.", "cost": 130, "requires": ["writers"], "at": Vector2i(1, 1), "unlocks": ["stuntdouble", "safetynet"]},
	"stopper2": {"tree": "writers", "name": "SWEEPS WEEK STUNTS", "text": "Showstoppers.", "cost": 170, "requires": ["stopper1"], "at": Vector2i(1, 2), "unlocks": ["bigredbutton", "ovation"]},
	"stopper3": {"tree": "writers", "name": "THE TWIST ENDING", "text": "A showstopper.", "cost": 210, "requires": ["stopper2"], "at": Vector2i(1, 3), "unlocks": ["revive"]},
	"pitch1": {"tree": "writers", "name": "A BETTER SLUSH PILE", "text": "The shop offers rare cards and showstoppers 50% more often.", "ranks": 2, "cost": 60, "requires": ["writers"], "at": Vector2i(2, 1), "perks": {"rarity_odds": 0.5}},
	"pitch2": {"tree": "writers", "name": "A FIRST-LOOK DEAL", "text": "The first card in every shop is uncommon or better.", "cost": 110, "requires": ["pitch1"], "at": Vector2i(2, 2), "perks": {"shop_floor": 1}},
	"pitch3": {"tree": "writers", "name": "THE HEADLINER", "text": "The extra card a SMASH puts in the shop is a showstopper, if you have unlocked one.", "cost": 180, "requires": ["pitch2"], "at": Vector2i(2, 3), "perks": {"smash_showstopper": 1}},
	"pitching": {"tree": "writers", "name": "THE PITCH MEETING", "text": "One card in every writers' pitch comes already punched up.", "cost": 70, "requires": ["writers"], "at": Vector2i(3, 1), "perks": {"pitch_punched": 1}},
	"whiteboard": {"tree": "writers", "name": "A BIGGER WHITEBOARD", "text": "Every pitch has 1 more card to choose from.", "cost": 90, "requires": ["pitching"], "at": Vector2i(3, 2), "perks": {"pitch_extra": 1}},
	"staffwriter": {"tree": "writers", "name": "A STAFF WRITER", "text": "The first card in every pitch is uncommon or better.", "cost": 110, "requires": ["whiteboard"], "at": Vector2i(3, 3), "perks": {"pitch_floor": 1}},
	# The Talent Agency: who turns up, and in what state.
	"agency": {"tree": "talent", "name": "THE TALENT AGENCY", "text": "A small office with a big rolodex. They know everyone who would sign anything.", "cost": 30, "requires": ["pilot"], "at": Vector2i(1, 0), "centre": true, "prop": "phone"},
	"scout1": {"tree": "talent", "name": "OPEN MIC NIGHTS", "cost": 30, "requires": ["agency"], "at": Vector2i(0, 1), "unlocks": ["ham", "hothead"]},
	"scout2": {"tree": "talent", "name": "THE REUNION CIRCUIT", "cost": 45, "requires": ["scout1"], "at": Vector2i(0, 2), "unlocks": ["hardy", "veteran"]},
	"scout3": {"tree": "talent", "name": "HARD CASES", "cost": 60, "requires": ["scout2"], "at": Vector2i(0, 3), "unlocks": ["stubborn", "brittle"]},
	"scout4": {"tree": "talent", "name": "THE FAN CONVENTIONS", "cost": 80, "requires": ["scout3"], "at": Vector2i(0, 4), "unlocks": ["loyal", "conductive", "beloved"]},
	"widernet": {"tree": "talent", "name": "A WIDER NET", "text": "Every casting call shows 1 more candidate.", "cost": 40, "requires": ["agency"], "at": Vector2i(1, 1), "perks": {"casting_extra": 1}},
	"headhunters": {"tree": "talent", "name": "HEADHUNTERS", "text": "The first candidate in every casting call arrives already known to the audience: their hits count 20% more from the start.", "cost": 60, "requires": ["widernet"], "at": Vector2i(1, 2), "perks": {"headhunters": 1}},
	"recast": {"tree": "talent", "name": "SECOND AUDITIONS", "text": "Once per casting call, you can send the candidates back and see a fresh set.", "cost": 80, "requires": ["headhunters"], "at": Vector2i(1, 3), "perks": {"recast": 1}},
	"physicals": {"tree": "talent", "name": "PRE-SHOW PHYSICALS", "text": "Every contestant arrives with 2 more health.", "cost": 50, "requires": ["agency"], "at": Vector2i(2, 1), "perks": {"newcomer_hp": 2}},
	"physio": {"tree": "talent", "name": "THE PHYSIO", "text": "Survivors heal 10% more between episodes.", "ranks": 2, "cost": 70, "requires": ["physicals"], "at": Vector2i(2, 2), "perks": {"heal": 0.1}},
	"physicals2": {"tree": "talent", "name": "VITAMINS", "text": "Every contestant arrives with another 2 health.", "cost": 100, "requires": ["physio"], "at": Vector2i(2, 3), "perks": {"newcomer_hp": 2}},
	"severance": {"tree": "talent", "name": "SEVERANCE", "text": "Writing a contestant out pays $15: the agency buys the contract back.", "ranks": 2, "cost": 35, "requires": ["agency"], "at": Vector2i(3, 1), "perks": {"write_out_pay": 15}},
	"retainers": {"tree": "talent", "name": "RETAINERS", "text": "Bribes cost 25% less.", "ranks": 2, "cost": 50, "requires": ["severance"], "at": Vector2i(3, 2), "perks": {"bribe_discount": 0.25}},
	"signing": {"tree": "talent", "name": "SIGNING BONUSES", "text": "Every season starts with $20 more.", "ranks": 2, "cost": 60, "requires": ["retainers"], "at": Vector2i(3, 3), "perks": {"budget": 20}},
	"quietword": {"tree": "talent", "name": "A QUIET WORD", "text": "The first bribe at every casting call is free.", "cost": 70, "requires": ["signing"], "at": Vector2i(3, 4), "perks": {"free_bribes": 1}},
	"handcuffs": {"tree": "talent", "name": "GOLDEN HANDCUFFS", "text": "A bribe takes 2 off a contestant's defiance, not 1.", "cost": 100, "requires": ["quietword"], "at": Vector2i(3, 5), "perks": {"bribe_power": 1}},
	"alumni": {"tree": "talent", "name": "WHERE ARE THEY NOW", "text": "People who got out of an earlier season alive (finalists of a renewed season, anyone written out, anyone who escaped) turn up at later casting calls, one a call, already known to the audience.", "cost": 60, "requires": ["headhunters"], "at": Vector2i(1, 4), "perks": {"alumni": 1}},
	"call_students": {"tree": "talent", "name": "FRESHERS' WEEK", "text": "Hoodies, beanies, backpacks and lab coats. More often Lucky or a Fainter.", "cost": 30, "requires": ["agency"], "at": Vector2i(4, 1), "unlocks": ["students"]},
	"call_office": {"tree": "talent", "name": "THE TEMP AGENCY", "text": "Shirts, ties, blazers and lanyards. More often Loyal, Jumpy or a Pleader.", "cost": 40, "requires": ["call_students"], "at": Vector2i(4, 2), "unlocks": ["office"]},
	"call_gym": {"tree": "talent", "name": "THE GYM NOTICEBOARD", "text": "Headbands, vests, shorts and tracksuits. More often Tough or Hardy.", "cost": 50, "requires": ["call_office"], "at": Vector2i(4, 3), "unlocks": ["gym"]},
	"call_trades": {"tree": "talent", "name": "THE LOADING DOCK", "text": "Hard hats, hi-vis, overalls and aprons. More often Tough, a Hothead or Conductive.", "cost": 30, "requires": ["agency"], "at": Vector2i(5, 1), "unlocks": ["trades"]},
	"call_bingo": {"tree": "talent", "name": "THE BINGO HALL", "text": "Cardigans, bowler hats and reading glasses. More often a Veteran or Stubborn, and more often Fragile or Brittle.", "cost": 40, "requires": ["call_trades"], "at": Vector2i(5, 2), "unlocks": ["bingo"]},
	"call_showbiz": {"tree": "talent", "name": "DRAMA SCHOOL", "text": "Sunglasses, scarves, berets and spots. More often a Ham, Dramatic or Beloved.", "cost": 50, "requires": ["call_bingo"], "at": Vector2i(5, 3), "unlocks": ["showbiz"]},
	"chair4": {"tree": "talent", "name": "A FOURTH CHAIR", "text": "Your group is 4 contestants, not 3. The network expects a little more of a fuller stage.", "cost": 40, "requires": ["agency"], "at": Vector2i(7, 1), "perks": {"chairs": 1}},
	"chair5": {"tree": "talent", "name": "A FIFTH CHAIR", "text": "Your group is 5 contestants. The network expects a little more again.", "cost": 80, "requires": ["chair4"], "at": Vector2i(7, 2), "perks": {"chairs": 1}},
	"props1": {"tree": "talent", "name": "THE PROP CUPBOARD", "text": "The shop offers one prop a visit. Hand it to a survivor and it is theirs until they leave the show.", "cost": 45, "requires": ["agency"], "at": Vector2i(6, 1), "unlocks": ["helmet", "padding", "lanyard"]},
	"props2": {"tree": "talent", "name": "THE STUNT COORDINATOR", "cost": 65, "requires": ["props1"], "at": Vector2i(6, 2), "unlocks": ["mic", "charm"]},
	"props3": {"tree": "talent", "name": "THE ARMOURY KEY", "cost": 90, "requires": ["props2"], "at": Vector2i(6, 3), "unlocks": ["sword", "shield"]},
	# Your desk: how you play.
	"yourdesk": {"tree": "desk", "name": "YOUR DESK", "text": "Desk 03. A chair, a wall of monitors and a drawer that sticks. Everything on it can be better.", "cost": 40, "requires": ["pilot"], "at": Vector2i(2, 0), "centre": true, "prop": "sets"},
	"coldopen": {"tree": "desk", "name": "A LONGER COLD OPEN", "text": "+1 airtime in the first room of every episode.", "cost": 90, "requires": ["yourdesk"], "at": Vector2i(0, 1), "perks": {"airtime_first": 1}},
	"freshcues": {"tree": "desk", "name": "FRESH CUE CARDS", "text": "Draw 1 more card in every new room.", "cost": 120, "requires": ["coldopen"], "at": Vector2i(0, 2), "perks": {"draw": 1}},
	"bigfinish": {"tree": "desk", "name": "THE BIG FINISH", "text": "+1 airtime on the Finale Stage.", "cost": 150, "requires": ["freshcues"], "at": Vector2i(0, 3), "perks": {"airtime_last": 1}},
	"moneyshot": {"tree": "desk", "name": "THE MONEY SHOT", "text": "A contestant left at exactly 1 HP pays 10% more.", "ranks": 5, "cost": 60, "requires": ["yourdesk"], "at": Vector2i(1, 1), "perks": {"brink_pay": 0.1}, "prop": "neon"},
	"reaction": {"tree": "desk", "name": "REACTION SHOTS", "text": "Gasps pay 10% more.", "ranks": 3, "cost": 70, "requires": ["moneyshot"], "at": Vector2i(1, 2), "perks": {"gasp_pay": 0.1}},
	"adrates": {"tree": "desk", "name": "AD RATES", "text": "Episodes earn 10% more budget from their viewers.", "ranks": 3, "cost": 45, "requires": ["yourdesk"], "at": Vector2i(2, 1), "perks": {"budget_rate": 0.1}},
	"discount": {"tree": "desk", "name": "TRADE DISCOUNT", "text": "Cards and sponsors cost 10% less in the shop.", "ranks": 2, "cost": 60, "requires": ["adrates"], "at": Vector2i(2, 2), "perks": {"shop_discount": 0.1}},
	"secondlook": {"tree": "desk", "name": "A SECOND LOOK", "text": "The first set of new offers in every shop visit is free.", "cost": 70, "requires": ["discount"], "at": Vector2i(2, 3), "perks": {"free_reroll": 1}},
	"tailors": {"tree": "desk", "name": "IN-HOUSE TAILORS", "text": "Cutting and stitching cost half as much.", "cost": 80, "requires": ["secondlook"], "at": Vector2i(2, 4), "perks": {"service_discount": 0.5}},
	"sharper": {"tree": "desk", "name": "SHARPER PROPS", "text": "One Pit of Mild Regret in the house deck becomes a Snapping Mimic.", "cost": 50, "requires": ["yourdesk"], "at": Vector2i(3, 1), "deck": {"remove": ["pit"], "add": ["mimic"]}},
	"thirdlaser": {"tree": "desk", "name": "A THIRD LASER", "text": "The house deck gains a Precision Laser.", "cost": 70, "requires": ["sharper"], "at": Vector2i(3, 2), "deck": {"add": ["laser"]}},
	"lean": {"tree": "desk", "name": "A LEAN CREW", "text": "A Pit of Mild Regret leaves the house deck: a thinner deck draws its best cards more often.", "cost": 60, "requires": ["thirdlaser"], "at": Vector2i(3, 3), "deck": {"remove": ["pit"]}},
	"standing": {"tree": "desk", "name": "A STANDING DEAL", "text": "Every season starts with one sponsor already signed, picked at random from the ones you have unlocked.", "cost": 140, "requires": ["lean"], "at": Vector2i(3, 4), "perks": {"start_sponsor": 1}, "prop": "contract"},
	"bluepencil": {"tree": "desk", "name": "THE BLUE PENCIL", "text": "Once a season the shop cuts a card out of your deck for free, Cutting Room or no Cutting Room.", "ranks": 3, "cost": 50, "requires": ["yourdesk"], "at": Vector2i(5, 1), "perks": {"free_cuts": 1}},
	"bulk": {"tree": "desk", "name": "A BULK ORDER", "text": "The first card you buy in every shop is half price.", "cost": 70, "requires": ["bluepencil"], "at": Vector2i(5, 2), "perks": {"first_card_discount": 0.5}},
	"loyalty": {"tree": "desk", "name": "A LOYALTY CARD", "text": "Sponsors cost 25% less to sign.", "cost": 90, "requires": ["bulk"], "at": Vector2i(5, 3), "perks": {"sponsor_discount": 0.25}},
	"spike": {"tree": "desk", "name": "THE SPIKE", "text": "Once every visit to the shop, spike a card on offer: it is never offered again this season, in the shop or the pitch, and another takes its place.", "ranks": 2, "cost": 60, "requires": ["loyalty"], "at": Vector2i(5, 4), "perks": {"spikes": 1}},
	"onhold": {"tree": "desk", "name": "ON HOLD", "text": "Put a card on offer on hold: it waits for you in every shop until you buy it or let it go.", "cost": 90, "requires": ["spike"], "at": Vector2i(5, 5), "perks": {"hold": 1}},
	# Starting decks: what a season is about, chosen before it starts.
	"kit_wired": {"tree": "desk", "name": "WET & WIRED", "text": "A new deck to start a season with.", "cost": 50, "requires": ["yourdesk"], "at": Vector2i(6, 1), "starter": "wired"},
	"kit_slowburn": {"tree": "desk", "name": "THE SLOW BURN", "text": "A new deck to start a season with.", "cost": 60, "requires": ["kit_wired"], "at": Vector2i(6, 2), "starter": "slowburn"},
	"kit_surgeons": {"tree": "desk", "name": "THE SURGEON'S KIT", "text": "A new deck to start a season with.", "cost": 70, "requires": ["kit_slowburn"], "at": Vector2i(6, 3), "starter": "surgeons"},
	"kit_rollers": {"tree": "desk", "name": "HIGH ROLLERS", "text": "A new deck to start a season with.", "cost": 80, "requires": ["kit_surgeons"], "at": Vector2i(6, 4), "starter": "rollers"},
	"kit_crowd": {"tree": "desk", "name": "CROWD WORK", "text": "A new deck to start a season with.", "cost": 90, "requires": ["kit_rollers"], "at": Vector2i(6, 5), "starter": "crowd"},
	"softlaunch": {"tree": "desk", "name": "A SOFT LAUNCH", "text": "The first episode's target is 20% lower.", "cost": 50, "requires": ["yourdesk"], "at": Vector2i(4, 1), "perks": {"soft_launch": 0.2}},
	"scheduling": {"tree": "desk", "name": "A FRIEND IN SCHEDULING", "text": "The other desks draw 5% fewer viewers.", "ranks": 3, "cost": 60, "requires": ["softlaunch"], "at": Vector2i(4, 2), "perks": {"rival_drag": 0.05}, "prop": "clock"},
	"stay": {"tree": "desk", "name": "A STAY OF EXECUTION", "text": "Once a season, missing a target by less than 10% isn't a cancellation.", "ranks": 2, "cost": 150, "requires": ["scheduling"], "at": Vector2i(4, 3), "perks": {"stays": 1}},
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
