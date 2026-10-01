extends SceneTree

## Renders screens to PNGs so they can be looked at without playing to them:
## the title screen and the pause menu, each tree's tab on the Network, a
## crowded casting call, and every room's backdrop. It never touches the save. It needs a real renderer, so run it
## without --headless (a window opens for a moment):
##   godot --path . --script res://tests/ui_shots.gd -- <folder>

const SIZE := Vector2i(1280, 800)
const ROOM_SIZE := Vector2(735, 250)


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := str(args[0]) if args.size() > 0 else "user://shots"
	DirAccess.make_dir_recursive_absolute(folder)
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
	for node_id: String in ["budget1", "sales1", "precision", "heal", "backlot", "editbay", "party", "rigging", "sets1", "hr", "agency", "scout1", "widernet", "headhunters", "physicals", Network.RESISTANCE_ROOT, "whisper"]:
		profile.bought.append(node_id)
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
	print("saved to %s" % ProjectSettings.globalize_path(folder))
	quit()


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
