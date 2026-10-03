extends RefCounted

## The hazard a card names, on the stage, drawn over the room: it turns up
## while the reel spins ("cue"), and strikes when the result lands. StageView
## keeps one at a time and calls draw() twice a frame: once before the
## figures ("back": what is under their feet) and once after ("front").
##
## A hazard is one of the kinds below, picked for each card in CARDS (or from
## the card's kind of damage for any card not named there). Every kind is a
## few simple shapes, in the figure's scale: `tall` is a figure's height in
## pixels, `x` the middle of the figure, `ground` where their feet are.
##
## Loaded with `const StageHazards := preload(...)`: it has no class_name.

## How long a strike plays, and how long the hazard takes to clear after it.
const STRIKE_SECONDS := 0.35
const LEAVE_SECONDS := 0.45
## How long a hazard takes to arrive, before the reel starts.
const ARRIVE_SECONDS := 0.5

## The hazard for each card that rolls damage, by card id.
const CARDS := {
	"blade": "pendulum", "shave": "pendulum",
	"pit": "pit", "trustfall": "pit",
	"laser": "laser", "half": "laser", "scalpel": "laser", "finisher": "laser", "surgeon": "laser",
	"mimic": "mimic",
	"wrecking": "wrecking",
	"anvil": "anvil",
	"frost": "frost",
	"coin": "coin", "slots": "coin",
	"dice": "dice", "doubleornothing": "dice",
	"wheel": "wheel",
	"mystery": "box",
	"papercuts": "cuts", "shredder": "cuts",
	"razor": "wire", "rosebush": "wire",
	"flame": "flame",
	"ceiling": "ceiling", "stampede": "ceiling", "earthquake": "ceiling",
	"buzzer": "zap", "toaster": "zap", "wirefloor": "zap", "taser": "zap", "prod": "zap", "jumper": "zap", "tesla": "zap",
	"bucket": "bucket", "dunktank": "bucket",
	"hose": "hose", "wavepool": "hose",
	"salt": "salt",
	"guillotine": "guillotine",
	"confetti": "confetti",
}
## For a card not in CARDS, by Content.kind_of().
const BY_KIND := {
	"shock": "zap", "water": "bucket", "bleed": "wire", "wide": "box", "exact": "laser", "all": "flame", "plain": "spot",
}
const STEEL := Color("c9ced8")
const IRON := Color("3a3d46")
const WOOD := Color("7a5232")


## The hazard `card_id` brings on, or "" for a card that rolls no damage.
static func kind_of(card_id: String) -> String:
	if CARDS.has(card_id):
		return str(CARDS[card_id])
	var data: Dictionary = Content.card(card_id)
	if data.is_empty():
		return ""
	if not (data.has("min") or data.has("coin") or data.has("half") or data.has("finish") or data.has("per_bleed") or data.has("brink")):
		return ""
	return str(BY_KIND.get(Content.kind_of(data), "spot"))


## Draws hazard `kind` on `canvas` for a figure at `x`. `cue` is the seconds
## since it turned up; `strike` the seconds since it struck, or below 0 while
## the reel still spins. `layer` is "back" or "front".
static func draw(canvas: CanvasItem, kind: String, layer: String, cue: float, strike: float, x: float, ground: float, tall: float) -> void:
	var fade := 1.0 if strike < STRIKE_SECONDS else clampf(1.0 - (strike - STRIKE_SECONDS) / LEAVE_SECONDS, 0.0, 1.0)
	if fade <= 0.0:
		return
	# Arriving: it eases in over ARRIVE_SECONDS.
	var come := clampf(cue / ARRIVE_SECONDS, 0.0, 1.0)
	come = 1.0 - pow(1.0 - come, 3.0)
	var hit := clampf(strike / STRIKE_SECONDS, 0.0, 1.0) if strike >= 0.0 else -1.0
	var chest := Vector2(x, ground - tall * 0.6)
	var head := Vector2(x, ground - tall * 0.9)
	match kind:
		"pendulum":
			if layer != "front":
				return
			# A crescent blade on a rod, swinging over them; it cuts through on the strike.
			var pivot := Vector2(x, ground - tall * 2.3)
			var length := tall * 1.75
			var angle := sin(cue * 4.2) * 0.85 * come + (1.0 - come) * 1.4 if hit < 0.0 else lerpf(-0.9, 0.5, hit)
			var end := pivot + Vector2(sin(angle), cos(angle)) * length
			canvas.draw_line(pivot, end, Color(IRON, fade), 3.0)
			var across := Vector2(cos(angle), -sin(angle))
			var down := Vector2(sin(angle), cos(angle))
			var blade := PackedVector2Array([end - across * tall * 0.45, end + down * tall * 0.3, end + across * tall * 0.45, end + down * tall * 0.08])
			canvas.draw_colored_polygon(blade, Color(STEEL, fade))
			canvas.draw_line(end - across * tall * 0.42 + down * tall * 0.03, end + down * tall * 0.28, Color(1, 1, 1, 0.8 * fade), 2.0)
		"wrecking":
			if layer != "front":
				return
			# Pulled back off to the side, swaying; the strike swings it through them.
			var pivot := Vector2(x, ground - tall * 2.6)
			var length := tall * 2.05
			var angle := (1.0 + sin(cue * 2.0) * 0.06) * come + 1.6 * (1.0 - come) if hit < 0.0 else lerpf(1.0, -0.35, hit)
			var ball := pivot + Vector2(-sin(angle), cos(angle)) * length
			for link in range(10):
				canvas.draw_circle(pivot.lerp(ball, link / 10.0), 2.5, Color(IRON.lightened(0.2), fade))
			canvas.draw_circle(ball, tall * 0.27, Color(IRON, fade))
			canvas.draw_circle(ball - Vector2(tall * 0.08, tall * 0.08), tall * 0.07, Color(1, 1, 1, 0.25 * fade))
		"anvil":
			# Hanging over their head, its shadow growing under them; then it drops.
			var high := head.y - tall * 0.62
			var low := head.y - tall * 0.05
			var y := lerpf(high - tall * 0.8, high + sin(cue * 3.0) * 3.0, come) if hit < 0.0 else lerpf(high, low, minf(1.0, hit * 2.5))
			if layer == "back":
				var spread := tall * (0.25 + 0.25 * clampf((y - high) / (low - high), 0.0, 1.0) + 0.1 * come)
				canvas.draw_set_transform(Vector2(x, ground - 2.0), 0.0, Vector2(1.0, 0.25))
				canvas.draw_circle(Vector2.ZERO, spread, Color(0, 0, 0, 0.45 * fade))
				canvas.draw_set_transform(Vector2.ZERO)
				return
			if hit < 0.0:
				canvas.draw_line(Vector2(x, ground - tall * 3.0), Vector2(x, y - tall * 0.2), Color(WOOD.lightened(0.3), fade), 2.0)
			var w := tall * 0.5
			var h := tall * 0.3
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(x - w * 0.6, y - h), Vector2(x + w * 0.5, y - h), Vector2(x + w * 0.62, y - h * 0.62), Vector2(x + w * 0.2, y - h * 0.45), Vector2(x + w * 0.3, y), Vector2(x - w * 0.3, y), Vector2(x - w * 0.2, y - h * 0.45), Vector2(x - w * 0.6, y - h * 0.62)]), Color(IRON, fade))
			canvas.draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(x - w * 0.5, y - h * 0.62), "10T", HORIZONTAL_ALIGNMENT_CENTER, w, int(tall * 0.12) + 6, Color(1, 1, 1, 0.55 * fade))
		"pit":
			if layer != "back":
				return
			# A trapdoor opening under their feet, hazard stripes round the edge.
			var open := tall * 0.48 * (come * (0.75 + 0.1 * sin(cue * 5.0)) if hit < 0.0 else 1.0)
			canvas.draw_set_transform(Vector2(x, ground + 2.0), 0.0, Vector2(1.0, 0.28))
			canvas.draw_circle(Vector2.ZERO, open + 6.0, Color(BroadcastTheme.GOLD, fade))
			for stripe in range(10):
				canvas.draw_arc(Vector2.ZERO, open + 3.0, stripe * TAU / 10.0, stripe * TAU / 10.0 + TAU / 20.0, 4, Color(0.05, 0.05, 0.05, fade), 6.0)
			canvas.draw_circle(Vector2.ZERO, open, Color(0.02, 0.01, 0.03, fade))
			canvas.draw_set_transform(Vector2.ZERO)
		"laser":
			if layer != "front":
				return
			# A red sight from the side, its dot settling on them; then the beam.
			var from := Vector2(x - tall * 3.0, ground - tall * 1.6)
			var wobble := Vector2(sin(cue * 7.0), cos(cue * 5.3)) * tall * 0.12 * (1.0 - come * 0.8)
			var dot := chest + wobble
			if hit < 0.0:
				canvas.draw_line(from, dot, Color(1.0, 0.15, 0.2, 0.45 * come), 1.5)
				canvas.draw_circle(dot, 4.0 + 1.5 * sin(cue * 12.0), Color(1.0, 0.2, 0.25, come))
			else:
				canvas.draw_line(from, chest, Color(1.0, 0.3, 0.35, fade), 7.0 * (1.0 - hit * 0.5))
				canvas.draw_line(from, chest, Color(1.0, 0.95, 0.95, fade), 2.5)
				canvas.draw_circle(chest, tall * 0.12 * (1.0 + hit), Color(1.0, 0.4, 0.4, 0.6 * fade))
		"mimic":
			if layer != "front":
				return
			# A treasure chest beside them, the lid lifting on teeth; it lunges.
			var base := Vector2(x + tall * 0.62 - (tall * 0.3 * hit if hit >= 0.0 else 0.0), ground - 4.0 * absf(sin(cue * 6.0)) * come)
			var w := tall * 0.55
			var h := tall * 0.3
			var lid := (0.15 + 0.12 * absf(sin(cue * 3.0))) * come if hit < 0.0 else (0.7 if hit < 0.5 else 0.0)
			canvas.draw_rect(Rect2(base.x - w * 0.5, base.y - h, w, h), Color(WOOD, fade * come))
			canvas.draw_rect(Rect2(base.x - w * 0.5, base.y - h * 0.62, w, h * 0.12), Color(BroadcastTheme.GOLD.darkened(0.2), fade * come))
			var hinge := Vector2(base.x + w * 0.5, base.y - h)
			var lid_end := hinge + Vector2(-w, 0.0).rotated(lid)
			canvas.draw_colored_polygon(PackedVector2Array([hinge, lid_end, lid_end + Vector2(0.0, -h * 0.45).rotated(lid), hinge + Vector2(0.0, -h * 0.45)]), Color(WOOD.lightened(0.1), fade * come))
			for tooth in range(5):
				var at := (base + Vector2(-w * 0.5 + w * (tooth + 0.5) / 5.0, -h))
				canvas.draw_colored_polygon(PackedVector2Array([at - Vector2(5.0, 0.0), at + Vector2(5.0, 0.0), at + Vector2(0.0, -9.0)]), Color(1, 1, 0.95, fade * come))
		"flame":
			# Nozzles in the floor either side; pilot lights, then a jet of fire.
			if layer == "back":
				for side: float in [-1.0, 1.0]:
					canvas.draw_rect(Rect2(x + side * tall * 0.3 - 6.0, ground - 6.0, 12.0, 6.0), Color(IRON, fade * come))
				return
			for side: float in [-1.0, 1.0]:
				var nozzle := Vector2(x + side * tall * 0.3, ground - 6.0)
				if hit < 0.0:
					canvas.draw_circle(nozzle - Vector2(0.0, 6.0 + 2.0 * sin(cue * 14.0 + side)), 6.0, Color(0.4, 0.6, 1.0, 0.9 * come))
					canvas.draw_circle(nozzle - Vector2(0.0, 6.0 + 2.0 * sin(cue * 14.0 + side)), 3.0, Color(0.85, 0.9, 1.0, come))
				else:
					var reach := tall * 1.2 * sin(hit * PI * 0.5 + 0.2)
					for puff in range(6):
						var share := puff / 6.0
						canvas.draw_circle(nozzle - Vector2(side * tall * 0.1 * share, reach * share), tall * (0.16 - 0.018 * puff), Color(1.0, 0.35 + 0.1 * puff, 0.08, fade * (1.0 - share * 0.5)))
		"ceiling":
			if layer != "front":
				return
			# Cracks spreading overhead and dust trickling; then the chunks fall.
			var top := maxf(14.0, ground - tall * 2.0)
			for crack in range(3):
				var start := Vector2(x + (crack - 1) * tall * 0.25, top)
				var points := PackedVector2Array([start])
				for step in range(1, 4):
					points.append(start + Vector2(((step + crack) % 2 * 2 - 1) * 7.0, tall * 0.09 * step * come))
				canvas.draw_polyline(points, Color(0.1, 0.08, 0.08, fade), 2.0)
			if hit < 0.0:
				for grain in range(4):
					var fall := fmod(cue * 1.3 + grain * 0.27, 1.0)
					canvas.draw_circle(Vector2(x + (grain - 1.5) * tall * 0.15, top + fall * tall * 1.2), 1.8, Color(0.75, 0.7, 0.6, come * (1.0 - fall)))
			else:
				var across: Array[float] = [0.0, -2.0, 1.2, -0.8, 2.2]
				for chunk in range(5):
					var drop := minf(1.0, hit * 2.4 - [0.0, 0.25, 0.1, 0.35, 0.18][chunk])
					if drop <= 0.0:
						continue
					var at := Vector2(x + across[chunk] * tall * 0.13, lerpf(top, head.y + tall * 0.1 * (chunk % 2), drop))
					canvas.draw_rect(Rect2(at - Vector2(tall * 0.07, tall * 0.05), Vector2(tall * 0.14, tall * 0.1)), Color(Color("8a817a").darkened(0.15 * (chunk % 3)), fade))
		"zap":
			if layer != "front":
				return
			# Sparks crackling round them; then a bolt from above.
			var flicker := int(cue * 16.0)
			if hit < 0.0:
				for arc in range(3):
					var spot := float((flicker * 7 + arc * 13) % 17) / 17.0
					var from := chest + Vector2(cos(spot * TAU), sin(spot * TAU)) * tall * 0.38
					var points := PackedVector2Array([from])
					for step in range(1, 4):
						points.append(from.lerp(chest + Vector2(cos(spot * TAU + 1.2), sin(spot * TAU + 1.2)) * tall * 0.38, step / 3.0) + Vector2(((step + arc) % 2 * 2 - 1) * 5.0, 0.0))
					canvas.draw_polyline(points, Color(1.0, 0.95, 0.4, 0.8 * come), 1.5)
			else:
				var bolt := PackedVector2Array()
				for step in range(8):
					bolt.append(Vector2(x + (11.0 if step % 2 == 0 else -11.0) * (1.0 if step > 0 and step < 7 else 0.0), ground - tall * 2.2 + step * (tall * 1.6 / 7.0)))
				canvas.draw_polyline(bolt, Color(1.0, 1.0, 0.7, fade), 6.0)
				canvas.draw_polyline(bolt, Color(1.0, 0.85, 0.2, fade), 2.5)
				canvas.draw_circle(chest, tall * 0.35 * (1.0 - hit * 0.5), Color(1.0, 1.0, 0.6, 0.35 * fade))
		"bucket":
			if layer != "front":
				return
			# A bucket over their head, tipping a little more each moment; then it pours.
			var at := Vector2(x, head.y - tall * 0.55 - (1.0 - come) * tall)
			var tilt := 0.15 + 0.1 * sin(cue * 3.0) if hit < 0.0 else lerpf(0.4, 2.1, minf(1.0, hit * 3.0))
			var w := tall * 0.42
			var pail := PackedVector2Array([Vector2(-w * 0.5, -w * 0.4), Vector2(w * 0.5, -w * 0.4), Vector2(w * 0.38, w * 0.4), Vector2(-w * 0.38, w * 0.4)])
			var turned := PackedVector2Array()
			for point in pail:
				turned.append(at + point.rotated(tilt))
			canvas.draw_colored_polygon(turned, Color(Color("8b909c"), fade))
			if hit >= 0.0:
				canvas.draw_rect(Rect2(x - w * 0.3, at.y, w * 0.6, (head.y - at.y) * minf(1.0, hit * 3.0)), Color(0.5, 0.82, 1.0, 0.7 * fade))
				for drop in range(12):
					var fall := fmod(hit * 2.5 + drop * 0.11, 1.0)
					canvas.draw_circle(Vector2(x + (drop % 4 - 1.5) * w * 0.3, at.y + fall * tall * 1.1), 3.5, Color(0.5, 0.82, 1.0, fade))
		"hose":
			if layer != "front":
				return
			# A nozzle from the side, dripping; then a jet across them.
			# The hose reaches in from the edge of the picture.
			var nozzle := Vector2(tall * 0.35, chest.y + tall * 0.1)
			canvas.draw_rect(Rect2(0.0, nozzle.y - 6.0, nozzle.x, 12.0), Color(Color("b8312f"), fade * come))
			if hit < 0.0:
				var drip := fmod(cue * 1.6, 1.0)
				canvas.draw_circle(nozzle + Vector2(2.0, 6.0 + drip * tall * 0.5), 2.5, Color(0.5, 0.82, 1.0, come * (1.0 - drip)))
			else:
				canvas.draw_line(nozzle, chest, Color(0.55, 0.85, 1.0, 0.85 * fade), 9.0 * (1.0 - hit * 0.4))
				for drop in range(7):
					var angle := -PI * 0.5 + (drop - 3) * 0.35
					canvas.draw_circle(chest + Vector2(cos(angle), sin(angle)) * tall * 0.3 * hit, 3.0, Color(0.6, 0.88, 1.0, fade))
		"coin":
			if layer != "front":
				return
			# A coin flipping in the air over their head; on the strike it drops.
			var at := Vector2(x, head.y - tall * 0.55 - (1.0 - come) * tall * 0.4 + (hit * tall * 0.4 if hit >= 0.0 else sin(cue * 4.0) * 6.0))
			var face := absf(cos(cue * 11.0)) if hit < 0.0 else 1.0
			canvas.draw_set_transform(at, 0.0, Vector2(maxf(0.12, face), 1.0))
			canvas.draw_circle(Vector2.ZERO, tall * 0.18, Color(BroadcastTheme.GOLD, fade))
			canvas.draw_circle(Vector2.ZERO, tall * 0.13, Color(BroadcastTheme.GOLD.darkened(0.2), fade))
			canvas.draw_set_transform(Vector2.ZERO)
		"dice":
			if layer != "front":
				return
			# Two dice tumbling over them; then they slam down.
			for die in range(2):
				var at := Vector2(x + (die * 2 - 1) * tall * 0.18, head.y - tall * 0.5 + (hit * tall * 0.5 if hit >= 0.0 else sin(cue * 5.0 + die) * 8.0) - (1.0 - come) * tall * 0.4)
				var spin := cue * (6.0 + die * 2.0) if hit < 0.0 else 0.0
				var size := tall * 0.24
				var square := PackedVector2Array()
				for corner in range(4):
					square.append(at + Vector2(size * 0.5, 0.0).rotated(spin + corner * PI * 0.5 + PI * 0.25) * 1.41)
				canvas.draw_colored_polygon(square, Color(1, 1, 1, fade))
				for pip in range(die + 2):
					canvas.draw_circle(at + Vector2((pip - (die + 1) * 0.5) * size * 0.28, 0.0).rotated(spin), 2.8, Color(0.1, 0.1, 0.12, fade))
		"wheel":
			if layer != "front":
				return
			# A prize wheel beside them, spinning; it stops on the strike.
			var centre := Vector2(x + tall * 0.6, chest.y)
			var radius := tall * 0.3 * come
			var turn := cue * 9.0 if hit < 0.0 else 0.0
			var colours: Array[Color] = [Color("e0483e"), Color("f2c200"), Color("3f8fe0"), Color("4fb85f"), Color("b061d6"), Color("ff8a3d")]
			for wedge in range(6):
				var points := PackedVector2Array([centre])
				for step in range(5):
					points.append(centre + Vector2(radius, 0.0).rotated(turn + (wedge + step / 4.0) * TAU / 6.0))
				canvas.draw_colored_polygon(points, Color(colours[wedge], fade))
			canvas.draw_colored_polygon(PackedVector2Array([centre + Vector2(-6.0, -radius - 8.0), centre + Vector2(6.0, -radius - 8.0), centre + Vector2(0.0, -radius + 4.0)]), Color(1, 1, 1, fade))
		"box":
			if layer != "front":
				return
			# A mystery box over their head, rattling; it bursts open.
			var at := Vector2(x + sin(cue * 30.0) * 2.5 * come, head.y - tall * 0.55 - (1.0 - come) * tall * 0.5)
			var size := tall * 0.26
			if hit < 0.3:
				canvas.draw_rect(Rect2(at - Vector2(size, size) * 0.5, Vector2(size, size)), Color(Color("b061d6"), fade))
				canvas.draw_string(BroadcastTheme.HEADLINE_FONT, at + Vector2(-size * 0.5, size * 0.3), "?", HORIZONTAL_ALIGNMENT_CENTER, size, int(size * 0.8), Color(1, 1, 1, fade))
			if hit >= 0.0:
				for ray in range(8):
					var out := Vector2.RIGHT.rotated(ray * TAU / 8.0)
					canvas.draw_line(at + out * size * 0.4, at + out * size * (0.6 + hit * 1.6), Color(1.0, 0.9, 0.4, fade), 3.0)
		"cuts":
			if layer != "front":
				return
			# Sheets of paper circling them; then they slice in.
			for sheet in range(6):
				var angle := cue * 2.6 + sheet * TAU / 6.0
				var reach := tall * (0.55 if hit < 0.0 else 0.55 * (1.0 - hit)) * come
				var at := chest + Vector2(cos(angle) * reach, sin(angle) * reach * 0.5)
				canvas.draw_set_transform(at, angle * 1.7, Vector2.ONE)
				canvas.draw_rect(Rect2(-6.0, -4.0, 12.0, 8.0), Color(0.97, 0.96, 0.9, fade))
				canvas.draw_set_transform(Vector2.ZERO)
			if hit >= 0.0:
				for slash in range(3):
					canvas.draw_line(chest + Vector2(-tall * 0.25, -tall * 0.2 + slash * tall * 0.15), chest + Vector2(tall * 0.25, -tall * 0.1 + slash * tall * 0.15), Color(1.0, 0.3, 0.3, fade), 2.0)
		"wire":
			if layer != "front":
				return
			# Barbed wire coiling round their legs, tightening.
			var squeeze := 0.75 + 0.1 * sin(cue * 4.0) if hit < 0.0 else 0.75 - 0.25 * hit
			var loops := PackedVector2Array()
			for step in range(25):
				var angle := step * 0.75
				loops.append(Vector2(x + cos(angle) * tall * 0.24 * squeeze, ground - tall * 0.08 - step * tall * 0.016 + sin(angle) * 4.0))
			canvas.draw_polyline(loops, Color(Color("9aa0aa"), fade * come), 2.0)
			for barb in range(0, 25, 3):
				canvas.draw_line(loops[barb] - Vector2(3.0, 3.0), loops[barb] + Vector2(3.0, 3.0), Color(Color("cfd4dc"), fade * come), 1.5)
		"frost":
			# A vent in the floor puffing cold air; then a blast of ice.
			if layer == "back":
				canvas.draw_rect(Rect2(x - tall * 0.25, ground - 3.0, tall * 0.5, 5.0), Color(IRON, fade * come))
				return
			if hit < 0.0:
				for puff in range(4):
					var rise := fmod(cue * 0.9 + puff * 0.25, 1.0)
					canvas.draw_circle(Vector2(x + (puff - 1.5) * tall * 0.12, ground - rise * tall * 0.9), tall * (0.06 + 0.08 * rise), Color(0.8, 0.93, 1.0, 0.45 * come * (1.0 - rise)))
			else:
				for shard in range(7):
					var out := Vector2.UP.rotated((shard - 3) * 0.32)
					canvas.draw_line(chest + out * tall * 0.15, chest + out * tall * (0.3 + 0.5 * hit), Color(0.75, 0.92, 1.0, fade), 3.0)
		"salt":
			if layer != "front":
				return
			# A salt shaker over them, shaking out a few grains; then a pour.
			var at := Vector2(x + sin(cue * 14.0) * 4.0 * come, head.y - tall * 0.6 - (1.0 - come) * tall * 0.5)
			canvas.draw_rect(Rect2(at.x - tall * 0.08, at.y - tall * 0.2, tall * 0.16, tall * 0.2), Color(0.95, 0.95, 0.97, fade))
			canvas.draw_rect(Rect2(at.x - tall * 0.08, at.y, tall * 0.16, tall * 0.05), Color(STEEL, fade))
			var count := 3 if hit < 0.0 else 12
			for grain in range(count):
				var fall := fmod((cue if hit < 0.0 else hit * 3.0) * 1.5 + grain * 0.09, 1.0)
				canvas.draw_circle(Vector2(at.x + (grain % 3 - 1) * 3.0, at.y + tall * 0.06 + fall * tall * 0.55), 1.6, Color(1, 1, 1, fade))
		"guillotine":
			if layer != "front":
				return
			# Two posts and a raised blade; it drops.
			var top := ground - tall * 1.9
			for side: float in [-1.0, 1.0]:
				canvas.draw_rect(Rect2(x + side * tall * 0.32 - 4.0, top, 8.0, tall * 1.9), Color(WOOD, fade * come))
			canvas.draw_rect(Rect2(x - tall * 0.36, top - 8.0, tall * 0.72, 10.0), Color(WOOD.darkened(0.2), fade * come))
			var blade_y := top + 6.0 + (sin(cue * 2.0) * 3.0 if hit < 0.0 else minf(1.0, hit * 3.0) * (head.y + tall * 0.25 - top))
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(x - tall * 0.28, blade_y), Vector2(x + tall * 0.28, blade_y), Vector2(x + tall * 0.28, blade_y + tall * 0.12), Vector2(x - tall * 0.28, blade_y + tall * 0.24)]), Color(STEEL, fade * come))
		"confetti":
			if layer != "front":
				return
			# A cannon aimed at them; then a burst of confetti.
			# The cannon sits at the edge of the picture; the burst goes off on them.
			var mouth := Vector2(tall * 0.4, ground - tall * 0.2)
			canvas.draw_set_transform(mouth, -0.45, Vector2.ONE)
			canvas.draw_rect(Rect2(-tall * 0.45, -10.0, tall * 0.45, 20.0), Color(Color("3f8fe0"), fade * come))
			canvas.draw_set_transform(Vector2.ZERO)
			if hit >= 0.0:
				var colours: Array[Color] = [Color("e0483e"), Color("f2c200"), Color("4fb85f"), Color("ff5fa2"), Color("33e1ff")]
				for bit in range(20):
					var out := Vector2(cos(bit * 1.3), sin(bit * 2.1) * 0.8 - 0.3)
					canvas.draw_rect(Rect2(chest + out * tall * (0.15 + 0.6 * hit) + Vector2(0.0, hit * hit * tall * 0.4), Vector2(6.0, 3.5)), Color(colours[bit % colours.size()], fade))
		_:
			if layer != "front":
				return
			# A spotlight narrowing on them; then the impact.
			if hit < 0.0:
				var width := tall * (1.0 - 0.55 * come)
				canvas.draw_colored_polygon(PackedVector2Array([Vector2(x - 8.0, ground - tall * 2.6), Vector2(x + 8.0, ground - tall * 2.6), Vector2(x + width * 0.5, ground), Vector2(x - width * 0.5, ground)]), Color(1.0, 0.95, 0.7, 0.16 * come))
			else:
				for ray in range(8):
					var out := Vector2.RIGHT.rotated(ray * TAU / 8.0 + 0.2)
					canvas.draw_line(chest + out * tall * 0.15, chest + out * tall * (0.3 + 0.4 * hit), Color(1.0, 0.85, 0.4, fade), 3.0)
