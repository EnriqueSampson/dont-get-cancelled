extends SceneTree

## Renders screens to PNGs so they can be looked at without playing to them:
## the title screen and the pause menu, each tree's tab on the Network, a
## crowded casting call, and every room's backdrop. It never touches the save. It needs a real renderer, so run it
## without --headless (a window opens for a moment):
##   godot --path . --script res://tests/ui_shots.gd -- <folder>
## Add "figures" after the folder for the contestant models alone.

const ContestantFigure := preload("res://scripts/models/contestant_figure.gd")

const SIZE := Vector2i(1280, 800)

## The viewport the game screen being photographed is in.
var _screen: SubViewport
const ROOM_SIZE := Vector2(735, 250)


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := str(args[0]) if args.size() > 0 else "user://shots"
	DirAccess.make_dir_recursive_absolute(folder)
	# Godot stops drawing a window that is hidden behind others, which it
	# will be if someone is using the machine. So the window is made small,
	# kept on top in a corner, and everything is drawn into viewports of its
	# own size instead.
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	DisplayServer.window_set_size(Vector2i(220, 60))
	DisplayServer.window_set_position(DisplayServer.screen_get_usable_rect().position + Vector2i(8, 8))
	DisplayServer.window_set_title("Taking pictures of Don't Get Cancelled...")
	# The screens are run for their pictures: keep them quiet.
	ShowFlow.GameSettings.path = ""
	ShowFlow.GameSettings.volume = 0.0
	AudioServer.set_bus_mute(0, true)
	await _figures(folder)
	await _sponsors(folder)
	if args.size() > 1 and str(args[1]) == "figures":
		quit()
		return
	# The title screen with one save well under way, one new and one empty,
	# then the pause menu. The saves are in a folder of their own, removed
	# afterwards.
	var saves := "user://shots_saves_%d" % (randi() % 1000000)
	var veteran := Profile.load_from(Profile.slot_path(saves, 1))
	veteran.royalties = 212
	veteran.seasons_played = 7
	veteran.renewals = 2
	for node_id: String in ["budget1", "sales1", "sales2", "precision", "heal", "cutting", "backlot", "editbay", "agency", "scout1"]:
		veteran.bought.append(node_id)
	var under_way := Season.new(5, veteran)
	under_way.episode_index = 2
	veteran.season_in_progress = under_way.to_dict()
	veteran.save()
	Profile.load_from(Profile.slot_path(saves, 2)).save()
	ShowFlow.GameSettings.path = ""
	var title := ShowFlow.MenuOverlay.new()
	var title_viewport := _viewport(SIZE, title)
	title.show_title(saves, 1)
	await _save_and_keep(title_viewport, "%s/title.png" % folder)
	for page: String in ["new", "load", "settings", "credits", "show"]:
		title.call("_show_page", page)
		await _save_and_keep(title_viewport, "%s/title_%s.png" % [folder, page])
	title_viewport.queue_free()
	var pause := ShowFlow.MenuOverlay.new()
	var pause_viewport := _viewport(SIZE, pause)
	pause.show_pause("Leaving now restarts this episode from its casting call.")
	await _save(pause_viewport, "%s/pause.png" % folder)
	var desk: ColorRect = ShowFlow.MenuOverlay.SoundOverlay.new()
	var desk_viewport := _viewport(SIZE, desk)
	desk.call("open")
	await _save(desk_viewport, "%s/sound_desk.png" % folder)
	for file in DirAccess.get_files_at(saves):
		DirAccess.remove_absolute("%s/%s" % [saves, file])
	DirAccess.remove_absolute(saves)
	# The Network, as someone a few purchases into every tree.
	var profile := Profile.new()
	profile.royalties = 135
	profile.seasons_played = 2
	for node_id: String in ["budget1", "sales1", "precision", "heal", "backlot", "editbay", "party", "rigging", "sets1", "hr", "agency", "scout1", "widernet", "headhunters", "physicals", "yourdesk", "moneyshot", "adrates", "sharper", "softlaunch", "kit_wired", "kit_slowburn", "writers", "pitching", Network.RESISTANCE_ROOT, "solidarity"]:
		profile.bought.append(node_id)
	profile.ranks = {"budget1": 2, "moneyshot": 3}
	for tab: String in Network.TREES:
		var network := NetworkOverlay.new()
		var viewport := _viewport(SIZE, network)
		network.set("_tab", tab)
		network.show_network(profile, {})
		# A node that puts something in the room, described.
		if tab == "desk":
			network.call("_describe", "yourdesk")
		await _save(viewport, "%s/network_%s.png" % [folder, tab])
	# A veteran's Network: the whole sweeps ladder open, the top level picked.
	profile.renewals = 9
	profile.sweeps_cleared = Content.SWEEPS.size()
	profile.history.append({"season": 9, "renewed": true})
	var laddered := NetworkOverlay.new()
	var laddered_viewport := _viewport(SIZE, laddered)
	laddered.set("_tab", "network")
	laddered.set("_sweeps", Content.SWEEPS.size())
	laddered.show_network(profile, {})
	await _save(laddered_viewport, "%s/network_sweeps.png" % folder)
	profile.renewals = 0
	profile.sweeps_cleared = 0
	profile.history.clear()
	# The One-Man Show picked, with his quirks to take away.
	profile.solo["quirks"] = [{"id": "monkey", "how": "Broke at 3 HP or less (season 2, episode 4)."}, {"id": "mute", "how": ""}, {"id": "thick_skin", "how": ""}]
	var his := NetworkOverlay.new()
	var his_viewport := _viewport(SIZE, his)
	his.set("_tab", "network")
	his.set("_format", Content.Solo.FORMAT)
	his.show_network(profile, {})
	await _save(his_viewport, "%s/network_oneman.png" % folder)
	profile.solo = Profile.fresh_solo_record()
	# Every card in the game, as the shop shows it, sorted by kind.
	var card_sheet := ColorRect.new()
	card_sheet.color = BroadcastTheme.STUDIO
	card_sheet.theme = BroadcastTheme.build()
	card_sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	var flow_of_cards := HFlowContainer.new()
	flow_of_cards.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	flow_of_cards.add_theme_constant_override("h_separation", 6)
	flow_of_cards.add_theme_constant_override("v_separation", 6)
	card_sheet.add_child(flow_of_cards)
	var card_ids: Array = Content.CARDS.keys()
	card_ids.sort_custom(func(a: String, b: String) -> bool: return Content.kind_of(Content.CARDS[a]) + a < Content.kind_of(Content.CARDS[b]) + b)
	for card_id: String in card_ids:
		flow_of_cards.add_child(DeskPanel.card(Content.CARDS[card_id], {"tag": "$%d" % int(Content.CARDS[card_id]["price"])}))
	await _save(_viewport(Vector2i(1820, 1240), card_sheet), "%s/cards.png" % folder)
	# The busiest casting call there is: everything owned, nine candidates.
	var everything := Profile.new()
	for node_id: String in Network.NODES:
		if not everything.bought.has(node_id):
			everything.bought.append(node_id)
	var casting := ResultsOverlay.new()
	var casting_viewport := _viewport(SIZE, casting)
	casting.show_casting(Season.new(52, everything))
	await _save(casting_viewport, "%s/casting.png" % folder)
	# Mid-season: three survivors in the green room, two of them stars with a
	# grudge, and two chairs to fill.
	var midseason := Season.new(53, everything)
	for index in range(3):
		var survivor: Contestant = midseason.cast.pop_back()
		survivor.fame = 2 if index < 2 else 0
		survivor.defiance = 3 if index < 2 else 0
		survivor.hp = maxi(1, survivor.max_hp - 4)
		midseason.group.append(survivor)
	midseason.episode_index = 2
	var later := ResultsOverlay.new()
	var later_viewport := _viewport(SIZE, later)
	later.show_casting(midseason)
	await _save(later_viewport, "%s/casting_midseason.png" % folder)
	# Every room, six to a sheet.
	var room_ids: Array = Content.ROOMS.keys()
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for sheet in range(ceili(room_ids.size() / 6.0)):
		var board := ColorRect.new()
		board.color = Color("0b0a12")
		var viewport := _viewport(Vector2i(1500, 790), board)
		board.size = Vector2(viewport.size)
		for index in range(6):
			if sheet * 6 + index >= room_ids.size():
				break
			var room_id := str(room_ids[sheet * 6 + index])
			var rooms: Array[String] = [room_id, room_id, room_id, room_id]
			var episode := Episode.new(CastGenerator.roll_cast(5, rng), ["laser"] as Array[String], [], rng, rooms)
			var stage := StageView.new()
			stage.position = Vector2(10.0 + (index % 2) * 745.0, 10.0 + floorf(index / 2.0) * 260.0)
			stage.size = ROOM_SIZE
			board.add_child(stage)
			stage.show_episode(episode)
			stage.say(index % 5, Story.bark("idle", episode.contestants[index % 5], rng))
			episode.contestants[(index + 2) % 5].defiance = 3
			stage.sync_all()
		await _save(viewport, "%s/rooms_%d.png" % [folder, sheet + 1])
	# Every hazard, a card that brings it on each: waiting through the spin,
	# then mid-strike, six to a sheet.
	var shown: Array[String] = []
	var hazard_cards: Array[String] = []
	for card_id: String in StageView.StageHazards.CARDS:
		var kind := str(StageView.StageHazards.CARDS[card_id])
		if not shown.has(kind):
			shown.append(kind)
			hazard_cards.append(card_id)
	hazard_cards.append("tack")
	for moment: String in ["cue", "strike"]:
		for sheet in range(ceili(hazard_cards.size() / 6.0)):
			var board := ColorRect.new()
			board.color = Color("0b0a12")
			var viewport := _viewport(Vector2i(1500, 790), board)
			board.size = Vector2(viewport.size)
			for index in range(6):
				if sheet * 6 + index >= hazard_cards.size():
					break
				var card_id := hazard_cards[sheet * 6 + index]
				var rooms: Array[String] = ["green", "green", "green", "green", "green"]
				var episode := Episode.new(CastGenerator.roll_cast(3, rng), ["laser"] as Array[String], [], rng, rooms)
				var stage := StageView.new()
				stage.position = Vector2(10.0 + (index % 2) * 745.0, 10.0 + floorf(index / 2.0) * 260.0)
				stage.size = ROOM_SIZE
				board.add_child(stage)
				stage.show_episode(episode)
				var on: Array[int] = []
				on.assign([0, 1, 2] if str(Content.CARDS[card_id]["target"]) == "all" else [1])
				stage.cue_hazard(card_id, on)
				stage.set("_hazard", {"kind": StageView.StageHazards.kind_of(card_id), "slots": on, "age": 1.2 if moment == "cue" else 1.32, "struck": -1.0 if moment == "cue" else 1.2})
				stage.set_process(false)
				stage.queue_redraw()
				var caption := Label.new()
				caption.text = "%s  ·  %s" % [Content.CARDS[card_id]["name"], StageView.StageHazards.kind_of(card_id)]
				caption.position = stage.position + Vector2(60.0, 4.0)
				caption.add_theme_color_override("font_color", BroadcastTheme.GOLD)
				board.add_child(caption)
			await _save(viewport, "%s/hazards_%s_%d.png" % [folder, moment, sheet + 1])
	# The corridor, with each thing a group can find in it, six to a sheet.
	var finds: Array = StageView.StageSet.CORRIDOR_FINDS.keys()
	for sheet in range(ceili(finds.size() / 6.0)):
		var board := ColorRect.new()
		board.color = Color("0b0a12")
		var viewport := _viewport(Vector2i(1500, 790), board)
		board.size = Vector2(viewport.size)
		for index in range(6):
			if sheet * 6 + index >= finds.size():
				break
			var rooms: Array[String] = ["green", "green", "green", "green"]
			var episode := Episode.new(CastGenerator.roll_cast(5, rng), ["laser"] as Array[String], [], rng, rooms)
			var stage := StageView.new()
			stage.position = Vector2(10.0 + (index % 2) * 745.0, 10.0 + floorf(index / 2.0) * 260.0)
			stage.size = ROOM_SIZE
			board.add_child(stage)
			stage.show_episode(episode)
			stage.show_encounter(str(finds[sheet * 6 + index]))
			stage.sync_all()
		await _save(viewport, "%s/corridors_%d.png" % [folder, sheet + 1])
	# Both game screens, a few rooms into a seeded episode, and the pages
	# that come up over them, each in a viewport the size of the game's window.
	ShowFlow.save_dir = ""
	ShowFlow.test_seed = 7
	for scene_path: String in ["res://scenes/ControlRoom.tscn", "res://scenes/Main.tscn"]:
		var tag := scene_path.get_file().get_basename().to_lower()
		var scene: PackedScene = load(scene_path)
		var screen := scene.instantiate()
		_screen = SubViewport.new()
		_screen.size = SIZE
		_screen.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(_screen)
		_screen.add_child(screen)
		await process_frame
		var flow: ShowFlow = screen.get("flow")
		# A new showrunner's corner, behind the chair: moving boxes.
		if tag == "controlroom":
			await _shoot_corner(screen, flow, "%s/controlroom_corner_new.png" % folder)
		# The first day: straight to the desk with Dot. A step to read; a card
		# she wants played, pointed at (its airtime lit); the corridor; and
		# her notes on the ratings and the casting call.
		ShowFlow.force_orientation = true
		flow.call("_begin_first_day")
		await _shoot("%s/%s_first_day.png" % [folder, tag])
		for read in range(3):
			flow.coach.emit_signal("ok_pressed")
		flow.call("_on_card_pressed", flow.episode.hand.find("blade"))
		flow.call("_on_contestant_picked", 0)
		await _skip_roll(flow)
		flow.coach.emit_signal("ok_pressed")
		flow.call("_on_card_hovered", flow.episode.hand.find("pit"))
		await _shoot("%s/%s_first_day_play.png" % [folder, tag])
		flow.call("_on_card_pressed", flow.episode.hand.find("pit"))
		flow.call("_on_contestant_picked", 1)
		await _skip_roll(flow)
		flow.coach.emit_signal("ok_pressed")
		flow.call("_on_card_pressed", flow.episode.hand.find("laser"))
		flow.call("_on_contestant_picked", 2)
		await _skip_roll(flow)
		flow.call("_on_next_pressed")
		await _skip_roll(flow)
		await _shoot("%s/%s_first_day_room.png" % [folder, tag])
		flow.coach.emit_signal("ok_pressed")
		await _shoot("%s/%s_first_day_defiance.png" % [folder, tag])
		flow.coach.emit_signal("ok_pressed")
		flow.coach.emit_signal("ok_pressed")
		flow.call("_on_next_pressed")
		await _skip_roll(flow)
		await _shoot("%s/%s_first_day_corridor.png" % [folder, tag])
		flow.call("_on_encounter_chosen", 2)
		await _skip_roll(flow)
		while not flow.episode.is_last_room():
			flow.call("_on_next_pressed")
			await _skip_roll(flow)
		await _shoot("%s/%s_first_day_last.png" % [folder, tag])
		flow.coach.emit_signal("ok_pressed")
		for contestant in flow.episode.alive():
			contestant.spectacle = 30.0
		flow.call("_on_next_pressed")
		await _skip_roll(flow)
		await _shoot("%s/%s_first_day_ratings.png" % [folder, tag])
		# One page: the ratings, then the casting call and the storyboard
		# further down it.
		await _scroll_page(flow, 0.6)
		await _shoot("%s/%s_first_day_casting.png" % [folder, tag])
		await _scroll_page(flow, 1.0)
		await _shoot("%s/%s_first_day_routes.png" % [folder, tag])
		ShowFlow.force_orientation = false
		for node_id: String in Network.NODES:
			if not flow.profile.bought.has(node_id):
				flow.profile.bought.append(node_id)
		flow.profile_changed.emit()
		flow.network.start_season.emit("standard")
		flow.season.sponsors = ["splat", "ruler", "riot"]
		flow.season.deck.assign(["blade", "laser", "frost", "guilt", "finisher", "hose", "taser", "bandage", "scapegoat", "mystery", "pit", "razor"])
		# A season opens on its departments, then the casting call.
		await _shoot("%s/%s_departments.png" % [folder, tag])
		flow.overlay.call("_show_casting")
		await _shoot("%s/%s_casting.png" % [folder, tag])
		# Tonight's episode: the dangerous route, so the night has a theme.
		flow.overlay.call("_pick_route", 2)
		flow.overlay.call("_show_routes")
		await _scroll_page(flow, 1.0)
		await _shoot("%s/%s_routes.png" % [folder, tag])
		flow.call("_start_episode")
		var episode := flow.episode
		episode.contestants[0].hp = 1
		episode.contestants[0].spectacle = 14.0
		episode.contestants[0].fame = 3
		episode.contestants[0].defiance = 3
		episode.contestants[1].hp = 6
		episode.contestants[1].bleed = 1
		episode.contestants[1].wet = true
		episode.contestants[1].spectacle = 9.0
		episode.contestants[2].hp = 0
		episode.contestants[3].on_segment = true
		episode.hand.assign(["blade", "laser", "frost", "guilt", "finisher", "ovation", "stunt", "bigredbutton"])
		# The grudge-holder has something planned for the next room.
		episode.contestants[0].plan = "sabotage"
		# A night the audience is already buzzing about, and a sponsor that grows.
		episode.buzz = 1.35
		flow.season.sponsors = ["splat", "tally", "riot"]
		flow.season.moments = 3
		flow.call("_refresh")
		# Someone speaking, over the room's rule.
		flow.programme.stage.say(1, "Can I phone a friend?")
		await _shoot("%s/%s_episode.png" % [folder, tag])
		await _shoot_moments(flow, "%s/%s" % [folder, tag])
		flow.call("_on_card_pressed", 0)
		await _shoot("%s/%s_card_chosen.png" % [folder, tag])
		flow.call("_on_card_pressed", 0)
		episode.encounters = {0: "straggler"}
		flow.call("_on_next_pressed")
		await _skip_roll(flow)
		await _shoot("%s/%s_encounter.png" % [folder, tag])
		flow.call("_on_encounter_chosen", 3)
		for frame in range(80):
			if flow.encounter.visible and flow.encounter.plug:
				flow.encounter.plug_decided.emit(false)
			flow.set("_skip", true)
			await process_frame
		# A fatal roll, held on the kill switch, and then the plug pulled.
		var doomed := episode.contestants[1]
		doomed.hp = 3
		doomed.shielded = false
		doomed.perk = "plain"
		episode.plugs_left = 1
		episode.hand.assign(["wrecking", "laser", "pit"])
		episode.airtime = 3
		flow.call("_play", 0, 1)
		for frame in range(120):
			if flow.encounter.visible:
				break
			flow.set("_skip", true)
			await process_frame
		await _shoot("%s/%s_kill_switch.png" % [folder, tag])
		flow.encounter.plug_decided.emit(true)
		for frame in range(12):
			await process_frame
		await _shoot("%s/%s_plug_pulled.png" % [folder, tag])
		for frame in range(80):
			flow.set("_skip", true)
			await process_frame
		for contestant in episode.alive():
			contestant.spectacle += 40.0
		while not episode.is_last_room():
			episode.next_room()
		flow.call("_wrap_episode")
		flow.season.budget = 180
		flow.season.can_cut = true
		flow.season.can_stitch = true
		await _shoot("%s/%s_ratings.png" % [folder, tag])
		# The same page after a shop night.
		flow.season.shop_open = true
		flow.overlay.show_between(flow.season)
		await _shoot("%s/%s_shop.png" % [folder, tag])
		# The same shop under the writers' pitch, with the spike and the hold.
		flow.season.pitch.assign(["toaster", "laser", "leeches"])
		flow.season.spikes = 1
		flow.season.hold_slots = 1
		flow.season.held.assign(["salt"])
		flow.overlay.show_between(flow.season)
		await _shoot("%s/%s_shop_pitch.png" % [folder, tag])
		flow.season.pitch.clear()
		flow.season.spikes = 0
		flow.season.hold_slots = 0
		flow.season.held.clear()
		# The deck wall: looking at one card, then halfway through a stitch.
		flow.overlay.call("_show_deck")
		flow.overlay.call("_on_deck_card", 9)
		await _shoot("%s/%s_deck.png" % [folder, tag])
		flow.overlay.call("_start_stitch")
		flow.overlay.call("_on_deck_card", 2)
		await _shoot("%s/%s_deck_stitch.png" % [folder, tag])
		flow.overlay.call("_close_deck")
		if not flow.season.backstage_event.is_empty():
			flow.overlay.call("_show_backstage")
			await _scroll_page(flow, 0.45)
			await _shoot("%s/%s_backstage.png" % [folder, tag])
		# The finale's page.
		var episode_now := flow.season.episode_index
		flow.season.episode_index = flow.season.episode_count() - 1
		flow.overlay.call("_show_routes")
		await _scroll_page(flow, 1.0)
		await _shoot("%s/%s_finale.png" % [folder, tag])
		flow.season.episode_index = episode_now
		flow.overlay.call("_show_casting")
		flow.handbook.toggle()
		await _shoot("%s/%s_handbook.png" % [folder, tag])
		flow.handbook.toggle()
		await _shoot_one_man(flow, "%s/%s" % [folder, tag])
		# The same corner with every tree bought and three renewals.
		if tag == "controlroom":
			flow.profile.renewals = 3
			flow.profile.seen.append("camera")
			await _shoot_corner(screen, flow, "%s/controlroom_corner_full.png" % folder)
			# Channel 13: a transmission over the corner, then the set left on it.
			flow.profile.seen.append("channel")
			var camera: Camera3D = screen.get("_camera")
			camera.rotation.y = PI
			flow.open_channel()
			await _shoot("%s/controlroom_channel13.png" % folder)
			flow.story.visible = false
			await _shoot("%s/controlroom_corner_13.png" % folder)
			# The season history, a few seasons in.
			var kept := flow.profile.history.duplicate()
			for number in range(6, 0, -1):
				flow.profile.history.append({"season": number, "renewed": number % 3 != 0, "deck": ["house", "wired", "slowburn"][number % 3], "departments": ["surgery", "casino"] if number % 2 == 0 else ["blood", "bigtop"], "sweeps": maxi(0, number - 3), "viewers": 700000 + number * 90000, "deaths": number % 4, "royalties": 90 + number * 12, "episodes": [[260000, 115000], [210000, 170000], [300000, 230000], [280000, 300000] if number % 3 == 0 else [410000, 300000], [520000, 370000]]})
			flow.story.show_history(flow.profile)
			await _shoot("%s/controlroom_history.png" % folder)
			flow.story.put_away()
			flow.profile.history.assign(kept)
			# Getting up from the desk: the rebel walk at the open door, and the
			# loyal walk looking back at someone new in your chair.
			flow.story.visible = false
			flow.ending_over.emit()
			var walk: EndingWalk = screen.get("_ending")
			for ending: String in ["rebel", "loyal"]:
				flow.set("_skip", false)
				screen.call("_play_ending", ending)
				var frames := 0
				while walk.playing and frames < 3000:
					frames += 1
					await process_frame
					var ready := walk.door_open() if ending == "rebel" else walk.fade.color.a > 0.0
					if ready:
						# The door the rest of the way open.
						for settle in range(30 if ending == "rebel" else 0):
							await process_frame
						_screen.get_texture().get_image().save_png("%s/controlroom_walk_%s.png" % [folder, ending])
						break
				flow.set("_skip", true)
				while walk.playing:
					await process_frame
				flow.set("_skip", false)
				flow.ending_over.emit()
		_screen.free()
		await process_frame
	print("saved to %s" % ProjectSettings.globalize_path(folder))
	quit()


## The contestant model in every state the stage shows, across the suits,
## skins and haircuts: two rows, a wide shot and the same from the stage's
## raised camera.
func _figures(folder: String) -> void:
	const STATES: Array = [["idle", 0.6, "calm"], ["walk", 0.0, "calm"], ["brace", 0.0, "scared"], ["hit", 0.09, "scared"], ["low", 1.0, "low"], ["brink", 0.0, "scared"], ["cheer", 0.25, "calm"], ["idle", 0.0, "stare"], ["run", 0.0, "scared"], ["death", 0.62, "out"], ["death", 0.62, "dead"]]
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1800, 460)
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var world := Node3D.new()
	viewport.add_child(world)
	var surroundings := WorldEnvironment.new()
	surroundings.environment = Environment.new()
	surroundings.environment.background_mode = Environment.BG_COLOR
	surroundings.environment.background_color = Color("14301f")
	surroundings.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	surroundings.environment.ambient_light_color = Color(0.75, 0.75, 0.85)
	surroundings.environment.ambient_light_energy = 0.45
	world.add_child(surroundings)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-42.0, 24.0, 0.0)
	key_light.shadow_enabled = true
	key_light.light_energy = 0.75
	world.add_child(key_light)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60.0, 30.0)
	ground.mesh = plane
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color("1f4a30")
	ground.material_override = ground_material
	world.add_child(ground)
	var camera := Camera3D.new()
	camera.fov = 20.0
	camera.position = Vector3(0.0, 1.9, 15.0)
	camera.rotation_degrees = Vector3(-3.0, 0.0, 0.0)
	world.add_child(camera)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var types: Array[String] = []
	types.assign(Content.TYPES.keys())
	var people := CastGenerator.roll_cast(60, rng, [], types, 11)
	for index in range(STATES.size()):
		var figure: Node3D = ContestantFigure.new()
		world.add_child(figure)
		# The two on the floor need a body's length each.
		figure.position = Vector3(index * 1.6 - 9.4 + maxf(0.0, index - 9.0) * 1.3, 0.0, 0.0)
		figure.call("dress", StageView.look_of(people[index]), index % 5 + 1)
		figure.call("hold", STATES[index][0], STATES[index][1])
		figure.call("face", STATES[index][2])
		if STATES[index][2] == "dead":
			figure.call("wash", 0.65, Color.WHITE, 0.0)
	await _save_and_keep(viewport, "%s/figures.png" % folder)
	camera.position = Vector3(-4.2, 3.4, 6.2)
	camera.rotation_degrees = Vector3(-22.0, -16.0, 0.0)
	camera.fov = 38.0
	await _save_and_keep(viewport, "%s/figures_raised.png" % folder)
	# A crowd of them, to see how far the wardrobe goes: as models, then
	# drawn, then the rare arrivals drawn.
	for child in world.get_children():
		if child.get_script() == ContestantFigure:
			child.queue_free()
	for index in range(24):
		var figure: Node3D = ContestantFigure.new()
		world.add_child(figure)
		figure.position = Vector3((index % 12) * 1.55 - 8.5, 0.0, -3.4 if index < 12 else 0.0)
		figure.call("dress", StageView.look_of(people[index + 11]), index % 5 + 1)
		figure.call("hold", "idle", 0.3 + index * 0.1)
	camera.position = Vector3(0.0, 3.2, 14.0)
	camera.rotation_degrees = Vector3(-9.0, 0.0, 0.0)
	camera.fov = 26.0
	await _save(viewport, "%s/wardrobe_models.png" % folder)
	var crowd := FigureSheet.new()
	crowd.people = people
	await _save(_viewport(Vector2i(1500, 640), crowd), "%s/wardrobe_drawn.png" % folder)
	var eggs := FigureSheet.new()
	var Wardrobe := StageView.Wardrobe
	for egg: String in Wardrobe.EGGS:
		var arrival := Contestant.new()
		arrival.display_name = egg
		arrival.look = Wardrobe.of_name(egg)
		arrival.look.merge(Wardrobe.EGGS[egg]["look"], true)
		eggs.people.append(arrival)
	for gear: String in Content.GEAR:
		var carrier := Contestant.new()
		carrier.display_name = gear
		carrier.look = Wardrobe.of_name(gear)
		carrier.gear = gear
		eggs.people.append(carrier)
	eggs.captions = true
	await _save(_viewport(Vector2i(1500, 330), eggs), "%s/wardrobe_eggs_and_props.png" % folder)


## A sheet of drawn figures, twenty to a row.
class FigureSheet:
	extends ColorRect

	var people: Array[Contestant] = []
	var captions := false

	func _init() -> void:
		color = Color("14301f")

	func _draw() -> void:
		for index in range(people.size()):
			var at := Vector2(40.0 + (index % 20) * 73.0, 150.0 + floorf(index / 20.0) * 160.0)
			draw_set_transform(at, 0.0, Vector2(1.15, 1.15))
			var look := StageView.look_of(people[index])
			var faces: Array[String] = ["calm", "calm", "scared", "low", "calm"]
			StageView.WardrobeArt.paint_figure(self, look, faces[index % faces.size()], str(index % 5 + 1), BroadcastTheme.HEADLINE_FONT, 30.0, 0.0, index % 7 == 3)
			if captions:
				draw_set_transform(at)
				draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(-34.0, 18.0), people[index].display_name, HORIZONTAL_ALIGNMENT_CENTER, 68.0, 11, Color.WHITE)
		draw_set_transform(Vector2.ZERO)


func _save_and_keep(viewport: SubViewport, path: String) -> void:
	for frame in range(4):
		await process_frame
	viewport.get_texture().get_image().save_png(path)


## Turns the control room's chair to the corner behind it, with nothing
## over the room, and saves it.
func _shoot_corner(screen: Node, flow: ShowFlow, path: String) -> void:
	for panel: Control in [flow.network, flow.overlay, flow.story, flow.encounter]:
		panel.visible = false
	flow.profile_changed.emit()
	var camera: Camera3D = screen.get("_camera")
	var facing := camera.rotation.y
	camera.rotation.y = PI
	await _shoot(path)
	camera.rotation.y = facing


## Saves what the window is showing, after giving it time to settle.
## Skips whatever roll or walk is playing out on `flow`.
## The One-Man Show (a prototype format): its storyboard, him mid-episode
## with a card hovered, his talk in the corridor, a panic, and the results
## when he remembers something. `prefix` is the folder and the screen's tag.
func _shoot_one_man(flow: ShowFlow, prefix: String) -> void:
	flow.overlay.visible = false
	flow.story.visible = false
	# His first day: Dot again, on his wall.
	ShowFlow.force_orientation = true
	flow.network.start_season.emit(Content.Solo.FORMAT, "house", 0)
	flow.coach.emit_signal("ok_pressed")
	await _shoot("%s_oneman_first_day.png" % prefix)
	flow.coach.emit_signal("skip_pressed")
	ShowFlow.force_orientation = false
	flow.profile.solo["seasons"] = 1
	flow.network.start_season.emit(Content.Solo.FORMAT, "house", 0)
	await _shoot("%s_oneman_routes.png" % prefix)
	flow.call("_start_episode")
	var solo := flow.episode
	var man := solo.him()
	man.hp = 7
	man.nerve = 2
	man.spectacle = 12.0
	solo.his_trust = 2
	solo.call("_will", "dare")
	solo.hand.assign(["jumpscare", "blade", "pie", "peptalk", "letter", "dangle", "laser", "obituary"])
	flow.call("_refresh")
	flow.programme.stage.say(0, str(Content.Solo.INTENT_LINES["dare"]))
	flow.call("_on_card_hovered", 0)
	await _shoot("%s_oneman.png" % prefix)
	flow.call("_on_card_hovered", -1)
	# He remembers the vat, so he talks to you in the corridor.
	solo.memories.append("vat")
	solo.encounters = {solo.room: "first_words"}
	flow.call("_on_next_pressed")
	await _skip_roll(flow)
	await _shoot("%s_oneman_talk.png" % prefix)
	flow.call("_on_encounter_chosen", 0)
	await _skip_roll(flow)
	# A fright that takes the last of his nerve.
	man.nerve = 1
	solo.hand.assign(["vent", "blade"])
	solo.airtime = 3
	flow.call("_on_card_pressed", 0)
	for frame in range(20):
		await process_frame
	await _shoot("%s_oneman_panic.png" % prefix)
	await _skip_roll(flow)
	# Return to Monkey: hunched over, with a banana's peel in your hand.
	solo.quirks.assign(["monkey", "showboat", "thick_skin"])
	solo.hand.append(Content.Solo.BANANA_CARD)
	flow.call("_refresh")
	flow.programme.stage.react(0, "banana", 0, "", "slash")
	for frame in range(12):
		await process_frame
	await _shoot("%s_oneman_monkey.png" % prefix)
	# His file, with a quirk just in.
	flow.season.solo_record["quirks"] = [{"id": "monkey", "how": "Broke at 3 HP or less (season 2, episode 4)."}, {"id": "thick_skin", "how": "Rose to his breaking point (season 1, episode 3)."}]
	flow.season.solo_record["quirks_seen"] = ["thick_skin"]
	flow.season.solo_record["memories"] = ["vat", "back_office"]
	flow.season.solo_record["deaths"] = 2
	# Dressed: a lanyard from the back office and a cap from the shop.
	flow.season.solo_record["wardrobe"] = ["labcoat", "lanyard", "cap"]
	flow.season.solo_record["worn"] = ["lanyard", "cap"]
	solo.him().look = flow.season.his_look()
	flow.programme.stage.recast(solo)
	flow.call("_refresh")
	await _shoot("%s_oneman_wall.png" % prefix)
	flow.open_file()
	await _shoot("%s_oneman_file.png" % prefix)
	flow.file.call("close")
	while not flow.episode.is_last_room():
		flow.call("_on_next_pressed")
		await _skip_roll(flow)
		if flow.encounter.visible:
			flow.call("_on_encounter_chosen", 1)
			await _skip_roll(flow)
	man.hp = 1
	flow.season.warnings = 1
	flow.season.solo_record["memories"] = ["vat", "back_office"]
	flow.set("_memories_before", ["vat"])
	flow.call("_wrap_episode")
	await _shoot("%s_oneman_results.png" % prefix)
	flow.season.shop_open = true
	flow.overlay.show_between(flow.season)
	await _shoot("%s_oneman_shop.png" % prefix)
	flow.overlay.visible = false
	# Back to the group's wall for whatever is shot next.
	flow.season = Season.new(3, flow.profile)
	flow.season_changed.emit()


## Scrolls the page between episodes to `where`: 0 its top, 1 its foot.
func _scroll_page(flow: ShowFlow, where: float) -> void:
	await process_frame
	await process_frame
	var scroll: ScrollContainer = flow.overlay.get("_scroll")
	scroll.scroll_vertical = roundi(where * (scroll.get_v_scroll_bar().max_value - scroll.size.y))


func _skip_roll(flow: ShowFlow) -> void:
	for frame in range(240):
		if not flow.get("_busy"):
			return
		flow.set("_skip", true)
		await process_frame


## The show's big moments and the room's moods (scripts/fx/): a hit that
## leaves someone at exactly 1 HP (action lines, a shockwave, then the
## sunburst), the held breath before a roll that could kill lands, and a
## death on air. Timed by the clock, not frames: the room can be slow to draw
## without a graphics card. `prefix` is the folder and the screen's tag.
func _shoot_moments(flow: ShowFlow, prefix: String) -> void:
	var stage := flow.programme.stage
	var target := flow.episode.contestants[1]
	var hp := target.hp
	var gasp := target.gasp
	target.hp = 1
	# A nail-biter: the full jackpot is what the sunburst is for.
	target.gasp = Content.NAILBITER_GASP
	stage.react(1, "hit", 5, "-5", "slash")
	await _wait_seconds(0.12)
	_screen.get_texture().get_image().save_png("%s_impact.png" % prefix)
	await _wait_seconds(0.45)
	_screen.get_texture().get_image().save_png("%s_sunburst.png" % prefix)
	await _wait_seconds(1.2)
	flow.programme.hush()
	await _wait_seconds(0.9)
	_screen.get_texture().get_image().save_png("%s_dread.png" % prefix)
	flow.programme.land("-9", "DIED ON AIR", BroadcastTheme.DANGER)
	stage.react(2, "death", 0, "", "slash")
	await _wait_seconds(0.35)
	_screen.get_texture().get_image().save_png("%s_death.png" % prefix)
	await _wait_seconds(2.6)
	target.hp = hp
	target.gasp = gasp
	flow.call("_refresh")


func _wait_seconds(seconds: float) -> void:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame


func _shoot(path: String) -> void:
	for frame in range(20):
		await process_frame
	_screen.get_texture().get_image().save_png(path)


## Every sponsor's logo, with its name under it.
class SponsorSheet:
	extends Control

	const SponsorArt := preload("res://scripts/ui/sponsor_art.gd")
	const ACROSS := 7
	const CELL := Vector2(170, 104)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), BroadcastTheme.STUDIO)
		var ids: Array = Content.SPONSORS.keys()
		for index in range(ids.size()):
			var at := Vector2(10.0 + (index % ACROSS) * CELL.x, 10.0 + (index / ACROSS) * CELL.y)
			SponsorArt.paint(self, str(ids[index]), Rect2(at, Vector2(CELL.x - 12.0, 62.0)))
			draw_string(BroadcastTheme.HEADLINE_FONT, at + Vector2(0.0, 80.0), str(Content.SPONSORS[ids[index]]["name"]).to_upper(), HORIZONTAL_ALIGNMENT_CENTER, CELL.x - 12.0, 12, BroadcastTheme.TEXT)


func _sponsors(folder: String) -> void:
	var sheet := SponsorSheet.new()
	var rows := ceili(Content.SPONSORS.size() / float(SponsorSheet.ACROSS))
	var extent := Vector2i(roundi(SponsorSheet.ACROSS * SponsorSheet.CELL.x + 10.0), roundi(rows * SponsorSheet.CELL.y + 12.0))
	sheet.size = extent
	await _save(_viewport(extent, sheet), "%s/sponsors.png" % folder)


func _viewport(extent: Vector2i, content: Control) -> SubViewport:
	var viewport := SubViewport.new()
	viewport.size = extent
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	viewport.add_child(content)
	return viewport


## Lets the layout settle, saves the picture, and clears the viewport away.
func _save(viewport: SubViewport, path: String) -> void:
	for frame in range(8):
		await process_frame
	viewport.get_texture().get_image().save_png(path)
	viewport.queue_free()
