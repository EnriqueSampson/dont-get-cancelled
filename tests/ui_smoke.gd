extends SceneTree

## Drives the real screens headless: on the flat screen and in the control
## room, it plays each kind of card through ShowFlow, walks the rooms and
## wraps the episode. It catches script errors in the UI that the rule checks
## can't see (a roll that errors never finishes). Exit code = failure count.
##   godot --headless --path . --script res://tests/ui_smoke.gd

const SCENES: Array[String] = ["res://scenes/Main.tscn", "res://scenes/ControlRoom.tscn"]
const SETTLE_FRAMES := 240
## Where the control room's camera sits when you are in your chair.
const CHAIR_EYE := Vector3(0.0, 1.25, 0.0)

var _checks := 0
var _failures := 0
var _scene := ""
var _flow: ShowFlow


func _initialize() -> void:
	_run_all()


func _run_all() -> void:
	for path in SCENES:
		await _run(path)
	for path in SCENES:
		await _run_menu(path)
	for path in SCENES:
		await _run_first_day(path)
	for path in SCENES:
		await _run_one_man(path)
	for path in SCENES:
		await _run_solo_first_day(path)
	print("%s: %d of %d checks" % ["PASS" if _failures == 0 else "FAIL", _checks - _failures, _checks])
	quit(_failures)


## The title screen, the save slots and the pause menu, on real files in a
## folder of their own that is removed afterwards.
func _run_menu(path: String) -> void:
	_scene = path.get_file().get_basename()
	var folder := "user://test_menu_%d" % (randi() % 1000000)
	ShowFlow.save_dir = folder
	ShowFlow.legacy_save = ""
	ShowFlow.GameSettings.path = ""
	ShowFlow.GameSettings.last_slot = 0
	var scene: PackedScene = load(path)
	var screen := scene.instantiate()
	root.add_child(screen)
	await process_frame
	_flow = screen.get("flow")
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	_check(_flow.menu.visible and _flow.menu.title and not _flow.network.visible and _flow.profile == null, "with save slots, the game opens on the title screen")
	_flow.call("_unhandled_input", escape)
	_check(_flow.menu.visible and _flow.menu.title, "Esc doesn't close the title screen")
	_check(str(_flow.menu.get("_page")) == "main" and _has_button(_flow.menu, "NEW GAME") and not _has_button(_flow.menu, "CONTINUE ▶") and not _has_button(_flow.menu, "LOAD GAME"), "with no saves, its front page offers a new game and nothing to continue or load")
	for page: String in ["settings", "credits", "new"]:
		_flow.menu.call("_show_page", page)
		await process_frame
		var shown := str(_flow.menu.get("_page")) == page
		if page != "new":
			_flow.call("_unhandled_input", escape)
			_check(shown and str(_flow.menu.get("_page")) == "main" and _flow.menu.visible, "the %s page opens, and Esc goes back to the front page" % page)
	_flow.menu.call("_show_page", "settings")
	_find_button(_flow.menu, "CONTROLS ▶").pressed.emit()
	_check(str(_flow.menu.get("_page")) == "controls" and _flow.menu.back() and str(_flow.menu.get("_page")) == "settings", "the settings lead to the controls, and back")
	_flow.menu.call("_show_page", "new")
	_check(_has_button(_flow.menu, "START HERE ▶"), "new game leads to the save slots, and an empty one says start here")
	_flow.menu.slot_chosen.emit(2)
	_check(_flow.menu.visible and str(_flow.menu.get("_page")) == "show" and _has_button(_flow.menu, "THE ONE-MAN SHOW  ▶"), "picking an empty slot asks which show to make first")
	_flow.menu.show_chosen.emit("standard")
	_check(not _flow.network.visible and _flow.episode != null and _flow.coach.visible and _flow.profile.path == Profile.slot_path(folder, 2) and ShowFlow.GameSettings.last_slot == 2, "the standard season goes straight to the desk, on its first day")
	_flow.coach.emit_signal("ok_pressed")
	_flow.menu.title_requested.emit()
	await process_frame
	_flow.menu.slot_chosen.emit(2)
	_check(_flow.episode != null and _flow.episode.room == 0 and _flow.coach.visible and (_flow.get("_orientation") as RefCounted).get("index") == 0, "a first day left halfway starts again from the top")
	_flow.coach.emit_signal("skip_pressed")
	_flow.call("_open_network", {})
	_check(_flow.network.visible and not _flow.coach.visible and _flow.profile.seen.has(ShowFlow.ORIENTATION_SEEN), "sent away, the producer stays away, and the Network is where it was")
	_flow.call("_unhandled_input", escape)
	_check(_flow.menu.visible and not _flow.menu.title and str(_flow.menu.get("_pause_warning")).is_empty(), "Esc on the Network opens the pause menu, with nothing to warn about")
	_flow.call("_unhandled_input", escape)
	_check(not _flow.menu.visible, "and Esc again closes it")
	_flow.profile.royalties += 200
	_check(_flow.profile.buy("yourdesk") and _flow.profile.buy("kit_wired"), "buying a second deck")
	# The first day was given up: nothing is under way.
	_flow.profile.season_in_progress = {}
	_flow.network.refresh()
	var decks: HFlowContainer = _flow.network.get("_decks")
	_check(decks.visible and _has_button(decks, "WET & WIRED") and (_flow.network.get("_info") as Label).text.contains("DECK: THE HOUSE DECK"), "the Network offers the decks bought, beside the format")
	var sweeps_row: HFlowContainer = _flow.network.get("_sweeps_row")
	_check(not sweeps_row.visible and not (_flow.network.get("_history") as Button).visible, "before a renewal there are no sweeps, and no history")
	_flow.profile.renewals = 1
	_flow.profile.history.append({"season": 1, "renewed": true, "deck": "house", "departments": ["surgery"], "sweeps": 0, "viewers": 900000, "deaths": 2, "royalties": 140, "episodes": [[150000, 115000], [90000, 170000]]})
	_flow.network.refresh()
	_check(sweeps_row.visible and _has_button(sweeps_row, "OFF") and _has_button(sweeps_row, "1") and not _has_button(sweeps_row, "2"), "after a renewal the Network offers the first level of sweeps")
	_find_button(sweeps_row, "1").pressed.emit()
	_check(int(_flow.network.get("_sweeps")) == 1 and (_flow.network.get("_info") as Label).text.contains("SWEEPS 1"), "and picking it says what it costs and pays")
	_find_button(sweeps_row, "OFF").pressed.emit()
	(_flow.network.get("_history") as Button).pressed.emit()
	var page_text := "%s %s" % [(_flow.story.get("_title") as Label).text, (_flow.story.get("_text") as Label).text]
	_check(_flow.story.visible and page_text.contains("SEASON HISTORY") and page_text.contains("RENEWED") and page_text.contains("Surgery"), "the history lists the seasons aired, with their decks and departments")
	_flow.story.put_away()
	_check(not _flow.story.visible and _flow.network.visible, "and puts away back to the Network")
	_flow.profile.renewals = 0
	_flow.profile.history.clear()
	_flow.network.refresh()
	_find_button(decks, "WET & WIRED").pressed.emit()
	await process_frame
	_find_button(_flow.network, "START SEASON 1 ▶").pressed.emit()
	_check(_flow.season != null and _flow.season.deck_kit == "wired" and _flow.season.deck.count("buzzer") == 3, "and the season starts with the one picked")
	_flow.call("_start_episode")
	_flow.call("_unhandled_input", escape)
	_check(_flow.menu.visible and not str(_flow.menu.get("_pause_warning")).is_empty(), "mid-episode the pause menu says what leaving costs")
	_flow.menu.title_requested.emit()
	await process_frame
	var summary := Profile.slot_summary(folder, 2)
	_check(_flow.menu.visible and _flow.menu.title and not summary.is_empty() and str(summary["in_progress"]) == "Season 1, episode 1" and not _flow.overlay.visible, "going to the title screen saves, and the slot says a season is under way")
	_flow.menu.slot_chosen.emit(2)
	_flow.network.resume_season.emit()
	_check(_flow.overlay.visible and _flow.season != null and _flow.season.episode_index == 0, "continuing picks the season up at its casting call")
	# Play the episode out, then leave from its shop: it comes back to the shop.
	_flow.call("_start_episode")
	for contestant in _flow.episode.alive():
		contestant.spectacle = 60.0
		contestant.hp = 1
	while not _flow.episode.is_last_room():
		_flow.episode.next_room()
	_flow.call("_wrap_episode")
	_flow.season.budget = 123
	# Tonight was a shop night.
	_flow.season.shop_open = true
	_flow.call("_unhandled_input", escape)
	_check(_flow.menu.visible and str(_flow.menu.get("_pause_warning")).is_empty(), "in the shop there is nothing to lose by leaving")
	_flow.menu.title_requested.emit()
	_flow.menu.slot_chosen.emit(2)
	_flow.network.resume_season.emit()
	await process_frame
	_check(_flow.overlay.visible and _flow.season.episode_index == 1 and _flow.season.shop_pending and _flow.season.budget == 123 and is_instance_valid(_flow.overlay.get("_shop")), "a game left in the shop comes back to the shop, with its budget")
	_flow.call("_open_title")
	await process_frame
	_check(_has_button(_flow.menu, "CONTINUE ▶") and _has_button(_flow.menu, "LOAD GAME"), "with a save, the front page offers to continue it, and to load")
	_flow.menu.call("_show_page", "load")
	_flow.menu.set("_deleting", 2)
	_flow.menu.call("_build_title")
	await process_frame
	_check(_flow.menu.visible and _flow.menu.title and _has_button(_flow.menu, "YES, DELETE IT"), "the save slots can ask before deleting a save")
	_flow.menu.call("back")
	await process_frame
	(_find_button(_flow.menu, "CONTINUE ▶") as Button).pressed.emit()
	_check(not _flow.menu.visible and _flow.profile != null and _flow.profile.path == Profile.slot_path(folder, 2), "and continue goes straight into the save last played")
	_flow.call("_open_title")
	screen.free()
	await process_frame
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute("%s/%s" % [folder, file])
	DirAccess.remove_absolute(folder)
	_check(not DirAccess.dir_exists_absolute(folder), "(the test's saves are removed)")
	ShowFlow.save_dir = ""


func _run(path: String) -> void:
	_scene = path.get_file().get_basename()
	# Keep the test's profile in memory: never touch a real save.
	ShowFlow.save_dir = ""
	ShowFlow.GameSettings.path = ""
	var scene: PackedScene = load(path)
	var screen := scene.instantiate()
	# Input can reach a screen before it has built itself (the editor's
	# embedded game view delivers it mid-script). It must be ignored, not
	# trip over panels that don't exist yet. An error here shows as a
	# SCRIPT ERROR in the output, and the count below goes unmet.
	var early := 0
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(400, 500)
	var key := InputEventKey.new()
	key.keycode = KEY_H
	key.pressed = true
	for event: InputEvent in [motion, key]:
		if screen.has_method("_unhandled_input"):
			screen.call("_unhandled_input", event)
		early += 1
	if screen.has_method("_process"):
		screen.call("_process", 0.016)
	var unbuilt := ShowFlow.new()
	unbuilt.call("_unhandled_input", key)
	unbuilt.free()
	_check(early == 2, "input that arrives before the screen is built is ignored")
	root.add_child(screen)
	await process_frame
	_flow = screen.get("flow")
	_check(_flow.network.visible and _flow.season == null, "the game opens on the Network")
	# Every chair, so the checks below have five contestants to work with.
	_flow.profile.bought.append_array(["agency", "chair4", "chair5"])
	_flow.profile.royalties = 60
	_flow.network.call("_buy", "precision")
	_check(_flow.profile.owns("precision") and _flow.profile.royalties == 30, "a node can be bought from the tree")
	if _scene == "ControlRoom":
		_flow.profile.royalties = 40
		_flow.network.call("_buy", "yourdesk")
		var wall: Array = screen.get("_monitors")
		_check(_flow.profile.owns("yourdesk") and not ((wall[0] as Monitor).get("_tape") as Node3D).visible, "the room changes as soon as a node is bought: Your Desk services the sets")
		_flow.profile.royalties = 30
	_flow.call("_new_season", "standard")
	_check(not _flow.network.visible and _flow.overlay.visible and _flow.episode == null and _flow.season.pool_ids(Content.CARDS).has("half"), "a season opens on the casting call, with what the Network has unlocked")
	_check(_flow.season.departments.size() == Content.SEASON_DEPARTMENTS and ((_flow.overlay.get("_footer") as Control).get_child(0) as Button).text.contains("CASTING CALL"), "after its departments are picked")
	_flow.call("_start_episode", false)
	_check(int(_flow.profile.season_in_progress.get("episode_index", -1)) == 0, "the season is saved as each episode starts")
	_flow.call("_open_network", {})
	_flow.network.resume_season.emit()
	_check(not _flow.network.visible and _flow.overlay.visible and _flow.season.cast.size() > 80, "and can be picked up from the Network")
	_flow.call("_start_episode", false)
	var episode := _flow.episode
	# The checks below count exact effects: no banners over them.
	episode.departments.clear()
	var detail: Label = _flow.programme.get("_detail")
	var target := episode.contestants[0]
	target.perk = "plain"

	var gasped := false
	var died := false
	var finished := true
	for attempt in range(60):
		if gasped and died:
			break
		target.hp = 5
		target.gasp = 0.0
		finished = finished and await _play("blade", 0)
		if target.is_alive() and detail.text.begins_with("GASP"):
			# Checked once, however many gambles are survived before a death.
			if not gasped:
				_check(target.gasp > 0.0, "a survived gamble shows on the contestant")
			gasped = true
		elif not target.is_alive() and detail.text.contains("DIED ON AIR"):
			died = true
	_check(finished and gasped and died, "a roll that could kill plays out both ways: a gasp and a death")

	# The show's big moments and the room's moods (scripts/fx/).
	var stage := _flow.programme.stage
	var aired: Array[int] = []
	stage.death_aired.connect(func(slot: int) -> void: aired.append(slot))
	var shown := _flow.episode.contestants[0]
	var shown_hp := shown.hp
	var shown_gasp := shown.gasp
	shown.hp = 5
	stage.react(0, "gasp", 40, "", "slash")
	_check(stage.bursting() and (stage.get("_burst_layer") as ColorRect).visible, "a gasp cuts the stage to a sunburst")
	stage.set("_burst_age", -1.0)
	shown.hp = 1
	shown.gasp = 0.0
	stage.react(0, "hit", 2, "-2", "slash")
	var safe_burst := stage.bursting() and not _flow.episode.deck_rule.has("full_jackpot")
	stage.set("_burst_age", -1.0)
	shown.gasp = Content.NAILBITER_GASP
	stage.react(0, "hit", 2, "-2", "slash")
	_check(not safe_burst and stage.bursting(), "the gold sunburst is for the full jackpot: 1 HP after a scare, not a safe landing")
	shown.hp = shown_hp
	shown.gasp = shown_gasp
	stage.react(0, "hit", 9, "-9", "slash")
	_check((stage.get("_lines_layer") as ColorRect).visible and (stage.get("_ripple_layer") as ColorRect).visible, "a big hit brings action lines and a shockwave")
	for frame in range(SETTLE_FRAMES):
		if not stage.bursting() and not (stage.get("_lines_layer") as ColorRect).visible:
			break
		await process_frame
	_check(not stage.bursting() and not (stage.get("_ripple_layer") as ColorRect).visible, "and they clear by themselves")
	var held: Array[bool] = []
	_flow.programme.breath.connect(func(on: bool) -> void: held.append(on))
	_flow.programme.hush()
	if _scene == "ControlRoom":
		for frame in range(30):
			await process_frame
		_check(float(screen.get("_dread")) > 0.0, "a roll that could kill fills the control room with dread")
	_flow.programme.land("-3", "", BroadcastTheme.TEXT)
	stage.react(1, "death", 0, "", "slash")
	_check(held == [true, false] and aired == [1], "the held breath and a death on air are told to the room")
	if _scene == "ControlRoom":
		_check(float(screen.get("_cold")) > 0.9, "and a death turns the room cold")

	# With the kill switch, a fatal roll stops and asks, once an episode.
	for pull: bool in [true, false]:
		target.hp = 3
		target.shielded = false
		episode.plugs_left = 1
		episode.hand.assign(["wrecking"])
		episode.airtime = 3
		_flow.call("_play", 0, 0)
		for frame in range(SETTLE_FRAMES):
			if _flow.encounter.visible:
				break
			_flow.set("_skip", true)
			await process_frame
		_check(_flow.encounter.visible and _flow.encounter.plug and episode.plug_victim() == target and _flow.get("_busy"), "a fatal roll stops on the kill switch")
		_flow.encounter.plug_decided.emit(pull)
		for frame in range(SETTLE_FRAMES):
			if not _flow.get("_busy"):
				break
			_flow.set("_skip", true)
			await process_frame
		if pull:
			_check(target.is_alive() and target.hp == 3 and episode.plugs_pulled == 1 and not _flow.encounter.visible and detail.text.contains("SPARED"), "pulling the plug spares them, and the screen says so")
		else:
			_check(not target.is_alive() and episode.plugs_left == 1 and detail.text.contains("DIED ON AIR"), "letting it air plays the death out")
	episode.plugs_left = 0
	episode.plugs_pulled = 0

	target.hp = 12
	for contestant in episode.contestants:
		contestant.hp = maxi(contestant.hp, 12)
	var before := _total_hp(episode)
	_check(await _play("flame", -1) and _total_hp(episode) < before, "a hit-everyone card plays out")
	target.hp = 5
	_check(await _play("bandage", 0) and target.hp > 5, "a heal plays out")
	_check(await _play("guilt", 0) and target.spotlight > 1.0, "a spotlight plays out")
	_check(await _play("laugh", -1) and episode.room_bonus > 0.0, "a room bonus plays out")
	target.hp = 20
	_check(await _play("coin", 0), "a coin flip plays out")
	target.shielded = true
	_check(await _play("blade", 0) and target.hp >= 10 and not target.shielded, "a blocked hit plays out")
	target.hp = 20
	_check(await _play("half", 0) and target.hp == 10, "a half-their-HP card plays out")
	_check(await _play("leeches", 0) and target.bleed == 2, "a status-only card plays out")
	_check(await _play("sprinklers", -1) and target.wet, "a hit-everyone status card plays out")
	_check(await _play("wirefloor", -1) and not target.wet, "a shock card plays out")
	_check(await _play("sudden", -1) and episode.gasp_bonus > 0.0, "a room card plays out")
	target.hp = 20
	target.perk = "plain"
	_check(await _play("cuecards", -1) and episode.hand.size() == 2, "a card that draws plays out")
	_check(await _play("overtime", -1) and episode.airtime == 5, "a card that adds airtime plays out")
	_check(await _play("laser", 0) and await _play("encore", -1) and episode.hand.has("laser"), "an encore plays out")
	var seen := target.spectacle
	_check(await _play("replay", 0) and target.spectacle > seen, "a replay plays out")
	target.hp = 4
	_check(await _play("finisher", 0) and target.hp == 1, "a finishing touch plays out")
	target.hp = 20
	target.bleed = 2
	_check(await _play("salt", 0) and target.hp == 14, "salt in the wound plays out")
	target.bleed = 0
	_check(await _play("scapegoat", 0) and target.defiance >= 3, "a card that moves defiance plays out")
	target.defiance = 0
	# The rarer cards.
	target.perk = "plain"
	target.shielded = false
	target.hp = 20
	_check(await _play("surgeon", 0) and target.hp == 16, "an exact rare card plays out")
	_check(await _play("intermission", -1), "a card that adds airtime plays out")
	_check(await _play("stuntdouble", 0) and target.hp == 1, "a showstopper that takes someone to 1 HP plays out")
	target.hp = 4
	_check(await _play("safetynet", -1) and episode.safety_net and await _play("anvil", 0) and target.hp == 1 and target.is_alive(), "a room where nobody can die plays out")
	episode.safety_net = false
	target.gasp = 0.0
	var paid := episode.payout(target)
	# Every card that rolls damage brings a hazard on stage, and it strikes and
	# clears once the roll has landed.
	var no_hazard := Content.CARDS.keys().filter(func(card_id: String) -> bool: return not episode.hit_outcomes(card_id, episode.alive()[0]).is_empty() and StageView.StageHazards.kind_of(card_id).is_empty())
	_check(no_hazard.is_empty(), "every card that rolls damage has a hazard (%s)" % str(no_hazard))
	# On someone other than the one this run is watching, who is put back after.
	var bystander: Contestant = episode.alive().filter(func(contestant: Contestant) -> bool: return contestant != target)[0]
	var bystander_hp := bystander.hp
	episode.hand.assign(["anvil"])
	episode.airtime = 3
	episode.safety_net = true
	_flow.call("_play", 0, episode.contestants.find(bystander))
	_check(_flow.programme.stage.has_hazard() and str(_flow.programme.stage.get("_hazard")["kind"]) == "anvil", "playing a card puts its hazard on stage while the reel spins")
	for frame in range(SETTLE_FRAMES):
		if not _flow.get("_busy"):
			break
		_flow.set("_skip", true)
		await process_frame
	_check(float(_flow.programme.stage.get("_hazard").get("struck", 0.0)) >= 0.0, "and it strikes when the roll lands")
	episode.safety_net = false
	bystander.hp = bystander_hp
	_flow.programme.stage.sync_all()
	_check(await _play("ovation", -1) and absi(episode.payout(target) - paid * 2) <= 2 and _flow.vitals[0].get("_next").text.contains("ovation"), "a standing ovation plays out, and the monitor says so")
	var doomed := episode.contestants[4]
	var plugs := episode.plugs_left
	episode.plugs_left = 0
	doomed.perk = "plain"
	doomed.shielded = false
	doomed.hp = 2
	_check(await _play("anvil", 4) and not doomed.is_alive() and await _play("revive", -1) and doomed.is_alive() and doomed.hp == mini(5, doomed.max_hp) and _flow.vitals[4].get("_hp").text.begins_with("HP"), "a revival plays out, and their monitor comes back")
	var standing := episode.standing().size()
	var pressed_at := {}
	for contestant in episode.contestants:
		pressed_at[contestant] = contestant.hp
	# A Lucky contestant can dodge it, as they can any hit.
	var landed := func(contestant: Contestant) -> bool: return contestant.hp == 1 or not episode.standing().has(contestant) or (contestant.has_trait("lucky") and contestant.hp == int(pressed_at[contestant]))
	_check(await _play("bigredbutton", -1) and episode.alive().all(landed) and standing > 0, "the big red button plays out")
	episode.plugs_left = plugs
	# Put things back as the rest of this run expects to find them.
	for contestant in episode.contestants:
		contestant.hp = contestant.max_hp
		contestant.hype = 0.0
		contestant.gasp = 0.0
		contestant.spectacle = 0.0
		contestant.defiance = 0
	episode.deaths_here = 0
	target.perk = "fainter"
	target.hp = 5
	_check(await _play("laser", 0) and target.fainted, "a faint plays out")
	episode.hand.assign(["blade", "pit", "laser", "flame", "guilt", "bandage", "frost", "coin"])
	_flow.call("_refresh")
	await process_frame
	_check(episode.hand.size() == Content.MAX_HAND, "a full hand of eight is shown")

	# Everyone watched the deaths above; calm them down so nobody mutinies or
	# runs while the corridors are being checked.
	for contestant in episode.contestants:
		contestant.defiance = 0
	episode.encounters = {0: "rivals", 1: "straggler", 2: "contraband", 3: "door"}
	episode.contestants[1].hp = 0
	# Another desk cuts in on the last room.
	episode.cut_in = {"desk": 5, "room": Content.ROOMS_PER_EPISODE - 1, "card": "pit"}
	_flow.call("_refresh")
	var room_labels: Array = _flow.programme.get("_room_labels")
	_check(str(room_labels[Content.ROOMS_PER_EPISODE - 1].text).ends_with("⚠"), "the room another desk will cut in on is marked")
	_check(str(room_labels[1].text).begins_with(ProgrammePanel.UNSEEN_ROOM) and str(room_labels[Content.ROOMS_PER_EPISODE - 1].text).begins_with(str(Content.ROOMS[Content.LAST_ROOM]["name"])) and str(room_labels[0].text) == str(episode.room_data(0)["name"]), "the rooms ahead are unknown until the group walks in, except the Finale Stage")
	for step in range(Content.ROOMS_PER_EPISODE - 1):
		await _next()
		_check(_flow.encounter.visible and episode.room == step, "the corridor stops the group at an encounter")
		# The second option each time: a swap, a straggler joining, a first-aid kit used, a boarded door.
		_flow.call("_on_encounter_chosen", 1)
		for frame in range(SETTLE_FRAMES):
			if episode.room > step:
				break
			_flow.set("_skip", true)
			await process_frame
	_check(episode.is_last_room() and episode.fallen.size() == 1, "answering each encounter walks the gauntlet")
	_check(episode.cut_in_pending() and _flow.get("_busy"), "another desk's cut-in holds the screen on the way in")
	for frame in range(SETTLE_FRAMES):
		if not _flow.get("_busy"):
			break
		_flow.set("_skip", true)
		await process_frame
	var caption: Label = _flow.programme.get("_caption")
	_check(not episode.cut_in_pending() and not _flow.get("_busy") and caption.text.contains("CUTS IN"), "and plays out as a roll of its own")
	# Whoever these three are this season, they need to be alive for this.
	for slot: int in [2, 3, 4]:
		episode.contestants[slot].hp = maxi(1, episode.contestants[slot].hp)
	episode.contestants[2].hidden = true
	episode.contestants[3].on_segment = true
	episode.contestants[4].defiance = 5
	episode.contestants[4].running = true
	episode.airtime_notes.append("-1 mic stolen")
	_flow.programme.notice("A TEST OF THE NOTICE LINE")
	_flow.programme.stage.shout("MUTINY")
	_flow.call("_refresh")
	_check(_flow.vitals[2].no_signal, "a covered camera shows no signal")
	_flow.handbook.toggle()
	var filled := true
	for page in range(HandbookOverlay.pages().size()):
		_flow.handbook.call("_show_page", page)
		filled = filled and (_flow.handbook.get("_body") as Control).get_child_count() > 2
	await process_frame
	_check(_flow.handbook.visible and filled and HandbookOverlay.pages().size() == 8, "the handbook opens, and every page has something on it")
	_flow.handbook.toggle()
	_check(not _flow.handbook.visible, "and closes")
	# The flat screen's episode is made to pass and the room's is left to
	# fail, so one run covers both what follows a pass (the shop, the next
	# casting call) and what follows a cancellation (the Network, the story).
	if _scene == "Main":
		for contestant in episode.alive():
			contestant.spectacle = 60.0
			contestant.hp = 1
	else:
		for contestant in episode.contestants:
			contestant.spectacle = 0.0
		episode.bonus_viewers = 0
	await _next()
	_check(_flow.overlay.visible, "wrapping the episode shows the ratings")
	_check((_flow.season.state == Season.State.PLAYING) == (_scene == "Main"), "and the season goes on or ends as the ratings say")
	if _flow.season.state != Season.State.PLAYING:
		_check(_flow.profile.seasons_played == 1 and _flow.profile.royalties >= 30, "a finished season is filed with the Network")
		_flow.overlay.season_over.emit()
		_check(_flow.network.visible and not _flow.overlay.visible, "and the Network opens again")
		_check(_flow.story.visible, "with the first note from the green room")
		_flow.story.closed.emit()
		_check(_flow.profile.seen.has("receipt"), "which is put away once read")
		_flow.profile.bought.append(Network.RESISTANCE_ROOT)
		_flow.profile.seen.append("hijack")
		var tree: Control = _flow.network.get("_tree")
		var drawn := true
		for tab: String in Network.TREES:
			_flow.network.set("_tab", tab)
			_flow.network.refresh()
			drawn = drawn and tree.get_child_count() >= Network.nodes_on(tab).size()
		_check(drawn, "every tree has a tab with all of its nodes on it")
		_flow.network.set("_tab", "resistance")
		_flow.network.refresh()
		_flow.system.hijack("A TEST OF THE OTHER LINE", "CH 13")
		_flow.programme.stage.stare(1.0)
		_flow.profile_changed.emit()
		await process_frame
		if _scene == "ControlRoom":
			# A cancelled desk: its showrunner stays, slumped, with a line.
			if _flow.season != null:
				var gone: Dictionary = _flow.season.rivals[0]
				var was_alive: bool = gone["alive"]
				gone["alive"] = false
				screen.call("_update_hall")
				var desk: Dictionary = (screen.get("_rival_sets") as Dictionary)[int(gone["desk"])]
				var person: Node3D = desk["parts"][0]
				var player := ActorModel.animation_player(person)
				var line: Label3D = (screen.get("_desk_lines") as Dictionary)[int(gone["desk"])]
				_check(person.visible and player != null and player.current_animation == "slump" and not line.text.is_empty(), "a cancelled showrunner stays at their desk, slumped, with something to say")
				gone["alive"] = was_alive
				screen.call("_update_hall")
				_check(player.current_animation == "idle", "and sits up again when the desk is back")
			var corner: Corner = screen.get("_corner")
			var bare := (corner.get("_things") as Node3D).get_child_count()
			for node_id: String in Network.NODES:
				if not _flow.profile.owns(node_id):
					_flow.profile.bought.append(node_id)
			_flow.profile.renewals = 2
			_flow.profile_changed.emit()
			await process_frame
			_check((corner.get("_things") as Node3D).get_child_count() > bare + 40 and not (corner.get("_hands") as Array).is_empty(), "the corner fills up as the trees do")
			# Channel 13: turn round and click the set.
			_flow.network.visible = false
			_flow.story.visible = false
			_flow.profile.seen.append("channel")
			var camera: Camera3D = screen.get("_camera")
			camera.rotation.y = PI
			screen.set("_view", 2)
			var rerun_set: Monitor = corner.get("_rerun_set")
			screen.call("_press_corner", camera.unproject_position(rerun_set.global_position))
			var tuned := (corner.get("_reruns") as RerunPanel).get("_thirteen") as bool
			_check(_flow.story.visible and _flow.story.transmission and tuned and _flow.profile.watched.size() == 1, "clicking the set in your corner tunes it to Channel 13")
			_flow.story.put_away()
			_check(not ((corner.get("_reruns") as RerunPanel).get("_thirteen") as bool), "and putting it away turns it back to the reruns")
			for item in Story.CHANNEL:
				if not _flow.profile.watched.has(str(item["id"])):
					_flow.profile.watched.append(str(item["id"]))
			screen.call("_press_corner", camera.unproject_position(rerun_set.global_position))
			_check(_flow.story.visible and _flow.story.transmission and (_flow.story.get("_title") as Label).text == "STILL BREATHING", "with nothing new, the channel shows who you sent home alive")
			_flow.story.put_away()
			camera.rotation.y = 0.0
			screen.set("_view", 0)
			# The rebel ending gets you up from the desk before its note.
			var walk: EndingWalk = screen.get("_ending")
			for beat in Story.BEATS:
				if str(beat["id"]) != "rebel" and not _flow.profile.seen.has(str(beat["id"])):
					_flow.profile.seen.append(str(beat["id"]))
			_flow.profile.endings.append("rebel")
			_flow.call("_open_network", {})
			await process_frame
			_check(walk.playing and not _flow.network.visible and not _flow.story.visible and _flow.get("_busy"), "the rebel ending walks you out before its note")
			for frame in range(SETTLE_FRAMES):
				if not walk.playing:
					break
				_flow.set("_skip", true)
				await process_frame
			_check(walk.door_open() and _flow.story.visible and (_flow.story.get("_title") as Label).text == "THE LAST BROADCAST" and not _flow.get("_busy"), "a click skips to the open door, and the note comes up")
			(_flow.story.get("_close") as Button).pressed.emit()
			await process_frame
			var wendell: Array = (screen.get("_rival_sets") as Dictionary)[2]["parts"]
			_check(camera.position == CHAIR_EYE and camera.rotation == Vector3.ZERO and not walk.door_open() and not (wendell[0] as Node3D).visible and _flow.network.visible, "putting it away puts you back in your chair, and Wendell's stays empty")
			screen.call("_play_ending", "loyal")
			for frame in range(SETTLE_FRAMES):
				if not walk.playing:
					break
				_flow.set("_skip", true)
				await process_frame
			_check(walk.replaced() and walk.fade.color.a > 0.9, "the loyal ending looks back at someone new in your chair")
			_flow.ending_over.emit()
			_check(not walk.replaced() and is_zero_approx(walk.fade.color.a), "and play carries on from the chair")
		else:
			_flow.story.visible = false
			_flow.profile.seen.append("channel")
			_flow.network.refresh()
			var button: Button = _flow.network.get("_channel")
			_check(button.visible, "the flat screen offers Channel 13 on the Network")
			button.pressed.emit()
			_check(_flow.story.visible and _flow.story.transmission, "and it opens there")
			_flow.story.put_away()
			_check(not _flow.story.visible or not _flow.story.transmission, "and closes")
			# The flat screen has no room to walk out of: the note just comes up.
			for beat in Story.BEATS:
				if str(beat["id"]) != "rebel" and not _flow.profile.seen.has(str(beat["id"])):
					_flow.profile.seen.append(str(beat["id"]))
			_flow.profile.endings.append("rebel")
			_flow.call("_open_network", {})
			_check(_flow.story.visible and (_flow.story.get("_title") as Label).text == "THE LAST BROADCAST", "on the flat screen an ending's note comes straight up")
	if _flow.season.state == Season.State.PLAYING:
		_check(_flow.overlay.get("_start") != null and (_flow.overlay.get("_shop") != null) == _flow.season.shop_open and _has_button(_flow.overlay, "PASS  +$%d" % Content.PITCH_PASS), "the ratings, the pitch, the casting call and the storyboard are one page, with the shop on it only after a shop night")
		_flow.season.shop_open = true
		_flow.overlay.show_between(_flow.season)
		_flow.season.budget = 200
		_flow.season.deck.assign(["blade", "razor", "pit", "pit", "pit", "laser", "laser", "flame", "bandage", "frost"])
		var offers: Dictionary = _flow.overlay.get("_offers").duplicate(true)
		_flow.season.can_cut = true
		_flow.season.can_stitch = true
		_flow.overlay.call("_show_deck")
		_check(_flow.overlay.get("_deck") != null and not (_flow.overlay.get("_shop") as Control).is_visible_in_tree(), "the deck wall opens over the shop")
		_flow.overlay.call("_on_deck_card", 0)
		_check(int(_flow.overlay.get("_inspected")) == 0, "a click on the wall picks a card to look at")
		_flow.overlay.call("_start_stitch")
		_check(str(_flow.overlay.get("_deck_mode")) == "stitch" and int(_flow.overlay.get("_stitch_host")) == 0, "and a stitch can start from it")
		_flow.overlay.call("_on_deck_card", 1)
		_check(_flow.season.deck.size() == 10 and int(_flow.overlay.get("_stitch_donor")) == 1, "the wall shows what two cards would make before it sews them")
		_flow.overlay.set("_stitch_host", -1)
		_flow.overlay.set("_stitch_donor", -1)
		_flow.overlay.call("_on_deck_card", 2)
		_flow.overlay.call("_on_deck_card", 0)
		_check(int(_flow.overlay.get("_stitch_host")) == 2 and int(_flow.overlay.get("_stitch_donor")) == 0, "a card can be sewn into a hazard card that hurts")
		_flow.overlay.set("_stitch_host", 0)
		_flow.overlay.set("_stitch_donor", -1)
		_flow.overlay.call("_on_deck_card", 8)
		_check(int(_flow.overlay.get("_stitch_donor")) == -1, "but not a card with nothing to give")
		_flow.overlay.call("_on_deck_card", 1)
		_flow.overlay.call("_confirm_stitch")
		_check(_flow.season.deck.size() == 9 and Content.card(_flow.season.deck[0]).has("stitched") and str(_flow.overlay.get("_deck_mode")) == "look", "the wall stitches two cards together")
		_flow.overlay.call("_on_deck_card", 8)
		_flow.overlay.call("_cut_inspected")
		_check(_flow.season.deck.size() == 8 and int(_flow.overlay.get("_inspected")) == -1, "and cuts the one being looked at")
		_flow.overlay.call("_close_deck")
		_check(_flow.overlay.get("_deck") == null and (_flow.overlay.get("_shop") as Control).is_visible_in_tree(), "and shuts, back to the shop")
		_check(_flow.overlay.get("_offers") == offers, "without the offers changing for free")
		# The writers' pitch and the shop tools.
		_flow.season.pitch.assign(["pit", "laser", "bucket"])
		_flow.season.spikes = 1
		_flow.season.hold_slots = 1
		_flow.season.budget = 200
		_flow.overlay.show_between(_flow.season)
		await process_frame
		_check(_has_button(_flow.overlay, "PASS  +$%d" % Content.PITCH_PASS) and _has_button(_flow.overlay, "SPIKE") and _has_button(_flow.overlay, "HOLD"), "the shop opens under the writers' pitch, with a spike and a hold on its cards")
		var deck_size := _flow.season.deck.size()
		_flow.overlay.call("_build_pitch")
		var pitch_row: Node = (_flow.overlay.get("_pitch_box") as Node).get_child(1)
		(pitch_row.get_child(1) as Button).pressed.emit()
		await process_frame
		_check(_flow.season.deck.size() == deck_size + 1 and _flow.season.deck[deck_size] == "laser" and _flow.season.pitch.is_empty() and not _has_button(_flow.overlay, "PASS  +$%d" % Content.PITCH_PASS), "a pitched card goes into the deck for free, and the pitch is put away")
		# Or the writers punch up a card already in the deck, from the deck wall.
		_flow.season.pitch.assign(["pit", "laser", "bucket"])
		_flow.overlay.call("_build_pitch")
		_find_button(_flow.overlay, "PUNCH UP A CARD ▶").pressed.emit()
		var blade_at := -1
		for index in range(_flow.season.deck.size()):
			if blade_at < 0 and not Content.punch_preview(_flow.season.deck[index]).is_empty():
				blade_at = index
		_flow.overlay.call("_on_deck_card", blade_at)
		_find_button(_flow.overlay, "PUNCH IT UP").pressed.emit()
		await process_frame
		_check(Content.card(_flow.season.deck[blade_at]).has("punched") and _flow.season.pitch.is_empty() and _flow.overlay.get("_deck") == null, "or a card in the deck is punched up from the deck wall, and the wall closes")
		# Or cut one.
		_flow.season.pitch.assign(["pit", "laser", "bucket"])
		_flow.overlay.call("_build_pitch")
		var cut_size := _flow.season.deck.size()
		_find_button(_flow.overlay, "CUT A CARD ▶").pressed.emit()
		_flow.overlay.call("_on_deck_card", _flow.season.deck.find("pit"))
		_find_button(_flow.overlay, "CUT IT").pressed.emit()
		await process_frame
		_check(_flow.season.deck.size() == cut_size - 1 and _flow.season.pitch.is_empty(), "or one is cut for free")
		var listed: Array = (_flow.overlay.get("_offers") as Dictionary)["listed"]
		var spiked := str(listed[0])
		_find_button(_flow.overlay, "SPIKE").pressed.emit()
		await process_frame
		_check(_flow.season.spiked == [spiked] and not ((_flow.overlay.get("_offers") as Dictionary)["listed"] as Array).has(spiked) and _find_button(_flow.overlay, "SPIKE").disabled, "a spiked card is replaced on the spot, once a visit")
		_find_button(_flow.overlay, "HOLD").pressed.emit()
		await process_frame
		_check(_flow.season.held.size() == 1 and _has_button(_flow.overlay, "LET GO"), "and a card can be put on hold")
		_flow.overlay.show_between(_flow.season)
		await process_frame
		_check(((_flow.overlay.get("_offers") as Dictionary)["listed"] as Array)[0] == _flow.season.held[0], "it is offered first in the next shop")
		_find_button(_flow.overlay, "LET GO").pressed.emit()
		_flow.season.spikes = 0
		_flow.season.hold_slots = 0
		# Backstage comes up before the episodes in BACKSTAGE_EPISODES; this
		# may not be one of them.
		if _flow.season.backstage_event.is_empty():
			_flow.season.backstage_event = "leak"
		_check(not _flow.season.backstage_event.is_empty(), "something has come up backstage")
		_flow.overlay.call("_show_backstage")
		await process_frame
		_flow.overlay.call("_on_backstage", _flow.season.backstage_options().size() - 1)
		_check(_flow.season.backstage_event.is_empty() and _flow.season.backstage_seen.size() == 1, "and picking an option puts it away")
		_flow.overlay.call("_show_casting")
		await process_frame
		_flow.call("_start_episode")
		_check(not _flow.overlay.visible and _flow.episode != episode, "the casting call leads to the next episode")
	screen.free()
	await process_frame


## The One-Man Show: on the Network from the start, no casting call, one
## click plays a card on him, the monitors beside his say what's around him,
## and his talk in the corridor is the encounter page.
func _run_one_man(path: String) -> void:
	_scene = path.get_file().get_basename()
	ShowFlow.save_dir = ""
	ShowFlow.GameSettings.path = ""
	var scene: PackedScene = load(path)
	var screen := scene.instantiate()
	root.add_child(screen)
	await process_frame
	_flow = screen.get("flow")
	_check(_flow.profile.formats().has(Content.Solo.FORMAT), "the One-Man Show is on the Network")
	_flow.network.start_season.emit(Content.Solo.FORMAT, "house", 0)
	await process_frame
	_check(_flow.season.is_solo() and _flow.overlay.visible and _has_button(_flow.overlay, "START THE EPISODE ▶") and not (_flow.overlay.get("_start") as Button).disabled, "a season of his opens on tonight's storyboard, with nobody to cast")
	_flow.call("_start_episode")
	var man := _flow.episode.him()
	_flow.episode.hand.assign(["jumpscare", "dangle"])
	_flow.episode.airtime = 3
	var nerve := man.nerve
	_flow.call("_on_card_pressed", 0)
	await _settle()
	_check(man.nerve < nerve and _flow.vitals[1].visible and not _flow.vitals[1].empty and (_flow.vitals[1].get("_note_title") as Label).text.begins_with("HE MEANS TO"), "one click frightens him, and the next monitor says what he means to do")
	if _scene == "ControlRoom":
		var solo_wall: Array = screen.get("_solo_wall")
		var group_wall: Array = screen.get("_group_wall")
		_check(bool(screen.get("_solo")) and (solo_wall[0] as Monitor).visible and not (group_wall[0] as Monitor).visible and _flow.programme.get_parent().get_parent().get_parent() == (solo_wall[1] as Monitor), "his season puts up his wall: three big sets, with the show in the middle")
	_flow.call("_on_contestant_picked", 0)
	_check(_flow.file.visible and _has_button(_flow.file, "PUT IT BACK ▶"), "clicking him opens his file")
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	_flow.call("_unhandled_input", escape)
	_check(not _flow.file.visible and not _flow.menu.visible, "and Esc puts it back")
	_flow.call("_on_card_pressed", _flow.episode.hand.find("dangle"))
	await _settle()
	_check(_flow.episode.intent == "showoff" and (_flow.vitals[1].get("_note_title") as Label).text.contains("PLAYING TO THE CAMERA"), "a card that changes his mind shows on that monitor")
	_flow.episode.memories.append("vat")
	_flow.episode.encounters = {_flow.episode.room: "first_words"}
	await _next()
	_check(_flow.encounter.visible and _flow.episode.pending_encounter() == "first_words", "once he remembers the vat, he talks to you in the corridor")
	_flow.call("_on_encounter_chosen", 0)
	await _settle()
	_check(not _flow.encounter.visible and _flow.episode.talked == "first_words" and _flow.episode.room == 1, "and the answer is given on the way to the next room")
	while not _flow.episode.is_last_room():
		await _next()
		await _settle()
		if _flow.encounter.visible:
			_flow.call("_on_encounter_chosen", 1)
			await _settle()
	await _next()
	await process_frame
	_check(_flow.overlay.visible and _flow.season.solo_record.has("trust"), "his episode wraps like any other")
	_flow.call("_new_season", "standard")
	if _scene == "ControlRoom":
		var group_wall: Array = screen.get("_group_wall")
		_check(not bool(screen.get("_solo")) and (group_wall[0] as Monitor).visible and _flow.vitals[0].get_parent().get_parent().get_parent() == (screen.get("_vitals_monitors") as Array)[0], "a standard season puts the group's wall back, every panel where it was")
	screen.free()
	await process_frame


## His first day: Dot again, the first time the One-Man Show is made, taken
## a step at a time.
func _run_solo_first_day(path: String) -> void:
	_scene = path.get_file().get_basename()
	ShowFlow.save_dir = ""
	ShowFlow.GameSettings.path = ""
	ShowFlow.force_orientation = true
	var scene: PackedScene = load(path)
	var screen := scene.instantiate()
	root.add_child(screen)
	await process_frame
	_flow = screen.get("flow")
	_flow.network.start_season.emit(Content.Solo.FORMAT, "house", 0)
	var tutor: RefCounted = _flow.get("_orientation")
	_check(tutor != null and _flow.coach.visible and _flow.season.is_solo() and _flow.episode.hand.has("jumpscare") and (tutor.get("steps") as Array).size() == ShowFlow.Tutor.SOLO_STEPS.size(), "the first One-Man Show is his first day: Dot, and the cards she names")
	var guard := 0
	while _flow.get("_orientation") != null and guard < 60:
		guard += 1
		var step: RefCounted = _flow.get("_orientation")
		# A step waiting for its room: walk on to it.
		var wants := str(step.call("wants")) if _flow.coach.visible else "next"
		match wants:
			"ok":
				_flow.coach.emit_signal("ok_pressed")
			"play":
				_flow.call("_on_card_pressed", _flow.episode.hand.find(str(step.call("card"))))
				await _settle()
			_:
				if _flow.episode.is_last_room():
					break
				await _next()
				await _settle()
				if _flow.encounter.visible:
					_flow.call("_on_encounter_chosen", 0)
					await _settle()
		await process_frame
	_check(_flow.episode.is_last_room() and (_flow.get("_orientation") == null or (_flow.get("_orientation") as RefCounted).call("done")), "her steps are done by the last room")
	while not _flow.episode.is_last_room():
		await _next()
		await _settle()
	await _next()
	await process_frame
	_check(_flow.overlay.visible and _flow.profile.seen.has(ShowFlow.Tutor.SOLO_SEEN) and _flow.overlay.producer_notes == ShowFlow.Tutor.SOLO_NOTES, "wrapping it ends his first day, with her notes for his pages")
	_check(not _flow.call("_solo_first_day_due") and _flow.call("_first_day_due"), "and the standard season's first day is still to come")
	ShowFlow.force_orientation = false
	screen.free()
	await process_frame


## The first day: a new showrunner goes straight to the desk and their
## producer talks them through the episode, taken here a step at a time
## the way a player would.
func _run_first_day(path: String) -> void:
	_scene = path.get_file().get_basename()
	ShowFlow.save_dir = ""
	ShowFlow.GameSettings.path = ""
	ShowFlow.force_orientation = true
	var scene: PackedScene = load(path)
	var screen := scene.instantiate()
	root.add_child(screen)
	await process_frame
	_flow = screen.get("flow")
	_flow.call("_begin_first_day")
	var episode := _flow.episode
	var coach: Control = _flow.coach
	var dealt := true
	for card_id in Content.ORIENTATION_HAND:
		dealt = dealt and episode.hand.has(card_id)
	_check(not _flow.network.visible and not _flow.overlay.visible and episode.contestants.size() == 3 and _flow.vitals[2].visible and (not _flow.vitals[3].visible or (_flow.vitals[3].get("_empty") as Label).visible) and dealt, "a first day goes straight to the desk: three contestants waiting, no casting call")
	_check(coach.visible and bool(_flow.desk.get("coach_lock")), "and the producer is there to talk them through it")
	if _scene == "ControlRoom":
		# Twice the same way is all the way round, left or right.
		var turned: Array[int] = []
		for keycode: Key in [KEY_A, KEY_A, KEY_W, KEY_D, KEY_D, KEY_A]:
			var press := InputEventKey.new()
			press.keycode = keycode
			press.pressed = true
			screen.call("_unhandled_input", press)
			turned.append(int(screen.get("_view")))
		_check(turned == ([-1, 2, 0, 1, 2, 0] as Array[int]), "looking left twice turns you round to your corner, as right twice does")
	_flow.call("_on_card_pressed", episode.hand.find("blade"))
	await _next()
	_check(int(_flow.get("_selected_card")) == -1 and episode.room == 0, "a step that is only to be read holds the desk")
	for read in range(3):
		coach.emit_signal("ok_pressed")
	var day: RefCounted = _flow.get("_orientation")
	var who: Array[int] = day.call("slots", episode)
	_check(str(day.call("card")) == "blade" and who == ([0] as Array[int]) and _flow.vitals[0].coached and str(_flow.desk.get("coached_card")) == "blade", "then she names a card and who to play it on")
	_flow.call("_on_card_pressed", episode.hand.find("laser"))
	_check(int(_flow.get("_selected_card")) == -1, "no other card can be picked up")
	_flow.call("_on_card_pressed", episode.hand.find("blade"))
	_flow.call("_on_contestant_picked", 1)
	_check(not _flow.get("_busy") and int(_flow.get("_selected_card")) >= 0, "and it can't be played on anyone else")
	_flow.call("_on_contestant_picked", 0)
	await _settle()
	_check(int(day.get("first_slot")) == 0 and episode.contestants[0].hits_here == 1 and str(day.call("wants")) == "ok" and coach.visible, "playing it moves her on")
	coach.emit_signal("ok_pressed")
	var lucky: Array[int] = day.call("slots", episode)
	_check(str(day.call("card")) == "pit" and lucky == ([1] as Array[int]), "the second card goes on the Lucky one")
	# Pointing at a card lights the airtime it would spend.
	_flow.call("_on_card_hovered", episode.hand.find("pit"))
	var lit := int(_flow.desk.get("_spend")) if _scene == "ControlRoom" else int((_flow.desk.get("_dots") as Control).get("spend"))
	_flow.call("_on_card_hovered", -1)
	var unlit := int(_flow.desk.get("_spend")) if _scene == "ControlRoom" else int((_flow.desk.get("_dots") as Control).get("spend"))
	_check(lit == 1 and unlit == 0, "pointing at a card lights the airtime it costs")
	_flow.call("_on_card_pressed", episode.hand.find("pit"))
	_flow.call("_on_contestant_picked", 1)
	await _settle()
	_check(episode.contestants[1].hp == episode.contestants[1].max_hp and str(day.call("wants")) == "ok" and episode.airtime == 1, "who dodges it, on cue, and the airtime is spent")
	coach.emit_signal("ok_pressed")
	var anyone: Array[int] = day.call("slots", episode)
	_flow.call("_on_card_pressed", episode.hand.find("laser"))
	_flow.call("_on_contestant_picked", anyone[0])
	await _settle()
	_check(str(day.call("wants")) == "next" and bool(_flow.desk.get("coach_next")) and episode.airtime == 0, "with the room's airtime spent, she asks for the next room")
	await _next()
	await _walk(episode, 1)
	_check(episode.room == 1 and coach.visible and str(day.call("wants")) == "ok" and str(coach.call("current_text")).contains(str(episode.room_data()["text"])), "in the second room she explains its rule")
	coach.emit_signal("ok_pressed")
	_check(str(coach.call("current_text")).contains("PRIYA FENWICK") and str(coach.call("current_text")).contains("SULLEN") and _flow.vitals[2].coached and not _flow.vitals[0].coached, "then defiance, on the one who came in with a grudge")
	coach.emit_signal("ok_pressed")
	coach.emit_signal("ok_pressed")
	_check(not coach.visible and not bool(_flow.desk.get("coach_lock")) and _flow.get("_orientation") != null, "then the desk is the player's")
	await _next()
	_check(_flow.encounter.visible and coach.visible and str(day.call("wants")) == "choice", "she has a word in the corridor")
	_flow.call("_on_encounter_chosen", 2)
	await _walk(episode, 2)
	_check(episode.room == 2 and not coach.visible, "and leaves the third room alone")
	while not episode.is_last_room():
		_check(not coach.visible, "and the rooms before the last")
		await _next()
		await _walk(episode, episode.room + 1)
	_check(episode.is_last_room() and coach.visible, "in the last room she has one more thing to say")
	coach.emit_signal("ok_pressed")
	_check(not coach.visible and not bool(_flow.desk.get("coach_lock")), "and that is the last of her at the desk")
	for contestant in episode.alive():
		contestant.spectacle = 40.0
	await _next()
	await process_frame
	_check(_flow.overlay.visible and _flow.season.state == Season.State.PLAYING and _flow.get("_orientation") == null and _flow.profile.seen.has(ShowFlow.ORIENTATION_SEEN) and _flow.overlay.producer_notes.has("results"), "wrapping the episode ends the first day, with a note from her on the ratings")
	_flow.overlay.call("_show_casting")
	await process_frame
	_check(_flow.overlay.producer_notes.has("casting") and _flow.season.open_slots() + _flow.season.group.filter(func(contestant: Contestant) -> bool: return contestant.is_alive()).size() == 3, "and one on the casting call, for a group of three")
	_flow.overlay.call("_show_routes")
	await process_frame
	_flow.overlay.call("_pick_route", 2)
	var night: Dictionary = _flow.season.routes()[2]
	_check(_flow.overlay.producer_notes.has("routes") and _flow.season.routes().size() == 3 and _flow.season.route == 2, "then tonight's episode is picked from three")
	_flow.call("_start_episode", false)
	_check(_flow.episode.themes == night["themes"] and _flow.episode.themes.size() == 2 and _flow.episode.head_start == int(night["head_start"]) and _flow.episode.head_start > 0, "and the dangerous one opens with both its themes and viewers already watching")
	_check(not coach.visible and _flow.get("_orientation") == null and _flow.overlay.producer_notes.is_empty() and not _flow.call("_first_day_due") and _flow.episode.contestants.size() == 3, "after that she is gone for good, and the season carries on")
	# Sent away.
	_flow.profile.seen.erase(ShowFlow.ORIENTATION_SEEN)
	_flow.call("_begin_first_day")
	_check(coach.visible, "(a profile that hasn't had its first day gets it)")
	coach.emit_signal("skip_pressed")
	_check(not coach.visible and not bool(_flow.desk.get("coach_lock")) and _flow.profile.seen.has(ShowFlow.ORIENTATION_SEEN), "and she can be sent away")
	ShowFlow.force_orientation = false
	screen.free()
	await process_frame


## Skips what is playing out until the group is in room `room` and the
## screen is the player's again.
func _walk(episode: Episode, room: int) -> void:
	for frame in range(SETTLE_FRAMES):
		if episode.room >= room and not _flow.get("_busy"):
			return
		_flow.set("_skip", true)
		await process_frame


## The button under `node` with `text` on it, or null.
func _find_button(node: Node, text: String) -> Button:
	for child in node.get_children():
		if child.is_queued_for_deletion():
			continue
		if child is Button and (child as Button).text == text:
			return child
		var found := _find_button(child, text)
		if found != null:
			return found
	return null


func _has_button(node: Node, text: String) -> bool:
	return _find_button(node, text) != null


## Skips whatever is playing out and waits for it to finish.
func _settle() -> void:
	for frame in range(SETTLE_FRAMES):
		if not _flow.get("_busy"):
			return
		_flow.set("_skip", true)
		await process_frame


## Presses NEXT ROOM (or WRAP EPISODE) and skips whatever it plays out:
## the room's threat lands first.
func _next() -> void:
	_flow.call("_on_next_pressed")
	await _settle()


## Puts `card_id` in the hand, plays it through the screen, and skips the
## animation. Returns whether the roll finished.
func _play(card_id: String, target: int) -> bool:
	var episode := _flow.episode
	episode.hand.assign([card_id])
	episode.airtime = 3
	_flow.call("_play", 0, target)
	for frame in range(SETTLE_FRAMES):
		if not _flow.get("_busy"):
			return true
		_flow.set("_skip", true)
		await process_frame
	return false


func _total_hp(episode: Episode) -> int:
	var total := 0
	for contestant in episode.contestants:
		total += contestant.hp
	return total


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAILED (%s): %s" % [_scene, description])
