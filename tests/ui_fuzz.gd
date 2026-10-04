extends SceneTree

## Plays whole seasons through the real screens with random choices: buying
## on the Network, casting, playing cards, answering corridors, shopping,
## reading story beats. It is looking for script errors and dead ends in
## paths the other tests don't reach. A script error stops whatever was
## running, so the run stalls and fails; the output also shows the error.
## Exit code = 1 on a stall, else 0.
##   godot --headless --path . --script res://tests/ui_fuzz.gd -- [seasons] [seed] [trace]
## A seed makes the whole run repeatable. With "trace", every change of
## state is printed as it happens, so a crash can be placed.

const SCENES: Array[String] = ["res://scenes/ControlRoom.tscn", "res://scenes/Main.tscn"]
## Frames with nothing changing before the run is called stalled.
const STALL_FRAMES := 900
## Seconds one frame may take before the watchdog ends the run. A layout
## that never settles spins inside a single frame until the engine's
## message queue overflows and it crashes; this stops it first, and says
## where the run was.
const FRAME_SECONDS := 4.0

var _rng := RandomNumberGenerator.new()
var _flow: ShowFlow
var _failed := false
var _trace := false
## For the watchdog thread: when the last frame finished (msec), and what
## the run was doing.
var _last_frame := 0
var _doing := ""
var _watchdog := Thread.new()
var _watching := true
var _seen := {}


func _initialize() -> void:
	_run_all()


func _run_all() -> void:
	var args := OS.get_cmdline_user_args()
	var seasons := int(args[0]) if args.size() > 0 else 12
	_rng.seed = int(args[1]) if args.size() > 1 else 20261001
	_trace = args.has("trace")
	ShowFlow.save_dir = ""
	ShowFlow.GameSettings.path = ""
	ShowFlow.test_seed = int(_rng.seed)
	_last_frame = Time.get_ticks_msec()
	_watchdog.start(_watch)
	for path in SCENES:
		await _play(path, seasons)
	var kinds := PackedStringArray(_seen.keys())
	kinds.sort()
	print("saw: %s" % ", ".join(kinds))
	print("FAIL: the run stalled" if _failed else "PASS: %d seasons on each screen" % seasons)
	_watching = false
	_watchdog.wait_to_finish()
	quit(1 if _failed else 0)


## Runs on its own thread: ends the process if a frame never finishes.
func _watch() -> void:
	while _watching:
		OS.delay_msec(250)
		if Time.get_ticks_msec() - _last_frame > int(FRAME_SECONDS * 1000.0):
			printerr("FAIL: a frame never finished (a layout that doesn't settle?) after: %s" % _doing)
			OS.kill(OS.get_process_id())


func _play(path: String, seasons: int) -> void:
	var scene: PackedScene = load(path)
	var screen := scene.instantiate()
	root.add_child(screen)
	await process_frame
	_flow = screen.get("flow")
	var idle := 0
	var last := ""
	while _flow.profile.seasons_played < seasons and not _failed:
		_step()
		await process_frame
		_last_frame = Time.get_ticks_msec()
		var state := _fingerprint()
		idle = idle + 1 if state == last else 0
		if _trace and state != last:
			printerr(state)
		last = state
		if idle > STALL_FRAMES:
			_failed = true
			printerr("STALLED on %s at: %s" % [path.get_file(), state])
	screen.free()
	await process_frame


## Everything that should keep changing while the game is being played.
func _fingerprint() -> String:
	var episode := _flow.episode
	return "%d|%d|%s|%s|%s|%s|%s|%s" % [
		_flow.profile.seasons_played, _flow.profile.seen.size(),
		_flow.network.visible, _flow.story.visible, _flow.overlay.visible, _flow.encounter.visible,
		"-" if _flow.season == null else "%d/%d/%d" % [_flow.season.episode_index, _flow.season.budget, _flow.season.deck.size()],
		"-" if episode == null else "%d/%d/%d/%d" % [episode.room, episode.airtime, episode.hand.size(), int(episode.results()["total"])],
	]


## One thing a player could do next, picked at random.
func _step() -> void:
	# A fatal roll waiting on the kill switch holds the screen busy until
	# it is answered.
	if _flow.encounter.visible and _flow.encounter.plug:
		var pull := _rng.randf() < 0.5
		_note("pulled the plug" if pull else "let it air")
		_flow.encounter.plug_decided.emit(pull)
		return
	if _flow.get("_busy"):
		_flow.set("_skip", true)
		return
	# Now and then, pause and come back.
	if _rng.randf() < 0.01:
		_note("pause")
		_flow.call("_pause")
		_flow.menu.call("_resume")
	if _flow.story.visible and _flow.story.transmission:
		_note("channel 13")
		_flow.story.put_away()
	elif _flow.story.visible:
		_note("story")
		if (_flow.story.get("_close") as Button).text.begins_with("THE END"):
			_note("ending")
		_flow.story.visible = false
		_flow.story.closed.emit()
	elif _flow.network.visible:
		_on_network()
	elif _flow.encounter.visible:
		var options := _flow.episode.encounter_options()
		var open: Array[int] = []
		for index in range(options.size()):
			if options[index]["enabled"]:
				open.append(index)
		_note("encounter %s" % _flow.episode.pending_encounter())
		_flow.call("_on_encounter_chosen", open[_rng.randi_range(0, open.size() - 1)])
	elif _flow.overlay.visible:
		_between_episodes()
	else:
		_in_episode()


func _on_network() -> void:
	var profile := _flow.profile
	# A generous allowance, so the trees get explored.
	profile.royalties += 60
	profile.trust += 1
	profile.trust_total += 1
	for node_id: String in Network.NODES:
		if profile.can_buy(node_id) and _rng.randf() < 0.3:
			_say("buying %s" % node_id)
			_flow.network.call("_buy", node_id)
			_note("bought a node")
	if Story.channel_open(profile) and _rng.randf() < 0.15 and _flow.open_channel():
		return
	if not profile.season_in_progress.is_empty():
		_note("resume")
		_flow.network.resume_season.emit()
		return
	if _rng.randf() < 0.2:
		_note("daily")
		_say("starting the daily")
		_flow.network.start_daily.emit()
		return
	var formats := profile.formats()
	var format := formats[_rng.randi_range(0, formats.size() - 1)]
	var decks := profile.decks()
	var deck := decks[_rng.randi_range(0, decks.size() - 1)]
	_say("starting a %s season with the %s deck" % [format, deck])
	_note("format %s" % format)
	_note("deck %s" % deck)
	_flow.network.start_season.emit(format, deck)


func _between_episodes() -> void:
	var season := _flow.season
	if season.state != Season.State.PLAYING:
		_note("season over")
		_flow.overlay.season_over.emit()
		return
	# The page between episodes, built again now and then as if something
	# on it had been clicked.
	if _rng.randf() < 0.3:
		_note("page again")
		_flow.overlay.call("_compose", true)
	if season.shop_open:
		_note("shop night")
	# The writers' pitch: take one, pass, or leave it.
	if not season.pitch.is_empty():
		var answer := _rng.randf()
		if answer < 0.6 and season.take_pitch(_rng.randi_range(0, season.pitch.size() - 1)):
			_note("took a pitch")
		elif answer < 0.85 and season.pass_pitch():
			_note("passed a pitch")
	# The shop tools on the page itself.
	for tool: String in ["SPIKE", "HOLD", "LET GO"]:
		var button: Button = _find_button(_flow.overlay, tool)
		if button != null and not button.disabled and _rng.randf() < 0.4:
			_note("shop tool %s" % tool)
			button.pressed.emit()
	# The shop's services, some of the time, after a shop night.
	if season.shop_open and _rng.randf() < 0.5:
		var offers := season.shop_offers()
		for card_id: String in offers["cards"]:
			if _rng.randf() < 0.5:
				season.buy_card(card_id)
		if not str(offers["sponsor"]).is_empty():
			season.buy_sponsor(str(offers["sponsor"]))
	if season.shop_open and _rng.randf() < 0.3 and season.reroll():
		_note("reroll")
	# The deck wall, some of the time: look at a card, then cut it, or sew
	# another into it.
	if _flow.overlay.get("_shop") != null and is_instance_valid(_flow.overlay.get("_shop")) and _rng.randf() < 0.6:
		_flow.overlay.call("_show_deck")
		_flow.overlay.call("_on_deck_card", _rng.randi_range(0, season.deck.size() - 1))
		if _rng.randf() < 0.5:
			_flow.overlay.call("_cut_inspected")
		else:
			_flow.overlay.call("_start_stitch")
			for attempt in range(2):
				_flow.overlay.call("_on_deck_card", _rng.randi_range(0, season.deck.size() - 1))
			if _rng.randf() < 0.7:
				_flow.overlay.call("_confirm_stitch")
		_flow.overlay.call("_close_deck")
	if season.deck.any(func(card_id: String) -> bool: return Content.stitched.has(card_id)):
		_note("stitched card in deck")
	for contestant: Contestant in season.group.duplicate():
		if contestant.is_alive() and _rng.randf() < 0.12:
			if season.bribe(contestant):
				_note("bribe")
			elif season.write_out(contestant):
				_note("write out")
	# Sometimes close and reopen the game here: the season comes back.
	if _rng.randf() < 0.1 and not _flow.profile.season_in_progress.is_empty():
		_note("quit to the network")
		_flow.call("_open_network", {})
		return
	if not season.backstage_event.is_empty():
		_note("backstage %s" % season.backstage_event)
		_flow.overlay.call("_show_backstage")
		var options := season.backstage_options()
		var open: Array[int] = []
		for index in range(options.size()):
			if options[index]["enabled"]:
				open.append(index)
		_flow.overlay.call("_on_backstage", open[_rng.randi_range(0, open.size() - 1)])
	_say("casting")
	_flow.overlay.call("_show_casting")
	if _rng.randf() < 0.5 and season.recast():
		_note("second auditions")
		_flow.overlay.call("_show_casting")
	var candidates := season.casting_call()
	var picks: Array[Contestant] = []
	for candidate in candidates:
		if picks.size() < season.open_slots() and _rng.randf() < 0.7:
			picks.append(candidate)
	# Tonight's episode: any of the routes on offer.
	var routes := season.routes()
	season.choose_route(_rng.randi_range(0, routes.size() - 1))
	if season.route > 0:
		for theme: String in routes[season.route]["themes"]:
			_note("route %s" % theme)
	_flow.overlay.next_episode.emit(picks)


func _in_episode() -> void:
	var episode := _flow.episode
	if episode == null:
		return
	for contestant in episode.contestants:
		if contestant.running:
			_note("runner")
		if contestant.on_segment:
			_note("sponsor segment")
		if contestant.hidden:
			_note("covered camera")
		if contestant.escaped:
			_note("escape")
	if not episode.order.is_empty():
		_note("order %s" % episode.order)
	if not episode.cut_in.is_empty() and episode.cut_in_room() < 0:
		_note("cut-in landed")
	# Now and then the whole group turns on the show, so that mutinies,
	# runners and escapes come up far more often than they would in play.
	if _rng.randf() < 0.02:
		_note("agitated")
		for contestant in episode.alive():
			contestant.defiance += 3
	if episode.get("_mutinied"):
		_note("mutiny")
	if not episode.airtime_notes.is_empty():
		_note("airtime note")
	var playable: Array[int] = []
	for index in range(episode.hand.size()):
		if episode.playable(index):
			playable.append(index)
	if playable.is_empty() or _rng.randf() < 0.25:
		_doing = "next room from room %d" % episode.room
		_flow.call("_on_next_pressed")
		return
	var hand_index := playable[_rng.randi_range(0, playable.size() - 1)]
	var data := episode.card(hand_index)
	_doing = "playing %s in room %d" % [episode.hand[hand_index], episode.room]
	_flow.call("_on_card_hovered", hand_index)
	_flow.call("_on_card_pressed", hand_index)
	if str(data["target"]) != "one":
		return
	var targets: Array[int] = []
	for slot in range(episode.contestants.size()):
		if episode.can_play(hand_index, slot):
			targets.append(slot)
	if targets.is_empty():
		# Nobody to aim at: put the card back.
		_flow.call("_on_card_pressed", hand_index)
		return
	_flow.call("_on_contestant_picked", targets[_rng.randi_range(0, targets.size() - 1)])


## With "trace", says what the run is about to do.
func _say(what: String) -> void:
	_doing = what
	if _trace:
		printerr("  " + what)


func _note(kind: String) -> void:
	if _trace and not _seen.has(kind):
		printerr("first: %s" % kind)
	_seen[kind] = true


## The first button under `node` that says `text`, or null.
func _find_button(node: Node, text: String) -> Button:
	for child in node.get_children():
		if child.is_queued_for_deletion():
			continue
		if child is Button and (child as Button).text == text and (child as Button).is_visible_in_tree():
			return child
		var found := _find_button(child, text)
		if found != null:
			return found
	return null
