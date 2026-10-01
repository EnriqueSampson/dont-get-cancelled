class_name CastGenerator
extends RefCounted

## Rolls a season's cast of contestants: names, quirks, perks and health.

const FIRST_NAMES: Array[String] = [
	"Brenda", "Kevin", "Dolores", "Trent", "Marjorie", "Chad", "Agnes", "Darnell", "Pip", "Wendell",
	"Gloria", "Stavros", "Becky", "Ignatius", "Tammy", "Roland", "Edna", "Jasper", "Mabel", "Clive",
	"Priya", "Otto", "Fern", "Desmond", "Lorraine", "Hank", "Ophelia", "Barry", "Svetlana", "Duncan",
]
const LAST_NAMES: Array[String] = [
	"Pocket", "Brimley", "Featherstone", "McGuffin", "Dunwiddie", "Spratt", "Holloway", "Crumb", "Vance", "Oddsworth",
	"Pickering", "Mudd", "Thistlewood", "Kowalski", "Bramble", "Fitch", "Gallow", "Puddle", "Ravel", "Snodgrass",
]
const QUIRKS: Array[String] = [
	"former accountant", "gym enthusiast", "grandmother, owns a crossbow", "unemployed mime", "middle manager",
	"influencer (unverified)", "retired clown", "competitive eater", "substitute teacher", "believes in crypto",
	"lost a bet", "thought this was a cooking show", "professional apologizer", "certified life coach",
	"ex-mall Santa", "amateur taxidermist", "here for the free snacks", "allergic to fear", "trained in 'mostly karate'",
	"volunteered someone else, got picked",
]


static func roll_cast(count: int, rng: RandomNumberGenerator) -> Array[Contestant]:
	var cast: Array[Contestant] = []
	for index in range(count):
		cast.append(roll_contestant(rng))
	return cast


static func roll_contestant(rng: RandomNumberGenerator) -> Contestant:
	var contestant := Contestant.new()
	contestant.display_name = "%s %s" % [FIRST_NAMES[rng.randi_range(0, FIRST_NAMES.size() - 1)], LAST_NAMES[rng.randi_range(0, LAST_NAMES.size() - 1)]]
	contestant.quirk = QUIRKS[rng.randi_range(0, QUIRKS.size() - 1)]
	contestant.perk = _roll_perk(rng)
	contestant.max_hp = rng.randi_range(14, 24)
	contestant.hp = contestant.max_hp
	return contestant


static func _roll_perk(rng: RandomNumberGenerator) -> String:
	var total := 0
	for perk_id in Content.PERKS:
		total += int(Content.PERKS[perk_id]["weight"])
	var roll := rng.randi_range(1, total)
	for perk_id in Content.PERKS:
		roll -= int(Content.PERKS[perk_id]["weight"])
		if roll <= 0:
			return perk_id
	return "plain"
