extends SubViewport

## A room as a small 3D set: a floor, a back wall and furniture, seen from
## one fixed camera. StageView draws this picture where it would have drawn
## the room, and draws the contestants over it as it always has: flat
## figures standing in a room with depth.
##
## The camera is placed so the floor meets the figures' feet and a person
## in the room would be as tall as the figures are drawn (see frame()).
## Nothing in the room moves, so it is rendered again only when the room or
## its size changes.
##
## Loaded with `const StageSet := preload(...)`: it has no class_name.

const FURNITURE := "res://assets/third_party/kenney_furniture_kit/%s.glb"
## Kenney's furniture is about half life size.
const FURNITURE_SCALE := 2.3
## The rooms that have a set, and what stands in each: [model, how far
## across the room (0 left, 1 right), metres back from the contestants,
## degrees turned, metres off the floor].
const SETS := {
	"green": [
		["rugRectangle", 0.72, 1.2, 0.0, 0.0],
		["loungeSofaLong", 0.72, 2.3, 0.0, 0.0],
		["tableCoffee", 0.72, 1.2, 0.0, 0.0],
		["loungeChair", 0.9, 1.7, -50.0, 0.0],
		["lampRoundFloor", 0.97, 2.6, 0.0, 0.0],
		["cabinetTelevision", 0.38, 2.7, 0.0, 0.0],
		["televisionVintage", 0.38, 2.7, 0.0, 0.72],
		["bookcaseOpen", 0.2, 2.8, 0.0, 0.0],
		["sideTable", 0.53, 2.8, 0.0, 0.0],
		["kitchenCoffeeMachine", 0.53, 2.8, 0.0, 0.87],
		["pottedPlant", 0.05, 2.5, 0.0, 0.0],
		["plantSmall1", 0.2, 2.8, 0.0, 2.02],
	],
}
## The kit comes in pale wood and pink cushions. These are its materials by
## name, in colours that sit in this game's rooms.
const FURNITURE_COLOURS := {
	"wood": Color("6e4b34"),
	"woodDark": Color("412b1e"),
	"carpet": Color("8c3344"),
	"carpetDarker": Color("5e2330"),
	"carpetWhite": Color("cfc8b8"),
	"metal": Color("8b909c"),
	"metalMedium": Color("5c616c"),
	"metalDark": Color("2c2f36"),
	"plant": Color("3f8a4f"),
	"lamp": Color("ffe2a0"),
	"_defaultMat": Color("6e4b34"),
}
## The notice on each set's back wall.
const NOTICES := {"green": "REMEMBER: YOU SIGNED THE WAIVER"}
## How tall the drawn figure's 100 units are in the room, in metres.
const FIGURE_HEIGHT := 1.8
const FIELD_OF_VIEW := 26.0
const TILT_DEGREES := 6.0
const WALL_DISTANCE := 3.3
## Sharper than the control it is drawn into, up to this many times.
const MAX_DETAIL := 2.5
## The picture is at least this many pixels high, however small the control.
const DETAIL_HEIGHT := 260.0
## How many frames to render after something changes: the first can come
## before the furniture has loaded.
const SETTLE_FRAMES := 3

var room_id := ""
var _camera: Camera3D
var _props: Node3D
var _wall_material := StandardMaterial3D.new()
var _floor_material := StandardMaterial3D.new()
## Frames still to render before the picture is left alone.
var _unsettled := SETTLE_FRAMES
## How wide the room is at the contestants, in metres.
var _width := 12.0
var _framed := Vector2.ZERO
## One material for each of FURNITURE_COLOURS, shared by every prop.
var _furniture_materials := {}


static func has_set(id: String) -> bool:
	return SETS.has(id)


func _init() -> void:
	own_world_3d = true
	msaa_3d = Viewport.MSAA_2X
	var surroundings := WorldEnvironment.new()
	surroundings.environment = Environment.new()
	surroundings.environment.background_mode = Environment.BG_COLOR
	surroundings.environment.background_color = Color("07060c")
	surroundings.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	surroundings.environment.ambient_light_color = Color(0.8, 0.8, 0.9)
	surroundings.environment.ambient_light_energy = 0.5
	add_child(surroundings)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48.0, 28.0, 0.0)
	key_light.light_energy = 0.8
	key_light.shadow_enabled = true
	key_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	key_light.directional_shadow_max_distance = 40.0
	add_child(key_light)
	_camera = Camera3D.new()
	_camera.fov = FIELD_OF_VIEW
	add_child(_camera)
	var floor_mesh := MeshInstance3D.new()
	var floor_plane := PlaneMesh.new()
	floor_plane.size = Vector2(80.0, 30.0)
	floor_mesh.mesh = floor_plane
	floor_mesh.position = Vector3(0.0, 0.0, 15.0 - WALL_DISTANCE)
	floor_mesh.material_override = _floor_material
	add_child(floor_mesh)
	var wall_mesh := MeshInstance3D.new()
	var wall_plane := PlaneMesh.new()
	wall_plane.size = Vector2(80.0, 12.0)
	wall_plane.orientation = PlaneMesh.FACE_Z
	wall_mesh.mesh = wall_plane
	wall_mesh.position = Vector3(0.0, 6.0, -WALL_DISTANCE)
	wall_mesh.material_override = _wall_material
	add_child(wall_mesh)
	_floor_material.roughness = 0.9
	_wall_material.roughness = 0.95
	_props = Node3D.new()
	add_child(_props)


## Dresses the set as a room, in the wall and floor colours the drawn room
## uses.
func show_room(id: String, wall: Color, floor_colour: Color) -> void:
	# The drawn rooms are flat colour; lit, the same colours come out darker.
	if id == room_id:
		return
	_wall_material.albedo_color = wall.lightened(0.12)
	_floor_material.albedo_color = floor_colour.lightened(0.2)
	room_id = id
	_dress()


func _dress() -> void:
	_unsettled = SETTLE_FRAMES
	for child in _props.get_children():
		_props.remove_child(child)
		child.queue_free()
	for entry: Array in SETS.get(room_id, []):
		var scene: PackedScene = load(FURNITURE % entry[0])
		var prop := scene.instantiate() as Node3D
		prop.scale = Vector3.ONE * FURNITURE_SCALE
		prop.rotation_degrees.y = float(entry[3])
		_recolour(prop)
		_props.add_child(prop)
		# The kit's models have their corner at the origin: centre them.
		var box := prop.transform * ActorModel.bounds(prop)
		var middle := box.get_center()
		prop.position += Vector3((float(entry[1]) - 0.5) * _width - middle.x, float(entry[4]) - box.position.y, -float(entry[2]) - middle.z)
	if NOTICES.has(room_id):
		var notice := Label3D.new()
		notice.text = NOTICES[room_id]
		notice.font = BroadcastTheme.HEADLINE_FONT
		notice.font_size = 64
		notice.pixel_size = 0.0035
		notice.outline_size = 0
		notice.modulate = Color(1.0, 0.95, 0.8, 0.55)
		notice.position = Vector3(0.22 * _width, 1.85, -WALL_DISTANCE + 0.02)
		_props.add_child(notice)


func _recolour(prop: Node3D) -> void:
	for mesh_instance: MeshInstance3D in prop.find_children("*", "MeshInstance3D", true, false):
		for surface in range(mesh_instance.mesh.get_surface_count()):
			var original := mesh_instance.mesh.surface_get_material(surface)
			if original == null or not FURNITURE_COLOURS.has(original.resource_name):
				continue
			var role := original.resource_name
			if not _furniture_materials.has(role):
				var material := StandardMaterial3D.new()
				material.roughness = 0.85
				material.albedo_color = FURNITURE_COLOURS[role]
				if role == "lamp":
					material.emission_enabled = true
					material.emission = FURNITURE_COLOURS[role]
					material.emission_energy_multiplier = 0.8
				_furniture_materials[role] = material
			mesh_instance.set_surface_override_material(surface, _furniture_materials[role])


## Sets the camera for a picture `extent` pixels across in which the
## figures stand with their feet `ground` pixels down and are `tall` pixels
## high: the floor meets their feet, and the furniture is to their scale.
func frame(extent: Vector2, ground: float, tall: float) -> void:
	if extent == _framed or extent.x < 20.0 or extent.y < 20.0:
		return
	_framed = extent
	size = Vector2i(extent * clampf(DETAIL_HEIGHT / extent.y, 1.0, MAX_DETAIL))
	var half := tan(deg_to_rad(FIELD_OF_VIEW * 0.5))
	var tilt := deg_to_rad(TILT_DEGREES)
	var distance := FIGURE_HEIGHT * extent.y / (2.0 * half * tall)
	_camera.position = Vector3(0.0, distance * tan(tilt + atan((ground / extent.y - 0.5) * 2.0 * half)), distance)
	_camera.rotation = Vector3(-tilt, 0.0, 0.0)
	_width = 2.0 * distance * half * extent.x / extent.y
	_dress()


## Renders the room for a few frames after it changes, and then not at all.
func _process(_delta: float) -> void:
	render_target_update_mode = SubViewport.UPDATE_ONCE if _unsettled > 0 else SubViewport.UPDATE_DISABLED
	_unsettled = maxi(0, _unsettled - 1)
