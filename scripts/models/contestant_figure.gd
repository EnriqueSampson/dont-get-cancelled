extends Node3D

## A contestant as a model: the figure the stage draws, built in Blender
## (tools/blender/contestant.py). One file serves everyone; this dresses it
## for one contestant (suit, skin, hair, haircut, number), shows one of its
## faces and plays its animations.
##
## Loaded with `const ContestantFigure := preload(...)`: it has no class_name.

const MODEL: PackedScene = preload("res://assets/models/contestants/contestant.glb")
const FACES: Array[String] = ["calm", "low", "scared", "stare", "out", "dead"]
## Animations that repeat. The rest play once and hold their last frame.
const LOOPS: Array[String] = ["idle", "walk", "run", "brace", "low", "brink", "cheer"]
const HAIRCUTS := 3
const BIB := Color("f4ecff")
const INK := Color("07060c")
## One of the drawn figure's units, in metres (as in the Blender script).
const UNIT := 0.018

var _model: Node3D
var _player: AnimationPlayer
## Material name in the file ("Suit", "Skin"...) to the material this figure
## wears in its place.
var _materials := {}
var _number: Label3D
var _look := {}


func _init() -> void:
	_model = MODEL.instantiate()
	add_child(_model)
	_player = ActorModel.animation_player(_model)
	for mesh_instance: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		for surface in range(mesh_instance.mesh.get_surface_count()):
			var original := mesh_instance.mesh.surface_get_material(surface)
			if original == null:
				continue
			var role := original.resource_name
			if not _materials.has(role):
				var material := StandardMaterial3D.new()
				material.roughness = 0.85
				material.albedo_color = (original as BaseMaterial3D).albedo_color
				_materials[role] = material
			mesh_instance.set_surface_override_material(surface, _materials[role])
	_number = Label3D.new()
	_number.font = BroadcastTheme.HEADLINE_FONT
	_number.font_size = 64
	_number.pixel_size = 0.0027
	_number.outline_size = 0
	_number.modulate = INK
	_number.position = Vector3(0.0, 25.5 * UNIT, 8.2 * UNIT)
	_model.find_child("Torso", true, false).add_child(_number)
	face("calm")
	play("idle")


## Dresses the figure. `look` is StageView.look_of(): {suit, skin, hair,
## style}; style 3 is no hair. `number` goes on the bib.
func dress(look: Dictionary, number: int) -> void:
	_look = look
	_number.text = str(number)
	for cut in range(HAIRCUTS):
		(_model.find_child("Hair%d" % cut, true, false) as Node3D).visible = cut == int(look["style"])
	wash(0.0, Color.WHITE, 0.0)


## Recolours the figure as the picture needs it: `grey` toward grey (the
## dead), then `amount` toward `tint` (wet, chilled, the white of a hit).
func wash(grey: float, tint: Color, amount: float) -> void:
	if _look.is_empty():
		return
	var suit: Color = _look["suit"]
	var colours := {"Suit": suit, "Legs": suit.darkened(0.45), "Sleeve": suit.darkened(0.15), "Skin": _look["skin"], "Hair": _look["hair"], "Bib": BIB, "Ink": INK, "White": Color.WHITE}
	for role: String in colours:
		if not _materials.has(role):
			continue
		var base: Color = colours[role]
		var colour := base.lerp(Color(base.v * 0.6, base.v * 0.6, base.v * 0.6), grey)
		(_materials[role] as StandardMaterial3D).albedo_color = colour.lerp(tint, amount)


## Shows one face: "calm", "low", "scared", "stare", "out" or "dead".
func face(expression: String) -> void:
	for option: String in FACES:
		(_model.find_child("Face%s" % option.capitalize(), true, false) as Node3D).visible = option == expression


## Plays an animation: "idle", "walk", "run", "brace", "hit", "low", "brink",
## "death" or "cheer". One that doesn't repeat goes on to `then` if given.
func play(animation: String, then := "") -> void:
	if not ActorModel.play(_model, animation, LOOPS.has(animation), then):
		push_warning("ContestantFigure: no animation called %s" % animation)


## Holds one moment of an animation, for a still picture.
func hold(animation: String, seconds: float) -> void:
	_player.play(animation)
	_player.seek(seconds, true)
	_player.pause()
