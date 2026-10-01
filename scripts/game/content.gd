class_name Content
extends RefCounted

## Every card, sponsor, room, perk and number the game runs on, in one place
## so tuning means editing this file.
##
## Cards, sponsors, rooms and encounters carry a "tier". Tier 0 is what a
## new showrunner starts with; anything higher has to be unlocked in the
## Network tree (scripts/game/network.gd), by id. See available().

const GROUP_SIZE := 5
const CAST_SIZE := 100
const EPISODE_TARGETS: Array[int] = [40000, 75000, 140000, 240000, 380000]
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
## MAX_ACT_CHANCE). At ESCAPE_DEFIANCE they may make a run for it.
const DEFIANCE_TO_ACT := 2
const DEFIANCE_ACT_CHANCE := 0.2
const MAX_ACT_CHANCE := 0.8
const ESCAPE_DEFIANCE := 4
## What a defiant contestant may do (see Episode._defiant_acts).
const DEFIANT_ACTS: Array[String] = ["sabotage", "shield", "rally", "mic", "camera", "run"]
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
## Share of hits a Lucky contestant dodges, and the share of the dodged
## hit's damage that still counts as spectacle: the crowd loves a near miss.
const LUCKY_DODGE_CHANCE := 0.25
const LUCKY_DODGE_SPECTACLE := 0.5
## At this HP or less a Pleader begs and a Jumpy contestant panics.
const NERVE_HP := 5
## A hit that leaves a Fainter at this HP or less knocks them out for the room.
const FAINT_HP := 3
## Budget earned per 1,000 viewers.
const BUDGET_PER_K_VIEWERS := 1.0
## Ad slots: a new showrunner's season holds SPONSOR_SLOTS sponsors and the
## Network's sales branch adds the rest, up to MAX_SPONSOR_SLOTS. A season
## made without a profile (today's broadcast, the tests, the sim) has
## OPEN_SPONSOR_SLOTS.
const SPONSOR_SLOTS := 1
const OPEN_SPONSOR_SLOTS := 3
const MAX_SPONSOR_SLOTS := 4
## Each episode survived makes a contestant's hits count this much more: the
## audience knows them now.
const FAME_BONUS := 0.2
## Each death in a season pays this share of what the one before it paid.
const SHOCK_FATIGUE := 0.8
## Every episode the audience picks a favourite. Their hits count this much
## more, and if they die the episode loses this share of its viewers.
const FAVOURITE_BONUS := 0.3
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
const CUT_IN_CARDS: Array[String] = ["", "", "pit", "blade", "mimic"]
## Shop services: cutting a card from the deck, rerolling the offers (the
## price rises with each reroll in one visit), and settling a star's
## defiance. The deck can't be cut below MIN_DECK cards.
const CUT_PRICE := 20
const STITCH_PRICE := 40
const REROLL_PRICE := 10
const BRIBE_PRICE := 30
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
## (everyone else loses it).
const CARDS := {
	"blade": {"name": "Swinging Blade", "cost": 1, "min": 3, "max": 7, "target": "one", "text": "3-7 damage.", "price": 20, "tier": 0},
	"pit": {"name": "Pit of Mild Regret", "cost": 1, "min": 2, "max": 4, "target": "one", "text": "2-4 damage.", "price": 15, "tier": 0},
	"laser": {"name": "Precision Laser", "cost": 1, "min": 2, "max": 2, "target": "one", "text": "Exactly 2 damage. Surgical.", "price": 30, "tier": 0},
	"mimic": {"name": "Snapping Mimic", "cost": 1, "min": 4, "max": 6, "target": "one", "text": "4-6 damage.", "price": 25, "tier": 0},
	"wrecking": {"name": "Wrecking Ball", "cost": 2, "min": 6, "max": 12, "target": "one", "text": "6-12 damage. Subtle.", "price": 35, "tier": 0},
	"frost": {"name": "Frost Vent", "cost": 1, "min": 1, "max": 3, "chill": 3, "target": "one", "text": "1-3 damage. Their next hit deals +3.", "price": 30, "tier": 0},
	"coin": {"name": "Rigged Coin", "cost": 1, "coin": 10, "target": "one", "text": "50%: 10 damage. 50%: nothing. Fun!", "price": 25, "tier": 0},
	"papercuts": {"name": "Paper Cut Storm", "cost": 1, "min": 1, "max": 2, "target": "all", "text": "1-2 damage to everyone.", "price": 25, "tier": 0},
	"flame": {"name": "Flame Jet", "cost": 2, "min": 1, "max": 4, "target": "all", "text": "1-4 damage to everyone.", "price": 35, "tier": 0},
	"ceiling": {"name": "Collapsing Ceiling", "cost": 3, "min": 3, "max": 6, "target": "all", "text": "3-6 damage to everyone.", "price": 45, "tier": 0},
	"bandage": {"name": "Bandage Drone", "cost": 1, "heal_min": 3, "heal_max": 6, "target": "one", "text": "Heal 3-6. Stops bleeding.", "price": 20, "tier": 0},
	"medic": {"name": "Medic Intern", "cost": 2, "heal_min": 1, "heal_max": 3, "target": "all", "text": "Heal everyone 1-3. He's trying his best.", "price": 30, "tier": 0},
	"guilt": {"name": "Guilt Trip", "cost": 0, "spotlight": 1.0, "target": "one", "text": "No damage. Their hits this room count double.", "price": 30, "tier": 0},
	"laugh": {"name": "Laugh Track", "cost": 1, "room_bonus": 0.5, "target": "none", "text": "Every hit this room is worth +50% spectacle.", "price": 30, "tier": 0},
	# Precision: land exactly where you mean to.
	"tack": {"name": "Tack on the Chair", "cost": 0, "min": 1, "max": 1, "target": "one", "text": "Exactly 1 damage.", "price": 35, "tier": 1},
	"half": {"name": "Measured Drop", "cost": 2, "half": true, "target": "one", "text": "Half their HP, rounded down. Ignores perks.", "price": 40, "tier": 1},
	"trustfall": {"name": "Trust Fall", "cost": 1, "min": 1, "max": 1, "target": "all", "text": "Exactly 1 damage to everyone.", "price": 25, "tier": 1},
	# Chaos: wide rolls and big gasps.
	"mystery": {"name": "Mystery Box", "cost": 1, "min": 1, "max": 12, "target": "one", "text": "1-12 damage. Nobody knows.", "price": 25, "tier": 1},
	"dice": {"name": "Loaded Dice", "cost": 1, "min": 1, "max": 6, "extremes": true, "target": "one", "text": "1 damage or 6. Nothing between.", "price": 25, "tier": 1},
	"dare": {"name": "The Dare", "cost": 0, "fear": true, "target": "one", "text": "No damage. Terrified this room: hits roll lowest or highest.", "price": 25, "tier": 2},
	"sudden": {"name": "Sudden Death Round", "cost": 1, "gasp_bonus": 1.0, "target": "none", "text": "Gasps this room pay double.", "price": 35, "tier": 2},
	# Yo-yo: patch them up and hurt them again.
	"adrenaline": {"name": "Adrenaline Shot", "cost": 1, "heal_min": 2, "heal_max": 4, "spotlight": 0.5, "target": "one", "text": "Heal 2-4. Their hits this room count +50%.", "price": 30, "tier": 1},
	"wind": {"name": "Second Wind", "cost": 2, "heal_min": 8, "heal_max": 12, "target": "one", "text": "Heal 8-12. Back on your feet!", "price": 35, "tier": 2},
	# Water and electricity.
	"bucket": {"name": "Bucket of Water", "cost": 0, "min": 1, "max": 1, "wet": true, "target": "one", "text": "1 damage. They're wet.", "price": 25, "tier": 1},
	"sprinklers": {"name": "Sprinkler Test", "cost": 1, "wet": true, "target": "all", "text": "No damage. Everyone is wet.", "price": 20, "tier": 1},
	"buzzer": {"name": "Joy Buzzer", "cost": 1, "min": 2, "max": 3, "shock": true, "target": "one", "text": "2-3 shock damage. Double on the wet.", "price": 25, "tier": 1},
	"toaster": {"name": "Bathtub Toaster", "cost": 2, "min": 4, "max": 8, "shock": true, "target": "one", "text": "4-8 shock damage. Double on the wet.", "price": 35, "tier": 2},
	"wirefloor": {"name": "Live Wire Floor", "cost": 2, "min": 1, "max": 3, "shock": true, "target": "all", "text": "1-3 shock damage to everyone. Double on the wet.", "price": 40, "tier": 2},
	# Bleed: damage that keeps coming, room after room.
	"razor": {"name": "Razor Wire", "cost": 1, "min": 1, "max": 2, "bleed": 1, "target": "one", "text": "1-2 damage. They bleed 1 entering each room.", "price": 25, "tier": 1},
	"leeches": {"name": "Leech Tank", "cost": 1, "bleed": 2, "target": "one", "text": "No damage now. They bleed 2 entering each room.", "price": 30, "tier": 2},
	# Shock value: deaths as a business plan.
	"guillotine": {"name": "Budget Guillotine", "cost": 2, "min": 8, "max": 16, "target": "one", "text": "8-16 damage. It was on sale.", "price": 35, "tier": 2},
	# Defiance: a grudge is a resource.
	"hush": {"name": "Hush Money", "cost": 1, "calm": 2, "target": "one", "text": "No damage. Their defiance falls by 2.", "price": 25, "tier": 2},
	"example": {"name": "Make an Example", "cost": 2, "min": 3, "max": 6, "cow": 1, "target": "one", "text": "3-6 damage. Everyone else's defiance falls by 1.", "price": 35, "tier": 2},
	"openmic": {"name": "Open Mic", "cost": 0, "spotlight": 2.0, "rile": 2, "target": "one", "text": "No damage. Their hits this room count triple. Their defiance rises by 2.", "price": 30, "tier": 2},
	"montage": {"name": "Tearful Montage", "cost": 1, "death_bonus": 1.0, "target": "none", "text": "Deaths this room pay double.", "price": 30, "tier": 2},
}
const STARTING_DECK: Array[String] = ["blade", "blade", "pit", "pit", "pit", "laser", "laser", "flame", "papercuts", "bandage", "bandage", "frost", "guilt"]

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
}

## An episode runs FIRST_ROOM, two rooms drawn from the rest, then LAST_ROOM.
## Each room's rule applies while the contestants are in it.
const ROOMS_PER_EPISODE := 4
const FIRST_ROOM := "green"
const LAST_ROOM := "finale"
const ROOMS := {
	"green": {"name": "THE GREEN ROOM", "text": "No rule here. One contestant on the brink out-rates five with bruises.", "tier": 0},
	"blades": {"name": "BLADE HALL", "text": "Single-target hits can roll 2 higher.", "single_max": 2, "tier": 0},
	"splash": {"name": "THE SPLASH ZONE", "text": "Everyone enters wet: their next shock hit is doubled.", "enter_wet": true, "tier": 0},
	"dark": {"name": "THE DARK CORRIDOR", "text": "Everyone is terrified: hits roll lowest or highest only.", "enter_fear": true, "tier": 1},
	"boiler": {"name": "THE BOILER ROOM", "text": "Everyone takes 1 damage on the way in.", "enter_damage": 1, "tier": 1},
	"infirmary": {"name": "THE INFIRMARY", "text": "Everyone heals 2 on the way in.", "enter_heal": 2, "tier": 1},
	"lounge": {"name": "THE SPONSOR LOUNGE", "text": "+1 airtime in this room.", "airtime": 1, "tier": 1},
	"confessional": {"name": "THE CONFESSIONAL", "text": "The weakest contestant is in the spotlight: their hits count double.", "spotlight_lowest": true, "tier": 1},
	"locker": {"name": "THE MEAT LOCKER", "text": "Everyone enters chilled: their next hit deals +2.", "enter_chill": 2, "tier": 1},
	"finale": {"name": "THE FINALE STAGE", "text": "Every hit is worth +50% spectacle.", "room_bonus": 0.5, "tier": 0},
}

## Executive orders: on the episodes in ORDER_EPISODES (counted from 0), a
## network executive adds one of these for the whole episode. "ban_target"
## forbids cards with that target; "airtime" changes airtime per room;
## "no_gasp" turns gasps off; "protect" marks one contestant whose death
## costs "penalty" of the episode's viewers; "need_death" costs "penalty"
## if nobody dies.
const ORDER_EPISODES: Array[int] = [2, 4]
const ORDERS := {
	"nogroups": {"name": "NO GROUP HAZARDS", "text": "Legal says no hit-everyone cards this week.", "ban_target": "all"},
	"nephew": {"name": "THE SPONSOR'S NEPHEW", "text": "One contestant must survive, or the episode loses half its viewers.", "protect": true, "penalty": 0.5},
	"blood": {"name": "SOMEONE DIES TONIGHT", "text": "If nobody dies, the episode loses 30% of its viewers.", "need_death": true, "penalty": 0.3},
	"cuts": {"name": "BUDGET CUTS", "text": "1 less airtime in every room.", "airtime": -1},
	"family": {"name": "FAMILY HOUR", "text": "Gasps pay nothing this week.", "no_gasp": true},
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
	"blindspot": {"tier": 1, "name": "A CAMERA BLIND SPOT", "text": "The group has found a corner the cameras can't see, and sat down in it.", "options": [
		{"label": "LET THEM REST", "text": "Everyone heals 3. 1 less airtime in the next room.", "heal": 3, "airtime": -1, "trust": 1},
		{"label": "FLUSH THEM OUT", "text": "Everyone takes 1 damage. +1 airtime in the next room. Defiance rises by 1.", "damage": [1, 1], "airtime": 1, "defiance": 1},
		{"label": "PRETEND YOU DIDN'T SEE", "text": "Everyone's defiance falls by 1.", "defiance": -1, "trust": 1},
	]},
	"stunt": {"tier": 0, "name": "A SPONSOR STUNT", "text": "A sponsor would like the contestants to try the product. The product is not ready.", "options": [
		{"label": "DO THE STUNT", "text": "+$30. Everyone takes 1-2 damage.", "budget": 30, "damage": [1, 2]},
		{"label": "DO IT TWICE", "text": "+$60. Everyone takes 2-4 damage. Defiance rises by 1.", "budget": 60, "damage": [2, 4], "defiance": 1},
		{"label": "DECLINE POLITELY", "text": "Nothing happens.", "trust": 1},
	]},
	"contraband": {"tier": 1, "name": "CONTRABAND", "text": "One of them has been hiding a first-aid kit since the green room.", "options": [
		{"label": "CONFISCATE IT", "text": "A Bandage Drone goes into your hand. Defiance rises by 1.", "card": "bandage", "defiance": 1},
		{"label": "LET THEM USE IT", "text": "Your weakest contestant heals 5. Everyone's defiance falls by 1.", "heal_lowest": 5, "defiance": -1, "trust": 1},
		{"label": "MAKE IT A SEGMENT", "text": "+15,000 viewers. Everyone heals 2.", "viewers": 15000, "heal": 2},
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
## text), "coin" (two effect sets, one picked at random), and for the
## subject "subject_defiance" (-99 clears it), "subject_fame",
## "subject_heal" (99 is all of it), "subject_hurt" (never below 1 HP) and
## "subject_out" (they go home alive). "after" is what the page says once
## the choice is made.
const BACKSTAGE_EPISODES: Array[int] = [1, 3]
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
}

## Sponsor demands: each episode, if you have a sponsor, one of them wants
## something from the show and pays "pays" into the budget if it gets it.
const DEMANDS := {
	"noheal": {"text": "No healing on air.", "pays": 25},
	"closeup": {"text": "End with someone at exactly 1 HP.", "pays": 30},
	"clean": {"text": "Nobody dies.", "pays": 20},
	"bighit": {"text": "Land one hit of 8 or more.", "pays": 20},
	"everyone": {"text": "Hurt every contestant at least once.", "pays": 25},
}

## Perks shape how a contestant takes damage. Weights pick them for the cast.
const PERKS := {
	"plain": {"name": "", "weight": 6, "text": ""},
	"tough": {"name": "Tough", "weight": 2, "text": "Takes 1 less damage per hit."},
	"fragile": {"name": "Fragile", "weight": 2, "text": "Takes 1 more damage per hit."},
	"lucky": {"name": "Lucky", "weight": 2, "text": "Dodges 25% of hits. A dodge still earns half the hit's spectacle, and their gasps pay for the whole danger: the dodge makes them safer, not duller."},
	"dramatic": {"name": "Dramatic", "weight": 2, "text": "Their spectacle counts 50% more."},
	"pleader": {"name": "Pleader", "weight": 1, "text": "Begs at 5 HP or less: their hits count double."},
	"fainter": {"name": "Fainter", "weight": 1, "text": "Once an episode, a hit that leaves them at 3 HP or less makes them faint: untouchable for the rest of the room."},
	"jumpy": {"name": "Jumpy", "weight": 1, "text": "Panics at 5 HP or less: hits roll lowest or highest only."},
}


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
	return SPECIAL_ENCOUNTERS[encounter_id] if SPECIAL_ENCOUNTERS.has(encounter_id) else ENCOUNTERS[encounter_id]


## A card's data: one of CARDS, or a stitched card.
static func card(card_id: String) -> Dictionary:
	return stitched[card_id] if stitched.has(card_id) else CARDS[card_id]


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


## `text`, a card's description, with the damage it quotes changed from
## `host`'s to `made`'s: "3-7 damage" becomes "4-8 damage", "Exactly 2" becomes
## "Exactly 3", "1 damage or 6" becomes "2 damage or 7". A description that
## quotes damage some other way is left to the "+1 damage" written after it.
static func _retext_damage(text: String, host: Dictionary, made: Dictionary) -> String:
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
		text = _retext_damage(text, host, made)
	made["text"] = "%s Sewn in: %s." % [text, ", ".join(graft_phrases(host, donor))]
	# A heavy donor makes the card dearer to play.
	made["cost"] = int(host["cost"]) + (1 if int(donor["cost"]) >= 2 else 0)
	made["stitched"] = true
	made["tier"] = 0
	return made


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


## Ids from `pool` (CARDS, SPONSORS, ROOMS, ENCOUNTERS or BACKSTAGE) a season can use:
## the tier 0 ones plus whatever is in `unlocks`, or all of them if
## `everything` is set.
static func available(pool: Dictionary, unlocks: Array[String], everything: bool) -> Array[String]:
	var ids: Array[String] = []
	for id: String in pool:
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


## Survivor payout by how close to zero they ended: the closer, the better.
static func close_call_multiplier(hp: int, max_hp: int, sponsors: Array) -> float:
	if hp <= 0:
		return 0.0
	if hp == 1:
		return 20.0 if sponsors.has("thread") else 10.0
	var ratio := float(hp) / float(maxi(1, max_hp))
	if ratio <= 0.15:
		return 5.0
	if ratio <= 0.3:
		return 3.0
	if ratio <= 0.5:
		return 1.5
	return 1.0


## The highest HP below `hp` that pays a better multiplier, or 0 at 1 HP.
static func next_close_call_hp(hp: int, max_hp: int, sponsors: Array) -> int:
	var current := close_call_multiplier(hp, max_hp, sponsors)
	for lower in range(hp - 1, 0, -1):
		if close_call_multiplier(lower, max_hp, sponsors) > current:
			return lower
	return 0


## What a death pays, as a multiple of the contestant's spectacle.
static func shock_multiplier(sponsors: Array) -> float:
	return SHOCK_MULTIPLIER * (2.0 if sponsors.has("coffins") else 1.0)


## Viewers a contestant in this state brings in when the episode ends.
## Survivors are paid for how close they came, plus their gasps; the dead
## pay the shock, scaled by `shock_scale` (fatigue, and anything that raised
## the stakes in the room they died in).
static func payout(hp: int, max_hp: int, spectacle: float, gasp: float, sponsors: Array, shock_scale := 1.0) -> int:
	if hp <= 0:
		return roundi(spectacle * shock_multiplier(sponsors) * shock_scale * VIEWERS_PER_SPECTACLE)
	return roundi(spectacle * close_call_multiplier(hp, max_hp, sponsors) * (1.0 + gasp) * VIEWERS_PER_SPECTACLE)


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
