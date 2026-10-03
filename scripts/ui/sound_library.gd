extends RefCounted

## Which sound plays for which moment. A moment is a "cue" (CUES): a hit
## landing, a card played, the crowd when someone lands on 1 HP. Each cue
## has a pick: one sound out of the banks it can draw on. The picks here
## are the game's; a player can change theirs on the sound desk
## (scripts/ui/panels/sound_overlay.gd), which keeps them in the settings.
##
## A sound is named "<bank>/<name>": a file in that bank's folder, without
## its extension. In a bank with "families", the name is a family ("card-
## slide" for card-slide-1 to card-slide-8) and one of them plays at random.
## Two names are special: "synth/<cue>" is the sound SoundBoard synthesises
## for that cue, and "none" is silence.
##
## Loaded with `const SoundLibrary := preload(...)`: it has no class_name.

const ROOT := "res://assets/third_party/%s"
const EXTENSIONS: Array[String] = ["ogg", "wav", "mp3"]
const BANKS := {
	"interface": {"name": "INTERFACE", "folder": "kenney_interface_sounds"},
	"cards": {"name": "CARDS AND CHIPS", "folder": "kenney_casino_audio", "families": true},
	"impacts": {"name": "IMPACTS", "folder": "kenney_impact_sounds", "families": true},
	"jingles": {"name": "JINGLES", "folder": "kenney_music_jingles"},
	"voice": {"name": "ANNOUNCER", "folder": "kenney_voiceover_pack"},
	"reactions": {"name": "REACTIONS", "folder": "freesound"},
	"crowd": {"name": "CROWD", "folder": "bigsoundbank"},
	"more": {"name": "MORE CROWD", "folder": "opengameart"},
	"music": {"name": "MUSIC", "folder": "kevin_macleod"},
}
const GROUPS: Array[String] = ["THE DESK", "THE ROLL", "THE CROWD", "STINGS", "THE ANNOUNCER", "MUSIC"]
## Every cue: {group (an index into GROUPS), name, about (when it plays),
## banks (what it can be picked from), pick (the game's choice), db (how
## loud, against the rest), synth (whether SoundBoard can synthesise it)}.
## A music cue also has "from": the seconds of silence at the start of its
## track to skip, so the music is there the moment it is asked for.
## The picks are the developer's, made by ear on the sound desk (October
## 2, 2026). The db values were set by measuring each pick, not by ear: a hit is the
## loudest thing, stings and the announcer a little under it, the crowd
## under those, cards and clicks quiet, music quietest. A different pick
## for a cue may want a different db.
const CUES := {
	"click": {"group": 0, "name": "A button", "about": "Any button, and small things happening on the wall.", "banks": ["interface"], "pick": "interface/switch_002", "db": -6.0, "synth": true},
	"card_pick": {"group": 0, "name": "Picking up a card", "about": "Clicking a card that needs a target.", "banks": ["cards", "interface"], "pick": "cards/card-slide", "db": 0.0},
	"card_play": {"group": 0, "name": "Playing a card", "about": "The card goes down, before the reel spins.", "banks": ["cards", "interface"], "pick": "cards/card-place", "db": 3.0},
	"card_back": {"group": 0, "name": "Putting a card back", "about": "Right-click or Esc with a card in hand.", "banks": ["cards", "interface"], "pick": "cards/card-shove", "db": 0.0},
	"deal": {"group": 0, "name": "A new hand", "about": "The group walks into a room and cards are dealt.", "banks": ["cards", "interface"], "pick": "cards/card-fan", "db": -2.0},
	"buy": {"group": 0, "name": "Buying something", "about": "A card, a sponsor or a prop in the shop.", "banks": ["cards", "interface"], "pick": "cards/chips-stack", "db": 2.0},
	"upgrade": {"group": 0, "name": "Buying on the Network's trees", "about": "A node on any tree. Quieter: you may buy several in a row.", "banks": ["cards", "interface"], "pick": "cards/chips-stack", "db": -10.0},
	"tick": {"group": 1, "name": "The reel ticking", "about": "Each number the reel passes while it spins.", "banks": ["interface"], "pick": "interface/tick_002", "db": -11.0, "synth": true},
	"roll": {"group": 1, "name": "The drumroll", "about": "Under a roll that could kill someone.", "banks": ["crowd"], "pick": "crowd/drumroll_1_long", "db": 2.0, "synth": true},
	"hit": {"group": 1, "name": "A hit lands", "about": "Lower for a big hit, higher for a small one.", "banks": ["impacts"], "pick": "impacts/impactPlate_medium", "db": 6.0, "synth": true},
	"miss": {"group": 1, "name": "A miss", "about": "A dodge, a block, a faint, a plug pulled.", "banks": ["interface", "crowd", "reactions"], "pick": "interface/select_006", "db": -3.0, "synth": true},
	"heal": {"group": 1, "name": "A heal", "about": "A bandage, a medic, a room that heals.", "banks": ["interface"], "pick": "interface/confirmation_001", "db": -12.0, "synth": true},
	"gasp": {"group": 2, "name": "The gasp", "about": "Someone survives a hit that could have killed them. The sound the game is about.", "banks": ["reactions", "crowd", "more"], "pick": "reactions/gasp_crowd", "db": -5.0, "synth": true},
	"cheer": {"group": 2, "name": "A cheer", "about": "Someone is left at exactly 1 HP.", "banks": ["reactions", "crowd", "more"], "pick": "crowd/cheer_yeah_1", "db": -8.0},
	"applause": {"group": 2, "name": "Applause", "about": "The episode ends and the target is met.", "banks": ["reactions", "crowd", "more"], "pick": "crowd/applause_150_people", "db": -6.0},
	"crowd_death": {"group": 2, "name": "The crowd at a death", "about": "Someone dies on air.", "banks": ["reactions", "crowd", "more"], "pick": "reactions/gasp_crowd_shock", "db": -6.0},
	"boo": {"group": 2, "name": "The crowd when you are cancelled", "about": "The target is missed, or every other desk beat you.", "banks": ["reactions", "crowd", "more"], "pick": "reactions/boo", "db": -10.0},
	"fanfare": {"group": 3, "name": "Exactly 1 HP", "about": "The jackpot: a contestant left hanging by a thread.", "banks": ["jingles"], "pick": "jingles/jingles_SAX10", "db": 2.0, "synth": true},
	"death": {"group": 3, "name": "A death", "about": "A contestant dies.", "banks": ["jingles"], "pick": "jingles/jingles_SAX07", "db": 2.0, "synth": true},
	"target_met": {"group": 3, "name": "Target met", "about": "The ratings are in and the episode passed.", "banks": ["jingles"], "pick": "jingles/jingles_PIZZI02", "db": -4.0},
	"renewed": {"group": 3, "name": "Renewed", "about": "The season's last episode passes.", "banks": ["jingles"], "pick": "jingles/jingles_SAX02", "db": 3.0},
	"cancelled": {"group": 3, "name": "Cancelled", "about": "The show is cancelled.", "banks": ["jingles"], "pick": "jingles/jingles_SAX01", "db": 2.0},
	"combo": {"group": 3, "name": "A combo", "about": "A card cashes in on what an earlier one set up: Electric Slide, Cold Snap and the rest.", "banks": ["jingles", "interface"], "pick": "jingles/jingles_HIT05", "db": -2.0},
	"cut_in": {"group": 3, "name": "Another desk cuts in", "about": "A rival showrunner plays a hazard on your group.", "banks": ["jingles", "interface"], "pick": "jingles/jingles_NES03", "db": -6.0},
	"say_start": {"group": 4, "name": "An episode starts", "about": "The group walks into the Green Room.", "banks": ["voice"], "pick": "voice/female_ready", "db": -4.0},
	"say_finale": {"group": 4, "name": "The Finale Stage", "about": "The group walks into the last room.", "banks": ["voice"], "pick": "voice/female_final_round", "db": -4.0},
	"say_renewed": {"group": 4, "name": "Renewed", "about": "With the renewal sting.", "banks": ["voice"], "pick": "voice/female_congratulations", "db": -1.0},
	"say_cancelled": {"group": 4, "name": "Cancelled", "about": "With the cancellation sting.", "banks": ["voice"], "pick": "voice/female_game_over", "db": -4.0},
	"music_menu": {"group": 5, "name": "The title screen and the Network", "about": "Between seasons.", "banks": ["music"], "pick": "music/lobby_time", "db": -15.0, "music": true, "from": 1.2},
	"music_show": {"group": 5, "name": "During an episode", "about": "It drops while the reel holds its breath.", "banks": ["music"], "pick": "music/happy_happy_game_show", "db": -22.0, "music": true},
	"music_shop": {"group": 5, "name": "Between episodes", "about": "The ratings, the shop, backstage and the casting call.", "banks": ["music"], "pick": "music/local_forecast_elevator", "db": -8.0, "music": true, "from": 0.3},
}

## The names in each bank, read from its folder once.
static var _names := {}


## Every sound a cue can be picked from: silence, the synthesised one if
## there is one, and what is in its banks.
static func options(cue: String) -> Array[String]:
	var out: Array[String] = ["none"]
	var data: Dictionary = CUES[cue]
	if data.get("synth", false):
		out.append("synth/%s" % cue)
	for bank: String in data["banks"]:
		for sound_name: String in names(bank):
			out.append("%s/%s" % [bank, sound_name])
	return out


## The sounds in a bank, by name: files, or families of files.
static func names(bank: String) -> Array[String]:
	if _names.has(bank):
		return _names[bank]
	var found: Array[String] = []
	var families: bool = BANKS[bank].get("families", false)
	for file: String in ResourceLoader.list_directory(ROOT % str(BANKS[bank]["folder"])):
		if not EXTENSIONS.has(file.get_extension()):
			continue
		var sound_name := _family(file.get_basename()) if families else file.get_basename()
		if not found.has(sound_name):
			found.append(sound_name)
	found.sort()
	_names[bank] = found
	return found


## A file's family: its name without the number on the end.
static func _family(file_name: String) -> String:
	var cut := file_name.length()
	while cut > 0 and (file_name[cut - 1].is_valid_int() or file_name[cut - 1] == "-" or file_name[cut - 1] == "_"):
		cut -= 1
	return file_name.substr(0, cut) if cut > 0 else file_name


## The files a sound stands for: one, or every member of a family. Empty
## for silence, a synthesised sound, or a name that isn't there.
static func files(sound: String) -> Array[String]:
	var out: Array[String] = []
	var parts := sound.split("/", true, 1)
	if parts.size() < 2 or not BANKS.has(parts[0]):
		return out
	var folder := ROOT % str(BANKS[parts[0]]["folder"])
	var families: bool = BANKS[parts[0]].get("families", false)
	for file: String in ResourceLoader.list_directory(folder):
		if not EXTENSIONS.has(file.get_extension()):
			continue
		if (_family(file.get_basename()) if families else file.get_basename()) == parts[1]:
			out.append("%s/%s" % [folder, file])
	out.sort()
	return out


## Whether a sound can be played: silence, a synthesised cue, or a name
## with files behind it.
static func exists(sound: String) -> bool:
	return sound == "none" or sound.begins_with("synth/") or not files(sound).is_empty()


## A sound's name for a person: "Card slide (8)", "Synthesised", "Silence".
static func label(sound: String) -> String:
	if sound == "none":
		return "Silence"
	if sound.begins_with("synth/"):
		return "Synthesised (the old one)"
	var parts := sound.split("/", true, 1)
	var count := files(sound).size()
	var words := parts[1].replace("jingles_", "").replace("impact", "").replace("_", " ").replace("-", " ").strip_edges().capitalize()
	return "%s%s" % [words, "  (%d takes)" % count if count > 1 else ""]
