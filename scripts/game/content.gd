class_name Content
extends RefCounted

## The One-Man Show's data (a prototype format).
const Solo := preload("res://scripts/game/solo.gd")

## Every card, sponsor, room, perk and number the game runs on, in one place
## so tuning means editing this file.
##
## Cards, sponsors, rooms, perks, encounters and backstage events carry a
## "tier". Tier 0 is what a new showrunner starts with; anything higher has
## to be unlocked by a node on one of the trees (scripts/game/network.gd),
## by id. See available().

## The biggest group a desk can run. A new showrunner has STARTING_GROUP
## chairs, and the Talent Agency adds the rest (Season.group_size). A
## season with no profile behind it has them all.
const GROUP_SIZE := 5
const STARTING_GROUP := 3
## What the episode targets are multiplied by for a group of each size: the
## network expects more of a fuller stage.
const GROUP_TARGET_SCALE := {1: Solo.TARGET_SCALE, 3: 0.8, 4: 0.9, 5: 1.0}
const CAST_SIZE := 100
const EPISODE_TARGETS: Array[int] = [120000, 150000, 215000, 200000]
const AIRTIME_PER_ROOM := 3
const OPENING_HAND := 5
const DRAW_PER_ROOM := 2
const MAX_HAND := 8
## Survivors heal this share of their max HP between episodes.
const HEAL_BETWEEN_EPISODES := 0.3
## Survive this many episodes to become a star.
const STAR_FAME := 2
## Defiance is a contestant's grudge against the show. Stars gain 1 for every
## episode they survive; everyone gains 1 when they watch someone die;
## corridor choices push it either way; a heal card or a bribe eases it.
## From DEFIANCE_TO_ACT, a contestant may act against the show on entering a
## room, with DEFIANCE_ACT_CHANCE per point of defiance (never more than
## MAX_ACT_CHANCE). What they do depends on how defiant they are: see
## DEFIANCE_TIERS. At ESCAPE_DEFIANCE they may make a run for it, and a
## star with SHOWDOWN_DEFIANCE may call the season's showdown.
const DEFIANCE_TO_ACT := 1
const DEFIANCE_ACT_CHANCE := 0.2
const MAX_ACT_CHANCE := 0.8
const ESCAPE_DEFIANCE := 4
const SHOWDOWN_DEFIANCE := 2
## The ladder: a contestant acts from the highest tier their defiance has
## reached ("from"), so a small grudge is a small nuisance and a big one is
## real trouble. "text" is what that tier does, for the screen. The acts
## (see Episode._defiant_acts):
##   sulk      their own hits count SULK_PENALTY less for the room;
##   rally     everyone heals 2;
##   sabotage  a card from your hand is discarded;
##   shield    another contestant's next hit is blocked;
##   mic       1 less airtime in the room;
##   camera    someone's camera is covered: no vitals for the room;
##   run       land a hit on them in the room or they leave the show alive;
##   incite    everyone else's defiance rises by 1;
##   wreck     two cards from your hand are discarded.
const DEFIANCE_TIERS: Array[Dictionary] = [
	{"from": 1, "name": "SULLEN", "acts": ["sulk", "rally"], "text": "sulk (their hits count 25% less for the room) or rally the group (everyone heals 2)"},
	{"from": 2, "name": "DEFIANT", "acts": ["sabotage", "shield", "mic", "camera"], "text": "sabotage one of your cards, shield another contestant from their next hit, steal the mic (1 less airtime) or cover a camera"},
	{"from": 4, "name": "MUTINOUS", "acts": ["run", "incite", "wreck"], "text": "make a run for it, stir up the others (everyone else's defiance rises by 1) or wreck two of your cards"},
]
const SULK_PENALTY := 0.25
## A defiant act in a few words, for the monitor of someone planning it.
const ACT_WORDS := {
	"sulk": "SULK", "rally": "RALLY THE GROUP", "sabotage": "SABOTAGE A CARD", "shield": "SHIELD SOMEONE", "mic": "STEAL THE MIC",
	"camera": "COVER A CAMERA", "run": "RUN FOR IT", "incite": "STIR UP THE OTHERS", "wreck": "WRECK TWO CARDS",
}
## A sponsor may borrow a popular contestant for a segment: on the way into
## a room (never the last), one contestant at most is taken off the floor
## and can't be targeted there, and the sponsor pays SEGMENT_PAY for the
## time. It needs a sponsor. The chance is SEGMENT_CHANCE for each point of
## popularity (episodes survived, plus FAVOURITE_POPULARITY for the
## audience's favourite), up to MAX_SEGMENT_CHANCE; the most popular is
## asked first.
const SEGMENT_CHANCE := 0.06
const MAX_SEGMENT_CHANCE := 0.3
const FAVOURITE_POPULARITY := 2
const SEGMENT_PAY := 10
## Unrest is the group's defiance added up. It is named by the highest of
## these it has reached, and at the last of them the group mutinies (once an
## episode): one of MUTINIES happens, and everyone's defiance drops by
## MUTINY_RELIEF.
const UNREST_LEVELS: Array[int] = [0, 3, 6, 10]
const UNREST_NAMES: Array[String] = ["CALM", "RESTLESS", "DEFIANT", "MUTINY"]
const MUTINIES: Array[String] = ["strike", "blackout", "barricade"]
const MUTINY_RELIEF := 2
## Viewers per point of spectacle (damage taken, with bonuses).
const VIEWERS_PER_SPECTACLE := 1000
## A death pays its spectacle once at this multiplier (the shock), then the
## contestant is gone.
const SHOCK_MULTIPLIER := 1.5
## Surviving a hit that could have killed adds this to a contestant's payout
## per point of kill chance: a 40% chance survived pays +120%. At 3, a gamble
## pays for itself this episode up to a two-in-three kill chance and is worth
## most at one in three. What a death costs in later episodes is on top.
const GASP_PER_KILL_CHANCE := 3.0
## The 1 HP jackpot pays in full only for a nail-biter: someone who has
## survived a roll tonight that could have killed them (a gasp of at least
## NAILBITER_GASP, which a 5% kill chance pays). Walked down to 1 HP without
## a scare, they pay SAFE_JACKPOT_SHARE of it: x5, what "barely breathing"
## pays anyway.
const NAILBITER_GASP := 0.15
const SAFE_JACKPOT_SHARE := 0.5
## Surviving a hit with at least LEGEND_RISK chance of killing makes a
## contestant a legend for the rest of the season: each time, their hits
## count LEGEND_BONUS more.
const LEGEND_RISK := 0.3
const LEGEND_BONUS := 0.15
## The buzz: one multiplier on the whole episode's viewers, built during it.
## It starts at x1 and each of these moments adds its share: "scare" for
## surviving a roll that could have killed them (a gasp of NAILBITER_GASP or
## more), "jackpot" the first time a scared contestant is left at exactly
## 1 HP, and "payoff" for a set-up played from the hand (a chill, a soaking,
## bleeding, terror) used up by the hit it was set up for.
const BUZZ := {"scare": 0.1, "jackpot": 0.15, "payoff": 0.1}
## What the audience is still talking about next week: this share of the
## buzz an episode ends with above x1 is where the next one starts.
const BUZZ_CARRY := 0.5
## The first missed targets of a season (WARNINGS of them) are warnings, not
## cancellations; the episode after one has a target WARNING_TARGET_RISE
## higher.
const WARNINGS := 1
const WARNING_TARGET_RISE := 0.1
## The sweeps ladder: once a showrunner has been renewed, a season can be
## played at a sweeps level, up to one above the highest they have renewed
## at. Each level adds its hardship to every one below it, and the season
## pays SWEEPS_ROYALTIES more royalties for each level. A hardship is
## made of: "target" (every target higher by that share), "no_warning",
## "prices" (the shop's cards, sponsors and props dearer by that share),
## "newcomer_hp" (added to every contestant's health, never below
## SWEEPS_MIN_HP), "early_cut_in" (episodes earlier the other desks start
## cutting in), "hand" (cards in every opening hand), "rivals" (the other
## desks draw that share more), "defiance" (everyone arrives with it),
## "heal" (added to the share survivors heal between episodes) and
## "finale_target" (the finale's target higher again by that share).
##
## Clearing a level (renewing a season played at it) earns its "reward":
## {name, text, perks}, a perk every season has from then on, at any level
## (Profile.perk). These are what used to be bought on the tree to make
## every season easier: the ladder is where the game gets easier, by
## getting harder first.
const SWEEPS: Array[Dictionary] = [
	{"name": "TIGHTER TARGETS", "text": "Every target is 10% higher.", "target": 0.1, "reward": {"name": "PETTY CASH", "text": "Every season starts with $20 more.", "perks": {"budget": 20}}},
	{"name": "NO WARNINGS", "text": "The first missed target cancels the show, like any other.", "no_warning": true, "reward": {"name": "THE BLUE PENCIL", "text": "Once a season the shop cuts a card out of your deck for free.", "perks": {"free_cuts": 1}}},
	{"name": "OVERHEADS", "text": "Cards, sponsors and props cost 20% more.", "prices": 0.2, "reward": {"name": "TRADE DISCOUNT", "text": "Cards and sponsors cost 10% less in the shop.", "perks": {"shop_discount": 0.1}}},
	{"name": "THINNER CONTESTANTS", "text": "Contestants arrive with 2 less health.", "newcomer_hp": -2, "reward": {"name": "PRE-SHOW PHYSICALS", "text": "Every contestant arrives with 2 more health.", "perks": {"newcomer_hp": 2}}},
	{"name": "EARLY CUT-INS", "text": "The other desks cut in from the second episode, not the third.", "early_cut_in": 1, "reward": {"name": "A THIRD AD SLOT", "text": "Every season can hold one more sponsor.", "perks": {"sponsor_slots": 1}}},
	{"name": "SHORT-STAFFED", "text": "Every episode opens with 1 fewer card in hand.", "hand": -1, "reward": {"name": "CRAFT SERVICES", "text": "Survivors heal 10% more between episodes.", "perks": {"heal": 0.1}}},
	{"name": "HUNGRY RIVALS", "text": "The other desks draw 15% more viewers.", "rivals": 0.15, "reward": {"name": "THE MONEY SHOT", "text": "A contestant left at exactly 1 HP pays 10% more.", "perks": {"brink_pay": 0.1}}},
	{"name": "OLD GRUDGES", "text": "Everyone arrives with 1 defiance.", "defiance": 1, "reward": {"name": "BETTER LAWYERS", "text": "All royalties +25%.", "perks": {"royalty_bonus": 0.25}}},
	{"name": "SLOW HEALING", "text": "Survivors heal 20% of their health between episodes, not 30%.", "heal": -0.1, "reward": {"name": "FASTER RUNNERS", "text": "Every episode opens with 1 more card in hand.", "perks": {"hand": 1}}},
	{"name": "SWEEPS WEEK", "text": "Every target another 10% higher, and the finale's 15% on top.", "target": 0.1, "finale_target": 0.15, "reward": {"name": "A STAY OF EXECUTION", "text": "Once a season, missing a target by less than 10% isn't a cancellation.", "perks": {"stays": 1}}},
]
const SWEEPS_ROYALTIES := 0.1
const SWEEPS_MIN_HP := 6
## Share of hits a Lucky contestant dodges, and the share of the dodged
## hit's damage that still counts as spectacle: the crowd loves a near miss.
const LUCKY_DODGE_CHANCE := 0.25
const LUCKY_DODGE_SPECTACLE := 0.5
## At this HP or less a Pleader begs and a Jumpy contestant panics.
const NERVE_HP := 5
## A hit that leaves a Fainter at this HP or less knocks them out for the room.
const FAINT_HP := 3
## What an episode's viewers are worth to the shop: BUDGET_RATE times the
## square root of the thousands watching (budget_for()). The first viewers
## are worth the most and every extra thousand a little less, so a huge
## night pays well without paying for the whole shop: 50,000 viewers is
## $28, 200,000 is $57, 500,000 is $89.
const BUDGET_RATE := 4.0
## Ad slots: a new showrunner's season holds SPONSOR_SLOTS sponsors and the
## Network's sales branch adds the rest, up to MAX_SPONSOR_SLOTS. A season
## made without a profile (today's broadcast, the tests, the sim) has
## OPEN_SPONSOR_SLOTS.
const SPONSOR_SLOTS := 1
const OPEN_SPONSOR_SLOTS := 3
const MAX_SPONSOR_SLOTS := 4
## Beating an episode's target by a lot has a name and a reward in the shop
## that follows: free rerolls and extra cards on offer. "at" is viewers as
## a share of the target; the best tier reached is the one that counts.
## Retired by the subtraction pass (docs/research/DEPTH_REVIEW.md): the
## multipliers that just happen, and what only existed for them (the
## close-up, the audience's favourite, overexposure, fame's bonus, and the
## perks and sponsors that only multiplied). Kept so old saves load; never
## offered again.
const RETIRED: Array[String] = ["cameratwo", "press", "tabloid", "agent", "swimwear", "reboot", "focusgroup", "jaded", "strike", "dramatic", "pleader", "hothead"]
## The kit of production tools a season can hold (Season.kit).
const KIT_SIZE := 3
const RATINGS_TIERS: Array[Dictionary] = [
	{"id": "hit", "name": "A HIT", "at": 1.5, "rerolls": 1, "cards": 0, "buzz": 0.05, "text": "next week's buzz starts 5% higher, and the shop's first reroll is free if it's open"},
	{"id": "smash", "name": "A SMASH", "at": 2.0, "rerolls": 1, "cards": 1, "tool": true, "buzz": 0.1, "shop": true, "text": "the shop opens tonight, shop night or not, with one more card on offer and a free reroll; a tool for your kit; and next week's buzz starts 10% higher"},
]
## A new showrunner's first day (Season.first_day): the hand their first
## room is dealt, the three contestants waiting for them (one Lucky, to
## show a dodge, and one who arrives with a grudge, to show defiance), the
## rooms, and the one corridor with something in it
## (the room the group is leaving, and the encounter). Their producer
## talks them through it (scripts/ui/orientation.gd).
const ORIENTATION_HAND: Array[String] = ["blade", "laser", "pit", "bandage", "frost"]
const FIRST_DAY_SEED := 1313
## The guided first episode's target, whatever the season's first one is:
## the producer is teaching, not testing.
const FIRST_DAY_TARGET := 40000
const FIRST_DAY_CAST: Array[Dictionary] = [
	{"name": "Barry Thistlewood", "quirk": "was told there'd be parking", "perk": "plain", "hp": 24},
	{"name": "Gus Pennywhistle", "quirk": "came with a coupon", "perk": "lucky", "hp": 18},
	{"name": "Priya Fenwick", "quirk": "thought this was a cooking show", "perk": "plain", "hp": 20, "defiance": 1},
]
const FIRST_DAY_ROOMS: Array[String] = ["green", "blades", "splash", "finale"]
const FIRST_DAY_ENCOUNTERS := {1: "rivals"}
## Each death in a season pays this share of what the one before it paid.
const SHOCK_FATIGUE := 0.8
## The audience's favourite (retired in the subtraction pass): what their
## death took off the episode, for old saves' sake.
const FAVOURITE_PENALTY := 0.25
## A casting call shows this many more candidates than there are places.
const CASTING_EXTRA := 2
## Other showrunners' desks. After each episode the desk with the fewest
## viewers this season is cancelled, and that can be yours.
const RIVAL_DESKS := 5
## From the third episode another desk cuts into your feed once an episode:
## as the group walks into one of the later rooms, its showrunner plays a
## hazard on one of your contestants, picked at random. This is the card
## they play in each episode (counted from 0), "" for none.
const CUT_IN_CARDS: Array[String] = ["", "", "pit", "mimic"]
## Shop services: cutting a card from the deck, rerolling the offers (the
## price rises with each reroll in one visit), and settling a star's
## defiance. The deck can't be cut below MIN_DECK cards.
const CUT_PRICE := 20
const STITCH_PRICE := 40
const REROLL_PRICE := 10
## A bribe takes 1 off a contestant's defiance. Their first costs
## BRIBE_PRICE, and each one after that costs them BRIBE_STEP more, for the
## rest of the season: they learn what they are worth.
const BRIBE_PRICE := 10
const BRIBE_STEP := 10
const MIN_DECK := 8

## What the defiance sponsors pay: Riot Gear Rentals adds this share of the
## episode's viewers per point of unrest at the end, and Pay-Per-View
## Uprisings adds this many viewers when the group mutinies.
const RIOT_PER_UNREST := 0.04
const PPV_VIEWERS := 40000

## target: "one" (pick a contestant), "all" (everyone standing), "none" (the room).
## Damage: "min"/"max" (a roll), "coin" (that much or nothing), "half" (half
## their HP, ignoring perks), "extremes" (rolls only min or max), "shock"
## (doubled on the wet). Statuses put on the target: "chill", "bleed", "wet",
## "fear". Room effects: "room_bonus", "gasp_bonus", "death_bonus". Defiance:
## "calm" (the target loses that much), "rile" (the target gains it), "cow"
## (everyone else loses it), "rile_all" (everyone gains it). More damage
## rules: "finish" (at that HP or less they drop to exactly 1 HP, ignoring
## perks; otherwise nothing), "per_bleed" (that much for each point of
## bleeding). And the rest: "replay" (the last hit they took counts for
## spectacle again, times that), "draw" (cards drawn), "airtime" (added to
## this room), "recall" (the last card played comes back to the hand),
## "closeup" (the room's close-up moves to the target), "insured" (the hit
## never takes the last point of health), "refresh" (nobody is overexposed
## any more), "brink" (the chance each target is left at exactly 1 HP: the
## rest of the time they die), "safety_net" (for the room, a hit that would
## kill leaves them at 1 HP), "hype" (added to every living contestant's
## payout, as a share) and "revive" (the last contestant to die this
## episode gets up at that much HP).
##
## Every card has a "rarity", an index into RARITIES: how often the shop
## offers it, and the mark on the card. Common and uncommon cards are the
## stock of the show. Rare ones change how a room is played. A showstopper
## changes how an episode is played. The Writers' Room (a tree on the
## Network) unlocks the newest of each.
## The rarities, commonest first: the name, and how likely the shop is to
## offer one (against the others it could offer).
const RARITIES: Array[Dictionary] = [
	{"name": "COMMON", "weight": 60.0},
	{"name": "UNCOMMON", "weight": 28.0},
	{"name": "RARE", "weight": 10.0},
	{"name": "SHOWSTOPPER", "weight": 2.0},
]
## The rarity a SMASH's extra card is at least, when there is one to offer.
const SMASH_RARITY := 2
const CARDS := {
	"blade": {"name": "Swinging Blade", "cost": 1, "min": 3, "max": 7, "target": "one", "text": "3-7 damage.", "rarity": 0, "price": 20, "tier": 0},
	"pit": {"name": "Pit of Mild Regret", "cost": 1, "min": 2, "max": 4, "target": "one", "text": "2-4 damage.", "rarity": 0, "price": 15, "tier": 0},
	"laser": {"name": "Precision Laser", "cost": 1, "min": 2, "max": 2, "target": "one", "text": "Exactly 2 damage. Surgical.", "rarity": 1, "price": 30, "tier": 0},
	"mimic": {"name": "Snapping Mimic", "cost": 1, "min": 4, "max": 6, "target": "one", "text": "4-6 damage.", "rarity": 0, "price": 25, "tier": 0},
	"wrecking": {"name": "Wrecking Ball", "cost": 2, "min": 6, "max": 12, "target": "one", "text": "6-12 damage. Subtle.", "rarity": 0, "price": 35, "tier": 0},
	"frost": {"name": "Frost Vent", "cost": 1, "min": 1, "max": 3, "chill": 3, "target": "one", "text": "1-3 damage. Their next hit deals +3.", "rarity": 1, "price": 30, "tier": 0},
	"coin": {"name": "Rigged Coin", "cost": 1, "coin": 10, "target": "one", "text": "50%: 10 damage. 50%: nothing. Fun!", "rarity": 0, "price": 25, "tier": 0},
	"papercuts": {"name": "Paper Cut Storm", "cost": 1, "min": 1, "max": 2, "target": "all", "text": "1-2 damage to everyone.", "rarity": 0, "price": 25, "tier": 0},
	"flame": {"name": "Flame Jet", "cost": 1, "min": 1, "max": 4, "target": "all", "text": "1-4 damage to everyone.", "rarity": 0, "price": 35, "tier": 0},
	"ceiling": {"name": "Collapsing Ceiling", "cost": 3, "min": 3, "max": 6, "target": "all", "text": "3-6 damage to everyone.", "rarity": 1, "price": 45, "tier": 0},
	"bandage": {"name": "Bandage Drone", "cost": 1, "heal_min": 3, "heal_max": 6, "target": "one", "text": "Heal 3-6. Stops bleeding.", "rarity": 0, "price": 20, "tier": 0},
	"medic": {"name": "Medic Intern", "cost": 2, "heal_min": 1, "heal_max": 3, "target": "all", "text": "Heal everyone 1-3. He's trying his best.", "rarity": 0, "price": 30, "tier": 0},
	"guilt": {"name": "Guilt Trip", "cost": 0, "spotlight": 1.0, "target": "one", "text": "No damage. Their hits this room count double.", "rarity": 1, "price": 30, "tier": 0},
	"laugh": {"name": "Laugh Track", "cost": 1, "room_bonus": 0.5, "target": "none", "text": "Every hit this room is worth +50% spectacle.", "rarity": 1, "price": 30, "tier": 0},
	# Precision: land exactly where you mean to.
	"tack": {"name": "Tack on the Chair", "cost": 0, "min": 1, "max": 1, "target": "one", "text": "Exactly 1 damage.", "rarity": 1, "price": 35, "tier": 0},
	"half": {"name": "Measured Drop", "cost": 2, "half": true, "target": "one", "text": "Half their HP, rounded down. Ignores perks.", "rarity": 1, "price": 40, "tier": 1},
	"trustfall": {"name": "Trust Fall", "cost": 1, "min": 1, "max": 1, "target": "all", "text": "Exactly 1 damage to everyone.", "rarity": 0, "price": 25, "tier": 1},
	# Chaos: wide rolls and big gasps.
	"mystery": {"name": "Mystery Box", "cost": 1, "min": 1, "max": 12, "target": "one", "text": "1-12 damage. Nobody knows.", "rarity": 0, "price": 25, "tier": 0},
	"dice": {"name": "Loaded Dice", "cost": 1, "min": 1, "max": 6, "extremes": true, "target": "one", "text": "1 damage or 6. Nothing between.", "rarity": 0, "price": 25, "tier": 0},
	"dare": {"name": "The Dare", "cost": 0, "fear": true, "target": "one", "text": "No damage. Terrified this room: hits roll lowest or highest.", "rarity": 1, "price": 25, "tier": 2},
	"sudden": {"name": "Sudden Death Round", "cost": 1, "gasp_bonus": 1.0, "target": "none", "text": "Gasps this room pay double.", "rarity": 1, "price": 35, "tier": 2},
	# Yo-yo: patch them up and hurt them again.
	"adrenaline": {"name": "Adrenaline Shot", "cost": 1, "heal_min": 2, "heal_max": 4, "spotlight": 0.5, "target": "one", "text": "Heal 2-4. Their hits this room count +50%.", "rarity": 1, "price": 30, "tier": 0},
	"wind": {"name": "Second Wind", "cost": 2, "heal_min": 8, "heal_max": 12, "target": "one", "text": "Heal 8-12. Back on your feet!", "rarity": 1, "price": 35, "tier": 2},
	# Water and electricity.
	"bucket": {"name": "Bucket of Water", "cost": 0, "min": 1, "max": 1, "wet": true, "target": "one", "text": "1 damage. They're wet.", "rarity": 0, "price": 25, "tier": 0},
	"sprinklers": {"name": "Sprinkler Test", "cost": 1, "wet": true, "target": "all", "text": "No damage. Everyone is wet.", "rarity": 0, "price": 20, "tier": 0},
	"buzzer": {"name": "Joy Buzzer", "cost": 1, "min": 2, "max": 3, "shock": true, "target": "one", "text": "2-3 shock damage. Double on the wet.", "rarity": 0, "price": 25, "tier": 0},
	"toaster": {"name": "Bathtub Toaster", "cost": 2, "min": 4, "max": 8, "shock": true, "target": "one", "text": "4-8 shock damage. Double on the wet.", "rarity": 1, "price": 35, "tier": 2},
	"wirefloor": {"name": "Live Wire Floor", "cost": 2, "min": 1, "max": 3, "shock": true, "target": "all", "text": "1-3 shock damage to everyone. Double on the wet.", "rarity": 1, "price": 40, "tier": 2},
	# Bleed: damage that keeps coming, room after room.
	"razor": {"name": "Razor Wire", "cost": 1, "min": 1, "max": 2, "bleed": 1, "target": "one", "text": "1-2 damage. They bleed 1 entering each room.", "rarity": 0, "price": 25, "tier": 0},
	"leeches": {"name": "Leech Tank", "cost": 1, "bleed": 2, "target": "one", "text": "No damage now. They bleed 2 entering each room.", "rarity": 1, "price": 30, "tier": 2},
	# Shock value: deaths as a business plan.
	"guillotine": {"name": "Budget Guillotine", "cost": 2, "min": 8, "max": 16, "target": "one", "text": "8-16 damage. It was on sale.", "rarity": 1, "price": 35, "tier": 2},
	# The Backlot's props: more of everything.
	"scalpel": {"name": "Surgical Strike", "cost": 2, "min": 3, "max": 3, "target": "one", "text": "Exactly 3 damage.", "rarity": 1, "price": 35, "tier": 3},
	"finisher": {"name": "The Finishing Touch", "cost": 2, "finish": 4, "target": "one", "text": "At 4 HP or less: down to exactly 1 HP. Else nothing.", "rarity": 2, "price": 45, "tier": 3},
	"replay": {"name": "Slow-Motion Replay", "cost": 1, "replay": 1.0, "target": "one", "text": "No damage. The last hit they took counts for spectacle again.", "rarity": 1, "price": 35, "tier": 3},
	"sympathy": {"name": "Sympathy Vote", "cost": 1, "spotlight": 0.5, "calm": 1, "target": "one", "text": "No damage. Hits on them +50% this room. Defiance -1.", "rarity": 1, "price": 30, "tier": 3},
	"doubleornothing": {"name": "Double or Nothing", "cost": 1, "min": 2, "max": 9, "extremes": true, "target": "one", "text": "2 damage or 9. Nothing between.", "rarity": 1, "price": 30, "tier": 3},
	"confetti": {"name": "Confetti Cannon", "cost": 2, "min": 1, "max": 6, "target": "all", "text": "1-6 damage to everyone. Festive.", "rarity": 0, "price": 40, "tier": 3},
	"anvil": {"name": "Falling Anvil", "cost": 3, "min": 10, "max": 14, "target": "one", "text": "10-14 damage. A classic.", "rarity": 1, "price": 45, "tier": 3},
	"blindfold": {"name": "Blindfold Round", "cost": 1, "fear": true, "target": "all", "text": "Everyone terrified this room: hits roll lowest or highest.", "rarity": 1, "price": 25, "tier": 3},
	"spa": {"name": "Spa Day", "cost": 2, "heal_min": 3, "heal_max": 5, "target": "all", "text": "Heal everyone 3-5. Cucumber slices not included.", "rarity": 1, "price": 40, "tier": 3},
	"cuecards": {"name": "Cue Cards", "cost": 0, "draw": 2, "target": "none", "text": "Draw 2 cards.", "rarity": 2, "price": 30, "tier": 3},
	"overtime": {"name": "Overtime", "cost": 0, "airtime": 2, "rile_all": 1, "target": "none", "text": "+2 airtime this room. Everyone's defiance rises by 1.", "rarity": 2, "price": 35, "tier": 3},
	"encore": {"name": "Encore", "cost": 1, "recall": true, "target": "none", "text": "The last card you played comes back to your hand.", "rarity": 2, "price": 35, "tier": 3},
	"hose": {"name": "Fire Hose", "cost": 1, "min": 1, "max": 2, "wet": true, "target": "all", "text": "1-2 damage to everyone. Everyone is wet.", "rarity": 0, "price": 35, "tier": 3},
	"taser": {"name": "Stage Taser", "cost": 1, "min": 3, "max": 3, "shock": true, "target": "one", "text": "Exactly 3 shock damage. Double on the wet.", "rarity": 1, "price": 35, "tier": 3},
	"glass": {"name": "Broken Glass Floor", "cost": 2, "bleed": 1, "target": "all", "text": "No damage now. Everyone bleeds 1 entering each room.", "rarity": 1, "price": 35, "tier": 3},
	"salt": {"name": "Salt in the Wound", "cost": 1, "per_bleed": 3, "target": "one", "text": "3 damage for each point of bleeding. Nothing if they aren't.", "rarity": 1, "price": 30, "tier": 3},
	"pep": {"name": "Pep Talk", "cost": 1, "calm": 1, "target": "all", "text": "No damage. Everyone's defiance falls by 1.", "rarity": 0, "price": 30, "tier": 3},
	"scapegoat": {"name": "The Scapegoat", "cost": 1, "rile": 3, "cow": 2, "target": "one", "text": "No damage. Their defiance +3, everyone else's -2.", "rarity": 1, "price": 30, "tier": 3},
	# Defiance: a grudge is a resource.
	"hush": {"name": "Hush Money", "cost": 1, "calm": 2, "target": "one", "text": "No damage. Their defiance falls by 2.", "rarity": 1, "price": 25, "tier": 0},
	"example": {"name": "Make an Example", "cost": 2, "min": 3, "max": 6, "cow": 1, "target": "one", "text": "3-6 damage. Everyone else's defiance -1.", "rarity": 1, "price": 35, "tier": 2},
	"openmic": {"name": "Open Mic", "cost": 0, "spotlight": 2.0, "rile": 2, "target": "one", "text": "No damage. Triple their hits this room. Defiance +2.", "rarity": 1, "price": 30, "tier": 2},
	"montage": {"name": "Tearful Montage", "cost": 1, "death_bonus": 1.0, "target": "none", "text": "Deaths this room pay double.", "rarity": 1, "price": 30, "tier": 2},
	# What the first trees unlock now that their old cards are open from the start.
	"slots": {"name": "One-Armed Bandit", "cost": 2, "coin": 14, "target": "one", "text": "50%: 14 damage. 50%: nothing. Pull the lever.", "rarity": 1, "price": 30, "tier": 1},
	"wheel": {"name": "Wheel of Misfortune", "cost": 1, "min": 1, "max": 10, "extremes": true, "target": "one", "text": "1 damage or 10. Nothing between.", "rarity": 1, "price": 30, "tier": 1},
	"dunktank": {"name": "Dunk Tank", "cost": 1, "min": 2, "max": 4, "wet": true, "target": "one", "text": "2-4 damage. They're wet.", "rarity": 0, "price": 25, "tier": 1},
	"prod": {"name": "Cattle Prod", "cost": 0, "min": 2, "max": 2, "shock": true, "target": "one", "text": "Exactly 2 shock damage. Double on the wet.", "rarity": 1, "price": 30, "tier": 1},
	"rosebush": {"name": "The Rose Bush", "cost": 1, "min": 1, "max": 1, "bleed": 2, "target": "one", "text": "1 damage. They bleed 2 entering each room.", "rarity": 1, "price": 30, "tier": 1},
	"icepack": {"name": "Ice Pack", "cost": 1, "heal_min": 3, "heal_max": 3, "chill": 2, "target": "one", "text": "Heal 3. Their next hit deals +2.", "rarity": 0, "price": 25, "tier": 1},
	# More for the thin families: water, shock, bleeding, hits on everyone, care.
	"wavepool": {"name": "Wave Pool", "cost": 2, "min": 2, "max": 3, "wet": true, "target": "all", "text": "2-3 damage to everyone. Everyone is wet.", "rarity": 1, "price": 35, "tier": 1},
	"jumper": {"name": "Jumper Cables", "cost": 1, "min": 1, "max": 1, "shock": true, "spotlight": 0.5, "target": "one", "text": "1 shock (2 if wet). Their hits this room count +50%.", "rarity": 1, "price": 30, "tier": 1},
	"tesla": {"name": "Tesla Coil", "cost": 2, "min": 3, "max": 5, "shock": true, "target": "all", "text": "3-5 shock damage to everyone. Double on the wet.", "rarity": 2, "price": 55, "tier": 2},
	"icebath": {"name": "Ice Bath", "cost": 1, "wet": true, "chill": 3, "target": "one", "text": "No damage. They're wet, and their next hit deals +3.", "rarity": 2, "price": 45, "tier": 3},
	"shredder": {"name": "Paper Shredder", "cost": 2, "min": 1, "max": 1, "bleed": 1, "target": "all", "text": "1 damage to all. All bleed 1 entering each room.", "rarity": 1, "price": 40, "tier": 1},
	"goodbye": {"name": "The Long Goodbye", "cost": 1, "bleed": 3, "target": "one", "text": "No damage now. They bleed 3 entering each room.", "rarity": 2, "price": 45, "tier": 3},
	"stampede": {"name": "Stampede", "cost": 2, "min": 2, "max": 5, "target": "all", "text": "2-5 damage to everyone. Nobody saw it coming.", "rarity": 1, "price": 40, "tier": 3},
	"grouphug": {"name": "Group Hug", "cost": 1, "heal_min": 1, "heal_max": 2, "calm": 1, "target": "all", "text": "Heal everyone 1-2. Everyone's defiance falls by 2.", "rarity": 1, "price": 35, "tier": 3},
	"earthquake": {"name": "Studio Earthquake", "cost": 3, "min": 3, "max": 7, "insured": true, "target": "all", "text": "3-7 damage to everyone, but never the last point.", "rarity": 2, "price": 55, "tier": 4},
	# The Writers' Room: better drafts, and the cards a season is remembered for.
	"cameratwo": {"name": "Camera Two", "cost": 0, "closeup": true, "target": "one", "text": "No damage. The close-up moves to them this room.", "rarity": 1, "price": 30, "tier": 4},
	"surgeon": {"name": "Keyhole Surgery", "cost": 1, "min": 4, "max": 4, "target": "one", "text": "Exactly 4 damage.", "rarity": 2, "price": 50, "tier": 4},
	"shave": {"name": "A Close Shave", "cost": 2, "min": 4, "max": 10, "insured": true, "target": "one", "text": "4-10 damage, but never the last point: it can't kill.", "rarity": 2, "price": 55, "tier": 4},
	"intermission": {"name": "A Word from Our Sponsors", "cost": 0, "airtime": 1, "target": "none", "text": "+1 airtime, for nothing.", "rarity": 2, "price": 50, "tier": 4},
	"stuntdouble": {"name": "The Stunt Double", "cost": 3, "finish": 999, "target": "one", "text": "They drop to exactly 1 HP, whatever they had. No roll, no risk.", "rarity": 3, "price": 90, "tier": 4},
	"safetynet": {"name": "Nothing Can Go Wrong", "cost": 1, "safety_net": true, "target": "none", "text": "Nobody can die this room: a killing hit leaves 1 HP.", "rarity": 3, "price": 85, "tier": 4},
	"bigredbutton": {"name": "The Big Red Button", "cost": 3, "brink": 0.8, "target": "all", "text": "Everyone: 80% they are left at exactly 1 HP, 20% they die. Whoever lives gets the gasp.", "rarity": 3, "price": 100, "tier": 4},
	"ovation": {"name": "Standing Ovation", "cost": 2, "hype": 1.0, "target": "none", "text": "Everyone still alive pays double at the end.", "rarity": 3, "price": 100, "tier": 4},
	"revive": {"name": "It Was All a Stunt", "cost": 2, "revive": 5, "target": "none", "text": "The last to die tonight gets up at 5 HP.", "rarity": 3, "price": 90, "tier": 4},
	# The One-Man Show's own cards ("solo": in no other season's pool; see
	# Solo). "fright_min"/"fright_max" take that much nerve, "settle" gives
	# nerve back, "his_trust" moves his trust, "laughs" and "heart" earn
	# spectacle without a scratch, and "will" changes what he means to do
	# this room (an id in Solo.INTENTS; "" for nothing). "memory" keeps a card
	# out of the shop until he remembers that.
	"jumpscare": {"name": "Jump Scare", "cost": 1, "fright_min": 2, "fright_max": 4, "target": "one", "text": "Takes 2-4 nerve.", "rarity": 0, "price": 15, "tier": 0, "solo": true},
	"vent": {"name": "Something in the Vent", "cost": 0, "fright_min": 1, "fright_max": 1, "target": "one", "text": "Takes 1 nerve. It was a cat. Probably.", "rarity": 0, "price": 15, "tier": 0, "solo": true},
	"lightsout": {"name": "Lights Out", "cost": 1, "fright_min": 1, "fright_max": 3, "fear": true, "target": "one", "text": "Takes 1-3 nerve. Terrified this room: hits roll lowest or highest.", "rarity": 1, "price": 30, "tier": 0, "solo": true},
	"obituary": {"name": "Read Him His Obituary", "cost": 2, "fright_min": 3, "fright_max": 6, "target": "one", "text": "Takes 3-6 nerve. It's a good obituary.", "rarity": 1, "price": 35, "tier": 0, "solo": true},
	"crawlspace": {"name": "The Crawlspace", "cost": 1, "min": 1, "max": 3, "fright_min": 1, "fright_max": 2, "target": "one", "text": "1-3 damage and 1-2 nerve.", "rarity": 1, "price": 30, "tier": 0, "solo": true},
	"pie": {"name": "Pie in the Face", "cost": 1, "laughs": 6, "his_trust": -1, "target": "one", "text": "A big laugh: 6 spectacle, not a scratch. Trust -1.", "rarity": 0, "price": 15, "tier": 0, "solo": true},
	"slime": {"name": "Slime Time", "cost": 1, "laughs": 4, "wet": true, "his_trust": -1, "target": "one", "text": "4 spectacle, and he's wet. Trust -1.", "rarity": 1, "price": 25, "tier": 0, "solo": true},
	"chicken": {"name": "The Chicken Suit", "cost": 2, "spotlight": 1.0, "his_trust": -2, "target": "one", "text": "Everything he earns this room counts double. Trust -2.", "rarity": 2, "price": 45, "tier": 0, "solo": true},
	"letter": {"name": "A Letter from Home", "cost": 1, "heart": 4, "settle": 2, "his_trust": 1, "target": "one", "text": "4 spectacle (the audience weeps), +2 nerve, trust +1.", "rarity": 1, "price": 30, "tier": 0, "solo": true},
	"peptalk": {"name": "A Pep Talk in His Ear", "cost": 1, "settle": 3, "his_trust": 1, "will": "steel", "target": "one", "text": "+3 nerve, trust +1, and he steels himself.", "rarity": 0, "price": 20, "tier": 0, "solo": true},
	"dangle": {"name": "Dangle the Prize", "cost": 1, "will": "showoff", "target": "one", "text": "He plays to the camera: everything he earns this room counts +50%.", "rarity": 1, "price": 30, "tier": 0, "solo": true},
	"cutmic": {"name": "Cut His Mic", "cost": 0, "will": "none", "his_trust": -1, "target": "one", "text": "Whatever he meant to do this room, he doesn't. Trust -1.", "rarity": 0, "price": 20, "tier": 0, "solo": true},
	"nearlyover": {"name": "\"It's Nearly Over\"", "cost": 0, "settle": 4, "his_trust": -2, "target": "one", "text": "+4 nerve. It isn't. Trust -2.", "rarity": 1, "price": 25, "tier": 0, "solo": true},
	# Production tools ("tool": kept in the season's kit, not the deck, and
	# dealt into every episode's first hand until used; "once": played, it's
	# gone for the season). Season.kit, KIT_SIZE. "stunt" saves the next
	# killing hit at 1 HP, "adbreak" carries the room's unspent airtime into
	# the next room, "rewrite" redraws the hand. "solo" ones are the One-Man
	# Show's; "group" ones only make sense with a group.
	"stunt": {"name": "The Stunt Double", "cost": 0, "stunt": true, "target": "one", "text": "Tool, one use: the next hit that would kill them leaves them at 1 HP.", "rarity": 2, "price": 30, "tier": 0, "tool": true, "once": true},
	"adbreak": {"name": "Commercial Break", "cost": 0, "adbreak": true, "target": "none", "text": "Tool, one use: this room ends now, and the airtime you didn't spend comes with you.", "rarity": 1, "price": 25, "tier": 0, "tool": true, "once": true},
	"rewrite": {"name": "The Rewrite", "cost": 0, "rewrite": true, "target": "none", "text": "Tool, one use: put your hand back and draw as many fresh cards.", "rarity": 1, "price": 20, "tier": 0, "tool": true, "once": true},
	"applause": {"name": "The Applause Sign", "cost": 0, "warmup": 0.15, "target": "none", "text": "Tool, one use: the crowd goes up a notch. Buzz +15%.", "rarity": 1, "price": 25, "tier": 0, "tool": true, "once": true},
	"quietword": {"name": "A Quiet Word", "cost": 0, "calm": 3, "target": "one", "text": "Tool, one use: their defiance falls by 3.", "rarity": 1, "price": 20, "tier": 0, "tool": true, "once": true, "group": true},
	"salts": {"name": "Smelling Salts", "cost": 0, "settle": 4, "target": "one", "text": "Tool, one use: +4 nerve.", "rarity": 1, "price": 20, "tier": 0, "tool": true, "once": true, "solo": true},
	# Return to Monkey's: his banana leaves you this, for the rest of the
	# episode ("token": never in a shop or a deck).
	"peel": {"name": "Banana Peel", "cost": 0, "min": 1, "max": 1, "laughs": 3, "target": "one", "text": "He steps on it: 1 damage, and the audience roars (3 spectacle).", "rarity": 0, "price": 0, "tier": 0, "solo": true, "token": true},
	"dareyou": {"name": "Dare Him", "cost": 0, "will": "dare", "target": "one", "text": "He dares you back: risk his life this room for trust +2.", "rarity": 1, "price": 25, "tier": 0, "solo": true, "memory": "your_voice"},
}
const STARTING_DECK: Array[String] = ["blade", "blade", "pit", "pit", "laser", "laser", "frost", "bandage", "bandage", "guilt"]
## The decks a season can start with. The house deck is there from the
## start; the rest are bought on Your Desk's tree (a node with "starter").
## Each is a pile with a theme and one small "rule": "soak_first" (everyone
## walks into the first room wet), "bleed_mercy" (bleeding never takes the
## last point of health), "full_jackpot" (1 HP pays in full without a
## scare: see NAILBITER_GASP), or a season perk added on top of the Network's
## ("brink_pay", "gasp_pay", "hand"). The Desk tree's deck nodes (the
## ones with "deck") change only the house deck.
const DECKS := {
	"house": {"name": "THE HOUSE DECK", "short": "HOUSE", "text": "The network's standard issue: a little of everything, and no rule of its own.", "cards": STARTING_DECK},
	"wired": {"name": "WET & WIRED", "short": "WET & WIRED", "text": "Water and shock. Everyone walks into the first room of every episode wet.", "cards": ["bucket", "bucket", "buzzer", "buzzer", "buzzer", "dunktank", "pit", "blade", "bandage", "guilt"], "rule": {"soak_first": true}, "department": "wired"},
	"slowburn": {"name": "THE SLOW BURN", "short": "SLOW BURN", "text": "Bleeding. It never takes the last point of health: a bleed stops at 1 HP.", "cards": ["razor", "razor", "razor", "rosebush", "pit", "blade", "laser", "medic", "bandage", "guilt"], "rule": {"bleed_mercy": true}, "department": "blood"},
	"surgeons": {"name": "THE SURGEON'S KIT", "short": "SURGEON'S KIT", "text": "Exact damage. Exactly 1 HP pays the full jackpot, scare or no scare.", "cards": ["laser", "laser", "laser", "tack", "tack", "pit", "pit", "blade", "bandage", "guilt"], "rule": {"full_jackpot": true}, "department": "surgery"},
	"rollers": {"name": "HIGH ROLLERS", "short": "HIGH ROLLERS", "text": "Wide rolls. A gasp (someone surviving a roll that could have killed them) pays 50% more.", "cards": ["mystery", "dice", "dice", "coin", "wheel", "laser", "pit", "blade", "bandage", "laugh"], "rule": {"gasp_pay": 0.5}, "department": "casino"},
	"crowd": {"name": "CROWD WORK", "short": "CROWD WORK", "text": "Set-ups and grudges. Every episode opens with 1 more card in hand.", "cards": ["guilt", "guilt", "laugh", "adrenaline", "hush", "pit", "pit", "blade", "mimic", "bandage"], "rule": {"hand": 1}, "department": "stagecraft"},
}
## Departments: every season runs two, picked from DEPARTMENT_OFFERS at its
## start (a starting deck's own department, "department" in DECKS, is
## always among them). The shop and the writers' pitch lean toward their
## kinds of card (kind_of): such a card is DEPARTMENT_LEAN more likely to be
## offered (2.0: three times as likely). Plain hits belong to no department.
## Each department flies a banner: every card of its kinds gets "banner"
## (its keys added to the card's own) for the whole season, said in "short"
## on the card. Wired's chill and the Casino's terror are set-ups from the
## hand, so the next hit can pay them off for the buzz.
const DEPARTMENTS := {
	"wired": {"name": "WATER & POWER", "kinds": ["water", "shock"], "banner": {"chill": 1}, "short": "Also chills 1.", "text": "Water and shock cards also chill 1: the next hit on them deals +1."},
	"blood": {"name": "THE BLOOD BANK", "kinds": ["bleed"], "banner": {"bleed": 1}, "short": "Bleeds 1 more.", "text": "Bleeding cards make them bleed 1 more."},
	"surgery": {"name": "SURGERY", "kinds": ["exact"], "banner": {"chill": 2}, "short": "Also chills 2.", "text": "Exact cards also chill 2: they prep the patient, and the next hit on them deals +2."},
	"casino": {"name": "THE CASINO", "kinds": ["wide"], "banner": {"fear": true}, "short": "Terrifies them.", "text": "Wide rolls also terrify them for the room: hits on them roll lowest or highest."},
	"bigtop": {"name": "THE BIG TOP", "kinds": ["all"], "banner": {"plus": 1}, "short": "+1 damage.", "text": "Hit-everyone cards deal +1."},
	"stagecraft": {"name": "STAGECRAFT", "kinds": ["setup", "defiance"], "banner": {"warmup": 0.05}, "short": "Buzz +5%.", "text": "Set-ups and grudge cards warm the crowd up: each adds +5% to the buzz."},
	"welfare": {"name": "WELFARE", "kinds": ["heal"], "banner": {"calm": 1}, "short": "Calms 1 more.", "text": "Heals also calm them by 1 more."},
}
const DEPARTMENT_OFFERS := 3
const SEASON_DEPARTMENTS := 2
const DEPARTMENT_LEAN := 2.0
## The writers' pitch, after every episode: take one of PITCH_SIZE cards
## for free, punch up a card in the deck (punch()), cut one for free, or
## pass on all of it for PITCH_PASS.
const PITCH_SIZE := 3
const PITCH_PASS := 10
## What a punch-up adds to a card's damage, a coin's, a heal's.
const PUNCH_DAMAGE := 1
const PUNCH_COIN := 2
const PUNCH_HEAL := 2

const SPONSORS := {
	"coffins": {"name": "Grimsby's Discount Coffins", "text": "Deaths pay double shock viewers.", "price": 50, "tier": 0},
	"thread": {"name": "Thread & Needle Co.", "text": "Exactly 1 HP pays x20 instead of x10.", "price": 60, "tier": 0},
	"splat": {"name": "Splat Energy Slurry", "text": "Every damaging hit deals +1.", "price": 40, "tier": 0},
	"ogre": {"name": "Ogre-Shield Insurance", "text": "Once per episode, a lethal hit leaves them at 1 HP instead.", "price": 70, "tier": 0},
	"intern": {"name": "Unpaid Intern Solutions", "text": "+1 airtime every room.", "price": 80, "tier": 0},
	"ruler": {"name": "Measure Twice Tape Co.", "text": "A hit that leaves someone at exactly 1 HP draws a card.", "price": 45, "tier": 1},
	"casino": {"name": "Double Down Casino", "text": "Gasps pay 50% more.", "price": 55, "tier": 1},
	"cola": {"name": "Cliffhanger Cola", "text": "Every gasp gives +1 airtime.", "price": 60, "tier": 2},
	"plasters": {"name": "Patch-It Plasters", "text": "Healing counts as spectacle, at half value.", "price": 45, "tier": 1},
	"gym": {"name": "Second Wind Gym", "text": "Survivors heal 60% between episodes, not 30%.", "price": 50, "tier": 1},
	"megaphone": {"name": "Megaphone Mike's", "text": "Hit-everyone cards deal +1.", "price": 45, "tier": 1},
	"packed": {"name": "Packed House Seating Co.", "text": "+25% viewers if nobody dies this episode.", "price": 55, "tier": 1},
	"batteries": {"name": "Zap Brothers Batteries", "text": "Shock damage deals +2.", "price": 45, "tier": 2},
	"carpet": {"name": "Red Carpet Cleaners", "text": "Bleeding counts triple spectacle.", "price": 45, "tier": 2},
	"obituary": {"name": "The Daily Obituary", "text": "Every death earns $15.", "price": 35, "tier": 2},
	"agent": {"name": "Ruthless Talent Agency", "text": "Stars' hits count +50% spectacle.", "price": 55, "tier": 2},
	"riot": {"name": "Riot Gear Rentals", "text": "+4% viewers for every point of unrest when the episode ends.", "price": 55, "tier": 2},
	"goodcop": {"name": "Good Cop Coffee Co.", "text": "Entering each room, the most defiant contestant loses 1 defiance.", "price": 45, "tier": 2},
	"ppv": {"name": "Pay-Per-View Uprisings", "text": "A mutiny adds 40,000 viewers.", "price": 50, "tier": 2},
	"tabloid": {"name": "The Daily Gawp", "text": "The audience's favourite's hits count another +30%.", "price": 50, "tier": 3},
	"pharma": {"name": "Mostly Legal Pharmaceuticals", "text": "Every heal restores 2 more.", "price": 40, "tier": 3},
	"stopwatch": {"name": "Tick-Tock Stopwatches", "text": "Draw 1 more card in every new room.", "price": 55, "tier": 3},
	"swimwear": {"name": "Soggy Bottom Swimwear", "text": "Hits on wet contestants count +50% spectacle.", "price": 45, "tier": 3},
	"bookies": {"name": "Hi-Lo Bookmakers", "text": "A hit that rolls its highest number counts double spectacle.", "price": 50, "tier": 3},
	"fanclub": {"name": "Official Fan Club Ltd", "text": "Every star alive when the episode ends adds 8,000 viewers.", "price": 45, "tier": 3},
	"earlybird": {"name": "Early Bird Breakfast Cereal", "text": "+1 airtime in the first room and the last.", "price": 45, "tier": 3},
	# Sponsors that grow: each episode's buzz starts "buzz_each" higher for
	# every one of what they count ("grows") so far this season.
	"tally": {"name": "Tally-Ho Clickers", "text": "Every episode's buzz starts +5% higher for each time anyone has ended an episode at exactly 1 HP this season.", "price": 50, "tier": 0, "grows": "moments", "buzz_each": 0.05},
	"frames": {"name": "Hall of Fame Frames", "text": "Every episode's buzz starts +10% higher for each legend made this season.", "price": 55, "tier": 1, "grows": "legends", "buzz_each": 0.1},
}

## An episode runs FIRST_ROOM, two rooms drawn from the rest, then LAST_ROOM.
## Each room's rule applies while the contestants are in it. A room with a
## "threat" acts: {name, damage, who}, where "who" is "one" (picked as the
## group walks in, and named), "all", "healthiest" or "weakest" (whoever
## is, as the group leaves). It is shown from the moment they walk in and
## lands as they leave (as the episode wraps, in the last room), like a hit:
## it pays, and it can kill (Episode.threat).
const ROOMS_PER_EPISODE := 4
const FIRST_ROOM := "green"
const LAST_ROOM := "finale"
const ROOMS := {
	"green": {"name": "THE GREEN ROOM", "text": "No rule here. Hurt them all a little: the audience tires of one face.", "tier": 0},
	"blades": {"name": "BLADE HALL", "text": "Single-target hits can roll 2 higher.", "single_max": 2, "tier": 0, "threat": {"name": "THE PENDULUM", "damage": 3, "who": "healthiest"}},
	"splash": {"name": "THE SPLASH ZONE", "text": "Everyone enters wet: their next shock hit is doubled.", "enter_wet": true, "tier": 0, "threat": {"name": "THE WAVE", "damage": 1, "who": "all"}},
	"dark": {"name": "THE DARK CORRIDOR", "text": "Everyone is terrified: hits roll lowest or highest only.", "enter_fear": true, "tier": 1, "threat": {"name": "SOMETHING IN THE DARK", "damage": 3, "who": "one"}},
	"boiler": {"name": "THE BOILER ROOM", "text": "Everyone takes 1 damage on the way in.", "enter_damage": 1, "tier": 0, "threat": {"name": "A PIPE BURSTS", "damage": 2, "who": "one"}},
	"infirmary": {"name": "THE INFIRMARY", "text": "Everyone heals 2 on the way in.", "enter_heal": 2, "tier": 0, "threat": {"name": "THE WRONG DOSE", "damage": 3, "who": "healthiest"}},
	"lounge": {"name": "THE SPONSOR LOUNGE", "text": "+1 airtime in this room.", "airtime": 1, "tier": 0, "threat": {"name": "THE SPONSOR'S STUNT", "damage": 3, "who": "one"}},
	"confessional": {"name": "THE CONFESSIONAL", "text": "The weakest contestant is in the spotlight: their hits count double.", "spotlight_lowest": true, "tier": 0, "threat": {"name": "THE TRUTH HURTS", "damage": 1, "who": "weakest"}},
	"locker": {"name": "THE MEAT LOCKER", "text": "Everyone enters chilled: their next hit deals +2.", "enter_chill": 2, "tier": 0, "threat": {"name": "THE HOOKS", "damage": 3, "who": "one"}},
	"gallery": {"name": "THE VIEWING GALLERY", "text": "The audience is right there: gasps pay +50% here.", "gasp_bonus": 0.5, "tier": 3, "threat": {"name": "THE CROWD THROWS THINGS", "damage": 1, "who": "all"}},
	"armoury": {"name": "THE PROP ARMOURY", "text": "Draw 1 more card on the way in.", "draw": 1, "tier": 3, "threat": {"name": "A PROP MISFIRES", "damage": 3, "who": "one"}},
	"ballpit": {"name": "THE BALL PIT", "text": "Hit-everyone cards deal +1 here.", "all_bonus": 1, "tier": 3, "threat": {"name": "SOMETHING IN THE BALLS", "damage": 2, "who": "one"}},
	"chapel": {"name": "THE CHAPEL OF REST", "text": "Deaths here pay double. Everyone's defiance falls by 1 on the way in.", "death_bonus": 1.0, "enter_calm": 1, "tier": 3, "threat": {"name": "THE BELL", "damage": 2, "who": "weakest"}},
	"lift": {"name": "THE SERVICE LIFT", "text": "1 less airtime, but every hit is worth +50% spectacle.", "airtime": -1, "room_bonus": 0.5, "tier": 3, "threat": {"name": "THE CABLE SNAPS", "damage": 2, "who": "all"}},
	"kitchen": {"name": "THE STUDIO KITCHEN", "text": "Everyone enters wet and chilled: their next hit deals +1, and the next shock hit is doubled.", "enter_wet": true, "enter_chill": 1, "tier": 1, "threat": {"name": "THE FRYER", "damage": 3, "who": "one"}},
	"gantry": {"name": "THE LIGHTING GANTRY", "text": "The healthiest contestant is in the spotlight: their hits count double.", "spotlight_highest": true, "tier": 1, "threat": {"name": "A LIGHT FALLS", "damage": 3, "who": "healthiest"}},
	"press": {"name": "THE PRESS ROOM", "text": "The cameras are hungry: the close-up's hits count triple here, not +50%.", "closeup_bonus": 2.0, "tier": 1, "threat": {"name": "THE FLASHBULBS", "damage": 1, "who": "all"}},
	"finale": {"name": "THE FINALE STAGE", "text": "Every hit is worth +50% spectacle.", "room_bonus": 0.5, "tier": 0, "threat": {"name": "THE PYRO", "damage": 1, "who": "all"}},
}

## Executive orders: on the episodes in ORDER_EPISODES (counted from 0), a
## network executive adds one of these for the whole episode. "ban_target"
## forbids cards with that target; "airtime" changes airtime per room;
## "no_gasp" turns gasps off; "protect" marks one contestant whose death
## costs "penalty" of the episode's viewers; "need_death" costs "penalty"
## if nobody dies; "need_all_hurt" costs "penalty" unless every contestant
## takes a hit; "ban_heal" forbids heal cards; "target" raises the episode's
## target by that share.
##
## Season finales (FINALES) and route themes (THEMES) are made of the same
## keys, and of these: "enter_damage" (everyone takes that much on the way
## into every room after the first); "draw" (cards drawn in each new room,
## as a change); "single_max" (single-target hits can roll that much
## higher); "exposure" and "no_closeup" (retired: overexposure and the close-up are gone); "no_closeup"
## (the cameras pick nobody); "no_fame" (being known counts for nothing);
## "blind_rooms" (rooms, counted from 0, where every camera is covered);
## "death_cost" (the share of the episode's viewers each death costs);
## "no_sponsors" (the season's sponsors do nothing in this episode);
## "defiance" (everyone arrives with that much more).
const ORDER_EPISODES: Array[int] = [2]
## The season finale has a rule of its own, bigger than an executive order:
## one of these, rolled when the season starts and known from then on.
const FINALES := {
	"accountant": {"name": "THE ACCOUNTANT", "text": "Someone from Finance is sitting in. 1 less airtime in every room.", "airtime": -1},
	"walkout": {"name": "THE WALKOUT", "text": "Your sponsors sit the finale out: none of them does anything tonight.", "no_sponsors": true},
	"blackout": {"name": "THE BLACKOUT", "text": "The cameras go down in the second and third rooms: no vitals, no odds, no close-up.", "blind_rooms": [1, 2]},
	"reboot": {"name": "THE REBOOT", "text": "The audience has forgotten everyone: being known counts for nothing tonight.", "no_fame": true},
	"insurers": {"name": "THE INSURERS", "text": "Every death costs the finale a quarter of its viewers.", "death_cost": 0.25},
	"focusgroup": {"name": "THE FOCUS GROUP", "text": "No close-ups, and the audience tires twice as fast: each repeat hit in a room counts 50% less.", "no_closeup": true, "exposure": 0.25},
	"record": {"name": "THE RECORD", "text": "The network wants a record: the finale's target is 30% higher.", "target": 0.3},
	"longwalk": {"name": "THE LONG WALK", "text": "Everyone takes 2 damage on the way into every room.", "enter_damage": 2},
}
## Routes: before every episode but the finale, the showrunner picks the
## night's episode from three. The first is a regular one. The second is
## risky: it has a theme that makes the night harder (a "danger" 1 theme).
## The third is dangerous: it has one of those and a "danger" 2 theme on
## top. Both start with viewers already watching: ROUTE_HEAD_START of the
## target, by danger. Besides the keys above, a theme can have "bleed"
## (everyone starts the episode bleeding that much) and "fear" (everyone is
## terrified in every room).
const ROUTE_HEAD_START: Array[float] = [0.0, 0.15, 0.3]
const ROUTE_NAMES: Array[String] = ["A REGULAR EPISODE", "A RISKY EPISODE", "A DANGEROUS EPISODE"]
const THEMES := {
	"grudge": {"name": "GRUDGE NIGHT", "danger": 1, "text": "Everyone arrives with 1 more defiance.", "defiance": 1},
	"razor": {"name": "RAZOR'S EDGE", "danger": 1, "text": "Single-target hits can roll 2 higher.", "single_max": 2},
	"lightning": {"name": "THE LIGHTNING ROUND", "danger": 1, "text": "You draw 1 fewer card in each new room.", "draw": -1},
	"endurance": {"name": "ENDURANCE NIGHT", "danger": 1, "text": "Everyone takes 1 damage on the way into every room.", "enter_damage": 1},
	"strike": {"name": "CAMERA CREW STRIKE", "danger": 1, "text": "No close-ups tonight.", "no_closeup": true},
	"marathon": {"name": "THE MARATHON", "danger": 2, "text": "Everyone takes 2 damage on the way into every room.", "enter_damage": 2},
	"skeleton": {"name": "SKELETON CREW", "danger": 2, "text": "1 less airtime in every room.", "airtime": -1},
	"nonet": {"name": "NO SAFETY NET", "danger": 2, "text": "Heal cards can't be played.", "ban_heal": true},
	"jaded": {"name": "A JADED CROWD", "danger": 2, "text": "The audience tires twice as fast: each repeat hit in a room counts 50% less.", "exposure": 0.25},
	"dark": {"name": "LIVE FROM THE DARK", "danger": 2, "text": "Every camera is covered in the second and third rooms: no vitals, no odds.", "blind_rooms": [1, 2]},
	"wounds": {"name": "OPEN WOUNDS", "danger": 2, "text": "Everyone starts the night bleeding 1: they take it on the way into every room until they are healed.", "bleed": 1},
	"fright": {"name": "STAGE FRIGHT", "danger": 2, "text": "Everyone is terrified all night: hits roll their lowest number or their highest, nothing between.", "fear": true},
}
const ORDERS := {
	"nogroups": {"name": "NO GROUP HAZARDS", "text": "Legal says no hit-everyone cards this week.", "ban_target": "all"},
	"nephew": {"name": "THE SPONSOR'S NEPHEW", "text": "One contestant must survive, or the episode loses half its viewers.", "protect": true, "penalty": 0.5},
	"blood": {"name": "SOMEONE DIES TONIGHT", "text": "If nobody dies, the episode loses 30% of its viewers.", "need_death": true, "penalty": 0.3},
	"cuts": {"name": "BUDGET CUTS", "text": "1 less airtime in every room.", "airtime": -1},
	"family": {"name": "FAMILY HOUR", "text": "Gasps pay nothing this week.", "no_gasp": true},
	"nomedics": {"name": "NO MEDICS ON SET", "text": "The insurance has lapsed: heal cards can't be played this week.", "ban_heal": true},
	"sweeps": {"name": "SWEEPS WEEK", "text": "The target is 15% higher this week.", "target": 0.15},
	"everybody": {"name": "EVERYBODY PLAYS", "text": "Every contestant must take a hit, or the episode loses 20% of its viewers.", "need_all_hurt": true, "penalty": 0.2},
}

## Encounters: what the group can run into in a corridor between rooms. The
## showrunner picks one option. An option's effects: "viewers" and "budget"
## (flat gains), "damage" ([least, most], to everyone standing, and it can
## kill), "heal" (everyone), "heal_lowest", "defiance" (everyone, up or
## down), "airtime" (in the next room), "card" (into the hand for this
## episode), "trade" (the weakest contestant leaves and a fresh one joins),
## "join" (a newcomer takes a dead contestant's place), "coin" (two effect
## sets, one picked at random), and "trust" (what the contestants make of
## the choice: see Profile.trust).
const ENCOUNTERS := {
	"rivals": {"tier": 0, "name": "ANOTHER DESK'S GROUP", "text": "Somebody else's contestants come round the corner. Their showrunner is watching you over the top of a monitor.", "options": [
		{"label": "LET THEM FIGHT", "text": "Everyone takes 1-4 damage. +20,000 viewers.", "damage": [1, 4], "viewers": 20000},
		{"label": "SWAP ONE", "text": "Your weakest contestant goes with them. A fresh one joins you.", "trade": true},
		{"label": "STEER THEM APART", "text": "Nothing happens. The audience checks its phone.", "trust": 1},
	]},
	"straggler": {"tier": 0, "name": "A STRAGGLER", "text": "A contestant from a cancelled desk is slumped against the wall. Your group wants to help.", "options": [
		{"label": "AIR THE RESCUE", "text": "+25,000 viewers. Everyone's defiance rises by 1.", "viewers": 25000, "defiance": 1},
		{"label": "LET THEM JOIN", "text": "They take a dead contestant's place, at low health.", "join": true, "trust": 1},
		{"label": "SPRING A TRAP", "text": "Everyone takes 1-3 damage. +30,000 viewers. Defiance rises by 2.", "damage": [1, 3], "viewers": 30000, "defiance": 2, "trust": -1},
		{"label": "CUT TO COMMERCIAL", "text": "+$15. Nobody sees a thing.", "budget": 15},
	]},
	"blindspot": {"tier": 0, "name": "A CAMERA BLIND SPOT", "text": "The group has found a corner the cameras can't see, and sat down in it.", "options": [
		{"label": "LET THEM REST", "text": "Everyone heals 3. 1 less airtime in the next room.", "heal": 3, "airtime": -1, "trust": 1},
		{"label": "FLUSH THEM OUT", "text": "Everyone takes 1 damage. +1 airtime in the next room. Defiance rises by 1.", "damage": [1, 1], "airtime": 1, "defiance": 1},
		{"label": "PRETEND YOU DIDN'T SEE", "text": "Everyone's defiance falls by 1.", "defiance": -1, "trust": 1},
	]},
	"stunt": {"tier": 0, "name": "A SPONSOR STUNT", "text": "A sponsor would like the contestants to try the product. The product is not ready.", "options": [
		{"label": "DO THE STUNT", "text": "+$30. Everyone takes 1-2 damage.", "budget": 30, "damage": [1, 2]},
		{"label": "DO IT TWICE", "text": "+$60. Everyone takes 2-4 damage. Defiance rises by 1.", "budget": 60, "damage": [2, 4], "defiance": 1},
		{"label": "DECLINE POLITELY", "text": "Nothing happens.", "trust": 1},
	]},
	"contraband": {"tier": 0, "name": "CONTRABAND", "text": "One of them has been hiding a first-aid kit since the green room.", "options": [
		{"label": "CONFISCATE IT", "text": "A Bandage Drone goes into your hand. Defiance rises by 1.", "card": "bandage", "defiance": 1},
		{"label": "LET THEM USE IT", "text": "Your weakest contestant heals 5. Everyone's defiance falls by 1.", "heal_lowest": 5, "defiance": -1, "trust": 1},
		{"label": "MAKE IT A SEGMENT", "text": "+15,000 viewers. Everyone heals 2.", "viewers": 15000, "heal": 2},
	]},
	"tour": {"tier": 1, "name": "A STUDIO TOUR", "text": "A tour group has taken a wrong turn into the corridor and is filming everything on their phones.", "options": [
		{"label": "PUT ON A SHOW", "text": "Everyone takes 1-2 damage. +15,000 viewers.", "damage": [1, 2], "viewers": 15000},
		{"label": "SELL THEM MERCHANDISE", "text": "+$20. Everyone's defiance rises by 1.", "budget": 20, "defiance": 1},
		{"label": "LET THEM PASS", "text": "Nothing happens. One of them waves.", "trust": 1},
	]},
	"catering": {"tier": 1, "name": "THE CATERING TROLLEY", "text": "Someone has left the crew's lunch in the corridor. The contestants have seen it.", "options": [
		{"label": "LET THEM EAT", "text": "Everyone heals 3. Everyone's defiance falls by 1.", "heal": 3, "defiance": -1, "trust": 1},
		{"label": "TAKE IT FOR THE CREW", "text": "+$10. Everyone's defiance rises by 1.", "budget": 10, "defiance": 1},
		{"label": "BOOBY-TRAP THE SANDWICHES", "text": "Everyone takes 1-3 damage. +20,000 viewers. Defiance rises by 1.", "damage": [1, 3], "viewers": 20000, "defiance": 1, "trust": -1},
	]},
	"fan": {"tier": 3, "name": "A FAN WHO GOT IN", "text": "Someone in a homemade T-shirt has got past security and is hugging your contestants one at a time.", "options": [
		{"label": "AIR THE HUGS", "text": "+15,000 viewers. Everyone heals 1.", "viewers": 15000, "heal": 1},
		{"label": "CALL SECURITY, ON AIR", "text": "+30,000 viewers. Everyone's defiance rises by 1.", "viewers": 30000, "defiance": 1, "trust": -1},
		{"label": "WALK THEM OUT QUIETLY", "text": "Everyone's defiance falls by 1.", "defiance": -1, "trust": 1},
	]},
	"vending": {"tier": 3, "name": "A VENDING MACHINE", "text": "It takes budget, not coins. Nobody knows who stocks it.", "options": [
		{"label": "BUY A ROUND", "text": "-$20. Everyone heals 3.", "budget": -20, "heal": 3},
		{"label": "SHAKE IT", "text": "Even odds: a Bandage Drone for your hand, or everyone takes 1 damage.", "coin": [{"card": "bandage"}, {"damage": [1, 1]}]},
		{"label": "WALK PAST", "text": "Nothing happens."},
	]},
	"understudy": {"tier": 3, "name": "THE UNDERSTUDY", "text": "A contestant from the reserve list is standing in the corridor in full costume, just in case.", "options": [
		{"label": "PUT THEM IN", "text": "They take a dead contestant's place, at low health.", "join": true},
		{"label": "SWAP THEM IN", "text": "Your weakest contestant goes home. The understudy takes their place.", "trade": true, "trust": 1},
		{"label": "SEND THEM BACK", "text": "+$10 from the costume deposit.", "budget": 10},
	]},
	"powercut": {"tier": 3, "name": "A POWER CUT", "text": "The lights go. The cameras have night vision. The contestants do not.", "options": [
		{"label": "KEEP ROLLING", "text": "Everyone takes 1-3 damage. +25,000 viewers.", "damage": [1, 3], "viewers": 25000},
		{"label": "FIND THE FUSE BOX", "text": "1 less airtime in the next room. Everyone's defiance falls by 1.", "airtime": -1, "defiance": -1, "trust": 1},
		{"label": "SELL IT AS A SPECIAL", "text": "+$25. Everyone's defiance rises by 1.", "budget": 25, "defiance": 1},
	]},
	"escalator": {"tier": 3, "name": "THE BROKEN ESCALATOR", "text": "It is technically stairs now. Very fast stairs.", "options": [
		{"label": "SEND THEM DOWN IT", "text": "Even odds: +35,000 viewers, or everyone takes 2-3 damage.", "coin": [{"viewers": 35000}, {"damage": [2, 3]}]},
		{"label": "TAKE THE LIFT", "text": "+1 airtime in the next room. Everyone's defiance rises by 1.", "airtime": 1, "defiance": 1},
		{"label": "TAKE THE STAIRS", "text": "Nothing happens."},
	]},
	"door": {"tier": 1, "name": "A DOOR THAT ISN'T ON THE FLOOR PLAN", "text": "It wasn't there last week. The System has no comment.", "options": [
		{"label": "OPEN IT", "text": "Even odds: +40,000 viewers, or everyone takes 2 damage.", "coin": [{"viewers": 40000}, {"damage": [2, 2]}]},
		{"label": "BOARD IT UP", "text": "Nothing happens. Probably."},
	]},
}

## The showdown: in a season's last episode, the angriest star stops the
## group in the corridor before the Finale Stage, in place of whatever
## encounter was waiting there. It works like an encounter about one
## contestant ({name} in the text), with effects of its own:
## "subject_defiance" (-99 clears it), "subject_damage" ([least, most]: a
## hit on them alone, which pays a gasp if it could have killed and didn't)
## and "subject_spotlight" (added to their spotlight in the next room).
const SHOWDOWN := "showdown"
const SPECIAL_ENCOUNTERS := {
	"showdown": {"name": "THE SHOWDOWN", "text": "{name} has stopped walking, and the group has stopped with them. They want the microphone. The nation is watching the back of their head.", "options": [
		{"label": "GIVE THEM THE MIC", "text": "{name}'s defiance drops to 0 and everyone else's falls by 1. 1 less airtime on the Finale Stage.", "defiance": -1, "subject_defiance": -99, "airtime": -1, "trust": 2},
		{"label": "SETTLE IT ON AIR", "text": "{name} takes 4-8 damage. +30,000 viewers.", "subject_damage": [4, 8], "viewers": 30000},
		{"label": "CUT THEIR MIC", "text": "{name}'s hits count double on the Finale Stage. Their defiance rises by 2.", "subject_spotlight": 1.0, "subject_defiance": 2, "trust": -1},
	]},
}

## Backstage: before the casting call for the episodes in BACKSTAGE_EPISODES
## (counted from 0) something comes up behind the scenes, and the showrunner
## picks one option. An event with a "subject" is about one survivor ("famous":
## the best known, "defiant": the angriest, "weakest": the most hurt), whose
## name replaces {name}; it needs a survivor to come up at all. An option's
## effects: "price" (it costs that much budget), "budget", "heal" (every
## survivor), "defiance" (every survivor), "head_start" (the next episode
## opens with that share of its target already watching; {viewers} in the
## text), "target" (the next target, up or down by that share), "trust",
## "card" (joins the deck; "random" draws one from the pool, {card} in the
## text; "cards" for more than one), "coin" (two effect sets, one picked at random), and for the
## subject "subject_defiance" (-99 clears it), "subject_fame",
## "subject_heal" (99 is all of it), "subject_hurt" (never below 1 HP) and
## "subject_out" (they go home alive). "after" is what the page says once
## the choice is made.
const BACKSTAGE_EPISODES: Array[int] = [2]
const BACKSTAGE := {
	"agent": {"tier": 0, "subject": "famous", "name": "THE AGENT CALLS", "text": "{name}'s agent is on line two. {name} did not have an agent last week.", "options": [
		{"label": "PAY THE RAISE", "text": "$25. {name}'s defiance drops to 0.", "price": 25, "subject_defiance": -99, "after": "{name} signs. The agent takes fifteen percent of the pen."},
		{"label": "HANG UP", "text": "{name}'s defiance rises by 1.", "subject_defiance": 1, "after": "The agent calls back. You let it ring."},
		{"label": "RELEASE THEM", "text": "{name} goes home alive, and a newcomer takes their place.", "subject_out": true, "after": "{name} leaves by the front door, which nobody has done before."},
	]},
	"leak": {"tier": 0, "name": "A LEAK TO THE PRESS", "text": "A tabloid has photographs of the Boiler Room. They are not flattering to the boiler.", "options": [
		{"label": "LEAN INTO IT", "text": "The next episode opens with {viewers} viewers already watching. Everyone's defiance rises by 1.", "head_start": 0.2, "defiance": 1, "after": "The photographs run on the front page. The boiler gets its own fan club."},
		{"label": "BUY THE PHOTOS", "text": "$20. Everyone's defiance falls by 1.", "price": 20, "defiance": -1, "after": "The photographs go in a drawer. The contestants notice that they did."},
		{"label": "DENY EVERYTHING", "text": "Nothing happens.", "after": "There is no Boiler Room. There has never been a boiler."},
	]},
	"crew": {"tier": 0, "name": "THE CREW HAS A LIST", "text": "The camera operators have formed a committee. The committee has a list, and the list has a second page.", "options": [
		{"label": "MEET THE LIST", "text": "Survivors heal 4 more. The next target rises by 10%.", "heal": 4, "target": 0.1, "after": "Shorter days, softer floors. The network notices the softer floors."},
		{"label": "BUY THEM LUNCH", "text": "$15. Survivors heal 2 more.", "price": 15, "heal": 2, "after": "The committee adjourns for sandwiches. Some of the sandwiches reach the contestants."},
		{"label": "LOSE THE LIST", "text": "+$15.", "budget": 15, "after": "The list is filed under the desk. The savings are filed under you."},
	]},
	"props": {"tier": 0, "name": "PROP DEPARTMENT CLEAR-OUT", "text": "Props is throwing things out. Some of them still work, which is why they are being thrown out.", "options": [
		{"label": "TAKE THE BOX", "text": "A random hazard card joins your deck.", "card": "random", "after": "Inside the box: {card}. Mostly intact."},
		{"label": "SELL THE BOX", "text": "+$25.", "budget": 25, "after": "Somebody across town now owns a box of your problems."},
	]},
	"fanmail": {"tier": 1, "subject": "famous", "name": "A SACK OF FAN MAIL", "text": "It is all for {name}. Some of it is ticking, but in a friendly way.", "options": [
		{"label": "READ IT ON AIR", "text": "{name}'s hits count 20% more from now on. Their defiance rises by 1.", "subject_fame": 1, "subject_defiance": 1, "after": "{name} hears their own name read out forty times, and starts to believe it."},
		{"label": "DELIVER IT QUIETLY", "text": "Everyone's defiance falls by 1.", "defiance": -1, "trust": 1, "after": "The sack goes round the green room. Somebody reads the kind ones aloud."},
		{"label": "SELL THE ADDRESSES", "text": "+$30. Everyone's defiance rises by 1.", "budget": 30, "defiance": 1, "trust": -1, "after": "Forty fans receive a brochure for discount coffins. The contestants hear about it."},
	]},
	"lunch": {"tier": 1, "name": "LUNCH WITH AN EXECUTIVE", "text": "She has ordered for you. It is a salad and a bigger target.", "options": [
		{"label": "TAKE THE DEAL", "text": "+$50 now. The next target rises by 15%.", "budget": 50, "target": 0.15, "after": "You shake on it. Her hand is cold and holds a pen."},
		{"label": "ASK A FAVOUR", "text": "$30. The next target falls by 10%.", "price": 30, "target": -0.1, "after": "A number is quietly changed on a spreadsheet nobody admits to owning."},
		{"label": "EAT THE SALAD", "text": "Nothing happens.", "after": "It is mostly leaves. So is the conversation."},
	]},
	"phone": {"tier": 1, "subject": "defiant", "name": "A CALL HOME", "text": "{name} wants one phone call. The phone in the green room is a prop, but there is a real one in your office.", "options": [
		{"label": "LEND THEM YOURS", "text": "{name}'s defiance drops to 0.", "subject_defiance": -99, "trust": 1, "after": "{name} talks for an hour. You wait in the corridor, like a person."},
		{"label": "AIR THE CALL", "text": "The next episode opens with {viewers} viewers already watching. {name}'s defiance rises by 2.", "head_start": 0.15, "subject_defiance": 2, "trust": -1, "after": "The nation hears {name}'s mother ask if they are eating properly."},
		{"label": "CHARGE THEM FOR IT", "text": "+$20. {name}'s defiance rises by 1.", "budget": 20, "subject_defiance": 1, "after": "Long distance. You round up."},
	]},
	"medic": {"tier": 1, "subject": "weakest", "name": "THE MEDIC'S REPORT", "text": "The medic says {name} should not be on television. The medic says this about everyone.", "options": [
		{"label": "PATCH THEM UP", "text": "$20. {name} is back to full health.", "price": 20, "subject_heal": 99, "after": "{name} is declared fit, in the sense that a coat fits."},
		{"label": "A SECOND OPINION", "text": "Even odds: {name} heals 6, or loses 2 HP.", "coin": [{"subject_heal": 6, "after": "The second medic is better. {name} heals 6."}, {"subject_hurt": 2, "after": "The second medic is the first medic in a hat. {name} loses 2 HP."}]},
		{"label": "FILE THE REPORT", "text": "Nothing happens.", "after": "The report joins the others, in the drawer marked LATER."},
	]},
	"audit": {"tier": 3, "name": "THE AUDITORS", "text": "Two people in grey have asked to see the receipts. All of them.", "options": [
		{"label": "SHOW THEM EVERYTHING", "text": "$20. The next target falls by 10%.", "price": 20, "target": -0.1, "after": "They find the books honest, which surprises everyone, including the books."},
		{"label": "SHOW THEM THE GOOD ONES", "text": "Even odds: +$40, or the next target rises by 10%.", "coin": [{"budget": 40, "after": "They sign off on a refund. +$40. You do not ask what for."}, {"target": 0.1, "after": "They notice the other drawer. The next target rises by 10%."}]},
		{"label": "BE OUT", "text": "Nothing happens.", "after": "You spend the afternoon in a supply cupboard. It is quite nice."},
	]},
	"visit": {"tier": 3, "subject": "defiant", "name": "A FAMILY VISIT", "text": "{name}'s family is in the car park with a banner. The banner has your name on it, and not kindly.", "options": [
		{"label": "LET THEM IN", "text": "{name}'s defiance drops to 0.", "subject_defiance": -99, "trust": 1, "after": "Twenty minutes in the canteen. {name} comes back quieter, holding a sandwich in foil."},
		{"label": "FILM THE REUNION", "text": "The next episode opens with {viewers} viewers already watching. {name}'s defiance rises by 1.", "head_start": 0.2, "subject_defiance": 1, "trust": -1, "after": "The banner tests very well with viewers aged 18 to 34."},
		{"label": "SELL THEM TICKETS", "text": "+$25.", "budget": 25, "after": "Front row. Restricted view. No refunds."},
	]},
	"merch": {"tier": 3, "subject": "famous", "name": "THE MERCHANDISE MEETING", "text": "Marketing wants a doll of {name}. The doll screams when you squeeze it.", "options": [
		{"label": "APPROVE THE DOLL", "text": "+$40. {name}'s defiance rises by 1.", "budget": 40, "subject_defiance": 1, "after": "{name} is shown the prototype. It screams. So, briefly, does {name}."},
		{"label": "GIVE THEM A CUT", "text": "+$15. {name}'s defiance falls by 2.", "budget": 15, "subject_defiance": -2, "trust": 1, "after": "{name} now owns four percent of their own face."},
		{"label": "PASS", "text": "Nothing happens.", "after": "Marketing leaves the prototype on your desk. It watches you."},
	]},
	"stunts": {"tier": 3, "name": "THE STUNT COORDINATOR QUITS", "text": "He has left a crate of things he says nobody should ever use, and a note that says the same thing in capitals.", "options": [
		{"label": "USE THEM", "text": "Two random hazard cards join your deck.", "card": "random", "cards": 2, "after": "The crate is opened. The last of it was {card}."},
		{"label": "ASK HIM BACK", "text": "$20. Survivors heal 3 more.", "price": 20, "heal": 3, "after": "He comes back for one week, and spends it padding things."},
		{"label": "RETURN THE CRATE", "text": "+$20.", "budget": 20, "after": "The supplier refunds you and asks never to hear how you got it."},
	]},
}

## Sponsor demands: each episode, if you have a sponsor, one of them wants
## something from the show and pays "pays" into the budget if it gets it.
const DEMANDS := {
	"noheal": {"text": "No healing on air.", "pays": 25},
	"closeup": {"text": "End with someone at exactly 1 HP.", "pays": 30},
	"clean": {"text": "Nobody dies.", "pays": 20},
	"bighit": {"text": "Land one hit of 8 or more.", "pays": 20},
	"everyone": {"text": "Hurt every contestant at least once.", "pays": 25},
	"calm": {"text": "No mutiny.", "pays": 20},
	"gasp": {"text": "Get the audience to gasp.", "pays": 25},
	"busy": {"text": "Play 10 cards or more.", "pays": 20},
	"bloody": {"text": "Make someone bleed.", "pays": 20},
}

## Perks shape how a contestant takes damage, earns and behaves. Weights
## pick them for the cast, from the perks the season can use.
## People who got out of earlier seasons: how many the profile remembers,
## how many can come back in one season, and the most fame they bring.
const ALUMNI_KEPT := 12
const ALUMNI_PER_SEASON := 3
const ALUMNI_FAME := 2
## The chance that someone with no perk has one their type runs to.
const TYPE_PERK_CHANCE := 0.5
## Types of contestant. Each casting pool the Talent Agency opens adds one:
## its people dress a certain way (Wardrobe.LEANINGS), say certain things
## about themselves, and more often have certain perks, so what someone is
## wearing tells you something. "weight" is how many of them answer a call.
const TYPES := {
	"anyone": {"name": "Walk-ins", "weight": 5, "tier": 0},
	"office": {"name": "Office temps", "weight": 2, "tier": 3, "perks": ["loyal", "jumpy", "pleader"], "text": "Shirts, ties, blazers and lanyards. More often Loyal, Jumpy or a Pleader.",
		"quirks": ["was told this was a team-building day", "has a hard stop at four", "brought their own stapler", "will circle back on that", "is technically on a lunch break", "replied all, once"]},
	"gym": {"name": "Gym regulars", "weight": 2, "tier": 3, "perks": ["tough", "hardy"], "text": "Headbands, vests, shorts and tracksuits. More often Tough or Hardy.",
		"quirks": ["never skips leg day", "is counting this as cardio", "sells protein powder on the side", "stretched for this", "has a personal best to beat", "calls everyone champ"]},
	"bingo": {"name": "The bingo hall", "weight": 2, "tier": 3, "perks": ["veteran", "stubborn", "fragile", "brittle"], "text": "Cardigans, bowler hats and reading glasses. More often a Veteran or Stubborn, and more often Fragile or Brittle.",
		"quirks": ["was promised a minibus home", "has outlived three hosts", "is here for the free tea", "remembers when this was a quiz", "knits between rooms", "won a ham in 1987"]},
	"showbiz": {"name": "Drama school dropouts", "weight": 2, "tier": 3, "perks": ["ham", "dramatic", "beloved"], "text": "Sunglasses, scarves, berets and spots. More often a Ham, Dramatic or Beloved.",
		"quirks": ["is between agents", "does their own stunts, now", "was nearly in an advert", "would like to thank the academy", "is saving their good side", "has a one-person show about this"]},
	"trades": {"name": "The loading dock", "weight": 2, "tier": 3, "perks": ["tough", "hothead", "conductive"], "text": "Hard hats, hi-vis, overalls and aprons. More often Tough, a Hothead or Conductive.",
		"quirks": ["could have built this set better", "is on a break, legally", "has opinions about the wiring", "brought their own tape measure", "knows a bloke", "says that'll need a permit"]},
	"students": {"name": "Freshers' week", "weight": 2, "tier": 3, "perks": ["lucky", "fainter"], "text": "Hoodies, beanies, backpacks and lab coats. More often Lucky or a Fainter.",
		"quirks": ["signed up for the free pizza", "has an essay due tomorrow", "thinks this counts as a placement", "is doing it for a dare", "came with their flatmates", "has not read the waiver either"]},
}
## Props a contestant can be given (Season.buy_gear): one each, kept until
## they leave the show. "grants" is a perk they then count as having;
## "max_hp" is health added on the spot; "wear" is what it changes about
## how they look (see Wardrobe).
const GEAR := {
	"helmet": {"name": "Crash Helmet", "text": "Makes them Tough: 1 less damage per hit.", "grants": "tough", "price": 25, "tier": 3, "wear": {"hat": "helmet"}},
	"padding": {"name": "Padded Vest", "text": "+5 maximum health, and 5 health now.", "max_hp": 5, "price": 20, "tier": 3, "wear": {"jacket": "padding"}},
	"lanyard": {"name": "Staff Lanyard", "text": "Makes them Loyal: their defiance never rises.", "grants": "loyal", "price": 20, "tier": 3, "wear": {"extra": "lanyard", "extra_c": 4}},
	"mic": {"name": "Their Own Microphone", "text": "Makes them a Ham: their gasps pay 50% more.", "grants": "ham", "price": 30, "tier": 3, "wear": {"hand": "mic"}},
	"charm": {"name": "Lucky Rabbit's Foot", "text": "Makes them Lucky: dodges 25% of hits, and a dodge still pays.", "grants": "lucky", "price": 35, "tier": 3, "wear": {"extra": "charm"}},
	"sword": {"name": "Foam Sword", "text": "Makes them Dramatic: their spectacle counts 50% more.", "grants": "dramatic", "price": 45, "tier": 3, "wear": {"hand": "sword"}},
	"shield": {"name": "Prop Shield", "text": "Makes them Stubborn: once an episode, a hit that would kill them leaves them at 1 HP.", "grants": "stubborn", "price": 50, "tier": 3, "wear": {"hand": "shield"}},
}
const PERKS := {
	"plain": {"name": "", "weight": 6, "text": "", "tier": 0},
	"tough": {"name": "Tough", "weight": 2, "text": "Takes 1 less damage per hit.", "tier": 0},
	"fragile": {"name": "Fragile", "weight": 2, "text": "Takes 1 more damage per hit.", "tier": 0},
	"lucky": {"name": "Lucky", "weight": 2, "text": "Dodges 25% of hits. A dodge still earns half the hit's spectacle, and their gasps pay as if they couldn't dodge.", "tier": 0},
	"dramatic": {"name": "Dramatic", "weight": 2, "text": "Their spectacle counts 50% more.", "tier": 0},
	"pleader": {"name": "Pleader", "weight": 1, "text": "Begs at 5 HP or less: their hits count double.", "tier": 0},
	"fainter": {"name": "Fainter", "weight": 1, "text": "Once an episode, a hit that leaves them at 3 HP or less makes them faint: untouchable for the rest of the room.", "tier": 0},
	"jumpy": {"name": "Jumpy", "weight": 1, "text": "Panics at 5 HP or less: hits roll lowest or highest only.", "tier": 0},
	# The Talent Agency's finds.
	"ham": {"name": "Ham", "weight": 2, "text": "Plays to the camera: their gasps pay 50% more.", "tier": 3},
	"hothead": {"name": "Hothead", "weight": 2, "text": "Arrives angry: 1 more defiance at the start of every episode. Their hits count 25% more.", "tier": 3},
	"hardy": {"name": "Hardy", "weight": 2, "text": "Heals twice as much between episodes.", "tier": 3},
	"veteran": {"name": "Veteran", "weight": 1, "text": "Has done a show before: arrives already known to the audience, one episode ahead of everyone else.", "tier": 3},
	"stubborn": {"name": "Stubborn", "weight": 1, "text": "Once an episode, a hit that would kill them leaves them at 1 HP.", "tier": 3},
	"brittle": {"name": "Brittle", "weight": 1, "text": "A hit of 5 or more deals 2 more.", "tier": 3},
	"loyal": {"name": "Loyal", "weight": 1, "text": "Believes in the show: their defiance never rises.", "tier": 3},
	"conductive": {"name": "Conductive", "weight": 1, "text": "Shock hits on them deal +2.", "tier": 3},
	"beloved": {"name": "Beloved", "weight": 1, "text": "Their death pays double the shock, and everyone who watches it gains 2 defiance, not 1.", "tier": 3},
}
## What the perks above are worth, where it isn't a whole number in the text.
const HAM_GASP := 1.5
const HARDY_HEAL := 2.0
const BRITTLE_FROM := 5
const BRITTLE_EXTRA := 2
const CONDUCTIVE_EXTRA := 2
const BELOVED_SHOCK := 2.0
const BELOVED_GRIEF := 2
## With the resistance's decoy, another desk's cut-in passes over anyone at
## this HP or less.
const CUT_IN_MERCY_HP := 3
## With the resistance's kill switch, once an episode the showrunner can pull
## the plug on a hit that is about to kill: the hit never lands, the episode
## loses this share of its viewers to dead air, and the contestants give
## PLUG_TRUST for it.
const PLUG_DEAD_AIR := 0.15
const PLUG_TRUST := 1
## A stay of execution (the Desk tree) forgives missing a target by less
## than this share of it.
const STAY_MARGIN := 0.1
## What the Backlot's sponsors are worth.
const PHARMA_HEAL := 2
const FAN_CLUB_VIEWERS := 8000


## Stitching, in the shop: two cards from the deck become one. The second
## is destroyed and the first, the one kept, gains from it: STITCH_DAMAGE
## more damage if both deal damage, and whatever the second leaves on its
## target or does to the roll (the keys below, with how each is worded on
## the new card). A card can be part of one stitch only.
const STITCH_DAMAGE := 1
const STITCHABLE := {
	"chill": "their next hit deals +%d",
	"bleed": "they bleed %d entering each room",
	"wet": "they're wet",
	"fear": "terrified this room",
	"shock": "shock, double on the wet",
	"spotlight": "their hits this room count +%d%%",
	"extremes": "rolls only its lowest or highest",
}
## Cards made by stitching, by id. They belong to the season that made them
## (Season.stitch), and sit here so every lookup can find them.
static var stitched := {}
static var _stitch_count := 0


## An encounter's data: one drawn for a corridor, or a special one.
static func encounter(encounter_id: String) -> Dictionary:
	if Solo.TALKS.has(encounter_id):
		return Solo.TALKS[encounter_id]
	return SPECIAL_ENCOUNTERS[encounter_id] if SPECIAL_ENCOUNTERS.has(encounter_id) else ENCOUNTERS[encounter_id]


## A card's data: one of CARDS, or a stitched card.
static func card(card_id: String) -> Dictionary:
	return stitched[card_id] if stitched.has(card_id) else CARDS[card_id]


## A card's rarity, as an index into RARITIES.
## What kind of card it is, as an id: "heal", "shock", "water", "bleed",
## "defiance", "setup", "wide", "exact", "all" or "plain". The first that
## fits, in that order. DeskPanel.mark() draws each kind its own way.
static func kind_of(data: Dictionary) -> String:
	# A card under a banner keeps the kind it was printed as.
	if data.has("banner_kind"):
		return str(data["banner_kind"])
	if data.has("tool"):
		return "tool"
	# The One-Man Show's: frights, laughs at his expense, kindness, and
	# cards that change his mind.
	if data.has("fright_min") and not data.has("min"):
		return "fright"
	if data.has("laughs") or data.has("spotlight") and int(data.get("his_trust", 0)) < 0:
		return "laugh"
	if data.has("heart") or data.has("settle"):
		return "heart"
	if data.has("will"):
		return "nudge"
	if data.has("heal_min"):
		return "heal"
	if data.has("shock"):
		return "shock"
	if data.has("wet"):
		return "water"
	if data.has("bleed") or data.has("per_bleed"):
		return "bleed"
	if data.has("calm") or data.has("rile") or data.has("cow"):
		return "defiance"
	if str(data["target"]) == "none" or data.has("spotlight") or data.has("fear") or data.has("replay"):
		return "setup"
	if data.has("coin") or data.has("extremes") or int(data.get("max", 0)) - int(data.get("min", 0)) >= 8:
		return "wide"
	if data.has("half") or data.has("finish") or int(data.get("min", 0)) == int(data.get("max", 1)):
		return "exact"
	if str(data["target"]) == "all":
		return "all"
	return "plain"


## The department (DEPARTMENTS) a card of `kind` belongs to, or "" for
## none (plain hits).
static func department_of(kind: String) -> String:
	for department_id: String in DEPARTMENTS:
		if (DEPARTMENTS[department_id]["kinds"] as Array).has(kind):
			return department_id
	return ""


## `data` (a card) with the banners of `departments` it falls under: their
## keys added to its own (numbers add up, anything else is set), "banner"
## naming the department (a card shows its "short" at its foot) and
## "banner_kind" the kind it was printed as. Unchanged if none fly.
static func with_banners(data: Dictionary, departments: Array) -> Dictionary:
	if data.is_empty() or departments.is_empty():
		return data
	var department_id := department_of(kind_of(data))
	if department_id.is_empty() or not departments.has(department_id):
		return data
	var out := data.duplicate()
	var banner: Dictionary = DEPARTMENTS[department_id]["banner"]
	for key: String in banner:
		var value: Variant = banner[key]
		if (value is int or value is float) and out.has(key) and not (out[key] is bool):
			out[key] = out[key] + value
		else:
			out[key] = value
	out["banner"] = department_id
	out["banner_kind"] = kind_of(data)
	return out


static func rarity(card_id: String) -> int:
	return clampi(int(card(card_id).get("rarity", 0)), 0, RARITIES.size() - 1)


## What `donor` would give `host` if they were stitched: "damage"
## (STITCH_DAMAGE more, when both deal damage) and any STITCHABLE keys the
## donor has that the host lacks (or can take more of). Empty if they can't
## be stitched: see stitch_refusal().
static func grafts(host: Dictionary, donor: Dictionary) -> Array[String]:
	var keys: Array[String] = []
	if host.has("stitched") or donor.has("stitched") or str(host["target"]) == "none":
		return keys
	if host.has("min") and (donor.has("min") or donor.has("coin") or donor.has("half")):
		keys.append("damage")
	for key: String in STITCHABLE:
		if donor.has(key) and (not host.has(key) or key in ["chill", "bleed", "spotlight"]):
			keys.append(key)
	return keys


## Why `donor` can't be sewn into `host`, in a few words, or "" if it can.
## With no donor ({}), why `host` can't be the card that is kept.
static func stitch_refusal(host: Dictionary, donor: Dictionary = {}) -> String:
	if host.has("stitched"):
		return "Already stitched: a card can be stitched once."
	if str(host["target"]) == "none":
		return "It plays on the room, not on a contestant, so there is nothing to sew onto."
	if donor.is_empty():
		return ""
	if donor.has("stitched"):
		return "Already stitched: a card can be stitched once."
	if grafts(host, donor).is_empty():
		return "Nothing to add: it leaves nothing new on its target%s." % ("" if host.has("min") else ", and %s deals no rolled damage to add to" % host["name"])
	return ""


## What stitching `donor` into `host` would add, as phrases for the new
## card ("+1 damage", "their next hit deals +3"). Empty if they can't be.
static func graft_phrases(host: Dictionary, donor: Dictionary) -> PackedStringArray:
	var phrases := PackedStringArray()
	for key in grafts(host, donor):
		match key:
			"damage":
				phrases.append("+%d damage" % STITCH_DAMAGE)
			"chill", "bleed":
				phrases.append(str(STITCHABLE[key]) % int(donor[key]))
			"spotlight":
				phrases.append(str(STITCHABLE[key]) % roundi(float(donor[key]) * 100.0))
			_:
				phrases.append(str(STITCHABLE[key]))
	return phrases


## `text`, a card's description, with the damage it quotes changed to
## `made`'s: "3-7 damage" becomes "4-8 damage", "Exactly 2" becomes
## "Exactly 3", "1 damage or 6" becomes "2 damage or 7". A description that
## quotes damage some other way is left to the "+1 damage" written after it.
static func _retext_damage(text: String, made: Dictionary) -> String:
	var low := int(made["min"])
	var high := int(made["max"])
	var patterns := [
		[r"\d+-\d+( shock)? damage", "%d-%d$1 damage" % [low, high]],
		[r"Exactly \d+ damage", "Exactly %d damage" % low],
		[r"\d+ damage or \d+", "%d damage or %d" % [low, high]],
		[r"^\d+ damage", "%d damage" % low],
	]
	for pair: Array in patterns:
		var expression := RegEx.create_from_string(str(pair[0]))
		if expression.search(text) != null:
			return expression.sub(text, str(pair[1]))
	return text


## The card stitching `donor_id` into `host_id` would make, without making
## it: for the shop to show before the player pays. {} if they can't be.
static func stitch_preview(host_id: String, donor_id: String) -> Dictionary:
	var host := card(host_id)
	var donor := card(donor_id)
	var keys := grafts(host, donor)
	if keys.is_empty():
		return {}
	var made := host.duplicate()
	for key in keys:
		match key:
			"damage":
				made["min"] = int(host["min"]) + STITCH_DAMAGE
				made["max"] = int(host["max"]) + STITCH_DAMAGE
			"chill", "bleed":
				made[key] = int(host.get(key, 0)) + int(donor[key])
			"spotlight":
				made[key] = float(host.get(key, 0.0)) + float(donor[key])
			_:
				made[key] = true
	made["name"] = "%s +" % host["name"]
	var text := str(host["text"])
	if keys.has("damage"):
		text = _retext_damage(text, made)
	made["text"] = "%s Sewn in: %s." % [text, ", ".join(graft_phrases(host, donor))]
	# A heavy donor makes the card dearer to play.
	made["cost"] = int(host["cost"]) + (1 if int(donor["cost"]) >= 2 else 0)
	made["stitched"] = true
	made["tier"] = 0
	return made


## The card punching up `card_id` would make, without making it, or {} if it
## can't be: a card that rolls damage deals PUNCH_DAMAGE more (a coin
## PUNCH_COIN), a heal heals PUNCH_HEAL more, bleeding and calming are 1
## stronger, and anything else costs 1 airtime less if it costs any. A card
## is improved once: punched up or stitched, not both.
static func punch_preview(card_id: String) -> Dictionary:
	var data := card(card_id)
	if data.is_empty() or data.has("stitched"):
		return {}
	var made := data.duplicate()
	var text := str(data["text"])
	var note := ""
	if data.has("min") and data.has("max"):
		made["min"] = int(data["min"]) + PUNCH_DAMAGE
		made["max"] = int(data["max"]) + PUNCH_DAMAGE
		made["text"] = _retext_damage(text, made)
		if made["text"] == text:
			note = "+%d damage" % PUNCH_DAMAGE
	elif data.has("coin"):
		made["coin"] = int(data["coin"]) + PUNCH_COIN
		made["text"] = text.replace("%d damage" % int(data["coin"]), "%d damage" % int(made["coin"]))
	elif data.has("heal_min"):
		made["heal_min"] = int(data["heal_min"]) + PUNCH_HEAL
		made["heal_max"] = int(data["heal_max"]) + PUNCH_HEAL
		note = "heals %d more" % PUNCH_HEAL
	elif data.has("bleed"):
		made["bleed"] = int(data["bleed"]) + 1
		note = "1 more bleeding"
	elif data.has("calm"):
		made["calm"] = int(data["calm"]) + 1
		note = "defiance falls by 1 more"
	elif int(data["cost"]) > 0:
		made["cost"] = int(data["cost"]) - 1
		note = "costs 1 less"
	else:
		return {}
	if not note.is_empty():
		made["text"] = "%s Punched up: %s." % [text, note]
	made["name"] = "%s +" % data["name"]
	made["stitched"] = true
	made["punched"] = true
	made["tier"] = 0
	return made


## Punches up a copy of `card_id` and registers the new card. Returns its
## id, or "" if it can't be punched up.
static func punch(card_id: String) -> String:
	var made := punch_preview(card_id)
	if made.is_empty():
		return ""
	_stitch_count += 1
	var id := "stitch_%d" % _stitch_count
	stitched[id] = made
	return id


## Sews `donor_id` into a copy of `host_id` and registers the new card.
## Returns its id, or "" if the two can't be stitched.
static func stitch(host_id: String, donor_id: String) -> String:
	var made := stitch_preview(host_id, donor_id)
	if made.is_empty():
		return ""
	_stitch_count += 1
	var id := "stitch_%d" % _stitch_count
	stitched[id] = made
	return id


## Puts a saved season's stitched cards back, keeping new ids clear of them.
static func restore_stitched(saved: Dictionary) -> void:
	for id: String in saved:
		stitched[id] = saved[id]
		_stitch_count = maxi(_stitch_count, int(id.get_slice("_", 1)))


## Ids from `pool` (CARDS, SPONSORS, ROOMS, PERKS, ENCOUNTERS or BACKSTAGE) a season can use:
## the tier 0 ones plus whatever is in `unlocks`, or all of them if
## `everything` is set.
static func available(pool: Dictionary, unlocks: Array[String], everything: bool) -> Array[String]:
	var ids: Array[String] = []
	for id: String in pool:
		# The One-Man Show's own content is for its seasons only (Season.pool_ids),
		# and tools are bought for the kit, not the deck (Season.tool_pool).
		if pool[id].has("solo") or pool[id].has("tool") or RETIRED.has(id):
			continue
		if everything or int(pool[id]["tier"]) == 0 or unlocks.has(id):
			ids.append(id)
	return ids


## The rooms for one episode: the first, two different ones drawn from
## `room_ids` (the rooms the season can use), and the last.
static func draw_rooms(rng: RandomNumberGenerator, room_ids: Array[String]) -> Array[String]:
	var middle := room_ids.duplicate()
	middle.erase(FIRST_ROOM)
	middle.erase(LAST_ROOM)
	var rooms: Array[String] = [FIRST_ROOM]
	while rooms.size() < ROOMS_PER_EPISODE - 1 and not middle.is_empty():
		rooms.append(middle.pop_at(rng.randi_range(0, middle.size() - 1)))
	rooms.append(LAST_ROOM)
	return rooms


## The tier of DEFIANCE_TIERS a contestant with `defiance` acts from, or {}
## below the first.
static func defiance_tier(defiance: int) -> Dictionary:
	var reached := {}
	for tier in DEFIANCE_TIERS:
		if defiance >= int(tier["from"]):
			reached = tier
	return reached


## What `viewers` are worth to the shop, before any bonus (see BUDGET_RATE).
static func budget_for(viewers: int) -> int:
	return roundi(BUDGET_RATE * sqrt(maxf(0.0, viewers) / 1000.0))


## The ids of the route themes of one `danger`.
static func themes_of(danger: int) -> Array[String]:
	var ids: Array[String] = []
	for id: String in THEMES:
		if int(THEMES[id]["danger"]) == danger and not RETIRED.has(id):
			ids.append(id)
	return ids


## The best of RATINGS_TIERS that `viewers` reach against `target`, or {}.
static func ratings_tier(viewers: int, target: int) -> Dictionary:
	var best := {}
	for tier in RATINGS_TIERS:
		if target > 0 and viewers >= roundi(target * float(tier["at"])):
			best = tier
	return best


## The tier after the one `viewers` have reached, or {} at the top.
static func next_ratings_tier(viewers: int, target: int) -> Dictionary:
	for tier in RATINGS_TIERS:
		if viewers < roundi(target * float(tier["at"])):
			return tier
	return {}


## Survivor payout by how close to zero they ended: the closer, the better.
## At exactly 1 HP it is the jackpot, in full for a `nailbiter` (see
## NAILBITER_GASP).
static func close_call_multiplier(hp: int, max_hp: int, sponsors: Array, nailbiter := true) -> float:
	if hp <= 0:
		return 0.0
	if hp == 1:
		return (20.0 if sponsors.has("thread") else 10.0) * (1.0 if nailbiter else SAFE_JACKPOT_SHARE)
	var ratio := float(hp) / float(maxi(1, max_hp))
	if ratio <= 0.15:
		return 5.0
	if ratio <= 0.3:
		return 3.0
	if ratio <= 0.5:
		return 1.5
	return 1.0


## The highest HP below `hp` that pays a better multiplier, or 0 at 1 HP.
static func next_close_call_hp(hp: int, max_hp: int, sponsors: Array, nailbiter := true) -> int:
	var current := close_call_multiplier(hp, max_hp, sponsors, nailbiter)
	for lower in range(hp - 1, 0, -1):
		if close_call_multiplier(lower, max_hp, sponsors, nailbiter) > current:
			return lower
	return 0


## What a death pays, as a multiple of the contestant's spectacle.
static func shock_multiplier(sponsors: Array) -> float:
	return SHOCK_MULTIPLIER * (2.0 if sponsors.has("coffins") else 1.0)


## Viewers a contestant in this state brings in when the episode ends.
## Survivors are paid for how close they came, plus their gasps; the dead
## pay the shock, scaled by `shock_scale` (fatigue, and anything that raised
## the stakes in the room they died in).
## `nailbiter` is whether they have had the scare that pays the full jackpot.
static func payout(hp: int, max_hp: int, spectacle: float, gasp: float, sponsors: Array, shock_scale := 1.0, nailbiter := true) -> int:
	if hp <= 0:
		return roundi(spectacle * shock_multiplier(sponsors) * shock_scale * VIEWERS_PER_SPECTACLE)
	return roundi(spectacle * close_call_multiplier(hp, max_hp, sponsors, nailbiter) * (1.0 + gasp) * VIEWERS_PER_SPECTACLE)


static func close_call_label(multiplier: float) -> String:
	if multiplier >= 10.0:
		return "HANGING BY A THREAD"
	if multiplier >= 5.0:
		return "BARELY BREATHING"
	if multiplier >= 3.0:
		return "BADLY HURT"
	if multiplier >= 1.5:
		return "ROUGHED UP"
	return "FINE, SADLY"
