class_name ShowFlow
extends Node

## Runs the show on screen: the season's flow, each card played and each
## roll played out. It owns no layout. Whoever builds the screen (the flat
## screen in main.gd, the control room in scripts/room/) creates the panels,
## hands them over and calls start(). The rules live in scripts/game/.

signal episode_started
## A season has been started or picked up: the screen may lay itself out
## for its format (the One-Man Show's wall).
signal season_changed
signal episode_ended
## The group has walked into the next room.
signal room_entered
## Royalties, the Network or the back catalogue have changed.
signal profile_changed
## The contestants have taken the System's line for a moment.
signal hijacked
## The showrunner has pulled the plug: every feed drops for a moment.
signal plug_pulled
## Channel 13 has come on (true) or gone off (false). `title` is what it is
## showing.
signal channel_tuned(on: bool, title: String)
## An ending's note has been put away after play_ending walked you out: the
## screen puts you back in your chair.
signal ending_over

const SLOT_COUNT := 5
const MenuOverlay := preload("res://scripts/ui/panels/menu_overlay.gd")
const GameSettings := preload("res://scripts/ui/game_settings.gd")
const Tutor := preload("res://scripts/ui/orientation.gd")
const CoachOverlay := preload("res://scripts/ui/panels/coach_overlay.gd")
const FileOverlay := preload("res://scripts/ui/panels/file_overlay.gd")
## What a profile's `seen` holds once its first day is over, or was skipped.
const ORIENTATION_SEEN := "orientation"

## The folder the save slots are in (Profile.slot_path). Empty keeps the
## profile in memory only and skips the title screen (the tests).
static var save_dir := "user://saves"
## Where the one save lived before there were slots: it becomes slot 1.
static var legacy_save := "user://profile.json"
## Tests set this to make a run repeatable: every season's seed and every
## line the System picks then follow from it. 0 leaves both to chance.
static var test_seed := 0
## A new showrunner's first day (scripts/ui/orientation.gd) needs a save to
## remember it by. Tests have none, so they set this to see it.
static var force_orientation := false
## How long the reel spins, the extra when the roll could kill, the silent
## beat before that roll lands, the gap between contestants hit by one card,
## and the pause before a gasp. A click skips whatever is left.
const SPIN_SECONDS := 0.45
const RISK_SECONDS := 0.9
const HUSH_SECONDS := 0.45
const STAGGER_SECONDS := 0.14
const GASP_SECONDS := 0.45
## How long another desk's cut-in is announced before its reel spins.
const CUT_IN_SECONDS := 1.1
## How long the feed stays down after the plug is pulled.
const PLUG_SECONDS := 1.2

## What carries over between seasons: royalties, the Network, the reruns.
var profile: Profile
var season: Season
var episode: Episode

## The panels, set by the screen before start().
var programme: ProgrammePanel
var vitals: Array[VitalsPanel] = []
var ratings: RatingsPanel
var sponsors: SponsorPanel
## A DeskPanel or a Desk3D: anything with show_hand() and the card_pressed,
## card_hovered and next_pressed signals.
var desk: Node
var system: SystemLowerThird
var overlay: ResultsOverlay
var encounter: EncounterOverlay
var network: NetworkOverlay
var story: StoryOverlay
var handbook: HandbookOverlay
## The title screen and the pause menu.
var menu: MenuOverlay
## The producer's note on a new showrunner's first day. A screen without
## one has no first day.
var coach: CoachOverlay
var sound: SoundBoard
## How the screen plays an ending out before its note, called with the
## beat's "walk" and awaited: the control room gets you up from the desk.
## Left empty, the note just comes up.
var play_ending := Callable()
## What the One-Man Show's man remembered when the episode started, so its
## results can say what's new.
var _memories_before: Array = []
var _ending_before := false
## His file (FileOverlay), on screens that have one, and the control room's
## screen for the room next door (it has show_episode()), if it has one.
var file: Control
var next_door: Control

var _selected_card := -1
var _hovered_card := -1
## A roll is playing out: input waits, and a click skips to the result.
var _busy := false
## When the episode on the desk started, and when the page after the last
## one opened (Time.get_ticks_msec(), 0 for not yet): how long each takes to
## play goes into the season's log (Season.clock()).
var _episode_clock := 0
var _page_clock := 0
var _skip := false
## The System's pick of what to say about the events being shown.
var _line := ""
var _line_priority := 0
## What contestants did against the show in the events being shown, for
## the programme monitor's notice line.
var _notices := PackedStringArray()
## What the Network made of the season that has just ended.
var _season_report := {}
## The story beat on screen, waiting to be put away.
var _beat := {}
## How the stage draws the hits of the card being played (StageView.style_of).
var _style := "slash"
var _rng := RandomNumberGenerator.new()
## The first day being run on this episode, or null.
var _orientation: Tutor


## Wires the panels up and starts a season. Call once, after this node and
## every panel are in the tree.
func start() -> void:
	if test_seed != 0:
		_rng.seed = test_seed
	else:
		_rng.randomize()
	sound = SoundBoard.new()
	add_child(sound)
	programme.ticked.connect(func() -> void: sound.play("tick"))
	for slot in range(vitals.size()):
		vitals[slot].picked.connect(_on_contestant_picked.bind(slot))
	programme.stage.picked.connect(_on_contestant_picked)
	desk.connect("card_pressed", _on_card_pressed)
	desk.connect("card_hovered", _on_card_hovered)
	desk.connect("next_pressed", _on_next_pressed)
	overlay.next_episode.connect(func(picks: Array[Contestant]) -> void: _start_episode(true, picks))
	overlay.season_over.connect(func() -> void: _open_network(_season_report))
	encounter.chosen.connect(_on_encounter_chosen)
	network.start_season.connect(_new_season)
	network.start_daily.connect(_new_daily)
	network.resume_season.connect(_resume_season)
	network.abandon_season.connect(_abandon_season)
	story.closed.connect(_on_beat_closed)
	story.transmission_closed.connect(_on_channel_closed)
	network.channel_requested.connect(open_channel)
	network.history_requested.connect(func() -> void:
		if profile != null and not story.visible:
			story.show_history(profile))
	network.menu_requested.connect(_pause)
	# What a node puts in the room turns up as soon as it is bought.
	network.bought.connect(func(_node_id: String) -> void: profile_changed.emit())
	menu.slot_chosen.connect(_on_slot_chosen)
	menu.show_chosen.connect(_on_show_chosen)
	menu.title_requested.connect(_open_title)
	menu.handbook_requested.connect(func() -> void: handbook.toggle())
	menu.quit_requested.connect(_quit)
	if coach != null:
		coach.ok_pressed.connect(_on_coach_ok)
		coach.skip_pressed.connect(_end_orientation)
	GameSettings.load_settings()
	GameSettings.apply()
	if save_dir.is_empty():
		profile = Profile.new()
		_open_network({})
	else:
		Profile.adopt_legacy(legacy_save, save_dir)
		_open_title()


# --- The title screen and the pause menu ------------------------------------------

## The title screen: where the game opens, and where "save and go to the
## title screen" comes back to. Whatever was on screen is put away.
func _open_title() -> void:
	_save_where_we_are()
	# A lethal roll waiting on the kill switch airs: leaving mid-episode
	# replays the episode anyway.
	if encounter.visible and encounter.plug:
		encounter.plug_decided.emit(false)
	if story.visible and story.transmission:
		story.put_away()
	_skip = true
	_selected_card = -1
	# A first day left halfway starts again from the top.
	_orientation = null
	_coach()
	for panel: Control in [overlay, encounter, network, story, handbook]:
		panel.visible = false
	menu.show_title(save_dir, GameSettings.last_slot)
	sound.music("music_menu")
	sound.hush(false)


## The player picked a save slot: load it (an empty one is a new game) and
## go to its Network.
func _on_slot_chosen(slot: int) -> void:
	GameSettings.last_slot = slot
	GameSettings.save_settings()
	profile = Profile.load_from(Profile.slot_path(save_dir, slot)) if not save_dir.is_empty() else Profile.new()
	season = null
	episode = null
	menu.visible = false
	# A brand new showrunner picks a show and is on air before they have
	# seen the Network. A first day left halfway starts again from the top.
	if profile.seasons_played == 0 and _first_day_due() and _solo_first_day_due():
		match str(profile.season_in_progress.get("format", "")):
			"":
				menu.ask_show()
			Content.Solo.FORMAT:
				_begin_solo_first_day()
			_:
				_begin_first_day()
	else:
		_open_network({})


## A new game's show was picked: its first day.
func _on_show_chosen(format_id: String) -> void:
	if format_id == Content.Solo.FORMAT:
		_begin_solo_first_day()
	else:
		_begin_first_day()


## Opens the pause menu, saying what leaving now would cost.
func _pause() -> void:
	if menu.visible or profile == null:
		return
	menu.show_pause("Leaving now restarts this episode from its casting call." if _mid_episode() else "")


## Whether an episode is being played right now (as against the Network,
## the shop, backstage or a casting call).
func _mid_episode() -> bool:
	return episode != null and season != null and season.state == Season.State.PLAYING and not network.visible and not overlay.visible


func _quit() -> void:
	_save_where_we_are()
	get_tree().quit()


## Saves the profile. Between episodes that includes the season as it
## stands, so what was bought in the shop isn't lost; mid-episode the save
## made when the episode started is left alone.
func _save_where_we_are() -> void:
	if profile == null:
		return
	if season != null and season.state == Season.State.PLAYING and overlay.visible and not network.visible:
		profile.season_in_progress = season.to_dict()
	profile.save()


# --- Flow ----------------------------------------------------------------------

## The Network: where the game opens and where every season ends. `report`
## is what Profile.add_season returned for a season just finished, or {}.
func _open_network(report: Dictionary) -> void:
	overlay.visible = false
	overlay.producer_notes = {}
	encounter.visible = false
	var idle := profile.collect(int(Time.get_unix_time_from_system()))
	network.show_network(profile, {"idle": idle, "season": report})
	sound.music("music_menu")
	sound.hush(false)
	profile_changed.emit()
	_show_next_beat()


## Shows the next story beat that has come due, if there is one. An ending
## is played out first, if the screen has a way to: the Network goes away
## and a click skips it.
func _show_next_beat() -> void:
	_beat = Story.next_beat(profile)
	if _beat.is_empty():
		return
	if _beat.has("walk") and play_ending.is_valid():
		network.visible = false
		_busy = true
		_skip = false
		await play_ending.call(str(_beat["walk"]))
		_busy = false
		_skip = false
		# Gone to the title screen meanwhile: the note waits for next time.
		if menu.visible and menu.title:
			return
	story.show_beat(_beat)


## Whether the player has clicked to skip what is playing out.
func skipping() -> bool:
	return _skip


func _on_beat_closed() -> void:
	if _beat.is_empty():
		return
	if _beat.has("walk") and play_ending.is_valid():
		network.visible = true
		ending_over.emit()
	Story.settle(_beat, profile)
	network.refresh()
	profile_changed.emit()
	_show_next_beat()


## Tunes to Channel 13: the next transmission the contestants have left,
## or with nothing new, the ledger of the people you sent home alive.
## Returns whether there is a Channel 13 to tune to yet.
func open_channel() -> bool:
	if profile == null or not Story.channel_open(profile) or story.visible:
		return false
	var item := Story.next_transmission(profile)
	var title := "STILL BREATHING"
	if item.is_empty():
		story.show_ledger(profile)
	else:
		Story.watch(item, profile)
		var found := Story.channel_progress(profile)
		story.show_transmission(item, found.x, found.y)
		title = str(item["title"])
		profile_changed.emit()
	sound.play("gasp", 1.6)
	channel_tuned.emit(true, title)
	return true


## Channel 13 is put away. On the Network, whatever it changed (trust, and
## the story beats that go by it) shows at once.
func _on_channel_closed() -> void:
	channel_tuned.emit(false, "")
	if network.visible:
		network.refresh()
		_show_next_beat()


## A season opens on its first casting call; the episode starts once the
## player has picked their group.
func _new_season(format_id: String, deck_id := "house", sweeps := 0) -> void:
	# Each show teaches itself the first time it's made.
	if format_id == Content.Solo.FORMAT and _solo_first_day_due():
		_begin_solo_first_day()
		return
	if format_id == "standard" and _first_day_due():
		_begin_first_day()
		return
	network.visible = false
	season = Season.new(0 if test_seed == 0 else maxi(1, _rng.randi()), profile, format_id, deck_id)
	season.apply_sweeps(mini(sweeps, profile.sweeps_open()) if profile != null else 0)
	season_changed.emit()
	var greeting := Story.system_line(profile, _rng)
	system.say(greeting if not greeting.is_empty() else SystemVoice.line("season_start", [], _rng))
	if season.departments.is_empty():
		overlay.show_casting(season)
	else:
		overlay.show_departments(season)


## Today's broadcast: the season everyone gets today.
func _new_daily() -> void:
	network.visible = false
	season = Season.daily_season(today())
	season_changed.emit()
	system.say("Today's broadcast. Same contestants for every showrunner in the building. Try to be the one they talk about.")
	overlay.show_casting(season)


## Today's date, as the daily season knows it ("2026-10-01").
static func today() -> String:
	return Time.get_date_string_from_system()


## Picks up the season that was left between episodes, at its casting call.
func _resume_season() -> void:
	network.visible = false
	season = Season.from_dict(profile.season_in_progress, profile)
	season_changed.emit()
	system.say("Where were we. Episode %d. The contestants were hoping you'd forgotten." % (season.episode_index + 1))
	overlay.show_between(season, Story.shop_note(profile, season, _rng) if season.shop_pending else "")
	sound.music("music_shop")


## Gives up the season that was left between episodes: it is filed with
## the Network as cancelled, for whatever it had earned.
func _abandon_season() -> void:
	var abandoned := Season.from_dict(profile.season_in_progress, profile)
	abandoned.state = Season.State.CANCELLED
	_open_network(profile.add_season(abandoned))


## Starts the next episode with `picks` from the casting call (or, with
## none, whoever is first in line). The season is saved first, so closing
## the game mid-episode costs that episode and no more.
func _start_episode(announce := true, picks: Array[Contestant] = []) -> void:
	# The show's music is there the moment the episode is.
	sound.music("music_show")
	profile.season_in_progress = season.to_dict()
	profile.save()
	# A new showrunner's first episode is their first day: their producer
	# talks them through it.
	_orientation = null
	if season.first_day and season.episode_index == 0 and _first_day_due():
		_orientation = Tutor.new()
	elif season.solo_first_day and season.episode_index == 0 and _solo_first_day_due():
		_orientation = Tutor.new(true)
	overlay.producer_notes = {}
	if _page_clock > 0:
		season.clock("page_seconds", (Time.get_ticks_msec() - _page_clock) / 1000.0)
	_page_clock = 0
	_episode_clock = Time.get_ticks_msec()
	episode = season.begin_episode(picks)
	_selected_card = -1
	_hovered_card = -1
	overlay.visible = false
	encounter.visible = false
	if _orientation != null:
		system.say("A new showrunner at Desk 03. Dot will hold your hand. I will be watching the numbers.")
	elif not episode.order.is_empty():
		var order := episode.order_data()
		system.say("%s: %s. %s" % ["The season finale" if episode.is_finale_rule() else "Executive order", str(order["name"]).capitalize(), order["text"]])
	elif not episode.themes.is_empty():
		var named := episode.themes_data().map(func(theme: Dictionary) -> String: return str(theme["name"]).capitalize())
		system.say("Tonight: %s. %s already watching. Don't waste them." % [" and ".join(named), LiveBadge.format_count(episode.head_start)])
	elif announce:
		system.say(SystemVoice.line("episode_start", [season.episode_index + 1, LiveBadge.format_count(season.target())], _rng))
	programme.idle(episode)
	programme.stage.show_episode(episode)
	ratings.set_viewers(int(episode.results()["total"]), season.target(), false)
	_refresh()
	sound.play("deal")
	sound.play("say_start")
	_memories_before = (season.solo_record.get("memories", []) as Array).duplicate()
	_ending_before = season.solo_record.has("ending")
	_say_intent()
	episode_started.emit()


## In the One-Man Show, he says what he means to do as a room opens.
func _say_intent() -> void:
	if episode != null and episode.solo and episode.him() != null and episode.him().is_alive() and not episode.has_quirk("mute"):
		# You can't read him: he mutters.
		programme.stage.say(0, "Mm." if not episode.hunch.is_empty() else str(Content.Solo.INTENT_LINES.get(episode.intent, "")))


func _on_card_pressed(hand_index: int) -> void:
	if _busy or episode == null:
		return
	if _coach_holds() and episode.hand[hand_index] != _orientation.card():
		return
	if _selected_card == hand_index:
		_selected_card = -1
		sound.play("card_back")
		_refresh()
		return
	var data := episode.card(hand_index)
	if not episode.playable(hand_index):
		return
	if str(data["target"]) == "one" and episode.solo:
		# One man: there's nobody else to aim it at.
		if episode.can_play(hand_index, 0):
			_play(hand_index, 0)
	elif str(data["target"]) == "one":
		_selected_card = hand_index
		sound.play("card_pick")
		_refresh()
	else:
		_play(hand_index, -1)


func _on_card_hovered(hand_index: int) -> void:
	_hovered_card = hand_index
	if not _busy and episode != null:
		_refresh_previews()


func _on_contestant_picked(slot: int) -> void:
	# One man: a card needs no aiming, so clicking him opens his file.
	if episode != null and episode.solo and not _busy:
		open_file()
		return
	if _coach_holds() and not _orientation.slots(episode).has(slot):
		return
	if not _busy and episode != null and _selected_card >= 0 and episode.can_play(_selected_card, slot):
		_play(_selected_card, slot)


## Opens his file, in the One-Man Show. Returns whether it opened.
func open_file() -> bool:
	if file == null or season == null or not season.is_solo():
		return false
	if not file.is_connected("dressed", _on_dressed):
		file.connect("dressed", _on_dressed)
	file.call("open", season, episode)
	sound.play("click")
	return true


## He has changed clothes in his file: the stage shows him as he is now.
func _on_dressed() -> void:
	if episode != null and _mid_episode():
		programme.stage.recast(episode)
		_refresh()


## The button that moves the show on: out of the last room it wraps the
## episode; otherwise the group heads for the next room, by way of whatever
## is waiting in the corridor.
func _on_next_pressed() -> void:
	if _busy or episode == null or encounter.visible:
		return
	if _coach_holds():
		if _orientation.wants() != "next":
			return
		_orientation.advance()
	_selected_card = -1
	# The room does what it said it would as the group leaves it.
	if episode.threat_waiting():
		await _land_threat()
		if episode == null:
			return
		_refresh()
	if episode.is_last_room():
		_wrap_episode()
		return
	if not episode.pending_encounter().is_empty():
		_refresh()
		programme.stage.show_encounter(episode.pending_encounter())
		programme.corridor(str(episode.encounter_story()["name"]))
		encounter.show_encounter(episode)
		_coach()
		if episode.encounter_subject() != null:
			system.say(SystemVoice.line("showdown", [episode.encounter_subject().display_name], _rng))
			programme.stage.stare(2.5)
		sound.play("click")
		return
	_enter_next_room()


## Plays out the room's threat as the group leaves it, like a hit.
func _land_threat() -> void:
	var title := str(episode.threat["name"])
	_busy = true
	_skip = false
	_style = "slash"
	_refresh_desk()
	sound.play("click")
	var events := episode.leave_room()
	programme.stage.recast(episode)
	await _land(events, title)
	await _wait(0.5)
	_busy = false


## The player answered the corridor's encounter: show what it did, then
## carry on into the room.
func _on_encounter_chosen(option: int) -> void:
	var label := str(episode.encounter_options()[option]["label"])
	var events := episode.resolve_encounter(option)
	if _orientation != null and not _orientation.done() and _orientation.where() == "corridor":
		_orientation.advance()
	encounter.visible = false
	_busy = true
	_skip = false
	_style = "slash"
	_refresh_desk()
	events = await _offer_plug(events)
	programme.stage.recast(episode)
	await _land(events, label)
	await _wait(1.0)
	_busy = false
	programme.stage.show_encounter("")
	_enter_next_room()


func _enter_next_room() -> void:
	var events := episode.next_room(true)
	programme.idle(episode)
	programme.stage.enter_room(episode)
	sound.play("deal")
	if episode.is_last_room():
		sound.play("say_finale")
	_style = "slash"
	_begin_line()
	for event in events:
		_show_event(event)
	if not _say_line():
		system.say(SystemVoice.line("room", [], _rng))
	_refresh()
	_say_intent()
	room_entered.emit()
	# In the third room, once they have it, the contestants take the line.
	var taken := Story.hijack_line(profile, _rng) if episode.room == 2 else ""
	if not taken.is_empty():
		system.hijack(taken, "CH 13")
		programme.stage.stare(3.0)
		hijacked.emit()
	if episode.cut_in_pending():
		_cut_in()


## Another desk plays a hazard on one of your contestants: the reel spins
## on a roll you didn't choose.
func _cut_in() -> void:
	var preview := episode.cut_in_preview()
	var target: Contestant = preview["target"]
	var data: Dictionary = Content.card(str(preview["card"]))
	var desk := "%02d" % int(preview["desk"])
	var risk := float(preview["risk"])
	var values: Array[int] = []
	values.assign(preview["values"])
	var slots: Array[int] = [episode.contestants.find(target)]
	_busy = true
	_skip = false
	_style = StageView.style_of(str(preview["card"]))
	_refresh_desk()
	system.say(SystemVoice.line("cutin", [desk], _rng))
	programme.stage.shout("DESK %s CUTS IN" % desk)
	sound.play("cut_in")
	await _wait(CUT_IN_SECONDS)
	programme.stage.cue_hazard(str(preview["card"]), slots)
	programme.stage.brace(slots)
	if programme.stage.has_hazard():
		await _wait(StageView.StageHazards.ARRIVE_SECONDS)
	var seconds := SPIN_SECONDS + (RISK_SECONDS if risk > 0.0 else 0.0)
	programme.spin("DESK %s  ▶  %s  ▶  %s" % [desk, str(data["name"]).to_upper(), target.display_name.to_upper()], values, risk, seconds)
	if risk > 0.0:
		sound.start_roll()
	await _wait(seconds)
	sound.stop_roll()
	if risk > 0.0:
		programme.hush()
		await _wait(HUSH_SECONDS)
	slots.clear()
	programme.stage.brace(slots)
	var events := await _offer_plug(episode.resolve_cut_in())
	programme.stage.strike_hazard()
	await _land(events, "DESK %s" % desk)
	_busy = false
	_refresh()


func _wrap_episode() -> void:
	# Getting through the episode is the end of the first day. Dot has a word
	# on the pages that follow, and that is the last of her.
	var first_day := _orientation != null
	var notes: Dictionary = _orientation.notes if first_day else {}
	if first_day:
		_finish_orientation()
		_coach()
	var results := season.end_episode()
	if _episode_clock > 0:
		season.clock("seconds", (Time.get_ticks_msec() - _episode_clock) / 1000.0)
	_episode_clock = 0
	_page_clock = Time.get_ticks_msec()
	overlay.producer_notes = notes
	var total := int(results["total"])
	match season.state:
		Season.State.CANCELLED:
			system.say(SystemVoice.line("cancelled", [LiveBadge.format_count(total)], _rng))
			sound.play("cancelled")
			sound.play("boo")
			sound.play("say_cancelled")
		Season.State.RENEWED:
			system.say(SystemVoice.line("renewed", [], _rng))
			sound.play("renewed")
			sound.play("applause")
			sound.play("say_renewed")
		_:
			system.say(SystemVoice.line("passed", [LiveBadge.format_count(total)], _rng))
			sound.play("target_met")
			sound.play("applause")
			for contestant in season.group:
				if contestant.is_alive() and contestant.fame == Content.STAR_FAME:
					system.say(SystemVoice.line("star", [contestant.display_name], _rng))
			if not (results["tier"] as Dictionary).is_empty():
				sound.play("cheer")
	# A finished season is filed with the Network at once, so quitting on the
	# results screen can't lose it.
	_season_report = profile.add_season(season) if season.state != Season.State.PLAYING else {}
	if not _season_report.is_empty():
		_season_report["show_trust"] = profile.owns(Network.RESISTANCE_ROOT)
	else:
		# An episode that has aired stays aired: the season is saved here, in
		# its shop, so closing the game now doesn't play the episode again.
		profile.season_in_progress = season.to_dict()
		profile.save()
	# On a first day the producer does the talking: the shop's note waits.
	var receipt := Story.shop_note(profile, season, _rng) if not first_day else ""
	# In the One-Man Show, what he remembers now that he didn't this morning.
	for memory: String in season.solo_record.get("memories", []):
		if not _memories_before.has(memory):
			var data: Dictionary = Content.Solo.MEMORIES[memory]
			receipt = ("HE REMEMBERS: %s.  %s" % [data["name"], data["text"]]) + ("\n\n" + receipt if not receipt.is_empty() else "")
	if season.is_solo():
		# His story has ended tonight.
		var ended := str(season.solo_record.get("ending", ""))
		if not ended.is_empty() and not _ending_before:
			var data: Dictionary = Content.Solo.ENDINGS[ended]
			receipt = ("%s.  %s" % [data["title"], str(data["text"]) % int(Content.Solo.who(season.solo_record)["number"])]) + ("\n\n" + receipt if not receipt.is_empty() else "")
		for quirk_id in season.quirks_new:
			var quirk: Dictionary = Content.Solo.QUIRKS[quirk_id]
			receipt = ("NEW QUIRK: %s.  %s" % [quirk["name"], quirk["text"]]) + ("\n\n" + receipt if not receipt.is_empty() else "")
		if not season.quirks_lost.is_empty():
			var gone := PackedStringArray()
			for quirk_id in season.quirks_lost:
				gone.append(str(Content.Solo.QUIRKS[quirk_id]["name"]).capitalize())
			receipt = ("The vat kept some of him and not the rest. Gone with the old body: %s." % ", ".join(gone)) + ("\n\n" + receipt if not receipt.is_empty() else "")
	overlay.show_results(season, results, _season_report, receipt)
	sound.music("music_shop")
	if not _season_report.is_empty():
		profile_changed.emit()
	episode_ended.emit()


func _input(event: InputEvent) -> void:
	if _busy and event is InputEventMouseButton and event.pressed:
		_skip = true


func _unhandled_input(event: InputEvent) -> void:
	# Input can arrive before the screen has handed its panels over.
	if handbook == null:
		return
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and (key.keycode == KEY_H or (key.keycode == KEY_ESCAPE and handbook.visible)):
		handbook.toggle()
		get_viewport().set_input_as_handled()
		return
	var escape := key != null and key.pressed and not key.echo and key.keycode == KEY_ESCAPE
	if escape and file != null and file.visible:
		file.call("close")
		get_viewport().set_input_as_handled()
		return
	var cancel: bool = escape or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT)
	# Esc backs out of one thing at a time: the pause menu, a page of the
	# title screen, a card in hand, and with nothing to back out of it
	# opens the pause menu.
	if escape and menu.visible:
		if not menu.back() and not menu.title:
			menu.visible = false
		get_viewport().set_input_as_handled()
	elif cancel and _selected_card >= 0 and not _busy and _mid_episode():
		_selected_card = -1
		sound.play("card_back")
		_refresh()
	elif escape:
		_pause()
		get_viewport().set_input_as_handled()


# --- The roll ----------------------------------------------------------------------

## Plays a card. The rules resolve at once; the screen then plays the result
## out: the reel spins, holds its breath if someone could die, and lands.
func _play(hand_index: int, target: int) -> void:
	var card_id := episode.hand[hand_index]
	var data: Dictionary = Content.card(card_id)
	var hit: Array[Contestant] = []
	match str(data["target"]):
		"one":
			hit.append(episode.contestants[target])
		"all":
			hit = episode.standing()
	var values: Array[int] = []
	var slots: Array[int] = []
	var risk := 0.0
	_style = StageView.style_of(card_id)
	for contestant in hit:
		slots.append(episode.contestants.find(contestant))
		risk = maxf(risk, episode.kill_chance(card_id, contestant))
		for outcome in episode.hit_outcomes(card_id, contestant):
			if not values.has(int(outcome["damage"])):
				values.append(int(outcome["damage"]))
	var events := episode.play(hand_index, target)
	# The orientation asked for this card: it moves on while the roll plays.
	if _coach_holds() and _orientation.wants() == "play" and _orientation.card() == card_id:
		_orientation.advance(target)
	sound.play("card_play")
	_selected_card = -1
	_hovered_card = -1
	_busy = true
	_skip = false
	_refresh_desk()
	_refresh_previews()
	if not values.is_empty():
		# The thing the card names turns up first, and waits through the spin.
		programme.stage.cue_hazard(card_id, slots)
		programme.stage.brace(slots)
		if programme.stage.has_hazard():
			await _wait(StageView.StageHazards.ARRIVE_SECONDS)
		var seconds := SPIN_SECONDS + (RISK_SECONDS if risk > 0.0 else 0.0)
		programme.spin("%s  ▶  %s" % [str(data["name"]).to_upper(), hit[0].display_name.to_upper() if hit.size() == 1 else "EVERYONE"], values, risk, seconds)
		if risk > 0.0:
			sound.start_roll()
		await _wait(seconds)
		sound.stop_roll()
		if risk > 0.0:
			programme.hush()
			await _wait(HUSH_SECONDS)
	slots.clear()
	programme.stage.brace(slots)
	events = await _offer_plug(events)
	programme.stage.strike_hazard()
	await _land(events, str(data["name"]).to_upper())
	_busy = false
	_refresh()


## A hit is about to kill someone and the kill switch is in reach: the roll
## stops on the lethal number and the player decides whether it airs.
## Returns the events to show: as they were, or with the death taken out.
func _offer_plug(events: Array[Dictionary]) -> Array[Dictionary]:
	var victim := episode.plug_victim()
	if victim == null:
		return events
	var slots: Array[int] = [episode.contestants.find(victim)]
	programme.land("LETHAL", "%s IS ABOUT TO DIE ON AIR" % victim.display_name.to_upper(), BroadcastTheme.DANGER)
	programme.stage.brace(slots)
	system.say(SystemVoice.line("lethal", [victim.display_name], _rng))
	sound.play("gasp")
	encounter.show_plug(episode, victim)
	var pull: bool = await encounter.plug_decided
	encounter.visible = false
	slots.clear()
	programme.stage.brace(slots)
	# The click that answered also asked to skip what was playing.
	_skip = false
	if not pull:
		episode.let_it_air()
		return events
	var cut := episode.pull_plug(events)
	# The power is off: whatever was about to land never does.
	programme.stage.cue_hazard("", [])
	plug_pulled.emit()
	programme.land("PLEASE STAND BY", "TECHNICAL DIFFICULTIES", BroadcastTheme.MUTED)
	sound.play("miss")
	await _wait(PLUG_SECONDS)
	return cut


## Shows a play's events in order: the result on the programme monitor, then
## each contestant's monitor in turn, with a pause before a gasp.
func _land(events: Array[Dictionary], card_name: String) -> void:
	var headline := _headline(events, card_name)
	programme.land(str(headline["text"]), str(headline["detail"]), headline["color"])
	_begin_line()
	var last: Contestant = null
	for event in events:
		var who: Contestant = event["who"]
		if who != null and last != null and who != last:
			await _wait(STAGGER_SECONDS)
		if str(event["kind"]) == "gasp":
			await _wait(GASP_SECONDS)
			programme.set_detail("GASP!  SURVIVED %d%%  ·  PAYS +%d%%" % [int(event["amount"]), roundi(int(event["amount"]) * episode.gasp_rate())], BroadcastTheme.GOLD)
		_show_event(event)
		if who != null:
			last = who
			var slot := episode.contestants.find(who)
			vitals[slot].show_contestant(who, episode, true)
			programme.stage.sync(slot)
	ratings.set_viewers(int(episode.results()["total"]), season.target())
	_say_line()
	await _wait(VitalsPanel.DRAIN_SECONDS + 0.05)


## What the programme monitor says a play did: {text, detail, color}.
func _headline(events: Array[Dictionary], card_name: String) -> Dictionary:
	var hits := 0
	var deaths := 0
	var damage := 0
	var healed := 0
	var first: Contestant = null
	var other := ""
	for event in events:
		var who: Contestant = event["who"]
		match str(event["kind"]):
			"hit":
				hits += 1
				damage += int(event["amount"])
				if first == null:
					first = who
			"death":
				deaths += 1
			"heal":
				healed += int(event["amount"])
			"dodge":
				other = "MISS"
				card_name = str(event["text"]).to_upper()
			"blocked":
				other = "BLOCKED"
				card_name = str(event["text"]).to_upper()
			"plug":
				other = "PLUG PULLED"
				card_name = "%s IS SPARED  ·  DEAD AIR" % who.display_name.to_upper()
	if hits == 1:
		var detail := "%s DIED ON AIR" % first.display_name.to_upper() if deaths > 0 else "%s  ·  %d HP LEFT" % [first.display_name.to_upper(), first.hp]
		return {"text": "-%d" % damage, "detail": detail, "color": BroadcastTheme.DANGER if deaths > 0 or first.hp > 1 else BroadcastTheme.GOLD}
	if hits > 1:
		return {"text": "-%d" % damage, "detail": "%d HIT%s" % [hits, "  ·  %d DEAD" % deaths if deaths > 0 else ""], "color": BroadcastTheme.DANGER}
	if healed > 0:
		return {"text": "+%d" % healed, "detail": "PATCHED UP", "color": BroadcastTheme.SAFE}
	if not other.is_empty():
		return {"text": other, "detail": card_name, "color": BroadcastTheme.MUTED}
	return {"text": card_name, "detail": str(events[0]["text"]) if not events.is_empty() else "", "color": BroadcastTheme.GOLD}


## Waits `seconds`, or until the player clicks to skip.
func _wait(seconds: float) -> void:
	var left := seconds
	while left > 0.0 and not _skip:
		await get_tree().process_frame
		left -= get_process_delta_time()


func _begin_line() -> void:
	_line = ""
	_line_priority = 0
	_notices.clear()


## Says the line the events earned. Returns whether there was one.
func _say_line() -> bool:
	if not _notices.is_empty():
		programme.notice("  ·  ".join(_notices).to_upper())
	if _line.is_empty():
		return false
	system.say(_line)
	return true


func _offer_line(priority: int, kind: String, args: Array = []) -> void:
	if priority > _line_priority:
		_line = SystemVoice.line(kind, args, _rng)
		_line_priority = priority


## Puts one event on screen: a flash on the contestant's monitor, a sound,
## and a line the System might say about it.
func _show_event(event: Dictionary) -> void:
	var who: Contestant = event["who"]
	var slot := episode.contestants.find(who) if who != null else -1
	programme.stage.react(slot, str(event["kind"]), int(event["amount"]), str(event["text"]), _style)
	match str(event["kind"]):
		"hit":
			_flash(slot, "-%d" % int(event["amount"]), BroadcastTheme.DANGER)
			sound.play("hit", clampf(1.25 - int(event["amount"]) * 0.05, 0.7, 1.25))
			if who.hp == 1:
				sound.play("fanfare")
				sound.play("cheer")
				_offer_line(4, "one_hp", [who.display_name])
			elif who.is_alive() and float(who.hp) / who.max_hp <= 0.15:
				_offer_line(1, "low", [who.display_name])
		"heal":
			_flash(slot, "+%d" % int(event["amount"]), BroadcastTheme.SAFE)
			sound.play("heal")
			_offer_line(1, "heal")
		"dodge":
			_flash(slot, "MISS", BroadcastTheme.MUTED)
			sound.play("miss")
			_offer_line(1, "dodge")
		"blocked":
			_flash(slot, "BLOCKED", BroadcastTheme.CYAN)
			sound.play("miss")
		"saved":
			_flash(slot, "SAVED!", BroadcastTheme.GOLD)
			sponsors.pulse("ogre")
		"legend":
			_flash(slot, "LEGEND!", BroadcastTheme.GOLD)
			sound.play("cheer")
		"buzz":
			_flash(slot, "BUZZ +%d%%" % int(event["amount"]), BroadcastTheme.MAGENTA)
			sound.play("cheer", 1.15)
		"gasp":
			_flash(slot, "GASP!", BroadcastTheme.GOLD)
			sound.play("gasp")
			_offer_line(3, "gasp", [who.display_name])
		"death":
			_flash(slot, "DEAD", BroadcastTheme.DANGER)
			sound.play("death")
			sound.play("crowd_death")
			_offer_line(5, "death", [who.display_name])
		"bleed":
			_flash(slot, "BLEEDS -%d" % int(event["amount"]), BroadcastTheme.DANGER)
			sound.play("hit", 1.3)
			if who.hp == 1:
				_offer_line(4, "one_hp", [who.display_name])
		"status":
			_flash(slot, str(event["text"]), BroadcastTheme.CYAN)
			sound.play("click")
		"revived":
			_flash(slot, "BACK!", BroadcastTheme.GOLD)
			sound.play("fanfare")
			sound.play("cheer")
			if _line_priority < 5:
				_line = "%s is back. I never doubted it. Legal had the other paperwork ready, that's all." % who.display_name
				_line_priority = 5
		"closeup":
			_flash(slot, "CLOSE-UP", BroadcastTheme.GOLD)
			_notices.append(str(event["text"]))
		"faint":
			_flash(slot, "FAINTED", BroadcastTheme.CYAN)
			sound.play("miss")
			_offer_line(2, "faint", [who.display_name])
		"bonus":
			sound.play("click")
			if str(event["text"]).begins_with("Cliffhanger Cola"):
				sponsors.pulse("cola")
			elif str(event["text"]).begins_with("Good Cop"):
				sponsors.pulse("goodcop")
		"draw":
			if str(event["text"]).begins_with("Measure Twice"):
				sponsors.pulse("ruler")
		"joined":
			_flash(slot, "JOINED", BroadcastTheme.SAFE)
			sound.play("heal")
		"rally":
			_flash(slot, "RALLY", BroadcastTheme.SAFE)
			sound.play("heal")
			_notices.append(str(event["text"]))
			_offer_line(2, "shield", [event["text"]])
		"camera":
			_flash(slot, "NO SIGNAL", BroadcastTheme.MUTED)
			sound.play("miss")
			_notices.append(str(event["text"]))
			_offer_line(2, "sabotage", [event["text"]])
		"sabotage":
			sound.play("miss")
			_notices.append(str(event["text"]))
			_offer_line(2, "sabotage", [event["text"]])
		"sulk":
			_flash(slot, "SULKING", BroadcastTheme.MAGENTA.lightened(0.25))
			sound.play("click")
			_notices.append(str(event["text"]))
		"incite":
			_flash(slot, "STIRRING", BroadcastTheme.MAGENTA)
			sound.play("miss")
			_notices.append(str(event["text"]))
			_offer_line(2, "sabotage", [event["text"]])
		"shield":
			_flash(slot, "SHIELDED", BroadcastTheme.CYAN)
			_notices.append(str(event["text"]))
			_offer_line(2, "shield", [event["text"]])
		"segment":
			_flash(slot, "AD BREAK", BroadcastTheme.GOLD)
			sound.play("click")
			_notices.append(str(event["text"]))
			_offer_line(2, "segment", [who.display_name])
		"run":
			_flash(slot, "RUNNING", BroadcastTheme.MAGENTA)
			sound.play("miss")
			_notices.append(str(event["text"]))
			_offer_line(3, "run", [who.display_name])
		"escaped":
			_flash(slot, "ESCAPED", BroadcastTheme.MAGENTA)
			sound.play("miss")
			_notices.append(str(event["text"]))
			_offer_line(4, "escaped", [who.display_name])
		"cutin":
			_notices.append(str(event["text"]))
		"plug":
			_flash(slot, "OFF AIR", BroadcastTheme.MUTED)
			_notices.append(str(event["text"]))
			_offer_line(5, "plug", [who.display_name])
		"unrest":
			_notices.append(str(event["text"]))
			_offer_line(1, "unrest")
		"mutiny":
			programme.stage.shout("MUTINY")
			sponsors.pulse("ppv")
			sound.play("death")
			_notices.append(str(event["text"]))
			_offer_line(5, "mutiny")
		# The One-Man Show's.
		"nerve":
			var amount := int(event["amount"])
			_flash(slot, "%s%d NERVE" % ["+" if amount > 0 else "", amount], BroadcastTheme.MAGENTA.lightened(0.3) if amount < 0 else BroadcastTheme.SAFE)
			sound.play("gasp" if amount <= -2 else ("heal" if amount > 0 else "click"))
			if amount < 0 and who.nerve == 1:
				_offer_line(4, "one_hp", [who.display_name])
		"panic":
			_flash(slot, "PANIC", BroadcastTheme.MAGENTA)
			programme.stage.shout(str(event["text"]).get_slice(":", 0))
			sound.play("gasp")
			sound.play("boo")
			_notices.append(str(event["text"]))
		"will":
			_flash(slot, str(event["text"]).get_slice(": ", 1) if str(event["text"]).contains(": ") else str(event["text"]), BroadcastTheme.CYAN)
			sound.play("click")
			if not str(event["text"]).begins_with("TRUST"):
				_notices.append(str(event["text"]))
		"memory":
			_flash(slot, "HE REMEMBERS", BroadcastTheme.GOLD)
			programme.stage.shout(str(event["text"]))
			sound.play("fanfare")
			_notices.append(str(event["text"]))
		"rise":
			_flash(slot, "HE RISES", BroadcastTheme.GOLD)
			programme.stage.shout(str(event["text"]).get_slice(":", 0))
			sound.play("fanfare")
			sound.play("cheer")
			_notices.append(str(event["text"]))
		"quirk":
			_flash(slot, str(event["text"]).trim_prefix("NEW QUIRK: "), BroadcastTheme.SAFE if int(event["amount"]) > 0 else BroadcastTheme.MAGENTA)
			programme.stage.shout(str(event["text"]))
			sound.play("cheer" if int(event["amount"]) > 0 else "boo")
			_notices.append(str(event["text"]))
		"banana":
			_flash(slot, "BANANA", BroadcastTheme.GOLD)
			sound.play("heal")
			_notices.append(str(event["text"]))


func _flash(slot: int, text: String, color: Color) -> void:
	if slot >= 0 and slot < vitals.size():
		vitals[slot].flash(text, color)


# --- Refresh ----------------------------------------------------------------------

func _refresh() -> void:
	ratings.show_season(season)
	ratings.set_viewers(int(episode.results()["total"]), season.target())
	sponsors.show_season(season)
	programme.set_rooms(episode)
	programme.stage.sync_all()
	for slot in range(vitals.size()):
		vitals[slot].show_contestant(episode.contestants[slot] if slot < episode.contestants.size() else null, episode)
	if episode.solo:
		_show_solo_notes()
		if next_door != null:
			next_door.call("show_episode", episode)
		var fresh := FileOverlay.unseen(season)
		vitals[0].show_file_note("▸ CLICK HIM FOR HIS FILE%s" % ("  ·  %d NEW" % fresh if fresh > 0 else ""), fresh > 0)
	_refresh_desk()
	_refresh_previews()


## The One-Man Show puts what's around him on the monitors beside his: what
## he means to do, the room ahead, what he remembers, and the desks either
## side of yours. A title and one line each; the rest is on the tooltip.
func _show_solo_notes() -> void:
	var notes: Array[Array] = []
	var will := episode.intent_view()
	if not will.is_empty() and episode.him().is_alive():
		var said := "" if not episode.hunch.is_empty() else "\"%s\"" % Content.Solo.INTENT_LINES.get(episode.intent, "")
		notes.append(["HE MEANS TO: %s" % will["name"], str(will["text"]), BroadcastTheme.CYAN, said])
	else:
		notes.append(["HE MEANS TO", "Nothing, now.", BroadcastTheme.MUTED, ""])
	if episode.is_last_room():
		notes.append(["NO MORE ROOMS", "What he's worth when you wrap is what it pays.", BroadcastTheme.MUTED, ""])
	else:
		var ahead := episode.room_data(episode.room + 1)
		notes.append(["NEXT: %s" % ahead["name"], str(ahead["text"]), BroadcastTheme.GOLD, ""])
	var record := season.solo_record
	var remembered := PackedStringArray()
	for memory: String in record.get("memories", []):
		remembered.append(str(Content.Solo.MEMORIES[memory]["name"]).capitalize())
	var quirk_names := PackedStringArray()
	for quirk_id in episode.quirks:
		quirk_names.append(str(Content.Solo.QUIRKS[quirk_id]["name"]).capitalize())
	var file := ("He remembers: %s." % ", ".join(remembered)) if not remembered.is_empty() else "He remembers nothing. It's his first time, he says."
	if not quirk_names.is_empty():
		file += "\nQuirks: %s." % ", ".join(quirk_names)
	notes.append(["CLONE %d" % int(record.get("clone", 1)), "%d memor%s  ·  %d quirk%s" % [remembered.size(), "y" if remembered.size() == 1 else "ies", quirk_names.size(), "" if quirk_names.size() == 1 else "s"], BroadcastTheme.MAGENTA.lightened(0.3), file])
	var mood := episode.desk_mood(int(record.get("clone", 1)))
	var desks := PackedStringArray()
	for desk_id: String in Content.Solo.DESKS:
		var desk_data: Dictionary = Content.Solo.DESKS[desk_id]
		desks.append("%s\n\"%s\"" % [desk_data["name"], desk_data["lines"][mood]])
	notes.append(["THE OTHER DESKS", "\"%s\"" % Content.Solo.DESKS.values()[0]["lines"][mood], BroadcastTheme.MUTED.lightened(0.3), "\n\n".join(desks)])
	for index in range(notes.size()):
		if index + 1 < vitals.size():
			vitals[index + 1].show_note(str(notes[index][0]), str(notes[index][1]), notes[index][2], str(notes[index][3]))


func _refresh_desk() -> void:
	_coach()
	desk.call("show_hand", episode, _selected_card, _busy)


# --- The first day ------------------------------------------------------------------

## Whether this profile is still on its first day: nothing aired yet, and
## Dot hasn't been through an episode with them (or been sent away).
func _first_day_due() -> bool:
	if coach == null or profile == null or (save_dir.is_empty() and not force_orientation):
		return false
	# Seasons of the One-Man Show don't count: this is the group's first day.
	return profile.seasons_played - int(profile.solo.get("seasons", 0)) == 0 and not profile.seen.has(ORIENTATION_SEEN)


## Whether the One-Man Show's first day is still to come: none of his
## seasons aired, and Dot hasn't been through his first episode.
func _solo_first_day_due() -> bool:
	if coach == null or profile == null or (save_dir.is_empty() and not force_orientation):
		return false
	return int(profile.solo.get("seasons", 0)) == 0 and not profile.seen.has(Tutor.SOLO_SEEN)


## His first day: straight to the desk, on a season of his, with the hand
## Dot names; she talks the player through the episode.
func _begin_solo_first_day() -> void:
	network.visible = false
	overlay.visible = false
	season = Season.new(Content.FIRST_DAY_SEED, profile, Content.Solo.FORMAT)
	season.solo_first_day = true
	season.first_hand.assign(Content.Solo.FIRST_DAY_HAND)
	season_changed.emit()
	_start_episode(false)


## A new showrunner goes straight to the desk: no Network, no casting call.
## Three contestants are waiting and their producer talks them through the
## first episode. One left halfway starts again from the top.
func _begin_first_day() -> void:
	network.visible = false
	overlay.visible = false
	season = Season.first_day_season(profile)
	season_changed.emit()
	_start_episode(false, season.candidates.duplicate())


## Where the show is, as far as the first day's steps care: at the "desk",
## in the "corridor", or "" while a roll is playing out or a page is up.
func _place() -> String:
	if episode == null or season == null or _busy or network.visible or overlay.visible or story.visible:
		return ""
	if encounter.visible:
		return "" if encounter.plug else "corridor"
	return "desk" if _mid_episode() else ""


## Whether the first day is holding the desk to its step right now.
func _coach_holds() -> bool:
	return _orientation != null and episode != null and _orientation.holds(episode, _place())


## Puts the first day's step on the coach panel, marks what it is about and
## holds the desk to it. With no first day, clears all of that. The desk is
## redrawn by whoever called.
func _coach() -> void:
	if coach == null:
		return
	var place := _place()
	if _orientation != null and episode != null:
		_orientation.settle(episode, place)
	var showing := _orientation != null and episode != null and _orientation.showing(episode, place)
	var holds := showing and place == "desk"
	var wants := _orientation.wants() if showing else ""
	var slots: Array[int] = []
	if holds:
		slots = _orientation.slots(episode)
	desk.set("coach_lock", holds)
	desk.set("coached_card", _orientation.card() if holds else "")
	desk.set("coach_next", holds and wants == "next")
	var point := _orientation.point() if holds else ""
	ratings.coach(point == "ratings")
	for slot in range(vitals.size()):
		var grudge := point == "defiant" and slot < episode.contestants.size() and episode.contestants[slot].defiance > 0 and episode.contestants[slot].is_alive()
		vitals[slot].coached = holds and (slots.has(slot) if wants == "play" else point == "vitals" or grudge)
	coach.visible = showing
	if not showing:
		return
	var doing := ""
	match wants:
		"play":
			doing = "▶ PLAY %s" % str(Content.card(_orientation.card())["name"]).to_upper()
		"next":
			doing = "▶ PRESS NEXT ROOM"
		"choice":
			doing = "▶ YOUR CALL"
	coach.show_step(_orientation.text(episode, season.target()), "%d / %d" % [_orientation.index + 1, _orientation.steps.size()], _orientation.button(), doing)


## The button on the coach panel: the step was something to read.
func _on_coach_ok() -> void:
	if not _coach_holds() or _orientation.wants() != "ok":
		return
	_orientation.advance()
	_refresh()


## The first day is over, by getting through the episode or by sending Dot
## away: the profile remembers, so she doesn't come back.
func _finish_orientation() -> void:
	var flag: String = _orientation.seen if _orientation != null else ORIENTATION_SEEN
	_orientation = null
	if not profile.seen.has(flag):
		profile.seen.append(flag)
		profile.save()


func _end_orientation() -> void:
	if _orientation == null:
		return
	_finish_orientation()
	if episode != null and _mid_episode():
		system.say("She's gone to mind the other desks. It's just us now. Don't get cancelled.")
		_refresh()
	else:
		_coach()


## Shows what the selected card (or else the hovered one) would do to each
## contestant.
func _refresh_previews() -> void:
	var hand_index := _selected_card if _selected_card >= 0 else _hovered_card
	# The stage marks who a chosen card can be played on.
	var targets: Array[int] = []
	if _selected_card >= 0:
		for slot in range(episode.contestants.size()):
			if episode.can_play(_selected_card, slot) and (not _coach_holds() or _orientation.slots(episode).has(slot)):
				targets.append(slot)
	programme.stage.set_targets(targets)
	for panel in vitals:
		panel.set_aiming(_selected_card >= 0)
		if hand_index >= 0 and hand_index < episode.hand.size():
			panel.show_preview(episode, episode.hand[hand_index], _selected_card >= 0)
		else:
			panel.clear_preview()
	# The airtime the card in hand would spend lights up.
	desk.call("show_cost", int(episode.card(hand_index)["cost"]) if hand_index >= 0 and hand_index < episode.hand.size() else 0)
