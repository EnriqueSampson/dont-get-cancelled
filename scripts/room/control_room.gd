extends Node3D

## The control room, as a greybox: your chair, your wall of monitors and the
## cue cards on your desk, in a hall of other showrunners' desks. The
## monitors show the same panels as the flat screen (scripts/ui/panels/) and
## ShowFlow runs the game.
##
## You stay seated, until an ending gets you up from the desk
## (scripts/room/ending_walk.gd). A and D (or the arrow keys) look down the hall and back,
## and S turns to your corner behind you (scripts/room/corner.gd), where your
## back catalogue sits and the trees put what they buy; the game is played
## facing the wall. F3 shows the frame rate.

const EYE := Vector3(0.0, 1.25, 0.0)
## Horizontal field of view at the window shape the room was laid out for.
## A wider window widens it, so the wall and the desk never lose their top
## or bottom; a taller one just shows more room.
const FIELD_OF_VIEW := 74.0
const DESIGN_ASPECT := 1.675
const WALL_Z := -1.4
## The snow on a contestant monitor with nobody in its chair: a camera with
## no one in front of it.
const EMPTY_CHAIR_STATIC := 0.8
const LOOK_YAW := 85.0
const LOOK_SECONDS := 0.35
const DESK_AT := Vector3(0.0, 0.85, -0.95)
## Heights of the centres of the two rows of monitors.
const TOP_ROW := 1.646
const BOTTOM_ROW := 1.163
## Where the other showrunners sit, along the hall.
const RIVAL_DESKS: Array[float] = [-4.9, -2.5, 2.5, 4.9, 7.3]
const RIVAL_TINTS: Array[Color] = [Color("33e1ff"), Color("ff3d8b"), Color("ffcf3a"), Color("33e1ff"), Color("ff3d8b")]
const HALL_LEFT := -6.4
const HALL_RIGHT := 9.4
## The ranking board hangs on the left end wall, off to the side of the row
## of chairs so nobody's head is in front of it.
const BOARD_Z := 1.7
## Width of one stretch of floor and wall (see _build_shell).
const BAY := 2.4
const BEHIND := 2
## The bubble that describes a contestant: how wide it is, and how far
## below the middle of their monitors its top sits (in metres on the wall).
const BUBBLE_WIDTH := 640.0
const BUBBLE_DROP := 0.275
const FLOOR := Color("15131c")
const WALLS := Color("1b1826")
const FURNITURE := Color("262233")
const SILHOUETTE := Color("0d0c12")
const FEED_SHADER: Shader = preload("res://scripts/room/feed.gdshader")
## How far from the wall a rival's office chair stands, so its seat is under
## the showrunner sitting at the desk.
const CHAIR_Z := -0.02
const GRADE_SHADER: Shader = preload("res://scripts/fx/backstage.gdshader")
const NextDoorPanel := preload("res://scripts/ui/panels/next_door_panel.gd")
## The One-Man Show's wall: three big sets (his, the show, next door) at
## this height, their sizes in panel pixels, and the LED ticker over them.
const SOLO_ROW := 1.395
const SOLO_SIDE := Vector2i(280, 520)
const SOLO_SHOW := Vector2i(720, 520)
const SOLO_GAP := 0.035
const TICKER_Y := 1.84
const TICKER_SECONDS := 0.12
## How fast dread rises while a roll hangs and ebbs once it lands, and how
## long the cold of a death on air takes to leave the room.
const DREAD_RISE := 3.0
const DREAD_FALL := 1.5
const COLD_SECONDS := 2.5
## What has piled up at each rival desk, by desk number: furniture-kit props
## (as StageSet's "model" props), each with its "place" (metres across from
## the desk's middle, up, and toward the aisle) and "face" (degrees turned).
## The desk top is 0.74 up; the wall of feeds starts at 0.93, so what stands
## on a desk is kept low. Wendell has had thirty-one years to fill his; Dana
## keeps hers clear.
const RIVAL_CLUTTER := {
	1: [
		{"model": "kenney_furniture_kit/trashcan", "tall": 0.45, "place": Vector3(1.2, 0.0, -0.2)},
		{"model": "kenney_furniture_kit/cardboardBoxClosed", "tall": 0.4, "place": Vector3(-1.25, 0.0, -0.3), "face": 20.0},
		{"model": "kenney_furniture_kit/cardboardBoxClosed", "tall": 0.35, "place": Vector3(-1.22, 0.4, -0.32), "face": -15.0},
	],
	2: [
		{"model": "kenney_furniture_kit/pottedPlant", "tall": 1.1, "place": Vector3(-1.25, 0.0, -0.4)},
		{"model": "kenney_furniture_kit/books", "tall": 0.16, "place": Vector3(0.75, 0.74, -0.75), "face": 15.0},
		{"model": "kenney_furniture_kit/radio", "tall": 0.17, "place": Vector3(-0.75, 0.74, -0.8), "face": 160.0},
		{"model": "kenney_furniture_kit/kitchenCoffeeMachine", "tall": 0.18, "place": Vector3(0.45, 0.74, -0.8)},
		{"model": "kenney_furniture_kit/trashcan", "tall": 0.45, "place": Vector3(1.2, 0.0, -0.1)},
	],
	4: [
		{"model": "kenney_furniture_kit/coatRackStanding", "tall": 1.8, "place": Vector3(1.25, 0.0, -0.2)},
		{"model": "kenney_furniture_kit/trashcan", "tall": 0.45, "place": Vector3(-1.2, 0.0, -0.2)},
	],
	5: [
		{"model": "kenney_furniture_kit/plantSmall1", "tall": 0.18, "place": Vector3(0.8, 0.74, -0.8)},
	],
	6: [
		{"model": "kenney_furniture_kit/cardboardBoxClosed", "tall": 0.4, "place": Vector3(1.25, 0.0, -0.3), "face": -10.0},
		{"model": "kenney_furniture_kit/books", "tall": 0.12, "place": Vector3(-0.8, 0.74, -0.75)},
		{"model": "kenney_furniture_kit/pottedPlant", "tall": 1.0, "place": Vector3(-1.25, 0.0, -0.35)},
	],
}
const SHOWRUNNERS := {
	"generic": preload("res://assets/models/showrunners/generic.glb"),
	"wendell": preload("res://assets/models/showrunners/wendell.glb"),
	"dana": preload("res://assets/models/showrunners/dana.glb"),
}

var flow: ShowFlow

var _camera: Camera3D
## -1 looking left down the hall, 0 facing the wall, 1 looking right,
## BEHIND turned to your corner.
var _view := 0
## Your corner, behind the chair: the reruns and what the trees put there.
var _corner: Corner
## Getting up from the desk when an ending comes, and the exit door.
var _ending: EndingWalk
## What Wendell (Desk 02) and Dana (Desk 05) have to say, over their desks.
var _wendell: Label3D
var _dana: Label3D
var _monitors: Array[Monitor] = []
var _vitals_monitors: Array[Monitor] = []
var _programme: Monitor
## The group wall's sets and where its panels live, for when the One-Man
## Show's wall borrows them: the ratings column (ratings and the System),
## the programme, sponsors and the first contestant's monitors.
var _group_wall: Array[Monitor] = []
var _ratings_column: VBoxContainer
var _group_programme: Monitor
var _sponsor_monitor: Monitor
## The One-Man Show's wall, built the first time a season of his starts:
## his set (ratings over his monitor), the show, next door (with sponsors
## and the System under it), the ticker, and whether it's the one up.
var _solo_wall: Array[Monitor] = []
var _his_monitor: Monitor
var _his_column: VBoxContainer
var _door: VBoxContainer
var _ticker: Label3D
var _ticker_backing: MeshInstance3D
var _ticker_text := ""
var _ticker_at := 0
var _ticker_clock := 0.0
var _solo := false
var _desk: Desk3D
var _board: Label3D
var _hint: Label
## The line of keys along the top of the screen.
var _help: Label
## What the hint is to say, before it is wrapped to fit the bubble.
var _hint_source := ""
var _bubble: PanelContainer
## Where on the screen the bubble should sit beside, or (-1, -1) for its
## usual place under the wall.
var _hint_near := Vector2(-1.0, -1.0)
var _fps: Label
var _clock := 0.0
var _shown_second := -1
## What stands at each rival desk, by desk number: {parts, light, glow, tint}.
## A cancelled desk goes dark, and its showrunner slumps over it.
var _rival_sets := {}
## The line over each rival desk, by desk number.
var _desk_lines := {}
## How much static each contestant monitor holds: a covered camera, an
## empty chair, or none.
var _static: Array[float] = []
## The room's grade (scripts/fx/backstage.gdshader), and its two moods:
## dread while a roll that could kill hangs, cold after a death on air.
var _grade: ColorRect
var _dread := 0.0
var _dread_target := 0.0
var _cold := 0.0
## Set once _ready() has built everything. Input can arrive before then (the
## editor's embedded game view delivers it while scripts are still running),
## and nothing below may touch the room until it exists.
var _built := false


func _ready() -> void:
	flow = ShowFlow.new()
	add_child(flow)
	_build_shell()
	_build_wall()
	_build_desk()
	_build_hall()
	_build_corner()
	_build_hud()
	get_viewport().size_changed.connect(_fit_camera)
	_fit_camera()
	flow.episode_started.connect(_on_episode_started)
	flow.room_entered.connect(func() -> void: _programme.glitch(0.35))
	flow.season_changed.connect(func() -> void: _set_solo(flow.season != null and flow.season.is_solo()))
	flow.episode_ended.connect(_update_hall)
	flow.profile_changed.connect(_update_corner)
	flow.profile_changed.connect(_update_colleagues)
	flow.hijacked.connect(func() -> void: _programme.glitch(1.4))
	flow.programme.breath.connect(func(held: bool) -> void: _dread_target = 1.0 if held else 0.0)
	flow.programme.stage.death_aired.connect(_on_death_aired)
	flow.channel_tuned.connect(func(on: bool, title: String) -> void: _corner.tune(on, title))
	flow.play_ending = _play_ending
	flow.ending_over.connect(_after_ending)
	flow.plug_pulled.connect(func() -> void:
		for monitor in _monitors:
			monitor.glitch(ShowFlow.PLUG_SECONDS))
	# The Network and the title screen cover everything: no need to draw the
	# room under them.
	var cover := func() -> void:
		var covered := flow.network.visible or (flow.menu.visible and flow.menu.title)
		get_viewport().disable_3d = covered
		_grade.visible = not covered
		for monitor in _monitors:
			monitor.set_live(not covered and _view == 0)
	flow.network.visibility_changed.connect(cover)
	flow.menu.visibility_changed.connect(cover)
	_built = true
	flow.start()


func _process(delta: float) -> void:
	if not _built:
		return
	# A description doesn't stay up under a dialog the pointer didn't move for.
	if _bubble.visible and not _can_play():
		_bubble.visible = false
	_update_grade(delta)
	# A covered camera is a monitor full of static, and a camera with nobody
	# in front of it is snow with the words still showing through.
	for slot in range(_vitals_monitors.size()):
		var snow := 0.85 if flow.vitals[slot].no_signal else (EMPTY_CHAIR_STATIC if flow.vitals[slot].empty else 0.0)
		if snow != _static[slot]:
			_static[slot] = snow
			_vitals_monitors[slot].set_static(snow)
	if _solo:
		_scroll_ticker(delta)
	_clock += delta
	var second := int(_clock)
	if second == _shown_second:
		return
	_shown_second = second
	var text := "%02d:%02d:%02d" % [second / 3600, (second / 60) % 60, second % 60]
	for monitor in _monitors:
		monitor.set_clock(text, second % 2 == 0)
	_fps.text = "%d FPS" % Engine.get_frames_per_second()


func _unhandled_input(event: InputEvent) -> void:
	# While an ending walks you out, the room isn't yours to work.
	if not _built or _ending.playing:
		return
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo:
		# The handbook or a menu is open over everything: the room keeps still.
		if flow.handbook.visible or flow.menu.visible:
			return
		match key.keycode:
			# Twice the same way is all the way round, whichever way it is.
			KEY_A, KEY_LEFT:
				_look(0 if _view == BEHIND else (BEHIND if _view == -1 else _view - 1))
			KEY_D, KEY_RIGHT:
				_look(0 if _view == BEHIND else (BEHIND if _view == 1 else _view + 1))
			KEY_S, KEY_DOWN:
				_look(0 if _view == BEHIND else BEHIND)
			KEY_W, KEY_UP:
				_look(0)
			KEY_F3:
				_fps.visible = not _fps.visible
		return
	var motion := event as InputEventMouseMotion
	if motion != null:
		_point(motion.position)
		return
	var button := event as InputEventMouseButton
	if button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		if _view == BEHIND:
			_press_corner(button.position)
		else:
			_press(button.position)


# --- The pointer ----------------------------------------------------------------------

func _can_play() -> bool:
	return _view == 0 and not _covered()


## Whether anything is up over the room: a page, a question, a note or a menu.
func _covered() -> bool:
	return flow.overlay.visible or flow.encounter.visible or flow.network.visible or flow.story.visible or flow.handbook.visible or flow.menu.visible or flow.file.visible


func _point(at: Vector2) -> void:
	if not _can_play():
		_bubble.visible = false
		return
	var ray := _ray(at)
	_desk.pointer_moved(ray[0], ray[1])
	# A contestant's monitor explains who they are and what every mark on
	# it means, where a tooltip would.
	var hint := ""
	for monitor in _vitals_monitors:
		if monitor.panel.visible and monitor.hit(ray[0], ray[1]) >= 0.0:
			hint = monitor.panel.tooltip_text
	# The rooms along the top of the programme monitor say their rules, next
	# to the pointer.
	var near := Vector2(-1.0, -1.0)
	if hint.is_empty():
		var pixel := _programme.pixel_at(ray[0], ray[1])
		if pixel.x >= 0.0:
			hint = flow.programme.room_tip_at(pixel)
			near = at
	_show_hint(hint, near)


## Puts `text` in the bubble under the wall, or hides the bubble if there is
## nothing to say. The bubble has a fixed width and grows downward, a line at
## a time, so a long description wraps and never runs off the screen.
## With `near` (a point on the screen), the bubble sits by it instead.
func _show_hint(text: String, near := Vector2(-1.0, -1.0)) -> void:
	_bubble.visible = not text.is_empty()
	if text == _hint_source and near == _hint_near:
		return
	_hint_source = text
	_hint_near = near
	_fit_bubble()


## Wraps the text to the bubble's width and sizes the bubble to it, centred
## under the wall. The text is wrapped here, with the font's own measurements,
## and the label told not to wrap: a wrapping label reports a height for
## whatever width it has had so far, which before its first layout is nothing,
## and the bubble came out taller than the screen.
func _fit_bubble() -> void:
	var visible := get_viewport().get_visible_rect().size
	var width := minf(BUBBLE_WIDTH, visible.x - 60.0)
	var font := _hint.get_theme_font("font")
	var font_size := _hint.get_theme_font_size("font_size")
	var lines := PackedStringArray()
	for paragraph in _hint_source.split("\n"):
		var line := ""
		for word in paragraph.split(" "):
			var longer := word if line.is_empty() else line + " " + word
			if not line.is_empty() and font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x > width:
				lines.append(line)
				line = word
			else:
				line = longer
		lines.append(line)
	_hint.text = "\n".join(lines)
	_bubble.reset_size()
	# Its top sits just under the contestants' monitors, and it grows down
	# over the desk: with the pointer on a monitor, nobody is reading cards.
	var half_height := tan(deg_to_rad(_camera.fov * 0.5)) * visible.y / visible.x
	var below := (EYE.y - (BOTTOM_ROW - BUBBLE_DROP)) / absf(WALL_Z - EYE.z)
	var top := (0.5 + below / half_height * 0.5) * visible.y
	_bubble.position = Vector2((visible.x - _bubble.size.x) * 0.5, minf(top, visible.y - _bubble.size.y - 6.0))
	if _hint_near.x >= 0.0:
		# Just below and right of the pointer, kept on the screen.
		var at := _hint_near + Vector2(18.0, 22.0)
		_bubble.position = Vector2(clampf(at.x, 6.0, visible.x - _bubble.size.x - 6.0), clampf(at.y, 6.0, visible.y - _bubble.size.y - 6.0))


func _press(at: Vector2) -> void:
	if not _can_play():
		return
	var ray := _ray(at)
	if _desk.pointer_pressed(ray[0], ray[1]):
		return
	# His set: his file.
	if _solo and _his_monitor.hit(ray[0], ray[1]) >= 0.0:
		flow.open_file()
		return
	for monitor in _vitals_monitors:
		if monitor.panel.visible and monitor.hit(ray[0], ray[1]) >= 0.0:
			(monitor.panel as VitalsPanel).picked.emit()
			return
	# Clicking a figure on the programme monitor picks them too.
	var pixel := _programme.pixel_at(ray[0], ray[1])
	if pixel.x >= 0.0:
		var stage := flow.programme.stage
		var slot := stage.slot_at(pixel - stage.get_global_rect().position)
		if slot >= 0:
			stage.picked.emit(slot)


## Turned round to your corner: clicking the rerun set changes the channel.
## Before Channel 13 exists there is nothing between channels but snow.
func _press_corner(at: Vector2) -> void:
	if _covered():
		return
	var ray := _ray(at)
	if _corner.set_hit(ray[0], ray[1]) and not flow.open_channel():
		_corner.tune(false, "")


## The world-space ray under a point on screen, as [origin, direction].
## Worked out from the camera's own numbers, so it holds whatever the window
## stretch does to pointer coordinates.
func _ray(at: Vector2) -> Array[Vector3]:
	var visible := get_viewport().get_visible_rect().size
	var half_width := tan(deg_to_rad(_camera.fov * 0.5))
	var half_height := half_width * visible.y / visible.x
	var local := Vector3((at.x / visible.x * 2.0 - 1.0) * half_width, (1.0 - at.y / visible.y * 2.0) * half_height, -1.0).normalized()
	return [_camera.global_position, _camera.global_transform.basis * local]


func _fit_camera() -> void:
	var visible := get_viewport().get_visible_rect().size
	var design := tan(deg_to_rad(FIELD_OF_VIEW * 0.5))
	_camera.fov = rad_to_deg(atan(design * maxf(1.0, visible.x / visible.y / DESIGN_ASPECT))) * 2.0


func _look(view: int) -> void:
	if view != BEHIND:
		view = clampi(view, -1, 1)
	if view == _view:
		return
	_view = view
	_desk.pointer_left()
	_bubble.visible = false
	# The monitors only redraw while the wall is in view.
	if view == 0:
		_set_monitors_live(true)
	var turn := create_tween()
	# Round to the corner the way the head is already turned: on from the
	# right-hand desks, or on from the left.
	var behind := -PI if _camera.rotation.y < -0.01 else PI
	turn.tween_property(_camera, "rotation:y", behind if view == BEHIND else deg_to_rad(-LOOK_YAW * view), LOOK_SECONDS * (1.6 if view == BEHIND or absf(_camera.rotation.y) > 2.0 else 1.0)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if view != 0:
		turn.tween_callback(_set_monitors_live.bind(false))


func _set_monitors_live(live: bool) -> void:
	# A turn back to the wall can start before the turn away has finished.
	if not live and _view == 0:
		return
	for monitor in _monitors:
		monitor.set_live(live)


# --- The people down the hall --------------------------------------------------------

## A line of speech hanging over a colleague's desk, turned to face yours.
func _speech(x: float, facing: float) -> Label3D:
	var label := Label3D.new()
	label.font_size = 40
	label.pixel_size = 0.0013
	label.outline_size = 8
	label.shaded = false
	label.modulate = BroadcastTheme.TEXT
	label.width = 520.0
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Under their desk's sign, over their head.
	label.position = Vector3(x, 1.94, 0.35)
	label.rotation.y = facing
	add_child(label)
	return label


## What your colleagues are saying: Wendell and Dana while they have a desk,
## and anyone whose desk is cancelled, slumped over it.
func _update_colleagues() -> void:
	if flow.profile == null:
		return
	for desk: int in _desk_lines:
		var label: Label3D = _desk_lines[desk]
		var who := {2: "wendell", 5: "dana"}.get(desk, "") as String
		var here := true
		var pick := desk
		if flow.season != null:
			pick = absi(hash("%d/%s" % [desk, str(flow.season.rng.seed)]))
			for rival in flow.season.rivals:
				if int(rival["desk"]) == desk:
					here = rival["alive"]
		if desk == 2 and _wendell_gone():
			label.text = ""
		elif here:
			label.text = Story.colleague_line(who, flow.profile) if not who.is_empty() else ""
		else:
			label.text = Story.cancelled_line(who, flow.profile, pick)


## Whether Wendell has gone for good: he held the doors on the last
## broadcast, and his chair has been empty since.
func _wendell_gone() -> bool:
	return flow.profile != null and flow.profile.endings.has("rebel")


func _show_wendell(here: bool) -> void:
	for part: Node3D in _rival_sets[2]["parts"]:
		part.visible = here


# --- Getting up from the desk -------------------------------------------------------------

## Plays an ending out before its note (ShowFlow awaits it). On the way out
## to the rebel ending Wendell's chair is already empty: he is at the doors.
func _play_ending(ending: String) -> void:
	_desk.pointer_left()
	_bubble.visible = false
	_view = 0
	# Their lines face your chair: from the aisle they'd read backwards.
	for line: Label3D in _desk_lines.values():
		line.visible = false
	_help.visible = false
	if ending == "rebel":
		_show_wendell(false)
	await _ending.play(ending)


## The ending's note is put away: back in your chair, facing the wall.
func _after_ending() -> void:
	_ending.reset()
	_view = 0
	_set_monitors_live(true)
	for line: Label3D in _desk_lines.values():
		line.visible = true
	_show_wendell(not _wendell_gone())
	_update_colleagues()


# --- The room's mood ---------------------------------------------------------------

## Someone has died on air: the room goes cold, and the tape loses tracking
## on the programme monitor and on theirs.
func _on_death_aired(slot: int) -> void:
	_cold = 1.0
	_programme.tear(1.4)
	if _solo:
		_his_monitor.tear(2.0)
	elif slot >= 0 and slot < _vitals_monitors.size():
		_vitals_monitors[slot].tear(2.0)


## Eases the grade's dread toward what the roll is doing, and lets the cold
## drain away.
func _update_grade(delta: float) -> void:
	var before := Vector2(_dread, _cold)
	if _dread < _dread_target:
		_dread = minf(_dread_target, _dread + delta * DREAD_RISE)
	else:
		_dread = maxf(_dread_target, _dread - delta * DREAD_FALL)
	_cold = maxf(0.0, _cold - delta / COLD_SECONDS)
	if Vector2(_dread, _cold) != before:
		var grading := _grade.material as ShaderMaterial
		grading.set_shader_parameter("dread", _dread)
		grading.set_shader_parameter("cold", _cold)


# --- Your corner and the state of your sets ---------------------------------------------

func _build_corner() -> void:
	_corner = Corner.new()
	add_child(_corner)


## Your corner fills up as the trees do, and the wall's sets go from worn
## (a new showrunner's) to serviced (Your Desk) to black and gold (Head of
## Programming).
func _update_corner() -> void:
	_corner.show_profile(flow.profile)
	var props := flow.profile.props()
	var condition := "executive" if props.has("office") else ("serviced" if props.has("sets") else "worn")
	for index in range(_monitors.size()):
		_monitors[index].set_condition(condition, index)


# --- The ranking board ----------------------------------------------------------------

func _on_episode_started() -> void:
	for monitor in _monitors:
		monitor.glitch(0.6)
	_update_hall()


## The ranking board, and the desks themselves: a cancelled desk goes dark
## and its showrunner slumps over it.
func _update_hall() -> void:
	var season := flow.season
	var rows: Array[Dictionary] = [{"name": "DESK %02d  (YOU)" % Season.MY_DESK, "total": season.total_viewers, "alive": true}]
	for rival in season.rivals:
		rows.append({"name": "DESK %02d" % int(rival["desk"]), "total": int(rival["total"]), "alive": rival["alive"]})
		var desk: Dictionary = _rival_sets[int(rival["desk"])]
		for part: Node3D in desk["parts"]:
			part.visible = not (int(rival["desk"]) == 2 and _wendell_gone())
		# A cancelled showrunner stays, slumped over the desk.
		var slumped := not bool(rival["alive"])
		if bool(desk.get("slumped", false)) != slumped:
			desk["slumped"] = slumped
			for part: Node3D in desk["parts"]:
				ActorModel.play(part, &"slump" if slumped else &"idle", true)
		(desk["light"] as OmniLight3D).visible = rival["alive"]
		(desk["plate"] as Label3D).modulate.a = 1.0 if rival["alive"] else 0.3
		(desk["glow"] as ShaderMaterial).set_shader_parameter("tint", desk["tint"] if rival["alive"] else Color(0.03, 0.03, 0.04))
	rows.sort_custom(func(first: Dictionary, second: Dictionary) -> bool:
		if first["alive"] != second["alive"]:
			return first["alive"]
		return int(first["total"]) > int(second["total"]))
	var lines := PackedStringArray(["DESK RANKINGS  ·  EPISODE %d" % (season.episode_index + 1)])
	for index in range(rows.size()):
		var row := rows[index]
		lines.append("%d   %s   %s" % [index + 1, row["name"], LiveBadge.format_count(int(row["total"]))] if row["alive"] else "—   %s   CANCELLED" % row["name"])
	lines.append("LAST PLACE CLEARS THEIR DESK")
	_board.text = "\n".join(lines)
	_update_colleagues()


# --- Building the room ------------------------------------------------------------------

func _build_shell() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = BroadcastTheme.STUDIO
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("4a4375")
	environment.ambient_light_energy = 0.85
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	_camera = Camera3D.new()
	_camera.position = EYE
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	_camera.fov = FIELD_OF_VIEW
	_camera.near = 0.05
	_camera.far = 40.0
	add_child(_camera)
	# The floor, ceiling and long walls are built a bay at a time: a surface
	# is shaded by every light that reaches it, and one hall-length slab
	# would be shaded by all of them on every pixel.
	var left := HALL_LEFT
	while left < HALL_RIGHT:
		var width := minf(BAY, HALL_RIGHT - left)
		var middle := left + width * 0.5
		_box(Vector3(width, 0.1, 8.0), Vector3(middle, -0.05, 2.0), FLOOR)
		_box(Vector3(width, 0.1, 8.0), Vector3(middle, 3.05, 2.0), FLOOR)
		_box(Vector3(width, 3.2, 0.1), Vector3(middle, 1.6, WALL_Z - 0.13), WALLS)
		_box(Vector3(width, 3.2, 0.1), Vector3(middle, 1.6, 6.0), WALLS)
		left += width
	_box(Vector3(0.1, 3.2, 8.0), Vector3(HALL_LEFT, 1.6, 2.0), WALLS)
	_box(Vector3(0.1, 3.2, 8.0), Vector3(HALL_RIGHT, 1.6, 2.0), WALLS)
	_light(Vector3(0.0, 1.5, -0.6), Color("b9a8ff"), 0.9, 2.6)


## Your wall: ratings (with the System underneath), the programme monitor
## with the stage, and sponsors along the top; a monitor for each contestant
## underneath.
func _build_wall() -> void:
	var sharp := clampi(roundi(DisplayServer.screen_get_scale()), 1, 2)
	flow.ratings = RatingsPanel.new(true)
	flow.ratings.size_flags_vertical = Control.SIZE_EXPAND_FILL
	flow.system = SystemLowerThird.new()
	flow.system.stacked = true
	flow.system.custom_minimum_size.y = 98
	var ratings := VBoxContainer.new()
	ratings.add_theme_constant_override("separation", 0)
	ratings.add_child(flow.ratings)
	ratings.add_child(flow.system)
	_ratings_column = ratings
	_mount(ratings, Vector2i(270, 280), Vector2(-0.7605, TOP_ROW), "CAM 01  RATINGS", sharp)
	flow.programme = ProgrammePanel.new(true)
	_programme = _mount(flow.programme, Vector2i(740, 280), Vector2(0.015, TOP_ROW), "CAM 02  PROGRAMME", sharp)
	_group_programme = _programme
	# The picture can take much heavier scanlines than the monitors of small text.
	_programme.set_scanlines(0.42, 3.0)
	flow.sponsors = SponsorPanel.new(true)
	_sponsor_monitor = _mount(flow.sponsors, Vector2i(250, 280), Vector2(0.7755, TOP_ROW), "CAM 03  SPONSORS", sharp)
	for slot in range(ShowFlow.SLOT_COUNT):
		var panel := VitalsPanel.new()
		# An empty chair is a camera with nobody in front of it: static, and
		# nothing written on it.
		panel.empty_chair = " "
		flow.vitals.append(panel)
		_static.append(0.0)
		_vitals_monitors.append(_mount(panel, Vector2i(247, 300), Vector2(-0.777 + slot * 0.3885, BOTTOM_ROW), "CAM %02d  CONTESTANT %d" % [slot + 4, slot + 1], sharp))
	_group_wall.assign(_monitors)


## Hangs a set showing `panel` (or nothing yet, for null) on the wall.
func _mount(panel: Control, pixels: Vector2i, at: Vector2, caption: String, sharp: int) -> Monitor:
	var monitor := Monitor.new(panel, pixels, caption, sharp)
	monitor.position = Vector3(at.x, at.y, WALL_Z)
	add_child(monitor)
	_monitors.append(monitor)
	return monitor


# --- The One-Man Show's wall --------------------------------------------------------

## Puts up the One-Man Show's wall (three big sets and a ticker) or the
## group's (eight sets), moving the panels both share onto the wall that's
## up. The One-Man Show's is built the first time it's wanted.
func _set_solo(on: bool) -> void:
	if on == _solo:
		return
	if on and _solo_wall.is_empty():
		_build_solo_wall()
	_solo = on
	if on:
		flow.ratings.size_flags_vertical = Control.SIZE_FILL
		_adopt(flow.ratings, _his_column, 0)
		flow.vitals[0].size_flags_vertical = Control.SIZE_EXPAND_FILL
		_adopt(flow.vitals[0], _his_column, 1)
		_solo_wall[1].hold(flow.programme)
		_programme = _solo_wall[1]
		_adopt(flow.sponsors, _door.holder, 0)
		_adopt(flow.system, _door.holder, 1)
		flow.next_door = _door
	else:
		flow.ratings.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_adopt(flow.ratings, _ratings_column, 0)
		_adopt(flow.system, _ratings_column, 1)
		_vitals_monitors[0].hold(flow.vitals[0])
		_group_programme.hold(flow.programme)
		_programme = _group_programme
		_sponsor_monitor.hold(flow.sponsors)
		flow.next_door = null
	for monitor in _group_wall:
		monitor.visible = not on
	for monitor in _solo_wall:
		monitor.visible = on
	_ticker.visible = on
	_ticker_backing.visible = on
	for monitor in _monitors:
		monitor.set_live(_view == 0 and not _covered())


## Moves `control` under `parent`, at `index`.
func _adopt(control: Control, parent: Control, index: int) -> void:
	if control.get_parent() != parent:
		if control.get_parent() != null:
			control.get_parent().remove_child(control)
		parent.add_child(control)
	parent.move_child(control, mini(index, parent.get_child_count() - 1))


## Three big sets where the group's eight hang: his (the ratings over his
## monitor), the show in the middle, and next door (the room ahead, the
## sponsors and the System); an LED ticker above them with what the other
## desks are saying.
func _build_solo_wall() -> void:
	var sharp := clampi(roundi(DisplayServer.screen_get_scale()), 1, 2)
	var side := float(SOLO_SIDE.x) * Monitor.METRES_PER_PIXEL
	var show := float(SOLO_SHOW.x) * Monitor.METRES_PER_PIXEL
	var reach := (show + side) * 0.5 + SOLO_GAP
	_his_column = VBoxContainer.new()
	_his_column.add_theme_constant_override("separation", 0)
	_his_monitor = _mount(_his_column, SOLO_SIDE, Vector2(-reach, SOLO_ROW), "CAM 04  HIS VITALS  ·  CLICK FOR HIS FILE", sharp)
	var show_monitor := _mount(null, SOLO_SHOW, Vector2(0.0, SOLO_ROW), "CAM 02  THE SHOW", sharp)
	show_monitor.set_scanlines(0.42, 3.0)
	_door = NextDoorPanel.new()
	var door_monitor := _mount(_door, SOLO_SIDE, Vector2(reach, SOLO_ROW), "CAM 06  NEXT DOOR", sharp)
	_solo_wall.assign([_his_monitor, show_monitor, door_monitor])
	_ticker_backing = _box(Vector3(show + side * 2.0 + SOLO_GAP * 2.0, 0.07, 0.03), Vector3(0.0, TICKER_Y, WALL_Z + 0.005), Color("120a06"))
	_ticker = Label3D.new()
	_ticker.font = BroadcastTheme.HEADLINE_FONT
	_ticker.font_size = 64
	_ticker.pixel_size = 0.0006
	_ticker.modulate = Color("ffb03d")
	_ticker.outline_size = 0
	_ticker.shaded = false
	_ticker.position = Vector3(0.0, TICKER_Y, WALL_Z + 0.03)
	add_child(_ticker)
	if flow.profile != null:
		var props := flow.profile.props()
		var condition := "executive" if props.has("office") else ("serviced" if props.has("sets") else "worn")
		for monitor in _solo_wall:
			monitor.set_condition(condition, _monitors.find(monitor))


## Runs the ticker along: what the other desks are saying about him, and
## how the night is going, a letter at a time.
func _scroll_ticker(delta: float) -> void:
	_ticker_clock += delta
	if _ticker_clock < TICKER_SECONDS:
		return
	_ticker_clock = 0.0
	var text := _ticker_news()
	if text != _ticker_text:
		_ticker_text = text
		_ticker_at = 0
	_ticker_at = (_ticker_at + 1) % maxi(1, _ticker_text.length())
	_ticker.text = (_ticker_text + _ticker_text).substr(_ticker_at, 64)


## The ticker's line: the night's numbers, and Wendell and Dana on him.
func _ticker_news() -> String:
	var parts := PackedStringArray()
	if flow.episode != null and flow.season != null and flow.episode.solo:
		parts.append("EP %d/%d   %s / %s VIEWERS   BUZZ x%s" % [flow.season.episode_index + 1, flow.season.episode_count(), LiveBadge.format_count(int(flow.episode.results()["total"])), LiveBadge.format_count(flow.season.target()), String.num(flow.episode.buzz, 2)])
		var mood := flow.episode.desk_mood(int(flow.season.solo_record.get("clone", 1)))
		for desk_id: String in Content.Solo.DESKS:
			var desk: Dictionary = Content.Solo.DESKS[desk_id]
			parts.append("%s: \"%s\"" % [str(desk["name"]), str(desk["lines"][mood]).to_upper()])
	else:
		parts.append("DESK 03   THE ONE-MAN SHOW   STAY TUNED")
	return "   +   ".join(parts) + "   +   "


## Your desk, with the rail the cue cards stand on.
func _build_desk() -> void:
	_box(Vector3(2.3, 0.05, 1.0), Vector3(0.0, 0.715, -0.95), FURNITURE)
	_box(Vector3(2.3, 0.7, 0.05), Vector3(0.0, 0.35, -0.47), FURNITURE)
	_box(Vector3(1.6, DESK_AT.y - 0.74, 0.14), Vector3(0.0, (DESK_AT.y + 0.74) * 0.5, DESK_AT.z), FURNITURE.darkened(0.3))
	_desk = Desk3D.new()
	_desk.position = DESK_AT
	add_child(_desk)
	flow.desk = _desk


## The rest of the production: other showrunners at their own walls, the
## ranking board at the left end of the hall and the way out at the right.
func _build_hall() -> void:
	for index in range(RIVAL_DESKS.size()):
		# Desks are numbered along the hall, with yours in the middle.
		var desk := index + 1 if index + 1 < Season.MY_DESK else index + 2
		_rival_sets[desk] = _build_rival(RIVAL_DESKS[index], RIVAL_TINTS[index], index + 1.0, desk)
	_box(Vector3(0.06, 2.0, 2.9), Vector3(HALL_LEFT + 0.09, 1.75, BOARD_Z), Color("09080d"))
	_board = Label3D.new()
	_board.font = BroadcastTheme.HEADLINE_FONT
	_board.font_size = 64
	_board.pixel_size = 0.0019
	_board.line_spacing = 14.0
	_board.outline_size = 0
	_board.shaded = false
	_board.modulate = BroadcastTheme.GOLD
	_board.position = Vector3(HALL_LEFT + 0.13, 1.75, BOARD_Z)
	_board.rotation.y = PI * 0.5
	add_child(_board)
	# Strip lights along the ceiling, kept dim, and the sign every studio has.
	var strip := HALL_LEFT + BAY * 0.5
	while strip < HALL_RIGHT:
		var tube := _box(Vector3(0.9, 0.02, 0.07), Vector3(strip, 2.985, 0.5), Color("3d3760"))
		(tube.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		strip += BAY
	for side: float in [-1.25, 1.25]:
		var lamp := _box(Vector3(0.56, 0.18, 0.04), Vector3(side, 2.45, WALL_Z - 0.06), BroadcastTheme.LIVE_RED.darkened(0.35))
		(lamp.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var on_air := Label3D.new()
		on_air.font = BroadcastTheme.HEADLINE_FONT
		on_air.font_size = 48
		on_air.pixel_size = 0.0022
		on_air.outline_size = 0
		on_air.shaded = false
		on_air.modulate = Color("ffe9ea")
		on_air.text = "ON AIR"
		on_air.position = Vector3(side, 2.45, WALL_Z - 0.035)
		add_child(on_air)
	# A line over every rival desk: Wendell and Dana talk while they have a
	# desk, and anyone whose desk is cancelled says something over it.
	for index in range(RIVAL_DESKS.size()):
		var desk := index + 1 if index + 1 < Season.MY_DESK else index + 2
		_desk_lines[desk] = _speech(RIVAL_DESKS[index], PI * 0.5 if RIVAL_DESKS[index] < 0.0 else -PI * 0.5)
	_wendell = _desk_lines[2]
	_dana = _desk_lines[5]
	# The exit door, which an ending can open.
	_ending = EndingWalk.new(_camera, flow, HALL_RIGHT, EYE, SHOWRUNNERS["generic"])
	add_child(_ending)
	var exit := Label3D.new()
	exit.font = BroadcastTheme.HEADLINE_FONT
	exit.font_size = 64
	exit.pixel_size = 0.003
	exit.outline_size = 0
	exit.shaded = false
	exit.modulate = BroadcastTheme.LIVE_RED
	exit.text = "EXIT"
	exit.position = Vector3(HALL_RIGHT - 0.13, 2.32, 0.6)
	exit.rotation.y = -PI * 0.5
	add_child(exit)


## Another showrunner: a desk, a figure in a chair and the glow of their wall.
## Returns what to switch off when their desk is cancelled.
func _build_rival(x: float, tint: Color, seed_value: float, desk: int) -> Dictionary:
	_box(Vector3(2.0, 0.05, 1.0), Vector3(x, 0.715, -0.95), FURNITURE)
	_box(Vector3(2.0, 0.7, 0.05), Vector3(x, 0.35, -0.47), FURNITURE)
	# A proper office chair, and the things a desk collects (RIVAL_CLUTTER).
	_furnish({"model": "kenney_furniture_kit/chairDesk", "tall": 1.0}, Vector3(x, 0.0, CHAIR_Z), 180.0)
	for item: Dictionary in RIVAL_CLUTTER[desk]:
		var place: Vector3 = item["place"]
		_furnish(item, Vector3(x + place.x, place.y, place.z), float(item.get("face", 0.0)))
	# The person: modelled in Blender (tools/blender/showrunner.py). Two of
	# them you know: Wendell (Desk 02) in his cardigan, hunched over
	# thirty-one years of this, and Dana (Desk 05), upright, sharp haircut.
	var wendell := desk == 2
	var dana := desk == 5
	var person := ActorModel.instantiate(SHOWRUNNERS["wendell" if wendell else ("dana" if dana else "generic")])
	person.position = Vector3(x, 0.0, 0.1)
	# The models face +Z; everyone here faces their wall.
	person.rotation.y = PI
	add_child(person)
	ActorModel.play(person, &"idle", true)
	var player := ActorModel.animation_player(person)
	if player != null:
		# Out of step with each other, so the hall doesn't sway in unison.
		player.seek(seed_value * 1.3, true)
	var parts: Array[Node3D] = [person]
	# The back of their monitor wall, so the feeds don't float.
	_box(Vector3(2.0, 1.12, 0.05), Vector3(x, 1.42, WALL_Z - 0.04), Color("0b0a10"))
	# A sign over the desk, turned to face yours.
	var toward := PI * 0.5 if x < 0.0 else -PI * 0.5
	_box(Vector3(0.02, 0.24, 0.66), Vector3(x, 2.2, 0.35), Color("0b0a10"))
	var plate := Label3D.new()
	plate.font = BroadcastTheme.HEADLINE_FONT
	plate.font_size = 48
	plate.pixel_size = 0.0017
	plate.outline_size = 0
	plate.shaded = false
	plate.modulate = BroadcastTheme.GOLD if wendell or dana else BroadcastTheme.MUTED
	plate.text = "DESK %02d%s" % [desk, "\nWENDELL" if wendell else ("\nDANA" if dana else "")]
	plate.position = Vector3(x + (0.015 if x < 0.0 else -0.015), 2.2, 0.35)
	plate.rotation.y = toward
	add_child(plate)
	var glow := ShaderMaterial.new()
	glow.shader = FEED_SHADER
	glow.set_shader_parameter("tint", tint)
	glow.set_shader_parameter("seed", seed_value)
	_feed(Vector2(0.95, 0.42), Vector3(x, 1.63, WALL_Z), glow)
	_feed(Vector2(0.42, 0.42), Vector3(x - 0.72, 1.63, WALL_Z), glow)
	_feed(Vector2(0.42, 0.42), Vector3(x + 0.72, 1.63, WALL_Z), glow)
	for slot in range(5):
		_feed(Vector2(0.36, 0.44), Vector3(x - 0.76 + slot * 0.38, 1.15, WALL_Z), glow)
	return {"parts": parts, "light": _light(Vector3(x, 1.35, -0.75), tint, 0.5, 1.9), "glow": glow, "tint": tint, "plate": plate}


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.theme = BroadcastTheme.build()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	# First, so it grades the room and nothing drawn over it.
	_grade = ColorRect.new()
	_grade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grading := ShaderMaterial.new()
	grading.shader = GRADE_SHADER
	_grade.material = grading
	root.add_child(_grade)
	var help := Label.new()
	_help = help
	# One quiet line along the top of the wall, clear of the desk.
	help.text = "H  handbook      Esc  menu      A / D  look around      S  your corner      right-click  put a card back"
	# The controls are in the menu (Esc, CONTROLS); the wall stays clear.
	help.visible = false
	help.add_theme_font_size_override("font_size", 11)
	help.add_theme_color_override("font_color", BroadcastTheme.MUTED.darkened(0.3))
	help.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE, 6)
	help.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(help)
	_fps = Label.new()
	_fps.visible = false
	_fps.add_theme_color_override("font_color", BroadcastTheme.SAFE)
	_fps.add_theme_font_size_override("font_size", 12)
	_fps.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 4)
	_fps.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_fps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_fps)
	_bubble = PanelContainer.new()
	_bubble.visible = false
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bubble_style := BroadcastTheme.panel_style(10)
	bubble_style.bg_color.a = 0.96
	_bubble.add_theme_stylebox_override("panel", bubble_style)
	# Just under the contestants' monitors, clear of the stage and the cards.
	root.add_child(_bubble)
	_hint = Label.new()
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble.add_child(_hint)
	# An ending fades out under whatever page comes up next.
	root.add_child(_ending.fade)
	flow.encounter = EncounterOverlay.new()
	root.add_child(flow.encounter)
	# Over the corridor's question, under every page.
	flow.coach = ShowFlow.CoachOverlay.new()
	root.add_child(flow.coach)
	flow.overlay = ResultsOverlay.new()
	root.add_child(flow.overlay)
	flow.network = NetworkOverlay.new()
	root.add_child(flow.network)
	flow.story = StoryOverlay.new()
	root.add_child(flow.story)
	flow.file = ShowFlow.FileOverlay.new()
	root.add_child(flow.file)
	flow.menu = ShowFlow.MenuOverlay.new()
	root.add_child(flow.menu)
	flow.handbook = HandbookOverlay.new()
	root.add_child(flow.handbook)


## A piece of furniture from the kit (a StageSet "model" prop), standing at
## `at`, turned `face` degrees.
func _furnish(prop: Dictionary, at: Vector3, face: float) -> Node3D:
	var piece := StageView.StageSet.model(prop)
	piece.position = at
	piece.rotation_degrees.y = face
	add_child(piece)
	return piece


func _box(extent: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = extent
	var box := MeshInstance3D.new()
	box.mesh = mesh
	box.material_override = _matte(color)
	box.position = at
	add_child(box)
	return box


func _matte(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material


## A glowing rectangle on the back wall: one of another desk's monitors.
func _feed(extent: Vector2, at: Vector3, material: Material) -> void:
	var mesh := QuadMesh.new()
	mesh.size = extent
	var feed := MeshInstance3D.new()
	feed.mesh = mesh
	feed.material_override = material
	feed.position = at
	add_child(feed)


func _light(at: Vector3, color: Color, energy: float, reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	add_child(light)
	return light
