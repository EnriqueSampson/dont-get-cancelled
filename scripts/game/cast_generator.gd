class_name CastGenerator
extends RefCounted

const Wardrobe := preload("res://scripts/game/wardrobe.gd")

## Rolls a season's cast of contestants: names, quirks, perks and health.

const FIRST_NAMES: Array[String] = [
	"Brenda", "Kevin", "Dolores", "Trent", "Marjorie", "Chad", "Agnes", "Darnell", "Pip", "Wendell",
	"Gloria", "Stavros", "Becky", "Ignatius", "Tammy", "Roland", "Edna", "Jasper", "Mabel", "Clive",
	"Priya", "Otto", "Fern", "Desmond", "Lorraine", "Hank", "Ophelia", "Barry", "Svetlana", "Duncan",
	"Maureen", "Gus", "Petunia", "Rashid", "Hester", "Lionel", "Yolanda", "Cedric", "Bernadette", "Tobias",
	"Ingrid", "Neville", "Consuela", "Rupert", "Doris", "Amir", "Winifred", "Gary", "Thandi", "Horace",
	"Babs", "Dmitri", "Phyllis", "Kenji", "Lavinia", "Norm", "Esperanza", "Fergus", "Mildred", "Tariq",
	"Beryl", "Sanjay", "Hortense", "Bruno", "Gwendolyn", "Walt", "Nkechi", "Percival", "Rhonda", "Lars",
	"Ethel", "Marcus", "Greta", "Abdul", "Clementine", "Derek", "Yuki", "Archibald", "Sheila", "Mateo",
	"Prudence", "Kofi", "Enid", "Vince", "Araminta", "Stu", "Fatima", "Mort", "Delphine", "Colm",
	"Tallulah", "Raj", "Verity", "Dwayne", "Octavia", "Nigel", "Soo-jin", "Bartholomew", "Trish", "Emeka",
]
const LAST_NAMES: Array[String] = [
	"Pocket", "Brimley", "Featherstone", "McGuffin", "Dunwiddie", "Spratt", "Holloway", "Crumb", "Vance", "Oddsworth",
	"Pickering", "Mudd", "Thistlewood", "Kowalski", "Bramble", "Fitch", "Gallow", "Puddle", "Ravel", "Snodgrass",
	"Wobbleton", "Grimsdale", "Butterworth", "Okonkwo-Platt", "Slocombe", "Tuttle", "Varga", "Pennywhistle", "Nakamura-Finch", "Gribble",
	"Hargreaves", "Bingley", "Quill", "Dankworth", "Mossop", "Lindqvist", "Trowbridge", "Petrakis", "Winterbottom", "Scuttle",
	"Abernathy", "Chowdhury-Pike", "Fenwick", "Drabble", "Ostrowski", "Plimsoll", "Gadsby", "Halloran", "Twigg", "Mbeki-Rowe",
	"Crabtree", "Lumley", "Sandoval", "Pratchford", "Nettle", "Bogdanov", "Shufflebottom", "Iqbal", "Tremayne", "Clutterbuck",
	"Fotheringay", "Marsh", "Delacroix-Bunn", "Ramsbottom", "Kettle", "Osei", "Wimpole", "Strudwick", "Yoon", "Garfunkel-Pym",
]
const QUIRKS: Array[String] = [
	"former accountant", "gym enthusiast", "grandmother, owns a crossbow", "unemployed mime", "middle manager",
	"influencer (unverified)", "retired clown", "competitive eater", "substitute teacher", "believes in crypto",
	"lost a bet", "thought this was a cooking show", "professional apologizer", "certified life coach",
	"ex-mall Santa", "amateur taxidermist", "here for the free snacks", "allergic to fear", "trained in 'mostly karate'",
	"volunteered someone else, got picked",
	"regional yo-yo champion", "writes strongly worded letters", "parking attendant, feared", "reads the terms and conditions",
	"owes the network money", "third-best magician in town", "thinks the cameras are off", "came with a coupon",
	"won a radio phone-in", "career bridesmaid", "sells extended warranties", "ghost tour guide", "has a podcast",
	"knows a guy", "dental hygienist with a grudge", "left the oven on", "undefeated at bingo", "birdwatcher, competitive",
	"waiting for a callback", "was told there'd be parking", "homeopath (lapsed)", "night-shift baker", "carries a clipboard",
	"doing it for the exposure", "reviews car parks online", "retired wrestling referee", "has a note from a doctor",
	"signed the wrong form", "self-published novelist", "town crier, part-time", "juggles, badly", "pub quiz captain",
	"emotional support human", "lost on the studio tour", "sure they've met you before", "here to prove a point to Gary",
	"former child extra", "collects novelty spoons", "one online course from qualified", "legally a small business",
]


## `perk_ids` are the perks the cast can have (all of them by default).
## Nobody in one cast shares a full name. `types` are the types of
## contestant who can turn up (ids in Content.TYPES; walk-ins only by
## default) and `salt` the season's seed: together they decide what each
## one looks like (Wardrobe), without drawing from `rng`.
static func roll_cast(count: int, rng: RandomNumberGenerator, perk_ids: Array[String] = [], types: Array[String] = [], salt := 0) -> Array[Contestant]:
	if types.is_empty():
		types = ["anyone"]
	var castable: Array[String] = perk_ids.duplicate()
	if castable.is_empty():
		castable.assign(Content.PERKS.keys())
	var cast: Array[Contestant] = []
	var taken := {}
	for index in range(count):
		var contestant := roll_contestant(rng, perk_ids)
		for attempt in range(8):
			if not taken.has(contestant.display_name):
				break
			contestant.display_name = _roll_name(rng)
		taken[contestant.display_name] = true
		Wardrobe.dress(contestant, types, salt, castable)
		cast.append(contestant)
	return cast


static func _roll_name(rng: RandomNumberGenerator) -> String:
	return "%s %s" % [FIRST_NAMES[rng.randi_range(0, FIRST_NAMES.size() - 1)], LAST_NAMES[rng.randi_range(0, LAST_NAMES.size() - 1)]]


static func roll_contestant(rng: RandomNumberGenerator, perk_ids: Array[String] = []) -> Contestant:
	var contestant := Contestant.new()
	contestant.display_name = _roll_name(rng)
	contestant.quirk = QUIRKS[rng.randi_range(0, QUIRKS.size() - 1)]
	contestant.perk = _roll_perk(rng, perk_ids)
	contestant.max_hp = rng.randi_range(14, 24)
	contestant.hp = contestant.max_hp
	# A Veteran has done a show before: the audience already knows them.
	if contestant.perk == "veteran":
		contestant.fame = 1
	return contestant


static func _roll_perk(rng: RandomNumberGenerator, perk_ids: Array[String]) -> String:
	var pool: Array = perk_ids if not perk_ids.is_empty() else Content.PERKS.keys()
	var total := 0
	for perk_id: String in pool:
		total += int(Content.PERKS[perk_id]["weight"])
	var roll := rng.randi_range(1, total)
	for perk_id: String in pool:
		roll -= int(Content.PERKS[perk_id]["weight"])
		if roll <= 0:
			return perk_id
	return "plain"
