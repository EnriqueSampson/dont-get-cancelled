class_name Corner
extends Node3D

## Your corner, behind the chair (S turns to it): a cabinet with the set that
## plays your reruns, a shelf with a tape for each season in the back
## catalogue, and whatever the trees have put here. A new showrunner's corner
## is moving boxes. Every node with a "prop" (Network.PROPS) adds a thing,
## and every renewal a trophy. Built from primitives, like the rest of the
## room; positions are in the room's own space, facing the chair.

## Where the shelf of tapes starts, and the gap between tapes. The cabinet
## under it is narrow enough to leave room in view for something on the
## floor at each end (LEFT and RIGHT, as you look at it).
const SHELF_AT := Vector3(0.62, 1.02, 1.62)
const TAPE_STEP := 0.085
const LEFT := 0.98
const RIGHT := -1.0
## The back wall's face, the cabinet's top, and where things stand on it.
const WALL := 1.8
const TOP := 0.72
const ON_TOP := 1.6
## Up to this many trophies, one per renewal.
const MAX_TROPHIES := 5
const FURNITURE := Color("262233")
const WALLS := Color("1b1826")
const CARDBOARD := Color("7d6040")
const METAL := Color("4e5358")
const BRASS := Color("b8933d")
const FEED_SHADER: Shader = preload("res://scripts/room/feed.gdshader")

## The camera the System puts up over your desk, once it has.
var eye: Node3D
var _reruns: RerunPanel
var _rerun_set: Monitor
## Everything that changes with the profile: tapes, props, trophies.
var _things: Node3D
## The clock's hands, if there is a clock: [hour, minute].
var _hands: Array[Node3D] = []


func _init() -> void:
	_block(Vector3(2.8, 2.4, 0.06), Vector3(0.0, 1.2, SHELF_AT.z + 0.22), WALLS)
	_block(Vector3(1.6, TOP, 0.42), Vector3(0.0, TOP * 0.5, SHELF_AT.z), FURNITURE)
	_reruns = RerunPanel.new()
	_rerun_set = Monitor.new(_reruns, Vector2i(300, 210), "RERUNS", clampi(roundi(DisplayServer.screen_get_scale()), 1, 2))
	_rerun_set.position = Vector3(-0.5, TOP + 0.21, SHELF_AT.z - 0.1)
	_rerun_set.rotation.y = PI
	add_child(_rerun_set)
	_sign("BACK CATALOGUE", 48, 0.001, BroadcastTheme.MUTED, Vector3(SHELF_AT.x - 0.28, SHELF_AT.y + 0.36, SHELF_AT.z + 0.18), self)
	var light := OmniLight3D.new()
	light.position = Vector3(0.0, 1.5, 0.9)
	light.light_color = Color("ffd9a0")
	light.light_energy = 0.7
	light.omni_range = 2.2
	add_child(light)
	# The System's camera: over the shelf, on you.
	eye = Node3D.new()
	eye.position = Vector3(-1.0, 2.0, SHELF_AT.z + 0.1)
	eye.visible = false
	add_child(eye)
	_block(Vector3(0.16, 0.1, 0.22), Vector3.ZERO, Color("0b0a10"), eye)
	_block(Vector3(0.03, 0.03, 0.02), Vector3(0.05, -0.02, -0.12), BroadcastTheme.LIVE_RED, eye, true)
	_things = Node3D.new()
	add_child(_things)


func _process(_delta: float) -> void:
	if _hands.is_empty():
		return
	var now := Time.get_time_dict_from_system()
	var minutes := int(now["minute"]) + int(now["second"]) / 60.0
	_hands[0].rotation.z = -TAU * (int(now["hour"]) % 12 + minutes / 60.0) / 12.0
	_hands[1].rotation.z = -TAU * minutes / 60.0


## Whether a pointer ray lands on the set that plays the reruns.
func set_hit(origin: Vector3, direction: Vector3) -> bool:
	return _rerun_set.hit(origin, direction) >= 0.0


## Turns the set to Channel 13 (showing `title`) or back to the reruns,
## through a burst of static. Channel 13 keeps a little snow on it.
func tune(on: bool, title: String) -> void:
	_rerun_set.glitch(0.5)
	_reruns.tune(on, title)
	_rerun_set.set_static(0.12 if on else 0.0)


## Lines the corner up with `profile`: the reruns, the tapes, what the trees
## have put here, a trophy per renewal and the System's camera.
func show_profile(profile: Profile) -> void:
	_reruns.show_profile(profile)
	remove_child(_things)
	_things.queue_free()
	_things = Node3D.new()
	add_child(_things)
	_hands.clear()
	var props := profile.props()
	_rerun_set.set_condition("serviced" if props.has("sets") else "worn", 5)
	eye.visible = profile.seen.has("camera")
	_tapes(profile)
	if not props.has("sets"):
		_boxes(props)
	for prop: String in props:
		match prop:
			"cooler":
				_cooler()
			"legal":
				_filing_cabinet()
			"plant":
				_plant(1.0 if props.has("legal") else 0.0)
			"crate":
				_crate(props.has("safe"))
			"late":
				_late_sets(mini(3, int(props[prop])))
			"coffee":
				_coffee()
			"radio":
				_radio()
			"phone":
				_phone()
			"safe":
				_safe()
			"neon":
				_neon()
			"clock":
				_clock()
			"poster":
				_poster()
			"contract":
				_contract()
			"office":
				_nameplate()
	if profile.renewals > 0:
		_trophies(mini(MAX_TROPHIES, profile.renewals))


## A tape for each season kept, and an empty space for each shelf still free.
func _tapes(profile: Profile) -> void:
	var slots := profile.rerun_slots()
	_block(Vector3(slots * TAPE_STEP + 0.06, 0.025, 0.2), Vector3(SHELF_AT.x - (slots - 1) * TAPE_STEP * 0.5, SHELF_AT.y - 0.0125, SHELF_AT.z), FURNITURE.lightened(0.08))
	for slot in range(slots):
		var at := Vector3(SHELF_AT.x - slot * TAPE_STEP, SHELF_AT.y + 0.1, SHELF_AT.z)
		if slot >= profile.catalogue.size():
			_block(Vector3(0.05, 0.004, 0.12), at - Vector3(0.0, 0.098, 0.0), Color("09080d"))
			continue
		var entry := profile.catalogue[slot]
		var tape := _block(Vector3(0.05, 0.2, 0.13), at, Color("17141f"))
		var spine := _sign(str(entry["title"]).to_upper(), 40, 0.0007, BroadcastTheme.GOLD if entry.get("renewed", false) else BroadcastTheme.TEXT, Vector3(0.0, 0.0, -0.067), tape)
		spine.rotation = Vector3(0.0, PI, PI * 0.5)


# --- What the trees put here -----------------------------------------------------------

## A new showrunner hasn't unpacked: boxes wherever nothing else stands yet.
func _boxes(props: Dictionary) -> void:
	if not props.has("cooler"):
		_box_stack(LEFT, 3)
	if not props.has("legal") and not props.has("plant"):
		_box_stack(RIGHT, 2)
	if not props.has("coffee") and not props.has("radio"):
		var box := _block(Vector3(0.3, 0.2, 0.26), Vector3(0.4, TOP + 0.1, ON_TOP), CARDBOARD)
		box.rotation.y = 0.12
		_sign("DESK 03\nMISC.", 40, 0.0011, Color("2a1d10"), Vector3(0.0, 0.0, -0.131), box)


func _box_stack(x: float, count: int) -> void:
	var y := 0.0
	for index in range(count):
		var size := Vector3(0.36, 0.3, 0.34) * (1.0 - index * 0.1)
		var box := _block(size, Vector3(x + index * 0.02 * signf(x), y + size.y * 0.5, ON_TOP - 0.05), CARDBOARD.darkened(index * 0.12))
		box.rotation.y = 0.1 * (index - 1)
		# Packing tape down the middle.
		_block(Vector3(0.05, 0.002, size.z + 0.002), Vector3(0.0, size.y * 0.5, 0.0), Color("a8916a"), box)
		y += size.y
	# On the top box, the one that shows over the cabinet.
	_sign("FRAGILE", 40, 0.0011, BroadcastTheme.DANGER.darkened(0.3), Vector3(x, y - 0.1, ON_TOP - 0.05 - 0.14), _things)


func _cooler() -> void:
	var x := LEFT
	_block(Vector3(0.3, 0.78, 0.3), Vector3(x, 0.39, ON_TOP), Color("bdb8ad"))
	_block(Vector3(0.18, 0.1, 0.01), Vector3(x, 0.62, ON_TOP - 0.155), Color("2a2830"))
	_block(Vector3(0.025, 0.035, 0.03), Vector3(x - 0.04, 0.6, ON_TOP - 0.17), Color("3a6fd0"))
	_block(Vector3(0.025, 0.035, 0.03), Vector3(x + 0.04, 0.6, ON_TOP - 0.17), BroadcastTheme.DANGER)
	var bottle := _round(0.12, 0.36, Vector3(x, 0.96, ON_TOP), Color(0.55, 0.78, 0.95, 0.75))
	(bottle.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_round(0.05, 0.05, Vector3(x, 1.16, ON_TOP), Color(0.55, 0.78, 0.95, 0.9))


func _filing_cabinet() -> void:
	var x := RIGHT
	_block(Vector3(0.38, 1.0, 0.4), Vector3(x, 0.5, ON_TOP), METAL)
	for drawer in range(3):
		var y := 0.84 - drawer * 0.31
		_block(Vector3(0.34, 0.28, 0.01), Vector3(x, y, ON_TOP - 0.203), METAL.lightened(0.08))
		_block(Vector3(0.1, 0.018, 0.02), Vector3(x, y - 0.05, ON_TOP - 0.215), Color("2b2e31"))
	_sign("LEGAL", 40, 0.0012, Color("1a1c1f"), Vector3(x, 0.89, ON_TOP - 0.21), _things)


## A pot plant, on the filing cabinet if there is one (`base` is how high
## it stands), and taller on the floor so it shows over the cabinet.
func _plant(base: float) -> void:
	var x := RIGHT
	var pot := 0.16 if base > 0.0 else 0.4
	var grow := 0.8 if base > 0.0 else 1.0
	_round(0.17, pot, Vector3(x, base + pot * 0.5, ON_TOP), Color("8a4b2e"))
	var green := Color("3f7a3a")
	for leaf: Array in [[Vector3(0.0, 0.2, 0.0), 0.15, 0.0], [Vector3(-0.09, 0.32, 0.02), 0.11, 0.08], [Vector3(0.08, 0.36, -0.02), 0.12, 0.04], [Vector3(0.0, 0.48, 0.0), 0.09, 0.12]]:
		var ball := _ball(float(leaf[1]) * grow, Vector3(x, base + pot, ON_TOP) + (leaf[0] as Vector3) * grow, green.lightened(float(leaf[2])))
		ball.scale = Vector3(1.0, 0.8, 1.0)


## A crate from the backlot, on the safe if there is one.
func _crate(on_safe: bool) -> void:
	var crate := _block(Vector3(0.2, 0.18, 0.2), Vector3(-0.16, TOP + (0.24 if on_safe else 0.0) + 0.09, ON_TOP), Color("6b4a2b"))
	for slat in range(2):
		_block(Vector3(0.205, 0.016, 0.205), Vector3(0.0, -0.04 + slat * 0.08, 0.0), Color("553a21"), crate)
	_sign("BACKLOT", 40, 0.0008, Color("d9c08a"), Vector3(0.0, 0.0, -0.103), crate)


## Small sets for the late-night reruns, stacked on top of the rerun set.
func _late_sets(count: int) -> void:
	var spots: Array[Vector3] = [Vector3(-0.62, 1.2, ON_TOP), Vector3(-0.38, 1.2, ON_TOP), Vector3(-0.5, 1.39, ON_TOP)]
	for index in range(count):
		var at := spots[index]
		_block(Vector3(0.24, 0.19, 0.16), at + Vector3(0.0, 0.0, 0.07), Color("1f1c22"))
		var glow := ShaderMaterial.new()
		glow.shader = FEED_SHADER
		glow.set_shader_parameter("tint", [BroadcastTheme.GOLD, BroadcastTheme.CYAN, BroadcastTheme.MAGENTA][index])
		glow.set_shader_parameter("seed", 11.0 + index)
		var quad := QuadMesh.new()
		quad.size = Vector2(0.2, 0.14)
		var screen := MeshInstance3D.new()
		screen.mesh = quad
		screen.material_override = glow
		screen.position = at + Vector3(0.0, 0.01, -0.011)
		screen.rotation.y = PI
		_things.add_child(screen)


func _coffee() -> void:
	var x := 0.6
	_block(Vector3(0.2, 0.32, 0.22), Vector3(x, TOP + 0.16, ON_TOP), Color("2e2a33"))
	_block(Vector3(0.2, 0.04, 0.2), Vector3(x, TOP + 0.3, ON_TOP - 0.03), Color("403b47"))
	_block(Vector3(0.012, 0.012, 0.005), Vector3(x + 0.06, TOP + 0.24, ON_TOP - 0.112), BroadcastTheme.DANGER, _things, true)
	# The mug under the spout.
	var mug := _round(0.06, 0.08, Vector3(x, TOP + 0.04, ON_TOP - 0.1), Color("e6e0d2"))
	_sign("NO.1", 40, 0.0005, Color("2a2830"), Vector3(0.0, 0.0, -0.031), mug)


func _radio() -> void:
	var x := 0.33
	var radio := _block(Vector3(0.24, 0.13, 0.1), Vector3(x, TOP + 0.065, ON_TOP - 0.02), Color("4b3a2a"))
	_block(Vector3(0.09, 0.09, 0.005), Vector3(-0.055, 0.0, -0.051), Color("221a13"), radio)
	_block(Vector3(0.08, 0.035, 0.005), Vector3(0.06, 0.02, -0.051), Color("d9a441"), radio, true)
	_sign("13", 40, 0.0006, BroadcastTheme.LIVE_RED, Vector3(0.06, 0.02, -0.055), radio)
	var aerial := _round(0.006, 0.2, Vector3(0.13, 0.1, 0.0), Color("8a8f94"), radio)
	aerial.rotation.z = -0.95


func _phone() -> void:
	var x := 0.08
	_block(Vector3(0.18, 0.06, 0.16), Vector3(x, TOP + 0.03, ON_TOP - 0.04), Color("8c1d22"))
	_block(Vector3(0.21, 0.04, 0.05), Vector3(x, TOP + 0.08, ON_TOP - 0.04), Color("6e161b"))
	_block(Vector3(0.06, 0.004, 0.06), Vector3(x, TOP + 0.062, ON_TOP - 0.1), Color("e6e0d2"))


func _safe() -> void:
	var safe := _block(Vector3(0.19, 0.24, 0.24), Vector3(-0.16, TOP + 0.12, ON_TOP), Color("2c3a33"))
	var dial := _round(0.06, 0.015, Vector3(0.03, 0.02, -0.125), Color("a7a9a2"), safe)
	dial.rotation.x = PI * 0.5
	_block(Vector3(0.012, 0.06, 0.02), Vector3(-0.07, 0.0, -0.125), Color("a7a9a2"), safe)


func _neon() -> void:
	var at := Vector3(0.0, 1.7, WALL - 0.03)
	_block(Vector3(0.44, 0.27, 0.015), at + Vector3(0.0, -0.01, 0.022), Color("121016"))
	var sign := _sign("1 HP", 72, 0.0022, BroadcastTheme.MAGENTA.lightened(0.35), at + Vector3(0.0, 0.02, 0.0), _things)
	sign.outline_size = 18
	sign.outline_modulate = BroadcastTheme.MAGENTA
	_sign("HANGING BY A THREAD", 40, 0.0009, BroadcastTheme.CYAN, at + Vector3(0.0, -0.105, 0.0), _things).outline_size = 6
	var light := OmniLight3D.new()
	light.position = at + Vector3(0.0, 0.0, -0.25)
	light.light_color = BroadcastTheme.MAGENTA
	light.light_energy = 0.5
	light.omni_range = 0.9
	_things.add_child(light)


func _clock() -> void:
	var at := Vector3(1.05, 1.86, WALL - 0.02)
	var face := _round(0.24, 0.03, at, Color("e6e0d2"))
	face.rotation.x = PI * 0.5
	var rim := _round(0.26, 0.025, at + Vector3(0.0, 0.0, 0.006), Color("15131a"))
	rim.rotation.x = PI * 0.5
	for hand: Array in [[0.07, 0.012], [0.1, 0.008]]:
		var pivot := Node3D.new()
		pivot.position = at + Vector3(0.0, 0.0, -0.018)
		pivot.rotation.y = PI
		_things.add_child(pivot)
		_block(Vector3(float(hand[1]), float(hand[0]), 0.004), Vector3(0.0, float(hand[0]) * 0.5, 0.0), Color("15131a"), pivot)
		_hands.append(pivot)
	_sign("NETWORK TIME", 40, 0.0008, BroadcastTheme.MUTED, at + Vector3(0.0, -0.165, 0.0), _things)


func _poster() -> void:
	var at := Vector3(1.05, 1.4, WALL - 0.012)
	_block(Vector3(0.34, 0.46, 0.015), at + Vector3(0.0, 0.0, 0.004), Color("0e0d12"))
	_block(Vector3(0.31, 0.43, 0.004), at + Vector3(0.0, 0.0, -0.004), BroadcastTheme.GOLD.darkened(0.15), _things, true)
	var sponsor: Dictionary = Content.SPONSORS["coffins"]
	var title := _sign(str(sponsor["name"]).to_upper(), 40, 0.0011, Color("1a1208"), at + Vector3(0.0, 0.1, -0.008), _things)
	title.width = 230.0
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var line := _sign(str(sponsor["text"]), 40, 0.0006, Color("3a2710"), at + Vector3(0.0, -0.1, -0.008), _things)
	line.width = 380.0
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.font = null


func _contract() -> void:
	var at := Vector3(0.62, 1.74, WALL - 0.012)
	_block(Vector3(0.3, 0.22, 0.015), at + Vector3(0.0, 0.0, 0.004), Color("3a2a1c"))
	_block(Vector3(0.27, 0.19, 0.004), at + Vector3(0.0, 0.0, -0.004), Color("d9d1bb"))
	_sign("A STANDING DEAL", 40, 0.0007, Color("2a2218"), at + Vector3(0.0, 0.06, -0.008), _things)
	for row in range(3):
		_block(Vector3(0.2, 0.004, 0.002), at + Vector3(0.0, 0.02 - row * 0.025, -0.007), Color("8f8770"))
	var seal := _round(0.04, 0.006, at + Vector3(0.08, -0.06, -0.008), BroadcastTheme.LIVE_RED.darkened(0.2))
	seal.rotation.x = PI * 0.5


func _nameplate() -> void:
	var at := Vector3(-0.3, 1.97, WALL - 0.012)
	var plate := _block(Vector3(0.62, 0.1, 0.012), at, BRASS)
	(plate.material_override as StandardMaterial3D).metallic = 0.7
	(plate.material_override as StandardMaterial3D).roughness = 0.35
	_sign("HEAD OF PROGRAMMING", 48, 0.0011, Color("2a1f0a"), at + Vector3(0.0, 0.0, -0.008), _things)


## A shelf on the wall with a gold cup for each renewal.
func _trophies(count: int) -> void:
	var at := Vector3(-0.72, 1.74, WALL - 0.06)
	_block(Vector3(0.56, 0.02, 0.12), at, FURNITURE.lightened(0.08))
	for index in range(count):
		var x := at.x + 0.22 - index * 0.11
		var cup := _round(0.06, 0.08, Vector3(x, at.y + 0.1, at.z), BRASS)
		(cup.mesh as CylinderMesh).bottom_radius = 0.018
		(cup.material_override as StandardMaterial3D).metallic = 0.7
		(cup.material_override as StandardMaterial3D).roughness = 0.3
		_round(0.05, 0.02, Vector3(x, at.y + 0.02, at.z), Color("15131a"))
		_round(0.012, 0.04, Vector3(x, at.y + 0.05, at.z), BRASS)
	_sign("RENEWED", 40, 0.0008, BroadcastTheme.GOLD, at + Vector3(0.0, -0.035, -0.061), _things)


# --- Building blocks --------------------------------------------------------------

## A box of `extent` at `at`, in `parent` (the changing things by default).
## `glows` makes it unshaded, for lights and screens.
func _block(extent: Vector3, at: Vector3, color: Color, parent: Node3D = null, glows := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = extent
	return _add(mesh, at, color, parent, glows)


## An upright cylinder `width` across and `height` tall.
func _round(width: float, height: float, at: Vector3, color: Color, parent: Node3D = null) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = width * 0.5
	mesh.bottom_radius = width * 0.5
	mesh.height = height
	mesh.radial_segments = 20
	return _add(mesh, at, color, parent, false)


func _ball(radius: float, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	return _add(mesh, at, color, null, false)


func _add(mesh: PrimitiveMesh, at: Vector3, color: Color, parent: Node3D, glows: bool) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	if glows:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = at
	(parent if parent != null else _things if _things != null else self).add_child(part)
	return part


## Words on something, turned to face the chair.
func _sign(text: String, font_size: int, pixel: float, color: Color, at: Vector3, parent: Node3D) -> Label3D:
	var label := Label3D.new()
	label.font = BroadcastTheme.HEADLINE_FONT
	label.font_size = font_size
	label.pixel_size = pixel
	label.outline_size = 0
	label.shaded = false
	label.modulate = color
	label.text = text
	label.position = at
	label.rotation.y = PI
	parent.add_child(label)
	return label
