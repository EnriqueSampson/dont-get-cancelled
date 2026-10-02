extends RefCounted

## What a contestant looks like: skin, hair, and what they turned up in.
## This is the rules' half: the tables, the odds and the roll. It deals in
## names and numbers only; scripts/ui/wardrobe_art.gd turns a look into
## colours and shapes.
##
## A look is {type, egg, suit, skin, hair, cut, beard, hat, hat_c, glasses,
## top, top_c, bottom, bottom_c, jacket, jacket_c, extra, extra_c, shoes}:
## ids from the tables here, and indexes into the art's colour lists. It is
## rolled from the contestant's name and the season's seed, so it never
## draws from the season's own dice.
##
## Loaded with `const Wardrobe := preload(...)`: it has no class_name.

## How many colours the art has of each kind (WardrobeArt.SUITS and so on).
const SUITS := 8
const SKINS := 6
const HAIRS := 8
const FABRICS := 14
## Fabric indexes worth naming.
const DENIM := 0
const BLACK := 2
const WHITE := 3
const GREY := 11
## Hair indexes that are grey and white: the bingo hall's.
const GREY_HAIRS: Array[int] = [3, 7]

## Each table is {id: weight}. "" is going without.
const CUTS := {"flat": 4, "topknot": 2, "long": 4, "bald": 2, "afro": 2, "ponytail": 2, "mohawk": 1, "bob": 3, "pigtails": 1}
const BEARDS := {"": 12, "moustache": 2, "beard": 2, "goatee": 1}
const HATS := {"": 19, "cap": 3, "beanie": 2, "headband": 1, "beret": 1, "bowler": 1, "cowboy": 1, "hardhat": 1, "chef": 1, "party": 1, "fez": 1, "tophat": 1}
const GLASSES := {"": 20, "round": 3, "square": 3, "sunglasses": 2, "eyepatch": 1}
const TOPS := {"suit": 3, "tee": 5, "long": 4, "tank": 2, "stripes": 3, "polo": 2, "shirt": 3, "spots": 2}
const BOTTOMS := {"trousers": 6, "shorts": 3, "skirt": 3, "overalls": 1, "tracksuit": 2, "jeans": 4}
const JACKETS := {"": 12, "blazer": 2, "cardigan": 2, "hoodie": 2, "hivis": 1, "labcoat": 1, "apron": 1, "waistcoat": 1}
const EXTRAS := {"": 12, "tie": 2, "bowtie": 1, "lanyard": 2, "scarf": 2, "medal": 1, "backpack": 1, "sweatbands": 1}

## What each type of contestant (Content.TYPES) is more or less likely to
## turn up in: {table: {id: times as likely}}. "hair" is by colour index.
const LEANINGS := {
	"office": {
		"hats": {"": 3.0, "hardhat": 0.0, "chef": 0.0, "party": 0.2},
		"glasses": {"round": 3.0, "square": 4.0},
		"tops": {"shirt": 8.0, "polo": 3.0, "tank": 0.0, "suit": 0.3},
		"bottoms": {"trousers": 4.0, "skirt": 2.5, "shorts": 0.1, "tracksuit": 0.0, "overalls": 0.0},
		"jackets": {"blazer": 8.0, "waistcoat": 4.0, "cardigan": 2.0, "hivis": 0.0, "apron": 0.0},
		"extras": {"tie": 8.0, "lanyard": 8.0, "backpack": 0.3, "sweatbands": 0.0},
	},
	"gym": {
		"hats": {"headband": 14.0, "cap": 3.0, "tophat": 0.0, "bowler": 0.0, "fez": 0.0, "chef": 0.0},
		"glasses": {"": 3.0, "sunglasses": 2.0},
		"tops": {"tank": 8.0, "tee": 3.0, "shirt": 0.0, "stripes": 2.0},
		"bottoms": {"shorts": 7.0, "tracksuit": 8.0, "skirt": 0.3, "jeans": 0.2, "trousers": 0.3},
		"jackets": {"": 2.0, "hoodie": 4.0, "blazer": 0.0, "labcoat": 0.0, "cardigan": 0.0, "waistcoat": 0.0},
		"extras": {"sweatbands": 14.0, "medal": 8.0, "tie": 0.0, "bowtie": 0.0},
		"cuts": {"ponytail": 4.0, "flat": 2.0},
	},
	"bingo": {
		"hats": {"bowler": 6.0, "beret": 5.0, "cap": 2.0, "party": 0.3, "headband": 0.0},
		"glasses": {"round": 6.0, "square": 3.0, "": 0.4},
		"tops": {"shirt": 3.0, "long": 3.0, "polo": 3.0, "tank": 0.0, "spots": 2.0},
		"bottoms": {"trousers": 4.0, "skirt": 4.0, "shorts": 0.2, "tracksuit": 0.3},
		"jackets": {"cardigan": 12.0, "waistcoat": 4.0, "hoodie": 0.0, "hivis": 0.0},
		"extras": {"scarf": 5.0, "bowtie": 3.0, "backpack": 0.0, "sweatbands": 0.0},
		"cuts": {"bald": 4.0, "bob": 3.0, "topknot": 2.0, "mohawk": 0.0},
		"beards": {"moustache": 3.0, "beard": 2.0},
		"grey": 0.85,
	},
	"showbiz": {
		"hats": {"beret": 6.0, "tophat": 6.0, "fez": 3.0, "cowboy": 3.0, "hardhat": 0.0, "party": 3.0},
		"glasses": {"sunglasses": 9.0},
		"tops": {"spots": 8.0, "stripes": 3.0, "suit": 0.2},
		"bottoms": {"skirt": 2.0, "trousers": 2.0, "tracksuit": 0.2, "overalls": 0.0},
		"jackets": {"blazer": 4.0, "waistcoat": 4.0, "hivis": 0.0, "apron": 0.0, "labcoat": 0.0},
		"extras": {"scarf": 8.0, "bowtie": 6.0, "lanyard": 0.0},
		"cuts": {"mohawk": 4.0, "afro": 2.0, "long": 2.0},
	},
	"trades": {
		"hats": {"hardhat": 26.0, "beanie": 5.0, "cap": 4.0, "chef": 5.0, "tophat": 0.0, "beret": 0.0, "fez": 0.0},
		"glasses": {"": 2.0},
		"tops": {"tee": 3.0, "long": 3.0, "suit": 5.0, "spots": 0.0, "shirt": 0.3},
		"bottoms": {"overalls": 14.0, "jeans": 3.0, "skirt": 0.1, "tracksuit": 0.3},
		"jackets": {"hivis": 18.0, "apron": 7.0, "blazer": 0.0, "cardigan": 0.2, "waistcoat": 0.0},
		"extras": {"tie": 0.0, "bowtie": 0.0, "lanyard": 2.0},
		"beards": {"beard": 3.0, "moustache": 2.0},
	},
	"students": {
		"hats": {"beanie": 8.0, "cap": 6.0, "party": 3.0, "bowler": 0.0, "tophat": 0.0, "hardhat": 0.0},
		"glasses": {"round": 2.0, "square": 2.0},
		"tops": {"tee": 4.0, "stripes": 3.0, "shirt": 0.3},
		"bottoms": {"jeans": 4.0, "shorts": 3.0, "tracksuit": 2.0},
		"jackets": {"hoodie": 14.0, "labcoat": 5.0, "blazer": 0.2, "cardigan": 0.5},
		"extras": {"backpack": 16.0, "scarf": 2.0, "tie": 0.0},
		"cuts": {"mohawk": 2.0, "pigtails": 3.0, "bald": 0.2},
		"beards": {"": 2.0},
	},
}

## One contestant in this many turns up as one of the EGGS.
const EGG_ODDS := 45
## Rare arrivals. Each replaces parts of the look and brings its own quirk.
const EGGS := {
	"cone": {"look": {"hat": "cone"}, "quirk": "found the hat on the way in"},
	"crown": {"look": {"hat": "crown", "extra": "cape", "extra_c": 4}, "quirk": "prefers \"Your Majesty\""},
	"tinfoil": {"look": {"hat": "tinfoil", "glasses": ""}, "quirk": "knows what the cameras are really for"},
	"propeller": {"look": {"hat": "propeller", "top": "stripes", "bottom": "shorts"}, "quirk": "is here with a grown-up, somewhere"},
	"bag": {"look": {"hat": "bag", "glasses": "", "beard": ""}, "quirk": "would rather not be recognised"},
	"crew": {"look": {"hat": "headset", "top": "tee", "top_c": BLACK, "bottom": "trousers", "bottom_c": BLACK, "jacket": "", "extra": "lanyard"}, "quirk": "works here; took the wrong door"},
	"mascot": {"look": {"hat": "mascot", "glasses": "", "beard": ""}, "quirk": "is contractually the mascot until Friday"},
	"cinema": {"look": {"glasses": "3d", "hat": ""}, "quirk": "thought this was the queue for the audience"},
	"ghost": {"look": {"jacket": "sheet", "hat": "", "glasses": "", "extra": ""}, "quirk": "says they died on this show in season one"},
	"desk": {"look": {"hat": "headset", "top": "shirt", "top_c": WHITE, "bottom": "trousers", "bottom_c": GREY, "jacket": "blazer", "jacket_c": GREY, "extra": "tie", "extra_c": BLACK}, "quirk": "ran Desk 04 until last season"},
	"tux": {"look": {"hat": "tophat", "hat_c": BLACK, "glasses": "monocle", "top": "shirt", "top_c": WHITE, "bottom": "trousers", "bottom_c": BLACK, "jacket": "blazer", "jacket_c": BLACK, "extra": "bowtie", "extra_c": BLACK}, "quirk": "was told there would be a gala"},
	"pirate": {"look": {"hat": "bandana", "glasses": "eyepatch", "top": "stripes", "beard": "beard"}, "quirk": "is between ships"},
}


## Rolls a look for someone called `display_name`. `types` are the types
## of contestant the season can cast (ids in Content.TYPES); `salt` is the
## season's seed, so the same name looks different next season.
static func roll(display_name: String, types: Array[String], salt: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(("%s/%d" % [display_name, salt]).hash())
	var weights := {}
	for type_id: String in types:
		weights[type_id] = int(Content.TYPES[type_id]["weight"])
	var type := str(_pick(rng, weights, {})) if not weights.is_empty() else "anyone"
	var lean: Dictionary = LEANINGS.get(type, {})
	var look := {"type": type, "egg": ""}
	look["suit"] = rng.randi_range(0, SUITS - 1)
	look["skin"] = rng.randi_range(0, SKINS - 1)
	look["hair"] = GREY_HAIRS[rng.randi_range(0, GREY_HAIRS.size() - 1)] if rng.randf() < float(lean.get("grey", 0.08)) else rng.randi_range(0, HAIRS - 1)
	look["cut"] = _pick(rng, CUTS, lean.get("cuts", {}))
	look["beard"] = _pick(rng, BEARDS, lean.get("beards", {}))
	look["hat"] = _pick(rng, HATS, lean.get("hats", {}))
	look["hat_c"] = rng.randi_range(0, FABRICS - 1)
	look["glasses"] = _pick(rng, GLASSES, lean.get("glasses", {}))
	look["top"] = _pick(rng, TOPS, lean.get("tops", {}))
	look["top_c"] = rng.randi_range(0, FABRICS - 1)
	look["bottom"] = _pick(rng, BOTTOMS, lean.get("bottoms", {}))
	look["bottom_c"] = DENIM if look["bottom"] == "jeans" else rng.randi_range(0, FABRICS - 1)
	look["jacket"] = _pick(rng, JACKETS, lean.get("jackets", {}))
	look["jacket_c"] = rng.randi_range(0, FABRICS - 1)
	look["extra"] = _pick(rng, EXTRAS, lean.get("extras", {}))
	look["extra_c"] = rng.randi_range(0, FABRICS - 1)
	look["shoes"] = rng.randi_range(0, FABRICS - 1)
	if rng.randi_range(1, EGG_ODDS) == 1:
		var ids: Array = EGGS.keys()
		var egg := str(ids[rng.randi_range(0, ids.size() - 1)])
		look["egg"] = egg
		look.merge(EGGS[egg]["look"], true)
	return look


## Gives a contestant their look, and what comes with it: an egg's quirk,
## or their type's, and for someone with no perk a fair chance of one their
## type runs to (from `perk_ids`, the perks the season can cast).
static func dress(contestant: Contestant, types: Array[String], salt: int, perk_ids: Array[String]) -> void:
	contestant.look = roll(contestant.display_name, types, salt)
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(("%s/%d/type" % [contestant.display_name, salt]).hash())
	var type: Dictionary = Content.TYPES[contestant.look["type"]]
	var quirks: Array = type.get("quirks", [])
	if not quirks.is_empty() and rng.randf() < 0.6:
		contestant.quirk = str(quirks[rng.randi_range(0, quirks.size() - 1)])
	var egg := str(contestant.look["egg"])
	if not egg.is_empty():
		contestant.quirk = str(EGGS[egg]["quirk"])
	var leaning: Array = (type.get("perks", []) as Array).filter(func(perk_id: String) -> bool: return perk_ids.has(perk_id))
	if contestant.perk == "plain" and not leaning.is_empty() and rng.randf() < Content.TYPE_PERK_CHANCE:
		contestant.perk = str(leaning[rng.randi_range(0, leaning.size() - 1)])
		if contestant.perk == "veteran":
			contestant.fame = maxi(contestant.fame, 1)


## The look of a contestant from before looks were saved: the one their
## name alone gives.
static func of_name(display_name: String) -> Dictionary:
	var anyone: Array[String] = ["anyone"]
	return roll(display_name, anyone, 0)


## Picks an id from a {id: weight} table, with each weight multiplied by
## what `lean` says for that id.
static func _pick(rng: RandomNumberGenerator, table: Dictionary, lean: Dictionary) -> Variant:
	var total := 0.0
	for id: Variant in table:
		total += float(table[id]) * float(lean.get(id, 1.0))
	var roll_at := rng.randf() * total
	for id: Variant in table:
		roll_at -= float(table[id]) * float(lean.get(id, 1.0))
		if roll_at <= 0.0:
			return id
	return table.keys()[0]
