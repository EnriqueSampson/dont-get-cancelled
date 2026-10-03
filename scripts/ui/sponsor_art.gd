extends RefCounted

## A logo for every sponsor: a plate in the brand's colour with an emblem on
## it, drawn from a few simple shapes. The shop's sponsor offer shows it,
## and anything else that wants a sponsor to be recognised at a glance can.
##
## A brand is {paper, ink, mark}: the plate's colour, the emblem's, and
## which emblem (a branch in _emblem()). A sponsor with no brand of its own
## gets a plain plate with its initial. A new sponsor needs a line in
## BRANDS and, for an emblem of its own, a branch in _emblem().
##
## Loaded with `const SponsorArt := preload(...)`: it has no class_name.

const BRANDS := {
	"coffins": {"paper": Color("4b3a5e"), "ink": Color("efe6d2"), "mark": "coffin"},
	"thread": {"paper": Color("b8312f"), "ink": Color("f6ead2"), "mark": "needle"},
	"splat": {"paper": Color("9be22a"), "ink": Color("16210a"), "mark": "can"},
	"ogre": {"paper": Color("2f6b3c"), "ink": Color("f2e9c9"), "mark": "shield"},
	"intern": {"paper": Color("d8dde6"), "ink": Color("2a3550"), "mark": "badge"},
	"ruler": {"paper": Color("ffd23c"), "ink": Color("1c1c22"), "mark": "tape"},
	"casino": {"paper": Color("a3122b"), "ink": Color("ffe9a8"), "mark": "dice"},
	"cola": {"paper": Color("5a1414"), "ink": Color("ffd9c2"), "mark": "bottle"},
	"plasters": {"paper": Color("f6c9a2"), "ink": Color("8a4b2a"), "mark": "plaster"},
	"gym": {"paper": Color("1f2a44"), "ink": Color("ff8a2a"), "mark": "dumbbell"},
	"megaphone": {"paper": Color("ff6a2a"), "ink": Color("201008"), "mark": "megaphone"},
	"packed": {"paper": Color("6a1638"), "ink": Color("ffc9d8"), "mark": "seats"},
	"batteries": {"paper": Color("131a2e"), "ink": Color("ffe14a"), "mark": "battery"},
	"carpet": {"paper": Color("ece4d4"), "ink": Color("c1121f"), "mark": "carpet"},
	"obituary": {"paper": Color("e9e6dc"), "ink": Color("17161d"), "mark": "paper"},
	"agent": {"paper": Color("e9c46a"), "ink": Color("121218"), "mark": "shades"},
	"riot": {"paper": Color("1b2230"), "ink": Color("e8edf2"), "mark": "helmet"},
	"goodcop": {"paper": Color("5b3a22"), "ink": Color("f6ead2"), "mark": "mug"},
	"ppv": {"paper": Color("c1121f"), "ink": Color("fff3d6"), "mark": "fist"},
	"tabloid": {"paper": Color("ffe14a"), "ink": Color("c1121f"), "mark": "eye"},
	"pharma": {"paper": Color("dff3f2"), "ink": Color("1f7a8c"), "mark": "pill"},
	"stopwatch": {"paper": Color("23303b"), "ink": Color("e6eef2"), "mark": "watch"},
	"swimwear": {"paper": Color("27b3d6"), "ink": Color("fff2a8"), "mark": "trunks"},
	"bookies": {"paper": Color("16402a"), "ink": Color("f2f2e6"), "mark": "arrows"},
	"fanclub": {"paper": Color("ff5fa2"), "ink": Color("fff6fa"), "mark": "heart"},
	"earlybird": {"paper": Color("ffb238"), "ink": Color("5a2d0c"), "mark": "bowl"},
	"tally": {"paper": Color("2b2d42"), "ink": Color("8ef0c8"), "mark": "clicker"},
	"frames": {"paper": Color("6b3e1f"), "ink": Color("f4c95d"), "mark": "frame"},
}


## A sponsor's brand, or a plain one made from its id.
static func brand(sponsor_id: String) -> Dictionary:
	if BRANDS.has(sponsor_id):
		return BRANDS[sponsor_id]
	var hue := fmod(absi(sponsor_id.hash()) / 997.0, 1.0)
	return {"paper": Color.from_hsv(hue, 0.55, 0.5), "ink": Color("f4ecff"), "mark": ""}


## Draws `sponsor_id`'s logo into `rect` on `canvas`: the plate, and the
## emblem in the middle of it. `dim` greys it (a sponsor that can't be had).
static func paint(canvas: CanvasItem, sponsor_id: String, rect: Rect2, dim := false) -> void:
	var look := brand(sponsor_id)
	var paper: Color = look["paper"]
	var ink: Color = look["ink"]
	if dim:
		paper = paper.lerp(Color("3a3944"), 0.7)
		ink = ink.lerp(Color("77757d"), 0.7)
	var plate := StyleBoxFlat.new()
	plate.bg_color = paper
	plate.set_corner_radius_all(4)
	plate.border_color = paper.darkened(0.35)
	plate.set_border_width_all(2)
	canvas.draw_style_box(plate, rect)
	var centre := rect.get_center()
	var unit := minf(rect.size.x, rect.size.y) * 0.36
	var mark := str(look["mark"])
	if mark.is_empty():
		var initial := str(Content.SPONSORS[sponsor_id]["name"]).left(1) if Content.SPONSORS.has(sponsor_id) else "?"
		canvas.draw_string(BroadcastTheme.HEADLINE_FONT, centre + Vector2(-unit, unit * 0.7), initial, HORIZONTAL_ALIGNMENT_CENTER, unit * 2.0, roundi(unit * 1.8), ink)
		return
	_emblem(canvas, mark, centre, unit, ink, paper)


## A rectangle given by its centre and size, in units from the middle.
static func _box(canvas: CanvasItem, centre: Vector2, unit: float, at: Vector2, extent: Vector2, colour: Color) -> void:
	canvas.draw_rect(Rect2(centre + (at - extent * 0.5) * unit, extent * unit), colour)


static func _dot(canvas: CanvasItem, centre: Vector2, unit: float, at: Vector2, radius: float, colour: Color) -> void:
	canvas.draw_circle(centre + at * unit, radius * unit, colour)


static func _shape(canvas: CanvasItem, centre: Vector2, unit: float, points: Array, colour: Color) -> void:
	var out := PackedVector2Array()
	for point: Vector2 in points:
		out.append(centre + point * unit)
	canvas.draw_colored_polygon(out, colour)


static func _stroke(canvas: CanvasItem, centre: Vector2, unit: float, points: Array, colour: Color, width := 0.12) -> void:
	var out := PackedVector2Array()
	for point: Vector2 in points:
		out.append(centre + point * unit)
	canvas.draw_polyline(out, colour, maxf(1.5, width * unit), true)


## The emblem `mark`, about two units across, in `ink` on `paper`.
static func _emblem(canvas: CanvasItem, mark: String, c: Vector2, u: float, ink: Color, paper: Color) -> void:
	match mark:
		"coffin":
			_shape(canvas, c, u, [Vector2(-0.35, -1), Vector2(0.35, -1), Vector2(0.6, -0.45), Vector2(0.3, 1), Vector2(-0.3, 1), Vector2(-0.6, -0.45)], ink)
			_box(canvas, c, u, Vector2(0, -0.25), Vector2(0.12, 0.8), paper)
			_box(canvas, c, u, Vector2(0, -0.4), Vector2(0.5, 0.12), paper)
		"needle":
			# A spool of thread with a needle through it.
			_box(canvas, c, u, Vector2(0, 0), Vector2(0.9, 1.3), ink)
			for y: float in [-0.42, -0.14, 0.14, 0.42]:
				_box(canvas, c, u, Vector2(0, y), Vector2(0.9, 0.06), paper)
			for y: float in [-0.78, 0.78]:
				_box(canvas, c, u, Vector2(0, y), Vector2(1.35, 0.24), ink)
			_stroke(canvas, c, u, [Vector2(-1.15, 0.95), Vector2(1.1, -0.95)], paper.darkened(0.45), 0.26)
			_stroke(canvas, c, u, [Vector2(-1.15, 0.95), Vector2(1.1, -0.95)], ink, 0.12)
			_dot(canvas, c, u, Vector2(0.95, -0.82), 0.07, paper.darkened(0.45))
			_stroke(canvas, c, u, [Vector2(0.45, 0.35), Vector2(0.95, 0.2), Vector2(0.8, -0.35), Vector2(0.95, -0.82)], ink, 0.06)
		"can":
			_box(canvas, c, u, Vector2(0, 0.1), Vector2(0.9, 1.6), ink)
			_box(canvas, c, u, Vector2(0, -0.82), Vector2(0.7, 0.14), ink)
			_shape(canvas, c, u, [Vector2(0, -0.35), Vector2(0.14, -0.05), Vector2(0.4, -0.05), Vector2(0.18, 0.15), Vector2(0.28, 0.5), Vector2(0, 0.28), Vector2(-0.28, 0.5), Vector2(-0.18, 0.15), Vector2(-0.4, -0.05), Vector2(-0.14, -0.05)], paper)
		"shield":
			_shape(canvas, c, u, [Vector2(-0.75, -0.9), Vector2(0.75, -0.9), Vector2(0.75, 0.1), Vector2(0, 1), Vector2(-0.75, 0.1)], ink)
			for side: float in [-1.0, 1.0]:
				_shape(canvas, c, u, [Vector2(side * 0.18, 0.2), Vector2(side * 0.42, 0.2), Vector2(side * 0.36, -0.35)], paper)
			_box(canvas, c, u, Vector2(0, -0.5), Vector2(0.7, 0.12), paper)
		"badge":
			_box(canvas, c, u, Vector2(0, -0.92), Vector2(0.3, 0.2), ink)
			_box(canvas, c, u, Vector2(0, 0.15), Vector2(1.2, 1.6), ink)
			_dot(canvas, c, u, Vector2(0, -0.15), 0.26, paper)
			_box(canvas, c, u, Vector2(0, 0.45), Vector2(0.7, 0.4), paper)
		"tape":
			_dot(canvas, c, u, Vector2(-0.15, 0), 0.8, ink)
			_dot(canvas, c, u, Vector2(-0.15, 0), 0.28, paper)
			_box(canvas, c, u, Vector2(0.72, 0.62), Vector2(0.75, 0.3), ink)
			for tick in range(3):
				_box(canvas, c, u, Vector2(0.5 + tick * 0.2, 0.55), Vector2(0.05, 0.16), paper)
		"dice":
			for die: Vector2 in [Vector2(-0.4, 0.25), Vector2(0.45, -0.3)]:
				_box(canvas, c, u, die, Vector2(0.85, 0.85), ink)
			for pip: Vector2 in [Vector2(-0.6, 0.05), Vector2(-0.2, 0.45), Vector2(0.45, -0.3), Vector2(0.25, -0.5), Vector2(0.65, -0.1)]:
				_dot(canvas, c, u, pip, 0.09, paper)
		"bottle":
			_shape(canvas, c, u, [Vector2(-0.14, -1), Vector2(0.14, -1), Vector2(0.16, -0.45), Vector2(0.42, -0.1), Vector2(0.42, 1), Vector2(-0.42, 1), Vector2(-0.42, -0.1), Vector2(-0.16, -0.45)], ink)
			_box(canvas, c, u, Vector2(0, 0.35), Vector2(0.84, 0.42), paper)
		"plaster":
			canvas.draw_set_transform(c, -0.6, Vector2.ONE)
			_box(canvas, Vector2.ZERO, u, Vector2.ZERO, Vector2(2.0, 0.7), ink)
			_box(canvas, Vector2.ZERO, u, Vector2.ZERO, Vector2(0.6, 0.5), paper)
			for hole: float in [-0.75, -0.55, 0.55, 0.75]:
				_dot(canvas, Vector2.ZERO, u, Vector2(hole, 0), 0.05, paper)
			canvas.draw_set_transform(Vector2.ZERO)
		"dumbbell":
			_box(canvas, c, u, Vector2.ZERO, Vector2(1.3, 0.16), ink)
			for side: float in [-1.0, 1.0]:
				_box(canvas, c, u, Vector2(side * 0.62, 0), Vector2(0.22, 1.0), ink)
				_box(canvas, c, u, Vector2(side * 0.88, 0), Vector2(0.18, 0.66), ink)
		"megaphone":
			_shape(canvas, c, u, [Vector2(-0.75, -0.2), Vector2(0.45, -0.75), Vector2(0.45, 0.75), Vector2(-0.75, 0.2)], ink)
			_box(canvas, c, u, Vector2(-0.4, 0.5), Vector2(0.2, 0.6), ink)
			for ring in range(2):
				_stroke(canvas, c, u, [Vector2(0.62 + ring * 0.2, -0.35 - ring * 0.2), Vector2(0.75 + ring * 0.2, 0), Vector2(0.62 + ring * 0.2, 0.35 + ring * 0.2)], ink, 0.08)
		"seats":
			for seat: float in [-0.68, 0.0, 0.68]:
				_box(canvas, c, u, Vector2(seat, -0.2), Vector2(0.52, 0.9), ink)
				_box(canvas, c, u, Vector2(seat, 0.5), Vector2(0.6, 0.3), ink)
				_box(canvas, c, u, Vector2(seat, 0.85), Vector2(0.12, 0.3), ink)
		"battery":
			_box(canvas, c, u, Vector2(0, 0.08), Vector2(1.0, 1.7), ink)
			_box(canvas, c, u, Vector2(0, -0.9), Vector2(0.4, 0.2), ink)
			_shape(canvas, c, u, [Vector2(0.12, -0.6), Vector2(-0.3, 0.15), Vector2(-0.02, 0.15), Vector2(-0.14, 0.75), Vector2(0.3, -0.05), Vector2(0.02, -0.05)], paper)
		"carpet":
			_shape(canvas, c, u, [Vector2(-0.25, -0.9), Vector2(0.25, -0.9), Vector2(0.75, 0.6), Vector2(-0.75, 0.6)], ink)
			_box(canvas, c, u, Vector2(0, 0.72), Vector2(1.7, 0.36), ink.darkened(0.25))
			_dot(canvas, c, u, Vector2(-0.85, 0.72), 0.18, ink.darkened(0.4))
		"paper":
			_box(canvas, c, u, Vector2.ZERO, Vector2(1.5, 1.8), ink)
			_box(canvas, c, u, Vector2.ZERO, Vector2(1.34, 1.64), paper)
			_box(canvas, c, u, Vector2(0, -0.58), Vector2(1.1, 0.24), ink)
			for line in range(4):
				_box(canvas, c, u, Vector2(0, -0.2 + line * 0.24), Vector2(1.1, 0.07), ink)
		"shades":
			# Dark glasses and a grin: an agent who has already spent your fee.
			for side: float in [-1.0, 1.0]:
				_shape(canvas, c, u, [Vector2(side * 0.1, -0.4), Vector2(side * 1.0, -0.4), Vector2(side * 0.9, 0.28), Vector2(side * 0.32, 0.34)], ink)
				_stroke(canvas, c, u, [Vector2(side * 0.98, -0.36), Vector2(side * 1.25, -0.52)], ink, 0.1)
				_stroke(canvas, c, u, [Vector2(side * 0.78, -0.24), Vector2(side * 0.6, 0.06)], paper, 0.07)
			_box(canvas, c, u, Vector2(0, -0.33), Vector2(0.4, 0.12), ink)
			_stroke(canvas, c, u, [Vector2(-0.5, 0.62), Vector2(0, 0.86), Vector2(0.5, 0.62)], ink, 0.13)
		"helmet":
			# A riot helmet, its visor down.
			_dot(canvas, c, u, Vector2(0, 0.05), 0.85, ink)
			_box(canvas, c, u, Vector2(0, 0.78), Vector2(1.9, 0.9), paper)
			_box(canvas, c, u, Vector2(0.05, 0.22), Vector2(1.5, 0.4), Color("ff8a2a"))
			_stroke(canvas, c, u, [Vector2(-0.5, 0.12), Vector2(0.1, 0.12)], Color("ffd2a8"), 0.07)
			_box(canvas, c, u, Vector2(0, 0.5), Vector2(1.75, 0.14), ink)
			_box(canvas, c, u, Vector2(0, -0.55), Vector2(0.14, 0.5), paper)
		"mug":
			_box(canvas, c, u, Vector2(-0.1, 0.3), Vector2(1.0, 1.1), ink)
			_stroke(canvas, c, u, [Vector2(0.4, 0.05), Vector2(0.75, 0.1), Vector2(0.75, 0.55), Vector2(0.4, 0.6)], ink, 0.14)
			for wisp: float in [-0.35, 0.0, 0.35]:
				_stroke(canvas, c, u, [Vector2(wisp - 0.1, -0.4), Vector2(wisp, -0.6), Vector2(wisp - 0.1, -0.8), Vector2(wisp, -1.0)], ink, 0.07)
		"fist":
			_box(canvas, c, u, Vector2(0, 0.7), Vector2(0.6, 0.7), ink)
			_box(canvas, c, u, Vector2(0, -0.05), Vector2(1.1, 0.85), ink)
			for finger in range(4):
				_box(canvas, c, u, Vector2(-0.41 + finger * 0.275, -0.55), Vector2(0.23, 0.5), ink)
				_box(canvas, c, u, Vector2(-0.27 + finger * 0.275, -0.45), Vector2(0.04, 0.5), paper)
			_box(canvas, c, u, Vector2(-0.35, 0.05), Vector2(0.7, 0.26), paper)
			_box(canvas, c, u, Vector2(-0.3, 0.05), Vector2(0.75, 0.18), ink)
		"eye":
			_shape(canvas, c, u, [Vector2(-1, 0), Vector2(-0.5, -0.5), Vector2(0, -0.62), Vector2(0.5, -0.5), Vector2(1, 0), Vector2(0.5, 0.5), Vector2(0, 0.62), Vector2(-0.5, 0.5)], ink)
			_dot(canvas, c, u, Vector2.ZERO, 0.42, paper)
			_dot(canvas, c, u, Vector2.ZERO, 0.2, ink)
		"pill":
			canvas.draw_set_transform(c, -0.7, Vector2.ONE)
			_box(canvas, Vector2.ZERO, u, Vector2(-0.3, 0), Vector2(0.6, 0.7), ink)
			_dot(canvas, Vector2.ZERO, u, Vector2(-0.6, 0), 0.35, ink)
			_box(canvas, Vector2.ZERO, u, Vector2(0.3, 0), Vector2(0.6, 0.7), ink.lightened(0.55))
			_dot(canvas, Vector2.ZERO, u, Vector2(0.6, 0), 0.35, ink.lightened(0.55))
			canvas.draw_set_transform(Vector2.ZERO)
		"watch":
			_box(canvas, c, u, Vector2(0, -0.92), Vector2(0.26, 0.24), ink)
			_dot(canvas, c, u, Vector2(0, 0.1), 0.82, ink)
			_dot(canvas, c, u, Vector2(0, 0.1), 0.62, paper)
			_stroke(canvas, c, u, [Vector2(0, 0.1), Vector2(0, -0.38)], ink, 0.1)
			_stroke(canvas, c, u, [Vector2(0, 0.1), Vector2(0.3, 0.28)], ink, 0.1)
		"trunks":
			_shape(canvas, c, u, [Vector2(-0.8, -0.6), Vector2(0.8, -0.6), Vector2(0.9, 0.5), Vector2(0.15, 0.5), Vector2(0, -0.05), Vector2(-0.15, 0.5), Vector2(-0.9, 0.5)], ink)
			_box(canvas, c, u, Vector2(0, -0.52), Vector2(1.6, 0.1), paper.darkened(0.3))
			for wave in range(2):
				_stroke(canvas, c, u, [Vector2(-0.9, 0.78 + wave * 0.2), Vector2(-0.45, 0.68 + wave * 0.2), Vector2(0, 0.78 + wave * 0.2), Vector2(0.45, 0.68 + wave * 0.2), Vector2(0.9, 0.78 + wave * 0.2)], ink, 0.07)
		"arrows":
			_shape(canvas, c, u, [Vector2(-0.45, -0.95), Vector2(-0.9, -0.3), Vector2(-0.62, -0.3), Vector2(-0.62, 0.8), Vector2(-0.28, 0.8), Vector2(-0.28, -0.3), Vector2(0, -0.3)], ink)
			_shape(canvas, c, u, [Vector2(0.45, 0.95), Vector2(0.9, 0.3), Vector2(0.62, 0.3), Vector2(0.62, -0.8), Vector2(0.28, -0.8), Vector2(0.28, 0.3), Vector2(0, 0.3)], ink)
		"heart":
			for side: float in [-1.0, 1.0]:
				_dot(canvas, c, u, Vector2(side * 0.4, -0.3), 0.46, ink)
			_shape(canvas, c, u, [Vector2(-0.83, -0.1), Vector2(0.83, -0.1), Vector2(0, 0.95)], ink)
		"clicker":
			# A hand tally counter: a round body, a window of digits, a button.
			_box(canvas, c, u, Vector2(0, -0.82), Vector2(0.32, 0.3), ink)
			_dot(canvas, c, u, Vector2(0, 0.12), 0.85, ink)
			_box(canvas, c, u, Vector2(0, 0.02), Vector2(1.2, 0.42), paper)
			for digit in range(4):
				_box(canvas, c, u, Vector2(-0.42 + digit * 0.28, 0.02), Vector2(0.18, 0.3), ink)
			_stroke(canvas, c, u, [Vector2(0.62, 0.6), Vector2(0.95, 0.92)], ink, 0.16)
		"frame":
			# A gilt picture frame with a star in it.
			_box(canvas, c, u, Vector2.ZERO, Vector2(1.7, 1.9), ink)
			_box(canvas, c, u, Vector2.ZERO, Vector2(1.2, 1.4), paper)
			var star := []
			for point in range(10):
				var angle := -PI / 2.0 + point * PI / 5.0
				star.append(Vector2(cos(angle), sin(angle)) * (0.5 if point % 2 == 0 else 0.22))
			_shape(canvas, c, u, star, ink)
		"bowl":
			_dot(canvas, c, u, Vector2(0, 0.1), 0.85, ink)
			_box(canvas, c, u, Vector2(0, -0.45), Vector2(1.9, 1.0), paper)
			_box(canvas, c, u, Vector2(0, 0.08), Vector2(1.8, 0.12), ink)
			_dot(canvas, c, u, Vector2(-0.1, -0.5), 0.3, ink)
			for ray: Vector2 in [Vector2(-0.62, -0.5), Vector2(-0.47, -0.87), Vector2(-0.1, -1.02), Vector2(0.27, -0.87), Vector2(0.42, -0.5)]:
				_dot(canvas, c, u, ray, 0.07, ink)
