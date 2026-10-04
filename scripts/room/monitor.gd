class_name Monitor
extends Node3D

## An old tube monitor set into the wall: a chunky casing with a chin for
## its camera label, knobs and a light, and behind curved glass a 2D panel
## rendered to a texture. The panel isn't interactive through the glass; the
## room asks hit() and pixel_at() where the pointer is instead.

const METRES_PER_PIXEL := 0.0015
## The casing's rim around the glass, and the taller strip underneath.
const SIDE := 0.008
const TOP := 0.012
const CHIN := 0.03
const DEPTH := 0.07
const CASING := Color("2b2824")
const TRIM := Color("4d483f")
## A new showrunner's sets were bought one at a time from wherever was
## selling: their casings don't match (set_condition()).
const WORN_CASINGS: Array[Color] = [Color("7a6f5c"), Color("4a484e"), Color("5a4433"), Color("2b2824")]
const WORN_TRIM := Color("6a6152")
const TAPE := Color("cfc39a")
## The Head of Programming's sets.
const EXECUTIVE_CASING := Color("121116")
const EXECUTIVE_TRIM := Color("b8933d")
const SCREEN_SHADER: Shader = preload("res://scripts/room/monitor.gdshader")

## The 2D panel on the screen.
var panel: Control
## The screen's width and height in metres.
var screen_size := Vector2.ZERO
var _pixels := Vector2i.ZERO
var _caption := ""
var _label: Label3D
var _viewport: SubViewport
## The backing the panel sits on, inside the viewport.
var _frame: ColorRect
var _glass: ShaderMaterial
var _lamp: StandardMaterial3D
var _casing: StandardMaterial3D
var _trim: StandardMaterial3D
var _knobs: Array[MeshInstance3D] = []
## The static the set holds when no burst is playing (set_static()).
var _held_static := 0.0
## A strip of tape holding a worn set's corner together, once there is one.
var _tape: MeshInstance3D


## `pixels` is the panel's size in 2D pixels (it sets the monitor's size);
## `render_scale` renders it sharper than that for high-density displays.
func _init(content: Control, pixels: Vector2i, caption: String, render_scale: int) -> void:
	panel = content
	_pixels = pixels
	_caption = caption
	screen_size = Vector2(pixels) * METRES_PER_PIXEL
	_viewport = SubViewport.new()
	_viewport.size = pixels * render_scale
	_viewport.size_2d_override = pixels
	_viewport.size_2d_override_stretch = true
	_viewport.disable_3d = true
	_viewport.gui_disable_input = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_viewport)
	_frame = ColorRect.new()
	_frame.color = BroadcastTheme.STUDIO
	_frame.theme = BroadcastTheme.build()
	_frame.size = Vector2(pixels)
	_viewport.add_child(_frame)
	if content != null:
		_frame.add_child(content)
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_glass = ShaderMaterial.new()
	_glass.shader = SCREEN_SHADER
	_glass.set_shader_parameter("screen", _viewport.get_texture())
	_glass.set_shader_parameter("line_count", pixels.y / 2.0)
	_glass.set_shader_parameter("aspect", float(pixels.x) / pixels.y)
	var quad := QuadMesh.new()
	quad.size = screen_size
	var screen := MeshInstance3D.new()
	screen.mesh = quad
	screen.material_override = _glass
	add_child(screen)

	var chin_y := -screen_size.y * 0.5 - CHIN * 0.5
	_casing = _matte(CASING)
	_trim = _matte(TRIM)
	_part(BoxMesh.new(), Vector3(screen_size.x + SIDE * 2.0, screen_size.y + TOP + CHIN, DEPTH), Vector3(0.0, (TOP - CHIN) * 0.5, -DEPTH * 0.5 - 0.002), _casing)
	# A lighter lip along the top of the chin, where the glass ends.
	_part(BoxMesh.new(), Vector3(screen_size.x, 0.003, 0.004), Vector3(0.0, -screen_size.y * 0.5 - 0.0015, 0.0), _trim)
	for knob in range(2):
		var dial := _part(CylinderMesh.new(), Vector3(0.014, 0.006, 0.014), Vector3(screen_size.x * 0.5 - 0.04 - knob * 0.022, chin_y, 0.002), _trim)
		dial.rotation.x = PI * 0.5
		_knobs.append(dial)
	_lamp = StandardMaterial3D.new()
	_lamp.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lamp.albedo_color = BroadcastTheme.LIVE_RED
	_part(BoxMesh.new(), Vector3(0.007, 0.007, 0.004), Vector3(screen_size.x * 0.5 - 0.014, chin_y, 0.001), _lamp)

	_label = Label3D.new()
	_label.font = BroadcastTheme.HEADLINE_FONT
	_label.font_size = 32
	_label.pixel_size = 0.00045
	_label.modulate = Color("8f887a")
	_label.outline_size = 0
	_label.shaded = false
	_label.position = Vector3(-screen_size.x * 0.5 + 0.006, chin_y, 0.002)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_label.text = caption
	add_child(_label)


## Puts `content` on this screen, taking it off whatever screen it was on:
## the One-Man Show's wall borrows the group wall's panels this way.
func hold(content: Control) -> void:
	if content.get_parent() == _frame:
		return
	if content.get_parent() != null:
		content.get_parent().remove_child(content)
	for child in _frame.get_children():
		if child != content:
			_frame.remove_child(child)
	_frame.add_child(content)
	panel = content
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Shows the recording clock after the camera label, and blinks the light.
func set_clock(text: String, lit: bool) -> void:
	_label.text = "%s  ·  REC %s" % [_caption, text]
	_lamp.albedo_color = BroadcastTheme.LIVE_RED if lit else BroadcastTheme.LIVE_RED.darkened(0.7)


## Whether the screen keeps redrawing its panel. Off, it holds its last
## picture; the panel carries on underneath.
func set_live(live: bool) -> void:
	# A set taken off the wall (the other wall's, in the One-Man Show) never draws.
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if live and visible else SubViewport.UPDATE_DISABLED


## Makes the scanlines `strength` deep (0 to 1) and `spacing` panel pixels
## apart. The default is mild, for monitors full of small text.
func set_scanlines(strength: float, spacing: float) -> void:
	_glass.set_shader_parameter("line_strength", strength)
	_glass.set_shader_parameter("line_count", _pixels.y / spacing)


## Holds the picture at `amount` static (0 to 1): a camera with no signal.
func set_static(amount: float) -> void:
	_held_static = amount
	_glass.set_shader_parameter("noise", amount)


## The tape losing tracking for `seconds`: a torn band runs down the
## picture and it shivers, then settles. For a death on air.
func tear(seconds: float) -> void:
	create_tween().tween_method(func(amount: float) -> void: _glass.set_shader_parameter("tear", amount), 1.0, 0.0, seconds).set_ease(Tween.EASE_IN)


## A burst of static that clears over `seconds`, like a channel change,
## back to whatever static the set is holding.
func glitch(seconds: float) -> void:
	create_tween().tween_method(func(amount: float) -> void: _glass.set_shader_parameter("noise", maxf(amount, _held_static)), 1.0, 0.0, seconds)


## How well kept the set is: "worn" (a new showrunner's: a casing that
## matches none of the others, a knob gone, tape on a corner, a picture
## that hums), "serviced", or "executive" (black and gold). `seed_value`
## picks which kind of wear this set has, so the wall doesn't repeat itself.
func set_condition(condition: String, seed_value: int) -> void:
	var worn := condition == "worn"
	var executive := condition == "executive"
	_casing.albedo_color = WORN_CASINGS[seed_value % WORN_CASINGS.size()] if worn else (EXECUTIVE_CASING if executive else CASING)
	_trim.albedo_color = WORN_TRIM if worn else (EXECUTIVE_TRIM if executive else TRIM)
	_trim.metallic = 0.6 if executive else 0.0
	_knobs[1].visible = not (worn and seed_value % 2 == 1)
	_glass.set_shader_parameter("hum", 1.0 if worn and seed_value % 3 != 1 else 0.0)
	var taped := worn and seed_value % 3 == 0
	if taped and _tape == null:
		# Across the top left corner, where the casing has come apart.
		_tape = _part(BoxMesh.new(), Vector3(0.045, 0.012, 0.002), Vector3(-screen_size.x * 0.5 + 0.006, screen_size.y * 0.5 + 0.0, 0.003), _matte(TAPE))
		_tape.rotation.z = -0.65
	if _tape != null:
		_tape.visible = taped


## Distance along the ray to this screen, or -1 if the ray misses it.
func hit(origin: Vector3, direction: Vector3) -> float:
	return ray_to_rect(self, screen_size * 0.5, origin, direction)


## Where on the panel (in its 2D pixels) the ray lands, or (-1, -1) if it
## misses the screen. Ignores the glass's slight bulge.
func pixel_at(origin: Vector3, direction: Vector3) -> Vector2:
	var distance := hit(origin, direction)
	if distance < 0.0:
		return Vector2(-1.0, -1.0)
	var point := global_transform.affine_inverse() * (origin + direction * distance)
	return Vector2((point.x / screen_size.x + 0.5) * _pixels.x, (0.5 - point.y / screen_size.y) * _pixels.y)


## Distance along a world-space ray to the rectangle `half` (half width and
## height) on `node`'s local XY plane, or -1 if it misses.
static func ray_to_rect(node: Node3D, half: Vector2, origin: Vector3, direction: Vector3) -> float:
	var inverse := node.global_transform.affine_inverse()
	var local_origin := inverse * origin
	var local_direction := inverse.basis * direction
	if absf(local_direction.z) < 0.00001:
		return -1.0
	var distance := -local_origin.z / local_direction.z
	if distance <= 0.0:
		return -1.0
	var point := local_origin + local_direction * distance
	return distance if absf(point.x) <= half.x and absf(point.y) <= half.y else -1.0


## Adds one piece of the casing: `mesh` sized to `extent`, at `at`.
func _part(mesh: PrimitiveMesh, extent: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var box := mesh as BoxMesh
	if box != null:
		box.size = extent
	var cylinder := mesh as CylinderMesh
	if cylinder != null:
		cylinder.top_radius = extent.x * 0.5
		cylinder.bottom_radius = extent.x * 0.5
		cylinder.height = extent.y
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = at
	add_child(part)
	return part


func _matte(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	return material
