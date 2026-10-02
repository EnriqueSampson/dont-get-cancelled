class_name EndingWalk
extends Node3D

## Getting up from the desk: how the control room plays an ending out
## before its note comes up (the story beat's "walk", see Story.BEATS).
##
## "rebel": you stand, turn to the hall and walk down it past the other
## desks (Wendell's chair is empty: he is holding the doors) to the exit,
## which swings open on daylight. "loyal": you walk the other way, then look
## back. Someone new is already sitting at Desk 03.
##
## It owns the exit door (which has to open), the daylight behind it, the
## newcomer at your desk and the fade over the screen (`fade`, which the
## room puts in its HUD under every page). A click skips to the end, through
## ShowFlow.skipping().

const STAND_HEIGHT := 1.62
## The aisle behind the row of chairs, clear of every desk and sign.
const AISLE_Z := 0.6
const WALK_SPEED := 1.25
## A step's length, and how far the head bobs on each.
const STEP := 0.7
const BOB := 0.022
## Where the loyal walk stops, down the hall to the left, and what it looks
## back at: your chair.
const LOYAL_STOP := -3.6
const YOUR_CHAIR := Vector3(0.0, 1.15, 0.05)
## How far short of the exit the rebel walk stops before the door opens.
const DOOR_GAP := 2.6
const DOOR_OPEN := -1.7
const DAYLIGHT := Color("fff2d6")

## A ColorRect covering the screen, clear until an ending fades out.
var fade: ColorRect
var playing := false
var _camera: Camera3D
var _flow: ShowFlow
var _rest: Vector3
var _door_x := 0.0
var _door: Node3D
var _daylight: MeshInstance3D
var _sun: OmniLight3D
var _newcomer: Node3D
var _newcomer_scene: PackedScene


## `door_x` is the end wall the exit is in; `rest` is where the camera sits
## when you are in your chair; `newcomer` is the model for whoever takes it.
func _init(camera: Camera3D, flow: ShowFlow, door_x: float, rest: Vector3, newcomer: PackedScene) -> void:
	_camera = camera
	_flow = flow
	_door_x = door_x
	_rest = rest
	# The door hangs on a hinge at its near edge and swings into the hall.
	_door = Node3D.new()
	_door.position = Vector3(door_x - 0.09, 0.0, AISLE_Z - 0.475)
	add_child(_door)
	_block(Vector3(0.06, 2.1, 0.95), Vector3(0.0, 1.05, 0.475), Color("120a0d"), _door)
	_block(Vector3(0.03, 0.03, 0.12), Vector3(-0.05, 1.0, 0.85), Color("6b6152"), _door)
	# Behind it, the outside: a doorway of light, and the light it throws.
	var quad := QuadMesh.new()
	quad.size = Vector2(0.95, 2.1)
	_daylight = MeshInstance3D.new()
	_daylight.mesh = quad
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = DAYLIGHT
	_daylight.material_override = glow
	_daylight.position = Vector3(door_x - 0.055, 1.05, AISLE_Z)
	_daylight.rotation.y = -PI * 0.5
	_daylight.visible = false
	add_child(_daylight)
	_sun = OmniLight3D.new()
	_sun.position = Vector3(door_x - 0.6, 1.3, AISLE_Z)
	_sun.light_color = DAYLIGHT
	_sun.light_energy = 0.0
	_sun.omni_range = 7.0
	_sun.visible = false
	add_child(_sun)
	# Whoever the Network sits at Desk 03 next: a chair and a back.
	_newcomer = Node3D.new()
	_newcomer.visible = false
	add_child(_newcomer)
	_block(Vector3(0.5, 0.95, 0.08), Vector3(0.0, 0.75, 0.22), Color("0d0c12"), _newcomer)
	_block(Vector3(0.46, 0.06, 0.46), Vector3(0.0, 0.46, 0.1), Color("0d0c12"), _newcomer)
	_newcomer_scene = newcomer
	# Your desk's sign, like the others', turned to the hall: you only see it
	# once you've left.
	_block(Vector3(0.02, 0.24, 0.66), Vector3(0.0, 2.2, 0.35), Color("0b0a10"), _newcomer)
	var sign := Label3D.new()
	sign.font = BroadcastTheme.HEADLINE_FONT
	sign.font_size = 48
	sign.pixel_size = 0.0017
	sign.outline_size = 0
	sign.shaded = false
	sign.modulate = BroadcastTheme.MUTED
	sign.text = "DESK %02d" % Season.MY_DESK
	sign.position = Vector3(-0.015, 2.2, 0.35)
	sign.rotation.y = -PI * 0.5
	_newcomer.add_child(sign)
	fade = ColorRect.new()
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.color = Color(0.0, 0.0, 0.0, 0.0)


func _ready() -> void:
	# The model's animation wants to be in the tree before it plays.
	var person := ActorModel.instantiate(_newcomer_scene)
	person.position = Vector3(0.0, 0.0, 0.1)
	person.rotation.y = PI
	_newcomer.add_child(person)
	ActorModel.play(person, &"idle", true)


## Plays `ending` ("rebel" or "loyal") out. Awaited by ShowFlow, which shows
## the ending's note once it returns. The room stays as the walk leaves it
## until reset().
func play(ending: String) -> void:
	playing = true
	var rebel := ending == "rebel"
	var facing := -PI * 0.5 if rebel else PI * 0.5
	# Up out of the chair, turning to the hall.
	await _glide(Vector3(0.0, STAND_HEIGHT, 0.4), facing, 0.0, 1.4, false)
	_newcomer.visible = not rebel
	var stop := _door_x - DOOR_GAP if rebel else LOYAL_STOP
	await _glide(Vector3(stop, STAND_HEIGHT, AISLE_Z), facing, 0.0, absf(stop) / WALK_SPEED, true)
	if rebel:
		await _open_door()
		await _glide(Vector3(stop + 1.6, STAND_HEIGHT, AISLE_Z), facing, 0.0, 1.8, true)
		await _fade_to(DAYLIGHT, 1.4)
	else:
		var back := YOUR_CHAIR - _camera.position
		await _glide(_camera.position, atan2(-back.x, -back.z), atan2(back.y, Vector2(back.x, back.z).length()), 1.8, false)
		await _hold(2.0)
		await _fade_to(Color.BLACK, 1.6)
	playing = false


## Back in the chair, facing the wall, with the door shut and nobody else at
## your desk: play carries on after either ending.
func reset() -> void:
	playing = false
	_camera.position = _rest
	_camera.rotation = Vector3.ZERO
	_door.rotation.y = 0.0
	_daylight.visible = false
	_sun.visible = false
	_sun.light_energy = 0.0
	_newcomer.visible = false
	fade.color.a = 0.0


## Whether the exit is standing open (for the tests).
func door_open() -> bool:
	return _door.rotation.y < DOOR_OPEN * 0.5


## Whether someone new is sitting at Desk 03.
func replaced() -> bool:
	return _newcomer.visible


## Moves the camera to `to`, turning to `yaw` and tilting to `pitch`, over
## `seconds`, eased at both ends. `walking` bobs the head a little with each
## step. A click skips straight to where it ends up.
func _glide(to: Vector3, yaw: float, pitch: float, seconds: float, walking: bool) -> void:
	var from := _camera.position
	var from_yaw := _camera.rotation.y
	var from_pitch := _camera.rotation.x
	var time := 0.0
	while time < seconds and not _flow.skipping():
		await get_tree().process_frame
		time += get_process_delta_time()
		var share := smoothstep(0.0, 1.0, minf(1.0, time / seconds))
		var at := from.lerp(to, share)
		if walking:
			at.y += sin(from.distance_to(at) / STEP * TAU) * BOB
		_camera.position = at
		_camera.rotation.y = lerp_angle(from_yaw, yaw, share)
		_camera.rotation.x = lerpf(from_pitch, pitch, share)
	_camera.position = to
	_camera.rotation.y = yaw
	_camera.rotation.x = pitch


## The exit swings open on daylight.
func _open_door() -> void:
	_daylight.visible = true
	_sun.visible = true
	var time := 0.0
	while time < 1.5 and not _flow.skipping():
		await get_tree().process_frame
		time += get_process_delta_time()
		var share := smoothstep(0.0, 1.0, minf(1.0, time / 1.5))
		_door.rotation.y = DOOR_OPEN * share
		_sun.light_energy = 3.5 * share
	_door.rotation.y = DOOR_OPEN
	_sun.light_energy = 3.5


func _fade_to(color: Color, seconds: float) -> void:
	fade.color = Color(color, 0.0)
	var time := 0.0
	while time < seconds and not _flow.skipping():
		await get_tree().process_frame
		time += get_process_delta_time()
		fade.color.a = minf(1.0, time / seconds)
	fade.color.a = 1.0


func _hold(seconds: float) -> void:
	var time := 0.0
	while time < seconds and not _flow.skipping():
		await get_tree().process_frame
		time += get_process_delta_time()


func _block(extent: Vector3, at: Vector3, color: Color, parent: Node3D) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = extent
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = at
	parent.add_child(part)
	return part
