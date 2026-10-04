class_name Profile
extends RefCounted

## What carries over between seasons: royalties, the Network nodes bought,
## and the back catalogue of finished seasons. Saved as JSON at `path`; with
## no path it lives in memory only (tests, and a first look at the game).
##
## A player has SLOTS save slots, one profile file each, in one folder: see
## slot_path(), slot_summary(), delete_slot() and adopt_legacy().

const SLOTS := 3
## How many names Channel 13's ledger of the spared keeps.
const SPARED_KEPT := 40

var path := ""
var royalties := 0
## What the contestants think of you, earned by mercy: the resistance
## tree's currency.
var trust := 0
## All the trust ever earned, spent or not: what the story goes by.
var trust_total := 0
var bought: Array[String] = [Network.ROOT]
## How many ranks are owned of the nodes that have more than one, by id. A
## node that is owned and isn't here is at rank 1.
var ranks := {}
## Story beats already shown, and endings reached ("loyal", "rebel").
var seen: Array[String] = []
var endings: Array[String] = []
## Finished seasons still earning as reruns, best first:
## {title, format, viewers, episodes, renewed, moments, rate}. `rate` is
## royalties per hour.
var catalogue: Array[Dictionary] = []
var seasons_played := 0
var renewals := 0
## Plugs pulled on lethal hits, all seasons: the System keeps count.
var plugs_pulled := 0
## Channel 13 transmissions already watched (Story.CHANNEL), and the people
## you sent home alive (written out, or let go when they ran), newest first,
## up to SPARED_KEPT of them.
var watched: Array[String] = []
var spared: Array[String] = []
## The highest sweeps level a season has been renewed at (Content.SWEEPS).
var sweeps_cleared := 0
## The One-Man Show's man, as he is between seasons (Season.solo_record),
## and how the stories of the ones before him ended: {number, name, ending}.
var solo := fresh_solo_record()
var solo_endings: Array[Dictionary] = []
## The last HISTORY_KEPT seasons, newest first, as summaries for the
## Network's history page; each is also written in full to a file of its
## own beside the save (history_folder()).
var history: Array[Dictionary] = []
const HISTORY_KEPT := 30
## People who got out of a season alive, newest first, up to
## Content.ALUMNI_KEPT: Contestant.to_dict each, with "seasons" the number
## they have got out of. With Where Are They Now they come back.
var alumni: Array[Dictionary] = []
## Today's broadcast: the last date one was finished, the most viewers a
## finished one drew that day, and how many days in a row one has been
## finished.
var daily_date := ""
var daily_best := 0
var daily_streak := 0
## A season left between episodes (Season.to_dict), or {} if none is under way.
var season_in_progress := {}
## When rerun income was last collected (Unix seconds; 0 for never).
var last_seen := 0
## The fraction of a royalty left over from the last collection.
var _carry := 0.0


## Where save slot `slot` (1 to SLOTS) lives in `folder`.
static func slot_path(folder: String, slot: int) -> String:
	return "%s/slot_%d.json" % [folder, slot]


## What is in a save slot, for the title screen: {} if the slot is empty,
## else {seasons, renewals, royalties, nodes (owned), nodes_total,
## in_progress (what season is under way, in words, or ""), endings,
## played_at (when it was last saved, Unix seconds)}.
static func slot_summary(folder: String, slot: int) -> Dictionary:
	var file := slot_path(folder, slot)
	if folder.is_empty() or not FileAccess.file_exists(file):
		return {}
	var profile := load_from(file)
	var under_way := ""
	if not profile.season_in_progress.is_empty():
		var daily := not str(profile.season_in_progress.get("daily", "")).is_empty()
		under_way = "%s, episode %d" % ["Today's broadcast" if daily else "Season %d" % (profile.seasons_played + 1), int(profile.season_in_progress.get("episode_index", 0)) + 1]
	return {
		"seasons": profile.seasons_played, "renewals": profile.renewals, "royalties": profile.royalties,
		"nodes": profile.bought.size(), "nodes_total": Network.NODES.size(), "in_progress": under_way,
		"endings": profile.endings.duplicate(), "played_at": int(FileAccess.get_modified_time(file)),
	}


## Empties a save slot for good.
static func delete_slot(folder: String, slot: int) -> void:
	var file := slot_path(folder, slot)
	if not folder.is_empty() and FileAccess.file_exists(file):
		DirAccess.remove_absolute(file)


## Before there were slots there was one save, at `legacy_path`. If it is
## still there and slot 1 is empty, it becomes slot 1, and the old file is
## kept beside it with ".before-slots" on its name. Returns whether it moved.
static func adopt_legacy(legacy_path: String, folder: String) -> bool:
	if folder.is_empty() or legacy_path.is_empty() or not FileAccess.file_exists(legacy_path) or FileAccess.file_exists(slot_path(folder, 1)):
		return false
	DirAccess.make_dir_recursive_absolute(folder)
	if DirAccess.copy_absolute(legacy_path, slot_path(folder, 1)) != OK:
		return false
	DirAccess.rename_absolute(legacy_path, legacy_path + ".before-slots")
	return true


## Loads the profile at `path`, or starts a new one there if there is none
## or it can't be read.
static func load_from(save_path: String) -> Profile:
	var profile := Profile.new()
	profile.path = save_path
	if save_path.is_empty() or not FileAccess.file_exists(save_path):
		return profile
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not parsed is Dictionary:
		return profile
	var data: Dictionary = parsed
	profile.royalties = int(data.get("royalties", 0))
	profile.trust = int(data.get("trust", 0))
	profile.trust_total = int(data.get("trust_total", profile.trust))
	profile.seen.assign(data.get("seen", []))
	profile.endings.assign(data.get("endings", []))
	profile.seasons_played = int(data.get("seasons_played", 0))
	profile.renewals = int(data.get("renewals", 0))
	profile.sweeps_cleared = int(data.get("sweeps_cleared", 0))
	var record: Dictionary = data.get("solo", {})
	profile.solo.merge(record, true)
	profile.solo_endings.assign(data.get("solo_endings", []))
	profile.history.assign(data.get("history", []))
	profile.plugs_pulled = int(data.get("plugs_pulled", 0))
	profile.watched.assign(data.get("watched", []))
	profile.spared.assign(data.get("spared", []))
	profile.alumni.assign(data.get("alumni", []))
	profile.last_seen = int(data.get("last_seen", 0))
	profile.daily_date = str(data.get("daily_date", ""))
	profile.daily_best = int(data.get("daily_best", 0))
	profile.daily_streak = int(data.get("daily_streak", 0))
	profile._carry = float(data.get("carry", 0.0))
	var saved_ranks: Dictionary = data.get("ranks", {})
	for node_id: String in data.get("bought", []):
		# A node folded into another is that one now; a node whose perk moved
		# to the sweeps ladder is paid back.
		var kept := str(Network.MERGED.get(node_id, node_id))
		if Network.NODES.has(kept) and not profile.bought.has(kept):
			profile.bought.append(kept)
		elif Network.REFUNDED.has(node_id):
			for owned in range(maxi(1, int(saved_ranks.get(node_id, 1)))):
				profile.royalties += roundi(int(Network.REFUNDED[node_id]) * pow(Network.RANK_GROWTH, owned) / 5.0) * 5
	for node_id: String in saved_ranks:
		if profile.bought.has(node_id):
			profile.ranks[node_id] = clampi(int(saved_ranks[node_id]), 1, Network.max_rank(node_id))
	for entry: Dictionary in data.get("catalogue", []):
		profile.catalogue.append(entry)
	profile.season_in_progress = data.get("season", {})
	return profile


func save() -> void:
	if path.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save the profile to %s" % path)
		return
	file.store_string(JSON.stringify({"royalties": royalties, "trust": trust, "trust_total": trust_total, "seen": seen, "endings": endings, "bought": bought, "ranks": ranks, "catalogue": catalogue, "seasons_played": seasons_played, "renewals": renewals, "sweeps_cleared": sweeps_cleared, "solo": solo, "solo_endings": solo_endings, "history": history, "plugs_pulled": plugs_pulled, "watched": watched, "spared": spared, "alumni": alumni, "last_seen": last_seen, "carry": _carry, "season": season_in_progress, "daily_date": daily_date, "daily_best": daily_best, "daily_streak": daily_streak}, "\t"))


# --- The tree ----------------------------------------------------------------------

func owns(node_id: String) -> bool:
	return bought.has(node_id)


## Whether the tree shows what a node is: once everything it requires is owned.
func revealed(node_id: String) -> bool:
	# A node bought before the tree was rearranged is still there to see.
	if owns(node_id):
		return true
	for required: String in Network.NODES[node_id]["requires"]:
		if not owns(required):
			return false
	return true


## Whether a node belongs to the resistance tree (paid for in trust).
static func is_resistance(node_id: String) -> bool:
	return Network.tree_of(node_id) == "resistance"


## What you have of the currency a node costs: trust for the resistance,
## royalties for everything else.
func purse(node_id: String) -> int:
	return trust if is_resistance(node_id) else royalties


## How many ranks of a node are owned: 0 if it isn't owned at all.
func rank(node_id: String) -> int:
	return int(ranks.get(node_id, 1)) if owns(node_id) else 0


## Whether every rank of a node is owned.
func maxed(node_id: String) -> bool:
	return rank(node_id) >= Network.max_rank(node_id)


## What the next rank of a node costs.
func cost(node_id: String) -> int:
	return Network.rank_cost(node_id, rank(node_id))


## Whether the node, or its next rank, can be bought now.
func can_buy(node_id: String) -> bool:
	if is_resistance(node_id) and not owns(Network.RESISTANCE_ROOT):
		return false
	return not maxed(node_id) and revealed(node_id) and purse(node_id) >= cost(node_id)


## Buys the node, or its next rank.
func buy(node_id: String) -> bool:
	if not can_buy(node_id):
		return false
	if is_resistance(node_id):
		trust -= cost(node_id)
	else:
		royalties -= cost(node_id)
	if owns(node_id):
		ranks[node_id] = rank(node_id) + 1
	else:
		bought.append(node_id)
	save()
	return true


## What the owned nodes have put in the room (Network.PROPS), as {prop id:
## ranks owned}.
func props() -> Dictionary:
	var out := {}
	for node_id in bought:
		var node: Dictionary = Network.NODES[node_id]
		if node.has("prop"):
			out[str(node["prop"])] = int(out.get(str(node["prop"]), 0)) + rank(node_id)
	return out


## Every content id (card, sponsor, room, encounter) the owned nodes unlock.
func unlocks() -> Array[String]:
	var ids: Array[String] = []
	for node_id in bought:
		for id: String in Network.NODES[node_id].get("unlocks", []):
			ids.append(id)
	return ids


## The owned nodes' total for a perk: "budget", "casting_extra", "hand",
## "heal", "shop_cards", "shop_cut", "shop_stitch", "sponsor_slots",
## "rerun_slots", "idle_hours", the Talent Agency's "newcomer_hp",
## "write_out_pay", "bribe_discount", "headhunters" and "recast",
## "royalty_bonus", and the resistance's "friendly_acts", "bonus_bandage",
## "calm", "escape_pay", "order_mercy" and "cut_in_mercy", and the Desk's
## "airtime_first", "airtime_last", "draw", "brink_pay", "gasp_pay",
## "budget_rate", "shop_discount", "service_discount", "free_reroll",
## "start_sponsor", "soft_launch", "rival_drag" and "stays". A node with
## ranks counts once for each rank owned.
func perk(perk_name: String) -> float:
	var total := 0.0
	for node_id in bought:
		total += float(Network.NODES[node_id].get("perks", {}).get(perk_name, 0.0)) * rank(node_id)
	# And the sweeps ladder's rewards, one for each level cleared.
	for index in range(mini(sweeps_cleared, Content.SWEEPS.size())):
		total += float((Content.SWEEPS[index].get("reward", {}) as Dictionary).get("perks", {}).get(perk_name, 0.0))
	return total


## The deck a season starts with: the cards of `deck_id` (Content.DECKS).
## The house deck is changed by the Desk tree's deck nodes, in the order
## they were bought.
func starting_deck(deck_id := "house") -> Array[String]:
	var deck: Array[String] = []
	deck.assign(Content.DECKS.get(deck_id, Content.DECKS["house"])["cards"])
	if deck_id != "house":
		return deck
	for node_id in bought:
		var changes: Dictionary = Network.NODES[node_id].get("deck", {})
		for card_id: String in changes.get("remove", []):
			deck.erase(card_id)
		for card_id: String in changes.get("add", []):
			deck.append(card_id)
	return deck


## The decks on offer: the house deck, then any that were bought.
func decks() -> Array[String]:
	var ids: Array[String] = ["house"]
	for node_id in bought:
		if Network.NODES[node_id].has("starter"):
			ids.append(str(Network.NODES[node_id]["starter"]))
	return ids


## The highest sweeps level the next season can be played at: none before
## the first renewal, then one above the highest renewed at.
## What the One-Man Show's man starts out as: the first of him, who
## remembers nothing.
static func fresh_solo_record() -> Dictionary:
	return {"clone": 1, "trust": 0, "memories": [], "talks": [], "deaths": 0, "panics": 0, "escapes": 0, "look": {}, "quirks": [], "counts": {}, "season_counts": {}, "quirks_removed": 0, "seasons": 0, "wardrobe": [], "worn": []}


## The One-Man Show's wardrobe pieces the Network's nodes give (a node's
## "wardrobe").
func wardrobe_unlocks() -> Array[String]:
	var ids: Array[String] = []
	for node_id in bought:
		for piece_id: String in Network.NODES[node_id].get("wardrobe", []):
			ids.append(piece_id)
	return ids


## What taking one of his quirks away costs now, in royalties: more each
## time (Content.Solo.QUIRK_REMOVAL, QUIRK_REMOVAL_STEP).
func quirk_removal_price() -> int:
	return Content.Solo.QUIRK_REMOVAL + Content.Solo.QUIRK_REMOVAL_STEP * int(solo.get("quirks_removed", 0))


## Pays to take one of his quirks away, between seasons. Returns whether it
## was done.
func remove_quirk(quirk_id: String) -> bool:
	var quirks: Array = solo.get("quirks", [])
	var kept := quirks.filter(func(entry: Dictionary) -> bool: return str(entry["id"]) != quirk_id)
	if kept.size() == quirks.size() or royalties < quirk_removal_price() or not season_in_progress.is_empty():
		return false
	royalties -= quirk_removal_price()
	solo["quirks"] = kept
	solo["quirks_removed"] = int(solo.get("quirks_removed", 0)) + 1
	save()
	return true


func sweeps_open() -> int:
	return 0 if renewals == 0 else mini(Content.SWEEPS.size(), sweeps_cleared + 1)


## Where each season's full log is written: a folder beside the save file,
## or "" for a profile that isn't saved (the tests).
func history_folder() -> String:
	return "" if path.is_empty() else "%s_history" % path.get_basename()


## Keeps a finished season in the history: a summary here, newest first,
## and its full log in a file of its own, for reading a playtest afterwards.
func _log_season(season: Season, earned: int) -> void:
	var episodes: Array = season.log.filter(func(entry: Dictionary) -> bool: return str(entry["kind"]) == "episode")
	var summary := {
		"season": seasons_played,
		"date": Time.get_datetime_string_from_system(),
		"daily": season.daily,
		"format": season.format,
		"deck": season.deck_kit,
		"departments": season.departments.duplicate(),
		"sweeps": season.sweeps,
		"renewed": season.state == Season.State.RENEWED,
		"viewers": season.total_viewers,
		"deaths": season.deaths,
		"royalties": earned,
		"episodes": episodes.map(func(entry: Dictionary) -> Array: return [int(entry["viewers"]), int(entry["target"])]),
		# How long it took to play, episodes and the pages between them (0 for
		# a season played without a clock, such as by a test).
		"minutes": snappedf(episodes.reduce(func(total: float, entry: Dictionary) -> float: return total + float(entry.get("seconds", 0)) + float(entry.get("page_seconds", 0)), 0.0) / 60.0, 0.1),
	}
	history.push_front(summary)
	if history.size() > HISTORY_KEPT:
		history.resize(HISTORY_KEPT)
	var folder := history_folder()
	if folder.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(folder)
	var full := summary.duplicate()
	full["final_deck"] = season.deck.map(func(card_id: String) -> String: return str(Content.card(card_id).get("name", card_id)))
	full["sponsors"] = season.sponsors.duplicate()
	full["log"] = season.log.duplicate(true)
	var file := FileAccess.open("%s/season_%03d.json" % [folder, seasons_played], FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(full, "\t"))


## The season formats on offer: the standard one, then any that were bought.
func formats() -> Array[String]:
	var ids: Array[String] = ["standard", Content.Solo.FORMAT]
	for node_id in bought:
		if Network.NODES[node_id].has("format"):
			ids.append(str(Network.NODES[node_id]["format"]))
	return ids


# --- Reruns ----------------------------------------------------------------------

func rerun_slots() -> int:
	return Network.RERUN_SLOTS + int(perk("rerun_slots"))


func idle_hours() -> float:
	return Network.IDLE_HOURS + perk("idle_hours")


## Royalties per hour from the whole catalogue.
func rerun_rate() -> float:
	var rate := 0.0
	for entry in catalogue:
		rate += float(entry["rate"])
	return rate * (1.0 + perk("royalty_bonus"))


## Banks the rerun income built up since the last collection, up to
## idle_hours() of it. Returns the royalties added.
func collect(now: int) -> int:
	if last_seen == 0:
		last_seen = now
		save()
		return 0
	var hours := clampf((now - last_seen) / 3600.0, 0.0, idle_hours())
	var earned := rerun_rate() * hours + _carry
	last_seen = now
	_carry = earned - floorf(earned)
	royalties += floori(earned)
	save()
	return floori(earned)


## Whether `date`'s broadcast has been finished at least once.
func daily_done(date: String) -> bool:
	return daily_date == date


## What finishing the day's broadcast for the first time on `date` would
## pay on top: more for every day in a row before it.
func daily_bonus(date: String) -> int:
	if daily_done(date):
		return 0
	return Network.DAILY_BONUS + Network.DAILY_STREAK_BONUS * mini(Network.DAILY_STREAK_MAX, daily_streak if is_day_after(daily_date, date) else 0)


## Whether `date` is the day after `before` (both "2026-10-01").
static func is_day_after(before: String, date: String) -> bool:
	if before.is_empty() or date.is_empty():
		return false
	return Time.get_unix_time_from_datetime_string(date) - Time.get_unix_time_from_datetime_string(before) == 86400


## Files a finished season: pays its royalties at once and puts it in the
## catalogue if it out-earns what's there, and banks the trust it earned.
## Finishing The Last Broadcast is the rebel ending. Returns {royalties,
## trust, entry, kept, daily_bonus (what a day's first broadcast paid on
## top, already counted in royalties)}.
func add_season(season: Season) -> Dictionary:
	season_in_progress = {}
	seasons_played += 1
	if season.state == Season.State.RENEWED:
		renewals += 1
	if season.is_solo():
		solo = season.solo_record.duplicate(true)
		solo["seasons"] = int(solo.get("seasons", 0)) + 1
		# His story is over: the network casts the next one.
		if solo.has("ending"):
			var who := Content.Solo.who(solo)
			solo_endings.append({"number": int(who["number"]), "name": str(who["name"]), "ending": str(solo["ending"])})
			var next := fresh_solo_record()
			next["contestant"] = int(solo.get("contestant", 0)) + 1
			next["seasons"] = int(solo["seasons"])
			solo = next
	var format: Dictionary = Network.FORMATS[season.format]
	var scale := float(format.get("royalties", 1.0)) * (1.0 + perk("royalty_bonus")) * (1.0 + Content.SWEEPS_ROYALTIES * season.sweeps)
	var lump := roundi((season.total_viewers / 10000.0 * Network.ROYALTIES_PER_10K + (Network.RENEWAL_BONUS if season.state == Season.State.RENEWED else 0)) * scale)
	var aired := season.episode_index + (1 if season.state != Season.State.PLAYING else 0)
	var bonus := 0
	if not season.daily.is_empty():
		bonus = daily_bonus(season.daily)
		if not daily_done(season.daily):
			daily_streak = daily_streak + 1 if is_day_after(daily_date, season.daily) else 1
			daily_best = 0
		daily_date = season.daily
		daily_best = maxi(daily_best, season.total_viewers)
		lump += bonus
	var entry := {
		"title": "The Daily, %s" % season.daily if not season.daily.is_empty() else ("Season %d" % seasons_played if season.sweeps == 0 else "Season %d, sweeps %d" % [seasons_played, season.sweeps]),
		"format": season.format,
		"viewers": season.total_viewers,
		"episodes": mini(aired, season.episode_count()),
		"renewed": season.state == Season.State.RENEWED,
		"moments": season.moments,
		"rate": snappedf((season.total_viewers / 100000.0 * Network.RERUN_PER_100K + season.moments * Network.RERUN_PER_MOMENT) * float(format.get("royalties", 1.0)), 0.01),
	}
	royalties += lump
	trust += season.trust
	trust_total += season.trust
	plugs_pulled += season.plugs_pulled
	for name in season.spared:
		spared.push_front(name)
	if spared.size() > SPARED_KEPT:
		spared.resize(SPARED_KEPT)
	# Today's broadcast is the same for everyone: nobody comes back from it.
	if season.daily.is_empty():
		var gone := season.alumni_lost.duplicate()
		for saved: Dictionary in season.got_out:
			gone.append(str(saved["name"]))
		alumni = alumni.filter(func(saved: Dictionary) -> bool: return not gone.has(str(saved["name"])))
		for saved: Dictionary in season.got_out:
			alumni.push_front(saved)
		if alumni.size() > Content.ALUMNI_KEPT:
			alumni.resize(Content.ALUMNI_KEPT)
	if season.state == Season.State.RENEWED and format.has("no_deaths") and not endings.has("rebel"):
		endings.append("rebel")
	# The sweeps ladder: a renewal opens the level above.
	if season.state == Season.State.RENEWED and season.daily.is_empty():
		sweeps_cleared = maxi(sweeps_cleared, season.sweeps)
	_log_season(season, lump)
	catalogue.append(entry)
	catalogue.sort_custom(func(first: Dictionary, second: Dictionary) -> bool: return float(first["rate"]) > float(second["rate"]))
	if catalogue.size() > rerun_slots():
		catalogue.resize(rerun_slots())
	save()
	return {"royalties": lump, "trust": season.trust, "entry": entry, "kept": catalogue.has(entry), "daily_bonus": bonus}
