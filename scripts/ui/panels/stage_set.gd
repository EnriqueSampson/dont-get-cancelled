extends SubViewport

## A room as a small 3D set: a floor, a back wall, and whatever stands in
## it, seen from one fixed camera. StageView draws this picture where it
## would have drawn the room, and draws the contestants over it as it
## always has: flat figures standing in a room with depth.
##
## The camera is placed so the floor meets the figures' feet and a person
## in the room would be as tall as the figures are drawn (see frame()). A
## room where nothing moves is rendered when it or its size changes and
## then left alone; one where something does is rendered every other frame.
##
## Each room is a list of props in SETS. A prop is a Dictionary, and what
## it is comes from one of these keys:
##   "model": a file under assets/third_party, as "kit/name";
##   "shape": "box", "cyl" (upright), "sphere", "cone" (point up) or "disc"
##            (facing the camera), with "size" in metres and a "colour";
##   "sign": words on the wall, with "size" (font size) and a "colour";
##   "light": a lamp's colour, with "energy" and "range";
##   "balls": how many balls to scatter over the floor;
##   "crowd": how many people sit in a row.
## Where it goes: "at" (how far across the room, 0 left to 1 right), "x"
## (metres on top of that), "back" (metres behind the contestants), "up"
## (metres off the floor: its base, or its middle with "centre"). "copies"
## repeats it, each one "step" further across ("step_x" in metres),
## "step_up" higher and "step_back" further back.
## How it looks: "tall" scales a model to that height and "scale" by that
## much; "turn" (degrees about upright) and "tilt" (degrees, x y z) turn
## it; "across" makes a shape that share of the room's width; "glow" lights
## a shape from within; "alpha" makes it see-through; "tint" darkens or
## colours a model; "shades" darkens a shape's copies by those amounts in
## turn, so copies that cross can be told apart.
## How it moves: "move", one of {"kind": "swing", "by": degrees, "speed"},
## "spin" ("axis", "speed"), "bob" ("by" metres, "speed"), "blink"
## ("speed", "on": the share of the time it shows), "drip" ("by" metres,
## "speed") or "flicker" (a light; "speed"). "phase" offsets one prop from
## the next. "pivot" is the height of the point a swinging thing hangs from.
##
## Loaded with `const StageSet := preload(...)`: it has no class_name.

const MODELS := "res://assets/third_party/%s.glb"
const FURNITURE := "kenney_furniture_kit/"
## Kenney's furniture is about half life size.
const FURNITURE_SCALE := 2.3
## The furniture kit comes in pale wood and pink cushions. These are its
## materials by name, in colours that sit in this game's rooms.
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
	"metalLight": Color("c3c8d2"),
	"carpetBlue": Color("2f5f7d"),
	"_defaultMat": Color("6e4b34"),
}
const STEEL := Color("8b909c")
const DARK := Color("1f1d26")
const WOOD := Color("4a2f20")
const GOLD := Color("ffd24a")
const SOFT: Array[Color] = [Color("e0483e"), Color("3f8fe0"), Color("f2c200"), Color("4fb85f"), Color("b061d6"), Color("ff8a3d")]

## The rooms that have a set: {"light": {"ambient": brightness, "colour":
## of that light, "key": the main light's brightness, "wall" and "floor":
## colours, if not the drawn room's}, "props": [...]}.
const SETS := {
	"green": {"props": [
		{"model": "kenney_furniture_kit/rugRectangle", "at": 0.72, "back": 1.2},
		{"model": "kenney_furniture_kit/loungeSofaLong", "at": 0.72, "back": 2.3},
		{"model": "kenney_furniture_kit/tableCoffee", "at": 0.72, "back": 1.2},
		{"model": "kenney_furniture_kit/loungeChair", "at": 0.9, "back": 1.7, "turn": -50.0},
		{"model": "kenney_furniture_kit/lampRoundFloor", "at": 0.97, "back": 2.6},
		{"model": "kenney_furniture_kit/cabinetTelevision", "at": 0.38, "back": 2.7},
		{"model": "kenney_furniture_kit/televisionVintage", "at": 0.38, "back": 2.7, "up": 0.72},
		{"model": "kenney_furniture_kit/bookcaseOpen", "at": 0.2, "back": 2.8},
		{"model": "kenney_furniture_kit/sideTable", "at": 0.53, "back": 2.8},
		{"model": "kenney_furniture_kit/kitchenCoffeeMachine", "at": 0.53, "back": 2.8, "up": 0.87},
		{"model": "kenney_furniture_kit/pottedPlant", "at": 0.05, "back": 2.5},
		{"model": "kenney_furniture_kit/plantSmall1", "at": 0.2, "back": 2.8, "up": 2.02},
		{"sign": "REMEMBER: YOU SIGNED THE WAIVER", "at": 0.72, "up": 1.85, "size": 64, "colour": Color(1.0, 0.95, 0.8, 0.55)},
	]},
	# Blades on pendulums swing between the contestants; saws turn at the back.
	"blades": {"light": {"ambient": 0.45, "key": 0.8}, "props": [
		{"model": "kenney_mini_arena/column", "tall": 2.3, "at": 0.03, "back": 2.9, "copies": 2, "step": 0.94},
		{"model": "kenney_mini_arena/weapon-rack", "tall": 1.3, "at": 0.14, "back": 3.0, "copies": 2, "step": 0.72},
		{"model": "kenney_platformer_kit/trap-spikes", "tall": 0.4, "at": 0.1, "back": 2.6, "copies": 9, "step": 0.1},
		{"model": "kenney_platformer_kit/saw", "tall": 1.5, "centre": true, "at": 0.4, "up": 0.6, "back": 2.2, "copies": 2, "step": 0.2, "move": {"kind": "spin", "axis": "z", "speed": 7.0}},
		# Four pendulums. Each hangs a little further back than the last and in
		# its own shade, with a dark edge, so they read apart when they cross.
		{"shape": "cyl", "size": Vector3(0.06, 2.6, 0.06), "colour": STEEL, "at": 0.23, "up": 2.1, "pivot": 4.7, "back": 0.5, "copies": 4, "step": 0.18, "step_back": 0.42, "move": {"kind": "swing", "by": 30.0, "speed": 1.7}},
		{"shape": "cone", "size": Vector3(1.42, 1.04, 0.05), "colour": Color("23262e"), "tilt": Vector3(180, 0, 0), "centre": true, "at": 0.23, "up": 1.75, "pivot": 4.7, "back": 0.53, "copies": 4, "step": 0.18, "step_back": 0.42, "move": {"kind": "swing", "by": 30.0, "speed": 1.7}},
		{"shape": "cone", "size": Vector3(1.3, 0.95, 0.07), "colour": Color("aab2c2"), "shades": [0.0, 0.22, 0.1, 0.32], "tilt": Vector3(180, 0, 0), "centre": true, "at": 0.23, "up": 1.75, "pivot": 4.7, "back": 0.5, "copies": 4, "step": 0.18, "step_back": 0.42, "move": {"kind": "swing", "by": 30.0, "speed": 1.7}},
		{"shape": "box", "size": Vector3(1.34, 0.12, 0.1), "colour": Color("4a4f5c"), "centre": true, "at": 0.23, "up": 2.2, "pivot": 4.7, "back": 0.5, "copies": 4, "step": 0.18, "step_back": 0.42, "move": {"kind": "swing", "by": 30.0, "speed": 1.7}},
	]},
	# A cooking segment's kitchen: counters along the back, the hob on, and
	# water dripping off the extractor.
	"kitchen": {"light": {"ambient": 0.6, "colour": Color(1.0, 0.95, 0.85), "key": 0.8}, "props": [
		{"model": "kenney_furniture_kit/kitchenCabinet", "at": 0.05, "back": 2.9, "copies": 5, "step_x": 0.8},
		{"model": "kenney_furniture_kit/kitchenStove", "at": 0.05, "x": 4.0, "back": 2.9},
		{"model": "kenney_furniture_kit/kitchenSink", "at": 0.05, "x": 1.6, "back": 2.9},
		{"model": "kenney_furniture_kit/kitchenCabinetUpper", "at": 0.05, "up": 1.9, "back": 3.05, "copies": 4, "step_x": 0.8},
		{"model": "kenney_furniture_kit/hoodModern", "at": 0.05, "x": 4.0, "up": 1.75, "back": 3.0},
		{"model": "kenney_furniture_kit/kitchenFridge", "at": 0.93, "back": 2.9},
		{"model": "kenney_furniture_kit/kitchenMicrowave", "at": 0.05, "x": 0.8, "up": 0.92, "back": 2.95},
		{"model": "kenney_furniture_kit/kitchenBlender", "at": 0.05, "x": 2.4, "up": 0.92, "back": 2.95},
		{"model": "kenney_furniture_kit/toaster", "at": 0.05, "x": 3.2, "up": 0.92, "back": 2.95},
		{"shape": "box", "size": Vector3(0.6, 0.05, 0.4), "colour": Color("ff7a2a"), "glow": 2.0, "at": 0.05, "x": 4.0, "up": 0.93, "back": 2.9},
		{"shape": "sphere", "size": Vector3(0.05, 0.05, 0.05), "colour": Color("9fe3f5"), "at": 0.05, "x": 1.6, "up": 1.6, "back": 2.8, "move": {"kind": "drip", "by": 0.7, "speed": 1.2}},
		{"shape": "box", "size": Vector3(1.0, 0.02, 7.0), "across": 1.3, "colour": Color("bfe9ff"), "alpha": 0.25, "up": 0.02, "back": 0.6},
		{"sign": "TODAY: SOMETHING COLD", "at": 0.62, "up": 2.55, "size": 60, "colour": Color(0.9, 0.97, 1.0, 0.55)},
	]},
	# Up among the lights: a ladder, a rail, lamps that swing, and one big
	# lamp picking out whoever is healthiest.
	"gantry": {"light": {"ambient": 0.35, "key": 0.6}, "props": [
		{"shape": "box", "size": Vector3(1.0, 0.1, 0.1), "across": 1.2, "colour": Color("2c2f36"), "at": 0.5, "up": 3.2, "back": 1.8},
		{"shape": "box", "size": Vector3(1.0, 0.06, 0.06), "across": 1.2, "colour": Color("2c2f36"), "at": 0.5, "up": 2.4, "back": 2.6},
		{"model": "kenney_furniture_kit/lampSquareCeiling", "at": 0.12, "up": 2.7, "pivot": 3.2, "back": 1.8, "copies": 4, "step": 0.25, "move": {"kind": "swing", "by": 6.0, "speed": 0.9}},
		{"light": Color(1.0, 0.9, 0.6), "energy": 2.2, "range": 4.0, "at": 0.5, "up": 2.8, "back": 1.2, "move": {"kind": "flicker", "speed": 0.7}},
		{"model": "kenney_platformer_kit/ladder", "tall": 3.2, "at": 0.06, "back": 2.4},
		{"model": "kenney_platformer_kit/ladder", "tall": 3.2, "at": 0.94, "back": 2.4},
		{"model": "kenney_furniture_kit/stairsOpen", "at": 0.8, "back": 3.0},
		{"model": "kenney_platformer_kit/crate", "tall": 0.7, "at": 0.3, "back": 2.9, "copies": 2, "step": 0.12},
		{"shape": "cone", "size": Vector3(1.6, 3.0, 1.6), "colour": Color(1.0, 0.95, 0.7), "alpha": 0.08, "centre": true, "at": 0.5, "up": 1.5, "back": 1.4},
		{"sign": "MIND YOUR HEAD", "at": 0.33, "up": 2.0, "size": 56, "colour": Color(1.0, 0.85, 0.3, 0.6)},
	]},
	# A press conference: rows of reporters' chairs facing a desk with a
	# microphone, and the camera flashes going off.
	"press": {"light": {"ambient": 0.5, "colour": Color(0.92, 0.94, 1.0), "key": 0.8}, "props": [
		{"model": "kenney_furniture_kit/desk", "at": 0.5, "back": 2.8},
		{"model": "kenney_furniture_kit/radio", "at": 0.45, "up": 0.78, "back": 2.8},
		{"model": "kenney_furniture_kit/laptop", "at": 0.56, "up": 0.78, "back": 2.8},
		{"model": "kenney_furniture_kit/chairDesk", "turn": 180.0, "at": 0.5, "back": 3.3},
		{"model": "kenney_furniture_kit/chair", "turn": 180.0, "at": 0.08, "back": 1.9, "copies": 3, "step": 0.09},
		{"model": "kenney_furniture_kit/chair", "turn": 180.0, "at": 0.74, "back": 1.9, "copies": 3, "step": 0.09},
		{"model": "kenney_furniture_kit/televisionModern", "at": 0.15, "up": 1.4, "back": 3.2},
		{"model": "kenney_furniture_kit/televisionModern", "at": 0.85, "up": 1.4, "back": 3.2},
		{"model": "kenney_furniture_kit/coatRackStanding", "at": 0.96, "back": 2.6},
		{"shape": "box", "size": Vector3(2.2, 0.5, 0.04), "colour": Color("1f2a44"), "at": 0.5, "up": 2.3, "back": 3.25},
		{"sign": "PRESS", "at": 0.5, "up": 2.18, "back": 3.2, "size": 90, "colour": Color(1.0, 1.0, 1.0, 0.9)},
		{"shape": "sphere", "size": Vector3(0.12, 0.12, 0.12), "colour": Color("ffffff"), "glow": 6.0, "at": 0.12, "up": 1.3, "back": 1.6, "copies": 5, "step": 0.19, "move": {"kind": "blink", "speed": 2.3, "on": 0.08}},
	]},
	# Water over the floor, and more coming.
	"splash": {"light": {"ambient": 0.5, "colour": Color(0.75, 0.88, 1.0), "key": 0.7}, "props": [
		{"shape": "box", "size": Vector3(1.0, 0.03, 9.0), "across": 1.3, "colour": Color("40b0ff"), "alpha": 0.42, "up": 0.1, "back": 0.5, "move": {"kind": "bob", "by": 0.03, "speed": 2.0}},
		{"model": "kenney_furniture_kit/bathtub", "at": 0.2, "back": 2.5},
		{"model": "kenney_furniture_kit/shower", "tall": 2.7, "at": 0.92, "back": 2.8},
		{"model": "kenney_furniture_kit/bathroomSink", "at": 0.6, "back": 3.0},
		{"model": "kenney_furniture_kit/washer", "at": 0.74, "back": 2.8},
		{"model": "kenney_factory_kit/pipe-large-long", "tall": 0.5, "at": 0.02, "up": 3.0, "back": 3.0, "copies": 13, "step": 0.08},
		{"shape": "sphere", "size": Vector3(0.1, 0.14, 0.1), "colour": Color("9be2ff"), "glow": 0.4, "at": 0.12, "up": 3.0, "back": 1.4, "copies": 5, "step": 0.19, "move": {"kind": "drip", "by": 2.9, "speed": 0.8}},
		{"shape": "sphere", "size": Vector3(0.6, 0.6, 0.6), "colour": Color("e0483e"), "at": 0.44, "up": 0.08, "back": 1.7, "move": {"kind": "bob", "by": 0.05, "speed": 1.6}},
	]},
	# One bulb, and things that watch.
	"dark": {"light": {"ambient": 0.07, "key": 0.04}, "props": [
		{"shape": "cyl", "size": Vector3(0.02, 1.9, 0.02), "colour": DARK, "at": 0.5, "up": 3.2, "pivot": 5.1, "back": 0.9, "move": {"kind": "swing", "by": 7.0, "speed": 0.9}},
		{"shape": "sphere", "size": Vector3(0.18, 0.22, 0.18), "colour": Color("ffe9b0"), "glow": 4.0, "centre": true, "at": 0.5, "up": 3.1, "pivot": 5.1, "back": 0.9, "move": {"kind": "swing", "by": 7.0, "speed": 0.9}},
		{"light": Color("ffdca0"), "energy": 1.6, "range": 7.0, "at": 0.5, "up": 3.0, "pivot": 5.1, "back": 0.9, "move": {"kind": "swing", "by": 7.0, "speed": 0.9}},
		{"shape": "sphere", "size": Vector3(0.09, 0.09, 0.05), "colour": Color("ffe36b"), "glow": 3.0, "at": 0.1, "x": -0.11, "up": 2.0, "back": 3.2, "copies": 2, "step_x": 0.22, "phase_step": 0.0, "move": {"kind": "blink", "speed": 0.31, "on": 0.86}},
		{"shape": "sphere", "size": Vector3(0.09, 0.09, 0.05), "colour": Color("ffe36b"), "glow": 3.0, "at": 0.3, "x": -0.11, "up": 1.1, "back": 3.2, "copies": 2, "step_x": 0.22, "phase_step": 0.0, "move": {"kind": "blink", "speed": 0.23, "on": 0.8, "phase": 0.4}},
		{"shape": "sphere", "size": Vector3(0.09, 0.09, 0.05), "colour": Color("ffe36b"), "glow": 3.0, "at": 0.74, "x": -0.11, "up": 1.5, "back": 3.2, "copies": 2, "step_x": 0.22, "phase_step": 0.0, "move": {"kind": "blink", "speed": 0.27, "on": 0.84, "phase": 0.7}},
		{"shape": "sphere", "size": Vector3(0.09, 0.09, 0.05), "colour": Color("ff6b5a"), "glow": 3.0, "at": 0.92, "x": -0.11, "up": 2.3, "back": 3.2, "copies": 2, "step_x": 0.22, "phase_step": 0.0, "move": {"kind": "blink", "speed": 0.19, "on": 0.7, "phase": 0.2}},
		{"model": "kenney_platformer_kit/crate", "tall": 0.9, "at": 0.07, "back": 2.6},
		{"model": "kenney_platformer_kit/crate-strong", "tall": 1.1, "at": 0.9, "back": 2.7},
		{"model": "kenney_platformer_kit/barrel", "tall": 1.0, "at": 0.2, "back": 2.9},
	]},
	# A tank, a furnace, and pipes that are too hot to stand near.
	"boiler": {"light": {"ambient": 0.4, "colour": Color(1.0, 0.8, 0.65), "key": 0.6}, "props": [
		{"shape": "cyl", "size": Vector3(2.2, 2.9, 2.2), "colour": Color("8a4a2c"), "at": 0.1, "back": 2.3},
		{"shape": "sphere", "size": Vector3(2.2, 1.2, 2.2), "colour": Color("8a4a2c"), "centre": true, "at": 0.1, "up": 2.9, "back": 2.3},
		{"shape": "cyl", "size": Vector3(2.3, 0.2, 2.3), "colour": Color("5a2e1b"), "at": 0.1, "up": 1.3, "back": 2.3},
		{"shape": "box", "size": Vector3(1.8, 1.4, 0.7), "colour": Color("2a1a14"), "at": 0.84, "back": 2.9},
		{"shape": "box", "size": Vector3(1.1, 0.55, 0.1), "colour": Color("ff7a1a"), "glow": 2.6, "at": 0.84, "up": 0.4, "back": 2.52},
		{"light": Color("ff7a2a"), "energy": 1.8, "range": 6.0, "at": 0.84, "up": 0.9, "back": 1.8, "move": {"kind": "flicker", "speed": 1.0}},
		{"model": "kenney_factory_kit/pipe-large-long", "tall": 0.6, "at": 0.03, "up": 2.7, "back": 3.0, "copies": 11, "step": 0.095},
		{"model": "kenney_factory_kit/pipe-large-valve", "tall": 0.62, "at": 0.5, "up": 2.7, "back": 2.9},
		{"model": "kenney_factory_kit/machine", "tall": 1.9, "at": 0.42, "back": 2.5},
		{"model": "kenney_factory_kit/cog-a", "scale": 1.2, "tilt": Vector3(90, 0, 0), "centre": true, "at": 0.62, "up": 1.5, "back": 3.1, "move": {"kind": "spin", "axis": "z", "speed": 1.1}},
		{"model": "kenney_factory_kit/cog-c", "scale": 0.9, "tilt": Vector3(90, 0, 0), "centre": true, "at": 0.62, "x": 0.95, "up": 2.2, "back": 3.1, "move": {"kind": "spin", "axis": "z", "speed": -1.47}},
		{"model": "kenney_factory_kit/warning-orange", "tall": 1.3, "at": 0.28, "back": 2.2},
	]},
	# Two beds, a drip and a heart monitor.
	"infirmary": {"light": {"ambient": 0.6, "key": 0.8}, "props": [
		{"model": "kenney_furniture_kit/bedSingle", "turn": 90.0, "at": 0.22, "back": 2.0},
		{"model": "kenney_furniture_kit/bedSingle", "turn": -90.0, "at": 0.8, "back": 2.0},
		{"shape": "box", "size": Vector3(1.5, 1.5, 0.05), "colour": Color("ece8f2"), "at": 0.5, "up": 1.85, "back": 3.25},
		{"shape": "box", "size": Vector3(1.0, 0.32, 0.06), "colour": Color("c8372d"), "at": 0.5, "up": 2.44, "back": 3.2},
		{"shape": "box", "size": Vector3(0.32, 1.0, 0.07), "colour": Color("c8372d"), "at": 0.5, "up": 2.1, "back": 3.2},
		{"shape": "cyl", "size": Vector3(0.5, 0.05, 0.5), "colour": STEEL, "at": 0.36, "back": 1.7},
		{"shape": "cyl", "size": Vector3(0.05, 2.1, 0.05), "colour": STEEL, "at": 0.36, "back": 1.7},
		{"shape": "box", "size": Vector3(0.24, 0.34, 0.08), "colour": Color("e8f4ff"), "alpha": 0.8, "at": 0.36, "x": 0.14, "up": 1.7, "back": 1.7},
		{"model": "kenney_furniture_kit/sideTable", "at": 0.6, "back": 2.9},
		{"model": "kenney_furniture_kit/computerScreen", "at": 0.6, "up": 0.87, "back": 2.9},
		{"shape": "box", "size": Vector3(0.5, 0.04, 0.02), "colour": Color("4fe0a0"), "glow": 3.0, "at": 0.6, "up": 1.2, "back": 2.76, "move": {"kind": "blink", "speed": 1.1, "on": 0.6}},
		{"model": "kenney_furniture_kit/bathroomCabinet", "at": 0.4, "up": 1.5, "back": 3.2},
		{"model": "kenney_furniture_kit/lampSquareFloor", "at": 0.96, "back": 2.9},
		{"model": "kenney_furniture_kit/trashcan", "at": 0.04, "back": 2.9},
	]},
	# Sofas, a bar, and a reminder of who is paying.
	"lounge": {"light": {"ambient": 0.55, "colour": Color(1.0, 0.92, 0.75), "key": 0.8}, "props": [
		{"model": "kenney_furniture_kit/rugRound", "at": 0.26, "back": 1.6},
		{"model": "kenney_furniture_kit/loungeDesignSofa", "at": 0.26, "back": 2.6},
		{"model": "kenney_furniture_kit/loungeDesignChair", "at": 0.08, "back": 1.9, "turn": 45.0},
		{"model": "kenney_furniture_kit/tableCoffee", "at": 0.26, "back": 1.5},
		{"model": "kenney_furniture_kit/kitchenBar", "at": 0.6, "back": 2.7, "copies": 4, "step_x": 0.98},
		{"model": "kenney_furniture_kit/stoolBar", "at": 0.6, "x": 0.3, "back": 1.9, "copies": 3, "step_x": 1.15},
		{"model": "kenney_food_kit/cocktail", "tall": 0.4, "at": 0.6, "x": 0.5, "up": 0.97, "back": 2.7},
		{"model": "kenney_food_kit/wine-red", "tall": 0.55, "at": 0.6, "x": 2.2, "up": 0.97, "back": 2.7},
		{"model": "kenney_furniture_kit/bookcaseOpen", "at": 0.6, "x": 1.5, "back": 3.1},
		{"model": "kenney_furniture_kit/speaker", "at": 0.97, "back": 2.9},
		{"model": "kenney_furniture_kit/pottedPlant", "at": 0.03, "back": 2.8},
		{"model": "kenney_furniture_kit/lampRoundFloor", "at": 0.45, "back": 2.9},
		{"sign": "TONIGHT'S SUFFERING IS SPONSORED", "at": 0.26, "up": 2.35, "size": 60, "colour": Color(1.0, 0.82, 0.3, 0.8)},
	]},
	# A booth, a camera and a red light.
	"confessional": {"light": {"ambient": 0.32, "colour": Color(0.85, 0.75, 1.0), "key": 0.5}, "props": [
		{"shape": "box", "size": Vector3(2.8, 3.0, 0.2), "colour": WOOD, "at": 0.5, "back": 3.1},
		{"shape": "box", "size": Vector3(0.2, 3.0, 1.2), "colour": WOOD, "at": 0.5, "x": -1.4, "back": 2.5, "copies": 2, "step_x": 2.8},
		{"shape": "box", "size": Vector3(3.2, 0.25, 1.5), "colour": Color("3a2418"), "at": 0.5, "up": 3.0, "back": 2.45},
		{"shape": "box", "size": Vector3(0.9, 0.9, 0.05), "colour": Color("c9a26b"), "alpha": 0.6, "at": 0.5, "up": 1.3, "back": 2.95},
		{"model": "kenney_graveyard_kit/bench", "tall": 0.9, "at": 0.5, "back": 2.5},
		{"shape": "box", "size": Vector3(1.3, 4.4, 0.15), "colour": Color("4b2166"), "at": 0.02, "back": 3.0, "copies": 2, "step": 0.96},
		{"shape": "cyl", "size": Vector3(0.08, 1.35, 0.08), "colour": DARK, "at": 0.2, "back": 1.5},
		{"shape": "box", "size": Vector3(0.34, 0.34, 0.6), "colour": DARK, "at": 0.2, "up": 1.35, "back": 1.5},
		{"shape": "disc", "size": Vector3(0.24, 0.24, 0.1), "colour": Color("3d4460"), "centre": true, "at": 0.2, "up": 1.52, "back": 1.15},
		{"shape": "sphere", "size": Vector3(0.08, 0.08, 0.08), "colour": Color("ff3030"), "glow": 4.0, "at": 0.2, "x": 0.12, "up": 1.72, "back": 1.4, "move": {"kind": "blink", "speed": 0.9, "on": 0.55}},
		{"model": "kenney_graveyard_kit/pillar-small", "tall": 1.0, "at": 0.8, "back": 2.6},
		{"model": "kenney_graveyard_kit/candle-multiple", "tall": 0.45, "at": 0.8, "up": 1.0, "back": 2.6},
		{"light": Color("ffb060"), "energy": 1.0, "range": 4.0, "at": 0.8, "up": 1.6, "back": 2.2, "move": {"kind": "flicker", "speed": 1.3}},
		{"sign": "TELL US EVERYTHING", "at": 0.5, "up": 2.45, "back": 2.9, "size": 56, "colour": Color(1.0, 0.9, 0.7, 0.7)},
	]},
	# Meat on hooks, and ice.
	"locker": {"light": {"ambient": 0.55, "colour": Color(0.7, 0.86, 1.0), "key": 0.6}, "props": [
		{"shape": "box", "size": Vector3(1.0, 0.08, 0.08), "across": 1.2, "colour": STEEL, "at": 0.5, "up": 3.4, "back": 1.5},
		{"shape": "cyl", "size": Vector3(0.03, 0.4, 0.03), "colour": STEEL, "at": 0.23, "up": 3.0, "pivot": 3.4, "back": 1.5, "copies": 4, "step": 0.18, "move": {"kind": "swing", "by": 3.0, "speed": 0.8}},
		{"model": "kenney_food_kit/whole-ham", "tint": Color(1.0, 0.96, 0.96), "scale": 2.2, "tilt": Vector3(90, 0, 0), "at": 0.23, "up": 1.75, "pivot": 3.4, "back": 1.5, "copies": 2, "step": 0.36, "phase_step": 1.4, "move": {"kind": "swing", "by": 3.0, "speed": 0.8}},
		{"model": "kenney_food_kit/meat-ribs", "tint": Color(1.0, 0.96, 0.96), "scale": 2.4, "tilt": Vector3(90, 0, 0), "at": 0.41, "up": 2.1, "pivot": 3.4, "back": 1.5, "move": {"kind": "swing", "by": 3.0, "speed": 0.8, "phase": 0.7}},
		{"model": "kenney_food_kit/fish", "tint": Color(1.0, 0.96, 0.96), "scale": 1.7, "tilt": Vector3(90, 0, 0), "at": 0.77, "up": 1.95, "pivot": 3.4, "back": 1.5, "move": {"kind": "swing", "by": 3.0, "speed": 0.8, "phase": 2.1}},
		{"model": "kenney_furniture_kit/kitchenFridgeLarge", "at": 0.05, "back": 2.9, "copies": 2, "step": 0.9},
		{"shape": "box", "size": Vector3(0.9, 0.9, 0.9), "colour": Color("bfe9ff"), "alpha": 0.55, "at": 0.3, "back": 2.8},
		{"shape": "box", "size": Vector3(0.7, 0.7, 0.7), "colour": Color("bfe9ff"), "alpha": 0.55, "at": 0.35, "back": 2.2},
		{"shape": "box", "size": Vector3(1.1, 0.6, 1.0), "colour": Color("bfe9ff"), "alpha": 0.55, "at": 0.68, "back": 2.7},
		{"shape": "cone", "size": Vector3(0.18, 0.6, 0.18), "colour": Color("dff4ff"), "alpha": 0.85, "tilt": Vector3(180, 0, 0), "centre": true, "at": 0.03, "up": 3.75, "back": 3.1, "copies": 15, "step": 0.067},
		{"model": "kenney_platformer_kit/crate", "tall": 0.8, "at": 0.52, "back": 2.9},
	]},
	# The audience, behind glass, close enough to see.
	"gallery": {"light": {"ambient": 0.45, "key": 0.7}, "props": [
		{"shape": "box", "size": Vector3(1.0, 0.45, 0.9), "across": 0.96, "colour": DARK, "at": 0.5, "back": 2.6},
		{"shape": "box", "size": Vector3(1.0, 1.05, 0.5), "across": 0.96, "colour": DARK, "at": 0.5, "back": 3.1},
		{"crowd": 13, "at": 0.08, "step": 0.07, "up": 0.45, "back": 2.6},
		{"crowd": 12, "at": 0.115, "step": 0.07, "up": 1.05, "back": 3.1},
		{"shape": "box", "size": Vector3(1.0, 2.5, 0.05), "across": 0.94, "colour": Color("9fd8ff"), "alpha": 0.13, "at": 0.5, "up": 0.9, "back": 2.1},
		{"shape": "box", "size": Vector3(1.0, 0.12, 0.12), "across": 0.96, "colour": STEEL, "at": 0.5, "up": 0.9, "back": 2.1, "copies": 2, "step_up": 2.5},
		{"shape": "box", "size": Vector3(2.2, 0.55, 0.1), "colour": DARK, "at": 0.5, "up": 3.5, "back": 2.05},
		{"sign": "APPLAUSE", "at": 0.5, "up": 3.78, "back": 1.95, "size": 96, "colour": GOLD, "move": {"kind": "blink", "speed": 0.55, "on": 0.6}},
	]},
	# Everything the show has ever pointed at anyone.
	"armoury": {"light": {"ambient": 0.5, "key": 0.8}, "props": [
		{"model": "kenney_mini_arena/weapon-rack", "tall": 1.35, "at": 0.16, "back": 3.0, "copies": 2, "step": 0.17},
		{"model": "kenney_mini_arena/weapon-sword", "tall": 1.3, "at": 0.55, "up": 1.5, "back": 3.2, "copies": 3, "step_x": 0.42},
		{"model": "kenney_mini_arena/weapon-spear", "tall": 2.0, "at": 0.7, "up": 1.0, "back": 3.2, "copies": 3, "step_x": 0.38},
		{"model": "kenney_mini_arena/statue", "tall": 2.5, "at": 0.03, "back": 2.8},
		{"model": "kenney_furniture_kit/table", "at": 0.5, "back": 2.2},
		{"model": "kenney_blaster_kit/blaster-a", "tall": 0.45, "turn": 90.0, "at": 0.5, "x": -0.45, "up": 0.78, "back": 2.2},
		{"model": "kenney_blaster_kit/blaster-g", "tall": 0.36, "turn": 90.0, "at": 0.5, "x": 0.5, "up": 0.78, "back": 2.2},
		{"model": "kenney_blaster_kit/target-large", "tall": 1.2, "turn": 90.0, "at": 0.88, "up": 0.9, "back": 3.1},
		{"model": "kenney_blaster_kit/target-small", "tall": 0.8, "turn": 90.0, "at": 0.96, "up": 1.5, "back": 3.1},
		{"model": "kenney_blaster_kit/crate-wide", "tall": 0.7, "turn": 90.0, "at": 0.3, "back": 2.2},
		{"model": "kenney_blaster_kit/crate-medium", "tall": 0.7, "turn": 90.0, "at": 0.8, "back": 2.4},
		{"model": "kenney_blaster_kit/grenade-a", "tall": 0.3, "at": 0.8, "x": -0.35, "up": 0.7, "back": 2.4, "copies": 3, "step_x": 0.3},
		{"model": "kenney_platformer_kit/bomb", "tall": 0.75, "at": 0.4, "back": 2.9},
		{"sign": "PROPS. PROBABLY.", "at": 0.36, "up": 2.3, "size": 64, "colour": Color(1.0, 0.95, 0.8, 0.55)},
	]},
	# Soft play, with terms.
	"ballpit": {"light": {"ambient": 0.7, "key": 0.9}, "props": [
		{"balls": 90},
		{"shape": "box", "size": Vector3(1.3, 0.9, 0.7), "colour": SOFT[0], "at": 0.08, "back": 3.0},
		{"shape": "box", "size": Vector3(1.0, 1.5, 0.7), "colour": SOFT[1], "at": 0.19, "back": 3.0},
		{"shape": "cyl", "size": Vector3(1.0, 1.2, 1.0), "colour": SOFT[3], "at": 0.93, "back": 2.8},
		{"shape": "box", "size": Vector3(1.5, 0.7, 0.7), "colour": SOFT[2], "at": 0.82, "back": 3.0},
		{"shape": "box", "size": Vector3(1.4, 0.16, 1.0), "colour": SOFT[0], "at": 0.52, "up": 1.9, "back": 2.9},
		{"model": "kenney_platformer_kit/ladder", "tall": 1.9, "at": 0.52, "x": -0.5, "back": 2.35},
		{"shape": "box", "size": Vector3(2.6, 0.12, 1.0), "colour": SOFT[2], "tilt": Vector3(0, 0, -36), "centre": true, "at": 0.52, "x": 1.7, "up": 1.15, "back": 2.9},
		{"sign": "SOFT PLAY (TERMS APPLY)", "at": 0.3, "up": 2.4, "size": 60, "colour": Color(1.0, 1.0, 1.0, 0.6)},
	]},
	# Candles, a window, and somewhere to put you.
	"chapel": {"light": {"ambient": 0.34, "colour": Color(0.95, 0.88, 1.0), "key": 0.45}, "props": [
		{"shape": "box", "size": Vector3(1.7, 3.0, 0.08), "colour": DARK, "at": 0.5, "up": 1.1, "back": 3.25},
		{"shape": "box", "size": Vector3(0.42, 2.5, 0.05), "colour": Color("b8312f"), "glow": 1.3, "at": 0.5, "x": -0.5, "up": 1.35, "back": 3.2},
		{"shape": "box", "size": Vector3(0.42, 2.5, 0.05), "colour": Color("d9a520"), "glow": 1.3, "at": 0.5, "up": 1.35, "back": 3.2},
		{"shape": "box", "size": Vector3(0.42, 2.5, 0.05), "colour": Color("3f5f9a"), "glow": 1.3, "at": 0.5, "x": 0.5, "up": 1.35, "back": 3.2},
		{"model": "kenney_graveyard_kit/altar-wood", "tall": 1.0, "at": 0.5, "back": 2.6},
		{"model": "kenney_graveyard_kit/candle-multiple", "tall": 0.4, "at": 0.5, "x": -0.6, "up": 1.0, "back": 2.6, "copies": 2, "step_x": 1.2},
		{"light": Color("ffb060"), "energy": 1.2, "range": 5.0, "at": 0.5, "up": 1.7, "back": 2.2, "move": {"kind": "flicker", "speed": 1.2}},
		{"shape": "box", "size": Vector3(1.9, 0.55, 0.7), "colour": WOOD, "at": 0.78, "back": 2.0},
		{"model": "kenney_graveyard_kit/coffin", "tall": 0.6, "turn": 90.0, "at": 0.78, "up": 0.55, "back": 2.0},
		{"model": "kenney_graveyard_kit/bench", "tall": 0.95, "at": 0.1, "back": 1.9, "copies": 2, "step_x": 1.6},
		{"model": "kenney_graveyard_kit/bench", "tall": 0.95, "at": 0.1, "back": 2.9, "copies": 2, "step_x": 1.6},
		{"model": "kenney_graveyard_kit/pillar-small", "tall": 1.0, "at": 0.32, "back": 3.0, "copies": 2, "step": 0.34},
		{"model": "kenney_graveyard_kit/urn-round", "tall": 0.7, "at": 0.32, "up": 1.0, "back": 3.0},
		{"model": "kenney_furniture_kit/plantSmall1", "at": 0.66, "up": 1.0, "back": 3.0},
		{"model": "kenney_graveyard_kit/lantern-candle", "tall": 0.7, "at": 0.03, "back": 2.5, "copies": 2, "step": 0.94},
	]},
	# A steel box going down.
	"lift": {"light": {"ambient": 0.5, "key": 0.6}, "props": [
		{"shape": "box", "size": Vector3(0.05, 4.6, 0.05), "colour": DARK, "at": 0.04, "back": 3.25, "copies": 12, "step": 0.084},
		{"shape": "box", "size": Vector3(1.5, 3.0, 0.08), "colour": Color("9aa0ad"), "at": 0.5, "x": -0.78, "back": 3.2, "copies": 2, "step_x": 1.56},
		{"shape": "box", "size": Vector3(3.5, 0.3, 0.2), "colour": DARK, "at": 0.5, "up": 3.0, "back": 3.15},
		{"sign": "▼  B3", "at": 0.5, "up": 3.55, "back": 3.1, "size": 96, "colour": Color("ffb347"), "move": {"kind": "blink", "speed": 0.5, "on": 0.75}},
		{"shape": "box", "size": Vector3(0.5, 0.9, 0.08), "colour": DARK, "at": 0.5, "x": 2.25, "up": 1.0, "back": 3.2},
		{"shape": "sphere", "size": Vector3(0.09, 0.09, 0.05), "colour": Color("ffb347"), "glow": 2.5, "at": 0.5, "x": 2.25, "up": 1.15, "back": 3.14, "copies": 4, "step_up": 0.17},
		{"shape": "box", "size": Vector3(1.0, 0.07, 0.07), "across": 0.96, "colour": STEEL, "at": 0.5, "up": 1.0, "back": 3.12},
		{"shape": "box", "size": Vector3(1.0, 0.02, 0.3), "across": 0.96, "colour": Color("f2c200"), "at": 0.5, "up": 0.01, "back": 2.95},
		{"model": "kenney_space_station_kit/container-tall", "tall": 1.5, "at": 0.09, "back": 2.5},
		{"model": "kenney_space_station_kit/container", "tall": 1.0, "at": 0.17, "back": 2.1},
		{"model": "kenney_space_station_kit/container-wide", "tall": 1.15, "at": 0.88, "back": 2.6},
		{"model": "kenney_furniture_kit/cardboardBoxClosed", "at": 0.94, "back": 2.0},
		{"light": Color("eaf2ff"), "energy": 1.2, "range": 7.0, "at": 0.5, "up": 3.6, "back": 1.0, "move": {"kind": "flicker", "speed": 0.5}},
	]},
	# The big one: curtains, lights, a podium and a name in bulbs.
	# Backstage: the corridor between rooms, where the encounters happen.
	# Studio doors, strip lights (one of them going), cables and an
	# extinguisher. What the group has found is added from CORRIDOR_FINDS.
	"corridor": {"light": {"ambient": 0.32, "colour": Color(0.82, 0.88, 1.0), "key": 0.3, "wall": Color("2e2b38"), "floor": Color("19171f")}, "props": [
		{"shape": "box", "size": Vector3(1.0, 0.06, 0.06), "across": 1.0, "colour": Color("4a4558"), "at": 0.5, "up": 1.05, "back": 3.24},
		{"shape": "box", "size": Vector3(1.0, 0.3, 0.06), "across": 1.0, "colour": Color("221f2a"), "at": 0.5, "back": 3.24},
		{"shape": "box", "size": Vector3(1.3, 2.45, 0.1), "colour": Color("17151d"), "at": 0.12, "back": 3.22, "copies": 3, "step": 0.33},
		{"shape": "box", "size": Vector3(1.1, 2.3, 0.1), "colour": Color("494258"), "at": 0.12, "back": 3.15, "copies": 3, "step": 0.33, "shades": [0.0, 0.08, 0.16]},
		{"shape": "sphere", "size": Vector3(0.1, 0.1, 0.1), "colour": Color("c9b27a"), "at": 0.12, "x": 0.4, "up": 1.05, "back": 3.07, "copies": 3, "step": 0.33},
		{"sign": "STUDIO 2", "at": 0.12, "up": 2.62, "size": 84, "colour": Color(0.9, 0.9, 1.0, 0.7)},
		{"sign": "STUDIO 3", "at": 0.45, "up": 2.62, "size": 84, "colour": Color(0.9, 0.9, 1.0, 0.7)},
		{"sign": "PROPS", "at": 0.78, "up": 2.62, "size": 84, "colour": Color(0.9, 0.9, 1.0, 0.7)},
		{"shape": "box", "size": Vector3(0.85, 0.28, 0.06), "colour": Color("ff2a3a"), "glow": 2.2, "at": 0.45, "up": 2.96, "back": 3.18, "move": {"kind": "blink", "speed": 0.35, "on": 0.75}},
		{"sign": "ON AIR", "at": 0.45, "up": 2.98, "back": 3.12, "size": 76, "colour": Color(1.0, 0.95, 0.9, 0.95)},
		{"shape": "box", "size": Vector3(1.3, 0.05, 0.18), "colour": Color("eaf3ff"), "glow": 2.4, "at": 0.15, "up": 3.55, "back": 1.6, "copies": 3, "step": 0.35},
		{"shape": "box", "size": Vector3(1.3, 0.05, 0.18), "colour": Color("eaf3ff"), "glow": 2.4, "at": 0.85, "up": 3.55, "back": 1.6, "move": {"kind": "blink", "speed": 1.7, "on": 0.82}},
		{"light": Color("dfe8ff"), "energy": 1.1, "range": 8.0, "at": 0.5, "up": 3.3, "back": 1.4, "move": {"kind": "flicker", "speed": 0.6}},
		{"shape": "box", "size": Vector3(1.0, 0.05, 0.08), "across": 0.9, "colour": Color("0d0c12"), "at": 0.5, "up": 0.02, "back": 2.8},
		{"shape": "box", "size": Vector3(1.0, 0.05, 0.08), "across": 0.6, "colour": Color("3a2420"), "at": 0.35, "up": 0.02, "back": 2.55},
		{"shape": "cyl", "size": Vector3(0.24, 0.62, 0.24), "colour": Color("c1121f"), "at": 0.62, "up": 0.95, "back": 3.05},
	]},
	"finale": {"light": {"ambient": 0.34, "colour": Color(1.0, 0.9, 0.92), "key": 0.6, "wall": Color("2a0c18"), "floor": Color("1d0a12")}, "props": [
		{"shape": "box", "size": Vector3(1.7, 5.2, 0.2), "colour": Color("b8312f"), "at": 0.03, "back": 3.0, "copies": 2, "step": 0.94},
		{"shape": "box", "size": Vector3(1.0, 0.8, 0.25), "across": 1.05, "colour": Color("96251f"), "at": 0.5, "up": 4.0, "back": 2.95},
		{"shape": "cyl", "size": Vector3(3.2, 0.3, 3.2), "colour": Color("3a2a12"), "at": 0.5, "back": 1.9},
		{"shape": "cyl", "size": Vector3(2.1, 0.3, 2.1), "colour": Color("6e5216"), "at": 0.5, "up": 0.3, "back": 1.9},
		{"model": "kenney_mini_arena/trophy", "tall": 1.0, "at": 0.5, "up": 0.6, "back": 1.9},
		{"model": "kenney_furniture_kit/speaker", "tall": 2.3, "at": 0.15, "back": 2.9, "copies": 2, "step": 0.7},
		{"shape": "box", "size": Vector3(1.0, 0.16, 0.16), "across": 0.92, "colour": DARK, "at": 0.5, "up": 3.75, "back": 1.2},
		{"shape": "cyl", "size": Vector3(0.34, 0.45, 0.34), "colour": DARK, "at": 0.2, "up": 3.35, "back": 1.2, "copies": 4, "step": 0.2},
		{"shape": "cone", "size": Vector3(1.9, 3.4, 1.9), "colour": Color("ff3d8b"), "glow": 1.2, "alpha": 0.1, "at": 0.2, "up": 0.0, "pivot": 3.5, "back": 1.2, "copies": 2, "step": 0.4, "move": {"kind": "swing", "by": 13.0, "speed": 0.8}},
		{"shape": "cone", "size": Vector3(1.9, 3.4, 1.9), "colour": Color("33e1ff"), "glow": 1.2, "alpha": 0.1, "at": 0.4, "up": 0.0, "pivot": 3.5, "back": 1.2, "copies": 2, "step": 0.4, "move": {"kind": "swing", "by": 13.0, "speed": 0.8, "phase": 1.6}},
		{"sign": "FINALE", "at": 0.5, "up": 2.5, "back": 3.2, "size": 230, "colour": GOLD},
		{"shape": "sphere", "size": Vector3(0.13, 0.13, 0.08), "colour": GOLD, "glow": 3.0, "at": 0.22, "up": 3.3, "back": 3.2, "copies": 15, "step": 0.04, "phase_step": 0.21, "move": {"kind": "blink", "speed": 0.9, "on": 0.7}},
		{"light": Color("ff3d8b"), "energy": 0.45, "range": 5.0, "at": 0.25, "up": 1.5, "back": 1.0},
		{"light": Color("33e1ff"), "energy": 0.45, "range": 5.0, "at": 0.75, "up": 1.5, "back": 1.0},
	]},
}
## How tall the drawn figure's 100 units are in the room, in metres.
## What the group has found in the corridor, by encounter (Content.ENCOUNTERS,
## and "showdown"), added to the corridor's set; "_" for anything else. It
## stands at the far right, where the group is walking to.
const CORRIDOR_FINDS := {
	"rivals": [
		{"shape": "cyl", "size": Vector3(0.42, 1.25, 0.42), "colour": Color("3a3448"), "shades": [0.0, 0.15, 0.3], "at": 0.91, "back": 1.9, "copies": 3, "step": 0.035, "step_back": 0.3},
		{"shape": "sphere", "size": Vector3(0.3, 0.32, 0.3), "colour": Color("4a4458"), "shades": [0.0, 0.15, 0.3], "at": 0.91, "up": 1.42, "back": 1.9, "copies": 3, "step": 0.035, "step_back": 0.3},
	],
	"straggler": [
		{"shape": "box", "size": Vector3(1.0, 0.34, 0.5), "colour": Color("4a4458"), "at": 0.96, "back": 2.6},
		{"shape": "sphere", "size": Vector3(0.32, 0.34, 0.32), "colour": Color("5d566e"), "at": 0.96, "x": 0.62, "up": 0.3, "back": 2.65},
	],
	"blindspot": [
		{"shape": "box", "size": Vector3(0.46, 0.24, 0.26), "colour": Color("2c2f36"), "tilt": Vector3(25, -20, 0), "at": 0.96, "up": 2.9, "back": 2.95},
		{"shape": "sphere", "size": Vector3(0.08, 0.08, 0.08), "colour": Color("ff2a3a"), "glow": 3.0, "at": 0.96, "x": -0.18, "up": 2.86, "back": 2.8, "move": {"kind": "blink", "speed": 0.6, "on": 0.15}},
		{"crowd": 2, "at": 0.95, "step": 0.05, "back": 2.4},
	],
	"stunt": [
		{"shape": "box", "size": Vector3(1.3, 1.0, 0.6), "colour": Color("ff5fa2"), "at": 0.96, "back": 2.0},
		{"sign": "TRY IT!", "at": 0.96, "up": 1.6, "back": 1.9, "size": 110, "colour": Color(1.0, 0.95, 0.4, 0.95)},
		{"model": "kenney_blaster_kit/crate-medium", "tall": 0.6, "at": 0.99, "back": 1.6},
	],
	"contraband": [
		{"shape": "box", "size": Vector3(0.62, 0.42, 0.3), "colour": Color("f2f2ea"), "at": 0.97, "back": 1.5},
		{"shape": "box", "size": Vector3(0.36, 0.1, 0.04), "colour": Color("d62828"), "at": 0.97, "up": 0.16, "back": 1.34},
		{"shape": "box", "size": Vector3(0.1, 0.3, 0.04), "colour": Color("d62828"), "at": 0.97, "up": 0.06, "back": 1.34},
	],
	"tour": [
		{"shape": "cyl", "size": Vector3(0.08, 0.95, 0.08), "colour": GOLD, "at": 0.9, "back": 1.5, "copies": 3, "step": 0.07},
		{"shape": "box", "size": Vector3(1.0, 0.06, 0.06), "across": 0.14, "colour": Color("b8312f"), "at": 0.94, "up": 0.82, "back": 1.5},
		{"sign": "TOURS", "at": 0.93, "up": 1.9, "size": 90, "colour": Color(1.0, 0.85, 0.4, 0.85)},
		{"crowd": 2, "at": 0.97, "step": 0.04, "back": 2.3},
	],
	"catering": [
		{"model": "kenney_furniture_kit/table", "at": 0.95, "back": 1.9},
		{"model": "kenney_furniture_kit/kitchenCoffeeMachine", "at": 0.93, "up": 0.86, "back": 1.9},
		{"model": "kenney_food_kit/turkey", "scale": 1.6, "at": 0.97, "up": 0.86, "back": 1.9},
		{"sign": "CREW ONLY", "at": 0.95, "up": 2.0, "size": 90, "colour": Color(1.0, 1.0, 1.0, 0.6)},
	],
	"fan": [
		{"crowd": 1, "at": 0.97, "back": 1.6},
		{"sign": "WE LOVE YOU", "at": 0.96, "up": 1.9, "size": 96, "colour": Color(1.0, 0.5, 0.75, 0.95)},
	],
	"vending": [
		{"shape": "box", "size": Vector3(0.95, 1.95, 0.7), "colour": Color("a3122b"), "at": 0.97, "back": 2.5},
		{"shape": "box", "size": Vector3(0.55, 1.15, 0.04), "colour": Color("bfe9ff"), "glow": 1.4, "at": 0.97, "x": -0.12, "up": 0.55, "back": 2.13},
		{"light": Color("bfe9ff"), "energy": 0.8, "range": 3.0, "at": 0.97, "up": 1.2, "back": 1.8},
	],
	"understudy": [
		{"crowd": 1, "at": 0.97, "back": 1.6},
		{"light": Color("ffe2a0"), "energy": 1.6, "range": 4.0, "at": 0.97, "up": 2.4, "back": 1.6},
	],
	"powercut": [
		{"shape": "box", "size": Vector3(0.6, 0.8, 0.16), "colour": Color("5c616c"), "at": 0.97, "up": 1.0, "back": 3.1},
		{"shape": "sphere", "size": Vector3(0.07, 0.07, 0.07), "colour": Color("ffe14a"), "glow": 4.0, "at": 0.97, "x": -0.15, "up": 1.0, "back": 2.95, "copies": 3, "step_x": 0.15, "step_up": 0.12, "phase_step": 0.37, "move": {"kind": "blink", "speed": 3.1, "on": 0.2}},
	],
	"escalator": [
		{"model": "kenney_furniture_kit/stairsOpen", "turn": -90.0, "at": 0.96, "back": 2.3},
		{"sign": "UP", "at": 0.97, "up": 2.4, "size": 110, "colour": Color(0.6, 1.0, 0.7, 0.9)},
	],
	"door": [
		{"shape": "box", "size": Vector3(1.1, 2.3, 0.05), "colour": Color("fff2c0"), "glow": 2.6, "at": 0.97, "back": 3.08},
		{"light": Color("fff0c0"), "energy": 1.8, "range": 5.0, "at": 0.97, "up": 1.2, "back": 2.4},
		{"sign": "EXIT", "at": 0.97, "up": 2.62, "size": 90, "colour": Color(0.4, 1.0, 0.5, 0.95)},
	],
	"showdown": [
		{"shape": "cyl", "size": Vector3(0.04, 1.4, 0.04), "colour": STEEL, "at": 0.5, "back": 1.2},
		{"shape": "sphere", "size": Vector3(0.14, 0.18, 0.14), "colour": DARK, "at": 0.5, "up": 1.42, "back": 1.2},
		{"shape": "cone", "size": Vector3(1.6, 3.4, 1.6), "colour": Color("fff2c0"), "glow": 1.0, "alpha": 0.12, "at": 0.5, "back": 1.2},
		{"light": Color("ffe2a0"), "energy": 1.8, "range": 5.0, "at": 0.5, "up": 3.0, "back": 1.2},
	],
	"_": [
		{"model": "kenney_platformer_kit/crate", "tall": 0.8, "at": 0.97, "back": 1.8},
	],
}

const FIGURE_HEIGHT := 1.8
const FIELD_OF_VIEW := 26.0
const TILT_DEGREES := 6.0
const WALL_DISTANCE := 3.3
## Sharper than the control it is drawn into, up to this many times.
const MAX_DETAIL := 2.5
## The picture is at least this many pixels high, however small the control.
const DETAIL_HEIGHT := 260.0
## How many frames to render after something changes: the first can come
## before the props have loaded.
const SETTLE_FRAMES := 3

var room_id := ""
var _camera: Camera3D
var _surroundings: Environment
var _key_light: DirectionalLight3D
var _props: Node3D
var _wall_material := StandardMaterial3D.new()
var _floor_material := StandardMaterial3D.new()
## Frames still to render before the picture is left alone.
var _unsettled := SETTLE_FRAMES
## How wide the room is at the contestants, in metres.
var _width := 12.0
var _framed := Vector2.ZERO
## One material for each of FURNITURE_COLOURS, one for every colour a shape
## has been given and one for every tint a model's has, shared by
## everything that uses them.
static var _furniture_materials := {}
var _shape_materials := {}
static var _tinted := {}
## What moves: {node, move, phase, base (its position at rest), energy}.
var _movers: Array[Dictionary] = []
var _time := 0.0
var _tick := 0

static var _meshes := {}


static func has_set(id: String) -> bool:
	return SETS.has(base_of(id))


## The set an id names: "corridor:rivals" is the corridor (with what was
## found in it); anything else is itself.
static func base_of(id: String) -> String:
	return id.get_slice(":", 0)


## The props of the set `id` names: its room's, and in the corridor what was
## found there.
static func props_of(id: String) -> Array:
	var props: Array = (SETS.get(base_of(id), {}) as Dictionary).get("props", []).duplicate()
	if id.contains(":"):
		var found := id.get_slice(":", 1)
		props.append_array(CORRIDOR_FINDS.get(found, CORRIDOR_FINDS["_"]))
	return props


func _init() -> void:
	own_world_3d = true
	msaa_3d = Viewport.MSAA_2X
	var surroundings := WorldEnvironment.new()
	_surroundings = Environment.new()
	surroundings.environment = _surroundings
	_surroundings.background_mode = Environment.BG_COLOR
	_surroundings.background_color = Color("07060c")
	_surroundings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	add_child(surroundings)
	_key_light = DirectionalLight3D.new()
	_key_light.rotation_degrees = Vector3(-48.0, 28.0, 0.0)
	_key_light.shadow_enabled = true
	_key_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_key_light.directional_shadow_max_distance = 40.0
	add_child(_key_light)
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
	if id == room_id:
		return
	room_id = id
	var light: Dictionary = SETS.get(base_of(id), {}).get("light", {})
	# The drawn rooms are flat colour; lit, the same colours come out darker.
	# A set can name its own instead.
	_wall_material.albedo_color = light.get("wall", wall.lightened(0.12))
	_floor_material.albedo_color = light.get("floor", floor_colour.lightened(0.2))
	_surroundings.ambient_light_color = light.get("colour", Color(0.8, 0.8, 0.9))
	_surroundings.ambient_light_energy = float(light.get("ambient", 0.5))
	_key_light.light_energy = float(light.get("key", 0.8))
	_dress()


## Sets the camera for a picture `extent` pixels across in which the
## figures stand with their feet `ground` pixels down and are `tall` pixels
## high: the floor meets their feet, and the room is to their scale.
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


func _process(delta: float) -> void:
	_time += delta
	_tick += 1
	for mover in _movers:
		_move(mover)
	# A room with something moving in it is a feed at half the frame rate; a
	# still one is a photograph.
	var due := _tick % 2 == 0 if not _movers.is_empty() else _unsettled > 0
	render_target_update_mode = SubViewport.UPDATE_ONCE if due else SubViewport.UPDATE_DISABLED
	_unsettled = maxi(0, _unsettled - 1)


func _move(mover: Dictionary) -> void:
	var node: Node3D = mover["node"]
	var move: Dictionary = mover["move"]
	var at := _time * float(move.get("speed", 1.0)) + float(mover["phase"])
	match str(move["kind"]):
		"swing":
			node.rotation.z = sin(at) * deg_to_rad(float(move.get("by", 10.0)))
		"spin":
			node.rotation[{"x": 0, "y": 1, "z": 2}[str(move.get("axis", "y"))]] = at
		"bob":
			node.position.y = (mover["base"] as Vector3).y + sin(at) * float(move.get("by", 0.05))
		"blink":
			node.visible = fmod(at, 1.0) < float(move.get("on", 0.8))
		"drip":
			node.position.y = (mover["base"] as Vector3).y - fmod(at, 1.0) * float(move.get("by", 2.0))
		"flicker":
			(node as Light3D).light_energy = float(mover["energy"]) * (0.82 + 0.18 * sin(at * 7.0) * sin(at * 3.1 + 1.0))


# --- Building ---------------------------------------------------------------------

func _dress() -> void:
	_unsettled = SETTLE_FRAMES
	_movers.clear()
	for child in _props.get_children():
		_props.remove_child(child)
		child.queue_free()
	for prop: Dictionary in props_of(room_id):
		if prop.has("balls"):
			_scatter_balls(int(prop["balls"]))
			continue
		for copy in range(int(prop.get("copies", 1))):
			var across := float(prop.get("at", 0.5)) + copy * float(prop.get("step", 0.0))
			var place := Vector3((across - 0.5) * _width + float(prop.get("x", 0.0)) + copy * float(prop.get("step_x", 0.0)), float(prop.get("up", 0.0)) + copy * float(prop.get("step_up", 0.0)), -float(prop.get("back", WALL_DISTANCE - 0.03 if prop.has("sign") else 0.0)) - copy * float(prop.get("step_back", 0.0)))
			if prop.has("crowd"):
				for seat in range(int(prop["crowd"])):
					_seat(place + Vector3(seat * float(prop.get("step", 0.07)) * _width, 0.0, 0.0), seat + roundi(place.y * 10.0))
				break
			var node := _make(prop, copy)
			if node != null:
				_put(node, prop, place, copy)


## Builds one prop: a model, a shape, a sign or a light.
func _make(prop: Dictionary, copy := 0) -> Node3D:
	if prop.has("model"):
		return _model(prop)
	if prop.has("shape"):
		var colour: Color = prop.get("colour", Color.WHITE)
		var shades: Array = prop.get("shades", [])
		if not shades.is_empty():
			colour = colour.darkened(float(shades[copy % shades.size()]))
		return _shape(str(prop["shape"]), prop.get("size", Vector3.ONE), colour, prop)
	if prop.has("sign"):
		var words := Label3D.new()
		words.text = str(prop["sign"])
		words.font = BroadcastTheme.HEADLINE_FONT
		words.font_size = int(prop.get("size", 64))
		words.pixel_size = 0.0035
		words.outline_size = 0
		words.modulate = prop.get("colour", Color.WHITE)
		return words
	if prop.has("light"):
		var lamp := OmniLight3D.new()
		lamp.light_color = prop["light"]
		lamp.light_energy = float(prop.get("energy", 1.0))
		lamp.omni_range = float(prop.get("range", 5.0))
		return lamp
	return null


## Puts a prop in the room, hanging from a pivot if it has one, and notes
## it down if it moves.
func _put(node: Node3D, prop: Dictionary, place: Vector3, copy: int) -> void:
	var mover := node
	if prop.has("pivot"):
		mover = Node3D.new()
		mover.position = Vector3(place.x, float(prop["pivot"]), place.z)
		node.position = Vector3(0.0, place.y - float(prop["pivot"]), 0.0)
		mover.add_child(node)
	else:
		node.position = place
	_props.add_child(mover)
	if prop.has("move"):
		var move: Dictionary = prop["move"]
		_movers.append({"node": mover, "move": move, "phase": float(move.get("phase", 0.0)) + copy * float(prop.get("phase_step", 1.3)), "base": mover.position, "energy": float(prop.get("energy", 1.0))})


## A model from a kit, with its base (or its middle, with "centre") at the
## holder's origin whichever way it has been turned.
## A model prop (its "model", "tall", "scale", "turn", "tilt", "centre"
## and "tint", as in SETS) standing on the origin of the node returned.
## The control room furnishes itself with it too.
static func model(prop: Dictionary) -> Node3D:
	return _model(prop)


static func _model(prop: Dictionary) -> Node3D:
	var path := str(prop["model"])
	var scene: PackedScene = load(MODELS % path)
	var holder := Node3D.new()
	var inner := scene.instantiate() as Node3D
	var furniture := path.begins_with(FURNITURE)
	var tilt: Vector3 = prop.get("tilt", Vector3.ZERO)
	inner.rotation_degrees = tilt + Vector3(0.0, float(prop.get("turn", 0.0)), 0.0)
	var by := float(prop.get("scale", FURNITURE_SCALE if furniture else 1.0))
	if prop.has("tall"):
		by = float(prop["tall"]) / maxf(0.01, (inner.transform * ActorModel.bounds(inner)).size.y)
	inner.scale = Vector3.ONE * by
	var box := inner.transform * ActorModel.bounds(inner)
	var middle := box.get_center()
	inner.position = -Vector3(middle.x, middle.y if prop.get("centre", false) else box.position.y, middle.z)
	holder.add_child(inner)
	_recolour(inner, furniture, prop.get("tint", Color(0.82, 0.82, 0.86)))
	return holder


## The furniture kit's materials are swapped for this game's colours; the
## other kits are painted from a texture, which is dimmed by `tint`.
static func _recolour(model: Node3D, furniture: bool, tint: Color) -> void:
	for mesh_instance: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for surface in range(mesh_instance.mesh.get_surface_count()):
			var original := mesh_instance.mesh.surface_get_material(surface) as BaseMaterial3D
			if original == null:
				continue
			var role := original.resource_name
			if furniture and FURNITURE_COLOURS.has(role):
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
			elif not furniture:
				var key := [original, tint]
				if not _tinted.has(key):
					var dimmed := original.duplicate() as BaseMaterial3D
					dimmed.albedo_color = tint
					_tinted[key] = dimmed
				mesh_instance.set_surface_override_material(surface, _tinted[key])


## A plain shape, `size` metres, standing on the holder's origin (or
## centred on it, with "centre").
func _shape(shape: String, size: Vector3, colour: Color, prop: Dictionary = {}) -> Node3D:
	var holder := Node3D.new()
	var instance := MeshInstance3D.new()
	instance.mesh = _mesh(shape)
	if prop.has("across"):
		size.x = float(prop["across"]) * _width
	if shape == "disc":
		instance.rotation.x = PI * 0.5
		instance.scale = Vector3(size.x, size.z, size.y)
	else:
		instance.scale = size
	instance.position.y = 0.0 if prop.get("centre", false) else size.y * 0.5
	var glow := float(prop.get("glow", 0.0))
	var alpha := float(prop.get("alpha", 1.0))
	var key := [colour, glow, alpha]
	if not _shape_materials.has(key):
		var material := StandardMaterial3D.new()
		material.roughness = 0.85
		material.albedo_color = Color(colour, alpha)
		if alpha < 1.0:
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			material.cull_mode = BaseMaterial3D.CULL_DISABLED
		if glow > 0.0:
			material.emission_enabled = true
			material.emission = colour
			material.emission_energy_multiplier = glow
		_shape_materials[key] = material
	instance.material_override = _shape_materials[key]
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if alpha < 1.0 or glow > 0.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	holder.add_child(instance)
	var tilt: Vector3 = prop.get("tilt", Vector3.ZERO)
	holder.rotation_degrees = tilt + Vector3(0.0, float(prop.get("turn", 0.0)), 0.0)
	return holder


static func _mesh(shape: String) -> Mesh:
	if _meshes.has(shape):
		return _meshes[shape]
	var mesh: Mesh
	match shape:
		"box":
			mesh = BoxMesh.new()
		"sphere":
			var sphere := SphereMesh.new()
			sphere.radius = 0.5
			sphere.height = 1.0
			sphere.radial_segments = 14
			sphere.rings = 7
			mesh = sphere
		_:
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.0 if shape == "cone" else 0.5
			cylinder.bottom_radius = 0.5
			cylinder.height = 1.0
			cylinder.radial_segments = 20 if shape == "disc" else 14
			cylinder.rings = 1
			mesh = cylinder
	_meshes[shape] = mesh
	return mesh


## The ball pit: balls in the soft-play colours all over the floor behind
## the contestants, a few of them bobbing. The same every time.
func _scatter_balls(count: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for index in range(count):
		var wide := rng.randf_range(0.28, 0.4)
		var ball := _shape("sphere", Vector3.ONE * wide, SOFT[rng.randi_range(0, SOFT.size() - 1)], {"centre": true})
		ball.position = Vector3(rng.randf_range(-0.48, 0.48) * _width, wide * 0.5 + (0.25 if rng.randf() < 0.3 else 0.0), -rng.randf_range(0.25, 2.7))
		_props.add_child(ball)
		if index % 6 == 0:
			_movers.append({"node": ball, "move": {"kind": "bob", "by": 0.06, "speed": 2.2}, "phase": index * 0.9, "base": ball.position, "energy": 1.0})


## One of the audience: a head and shoulders in the dark, shifting in
## their seat.
func _seat(place: Vector3, index: int) -> void:
	var person := Node3D.new()
	var shade := Color("2a2440").lerp(Color("4a3a66"), fmod(index * 0.37, 1.0))
	var body := _shape("box", Vector3(0.52, 0.6, 0.3), shade)
	var head := _shape("sphere", Vector3(0.34, 0.36, 0.34), shade.lightened(0.12))
	head.position.y = 0.6
	person.add_child(body)
	person.add_child(head)
	person.position = place
	_props.add_child(person)
	_movers.append({"node": person, "move": {"kind": "bob", "by": 0.04, "speed": 2.6 + fmod(index * 0.61, 1.2)}, "phase": index * 1.7, "base": place, "energy": 1.0})
