class_name Season
extends RefCounted

## One run: a cast of 100, five episodes with rising viewer targets, a deck,
## sponsors and a budget, on one desk among several. Miss an episode's
## target, or finish an episode with the fewest viewers of any desk, and the
## show is cancelled.

enum State { PLAYING, CANCELLED, RENEWED }

## Your desk's number. The others are numbered around it.
const MY_DESK := 3

var state := State.PLAYING
var cast: Array[Contestant] = []
## The current group: last episode's survivors first, then the newcomers.
var group: Array[Contestant] = []
## The casting call for the next episode: who can be picked to fill the group.
var candidates: Array[Contestant] = []
var deck: Array[String] = Content.STARTING_DECK.duplicate()
## Which of Content.DECKS the season started with.
var deck_kit := "house"
var sponsors: Array = []
var budget := 0
var episode_index := 0
var total_viewers := 0
var deaths := 0
## The other desks: {desk, total, skill, alive}. `total` is their viewers
## this season; `skill` is how good their showrunner is.
var rivals: Array[Dictionary] = []
## What the Network has unlocked for this season, as content ids. With
## `everything` set (a season made without a profile: tests and the balance
## sim) the whole pool is in play instead.
var unlocks: Array[String] = []
var everything := true
## The season's format (Network.FORMATS) and what it and the Network's perks
## change about a season.
var format := "standard"
## The date ("2026-10-01") if this is that day's broadcast (daily_season()),
## else "".
var daily := ""
var sponsor_slots := Content.OPEN_SPONSOR_SLOTS
## Whether the shop cuts cards and stitches them: both are Network unlocks.
var can_cut := true
var can_stitch := true
var casting_extra := Content.CASTING_EXTRA
var opening_hand := Content.OPENING_HAND
var shop_cards := 3
var heal_bonus := 0.0
var target_scale := 1.0
## How many contestants the desk runs at once: Content.STARTING_GROUP for a
## new showrunner, more with the Talent Agency's chairs.
var group_size := Content.GROUP_SIZE
## A new showrunner's first day: three contestants are waiting, and the
## first episode is laid out for their producer to talk them through.
var first_day := false
## The One-Man Show's first day: his first episode, with the hand Dot names
## (Content.Solo.FIRST_DAY_HAND). Not saved: a first day left halfway
## starts again.
var solo_first_day := false
## The tier the last episode's ratings reached (an id in
## Content.RATINGS_TIERS, or ""): what the shop after it gives for free.
var tier := ""
## The season finale's rule (an id in Content.FINALES), rolled when the
## season starts and known from then on.
var finale := ""
## Which of routes() the next episode takes: 0 is the regular one.
var route := 0
## What the contestants make of you this season: mercy in the corridors, a
## runner let go, an episode nobody died in, someone sent home alive. It
## goes to Profile.trust when the season ends.
var trust := 0
## What the resistance has arranged (see Network's resistance nodes).
var friendly_acts := false
var bonus_cards: Array[String] = []
## Production tools held for the season (Content.KIT_SIZE at most): dealt
## into every episode's first hand, gone once used.
var kit: Array[String] = []
var calm := 0
var escape_pay := 1.0
var order_penalty := 1.0
var cut_in_mercy := false
## The kill switch: how many times an episode the plug can be pulled, and
## how many times it has been this season.
var plugs := 0
var plugs_pulled := 0
## The people this season sent home alive: written out, or let go when they
## ran. They go on Channel 13's ledger when the season is filed.
var spared: Array[String] = []
## What the Talent Agency has arranged: what writing someone out pays, what
## a bribe costs less, whether each casting call's first candidate arrives
## already known, and whether a casting call can be sent back once.
var write_out_pay := 0
var bribe_discount := 0.0
## How much defiance a bribe takes off, and how many bribes at each casting
## call are free.
var bribe_power := 1
var free_bribes := 0
var _bribes_this_call := 0
var headhunters := false
var can_recast := false
var _recast_used := false
## People who got out of earlier seasons alive and can turn up at this
## season's casting calls (Contestant.to_dict, from Profile.alumni), and
## how many have. With the Talent Agency's Where Are They Now.
var alumni_pool: Array[Dictionary] = []
var alumni_called := 0
## Who got out of this season alive (written out, escaped, or still
## standing when it was renewed), as Contestant.to_dict, and the returning
## contestants who died in it, by name: both go to the profile when the
## season is filed.
var got_out: Array[Dictionary] = []
var alumni_lost: Array[String] = []
## The share an executive order adds to this episode's target.
var order_target := 0.0
## What the Desk tree has arranged: airtime in the first and last rooms,
## cards drawn per room, what exactly 1 HP and a gasp pay on top, budget
## earned on top, what the shop takes off cards and sponsors and off its
## services, free rerolls per visit, the share taken off the first target
## and off the other desks' viewers, and the stays of execution left this
## season (a target missed by less than Content.STAY_MARGIN is forgiven).
var airtime_first := 0
var airtime_last := 0
var draw_bonus := 0
var brink_pay := 0.0
var gasp_pay := 0.0
var budget_rate := 0.0
var shop_discount := 0.0
var service_discount := 0.0
var free_rerolls := 0
## Cuts still free this season (The Blue Pencil), the share off the first
## card bought in each shop (A Bulk Order), and off sponsors (Loyalty Card).
var free_cuts := 0
## The Writers' Room: how much likelier the shop is to offer a rare card or
## a showstopper, the least rarity the shop's first card can be, and
## whether a smash's extra card is a showstopper when there is one.
var rarity_odds := 0.0
var shop_floor := 0
var smash_showstopper := false
var first_card_discount := 0.0
var sponsor_discount := 0.0
var _cards_bought := 0
## The writers' pitch (Content.PITCH_SIZE): how many cards it offers after
## each episode (0 without the Writers' Room's pitch meeting), how many of
## them are uncommon or better at least, and what is on the table now ([]
## once one was taken or the pitch was passed).
var pitch_size := Content.PITCH_SIZE
var pitch_floor := 0
## Whether one card in every pitch comes punched up (the Writers' Room).
var pitch_punched := false
var pitch: Array[String] = []
## Shop tools from Your Desk: cards spiked this season (never offered again),
## how many can be spiked in each visit to the shop, and how many used in
## this one; cards put on hold (offered again in every shop until bought),
## and how many can be.
var spiked: Array[String] = []
var spikes := 0
var _spikes_used := 0
var held: Array[String] = []
var hold_slots := 0
var soft_launch := 0.0
var rival_drag := 0.0
var stays_left := 0
## Missed targets the network will still let go this season (Content.WARNINGS).
var warnings := Content.WARNINGS
## The sweeps level the season is played at (Content.SWEEPS), and what its
## hardships add up to: prices on top, how much earlier the cut-ins start,
## how much more the other desks draw, and the finale's extra target.
var sweeps := 0
var price_markup := 0.0
var cut_in_shift := 0
var rival_boost := 0.0
var finale_bonus := 0.0
## What happened in the season, for its log (Profile.add_season): every
## pitch answered, card bought or cut, and every episode's result, as
## {"episode", "kind", ...}.
var log: Array[Dictionary] = []
## Contestants left at exactly 1 HP at the end of an episode, all season:
## the moments a rerun is remembered for.
var moments := 0
## What has come up backstage before the next casting call (an id in
## Content.BACKSTAGE), or "": see backstage_options(). The events this
## season has already had don't come up again.
var backstage_event := ""
var backstage_seen: Array[String] = []
## An episode has just ended and the player hasn't left its shop yet. Saved
## with the season, so a game closed in the shop comes back to the shop.
var shop_pending := false
## The studio shop is open between these two episodes: the one just played
## was a shop night (a route marked "shop" in routes()). Saved with the
## season. `shop_night` is whether tonight's episode is one.
var shop_open := false
var shop_night := false
## What a backstage choice arranged for the next episode: viewers already
## watching when it opens, and a share added to (or taken off) its target.
var head_start := 0
var target_bonus := 0.0
## Where the next episode's buzz starts: what the audience is still talking
## about from the last one (Content.BUZZ_CARRY).
var buzz := 1.0
## Contestants made legends this season, for the sponsors that count them.
var legends_made := 0
## The season's two departments (Content.DEPARTMENTS): the shop and the
## pitch lean toward their cards, and their banners fly all season. The
## first two on offer unless the showrunner picks (choose_departments).
var departments: Array[String] = []
## Cards the next episode's first hand must hold, if any (the orientation
## names them). Used once, by begin_episode().
var first_hand: Array[String] = []
## The One-Man Show (Content.Solo): his record, which outlasts seasons
## (Profile.solo): {clone, trust, memories, talks, deaths, panics, escapes}.
## Empty in any other format.
var solo_record := {}
## The quirks the last episode gave him, and those his death took.
var quirks_new: Array[String] = []
var quirks_lost: Array[String] = []
## Wardrobe pieces the Network gives him (Profile.wardrobe_unlocks).
var _wardrobe_given: Array[String] = []
var episode: Episode
var rng := RandomNumberGenerator.new()
var _rerolls := 0


## With a `profile`, the season uses only what its Network has unlocked and
## starts with its perks; without one, everything is in play. `deck_id` is
## the deck it starts with, from Content.DECKS.
func _init(seed_value := 0, profile: Profile = null, format_id := "standard", deck_id := "house") -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	format = format_id
	var rules: Dictionary = Network.FORMATS[format]
	target_scale = float(rules.get("target_scale", 1.0))
	var newcomer_hp := 0
	if profile != null:
		everything = false
		unlocks = profile.unlocks()
		group_size = clampi(Content.STARTING_GROUP + int(profile.perk("chairs")), 1, Content.GROUP_SIZE)
		budget = int(profile.perk("budget"))
		sponsor_slots = mini(Content.MAX_SPONSOR_SLOTS, Content.SPONSOR_SLOTS + int(profile.perk("sponsor_slots")))
		can_cut = profile.perk("shop_cut") > 0.0
		can_stitch = profile.perk("shop_stitch") > 0.0
		casting_extra += int(profile.perk("casting_extra"))
		opening_hand += int(profile.perk("hand"))
		shop_cards += int(profile.perk("shop_cards"))
		heal_bonus = profile.perk("heal")
		friendly_acts = profile.perk("friendly_acts") > 0.0
		calm = int(profile.perk("calm"))
		escape_pay += profile.perk("escape_pay")
		if profile.perk("bonus_bandage") > 0.0:
			bonus_cards.append("bandage")
		order_penalty = 1.0 - profile.perk("order_mercy")
		cut_in_mercy = profile.perk("cut_in_mercy") > 0.0
		plugs = int(profile.perk("plugs"))
		newcomer_hp = int(profile.perk("newcomer_hp"))
		write_out_pay = int(profile.perk("write_out_pay"))
		bribe_discount = minf(0.9, profile.perk("bribe_discount"))
		bribe_power = 1 + int(profile.perk("bribe_power"))
		free_bribes = int(profile.perk("free_bribes"))
		headhunters = profile.perk("headhunters") > 0.0
		can_recast = profile.perk("recast") > 0.0
		if profile.perk("alumni") > 0.0:
			alumni_pool = profile.alumni.duplicate(true)
		airtime_first = int(profile.perk("airtime_first"))
		airtime_last = int(profile.perk("airtime_last"))
		draw_bonus = int(profile.perk("draw"))
		brink_pay = profile.perk("brink_pay")
		gasp_pay = profile.perk("gasp_pay")
		budget_rate = profile.perk("budget_rate")
		shop_discount = profile.perk("shop_discount")
		service_discount = profile.perk("service_discount")
		free_rerolls = int(profile.perk("free_reroll"))
		free_cuts = int(profile.perk("free_cuts"))
		first_card_discount = profile.perk("first_card_discount")
		rarity_odds = profile.perk("rarity_odds")
		shop_floor = int(profile.perk("shop_floor"))
		smash_showstopper = profile.perk("smash_showstopper") > 0.0
		sponsor_discount = profile.perk("sponsor_discount")
		soft_launch = profile.perk("soft_launch")
		rival_drag = profile.perk("rival_drag")
		stays_left = int(profile.perk("stays"))
		pitch_size = Content.PITCH_SIZE + int(profile.perk("pitch_extra"))
		pitch_floor = int(profile.perk("pitch_floor"))
		pitch_punched = profile.perk("pitch_punched") > 0.0
		spikes = int(profile.perk("spikes"))
		hold_slots = int(profile.perk("hold"))
	deck_kit = deck_id if Content.DECKS.has(deck_id) else "house"
	if profile != null:
		deck = profile.starting_deck(deck_kit)
	else:
		deck.assign(Content.DECKS[deck_kit]["cards"])
	# The deck's own rule: a perk on top of the Network's, or a rule the
	# episode keeps (deck_rule()).
	var kit_rule := deck_rule()
	brink_pay += float(kit_rule.get("brink_pay", 0.0))
	gasp_pay += float(kit_rule.get("gasp_pay", 0.0))
	opening_hand += int(kit_rule.get("hand", 0))
	budget += int(rules.get("budget", 0))
	# The finale comes from dice of its own, so the season's are left alone.
	var finales: Array = Content.FINALES.keys().filter(func(finale_id: String) -> bool: return not Content.RETIRED.has(finale_id))
	finale = str(finales[_dice("finale").randi_range(0, finales.size() - 1)])
	# The cast is rolled once the season knows which perks it can have.
	cast = CastGenerator.roll_cast(Content.CAST_SIZE, rng, pool_ids(Content.PERKS), pool_ids(Content.TYPES), int(rng.seed))
	for contestant in cast:
		contestant.fame += int(rules.get("fame", 0))
		contestant.defiance = int(rules.get("defiance", 0))
		contestant.max_hp += newcomer_hp
		contestant.hp = contestant.max_hp
	# A standing deal: one sponsor signed before the first casting call.
	if profile != null and profile.perk("start_sponsor") > 0.0:
		var pool := pool_ids(Content.SPONSORS)
		sponsors.append(pool[rng.randi_range(0, pool.size() - 1)])
	for index in range(Content.RIVAL_DESKS):
		rivals.append({"desk": index + 1 if index + 1 < MY_DESK else index + 2, "total": 0, "skill": rng.randf_range(0.9, 1.5), "alive": true})
	departments.assign(department_offers().slice(0, Content.SEASON_DEPARTMENTS))
	if is_solo():
		_start_solo(profile)


## Whether this is the One-Man Show.
func is_solo() -> bool:
	return Network.FORMATS[format].has("solo")


## Sets up the One-Man Show: him, his deck, and what he remembers from the
## seasons before (the profile's record of him, or a fresh one).
func _start_solo(profile: Profile) -> void:
	solo_record = Profile.fresh_solo_record() if profile == null else profile.solo.duplicate(true)
	if profile != null:
		_wardrobe_given = profile.wardrobe_unlocks()
	# The vat takes the edge off a grudge: he remembers you, not quite all
	# of what you did.
	solo_record["trust"] = ceili(int(solo_record.get("trust", 0)) / 2.0) if int(solo_record.get("trust", 0)) < 0 else int(solo_record.get("trust", 0))
	# What quirks count over a season starts again.
	solo_record["season_counts"] = {}
	group_size = 1
	departments.clear()
	deck.assign(Content.Solo.STARTING_DECK)
	can_stitch = remembers("back_office")
	var first: Array[Contestant] = [_make_him()]
	group = first


## A fresh clone of him: full health and nerve, his face, his number.
func _make_him() -> Contestant:
	var man := Contestant.new()
	var who := Content.Solo.who(solo_record)
	man.display_name = str(who["name"])
	man.quirk = str(who["quirk"])
	man.look = his_look()
	man.max_hp = Content.Solo.MAX_HP
	man.hp = man.max_hp
	man.max_nerve = Content.Solo.MAX_NERVE + (2 if remembers("the_number") else 0) + (2 if has_quirk("old_hand") else 0)
	man.nerve = man.max_nerve
	return man


## What he looks like: the default, with what he's wearing laid over it.
func his_look() -> Dictionary:
	var look: Dictionary = Content.Solo.LOOK.duplicate()
	look.merge(solo_record.get("look", {}), true)
	for piece_id: String in solo_record.get("worn", []):
		if Content.Solo.WARDROBE.has(piece_id):
			look.merge(Content.Solo.WARDROBE[piece_id]["look"], true)
	return look


## The pieces he has to wear: what the story and the shop gave him, and
## what the Network's nodes give.
func wardrobe() -> Array[String]:
	var owned: Array[String] = []
	owned.assign(solo_record.get("wardrobe", []))
	for piece_id in _wardrobe_given:
		if not owned.has(piece_id):
			owned.append(piece_id)
	return owned


## Whether he'll change clothes for you: not at Solo.REFUSE_TRUST or lower.
func will_dress() -> bool:
	var trust := episode.his_trust if episode != null and state == State.PLAYING else int(solo_record.get("trust", 0))
	return trust > Content.Solo.REFUSE_TRUST


## Puts a piece on him (taking off whatever was where it goes) or takes it
## off. Returns whether he did.
func dress(piece_id: String) -> bool:
	if not wardrobe().has(piece_id) or not will_dress():
		return false
	var worn: Array = solo_record.get("worn", [])
	if worn.has(piece_id):
		worn.erase(piece_id)
	else:
		var parts := Content.Solo.parts_of(piece_id)
		worn = worn.filter(func(other: String) -> bool: return not Content.Solo.parts_of(other).any(func(part: String) -> bool: return parts.has(part)))
		worn.append(piece_id)
	solo_record["worn"] = worn
	if not group.is_empty():
		group[0].look = his_look()
	return true


## A piece the shop has for him this visit (one he hasn't got), or "".
func wardrobe_offer() -> String:
	var open: Array[String] = []
	for piece_id: String in Content.Solo.WARDROBE:
		if Content.Solo.WARDROBE[piece_id].has("price") and not wardrobe().has(piece_id):
			open.append(piece_id)
	if open.is_empty():
		return ""
	return open[_dice("wardrobe %d/%d" % [episode_index, _rerolls]).randi_range(0, open.size() - 1)]


func wardrobe_price(piece_id: String) -> int:
	return roundi(int(Content.Solo.WARDROBE[piece_id].get("price", 0)) * (1.0 + price_markup))


## Buys a piece of the shop's for him. Returns whether it was bought.
func buy_wardrobe(piece_id: String) -> bool:
	if wardrobe().has(piece_id) or budget < wardrobe_price(piece_id):
		return false
	budget -= wardrobe_price(piece_id)
	(solo_record["wardrobe"] as Array).append(piece_id)
	_note("dressed", {"piece": piece_id})
	return true


## Gives him what comes with remembering `memory`, if anything.
func _wardrobe_from(memory: String) -> void:
	for piece_id: String in Content.Solo.WARDROBE:
		if str(Content.Solo.WARDROBE[piece_id].get("memory", "")) == memory and not (solo_record["wardrobe"] as Array).has(piece_id):
			(solo_record["wardrobe"] as Array).append(piece_id)


## His quirks' ids, oldest first.
func quirk_ids() -> Array[String]:
	var ids: Array[String] = []
	for entry: Dictionary in solo_record.get("quirks", []):
		ids.append(str(entry["id"]))
	return ids


## Whether he has `quirk_id` (an id in Solo.QUIRKS).
func has_quirk(quirk_id: String) -> bool:
	return quirk_ids().has(quirk_id)


## Gives him a quirk for good, with where he got it, keeping to the limit
## of each kind (Solo.QUIRK_LIMIT: the oldest goes) and ending the bad one a
## good one cancels. Returns whether it was new.
func _keep_quirk(quirk_id: String) -> bool:
	if has_quirk(quirk_id):
		return false
	var data: Dictionary = Content.Solo.QUIRKS[quirk_id]
	var quirks: Array = solo_record.get("quirks", [])
	if data.has("cancels"):
		quirks = quirks.filter(func(entry: Dictionary) -> bool: return str(entry["id"]) != str(data["cancels"]))
	var same := quirks.filter(func(entry: Dictionary) -> bool: return Content.Solo.is_good(str(entry["id"])) == bool(data["good"]))
	if same.size() >= Content.Solo.QUIRK_LIMIT:
		quirks.erase(same[0])
	quirks.append({"id": quirk_id, "how": "%s (season %d, episode %d)." % [data["how"], int(solo_record.get("seasons", 0)) + 1, episode_index + 1]})
	solo_record["quirks"] = quirks
	return true


## When he dies, the quirks that go with the old body: each good one with
## Solo.QUIRK_LOSS["good"], each bad one with ["bad"], and at least one
## (twice as likely a good one). Returns the ids lost.
func _lose_quirks_at_death() -> Array[String]:
	var quirks: Array = solo_record.get("quirks", [])
	var lost: Array[String] = []
	if quirks.is_empty():
		return lost
	for entry: Dictionary in quirks:
		var id := str(entry["id"])
		if rng.randf() < float(Content.Solo.QUIRK_LOSS["good" if Content.Solo.is_good(id) else "bad"]):
			lost.append(id)
	if lost.is_empty():
		var weights: Array[float] = []
		var total := 0.0
		for entry: Dictionary in quirks:
			var weight := 2.0 if Content.Solo.is_good(str(entry["id"])) else 1.0
			weights.append(weight)
			total += weight
		var roll := rng.randf() * total
		for index in range(quirks.size()):
			roll -= weights[index]
			if roll <= 0.0 or index == quirks.size() - 1:
				lost.append(str(quirks[index]["id"]))
				break
	solo_record["quirks"] = quirks.filter(func(entry: Dictionary) -> bool: return not lost.has(str(entry["id"])))
	return lost


## Whether he remembers `memory` (an id in Solo.MEMORIES).
func remembers(memory: String) -> bool:
	return (solo_record.get("memories", []) as Array).has(memory)


## Keeps what the episode did to him in his record: trust, deaths (and the
## vat, the first time), panics, escapes, talks and memories.
func _solo_after() -> void:
	var man := episode.him()
	solo_record["trust"] = episode.his_trust
	solo_record["panics"] = int(solo_record.get("panics", 0)) + episode.panics
	var memories: Array = solo_record.get("memories", [])
	for memory: String in episode.memories_gained:
		if not memories.has(memory):
			memories.append(memory)
	if not episode.talked.is_empty() and not (solo_record["talks"] as Array).has(episode.talked):
		(solo_record["talks"] as Array).append(episode.talked)
	# What happened tonight that quirks count, and the quirks it earned.
	var counts: Dictionary = solo_record.get("counts", {})
	var season_counts: Dictionary = solo_record.get("season_counts", {})
	for what: String in episode.tally:
		if what == "killing_hit" or what == "freed":
			continue
		counts[what] = int(counts.get(what, 0)) + int(episode.tally[what])
		season_counts[what] = int(season_counts.get(what, 0)) + int(episode.tally[what])
	if man != null and man.is_alive() and is_finale():
		counts["finales_alive"] = int(counts.get("finales_alive", 0)) + 1
	solo_record["counts"] = counts
	solo_record["season_counts"] = season_counts
	quirks_new.clear()
	quirks_lost.clear()
	for quirk_id in episode.quirks_gained:
		if _keep_quirk(quirk_id):
			quirks_new.append(quirk_id)
	for quirk_id: String in Content.Solo.QUIRK_COUNTS:
		var rule: Dictionary = Content.Solo.QUIRK_COUNTS[quirk_id]
		var tallies: Dictionary = season_counts if str(rule["over"]) == "season" else counts
		if int(tallies.get(str(rule["count"]), 0)) >= int(rule["at"]) and _keep_quirk(quirk_id):
			quirks_new.append(quirk_id)
	if man != null and man.hp <= 0 and not man.escaped:
		solo_record["deaths"] = int(solo_record.get("deaths", 0)) + 1
		solo_record["clone"] = int(solo_record.get("clone", 1)) + 1
		if not memories.has("vat"):
			memories.append("vat")
		# The old body takes some of him with it; one big hit leaves a glass jaw.
		quirks_lost.assign(_lose_quirks_at_death())
		if int(episode.tally.get("killing_hit", 0)) >= Content.Solo.GLASS_JAW_HIT and _keep_quirk("glass_jaw"):
			quirks_new.append("glass_jaw")
	if man != null and man.escaped:
		solo_record["escapes"] = int(solo_record.get("escapes", 0)) + 1
		if memories.has("loading_bay") and is_finale() and not memories.has("outside"):
			memories.append("outside")
	# The end of his story: he got out for good, or you sold him out once too
	# often. The season is filed with it (Profile.add_season).
	if not solo_record.has("ending"):
		if episode.tally.has("freed"):
			solo_record["ending"] = "free"
		elif int(counts.get("betrayals", 0)) >= Content.Solo.BETRAYALS:
			solo_record["ending"] = "discontinued"
	if episode.his_trust >= Content.Solo.VOICE_TRUST and not memories.has("your_voice"):
		memories.append("your_voice")
	solo_record["memories"] = memories
	if not solo_record.has("wardrobe"):
		solo_record["wardrobe"] = []
	for memory: String in memories:
		_wardrobe_from(memory)
	can_stitch = remembers("back_office")
	if man != null:
		# He's nobody's star and holds no grudge the way the others do: his
		# trust does that. A night's sleep gives back some nerve.
		man.defiance = 0
		man.nerve = mini(man.max_nerve, man.nerve + ceili((man.max_nerve - man.nerve) * Content.Solo.NERVE_BETWEEN))


## The departments on offer at the start of the season: the starting deck's
## own first, if it has one, and the rest from dice of their own.
func department_offers() -> Array[String]:
	var out: Array[String] = []
	var own := str(Content.DECKS[deck_kit].get("department", ""))
	if not own.is_empty():
		out.append(own)
	var rest: Array = Content.DEPARTMENTS.keys().filter(func(department_id: String) -> bool: return department_id != own)
	var dice := _dice("departments")
	while out.size() < Content.DEPARTMENT_OFFERS and not rest.is_empty():
		out.append(str(rest.pop_at(dice.randi_range(0, rest.size() - 1))))
	return out


## Runs the season with `picks` (two different departments on offer).
## Only before the first episode starts.
func choose_departments(picks: Array) -> bool:
	var offers := department_offers()
	if episode != null or picks.size() != Content.SEASON_DEPARTMENTS or picks[0] == picks[1]:
		return false
	for pick: Variant in picks:
		if not offers.has(str(pick)):
			return false
	departments.assign(picks)
	return true


## The rule of the deck the season started with: Content.DECKS' "rule", or {}.
func deck_rule() -> Dictionary:
	return Content.DECKS[deck_kit].get("rule", {})


## Puts the season on sweeps level `level` (Content.SWEEPS): every hardship
## up to it. Call it once, before the first casting call.
func apply_sweeps(level: int) -> void:
	sweeps = clampi(level, 0, Content.SWEEPS.size())
	for index in range(sweeps):
		var hardship: Dictionary = Content.SWEEPS[index]
		target_scale *= 1.0 + float(hardship.get("target", 0.0))
		if hardship.has("no_warning"):
			warnings = 0
		price_markup += float(hardship.get("prices", 0.0))
		cut_in_shift += int(hardship.get("early_cut_in", 0))
		opening_hand += int(hardship.get("hand", 0))
		rival_boost += float(hardship.get("rivals", 0.0))
		heal_bonus += float(hardship.get("heal", 0.0))
		finale_bonus += float(hardship.get("finale_target", 0.0))
		for contestant in cast:
			contestant.max_hp = maxi(Content.SWEEPS_MIN_HP, contestant.max_hp + int(hardship.get("newcomer_hp", 0)))
			contestant.hp = contestant.max_hp
			contestant.defiance += int(hardship.get("defiance", 0))


## Puts how long something took to play (`key`: "seconds" for the episode,
## "page_seconds" for the page after it) on the log's last episode.
func clock(key: String, seconds: float) -> void:
	for index in range(log.size() - 1, -1, -1):
		if str(log[index]["kind"]) == "episode":
			log[index][key] = roundi(seconds)
			return


## Writes one thing that happened into the season's log.
func _note(kind: String, details: Dictionary = {}) -> void:
	var entry := {"episode": episode_index + 1, "kind": kind}
	entry.merge(details)
	log.append(entry)


## The broadcast for `date` ("2026-10-01"): a standard season that is the
## same for everyone that day. The whole pool is in play and nobody's
## Network perks are, and the cast, rooms and shop come from the date.
static func daily_season(date: String) -> Season:
	var season := Season.new(maxi(1, absi(("dont get cancelled %s" % date).hash())))
	season.daily = date
	return season


## A new showrunner's first season: Content.FIRST_DAY_CAST is waiting at the
## casting call, and the first episode is the one their producer walks them
## through (see begin_episode). It is the same every time.
static func first_day_season(profile: Profile) -> Season:
	var season := Season.new(Content.FIRST_DAY_SEED, profile)
	season.first_day = true
	# Dot has enough to explain: the first season has no departments.
	season.departments.clear()
	var anyone: Array[String] = ["anyone"]
	for data in Content.FIRST_DAY_CAST:
		var contestant := Contestant.new()
		contestant.display_name = str(data["name"])
		contestant.quirk = str(data["quirk"])
		contestant.perk = str(data["perk"])
		contestant.max_hp = int(data["hp"])
		contestant.hp = contestant.max_hp
		contestant.defiance = int(data.get("defiance", 0))
		contestant.look = CastGenerator.Wardrobe.roll(contestant.display_name, anyone, Content.FIRST_DAY_SEED)
		season.candidates.append(contestant)
		# They are three of the hundred, not three more.
		season.cast.pop_front()
	return season


## The season between episodes, for the save file: everything that isn't
## worked out again from the profile. Take it between end_episode() and
## begin_episode(): in the shop, backstage or at the casting call.
func to_dict() -> Dictionary:
	var people := func(list: Array[Contestant]) -> Array:
		return list.map(func(contestant: Contestant) -> Dictionary: return contestant.to_dict())
	return {
		"format": format, "daily": daily, "episode_index": episode_index, "budget": budget, "total_viewers": total_viewers,
		"deaths": deaths, "trust": trust, "plugs_pulled": plugs_pulled, "spared": spared, "moments": moments, "deck": deck, "sponsors": sponsors, "alumni_pool": alumni_pool, "alumni_called": alumni_called, "got_out": got_out, "alumni_lost": alumni_lost,
		"stays_left": stays_left, "warnings": warnings, "sweeps": sweeps, "log": log, "backstage_seen": backstage_seen, "backstage_event": backstage_event, "shop_pending": shop_pending, "shop_open": shop_open, "shop_night": shop_night, "head_start": head_start, "target_bonus": target_bonus, "buzz": buzz, "legends_made": legends_made, "departments": departments, "tier": tier, "finale": finale, "free_cuts": free_cuts,
		"deck_kit": deck_kit, "kit": kit, "pitch": pitch, "spiked": spiked, "held": held, "solo_record": solo_record,
		"stitched": _stitched_in_deck(),
		"rivals": rivals, "cast": people.call(cast), "group": people.call(group), "candidates": people.call(candidates),
		# As text: a save file's numbers can't hold all of a 64-bit state.
		"rng_seed": str(rng.seed), "rng_state": str(rng.state),
	}


## The stitched and punched-up cards this season's deck, pitch and holds
## have, by id, for the save file.
func _stitched_in_deck() -> Dictionary:
	var kept := {}
	for list: Array[String] in [deck, pitch, held]:
		for card_id in list:
			if Content.stitched.has(card_id):
				kept[card_id] = Content.stitched[card_id]
	return kept


## A season picked up from to_dict(), on `profile`'s Network.
static func from_dict(data: Dictionary, profile: Profile) -> Season:
	var date := str(data.get("daily", ""))
	var season := Season.new(1, profile if date.is_empty() else null, str(data["format"]), str(data.get("deck_kit", "house")))
	season.daily = date
	season.episode_index = int(data["episode_index"])
	season.budget = int(data["budget"])
	season.total_viewers = int(data["total_viewers"])
	season.deaths = int(data["deaths"])
	season.trust = int(data["trust"])
	season.plugs_pulled = int(data.get("plugs_pulled", 0))
	season.spared.assign(data.get("spared", []))
	season.moments = int(data["moments"])
	season.alumni_pool.assign(data.get("alumni_pool", []))
	season.alumni_called = int(data.get("alumni_called", 0))
	season.got_out.assign(data.get("got_out", []))
	season.alumni_lost.assign(data.get("alumni_lost", []))
	season.backstage_seen.assign(data.get("backstage_seen", []))
	season.backstage_event = str(data.get("backstage_event", ""))
	if not Content.BACKSTAGE.has(season.backstage_event):
		season.backstage_event = ""
	season.shop_pending = bool(data.get("shop_pending", false))
	# A season saved before shop nights had a shop after every episode.
	season.shop_open = bool(data.get("shop_open", season.shop_pending))
	season.shop_night = bool(data.get("shop_night", false))
	season.stays_left = int(data.get("stays_left", season.stays_left))
	# The hardships are worked out again; the cast was saved with theirs.
	season.apply_sweeps(int(data.get("sweeps", 0)))
	season.warnings = int(data.get("warnings", season.warnings))
	season.log.assign(data.get("log", []))
	season.kit.assign((data.get("kit", []) as Array).filter(func(card_id: Variant) -> bool: return Content.CARDS.has(str(card_id))))
	if season.is_solo() and data.has("solo_record"):
		season.solo_record = (data["solo_record"] as Dictionary).duplicate(true)
		season.can_stitch = season.remembers("back_office")
	season.head_start = int(data.get("head_start", 0))
	season.target_bonus = float(data.get("target_bonus", 0.0))
	season.buzz = float(data.get("buzz", 1.0))
	season.legends_made = int(data.get("legends_made", 0))
	season.departments.assign((data.get("departments", season.departments) as Array).filter(func(department_id: Variant) -> bool: return Content.DEPARTMENTS.has(str(department_id))))
	season.tier = str(data.get("tier", ""))
	season.free_cuts = int(data.get("free_cuts", season.free_cuts))
	Content.restore_stitched(data.get("stitched", {}))
	season.pitch.assign((data.get("pitch", []) as Array).filter(func(card_id: Variant) -> bool: return not Content.card(str(card_id)).is_empty()))
	season.spiked.assign(data.get("spiked", []))
	season.held.assign((data.get("held", []) as Array).filter(func(card_id: Variant) -> bool: return Content.CARDS.has(str(card_id))))
	season.finale = str(data.get("finale", season.finale))
	if not Content.FINALES.has(season.finale):
		season.finale = str(Content.FINALES.keys()[0])
	season.deck.assign(data["deck"])
	season.sponsors = data["sponsors"]
	season.rivals.assign(data["rivals"])
	for pair: Array in [[season.cast, "cast"], [season.group, "group"], [season.candidates, "candidates"]]:
		var list: Array[Contestant] = pair[0]
		list.clear()
		for saved: Dictionary in data[pair[1]]:
			list.append(Contestant.from_dict(saved))
	season.rng.seed = int(str(data["rng_seed"]))
	season.rng.state = int(str(data["rng_state"]))
	return season


func episode_count() -> int:
	return Content.EPISODE_TARGETS.size()


## Dice of their own for something the season decides apart from its main
## run of luck: the same for the same season and `what`, whenever asked.
func _dice(what: String) -> RandomNumberGenerator:
	var dice := RandomNumberGenerator.new()
	dice.seed = absi(("%s/%d" % [what, rng.seed]).hash())
	return dice


## The finale's rule, from Content.FINALES.
func finale_data() -> Dictionary:
	return Content.FINALES[finale]


## The episodes on offer for tonight, as [{name, rooms, themes, danger,
## head_start}]: a regular one, then (except on the finale, and on a first
## day) a risky one with a theme from Content.THEMES and a dangerous one
## with two, each with viewers already watching when it opens. They are the
## same however often it is asked, for the same season and episode.
func routes() -> Array[Dictionary]:
	var dice := _dice("route/%d" % episode_index)
	var out: Array[Dictionary] = []
	var dangers := 1 if is_finale() or (first_day and episode_index == 0) else Content.ROUTE_NAMES.size()
	for danger in range(dangers):
		var rooms := Content.draw_rooms(dice, pool_ids(Content.ROOMS))
		# One theme for each step of danger: a milder one, then a nasty one too.
		var themes: Array[String] = []
		for step in range(1, danger + 1):
			var pool := Content.themes_of(step)
			# One man can't be overexposed, so a theme about it would do nothing.
			if is_solo():
				pool = pool.filter(func(theme_id: String) -> bool: return not Content.THEMES[theme_id].has("exposure"))
			themes.append(pool[dice.randi_range(0, pool.size() - 1)])
		# To the nearest thousand: it is read off a tile.
		var early := roundi(target() * Content.ROUTE_HEAD_START[danger] / 1000.0) * 1000
		out.append({"name": Content.ROUTE_NAMES[danger], "rooms": rooms, "themes": themes, "danger": danger, "head_start": early})
	if first_day and episode_index == 0:
		out[0]["rooms"] = Content.FIRST_DAY_ROOMS.duplicate()
	# One idea a night is a shop night: the studio shop opens after it. There
	# is nothing to shop for after the finale. The first day's one idea is a
	# shop night, so a new showrunner sees the shop once early.
	if not is_finale():
		out[0 if out.size() == 1 else dice.randi_range(0, out.size() - 1)]["shop"] = true
	return out


## Picks tonight's episode from routes(). Returns whether there is such a one.
func choose_route(index: int) -> bool:
	if index < 0 or index >= routes().size():
		return false
	route = index
	return true


func target() -> int:
	if first_day and episode_index == 0:
		return roundi(Content.FIRST_DAY_TARGET * float(Content.GROUP_TARGET_SCALE.get(group_size, 1.0)))
	var relief := soft_launch if episode_index == 0 else 0.0
	var finale_extra := finale_bonus if is_finale() else 0.0
	return roundi(Content.EPISODE_TARGETS[mini(episode_index, episode_count() - 1)] * target_scale * float(Content.GROUP_TARGET_SCALE.get(group_size, 1.0)) * (1.0 + target_bonus + order_target + finale_extra - relief))


## The ids in `pool` (Content.CARDS and the like) this season can use.
func pool_ids(pool: Dictionary) -> Array[String]:
	if is_solo():
		return _solo_pool(pool)
	return Content.available(pool, unlocks, everything)


## What the One-Man Show draws on: his cards and the standard ones that suit
## one man (each of his kept back until he remembers what it needs), and no
## encounters or backstage events, which are about groups.
func _solo_pool(pool: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	if is_same(pool, Content.CARDS):
		for card_id: String in Content.CARDS:
			var data: Dictionary = Content.CARDS[card_id]
			if Content.Solo.SHARED_CARDS.has(card_id) or (data.has("solo") and not data.has("token") and not data.has("tool") and (not data.has("memory") or remembers(str(data["memory"])))):
				ids.append(card_id)
		return ids
	if is_same(pool, Content.ENCOUNTERS) or is_same(pool, Content.BACKSTAGE):
		return ids
	if is_same(pool, Content.SPONSORS):
		ids.assign(Content.available(pool, unlocks, everything).filter(func(sponsor_id: String) -> bool: return not Content.Solo.GROUP_ONLY_SPONSORS.has(sponsor_id)))
		return ids
	return Content.available(pool, unlocks, everything)


func is_finale() -> bool:
	return episode_index == episode_count() - 1


## Contestants still in the running: the cast, anyone waiting on a casting
## call or in the wings, and the current group's living.
func remaining() -> int:
	var count := cast.size() + candidates.size() + (episode.spares.size() if episode != null and state == State.PLAYING else 0)
	for contestant in group:
		if contestant.is_alive():
			count += 1
	return count


## The share of their health survivors get back between episodes.
func heal_between_episodes() -> float:
	return (0.6 if sponsors.has("gym") else Content.HEAL_BETWEEN_EPISODES) + heal_bonus


# --- Casting ----------------------------------------------------------------------

## Places in the next episode's group that survivors don't fill.
func open_slots() -> int:
	var open := group_size
	for contestant in group:
		if contestant.is_alive():
			open -= 1
	return open


## The candidates for the next episode: a few more than there are places.
## Safe to call again; it only ever adds people (after a write-out, say).
func casting_call() -> Array[Contestant]:
	var wanted := open_slots() + casting_extra
	var fresh := candidates.is_empty()
	# One face from an earlier season answers each new call, while any are left.
	if fresh and wanted > 0 and not alumni_pool.is_empty() and alumni_called < Content.ALUMNI_PER_SEASON:
		alumni_called += 1
		candidates.append(_back_again(alumni_pool.pop_front()))
	while candidates.size() < wanted and not cast.is_empty():
		candidates.append(cast.pop_back())
	# Headhunters: the first face in a new call is one the audience knows.
	if headhunters and fresh and not candidates.is_empty():
		candidates[0].fame = maxi(candidates[0].fame, 1)
	return candidates


## Someone who got out of an earlier season, as they come back: rested,
## already known, and without whatever prop they carried.
func _back_again(saved: Dictionary) -> Contestant:
	var contestant := Contestant.from_dict(saved)
	contestant.hp = contestant.max_hp
	contestant.fame = mini(Content.ALUMNI_FAME, contestant.seasons)
	contestant.defiance = 0
	contestant.bribes = 0
	return contestant


## Notes that a contestant has got out of the season alive. What is kept
## is who they are, not the state they left in: no prop, and none of the
## health it gave them.
func _gets_out(contestant: Contestant) -> void:
	var saved := contestant.to_dict()
	if not contestant.gear.is_empty():
		saved["max_hp"] = contestant.max_hp - int(Content.GEAR[contestant.gear].get("max_hp", 0))
	saved["gear"] = ""
	saved["seasons"] = contestant.seasons + 1
	got_out.append(saved)


## Whether the casting call can be sent back for a fresh set: once per
## call, with Second Auditions.
func recast_available() -> bool:
	return can_recast and not _recast_used and state == State.PLAYING and cast.size() >= candidates.size() and not candidates.is_empty()


## Sends the candidates back to the cast and calls the same number of new
## ones. Returns whether it happened.
func recast() -> bool:
	if not recast_available():
		return false
	_recast_used = true
	for candidate in candidates:
		cast.push_front(candidate)
	candidates.clear()
	casting_call()
	return true


## Sends a surviving contestant home between episodes, alive, to make room
## for someone fresh.
func write_out(contestant: Contestant) -> bool:
	if state != State.PLAYING or not group.has(contestant) or not contestant.is_alive():
		return false
	group.erase(contestant)
	spared.append(contestant.display_name)
	_gets_out(contestant)
	trust += 2 if contestant.is_star() else 1
	budget += write_out_pay
	return true


## What the next bribe costs `contestant`: more for each one they have had
## this season. The first at each casting call may be free.
func bribe_price(contestant: Contestant) -> int:
	if _bribes_this_call < free_bribes:
		return 0
	return roundi((Content.BRIBE_PRICE + Content.BRIBE_STEP * contestant.bribes) * (1.0 - bribe_discount))


## Pays a contestant to let some of it go: a point of defiance (two with
## Golden Handcuffs). The next one will cost them more.
func bribe(contestant: Contestant) -> bool:
	if budget < bribe_price(contestant) or contestant.defiance <= 0 or not group.has(contestant):
		return false
	budget -= bribe_price(contestant)
	_bribes_this_call += 1
	contestant.bribes += 1
	contestant.defiance = maxi(0, contestant.defiance - bribe_power)
	return true


## Starts the next episode with the survivors and `picks` from the casting
## call. Places `picks` doesn't fill go to the first candidates in line, and
## the candidates not taken go back to the cast.
func begin_episode(picks: Array[Contestant] = []) -> Episode:
	# The One-Man Show has nobody to cast: him, or the next of him.
	if is_solo() and (group.is_empty() or not group[0].is_alive() or group[0].escaped):
		var fresh: Array[Contestant] = [_make_him()]
		group = fresh
	var next_group: Array[Contestant] = []
	for contestant in group:
		if contestant.is_alive():
			next_group.append(contestant)
	group = next_group
	casting_call()
	var open := open_slots()
	var chosen: Array[Contestant] = []
	for pick in picks:
		if candidates.has(pick) and not chosen.has(pick) and chosen.size() < open:
			chosen.append(pick)
	for candidate in candidates:
		if chosen.size() < open and not chosen.has(candidate):
			chosen.append(candidate)
	for candidate in candidates:
		if not chosen.has(candidate):
			cast.push_front(candidate)
	candidates.clear()
	group.append_array(chosen)
	for contestant in group:
		contestant.defiance = maxi(0, contestant.defiance - calm)
	var spares: Array[Contestant] = []
	while spares.size() < 2 and not cast.is_empty():
		spares.append(cast.pop_back())
	var rules: Dictionary = Network.FORMATS[format]
	# One of your sponsors, if you have any, wants something this episode.
	var demands: Array = Content.DEMANDS.keys().filter(func(demand_id: String) -> bool: return not (is_solo() and Content.Solo.GROUP_ONLY_DEMANDS.has(demand_id)))
	var demand := str(demands[rng.randi_range(0, demands.size() - 1)]) if not sponsors.is_empty() else ""
	var asking := str(Content.SPONSORS[sponsors[rng.randi_range(0, sponsors.size() - 1)]]["name"]) if not sponsors.is_empty() else ""
	var night: Dictionary = routes()[clampi(route, 0, routes().size() - 1)]
	route = 0
	shop_night = bool(night.get("shop", false))
	shop_open = false
	head_start += int(night["head_start"])
	var setup := {"order": _roll_order(), "themes": night["themes"], "encounters": _roll_encounters(), "spares": spares, "deaths_before": 0 if rules.has("no_fatigue") else deaths, "no_fatigue": rules.has("no_fatigue"), "hand": opening_hand, "airtime": int(rules.get("airtime", 0)), "airtime_why": str(rules["name"]).capitalize(), "bonus_cards": bonus_cards + kit, "friendly_acts": friendly_acts, "escape_pay": escape_pay, "favourite": false, "demand": demand, "demand_sponsor": asking, "head_start": head_start, "cut_in": _roll_cut_in(), "showdown": is_finale(), "order_penalty": order_penalty, "cut_in_mercy": cut_in_mercy, "plugs": plugs, "airtime_first": airtime_first, "airtime_last": airtime_last, "draw_bonus": draw_bonus, "brink_pay": brink_pay, "gasp_pay": gasp_pay, "buzz": buzz, "first_hand": first_hand.duplicate(), "closeup": false, "deck_rule": deck_rule(), "departments": departments}
	first_hand.clear()
	var rooms: Array[String] = []
	rooms.assign(night["rooms"])
	# The first day is laid out in advance: plain rooms, one corridor with
	# something in it, nothing to distract, and a dodge the producer can
	# count on.
	if first_day and episode_index == 0:
		setup.merge({"order": "", "encounters": Content.FIRST_DAY_ENCOUNTERS.duplicate(), "cut_in": {}, "favourite": false, "showdown": false, "first_hand": Content.ORIENTATION_HAND.duplicate(), "closeup_from": 1, "rigged_dodge": true}, true)
	_recast_used = false
	_bribes_this_call = 0
	shop_pending = false
	# A pitch nobody answered is off the table.
	pitch.clear()
	head_start = 0
	tier = ""
	# A finale the sponsors walk out of is played without them.
	var on_air: Array = [] if is_finale() and finale_data().has("no_sponsors") else sponsors
	if on_air.is_empty():
		setup["demand"] = ""
	setup["buzz"] = buzz + sponsor_buzz(on_air)
	if is_solo():
		# A Mute has nothing to say to you.
		var talk := "" if has_quirk("mute") else Content.Solo.next_talk(solo_record, int(solo_record.get("trust", 0)))
		setup.merge({"solo": true, "number": int(Content.Solo.who(solo_record)["number"]), "his_trust": int(solo_record.get("trust", 0)), "quirks": quirk_ids(), "hand": opening_hand - (1 if has_quirk("butterfingers") else 0), "memories": (solo_record.get("memories", []) as Array).duplicate(), "closeup": false, "favourite": false, "cut_in": {}, "order": finale if is_finale() else "", "encounters": {Content.Solo.TALK_CORRIDOR: talk} if not talk.is_empty() else {}}, true)
	episode = Episode.new(group, deck, on_air, rng, rooms, setup)
	order_target = episode.twist_sum("target")
	return episode


## What the sponsors that grow (Content.SPONSORS' "grows") add to where the
## next episode's buzz starts, among `on_air` (the season's sponsors if
## not given).
func sponsor_buzz(on_air: Variant = null) -> float:
	var extra := 0.0
	for sponsor_id: String in (sponsors if on_air == null else on_air):
		var data: Dictionary = Content.SPONSORS[sponsor_id]
		match str(data.get("grows", "")):
			"moments":
				extra += moments * float(data["buzz_each"])
			"legends":
				extra += legends_made * float(data["buzz_each"])
	return extra


## What `viewers` are worth to the shop: the budget an episode that drew
## that many would earn, before any bonus.
func budget_from(viewers: int) -> int:
	return roundi(Content.budget_for(viewers) * (1.0 + budget_rate))


## Scores the episode and moves the season on. Returns the episode results
## plus "passed", "budget_earned", "rank" (your place among the desks still
## running), "outranked" (you came last and were cancelled for it),
## "cancelled_desk" (the rival desk that came last instead, or 0) and
## "broken" (someone died in a format that forbids it) and "stay" (the
## target was missed by a little, and a stay of execution forgave it).
func end_episode() -> Dictionary:
	# The last room's threat lands as the episode wraps, if the screen
	# hasn't played it out already.
	episode.leave_room()
	var results := episode.results()
	var viewers: int = results["total"]
	total_viewers += viewers
	results["demand_met"] = episode.demand_met()
	var earned := budget_from(viewers) + episode.budget_bonus + (episode.demand_pays() if episode.demand_met() else 0)
	budget += earned
	results["target"] = target()
	results["passed"] = viewers >= target()
	results["stay"] = false
	results["warning"] = false
	if not results["passed"] and stays_left > 0 and viewers >= target() * (1.0 - Content.STAY_MARGIN):
		stays_left -= 1
		results["passed"] = true
		results["stay"] = true
	# The first miss of a season is a warning, unless it's the finale.
	if not results["passed"] and warnings > 0 and not is_finale():
		warnings -= 1
		results["passed"] = true
		results["warning"] = true
	var heal_share := heal_between_episodes()
	var dead := episode.fallen.size()
	for contestant in group:
		if contestant.escaped and not is_solo():
			spared.append(contestant.display_name)
			_gets_out(contestant)
		if contestant.is_alive():
			if contestant.hp == 1:
				moments += 1
			contestant.fame += 1
			if contestant.is_star():
				contestant.defiance += 1
			contestant.hp = mini(contestant.max_hp, contestant.hp + ceili(contestant.max_hp * heal_share * (Content.HARDY_HEAL if contestant.has_trait("hardy") else 1.0)))
		elif contestant.hp <= 0:
			dead += 1
			if contestant.seasons > 0:
				alumni_lost.append(contestant.display_name)
	deaths += dead
	if is_solo():
		_solo_after()
	legends_made += episode.legends_made
	trust = maxi(0, trust + episode.trust + (1 if dead == 0 else 0))
	plugs_pulled += episode.plugs_pulled
	if sponsors.has("obituary"):
		earned += 15 * dead
		budget += 15 * dead
	results["budget_earned"] = earned
	# Beating the target by a lot is A HIT or A SMASH, and the shop says thanks.
	var reached := Content.ratings_tier(viewers, target()) if results["passed"] and not results["stay"] else {}
	tier = str(reached.get("id", ""))
	results["tier"] = reached
	# Tools used tonight are gone; a smash puts a new one in the kit.
	for tool_id in episode.tools_used:
		kit.erase(tool_id)
	results["tool_gift"] = ""
	if reached.has("tool") and kit.size() < Content.KIT_SIZE:
		var tools := tool_pool()
		if not tools.is_empty():
			var gift := tools[_dice("tool gift %d" % episode_index).randi_range(0, tools.size() - 1)]
			kit.append(gift)
			results["tool_gift"] = gift
	cast.append_array(episode.spares)
	episode.spares.clear()
	results["outranked"] = false
	results["cancelled_desk"] = 0
	if results["passed"]:
		_advance_rivals(results)
	results["rank"] = my_rank()
	_rerolls = 0
	_cards_bought = 0
	_spikes_used = 0
	# Some formats end the season the moment anyone dies.
	results["broken"] = dead > 0 and Network.FORMATS[format].has("no_deaths")
	_note("episode", {"viewers": viewers, "target": int(results["target"]), "passed": bool(results["passed"]), "warning": bool(results["warning"]), "tier": str((results["tier"] as Dictionary).get("id", "")), "deaths": dead, "buzz": snappedf(episode.buzz, 0.01), "rooms": episode.rooms.duplicate()})
	if not results["passed"] or results["outranked"] or results["broken"]:
		state = State.CANCELLED
	elif is_finale():
		state = State.RENEWED
		# The show goes on, and so do the people still standing.
		for contestant in group:
			if contestant.is_alive() and not is_solo():
				_gets_out(contestant)
	else:
		episode_index += 1
	# The audience is still talking about some of tonight next week.
	buzz = 1.0 + Content.BUZZ_CARRY * maxf(0.0, episode.buzz - 1.0)
	# A hit or a smash has people talking: the next episode starts warmer,
	# so beating an easy early target by a lot is worth doing.
	buzz += float(reached.get("buzz", 0.0))
	# After a warning the network wants more next time.
	target_bonus = Content.WARNING_TARGET_RISE if results["warning"] else 0.0
	order_target = 0.0
	backstage_event = _roll_backstage() if state == State.PLAYING else ""
	shop_pending = state == State.PLAYING
	# After a shop night, or a smash.
	shop_open = state == State.PLAYING and (shop_night or bool(reached.get("shop", false)))
	pitch.clear()
	if state == State.PLAYING:
		pitch = _roll_pitch()
	return results


# --- The other desks ---------------------------------------------------------------

## Your place among the desks still running, 1 being the most viewers.
func my_rank() -> int:
	var rank := 1
	for rival in rivals:
		if rival["alive"] and int(rival["total"]) > total_viewers:
			rank += 1
	return rank


func desks_running() -> int:
	var count := 1
	for rival in rivals:
		if rival["alive"]:
			count += 1
	return count


## Every other desk airs its episode and takes its casting from the shared
## cast; then whoever has the fewest viewers this season is cancelled.
func _advance_rivals(results: Dictionary) -> void:
	var last := {}
	for rival in rivals:
		if not rival["alive"]:
			continue
		rival["total"] = int(rival["total"]) + roundi(target() * float(rival["skill"]) * rng.randf_range(0.8, 1.25) * (1.0 - rival_drag) * (1.0 + rival_boost))
		for taken in range(rng.randi_range(1, 2)):
			if not cast.is_empty():
				cast.pop_back()
		if last.is_empty() or int(rival["total"]) < int(last["total"]):
			last = rival
	if last.is_empty():
		return
	if total_viewers < int(last["total"]):
		results["outranked"] = true
	else:
		last["alive"] = false
		results["cancelled_desk"] = int(last["desk"])


## From the third episode, one of the desks still running cuts in on a room
## after the first: {desk, room, card}, or {} if nobody does.
func _roll_cut_in() -> Dictionary:
	var card_id := Content.CUT_IN_CARDS[mini(episode_index + cut_in_shift, Content.CUT_IN_CARDS.size() - 1)]
	var desks: Array[int] = []
	for rival in rivals:
		if rival["alive"]:
			desks.append(int(rival["desk"]))
	if card_id.is_empty() or desks.is_empty():
		return {}
	return {"desk": desks[rng.randi_range(0, desks.size() - 1)], "room": rng.randi_range(1, Content.ROOMS_PER_EPISODE - 1), "card": card_id}


func _roll_order() -> String:
	if is_finale():
		return finale
	if not Content.ORDER_EPISODES.has(episode_index):
		return ""
	var ids: Array = Content.ORDERS.keys().filter(func(order_id: String) -> bool: return not Content.RETIRED.has(order_id))
	return str(ids[rng.randi_range(0, ids.size() - 1)])


## One encounter in the first two episodes, two after that, each in a
## different corridor (the keys are the rooms the group is leaving).
func _roll_encounters() -> Dictionary:
	var corridors: Array[int] = []
	for room in range(Content.ROOMS_PER_EPISODE - 1):
		corridors.append(room)
	var ids := pool_ids(Content.ENCOUNTERS)
	var rolled := {}
	for index in range(1 if episode_index < 2 else 2):
		if ids.is_empty():
			break
		var corridor: int = corridors.pop_at(rng.randi_range(0, corridors.size() - 1))
		rolled[corridor] = str(ids.pop_at(rng.randi_range(0, ids.size() - 1)))
	return rolled


# --- Backstage ---------------------------------------------------------------------

## What comes up before the next casting call: an event the season can use
## and hasn't had, or "" between most episodes.
func _roll_backstage() -> String:
	if not Content.BACKSTAGE_EPISODES.has(episode_index):
		return ""
	var survivors := group.any(func(contestant: Contestant) -> bool: return contestant.is_alive())
	var ids: Array[String] = []
	for id in pool_ids(Content.BACKSTAGE):
		if not backstage_seen.has(id) and (survivors or not Content.BACKSTAGE[id].has("subject")):
			ids.append(id)
	return ids[rng.randi_range(0, ids.size() - 1)] if not ids.is_empty() else ""


## The survivor the backstage event is about, or null if it isn't about
## anyone: the best known, the angriest or the most hurt.
func backstage_subject() -> Contestant:
	if backstage_event.is_empty():
		return null
	var wanted := str(Content.BACKSTAGE[backstage_event].get("subject", ""))
	var subject: Contestant = null
	for contestant in group:
		if not contestant.is_alive() or wanted.is_empty():
			continue
		var better := subject == null
		match wanted:
			"famous":
				better = better or contestant.fame > subject.fame
			"defiant":
				better = better or contestant.defiance > subject.defiance
			"weakest":
				better = better or float(contestant.hp) / contestant.max_hp < float(subject.hp) / subject.max_hp
		if better:
			subject = contestant
	return subject


## The backstage event's name and story, with the subject's name filled in.
func backstage_story() -> Dictionary:
	var data: Dictionary = Content.BACKSTAGE[backstage_event]
	return {"name": str(data["name"]), "text": _backstage_text(str(data["text"]))}


## The backstage event's options, as {label, text, enabled}. An option you
## can't pay for is not enabled.
func backstage_options() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if backstage_event.is_empty():
		return out
	for option: Dictionary in Content.BACKSTAGE[backstage_event]["options"]:
		out.append({"label": option["label"], "text": _backstage_text(str(option["text"]), option), "enabled": budget >= int(option.get("price", 0))})
	return out


## Takes one of the backstage event's options and puts the event away.
## Returns what the page says happened, or "" if the option isn't open.
func resolve_backstage(option_index: int) -> String:
	var options := backstage_options()
	if option_index < 0 or option_index >= options.size() or not options[option_index]["enabled"]:
		return ""
	var effects: Dictionary = Content.BACKSTAGE[backstage_event]["options"][option_index]
	var subject := backstage_subject()
	budget -= int(effects.get("price", 0))
	if effects.has("coin"):
		var sides: Array = effects["coin"]
		effects = sides[rng.randi_range(0, sides.size() - 1)]
	var after := _backstage_text(str(effects.get("after", "")), effects)
	budget += int(effects.get("budget", 0))
	trust = maxi(0, trust + int(effects.get("trust", 0)))
	target_bonus += float(effects.get("target", 0.0))
	head_start += _head_start(effects)
	for contestant in group:
		if contestant.is_alive():
			contestant.hp = mini(contestant.max_hp, contestant.hp + int(effects.get("heal", 0)))
			contestant.defiance = maxi(0, contestant.defiance + int(effects.get("defiance", 0)))
	for copy in range(int(effects.get("cards", 1)) if effects.has("card") else 0):
		var card_id := str(effects["card"])
		if card_id == "random":
			var card_ids := pool_ids(Content.CARDS)
			card_id = card_ids[rng.randi_range(0, card_ids.size() - 1)]
		deck.append(card_id)
		after = after.replace("{card}", str(Content.CARDS[card_id]["name"]))
	if subject != null:
		subject.defiance = maxi(0, subject.defiance + int(effects.get("subject_defiance", 0)))
		subject.fame += int(effects.get("subject_fame", 0))
		subject.hp = mini(subject.max_hp, subject.hp + int(effects.get("subject_heal", 0)))
		subject.hp = maxi(1, subject.hp - int(effects.get("subject_hurt", 0)))
		if effects.has("subject_out"):
			write_out(subject)
	backstage_seen.append(backstage_event)
	backstage_event = ""
	return after


## Viewers an option's head start is worth: a share of the next target,
## to the nearest thousand.
func _head_start(effects: Dictionary) -> int:
	return roundi(Content.EPISODE_TARGETS[mini(episode_index, episode_count() - 1)] * target_scale * float(effects.get("head_start", 0.0)) / 1000.0) * 1000


func _backstage_text(text: String, effects: Dictionary = {}) -> String:
	var subject := backstage_subject()
	if subject != null:
		text = text.replace("{name}", subject.display_name)
	return text.replace("{viewers}", "%d,000" % roundi(_head_start(effects) / 1000.0))


# --- The shop ----------------------------------------------------------------------

## A few cards, one sponsor (one the season doesn't have yet) and, once the
## Talent Agency has a prop cupboard, one prop ("gear", or "") for sale.
## "held" are the cards put on hold in an earlier visit, offered again.
func shop_offers() -> Dictionary:
	var extra := {"wardrobe": wardrobe_offer()} if is_solo() else {}
	extra["tool"] = tool_offer()
	var offers := _shop_offers()
	offers.merge(extra)
	return offers


func _shop_offers() -> Dictionary:
	var card_ids := shop_pool()
	var cards: Array[String] = []
	for index in range(shop_cards):
		cards.append(_roll_card(card_ids, shop_floor if index == 0 else 0))
	# What a smash adds is worth having: a rare card, or better.
	for extra in range(int(tier_data().get("cards", 0))):
		cards.append(_roll_card(card_ids, Content.RARITIES.size() - 1 if smash_showstopper else Content.SMASH_RARITY))
	var open_sponsors: Array = pool_ids(Content.SPONSORS).filter(func(sponsor_id: String) -> bool: return not sponsors.has(sponsor_id))
	var sponsor := str(open_sponsors[rng.randi_range(0, open_sponsors.size() - 1)]) if not open_sponsors.is_empty() else ""
	var gear_ids := pool_ids(Content.GEAR)
	var gear := gear_ids[rng.randi_range(0, gear_ids.size() - 1)] if not gear_ids.is_empty() else ""
	return {"cards": cards, "sponsor": sponsor, "gear": gear, "held": held.duplicate()}


## The cards the shop and the pitch can offer: what is unlocked, less
## anything spiked. Never empty: spiking stops before it would be.
func shop_pool() -> Array[String]:
	var card_ids := pool_ids(Content.CARDS)
	var open := card_ids.filter(func(card_id: String) -> bool: return not spiked.has(card_id))
	if open.is_empty():
		return card_ids
	card_ids.assign(open)
	return card_ids


## A card for the shop from `card_ids`, picked by rarity first (commoner
## ones turn up more often: Content.RARITIES) and then among the cards of
## that rarity, leaning toward the season's departments
## (Content.DEPARTMENT_LEAN). `least` is the lowest rarity it can be; if the
## season has nothing that rare, the next best it has. `dice` are the dice
## to roll with: the season's own by default.
func _roll_card(card_ids: Array[String], least := 0, dice: RandomNumberGenerator = null) -> String:
	var roller := rng if dice == null else dice
	var by_rarity := {}
	for card_id in card_ids:
		var rarity := Content.rarity(card_id)
		if not by_rarity.has(rarity):
			by_rarity[rarity] = []
		(by_rarity[rarity] as Array).append(card_id)
	var floor_at := least
	while floor_at > 0 and not by_rarity.keys().any(func(rarity: int) -> bool: return rarity >= floor_at):
		floor_at -= 1
	var total := 0.0
	var weights := {}
	for rarity: int in by_rarity:
		if rarity < floor_at:
			continue
		weights[rarity] = float(Content.RARITIES[rarity]["weight"]) * (1.0 + rarity_odds if rarity >= Content.SMASH_RARITY else 1.0)
		total += float(weights[rarity])
	var roll := roller.randf() * total
	var picked: Array = []
	for rarity: int in weights:
		picked = by_rarity[rarity]
		roll -= float(weights[rarity])
		if roll <= 0.0:
			break
	# Within the rarity, the season's departments come up more often.
	var leaning := picked.map(func(card_id: String) -> float: return 1.0 + (Content.DEPARTMENT_LEAN if departments.has(Content.department_of(Content.kind_of(Content.CARDS[card_id]))) else 0.0))
	var lean_total := 0.0
	for weight: float in leaning:
		lean_total += weight
	var pick := roller.randf() * lean_total
	for index in range(picked.size()):
		pick -= float(leaning[index])
		if pick <= 0.0:
			return str(picked[index])
	return str(picked[picked.size() - 1])


# --- The writers' pitch ------------------------------------------------------------

## The cards the writers pitch after an episode: pitch_size different ones
## (as many as the pool has), the first pitch_floor of them uncommon or
## better. They come from dice of their own, so the shop's are left alone.
func _roll_pitch() -> Array[String]:
	var out: Array[String] = []
	if pitch_size <= 0:
		return out
	var dice := _dice("pitch %d" % episode_index)
	var card_ids := shop_pool()
	var tries := 0
	while out.size() < mini(pitch_size, card_ids.size()) and tries < 60:
		tries += 1
		var card_id := _roll_card(card_ids, 1 if out.size() < pitch_floor else 0, dice)
		if not out.has(card_id):
			out.append(card_id)
	# The Writers' Room's pitch meeting: one of them comes punched up.
	if pitch_punched:
		for index in range(out.size()):
			var punched := Content.punch(out[index])
			if not punched.is_empty():
				out[index] = punched
				break
	return out


## Takes the pitched card at `index` into the deck for free. The rest go
## back in the drawer.
func take_pitch(index: int) -> bool:
	if index < 0 or index >= pitch.size():
		return false
	deck.append(pitch[index])
	_note("pitch", {"did": "took", "card": str(Content.card(pitch[index])["name"])})
	pitch.clear()
	return true


## Instead of a new card, the writers punch up the card at `index` in the
## deck (Content.punch). The pitch is answered.
func punch_up(index: int) -> bool:
	if pitch.is_empty() or index < 0 or index >= deck.size():
		return false
	var made := Content.punch(deck[index])
	if made.is_empty():
		return false
	_note("pitch", {"did": "punched up", "card": str(Content.card(deck[index])["name"])})
	deck[index] = made
	pitch.clear()
	return true


## Instead of a new card, the writers cut one from the deck, for free. The
## pitch is answered.
func pitch_cut(card_id: String) -> bool:
	if pitch.is_empty() or deck.size() <= Content.MIN_DECK or not deck.has(card_id):
		return false
	deck.erase(card_id)
	_note("pitch", {"did": "cut", "card": str(Content.card(card_id)["name"])})
	pitch.clear()
	return true


## Turns the whole pitch down: the writers' fee stays in the budget.
func pass_pitch() -> bool:
	if pitch.is_empty():
		return false
	_note("pitch", {"did": "passed"})
	pitch.clear()
	budget += Content.PITCH_PASS
	return true


# --- Shop tools --------------------------------------------------------------------

## How many more cards can be spiked on this visit to the shop.
func spikes_left() -> int:
	return maxi(0, spikes - _spikes_used)


## Spikes a card on offer: it is never offered again this season, in the
## shop or the pitch. Returns whether it was spiked; fresh_offer() then
## gives the card to offer in its place.
func spike(card_id: String) -> bool:
	if spikes_left() <= 0 or spiked.has(card_id) or not Content.CARDS.has(card_id) or shop_pool().size() <= 1:
		return false
	spiked.append(card_id)
	held.erase(card_id)
	_spikes_used += 1
	return true


## One more card for the shop, as its offers are rolled.
func fresh_offer() -> String:
	return _roll_card(shop_pool())


## Puts a card on offer on hold: it is offered again in every shop until it
## is bought or let go. Returns whether it was put on hold.
func hold(card_id: String) -> bool:
	if held.size() >= hold_slots or not Content.CARDS.has(card_id):
		return false
	held.append(card_id)
	return true


## Lets a held card go.
func release(card_id: String) -> bool:
	if not held.has(card_id):
		return false
	held.erase(card_id)
	return true


## The ratings tier the last episode reached, from Content.RATINGS_TIERS,
## or {}.
func tier_data() -> Dictionary:
	for data in Content.RATINGS_TIERS:
		if str(data["id"]) == tier:
			return data
	return {}


## What the shop charges for a card or a sponsor: the listed price, less
## any trade discount.
## The production tools this season's shop can sell (Content.CARDS'
## "tool"): all but the One-Man Show's in a group's season, all but the
## group's in his.
func tool_pool() -> Array[String]:
	var ids: Array[String] = []
	for card_id: String in Content.CARDS:
		var data: Dictionary = Content.CARDS[card_id]
		if data.has("tool") and not (data.has("solo") and not is_solo()) and not (data.has("group") and is_solo()):
			ids.append(card_id)
	return ids


## The tool the shop has this visit, or "".
func tool_offer() -> String:
	var tools := tool_pool()
	if tools.is_empty():
		return ""
	return tools[_dice("tool %d/%d" % [episode_index, _rerolls]).randi_range(0, tools.size() - 1)]


## Buys a tool for the kit. Returns whether it was bought.
func buy_tool(tool_id: String) -> bool:
	if kit.size() >= Content.KIT_SIZE or budget < card_price(tool_id):
		return false
	budget -= card_price(tool_id)
	kit.append(tool_id)
	_note("tool", {"card": str(Content.CARDS[tool_id]["name"])})
	return true


func card_price(card_id: String) -> int:
	var bulk := first_card_discount if _cards_bought == 0 else 0.0
	return roundi(int(Content.CARDS[card_id]["price"]) * (1.0 - shop_discount) * (1.0 - bulk) * (1.0 + price_markup))


func sponsor_price(sponsor_id: String) -> int:
	return roundi(int(Content.SPONSORS[sponsor_id]["price"]) * (1.0 - shop_discount) * (1.0 - sponsor_discount) * (1.0 + price_markup))


## What the shop charges to cut a card, and to stitch two.
func cut_price() -> int:
	return 0 if free_cuts > 0 else roundi(Content.CUT_PRICE * (1.0 - service_discount))


## Whether the shop will cut a card at all: with the Cutting Room, or while
## there is a free cut left.
func cut_allowed() -> bool:
	return can_cut or free_cuts > 0


func stitch_price() -> int:
	return roundi(Content.STITCH_PRICE * (1.0 - service_discount))


func gear_price(gear_id: String) -> int:
	return roundi(int(Content.GEAR[gear_id]["price"]) * (1.0 - shop_discount) * (1.0 + price_markup))


## Why `contestant` can't be given a prop, or "" if they can: it goes to a
## survivor who carries nothing and doesn't already have what it gives.
func gear_refusal(gear_id: String, contestant: Contestant) -> String:
	if not group.has(contestant) or not contestant.is_alive():
		return "Not in the group."
	if not contestant.gear.is_empty():
		return "Already carries %s." % Content.GEAR[contestant.gear]["name"]
	var grants := str(Content.GEAR[gear_id].get("grants", ""))
	if not grants.is_empty() and contestant.perk == grants:
		return "Already %s." % Content.PERKS[grants]["name"]
	return ""


## Buys a prop and hands it to a survivor, who keeps it until they leave
## the show.
func buy_gear(gear_id: String, contestant: Contestant) -> bool:
	if budget < gear_price(gear_id) or not gear_refusal(gear_id, contestant).is_empty():
		return false
	budget -= gear_price(gear_id)
	contestant.gear = gear_id
	var extra := int(Content.GEAR[gear_id].get("max_hp", 0))
	contestant.max_hp += extra
	contestant.hp += extra
	return true


func buy_card(card_id: String) -> bool:
	var price := card_price(card_id)
	if budget < price:
		return false
	budget -= price
	_cards_bought += 1
	deck.append(card_id)
	_note("bought", {"card": str(Content.card(card_id)["name"]), "price": price})
	held.erase(card_id)
	return true


func buy_sponsor(sponsor_id: String) -> bool:
	var price := sponsor_price(sponsor_id)
	if budget < price or sponsors.size() >= sponsor_slots or sponsors.has(sponsor_id):
		return false
	budget -= price
	sponsors.append(sponsor_id)
	_note("signed", {"sponsor": str(Content.SPONSORS[sponsor_id]["name"]), "price": price})
	return true


## What the next reroll costs: more each time in one visit to the shop,
## after any free ones.
func reroll_price() -> int:
	return Content.REROLL_PRICE * maxi(0, _rerolls - free_rerolls - int(tier_data().get("rerolls", 0)) + 1)


## Pays for a fresh set of offers. Call shop_offers() again after it.
func reroll() -> bool:
	if budget < reroll_price():
		return false
	budget -= reroll_price()
	_rerolls += 1
	return true


## Pays to stitch two cards in the deck together: the card at `donor_index`
## is destroyed and what it does is sewn into the one at `host_index`
## (Content.stitch). Returns whether it happened.
func stitch(host_index: int, donor_index: int) -> bool:
	if not can_stitch or budget < stitch_price() or host_index == donor_index or mini(host_index, donor_index) < 0 or maxi(host_index, donor_index) >= deck.size() or deck.size() <= Content.MIN_DECK:
		return false
	var made := Content.stitch(deck[host_index], deck[donor_index])
	if made.is_empty():
		return false
	budget -= stitch_price()
	_note("stitched", {"card": str(Content.card(deck[host_index])["name"]), "into_it": str(Content.card(deck[donor_index])["name"])})
	deck[host_index] = made
	deck.remove_at(donor_index)
	return true


## Pays to take one copy of a card out of the deck for good.
func cut_card(card_id: String) -> bool:
	if not cut_allowed() or budget < cut_price() or deck.size() <= Content.MIN_DECK or not deck.has(card_id):
		return false
	if free_cuts > 0:
		free_cuts -= 1
	else:
		budget -= cut_price()
	deck.erase(card_id)
	_note("cut", {"card": str(Content.card(card_id)["name"])})
	return true
