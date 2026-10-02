extends Node3D

## A contestant as a model: the figure the stage draws, built in Blender
## (tools/blender/contestant.py). One file serves everyone; this dresses it
## for one contestant (their colours, their hair and what they wear, their
## number), shows one of its faces and plays its animations.
##
## Loaded with `const ContestantFigure := preload(...)`: it has no class_name.

const WardrobeArt := preload("res://scripts/ui/wardrobe_art.gd")
const MODEL: PackedScene = preload("res://assets/models/contestants/contestant.glb")
const FACES: Array[String] = ["calm", "low", "scared", "stare", "out", "dead"]
## Animations that repeat. The rest play once and hold their last frame.
const LOOPS: Array[String] = ["idle", "walk", "run", "brace", "low", "brink", "cheer"]
## The model's materials, and the body colour (WardrobeArt.body) each takes.
const ROLES := {"Suit": "torso", "Sleeve": "sleeve", "Forearm": "forearm", "Legs": "thigh", "Shins": "shin", "Shoes": "shoe", "Skin": "skin", "Bib": "suit"}
const BLEND_SECONDS := 0.12

var _model: Node3D
var _player: AnimationPlayer
## Material name in the file ("Suit", "Skin"...) to the material this figure
## wears in its place.
var _materials := {}
var _number: Label3D
var _look := {}
var _face := ""
## What the look added to the model (WardrobeArt.attach): its nodes, and
## each of its materials with the colour it should be.
var _worn: Array[Node3D] = []
var _worn_materials: Array = []
var _hide_face := false
## What wash() was last asked for, so a repeat costs nothing.
var _washed: Array = []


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
	_number.modulate = WardrobeArt.INK
	_number.position = Vector3(0.0, 25.5 * WardrobeArt.UNIT, 8.5 * WardrobeArt.UNIT)
	_model.find_child("Torso", true, false).add_child(_number)
	face("calm")
	play("idle")


## Dresses the figure in a look (see Wardrobe; pass WardrobeArt.wearing()
## for someone carrying a prop). `number` goes on the bib.
func dress(look: Dictionary, number: int) -> void:
	_look = look
	_washed = []
	_number.text = str(number)
	for node in _worn:
		node.get_parent().remove_child(node)
		node.queue_free()
	var added := WardrobeArt.attach(_model, look)
	_worn = added["nodes"]
	_worn_materials = added["materials"]
	_hide_face = added["hide_face"]
	var showing := _face
	_face = ""
	face(showing)
	wash(0.0, Color.WHITE, 0.0)


## Recolours the figure as the picture needs it: `grey` toward grey (the
## dead), then `amount` toward `tint` (wet, chilled), then `flash` toward
## white (a hit landing).
func wash(grey: float, tint: Color, amount: float, flash := 0.0) -> void:
	var wanted := [grey, tint, amount, flash]
	if _look.is_empty() or wanted == _washed:
		return
	_washed = wanted
	var shade := func(base: Color) -> Color:
		return base.lerp(Color(base.v * 0.6, base.v * 0.6, base.v * 0.6), grey).lerp(tint, amount).lerp(Color.WHITE, flash)
	var colours := WardrobeArt.body(_look)
	for role: String in _materials:
		var base: Color = colours[ROLES[role]] if ROLES.has(role) else (Color.WHITE if role == "White" else WardrobeArt.INK)
		(_materials[role] as StandardMaterial3D).albedo_color = shade.call(base)
	for pair: Array in _worn_materials:
		(pair[0] as StandardMaterial3D).albedo_color = shade.call(pair[1])


## Shows one face: "calm", "low", "scared", "stare", "out" or "dead". Under
## a paper bag there is no face to show.
func face(expression: String) -> void:
	if expression == _face:
		return
	_face = expression
	for option: String in FACES:
		(_model.find_child("Face%s" % option.capitalize(), true, false) as Node3D).visible = option == expression and not _hide_face


## Plays an animation, easing into it from whatever was playing: "idle",
## "walk", "run", "brace", "hit", "low", "brink", "death", "cheer" or
## "still". One that doesn't repeat holds its last frame.
func play(animation: String) -> void:
	if not _player.has_animation(animation):
		push_warning("ContestantFigure: no animation called %s" % animation)
		return
	_player.get_animation(animation).loop_mode = Animation.LOOP_LINEAR if LOOPS.has(animation) else Animation.LOOP_NONE
	_player.play(animation, BLEND_SECONDS)


## Holds one moment of an animation, for a still picture.
func hold(animation: String, seconds: float) -> void:
	_player.play(animation)
	_player.seek(seconds, true)
	_player.pause()
