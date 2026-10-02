extends RefCounted

## A contestant's look (scripts/game/wardrobe.gd) as colours and shapes, for
## everything that shows a contestant: the drawn figure on the stage, the
## portrait on a monitor, and the model on a 3D set.
##
## A look becomes body colours (body()) and a list of pieces (pieces()):
## hair, a hat, glasses, a jacket's panels, whatever they carry. A piece is
## a simple shape on one part of the body, in the drawn figure's units (the
## figure is about 100 tall), with x to the figure's right on screen, y up
## and z toward the camera:
##   {part, shape, at: Vector3, size: Vector3, colour}
## and optionally `back` (behind the body: drawn first in 2D), `over` (over
## the face: drawn after it), `cut` (in 2D, only the part above this y is
## drawn, so a hat doesn't cover the eyes it sits behind in 3D).
## Parts are "head" (origin at its centre, radius HEAD), "torso" (origin at
## the waist), "armL"/"armR" (at the shoulder), "legL"/"legR" (at the hip)
## and "kneeL"/"kneeR". Shapes are "box", "cyl" (upright), "sphere", "cone"
## (point up) and "ring" (facing the camera).
##
## paint_figure() and paint_head() draw a look in 2D; attach() builds its
## pieces onto a model.
##
## Loaded with `const WardrobeArt := preload(...)`: it has no class_name.

const Wardrobe := preload("res://scripts/game/wardrobe.gd")

const SUITS: Array[Color] = [Color("ff8a3d"), Color("3dd6c6"), Color("b07cff"), Color("b8e04a"), Color("ff6fa8"), Color("ffd24a"), Color("5fb4ff"), Color("e2664f")]
const SKINS: Array[Color] = [Color("f2c9a4"), Color("e6b48a"), Color("d9a377"), Color("a8744d"), Color("70482f"), Color("4b3023")]
const HAIRS: Array[Color] = [Color("2b1d16"), Color("6b4526"), Color("d8b25a"), Color("9a9aa6"), Color("b0432f"), Color("15131a"), Color("e86fb0"), Color("e9e6ee")]
const FABRICS: Array[Color] = [Color("3f5f9a"), Color("b59b6a"), Color("1c1b22"), Color("ece8f2"), Color("c8372d"), Color("232c5c"), Color("5c6b2f"), Color("d9a520"), Color("e77fb3"), Color("7a4cc2"), Color("6b4630"), Color("7d7f8c"), Color("1f9d94"), Color("e8762b")]
const BIB := Color("f4ecff")
const INK := Color("07060c")
const GOLD := Color("f5c542")
const SILVER := Color("c9ccd6")
const HEAD := 12.0
## One of the figure's units, in metres on a model.
const UNIT := 0.018
## Hats that sit over the top of the head: the hair under them is left off.
const COVERING: Array[String] = ["cap", "beanie", "beret", "bowler", "cowboy", "hardhat", "chef", "fez", "tophat", "cone", "tinfoil", "propeller", "bag", "mascot", "bandana", "helmet"]
## The model's node for each part.
const NODES := {"head": "Head", "torso": "Torso", "armL": "ArmL", "armR": "ArmR", "legL": "LegL", "legR": "LegR", "kneeL": "KneeL", "kneeR": "KneeR"}

static var _meshes := {}


static func suit(look: Dictionary) -> Color:
	return SUITS[int(look.get("suit", 0)) % SUITS.size()]


static func _fabric(look: Dictionary, key: String) -> Color:
	return FABRICS[int(look.get(key, 0)) % FABRICS.size()]


## What `gear` (an id in Content.GEAR, or "") puts on a look: the look with
## the gear's own hat, jacket or the thing in their hand in place.
static func wearing(look: Dictionary, gear: String) -> Dictionary:
	if gear.is_empty() or not Content.GEAR.has(gear):
		return look
	var dressed := look.duplicate()
	dressed.merge(Content.GEAR[gear].get("wear", {}), true)
	return dressed


## The colours of the body itself: {skin, hair, suit, torso, sleeve,
## forearm, thigh, shin, shoe}.
static func body(look: Dictionary) -> Dictionary:
	var skin := SKINS[int(look.get("skin", 0)) % SKINS.size()]
	var top := str(look.get("top", "suit"))
	var top_colour := suit(look) if top == "suit" else _fabric(look, "top_c")
	var colours := {"skin": skin, "hair": HAIRS[int(look.get("hair", 0)) % HAIRS.size()], "suit": suit(look), "torso": top_colour}
	var sleeve := top_colour.darkened(0.15)
	colours["sleeve"] = skin if top == "tank" else sleeve
	colours["forearm"] = sleeve if ["suit", "long", "shirt"].has(top) else skin
	var jacket := str(look.get("jacket", ""))
	var jacket_colour := _jacket_colour(look)
	if ["blazer", "cardigan", "hoodie", "labcoat", "padding"].has(jacket):
		colours["sleeve"] = jacket_colour.darkened(0.15)
		colours["forearm"] = jacket_colour.darkened(0.15)
	if ["hoodie", "labcoat"].has(jacket):
		colours["torso"] = jacket_colour
	var bottom := str(look.get("bottom", "trousers"))
	var legs := _fabric(look, "bottom_c")
	if top == "suit" and not ["shorts", "skirt"].has(bottom):
		legs = suit(look).darkened(0.45)
	colours["thigh"] = legs
	colours["shin"] = skin if ["shorts", "skirt"].has(bottom) else legs
	colours["shoe"] = _fabric(look, "shoes").darkened(0.35)
	return colours


static func _jacket_colour(look: Dictionary) -> Color:
	match str(look.get("jacket", "")):
		"labcoat":
			return Color("ece8f2")
		"padding":
			return Color("3b3f4d")
	return _fabric(look, "jacket_c")


static func _piece(part: String, shape: String, at: Vector3, size: Vector3, colour: Color, more := {}) -> Dictionary:
	var piece := {"part": part, "shape": shape, "at": at, "size": size, "colour": colour}
	piece.merge(more)
	return piece


## Where the front of the head is at (x, y): for things that sit on the face.
static func _face_z(x: float, y: float) -> float:
	return sqrt(maxf(1.0, HEAD * HEAD - x * x - y * y))


## Every piece of a look, in the order they should be drawn.
static func pieces(look: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var colours := body(look)
	var hair: Color = colours["hair"]
	var hat := str(look.get("hat", ""))
	_hair(out, str(look.get("cut", "flat")), hair, COVERING.has(hat))
	_beard(out, str(look.get("beard", "")), hair)
	_hat(out, hat, _fabric(look, "hat_c"))
	_glasses(out, str(look.get("glasses", "")))
	_clothes(out, look, colours)
	_held(out, str(look.get("hand", "")))
	return out


static func _hair(out: Array[Dictionary], cut: String, colour: Color, covered: bool) -> void:
	var cap := func(flatten: float, raise: float) -> void:
		if not covered:
			out.append(_piece("head", "sphere", Vector3(0, raise, -1.5), Vector3(25.4, 25.4 * flatten, 25.4), colour, {"cut": 5.0}))
	match cut:
		"flat":
			cap.call(0.62, 5.5)
		"topknot":
			cap.call(0.5, 6.5)
			if not covered:
				out.append(_piece("head", "sphere", Vector3(0, 14.5, -1), Vector3(11, 11, 11), colour))
		"long":
			out.append(_piece("head", "box", Vector3(0, -4, -8), Vector3(26, 26, 8), colour, {"back": true}))
			cap.call(0.62, 5.5)
		"afro":
			if not covered:
				out.append(_piece("head", "sphere", Vector3(0, 5, -3), Vector3(35, 31, 29), colour, {"back": true}))
			cap.call(0.7, 5.5)
		"ponytail":
			out.append(_piece("head", "box", Vector3(10, -7, -12), Vector3(6, 16, 6), colour, {"back": true}))
			cap.call(0.62, 5.5)
		"mohawk":
			if not covered:
				out.append(_piece("head", "box", Vector3(0, 12.5, -1), Vector3(4, 9, 22), colour))
		"bob":
			cap.call(0.62, 5.5)
			for side: float in [-1.0, 1.0]:
				out.append(_piece("head", "box", Vector3(side * 11.5, -2, -1), Vector3(4, 16, 14), colour))
		"pigtails":
			cap.call(0.62, 5.5)
			for side: float in [-1.0, 1.0]:
				out.append(_piece("head", "sphere", Vector3(side * 15.5, 2, -1), Vector3(9, 11, 9), colour))


static func _beard(out: Array[Dictionary], beard: String, colour: Color) -> void:
	match beard:
		"moustache":
			out.append(_piece("head", "box", Vector3(0, -3.2, _face_z(0, -3.2)), Vector3(9, 2.2, 2), colour))
		"goatee":
			out.append(_piece("head", "box", Vector3(0, -9.6, _face_z(0, -9.6)), Vector3(5, 4, 2.5), colour))
		"beard":
			out.append(_piece("head", "sphere", Vector3(0, -7.5, 3.5), Vector3(19, 12, 13), colour))


static func _hat(out: Array[Dictionary], hat: String, colour: Color) -> void:
	var dark := colour.darkened(0.3)
	match hat:
		"cap":
			out.append(_piece("head", "sphere", Vector3(0, 6, 0), Vector3(26, 14, 26), colour, {"cut": 5.0}))
			out.append(_piece("head", "box", Vector3(0, 5.6, 12), Vector3(16, 1.8, 10), dark))
		"beanie":
			out.append(_piece("head", "sphere", Vector3(0, 6.5, 0), Vector3(26.5, 17, 26.5), colour, {"cut": 5.0}))
			out.append(_piece("head", "cyl", Vector3(0, 6.2, 0), Vector3(27, 3.4, 27), dark))
			out.append(_piece("head", "sphere", Vector3(0, 15.8, 0), Vector3(5, 5, 5), BIB))
		"headband":
			out.append(_piece("head", "cyl", Vector3(0, 6.6, 0), Vector3(25.8, 3, 25.8), colour))
		"beret":
			out.append(_piece("head", "sphere", Vector3(2.5, 10.5, 0), Vector3(28, 8, 26), colour, {"cut": 7.0}))
			out.append(_piece("head", "box", Vector3(2.5, 15, 0), Vector3(1.2, 2.4, 1.2), colour))
		"bowler":
			out.append(_piece("head", "cyl", Vector3(0, 7.2, 0), Vector3(31, 1.6, 31), colour))
			out.append(_piece("head", "sphere", Vector3(0, 8, 0), Vector3(23, 16, 23), colour, {"cut": 7.0}))
		"cowboy":
			out.append(_piece("head", "cyl", Vector3(0, 7.5, 0), Vector3(40, 1.6, 32), colour))
			out.append(_piece("head", "cyl", Vector3(0, 12.5, 0), Vector3(19, 9, 19), colour))
			out.append(_piece("head", "cyl", Vector3(0, 9.4, 0), Vector3(19.8, 2.2, 19.8), dark))
		"hardhat":
			out.append(_piece("head", "sphere", Vector3(0, 7, 0), Vector3(27, 15, 27), Color("f2c200"), {"cut": 5.5}))
			out.append(_piece("head", "box", Vector3(0, 6.3, 10), Vector3(20, 1.6, 10), Color("d9ad00")))
			out.append(_piece("head", "box", Vector3(0, 13.6, 0), Vector3(3, 3, 20), Color("d9ad00")))
		"helmet":
			out.append(_piece("head", "sphere", Vector3(0, 5.5, -0.5), Vector3(28, 19, 28), Color("d7263d"), {"cut": 5.0}))
			out.append(_piece("head", "box", Vector3(0, 13.4, 0), Vector3(4, 3, 22), BIB))
			out.append(_piece("head", "box", Vector3(0, -11.5, 6), Vector3(13, 1.6, 2), INK))
		"chef":
			out.append(_piece("head", "cyl", Vector3(0, 9.5, 0), Vector3(21, 6, 21), BIB))
			out.append(_piece("head", "sphere", Vector3(0, 17, 0), Vector3(27, 13, 27), BIB))
		"party":
			out.append(_piece("head", "cone", Vector3(0, 17.5, 0), Vector3(12, 15, 12), colour))
			out.append(_piece("head", "sphere", Vector3(0, 25.5, 0), Vector3(3.6, 3.6, 3.6), BIB))
		"headset":
			# A producer's: a band over the top, a cup on each ear, and a
			# microphone on a boom. Not in Wardrobe.HATS: nobody is cast in one.
			out.append(_piece("head", "box", Vector3(0, 12.4, 0), Vector3(22, 2.2, 4), INK, {"over": true}))
			for side: float in [-1.0, 1.0]:
				out.append(_piece("head", "box", Vector3(side * 12.2, 7.5, 0), Vector3(2.2, 10, 4), INK, {"over": true}))
				out.append(_piece("head", "sphere", Vector3(side * 12.8, 0.5, 0), Vector3(6.5, 10, 6.5), Color("2b2a33"), {"over": true}))
			out.append(_piece("head", "box", Vector3(-9.5, -6.4, 9), Vector3(8, 1.3, 1.3), INK, {"over": true}))
			out.append(_piece("head", "sphere", Vector3(-5.2, -6.6, 10), Vector3(3.4, 3.4, 3.4), Color("c4281c"), {"over": true}))
		"fez":
			out.append(_piece("head", "cyl", Vector3(0, 13.5, 0), Vector3(15, 9, 15), Color("b8312f")))
			out.append(_piece("head", "box", Vector3(6.5, 14, 0), Vector3(1, 8, 1), GOLD))
		"tophat":
			out.append(_piece("head", "cyl", Vector3(0, 8.6, 0), Vector3(31, 1.6, 31), colour))
			out.append(_piece("head", "cyl", Vector3(0, 17, 0), Vector3(19, 16, 19), colour))
			out.append(_piece("head", "cyl", Vector3(0, 11, 0), Vector3(19.8, 3, 19.8), Color("b8312f")))
		"cone":
			out.append(_piece("head", "box", Vector3(0, 9.6, 0), Vector3(23, 1.8, 23), Color("e8762b")))
			out.append(_piece("head", "cone", Vector3(0, 22, 0), Vector3(17, 25, 17), Color("e8762b")))
			out.append(_piece("head", "cyl", Vector3(0, 20, 0), Vector3(10.4, 4, 10.4), BIB))
		"crown":
			out.append(_piece("head", "cyl", Vector3(0, 11, 0), Vector3(21, 5, 21), GOLD))
			for point: float in [-8.0, -4.0, 0.0, 4.0, 8.0]:
				out.append(_piece("head", "cone", Vector3(point, 15.5, sqrt(100.0 - point * point)), Vector3(4, 5, 4), GOLD))
			out.append(_piece("head", "sphere", Vector3(0, 11, 10.5), Vector3(3, 3, 2), Color("b8312f")))
		"tinfoil":
			out.append(_piece("head", "cone", Vector3(0, 12.5, 0), Vector3(25, 14, 25), SILVER))
		"propeller":
			out.append(_piece("head", "sphere", Vector3(0, 6.5, 0), Vector3(26, 15, 26), Color("c8372d"), {"cut": 5.0}))
			out.append(_piece("head", "box", Vector3(0, 15, 0), Vector3(1.2, 3.5, 1.2), INK))
			out.append(_piece("head", "box", Vector3(0, 17, 0), Vector3(17, 1.2, 3.4), Color("ffd24a")))
		"bag":
			out.append(_piece("head", "box", Vector3(0, 1.5, 0), Vector3(27, 30, 27), Color("c9a26b"), {"over": true, "hide_face": true}))
			for side: float in [-1.0, 1.0]:
				out.append(_piece("head", "box", Vector3(side * 5, 2, 13.6), Vector3(3.6, 3.6, 0.6), INK, {"over": true}))
		"headset":
			out.append(_piece("head", "cyl", Vector3(0, 7.5, 0), Vector3(26.6, 9, 5), INK, {"cut": 9.5}))
			for side: float in [-1.0, 1.0]:
				out.append(_piece("head", "sphere", Vector3(side * 12.6, 0.5, 0), Vector3(5, 8, 8), INK))
			out.append(_piece("head", "box", Vector3(10, -5, 7), Vector3(1.2, 1.2, 12), INK))
			out.append(_piece("head", "sphere", Vector3(8.5, -5.5, 13), Vector3(3, 3, 3), INK, {"over": true}))
		"mascot":
			out.append(_piece("head", "sphere", Vector3(0, 3, 0), Vector3(40, 38, 38), Color("7ed957"), {"over": true, "hide_face": true}))
			for side: float in [-1.0, 1.0]:
				out.append(_piece("head", "sphere", Vector3(side * 8, 7, 16), Vector3(10, 11, 6), BIB, {"over": true}))
				out.append(_piece("head", "sphere", Vector3(side * 8, 7, 19), Vector3(4, 4.4, 2), INK, {"over": true}))
			out.append(_piece("head", "box", Vector3(0, -6, 18), Vector3(15, 2.2, 2), INK, {"over": true}))
		"bandana":
			out.append(_piece("head", "sphere", Vector3(0, 6.5, 0), Vector3(26, 14.5, 26), Color("b8312f"), {"cut": 5.0}))
			out.append(_piece("head", "sphere", Vector3(12, 5, -5), Vector3(5, 5, 5), Color("b8312f")))


static func _glasses(out: Array[Dictionary], glasses: String) -> void:
	var front := _face_z(5, 2) + 0.9
	var bridge := _piece("head", "box", Vector3(0, 2.4, front), Vector3(3.4, 0.9, 0.8), INK, {"over": true})
	match glasses:
		"round":
			for side: float in [-1.0, 1.0]:
				out.append(_piece("head", "ring", Vector3(side * 5, 2, front), Vector3(7, 7, 1), INK, {"over": true}))
			out.append(bridge)
		"square":
			for side: float in [-1.0, 1.0]:
				for edge: float in [-1.0, 1.0]:
					out.append(_piece("head", "box", Vector3(side * 5, 2 + edge * 2.7, front), Vector3(7, 0.9, 0.8), INK, {"over": true}))
					out.append(_piece("head", "box", Vector3(side * 5 + edge * 3.1, 2, front), Vector3(0.9, 6.2, 0.8), INK, {"over": true}))
			out.append(bridge)
		"sunglasses":
			for side: float in [-1.0, 1.0]:
				out.append(_piece("head", "box", Vector3(side * 5, 2, front), Vector3(7.6, 5, 1.4), INK, {"over": true}))
			out.append(bridge)
		"eyepatch":
			out.append(_piece("head", "cyl", Vector3(0, 4.5, 0), Vector3(24.8, 1.2, 24.8), INK))
			out.append(_piece("head", "box", Vector3(5, 2, front), Vector3(6.6, 6, 1.2), INK, {"over": true}))
		"3d":
			out.append(_piece("head", "box", Vector3(0, 2, front), Vector3(19.5, 6.4, 1), BIB, {"over": true}))
			out.append(_piece("head", "box", Vector3(-5, 2, front + 0.6), Vector3(7, 4.4, 0.6), Color("e0312f"), {"over": true}))
			out.append(_piece("head", "box", Vector3(5, 2, front + 0.6), Vector3(7, 4.4, 0.6), Color("27c7e8"), {"over": true}))
		"monocle":
			out.append(_piece("head", "ring", Vector3(5, 2, front), Vector3(7.4, 7.4, 1), GOLD, {"over": true}))
			out.append(_piece("head", "box", Vector3(9, -4, front - 1.5), Vector3(0.7, 10, 0.7), GOLD, {"over": true}))


static func _clothes(out: Array[Dictionary], look: Dictionary, colours: Dictionary) -> void:
	var top := str(look.get("top", "suit"))
	var torso: Color = colours["torso"]
	var contrast := BIB if torso.v < 0.75 else INK.lightened(0.25)
	var jacket := str(look.get("jacket", ""))
	var jacket_colour := _jacket_colour(look)
	var bottom := str(look.get("bottom", "trousers"))
	var bottom_colour := _fabric(look, "bottom_c")
	var extra := str(look.get("extra", ""))
	var extra_colour := _fabric(look, "extra_c")
	# Behind the body first.
	if extra == "backpack":
		out.append(_piece("torso", "box", Vector3(0, 22, -11.5), Vector3(21, 25, 8), extra_colour, {"back": true}))
	if extra == "cape":
		out.append(_piece("torso", "box", Vector3(0, 12, -9), Vector3(31, 52, 2), extra_colour, {"back": true}))
	if jacket == "hoodie":
		out.append(_piece("torso", "sphere", Vector3(0, 42, -6), Vector3(22, 13, 13), jacket_colour.darkened(0.15), {"back": true}))
	match top:
		"stripes":
			for height: float in [5.0, 13.0, 36.0]:
				out.append(_piece("torso", "box", Vector3(0, height, 0), Vector3(26.5, 3.4, 15.5), contrast))
		"spots":
			for spot: Vector2 in [Vector2(-8, 7), Vector2(7, 11), Vector2(-1, 14), Vector2(-9, 36), Vector2(9, 35), Vector2(9, 22), Vector2(-10, 21)]:
				out.append(_piece("torso", "sphere", Vector3(spot.x, spot.y, 7.4), Vector3(3.6, 3.6, 1.4), contrast))
		"polo", "shirt":
			for side: float in [-1.0, 1.0]:
				out.append(_piece("torso", "box", Vector3(side * 4.5, 38.6, 6.5), Vector3(6, 3, 3), BIB if top == "shirt" else torso.lightened(0.3)))
	match bottom:
		"skirt":
			out.append(_piece("torso", "box", Vector3(0, -7, 0), Vector3(25.5, 14, 15.5), bottom_colour))
		"overalls":
			out.append(_piece("torso", "box", Vector3(0, 9, 7.9), Vector3(18, 18, 1.2), bottom_colour))
			for side: float in [-1.0, 1.0]:
				out.append(_piece("torso", "box", Vector3(side * 9.5, 28, 7.9), Vector3(2.6, 22, 0.9), bottom_colour))
		"tracksuit":
			for side: float in [-1.0, 1.0]:
				var leg := "legL" if side < 0.0 else "legR"
				var knee := "kneeL" if side < 0.0 else "kneeR"
				out.append(_piece(leg, "box", Vector3(side * 4.1, -7.5, 0), Vector3(0.8, 15, 3), BIB))
				out.append(_piece(knee, "box", Vector3(side * 4.1, -7, 0), Vector3(0.8, 14, 3), BIB))
	match jacket:
		"blazer", "cardigan", "waistcoat", "padding":
			var wide := 6.0 if jacket == "blazer" else 5.0
			var tall := 30.0 if jacket == "waistcoat" else 39.0
			for side: float in [-1.0, 1.0]:
				out.append(_piece("torso", "box", Vector3(side * (13.2 - wide * 0.5), 40.0 - tall * 0.5, 7.9), Vector3(wide, tall, 1.6), jacket_colour))
			if jacket != "waistcoat":
				out.append(_piece("torso", "box", Vector3(0, 38.6, -0.5), Vector3(27, 3.6, 15), jacket_colour))
			if jacket == "padding":
				for height: float in [8.0, 16.0]:
					out.append(_piece("torso", "box", Vector3(0, height, 7.9), Vector3(26.6, 5, 1.6), jacket_colour.lightened(0.12)))
		"hoodie":
			out.append(_piece("torso", "box", Vector3(0, 8, 7.8), Vector3(15, 6, 0.9), jacket_colour.darkened(0.2)))
		"hivis":
			for side: float in [-1.0, 1.0]:
				out.append(_piece("torso", "box", Vector3(side * 10, 20, 7.9), Vector3(6.6, 38, 1.6), Color("d7f205")))
				out.append(_piece("torso", "box", Vector3(side * 10, 11, 8.6), Vector3(6.6, 2.6, 0.6), SILVER))
			out.append(_piece("torso", "box", Vector3(0, 5, 7.9), Vector3(26.6, 9, 1.6), Color("d7f205")))
			out.append(_piece("torso", "box", Vector3(0, 5, 8.6), Vector3(26.6, 2.6, 0.6), SILVER))
		"labcoat":
			for side: float in [-1.0, 1.0]:
				out.append(_piece("torso", "box", Vector3(side * 8.5, -7, 6.5), Vector3(9, 15, 3), jacket_colour))
		"apron":
			out.append(_piece("torso", "box", Vector3(0, 9, 7.9), Vector3(19, 18, 1.2), BIB))
			out.append(_piece("torso", "box", Vector3(0, -7, 7.2), Vector3(19, 14, 1.6), BIB))
		"sheet":
			out.append(_piece("torso", "cyl", Vector3(0, 8, 0), Vector3(40, 66, 30), BIB))
			out.append(_piece("head", "sphere", Vector3(0, 1, 0), Vector3(31, 31, 31), BIB, {"over": true, "hide_face": true}))
			for side: float in [-1.0, 1.0]:
				out.append(_piece("head", "sphere", Vector3(side * 5, 2, 15), Vector3(4, 5.4, 2), INK, {"over": true}))
	# The number goes on over everything, on a plate that shows on any colour.
	out.append(_piece("torso", "box", Vector3(0, 25.5, 7.5), Vector3(16.6, 15.6, 0.9), BIB, {"plate": true}))
	match extra:
		"tie":
			out.append(_piece("torso", "box", Vector3(0, 36.4, 8.2), Vector3(3.2, 6, 1), extra_colour))
		"bowtie":
			for side: float in [-1.0, 1.0]:
				out.append(_piece("torso", "box", Vector3(side * 2.6, 37.4, 8.2), Vector3(4, 3.6, 1), extra_colour))
		"lanyard":
			out.append(_piece("torso", "box", Vector3(10.5, 27, 8.9), Vector3(0.9, 24, 0.5), extra_colour))
			out.append(_piece("torso", "box", Vector3(10.5, 12.5, 9), Vector3(5.5, 7, 0.6), BIB))
		"scarf":
			out.append(_piece("torso", "cyl", Vector3(0, 40.5, 0), Vector3(20, 5, 18), extra_colour))
			out.append(_piece("torso", "box", Vector3(-10.5, 31, 8.9), Vector3(4.4, 15, 1), extra_colour))
		"medal":
			out.append(_piece("torso", "box", Vector3(-10.5, 33, 8.8), Vector3(1.4, 12, 0.5), Color("3f5f9a")))
			out.append(_piece("torso", "sphere", Vector3(-10.5, 26, 9), Vector3(5, 5, 1.6), GOLD))
		"backpack":
			for side: float in [-1.0, 1.0]:
				out.append(_piece("torso", "box", Vector3(side * 10.5, 22, 8.6), Vector3(2.2, 36, 0.6), extra_colour.darkened(0.25)))
		"sweatbands":
			for arm: String in ["armL", "armR"]:
				out.append(_piece(arm, "cyl", Vector3(0, -19.5, 0), Vector3(8, 3, 9), BIB))
		"charm":
			out.append(_piece("torso", "box", Vector3(-10.5, 32, 8.8), Vector3(0.8, 14, 0.5), INK))
			out.append(_piece("torso", "sphere", Vector3(-10.5, 23.5, 9), Vector3(3.6, 6, 2.4), BIB))


## What they carry, in the hand on the right of the screen.
static func _held(out: Array[Dictionary], held: String) -> void:
	match held:
		"sword":
			out.append(_piece("armR", "box", Vector3(5.5, -8, 3), Vector3(1.8, 27, 1.8), SILVER))
			out.append(_piece("armR", "box", Vector3(5.5, -21.5, 3), Vector3(7, 2.2, 2.4), GOLD))
		"mic":
			out.append(_piece("armR", "cyl", Vector3(5.5, -20, 3), Vector3(1.8, 9, 1.8), INK))
			out.append(_piece("armR", "sphere", Vector3(5.5, -14.5, 3), Vector3(4.6, 4.6, 4.6), SILVER))
		"shield":
			out.append(_piece("armL", "sphere", Vector3(-1, -17, 5), Vector3(17, 20, 3), Color("3f5f9a")))
			out.append(_piece("armL", "sphere", Vector3(-1, -17, 6.6), Vector3(7, 8, 1.6), GOLD))


# --- Drawing ----------------------------------------------------------------------

## Draws a piece in 2D. `origin` is where its part's origin is on the
## canvas; `flip` turns it upside down (a raised arm) and `squash` shortens
## it (a leg, kneeling).
static func _paint(canvas: CanvasItem, piece: Dictionary, origin: Vector2, shade: Callable, flip := false, squash := 1.0) -> void:
	var at: Vector3 = piece["at"]
	var size: Vector3 = piece["size"]
	var colour: Color = shade.call(piece["colour"])
	var up := -1.0 if flip else 1.0
	var centre := origin + Vector2(at.x, -at.y * up * squash)
	var half := Vector2(size.x, size.y * squash) * 0.5
	match str(piece["shape"]):
		"box", "cyl":
			var rect := Rect2(centre - half, half * 2.0)
			if piece.has("cut"):
				var floor_y := origin.y - float(piece["cut"])
				if rect.position.y >= floor_y:
					return
				rect.size.y = minf(rect.size.y, floor_y - rect.position.y)
			canvas.draw_rect(rect, colour)
		"sphere":
			var points := PackedVector2Array()
			var floor_y := origin.y - float(piece.get("cut", -1000.0))
			for step in range(20):
				var angle := TAU * step / 20.0
				var point := centre + Vector2(cos(angle) * half.x, sin(angle) * half.y)
				point.y = minf(point.y, floor_y)
				points.append(point)
			if centre.y - half.y < floor_y:
				canvas.draw_colored_polygon(points, colour)
		"cone":
			canvas.draw_colored_polygon(PackedVector2Array([centre + Vector2(-half.x, half.y * up), centre + Vector2(half.x, half.y * up), centre + Vector2(0.0, -half.y * up)]), colour)
		"ring":
			canvas.draw_arc(centre, half.x, 0.0, TAU, 20, colour, 1.2)


static func _plain(colour: Color) -> Color:
	return colour


## Draws a head, 24 units across, centred on `head`: the hair, the hat and
## the glasses of `look`, and a face ("calm", "low", "scared", "stare",
## "out" or "dead"). `shade` (Color to Color) tints every colour used.
##
## `anim` is what the face is doing beyond its expression, all optional:
## {"blink": eyes shut, "glance": how far the eyes look to the side,
## "talk": how far open the mouth is (0 to 1), "brows": "angry" or
## "worried"}.
static func paint_head(canvas: CanvasItem, head: Vector2, look: Dictionary, face: String, shade := Callable(), anim := {}) -> void:
	_paint_head(canvas, head, pieces(look), body(look), face, shade if shade.is_valid() else _plain, anim)


static func _paint_head(canvas: CanvasItem, head: Vector2, all: Array[Dictionary], colours: Dictionary, face: String, shade: Callable, anim: Dictionary) -> void:
	var mine := all.filter(func(piece: Dictionary) -> bool: return piece["part"] == "head")
	for piece: Dictionary in mine:
		if piece.has("back"):
			_paint(canvas, piece, head, shade)
	canvas.draw_circle(head, HEAD, shade.call(colours["skin"]))
	var hidden := false
	for piece: Dictionary in mine:
		hidden = hidden or piece.has("hide_face")
		if not piece.has("back") and not piece.has("over"):
			_paint(canvas, piece, head, shade)
	if not hidden:
		_paint_face(canvas, head, face, anim)
	for piece: Dictionary in mine:
		if piece.has("over"):
			_paint(canvas, piece, head, shade)


static func _paint_face(canvas: CanvasItem, head: Vector2, face: String, anim: Dictionary) -> void:
	match face:
		"dead":
			for eye: float in [-5.0, 5.0]:
				canvas.draw_line(head + Vector2(eye - 2.0, -4.0), head + Vector2(eye + 2.0, 0.0), INK, 1.5)
				canvas.draw_line(head + Vector2(eye - 2.0, 0.0), head + Vector2(eye + 2.0, -4.0), INK, 1.5)
			return
		"out":
			canvas.draw_line(head + Vector2(-7.0, -2.0), head + Vector2(-3.0, -2.0), INK, 1.5)
			canvas.draw_line(head + Vector2(3.0, -2.0), head + Vector2(7.0, -2.0), INK, 1.5)
			return
	var wide := 2.8 if face == "scared" else 1.8
	var glance := Vector2(float(anim.get("glance", 0.0)), 0.0)
	if face == "stare":
		# Looking at you: wide white eyes, small pupils dead centre.
		canvas.draw_circle(head + Vector2(-5.0, -2.0), 3.6, Color.WHITE)
		canvas.draw_circle(head + Vector2(5.0, -2.0), 3.6, Color.WHITE)
		wide = 1.4
		glance = Vector2.ZERO
	for eye: float in [-5.0, 5.0]:
		if anim.get("blink", false) and face != "stare":
			canvas.draw_line(head + Vector2(eye - 2.2, -2.0), head + Vector2(eye + 2.2, -2.0), INK, 1.5)
		else:
			canvas.draw_circle(head + Vector2(eye, -2.0) + glance, wide, INK)
		# Brows: the inner end low for angry, high for worried.
		var slope := {"angry": 1.4, "worried": -1.4}.get(str(anim.get("brows", "")), 0.0) as float
		if slope != 0.0 and face != "stare":
			var inner := signf(-eye)
			canvas.draw_line(head + Vector2(eye - inner * 3.2, -6.4 - slope), head + Vector2(eye + inner * 2.6, -6.4 + slope), INK, 1.4)
	var talk := float(anim.get("talk", 0.0))
	if talk > 0.0 and face != "stare":
		canvas.draw_circle(head + Vector2(0.0, 6.0), 1.2 + 1.8 * talk, INK)
	elif face == "scared":
		canvas.draw_circle(head + Vector2(0.0, 6.0), 2.6, INK)
	elif face == "low":
		canvas.draw_line(head + Vector2(-4.0, 7.0), head + Vector2(4.0, 5.0), INK, 1.5)
	else:
		canvas.draw_line(head + Vector2(-3.5, 6.0), head + Vector2(3.5, 6.0), INK, 1.5)


## Draws a whole figure standing with its feet at the canvas origin, about
## 100 units tall (y up is negative). `legs` is how long the legs are (30
## standing, less kneeling), `stride` how far apart mid-step, `arms_up`
## whether the arms are raised, `number` what the bib says, `anim` what the
## face is doing (see paint_head).
static func paint_figure(canvas: CanvasItem, look: Dictionary, face: String, number: String, font: Font, legs := 30.0, stride := 0.0, arms_up := false, shade := Callable(), anim := {}) -> void:
	if not shade.is_valid():
		shade = _plain
	var colours := body(look)
	var all := pieces(look)
	var waist := -legs
	var squash := legs / 30.0
	var on := func(part: String, back: bool) -> Array:
		return all.filter(func(piece: Dictionary) -> bool: return piece["part"] == part and piece.has("back") == back)
	for piece: Dictionary in on.call("torso", true):
		_paint(canvas, piece, Vector2(0.0, waist), shade)
	for side: float in [-1.0, 1.0]:
		var left := -10.0 + stride if side < 0.0 else 2.0 - stride
		canvas.draw_rect(Rect2(left, -legs, 8.0, legs * 0.5), shade.call(colours["thigh"]))
		canvas.draw_rect(Rect2(left, -legs * 0.5, 8.0, legs * 0.5), shade.call(colours["shin"]))
		canvas.draw_rect(Rect2(left - 0.5, -3.0, 9.0, 3.0), shade.call(colours["shoe"]))
		for piece: Dictionary in on.call("legL" if side < 0.0 else "legR", false):
			_paint(canvas, piece, Vector2(left + 4.0, waist), shade, false, squash)
		for piece: Dictionary in on.call("kneeL" if side < 0.0 else "kneeR", false):
			_paint(canvas, piece, Vector2(left + 4.0, waist + 15.0 * squash), shade, false, squash)
	for side: float in [-1.0, 1.0]:
		var left := -19.0 if side < 0.0 else 13.0
		var shoulder := Vector2(left + 3.0, waist - 38.0)
		var top := waist - (62.0 if arms_up else 38.0)
		canvas.draw_rect(Rect2(left, top + (11.0 if arms_up else 0.0), 6.0, 13.0), shade.call(colours["sleeve"]))
		canvas.draw_rect(Rect2(left, top + (0.0 if arms_up else 13.0), 6.0, 11.0), shade.call(colours["forearm"]))
		canvas.draw_circle(Vector2(left + 3.0, top + (-1.0 if arms_up else 25.0)), 3.4, shade.call(colours["skin"]))
		for piece: Dictionary in on.call("armL" if side < 0.0 else "armR", false):
			_paint(canvas, piece, shoulder, shade, arms_up)
	canvas.draw_rect(Rect2(-13.0, waist - 40.0, 26.0, 40.0), shade.call(colours["torso"]))
	for piece: Dictionary in on.call("torso", false):
		_paint(canvas, piece, Vector2(0.0, waist), shade)
		if piece.has("plate"):
			canvas.draw_rect(Rect2(-7.0, waist - 32.0, 14.0, 13.0), shade.call(colours["suit"]))
			if not number.is_empty():
				canvas.draw_string(font, Vector2(-7.0, waist - 21.0), number, HORIZONTAL_ALIGNMENT_CENTER, 14.0, 12, INK)
	_paint_head(canvas, Vector2(0.0, waist - 53.0), all, colours, face, shade, anim)


# --- Models -----------------------------------------------------------------------

static func _mesh(shape: String) -> Mesh:
	if _meshes.has(shape):
		return _meshes[shape]
	var mesh: Mesh
	match shape:
		"box":
			mesh = BoxMesh.new()
		"cyl":
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.5
			cylinder.bottom_radius = 0.5
			cylinder.height = 1.0
			cylinder.radial_segments = 14
			cylinder.rings = 1
			mesh = cylinder
		"cone":
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 0.5
			cone.height = 1.0
			cone.radial_segments = 12
			cone.rings = 1
			mesh = cone
		"ring":
			var torus := TorusMesh.new()
			torus.inner_radius = 0.4
			torus.outer_radius = 0.5
			torus.rings = 16
			torus.ring_segments = 6
			mesh = torus
		_:
			var sphere := SphereMesh.new()
			sphere.radius = 0.5
			sphere.height = 1.0
			sphere.radial_segments = 14
			sphere.rings = 7
			mesh = sphere
	_meshes[shape] = mesh
	return mesh


## Builds a look's pieces onto a contestant model (the nodes in NODES).
## Returns {"nodes": the pieces made, to free when the look changes,
## "materials": [[material, its colour]] for recolouring, "hide_face":
## whether something covers the face}.
static func attach(model: Node3D, look: Dictionary) -> Dictionary:
	var made: Array[Node3D] = []
	var materials := {}
	var hide_face := false
	for piece: Dictionary in pieces(look):
		hide_face = hide_face or piece.has("hide_face")
		var parent := model.find_child(NODES[piece["part"]], true, false)
		if parent == null:
			continue
		var colour: Color = piece["colour"]
		if not materials.has(colour):
			var material := StandardMaterial3D.new()
			material.roughness = 0.85
			material.albedo_color = colour
			materials[colour] = material
		var instance := MeshInstance3D.new()
		var shape := str(piece["shape"])
		instance.mesh = _mesh(shape)
		instance.material_override = materials[colour]
		var size: Vector3 = piece["size"]
		instance.position = (piece["at"] as Vector3) * UNIT
		if shape == "ring":
			instance.rotation.x = PI * 0.5
			instance.scale = Vector3(size.x, size.z, size.y) * UNIT
		else:
			instance.scale = size * UNIT
		parent.add_child(instance)
		made.append(instance)
	var pairs: Array = []
	for colour: Color in materials:
		pairs.append([materials[colour], colour])
	return {"nodes": made, "materials": pairs, "hide_face": hide_face}
