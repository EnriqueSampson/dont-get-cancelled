class_name Network
extends RefCounted

## The Network: what a showrunner builds between seasons. Finished seasons go
## into a back catalogue and earn royalties as reruns, including while the
## game is closed. Royalties buy nodes on the tree below, which add cards,
## sponsors, rooms and encounters to the pool, improve every season's start,
## grow the catalogue, and open new season formats.
##
## A node: "name", "text", "cost", "requires" (node ids that must be owned),
## "at" (column and row on the tree) and one or more of "unlocks" (content
## ids), "perks" ({name: amount}, see Profile.perk) and "format" (an id in
## FORMATS). A node is revealed once everything it requires is owned; until
## then the tree shows only that something is there.

const ROOT := "pilot"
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

const COLUMNS: Array[String] = ["SYNDICATION", "PRODUCTION", "CRAFT", "HAZARDS", "MALPRACTICE", "WATERWORKS", "SALES", "FACILITIES"]

const NODES := {
	"pilot": {"name": "THE PILOT", "text": "The show that started it all. It's yours now.", "cost": 0, "requires": [], "at": Vector2i(3, 0)},
	# Syndication: the catalogue and what it earns.
	"shelf2": {"name": "A SECOND SHELF", "text": "Room for 2 more seasons in the back catalogue.", "cost": 30, "requires": ["pilot"], "at": Vector2i(0, 1), "perks": {"rerun_slots": 2}},
	"idle1": {"name": "LATE-NIGHT SLOTS", "text": "Reruns keep earning for 4 more hours while you're away.", "cost": 45, "requires": ["shelf2"], "at": Vector2i(0, 2), "perks": {"idle_hours": 4}},
	"royalty1": {"name": "BETTER LAWYERS", "text": "All royalties +25%.", "cost": 70, "requires": ["idle1"], "at": Vector2i(0, 3), "perks": {"royalty_bonus": 0.25}},
	"shelf3": {"name": "THE VAULT", "text": "Room for 3 more seasons in the back catalogue.", "cost": 110, "requires": ["royalty1"], "at": Vector2i(0, 4), "perks": {"rerun_slots": 3}},
	# Production: how every season starts.
	"budget1": {"name": "PETTY CASH", "text": "Every season starts with $20.", "cost": 25, "requires": ["pilot"], "at": Vector2i(1, 1), "perks": {"budget": 20}},
	"casting": {"name": "OPEN AUDITIONS", "text": "Every casting call shows 1 more candidate.", "cost": 40, "requires": ["budget1"], "at": Vector2i(1, 2), "perks": {"casting_extra": 1}},
	"budget2": {"name": "SLUSH FUND", "text": "Every season starts with $30 more.", "cost": 65, "requires": ["casting"], "at": Vector2i(1, 3), "perks": {"budget": 30}},
	"hand": {"name": "FASTER RUNNERS", "text": "Every episode opens with 1 more card in hand.", "cost": 100, "requires": ["budget2"], "at": Vector2i(1, 4), "perks": {"hand": 1}},
	# Craft: the people around the show, and new kinds of season.
	"heal": {"name": "CRAFT SERVICES", "text": "Survivors heal 10% more between episodes.", "cost": 35, "requires": ["pilot"], "at": Vector2i(2, 1), "perks": {"heal": 0.1}},
	"offers": {"name": "PREFERRED VENDOR", "text": "The shop offers 1 more card.", "cost": 50, "requires": ["heal"], "at": Vector2i(2, 2), "perks": {"shop_cards": 1}},
	"celebrity": {"name": "CELEBRITY SEASON", "text": "A new format.", "cost": 80, "requires": ["offers"], "at": Vector2i(2, 3), "format": "celebrity"},
	"shoestring": {"name": "SHOESTRING SEASON", "text": "A new format.", "cost": 80, "requires": ["celebrity"], "at": Vector2i(2, 4), "format": "shoestring"},
	# Cards.
	"precision": {"name": "PRECISION DEPARTMENT", "cost": 30, "requires": ["pilot"], "at": Vector2i(3, 1), "unlocks": ["tack", "half", "trustfall"]},
	"medical": {"name": "THE MEDICAL WING", "cost": 40, "requires": ["precision"], "at": Vector2i(3, 2), "unlocks": ["adrenaline", "wind"]},
	"sharp": {"name": "SHARP OBJECTS", "cost": 55, "requires": ["medical"], "at": Vector2i(3, 3), "unlocks": ["razor", "leeches"]},
	"chaos": {"name": "STANDARDS & MALPRACTICE", "cost": 30, "requires": ["pilot"], "at": Vector2i(4, 1), "unlocks": ["mystery", "dice"]},
	"chaos2": {"name": "LIVE WITHOUT A NET", "cost": 55, "requires": ["chaos"], "at": Vector2i(4, 2), "unlocks": ["dare", "sudden"]},
	"shock": {"name": "SHOCK VALUE", "cost": 80, "requires": ["chaos2"], "at": Vector2i(4, 3), "unlocks": ["guillotine", "montage"]},
	"bloodsport": {"name": "BLOOD SPORT", "text": "A new format.", "cost": 120, "requires": ["shock"], "at": Vector2i(4, 4), "format": "bloodsport"},
	"water": {"name": "WATERWORKS", "cost": 35, "requires": ["pilot"], "at": Vector2i(5, 1), "unlocks": ["bucket", "sprinklers", "buzzer"]},
	"electric": {"name": "THE ELECTRICIANS", "cost": 60, "requires": ["water"], "at": Vector2i(5, 2), "unlocks": ["toaster", "wirefloor"]},
	# Sponsors.
	"sales1": {"name": "REGIONAL SALES", "cost": 30, "requires": ["pilot"], "at": Vector2i(6, 1), "unlocks": ["ruler", "megaphone", "plasters"]},
	"sales2": {"name": "NATIONAL SALES", "cost": 55, "requires": ["sales1"], "at": Vector2i(6, 2), "unlocks": ["casino", "packed", "gym"]},
	"sales3": {"name": "GLOBAL SALES", "cost": 85, "requires": ["sales2"], "at": Vector2i(6, 3), "unlocks": ["cola", "batteries", "carpet", "obituary", "agent"]},
	"slot4": {"name": "A FOURTH AD SLOT", "text": "Every season can hold 1 more sponsor.", "cost": 150, "requires": ["sales3"], "at": Vector2i(6, 4), "perks": {"sponsor_slots": 1}},
	# Rooms and corridors.
	"rooms1": {"name": "THE EAST WING", "cost": 30, "requires": ["pilot"], "at": Vector2i(7, 1), "unlocks": ["boiler", "infirmary"]},
	"rooms2": {"name": "THE WEST WING", "cost": 50, "requires": ["rooms1"], "at": Vector2i(7, 2), "unlocks": ["lounge", "confessional"]},
	"rooms3": {"name": "THE BASEMENT", "cost": 70, "requires": ["rooms2"], "at": Vector2i(7, 3), "unlocks": ["dark", "locker"]},
	"corridors": {"name": "THE BACK CORRIDORS", "cost": 60, "requires": ["rooms3"], "at": Vector2i(7, 4), "unlocks": ["blindspot", "contraband", "door"]},
}

## Season formats. "fame" and "defiance" are what every contestant starts
## with; "airtime" changes airtime in every room; "target_scale" scales the
## viewer targets; "no_fatigue" stops deaths paying less each time;
## "royalties" scales what the season earns the Network.
const FORMATS := {
	"standard": {"name": "THE STANDARD SEASON", "text": "A hundred nobodies, five episodes."},
	"celebrity": {"name": "CELEBRITY SEASON", "text": "Everyone arrives famous: their hits count 40% more from the first episode, and they arrive with a grudge. Royalties +25%.", "fame": 2, "defiance": 1, "royalties": 1.25},
	"shoestring": {"name": "SHOESTRING SEASON", "text": "1 less airtime in every room, and targets 20% lower. Royalties +50%.", "airtime": -1, "target_scale": 0.8, "royalties": 1.5},
	"bloodsport": {"name": "BLOOD SPORT", "text": "The audience never tires of a death, and the contestants know it: everyone starts with 2 defiance. Royalties +25%.", "no_fatigue": true, "defiance": 2, "royalties": 1.25},
}


## What a node does, in a sentence: its own text, or the names of what it
## adds to the pool.
static func describe(node_id: String) -> String:
	var node: Dictionary = NODES[node_id]
	if node.has("format"):
		return "New format: %s" % FORMATS[node["format"]]["text"]
	if node.has("text"):
		return str(node["text"])
	var names := PackedStringArray()
	for id: String in node.get("unlocks", []):
		for pool: Dictionary in [Content.CARDS, Content.SPONSORS, Content.ROOMS, Content.ENCOUNTERS]:
			if pool.has(id):
				names.append(str(pool[id]["name"]).capitalize())
	return "Adds %s." % ", ".join(names)


## What kind of thing a node adds: "cards", "sponsors", "rooms",
## "encounters", "format" or "perk".
static func kind(node_id: String) -> String:
	var node: Dictionary = NODES[node_id]
	if node.has("format"):
		return "format"
	var unlocks: Array = node.get("unlocks", [])
	if unlocks.is_empty():
		return "perk"
	if Content.CARDS.has(unlocks[0]):
		return "cards"
	if Content.SPONSORS.has(unlocks[0]):
		return "sponsors"
	return "rooms" if Content.ROOMS.has(unlocks[0]) else "encounters"
