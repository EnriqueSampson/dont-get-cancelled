extends SceneTree

## Renders screens to PNGs so they can be looked at without playing to them:
## the title screen and the pause menu, each tree's tab on the Network, a
## crowded casting call, and every room's backdrop. It never touches the save. It needs a real renderer, so run it
## without --headless (a window opens for a moment):
##   godot --path . --script res://tests/ui_shots.gd -- <folder>
## Add "figures" after the folder for the contestant models alone.

const ContestantFigure := preload("res://scripts/models/contestant_figure.gd")

const SIZE := Vector2i(1280, 800)
const ROOM_SIZE := Vector2(735, 250)


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := str(args[0]) if args.size() > 0 else "user://shots"
	DirAccess.make_dir_recursive_absolute(folder)
	await _figures(folder)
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
	await _save(title_viewport, "%s/title.png" % folder)
	var pause := ShowFlow.MenuOverlay.new()
	var pause_viewport := _viewport(SIZE, pause)
	pause.show_pause("Leaving now restarts this episode from its casting call.")
	await _save(pause_viewport, "%s/pause.png" % folder)
	for file in DirAccess.get_files_at(saves):
		DirAccess.remove_absolute("%s/%s" % [saves, file])
	DirAccess.remove_absolute(saves)
	# The Network, as someone a few purchases into every tree.
	var profile := Profile.new()
	profile.royalties = 135
	profile.seasons_played = 2
	for node_id: String in ["budget1", "sales1", "precision", "heal", "backlot", "editbay", "party", "rigging", "sets1", "hr", "agency", "scout1", "widernet", "headhunters", "physicals", "yourdesk", "moneyshot", "adrates", "sharper", "softlaunch", Network.RESISTANCE_ROOT, "whisper"]:
		profile.bought.append(node_id)
	profile.ranks = {"budget1": 2, "moneyshot": 3}
	for tab: String in Network.TREES:
		var network := NetworkOverlay.new()
		var viewport := _viewport(SIZE, network)
		network.set("_tab", tab)
		network.show_network(profile, {})
		await _save(viewport, "%s/network_%s.png" % [folder, tab])
	# The busiest casting call there is: everything owned, nine candidates.
	var everything := Profile.new()
	for node_id: String in Network.NODES:
		if not everything.bought.has(node_id):
			everything.bought.append(node_id)
	var casting := ResultsOverlay.new()
	var casting_viewport := _viewport(SIZE, casting)
	casting.show_casting(Season.new(52, everything))
	await _save(casting_viewport, "%s/casting.png" % folder)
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
		await _save(viewport, "%s/rooms_%d.png" % [folder, sheet + 1])
	# Both game screens, a few rooms into a seeded episode, and the pages
	# that come up over them. These are drawn in the window itself.
	ShowFlow.save_dir = ""
	ShowFlow.test_seed = 7
	for scene_path: String in ["res://scenes/ControlRoom.tscn", "res://scenes/Main.tscn"]:
		var tag := scene_path.get_file().get_basename().to_lower()
		var scene: PackedScene = load(scene_path)
		var screen := scene.instantiate()
		root.add_child(screen)
		await process_frame
		var flow: ShowFlow = screen.get("flow")
		for node_id: String in Network.NODES:
			if not flow.profile.bought.has(node_id):
				flow.profile.bought.append(node_id)
		flow.network.start_season.emit("standard")
		flow.season.sponsors = ["splat", "ruler", "riot"]
		flow.season.deck.assign(["blade", "laser", "frost", "guilt", "finisher", "hose", "taser", "bandage", "scapegoat", "mystery", "pit", "razor"])
		await _shoot("%s/%s_casting.png" % [folder, tag])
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
		episode.hand.assign(["blade", "laser", "frost", "guilt", "finisher", "hose", "bandage", "scapegoat"])
		flow.call("_refresh")
		await _shoot("%s/%s_episode.png" % [folder, tag])
		flow.call("_on_card_pressed", 0)
		await _shoot("%s/%s_card_chosen.png" % [folder, tag])
		flow.call("_on_card_pressed", 0)
		episode.encounters = {0: "straggler"}
		flow.call("_on_next_pressed")
		await _shoot("%s/%s_encounter.png" % [folder, tag])
		flow.call("_on_encounter_chosen", 3)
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
		flow.overlay.call("_build_shop")
		await _shoot("%s/%s_shop.png" % [folder, tag])
		if not flow.season.backstage_event.is_empty():
			flow.overlay.call("_show_backstage")
			await _shoot("%s/%s_backstage.png" % [folder, tag])
		flow.handbook.toggle()
		await _shoot("%s/%s_handbook.png" % [folder, tag])
		screen.free()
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
	for index in range(STATES.size()):
		var figure: Node3D = ContestantFigure.new()
		world.add_child(figure)
		# The two on the floor need a body's length each.
		figure.position = Vector3(index * 1.6 - 9.4 + maxf(0.0, index - 9.0) * 1.3, 0.0, 0.0)
		var look := {"suit": StageView.SUITS[index % StageView.SUITS.size()], "skin": StageView.SKINS[index % StageView.SKINS.size()], "hair": StageView.HAIRS[index % StageView.HAIRS.size()], "style": index % 4}
		figure.call("dress", look, index % 5 + 1)
		figure.call("hold", STATES[index][0], STATES[index][1])
		figure.call("face", STATES[index][2])
		if STATES[index][2] == "dead":
			figure.call("wash", 0.65, Color.WHITE, 0.0)
	await _save_and_keep(viewport, "%s/figures.png" % folder)
	camera.position = Vector3(-4.2, 3.4, 6.2)
	camera.rotation_degrees = Vector3(-22.0, -16.0, 0.0)
	camera.fov = 38.0
	await _save(viewport, "%s/figures_raised.png" % folder)


func _save_and_keep(viewport: SubViewport, path: String) -> void:
	for frame in range(4):
		await process_frame
	viewport.get_texture().get_image().save_png(path)


## Saves what the window is showing, after giving it time to settle.
func _shoot(path: String) -> void:
	for frame in range(20):
		await process_frame
	root.get_texture().get_image().save_png(path)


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
