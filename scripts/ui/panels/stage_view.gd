class_name StageView
extends Control

## The wide shot: the room the contestants are in, drawn from simple shapes,
## with a figure for each contestant that reacts to what happens to them.
## It is only a picture. ShowFlow tells it what happened (react), when to
## catch up with the rules (sync) and when the group moves on (enter_room).
## Clicking a figure picks that contestant, like clicking their monitor.

signal picked(slot: int)

const StageSet := preload("res://scripts/ui/panels/stage_set.gd")
const GameSettings := preload("res://scripts/ui/game_settings.gd")

const SUITS: Array[Color] = [Color("ff8a3d"), Color("3dd6c6"), Color("b07cff"), Color("b8e04a"), Color("ff6fa8"), Color("ffd24a"), Color("5fb4ff"), Color("e2664f")]
const SKINS: Array[Color] = [Color("f2c9a4"), Color("d9a377"), Color("a8744d"), Color("70482f")]
const HAIRS: Array[Color] = [Color("2b1d16"), Color("6b4526"), Color("d8b25a"), Color("9a9aa6"), Color("b0432f")]
## Wall and floor colours for each room in Content.ROOMS.
const PALETTES := {
	"green": [Color("1f3d2b"), Color("14261b")],
	"blades": [Color("2c313d"), Color("1a1d25")],
	"splash": [Color("173b54"), Color("0f2636")],
	"dark": [Color("0d0c15"), Color("07060b")],
	"boiler": [Color("4a2015"), Color("29120c")],
	"infirmary": [Color("2f4b49"), Color("1c2e2d")],
	"lounge": [Color("4a3b14"), Color("2a210b")],
	"confessional": [Color("36194b"), Color("1f0e2c")],
	"locker": [Color("23414e"), Color("14262e")],
	"gallery": [Color("2b2440"), Color("171326")],
	"armoury": [Color("3a3324"), Color("201c13")],
	"ballpit": [Color("1d3a4f"), Color("122431")],
	"chapel": [Color("2e2a33"), Color("19171d")],
	"lift": [Color("33363b"), Color("1b1d20")],
	"finale": [Color("4b1327"), Color("2a0a16")],
	"corridor": [Color("25222d"), Color("131118")],
}
const SLIDE_SECONDS := 0.8
const FLASH_SECONDS := 0.18
const FLOAT_SECONDS := 1.2
const FX_SECONDS := 0.4

## One contestant's figure: who they are, how they look, and the state the
## picture is showing (which trails the rules while a roll plays out).
class Actor:
	var contestant: Contestant
	var suit := Color.WHITE
	var skin := Color.WHITE
	var hair := Color.BLACK
	var hair_style := 0
	var phase := 0.0
	var hp := 1
	var max_hp := 1
	var fainted := false
	var hidden := false
	## Off the floor, filming a sponsor's segment.
	var away := false
	var running := false
	var escaped := false
	var defiance := 0
	var bleed := 0
	var wet := false
	var chilled := false
	var terrified := false
	var shielded := false
	var spotlit := false
	var star := false
	var favourite := false
	## Seconds of white flash left, how hard they're being knocked about,
	## and seconds since they died (-1 while alive).
	var flash := 0.0
	var knock := 0.0
	var dead_for := -1.0
	var braced := false

var _episode: Episode
var _actors: Array[Actor] = []
var _targets: Array[int] = []
## The encounter the group has stopped at in a corridor, or "".
var _encounter := ""
var _room := "green"
var _previous_room := "green"
## 1 when the room is settled; counts up from 0 while the group walks in.
var _slide := 1.0
var _time := 0.0
## Rising text over a figure: {text, color, slot, age}.
var _floaters: Array[Dictionary] = []
## The group's unrest and which level it has reached, for the meter.
var _unrest := 0
var _unrest_level := 0
## A word across the whole stage, and how long it has been up (-1: none).
var _shout := ""
var _shout_age := -1.0
## Seconds left of everyone standing still and looking into the camera.
var _stare := 0.0
## A hit's flourish on a figure: {style, slot, age}.
var _effects: Array[Dictionary] = []
## The room as a 3D set, made the first time a room that has one comes up
## (see StageSet.SETS). Where there is one, it is drawn in place of the
## room and the figures; everything else is still drawn here, over it.
var _set: StageSet
## The set's figures no longer match the group.
var _set_stale := true
var _set_frame := 0
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP


## The suit colour a contestant's figure wears, so their monitor can match.
static func suit_of(contestant: Contestant) -> Color:
	return SUITS[absi(contestant.display_name.hash()) % SUITS.size()]


## How a contestant looks, worked out from their name so it never changes:
## {suit, skin, hair, style, phase}.
static func look_of(contestant: Contestant) -> Dictionary:
	var seed_value := absi(contestant.display_name.hash())
	return {"suit": suit_of(contestant), "skin": SKINS[(seed_value / 7) % SKINS.size()], "hair": HAIRS[(seed_value / 31) % HAIRS.size()], "style": (seed_value / 131) % 4, "phase": (seed_value % 628) / 100.0}


## Draws a head (12 units across at its widest) centred on `head`, on any
## canvas that is being drawn. `face` is "calm", "low", "scared", "stare",
## "out" (unconscious) or "dead".
static func draw_head(canvas: CanvasItem, head: Vector2, skin: Color, hair: Color, hair_style: int, face: String) -> void:
	if hair_style == 2:
		canvas.draw_rect(Rect2(head.x - 13.0, head.y - 6.0, 26.0, 24.0), hair)
	canvas.draw_circle(head, 12.0, skin)
	match hair_style:
		0:
			canvas.draw_rect(Rect2(head.x - 12.0, head.y - 13.0, 24.0, 8.0), hair)
		1:
			canvas.draw_circle(head + Vector2(0.0, -13.0), 6.0, hair)
			canvas.draw_rect(Rect2(head.x - 11.0, head.y - 12.0, 22.0, 6.0), hair)
		2:
			canvas.draw_rect(Rect2(head.x - 12.0, head.y - 13.0, 24.0, 7.0), hair)
	var ink := Color("07060c")
	match face:
		"dead":
			for eye: float in [-5.0, 5.0]:
				canvas.draw_line(head + Vector2(eye - 2.0, -4.0), head + Vector2(eye + 2.0, 0.0), ink, 1.5)
				canvas.draw_line(head + Vector2(eye - 2.0, 0.0), head + Vector2(eye + 2.0, -4.0), ink, 1.5)
			return
		"out":
			canvas.draw_line(head + Vector2(-7.0, -2.0), head + Vector2(-3.0, -2.0), ink, 1.5)
			canvas.draw_line(head + Vector2(3.0, -2.0), head + Vector2(7.0, -2.0), ink, 1.5)
			return
	var wide := 2.8 if face == "scared" else 1.8
	if face == "stare":
		# Looking at you: wide white eyes, small pupils dead centre.
		canvas.draw_circle(head + Vector2(-5.0, -2.0), 3.6, Color.WHITE)
		canvas.draw_circle(head + Vector2(5.0, -2.0), 3.6, Color.WHITE)
		wide = 1.4
	canvas.draw_circle(head + Vector2(-5.0, -2.0), wide, ink)
	canvas.draw_circle(head + Vector2(5.0, -2.0), wide, ink)
	if face == "scared":
		canvas.draw_circle(head + Vector2(0.0, 6.0), 2.6, ink)
	elif face == "low":
		canvas.draw_line(head + Vector2(-4.0, 7.0), head + Vector2(4.0, 5.0), ink, 1.5)
	else:
		canvas.draw_line(head + Vector2(-3.5, 6.0), head + Vector2(3.5, 6.0), ink, 1.5)


## How a card's hit is drawn: "zap", "fire", "splash" or "slash".
static func style_of(card_id: String) -> String:
	var data: Dictionary = Content.card(card_id)
	if data.has("shock"):
		return "zap"
	if data.has("wet"):
		return "splash"
	if card_id == "flame" or card_id == "ceiling":
		return "fire"
	return "slash"


## Puts a new episode's group on stage in its first room.
func show_episode(episode: Episode) -> void:
	_episode = episode
	_actors.clear()
	_floaters.clear()
	_effects.clear()
	_targets.clear()
	for contestant in episode.contestants:
		_actors.append(_cast(contestant))
	_set_stale = true
	_encounter = ""
	_room = episode.rooms[episode.room]
	_previous_room = _room
	_slide = 1.0
	sync_all()


## Catches up with a group that has changed: an encounter swapped someone
## out, or brought someone in.
func recast(episode: Episode) -> void:
	for slot in range(mini(_actors.size(), episode.contestants.size())):
		if _actors[slot].contestant != episode.contestants[slot]:
			_actors[slot] = _cast(episode.contestants[slot])
			_set_stale = true
			sync(slot)


## Shows the corridor and what the group has found in it; "" goes back to
## the room.
func show_encounter(encounter_id: String) -> void:
	_encounter = encounter_id


func _cast(contestant: Contestant) -> Actor:
	var actor := Actor.new()
	var look := look_of(contestant)
	actor.contestant = contestant
	actor.suit = look["suit"]
	actor.skin = look["skin"]
	actor.hair = look["hair"]
	actor.hair_style = int(look["style"])
	actor.phase = float(look["phase"])
	return actor


## The group walks into the episode's current room.
func enter_room(episode: Episode) -> void:
	_previous_room = _room
	_room = episode.rooms[episode.room]
	_slide = 0.0


## Catches one figure up with the rules.
func sync(slot: int) -> void:
	if slot < 0 or slot >= _actors.size():
		return
	var actor := _actors[slot]
	var contestant := actor.contestant
	if contestant.hp <= 0 and actor.dead_for < 0.0:
		actor.dead_for = 0.0
	elif contestant.hp > 0:
		actor.dead_for = -1.0
	actor.hp = maxi(0, contestant.hp)
	actor.max_hp = contestant.max_hp
	actor.fainted = contestant.fainted
	actor.hidden = contestant.hidden
	actor.away = contestant.on_segment
	actor.running = contestant.running
	actor.escaped = contestant.escaped
	actor.defiance = contestant.defiance
	_unrest = _episode.unrest()
	_unrest_level = _episode.unrest_level()
	actor.bleed = contestant.bleed
	actor.wet = contestant.wet
	actor.chilled = contestant.chill > 0
	actor.terrified = _episode.is_terrified(contestant)
	actor.shielded = contestant.shielded
	actor.spotlit = contestant.spotlight > 1.0
	actor.star = contestant.is_star()
	actor.favourite = contestant == _episode.favourite


func sync_all() -> void:
	for slot in range(_actors.size()):
		sync(slot)


## Marks the figures a selected card could be played on.
func set_targets(slots: Array[int]) -> void:
	_targets = slots


## These figures flinch while the reel spins on them.
func brace(slots: Array[int]) -> void:
	for slot in range(_actors.size()):
		_actors[slot].braced = slots.has(slot)


## Shows one event from the rules on the figure in `slot`. `style` is how a
## hit is drawn (see style_of).
func react(slot: int, kind: String, amount: int, text: String, style: String) -> void:
	if slot < 0 or slot >= _actors.size():
		return
	var actor := _actors[slot]
	match kind:
		"hit":
			actor.flash = FLASH_SECONDS
			actor.knock = clampf(0.4 + amount * 0.08, 0.4, 1.4)
			_effects.append({"style": style, "slot": slot, "age": 0.0})
			_float(slot, "-%d" % amount, BroadcastTheme.DANGER)
			_act(slot, "hit", StageSet.HIT_SECONDS)
		"bleed":
			actor.flash = FLASH_SECONDS
			actor.knock = 0.4
			_float(slot, "-%d" % amount, BroadcastTheme.DANGER)
			_act(slot, "hit", StageSet.HIT_SECONDS)
		"heal":
			_effects.append({"style": "heal", "slot": slot, "age": 0.0})
			_float(slot, "+%d" % amount, BroadcastTheme.SAFE)
		"dodge":
			_float(slot, "MISS", BroadcastTheme.MUTED)
		"blocked":
			_float(slot, "BLOCKED", BroadcastTheme.CYAN)
		"saved":
			_float(slot, "SAVED!", BroadcastTheme.GOLD)
			_act(slot, "cheer", 1.0)
		"gasp":
			_float(slot, "GASP!", BroadcastTheme.GOLD)
			_act(slot, "cheer", 1.0)
		"faint":
			_float(slot, "FAINTED", BroadcastTheme.CYAN)
		"status":
			_float(slot, text, BroadcastTheme.CYAN)
		"death":
			actor.knock = 1.4
		"shield":
			_float(slot, "SHIELDED", BroadcastTheme.CYAN)
		"segment":
			_float(slot, "AD BREAK", BroadcastTheme.GOLD)
		"run":
			_float(slot, "RUNNING!", BroadcastTheme.MAGENTA)
		"escaped":
			_float(slot, "ESCAPED", BroadcastTheme.MAGENTA)
		"plug":
			_float(slot, "SPARED", BroadcastTheme.CYAN)
		"sabotage", "rally", "camera":
			_float(slot, "DEFIANCE!", BroadcastTheme.MAGENTA)


## Everyone alive stops and looks straight into the camera for a few seconds.
func stare(seconds: float) -> void:
	_stare = seconds


## Puts one word across the whole stage for a couple of seconds.
func shout(text: String) -> void:
	_shout = text
	_shout_age = 0.0


## The slot of the figure under `point` (in this control's coordinates), or -1.
func slot_at(point: Vector2) -> int:
	if point.y < 0.0 or point.y > size.y:
		return -1
	for slot in range(_actors.size()):
		if absf(point.x - _slot_x(slot)) <= size.x * 0.085:
			return slot
	return -1


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		var slot := slot_at(button.position)
		if slot >= 0:
			picked.emit(slot)


func _process(delta: float) -> void:
	_time += delta
	_slide = minf(1.0, _slide + delta / SLIDE_SECONDS)
	for actor in _actors:
		actor.flash = maxf(0.0, actor.flash - delta)
		actor.knock = maxf(0.0, actor.knock - delta * 3.0)
		if actor.dead_for >= 0.0:
			actor.dead_for += delta
	for floater in _floaters:
		floater["age"] = float(floater["age"]) + delta
	for effect in _effects:
		effect["age"] = float(effect["age"]) + delta
	_stare = maxf(0.0, _stare - delta)
	if _shout_age >= 0.0:
		_shout_age += delta
		if _shout_age > 2.2:
			_shout_age = -1.0
	_floaters = _floaters.filter(func(item: Dictionary) -> bool: return float(item["age"]) < FLOAT_SECONDS)
	_effects = _effects.filter(func(item: Dictionary) -> bool: return float(item["age"]) < FX_SECONDS)
	_update_set()
	queue_redraw()


# --- The 3D set -------------------------------------------------------------------

## Whether the figures are the set's models just now, not drawn ones. They
## are drawn while the group walks between rooms and in corridors.
func _figures_on_set() -> bool:
	return _set != null and GameSettings.stage_3d and _encounter.is_empty() and _slide >= 1.0 and StageSet.has_set(_room)


## Keeps the set, where the room has one, showing what the rules say.
func _update_set() -> void:
	var leaving := _slide < 1.0 and StageSet.has_set(_previous_room)
	if not GameSettings.stage_3d or not _encounter.is_empty() or size.x < 20.0 or not (StageSet.has_set(_room) or leaving):
		if _set != null:
			_set.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	if _set == null:
		_set = StageSet.new()
		add_child(_set)
		_set_stale = true
	# A feed doesn't need every frame: the set is drawn on every other one.
	_set_frame += 1
	_set.render_target_update_mode = SubViewport.UPDATE_ONCE if _set_frame % 2 == 0 else SubViewport.UPDATE_DISABLED
	var shown := _room if StageSet.has_set(_room) else _previous_room
	var colours: Array = PALETTES.get(shown, PALETTES["green"])
	_set.show_room(shown, colours[0], colours[1])
	if _set_stale:
		_set_stale = false
		var looks: Array[Dictionary] = []
		for actor in _actors:
			looks.append({"suit": actor.suit, "skin": actor.skin, "hair": actor.hair, "style": actor.hair_style})
		_set.cast(looks)
	var slot_xs := PackedFloat32Array()
	for slot in range(_actors.size()):
		slot_xs.append(_slot_x(slot))
	_set.frame(size, slot_xs, _ground(), _tall())
	var on_set := _figures_on_set()
	for slot in range(_actors.size()):
		var actor := _actors[slot]
		_set.show_figure(slot, on_set and not actor.escaped)
		var alive := actor.dead_for < 0.0
		var brink := alive and actor.hp == 1
		var low := alive and float(actor.hp) / actor.max_hp <= 0.3
		var state := "idle"
		if not alive or actor.fainted:
			state = "death"
		elif _stare > 0.0:
			state = "still"
		elif actor.running:
			state = "run"
		elif actor.braced:
			state = "brace"
		elif brink:
			state = "brink"
		elif low:
			state = "low"
		var grey := 0.0 if alive else 0.65
		if alive and actor.away:
			grey = 0.45
		var tint := Color.WHITE
		var amount := 0.0
		if actor.chilled:
			tint = Color("bfe9ff")
			amount = 0.3
		elif actor.wet:
			tint = Color("4fa8e8")
			amount = 0.22
		_set.pose(slot, state, _face(actor), grey, tint, amount, actor.flash / FLASH_SECONDS)


## A one-off on a figure's model, if the models are what is showing.
func _act(slot: int, animation: String, seconds: float) -> void:
	if _figures_on_set():
		_set.act(slot, animation, seconds)


## The expression a figure wears (see draw_head).
func _face(actor: Actor) -> String:
	var alive := actor.dead_for < 0.0
	if not alive:
		return "dead"
	if actor.fainted:
		return "out"
	if _stare > 0.0:
		return "stare"
	if actor.knock > 0.2 or actor.hp == 1 or actor.terrified or actor.braced:
		return "scared"
	if float(actor.hp) / actor.max_hp <= 0.3:
		return "low"
	return "calm"


func _float(slot: int, text: String, color: Color) -> void:
	# A second message for the same figure starts lower so both can be read.
	var stacked := _floaters.filter(func(item: Dictionary) -> bool: return int(item["slot"]) == slot and float(item["age"]) < 0.3).size()
	_floaters.append({"text": text, "color": color, "slot": slot, "age": -0.25 * stacked})


# --- Layout ----------------------------------------------------------------------

func _ground() -> float:
	return size.y - 26.0


## A figure's height in pixels.
func _tall() -> float:
	return clampf(size.y * 0.42, 44.0, 104.0)


func _slot_x(slot: int) -> float:
	return size.x * (0.14 + 0.18 * slot)


# --- Drawing ----------------------------------------------------------------------

func _draw() -> void:
	# Nothing to draw into yet (and a zero-sized polygon is an error).
	if size.x < 20.0 or size.y < 20.0:
		return
	var eased := 1.0 - pow(1.0 - _slide, 3.0)
	if not _encounter.is_empty():
		_draw_room("corridor", 0.0)
	elif _slide < 1.0:
		_draw_backdrop(_previous_room, -eased * size.x)
		_draw_backdrop(_room, (1.0 - eased) * size.x)
	else:
		_draw_backdrop(_room, 0.0)
	draw_set_transform(Vector2.ZERO)
	# Darker toward the top, so the caption and the number read over the room.
	draw_rect(Rect2(0.0, 0.0, size.x, size.y * 0.5), Color(0, 0, 0, 0.28))
	for slot in range(_actors.size()):
		_draw_actor(slot)
	draw_set_transform(Vector2.ZERO)
	for effect in _effects:
		_draw_effect(effect)
	for floater in _floaters:
		_draw_floater(floater)
	_draw_unrest()
	if _shout_age >= 0.0:
		var fade := clampf((2.2 - _shout_age) / 0.5, 0.0, 1.0)
		var grow := 1.0 + 0.25 * clampf(_shout_age / 0.2, 0.0, 1.0)
		var at := Vector2(0.0, size.y * 0.62)
		draw_string_outline(BroadcastTheme.HEADLINE_FONT, at, _shout, HORIZONTAL_ALIGNMENT_CENTER, size.x, roundi(44 * grow), 8, Color(0, 0, 0, fade))
		draw_string(BroadcastTheme.HEADLINE_FONT, at, _shout, HORIZONTAL_ALIGNMENT_CENTER, size.x, roundi(44 * grow), Color(BroadcastTheme.MAGENTA, fade))
	# The broadcast's own mark, in the corner like any live feed.
	if fmod(_time, 1.2) < 0.8:
		draw_circle(Vector2(12.0, 12.0), 4.0, BroadcastTheme.LIVE_RED)
	draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(21.0, 17.0), "LIVE", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, BroadcastTheme.TEXT)


## A room's backdrop: the 3D set's picture if it is showing that room, the
## drawn room otherwise.
func _draw_backdrop(room_id: String, offset: float) -> void:
	if _set != null and GameSettings.stage_3d and _set.room_id == room_id and StageSet.has_set(room_id):
		draw_set_transform(Vector2(offset, 0.0))
		draw_texture_rect(_set.get_texture(), Rect2(Vector2.ZERO, size), false)
	else:
		_draw_room(room_id, offset)


func _draw_room(room_id: String, offset: float) -> void:
	draw_set_transform(Vector2(offset, 0.0))
	var colours: Array = PALETTES.get(room_id, PALETTES["green"])
	var wall: Color = colours[0]
	var floor_colour: Color = colours[1]
	var width := size.x
	var ground := _ground()
	var height := ground
	draw_rect(Rect2(0.0, 0.0, width, ground), wall)
	draw_rect(Rect2(0.0, ground, width, size.y - ground), floor_colour)
	draw_rect(Rect2(0.0, ground - 2.0, width, 2.0), wall.lightened(0.18))
	match room_id:
		"green":
			draw_rect(Rect2(width * 0.6, ground - height * 0.24, width * 0.24, height * 0.24), wall.lightened(0.16))
			draw_rect(Rect2(width * 0.58, ground - height * 0.34, width * 0.28, height * 0.12), wall.lightened(0.22))
			draw_line(Vector2(width * 0.07, ground), Vector2(width * 0.07, ground - height * 0.3), Color("3f7a4b"), 3.0)
			for leaf in range(3):
				draw_circle(Vector2(width * (0.05 + leaf * 0.02), ground - height * (0.3 + 0.06 * (leaf % 2))), height * 0.07, Color("4f9a5d"))
			draw_rect(Rect2(width * 0.28, height * 0.16, width * 0.12, height * 0.2), wall.lightened(0.1))
		"blades":
			for blade in range(4):
				var pivot := Vector2(width * (0.1 + blade * 0.27), 0.0)
				var swing := sin(_time * 1.7 + blade * 1.3) * 0.55
				var tip := pivot + Vector2(sin(swing), cos(swing)) * height * 0.5
				draw_line(pivot, tip, Color("8d95a8"), 2.0)
				var across := Vector2(cos(swing), -sin(swing)) * height * 0.11
				draw_colored_polygon(PackedVector2Array([tip - across, tip + across, tip + Vector2(sin(swing), cos(swing)) * height * 0.12]), Color("cfd5e2"))
		"splash":
			var wave := PackedVector2Array([Vector2(0.0, size.y)])
			for step in range(25):
				var x := width * step / 24.0
				wave.append(Vector2(x, ground - 7.0 + sin(x * 0.06 + _time * 2.2) * 3.0))
			wave.append(Vector2(width, size.y))
			draw_colored_polygon(wave, Color(0.25, 0.7, 1.0, 0.45))
			for drip in range(6):
				draw_circle(Vector2(width * (0.08 + drip * 0.17), fmod(_time * 60.0 + drip * 41.0, ground)), 2.0, Color(0.5, 0.85, 1.0, 0.6))
		"dark":
			for pair in range(5):
				if fmod(_time * 0.4 + pair * 0.37, 1.0) > 0.12:
					var eye := Vector2(width * (0.1 + pair * 0.2), height * (0.25 + 0.12 * (pair % 3)))
					draw_circle(eye, 2.2, Color("ffe36b"))
					draw_circle(eye + Vector2(9.0, 0.0), 2.2, Color("ffe36b"))
			draw_line(Vector2(width * 0.5, 0.0), Vector2(width * 0.5, height * 0.16), Color("3a3550"), 1.5)
			draw_circle(Vector2(width * 0.5, height * 0.2), height * 0.16, Color(1.0, 0.9, 0.6, 0.06))
			draw_circle(Vector2(width * 0.5, height * 0.2), 4.0, Color(1.0, 0.92, 0.7, 0.7))
		"boiler":
			draw_rect(Rect2(0.0, height * 0.1, width, height * 0.07), Color("6a3a26"))
			draw_rect(Rect2(0.0, height * 0.24, width, height * 0.04), Color("57301f"))
			draw_rect(Rect2(width * 0.82, height * 0.1, width * 0.04, ground - height * 0.1), Color("6a3a26"))
			draw_circle(Vector2(width * 0.08, ground - height * 0.22), height * 0.2, Color("3a1a10"))
			draw_circle(Vector2(width * 0.08, ground - height * 0.22), height * 0.1, Color(1.0, 0.55, 0.15, 0.55 + 0.25 * sin(_time * 3.0)))
			for puff in range(5):
				var rise := fmod(_time * 0.35 + puff * 0.2, 1.0)
				draw_circle(Vector2(width * (0.3 + puff * 0.13), ground - rise * height * 0.8), 5.0 + rise * 9.0, Color(1, 1, 1, 0.12 * (1.0 - rise)))
		"infirmary":
			draw_rect(Rect2(width * 0.44, height * 0.14, width * 0.12, height * 0.3), Color("e9f2ef"))
			draw_rect(Rect2(width * 0.485, height * 0.19, width * 0.03, height * 0.2), Color("e2606b"))
			draw_rect(Rect2(width * 0.46, height * 0.26, width * 0.08, height * 0.06), Color("e2606b"))
			draw_rect(Rect2(width * 0.02, ground - height * 0.16, width * 0.16, height * 0.08), Color("dfe8e6"))
			draw_rect(Rect2(width * 0.02, ground - height * 0.08, width * 0.16, height * 0.08), wall.lightened(0.2))
			draw_line(Vector2(width * 0.93, ground), Vector2(width * 0.93, height * 0.3), Color("b9c7c4"), 2.0)
			draw_rect(Rect2(width * 0.915, height * 0.3, width * 0.03, height * 0.12), Color(0.8, 0.95, 1.0, 0.6))
		"lounge":
			draw_rect(Rect2(width * 0.2, height * 0.08, width * 0.6, height * 0.16), Color("ffcf3a"))
			for square in range(12):
				draw_rect(Rect2(width * (0.22 + square * 0.048), height * 0.12, width * 0.022, height * 0.08), Color("4a3b14"))
			for stool in range(3):
				var seat := Vector2(width * (0.06 + stool * 0.42), ground - height * 0.22)
				draw_line(Vector2(seat.x, ground), seat, Color("8a7030"), 2.0)
				draw_rect(Rect2(seat.x - 9.0, seat.y - 3.0, 18.0, 4.0), Color("c9a53a"))
		"confessional":
			for fold in range(7):
				draw_rect(Rect2(width * 0.035 * fold, 0.0, width * 0.02, ground), wall.lightened(0.12))
				draw_rect(Rect2(width - width * 0.035 * fold - width * 0.02, 0.0, width * 0.02, ground), wall.lightened(0.12))
			draw_rect(Rect2(width * 0.47, ground - height * 0.3, width * 0.06, height * 0.3), wall.lightened(0.25))
			if fmod(_time, 1.2) < 0.8:
				draw_circle(Vector2(width * 0.5, height * 0.14), 4.0, BroadcastTheme.LIVE_RED)
		"locker":
			for hook in range(6):
				var top := Vector2(width * (0.07 + hook * 0.172), 0.0)
				var sway := sin(_time * 1.1 + hook) * 4.0
				var bottom := top + Vector2(sway, height * 0.22)
				draw_line(top, bottom, Color("9db4bd"), 1.5)
				draw_rect(Rect2(bottom.x - 8.0, bottom.y, 16.0, height * 0.26), Color("b9828a"))
			for flake in range(14):
				var twinkle := 0.3 + 0.5 * absf(sin(_time * 2.0 + flake * 1.7))
				var at := Vector2(width * fmod(flake * 0.173 + 0.05, 1.0), height * fmod(flake * 0.291 + 0.1, 0.9))
				draw_line(at - Vector2(3, 0), at + Vector2(3, 0), Color(1, 1, 1, twinkle), 1.0)
				draw_line(at - Vector2(0, 3), at + Vector2(0, 3), Color(1, 1, 1, twinkle), 1.0)
		"gallery":
			# Rows of the audience behind glass, leaning in.
			draw_rect(Rect2(0.0, height * 0.12, width, height * 0.42), Color(0.75, 0.85, 1.0, 0.07))
			draw_rect(Rect2(0.0, height * 0.54, width, 2.0), wall.lightened(0.3))
			for row in range(2):
				for seat in range(13):
					var sway := sin(_time * 1.3 + seat * 0.9 + row * 2.0) * 1.5
					var head := Vector2(width * (0.05 + seat * 0.075 + row * 0.035), height * (0.3 + row * 0.13) + sway)
					draw_circle(head, 5.0, wall.lightened(0.22 + 0.08 * row))
					draw_rect(Rect2(head.x - 6.0, head.y + 4.0, 12.0, height * 0.1), wall.lightened(0.14 + 0.08 * row))
		"armoury":
			# Racks of props: mallets, a hoop, a suspicious barrel.
			for rack in range(3):
				var left := width * (0.06 + rack * 0.33)
				draw_rect(Rect2(left, height * 0.2, width * 0.22, 3.0), Color("8a7446"))
				draw_rect(Rect2(left, height * 0.45, width * 0.22, 3.0), Color("8a7446"))
				for prop in range(4):
					var x := left + width * (0.025 + prop * 0.055)
					draw_line(Vector2(x, height * 0.2), Vector2(x, height * 0.38), Color("b9a26a"), 2.0)
					draw_rect(Rect2(x - 5.0, height * 0.38, 10.0, 7.0), Color("d8c58d") if prop % 2 == 0 else Color("c0443f"))
			draw_rect(Rect2(width * 0.9, ground - height * 0.24, width * 0.07, height * 0.24), Color("6a4a2a"))
			draw_rect(Rect2(width * 0.9, ground - height * 0.16, width * 0.07, 3.0), Color("3d2a17"))
		"ballpit":
			# A pit of balls up to the knees, and a slide into it.
			var balls: Array[Color] = [Color("ff5d73"), Color("ffd23f"), Color("3bceac"), Color("4f9dff")]
			for ball in range(46):
				var bob := sin(_time * 1.6 + ball * 1.9) * 1.5
				var at := Vector2(width * fmod(ball * 0.0731 + 0.02, 1.0), ground - 4.0 + fmod(ball * 7.0, 14.0) + bob)
				draw_circle(at, 6.0, balls[ball % balls.size()])
			draw_colored_polygon(PackedVector2Array([Vector2(width * 0.9, height * 0.2), Vector2(width, height * 0.2), Vector2(width, ground), Vector2(width * 0.78, ground)]), wall.lightened(0.14))
		"chapel":
			# A tall window, pews, and candles that almost go out.
			var arch := PackedVector2Array([Vector2(width * 0.44, ground - height * 0.2), Vector2(width * 0.44, height * 0.25), Vector2(width * 0.5, height * 0.1), Vector2(width * 0.56, height * 0.25), Vector2(width * 0.56, ground - height * 0.2)])
			draw_colored_polygon(arch, Color(0.85, 0.75, 1.0, 0.16))
			draw_line(Vector2(width * 0.5, height * 0.1), Vector2(width * 0.5, ground - height * 0.2), wall.lightened(0.3), 2.0)
			draw_line(Vector2(width * 0.44, height * 0.36), Vector2(width * 0.56, height * 0.36), wall.lightened(0.3), 2.0)
			for pew in range(3):
				draw_rect(Rect2(width * (0.03 + pew * 0.1), ground - height * 0.16, width * 0.08, height * 0.16), wall.lightened(0.1))
				draw_rect(Rect2(width * (0.89 - pew * 0.1), ground - height * 0.16, width * 0.08, height * 0.16), wall.lightened(0.1))
			for candle in range(4):
				var wick := Vector2(width * (0.34 + candle * 0.1067), ground - height * 0.3)
				draw_rect(Rect2(wick.x - 2.0, wick.y, 4.0, height * 0.1), Color("e9e2d0"))
				draw_circle(wick - Vector2(0.0, 4.0), 3.0 + sin(_time * 5.0 + candle * 1.7), Color(1.0, 0.8, 0.35, 0.85))
		"lift":
			# A steel box: a seam down the middle, a cage wall, a floor counter.
			draw_rect(Rect2(width * 0.498, 0.0, 3.0, ground), wall.darkened(0.35))
			for bar in range(16):
				draw_line(Vector2(width * bar / 15.0, 0.0), Vector2(width * bar / 15.0, height * 0.12), wall.lightened(0.2), 1.5)
			draw_rect(Rect2(width * 0.44, height * 0.16, width * 0.12, height * 0.14), Color("0b0b0e"))
			draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(width * 0.44, height * 0.27), "B%d" % (1 + int(_time * 0.5) % 9), HORIZONTAL_ALIGNMENT_CENTER, width * 0.12, 16, BroadcastTheme.DANGER)
			draw_rect(Rect2(width * 0.02, ground - height * 0.5, 4.0, height * 0.5), wall.lightened(0.25))
			draw_rect(Rect2(width * 0.98 - 4.0, ground - height * 0.5, 4.0, height * 0.5), wall.lightened(0.25))
		"corridor":
			# Door frames marching off down the corridor, and whatever is in it.
			for frame in range(4):
				var inset := width * (0.04 + frame * 0.07)
				draw_rect(Rect2(inset, height * 0.08 * frame, width - inset * 2.0, ground - height * 0.08 * frame), wall.lightened(0.05 + 0.04 * frame), false, 2.0)
			var far := Vector2(width * 0.955, ground)
			var shade := Color("5d596b")
			match _encounter:
				"rivals":
					for other in range(3):
						var at := far - Vector2(other * 15.0, 0.0)
						draw_rect(Rect2(at.x - 6.0, at.y - height * 0.3, 12.0, height * 0.3), shade.darkened(0.1 * other))
						draw_circle(at - Vector2(0.0, height * 0.36), 7.0, shade.darkened(0.1 * other))
				"straggler":
					draw_rect(Rect2(far.x - 22.0, far.y - 12.0, 30.0, 12.0), shade)
					draw_circle(far + Vector2(12.0, -18.0), 7.0, shade)
				"door":
					draw_rect(Rect2(far.x - 18.0, ground - height * 0.5, 30.0, height * 0.5), Color(1.0, 0.95, 0.7, 0.75 + 0.2 * sin(_time * 3.0)))
				"showdown":
					# A microphone on a stand, in a pool of light.
					var foot := Vector2(width * 0.5, ground)
					draw_colored_polygon(PackedVector2Array([Vector2(width * 0.5, 0.0), foot - Vector2(width * 0.09, 0.0), foot + Vector2(width * 0.09, 0.0)]), Color(1.0, 0.95, 0.7, 0.12))
					draw_line(foot, foot - Vector2(0.0, height * 0.42), shade.lightened(0.3), 2.0)
					draw_circle(foot - Vector2(0.0, height * 0.45), 5.0, shade.lightened(0.5))
				"blindspot":
					draw_circle(far - Vector2(4.0, height * 0.75), 8.0, shade)
					draw_line(far - Vector2(16.0, height * 0.75 + 12.0), far - Vector2(-8.0, height * 0.75 - 12.0), BroadcastTheme.DANGER, 3.0)
				_:
					draw_rect(Rect2(far.x - 22.0, far.y - 24.0, 30.0, 24.0), Color("8a6a3a"))
					draw_rect(Rect2(far.x - 22.0, far.y - 14.0, 30.0, 3.0), Color("5c4524"))
		"finale":
			for beam in range(3):
				var top := Vector2(width * (0.2 + beam * 0.3), 0.0)
				var reach := top + Vector2(sin(_time * 0.9 + beam * 2.1) * width * 0.16, ground)
				draw_colored_polygon(PackedVector2Array([top, reach - Vector2(width * 0.07, 0.0), reach + Vector2(width * 0.07, 0.0)]), Color(1.0, 0.95, 0.7, 0.1))
			for fold in range(4):
				draw_rect(Rect2(width * 0.022 * fold, 0.0, width * 0.014, ground), Color("a01d43"))
				draw_rect(Rect2(width - width * 0.022 * fold - width * 0.014, 0.0, width * 0.014, ground), Color("a01d43"))
			draw_rect(Rect2(0.0, 0.0, width, height * 0.07), Color("7a1533"))


## The unrest meter in the top right corner: ten pips and the level's name.
func _draw_unrest() -> void:
	var colours: Array[Color] = [BroadcastTheme.MUTED, BroadcastTheme.GOLD, BroadcastTheme.MAGENTA, BroadcastTheme.DANGER]
	var colour := colours[_unrest_level]
	var full: int = Content.UNREST_LEVELS[Content.UNREST_LEVELS.size() - 1]
	var right := size.x - 10.0
	for pip in range(full):
		draw_rect(Rect2(right - (full - pip) * 7.0, 8.0, 5.0, 9.0), colour if pip < _unrest else Color(1, 1, 1, 0.14))
	draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(right - full * 7.0 - 150.0, 17.0), "UNREST  %s" % Content.UNREST_NAMES[_unrest_level], HORIZONTAL_ALIGNMENT_RIGHT, 144.0, 12, colour)


func _draw_actor(slot: int) -> void:
	var actor := _actors[slot]
	var ground := _ground()
	if actor.escaped:
		# Nobody there: just the fact of it, where they stood.
		draw_set_transform(Vector2.ZERO)
		draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(_slot_x(slot) - 40.0, ground + 16.0), "ESCAPED", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 11, BroadcastTheme.MAGENTA)
		return
	var alive := actor.dead_for < 0.0
	var scale_by := _tall() / 100.0
	var at := Vector2(_slot_x(slot), ground)
	var walking := (_slide < 1.0 or actor.running) and alive and not actor.fainted
	var brink := alive and actor.hp == 1
	var low := alive and float(actor.hp) / actor.max_hp <= 0.3
	var lying := not alive or actor.fainted
	var shaking := actor.knock * 5.0 + (1.2 if alive and (brink or actor.terrified or actor.braced) else 0.0)
	at.x += sin(_time * 55.0 + actor.phase) * shaking
	if actor.spotlit and alive:
		draw_set_transform(Vector2.ZERO)
		draw_colored_polygon(PackedVector2Array([Vector2(at.x - 6.0, 0.0), Vector2(at.x + 6.0, 0.0), Vector2(at.x + 34.0 * scale_by, ground), Vector2(at.x - 34.0 * scale_by, ground)]), Color(1.0, 0.95, 0.7, 0.16))
	# On their knees at 1 HP.
	var legs := 16.0 if brink else 30.0
	var on_set := _figures_on_set()
	if on_set:
		# The set's model is the figure; only what goes over it is drawn here.
		if actor.shielded and alive:
			draw_set_transform(Vector2.ZERO)
			draw_arc(Vector2(at.x, ground - (legs + 30.0) * scale_by), 44.0 * scale_by, PI * 1.1, PI * 1.9, 20, Color(BroadcastTheme.CYAN, 0.8), 2.5)
	else:
		# Shadow, then the figure in its own space: feet at the origin, y up is negative.
		draw_set_transform(at, 0.0, Vector2(scale_by, scale_by * 0.3))
		draw_circle(Vector2.ZERO, 22.0, Color(0, 0, 0, 0.35))
		var turn := 0.0
		var lift := 0.0
		if lying:
			# Falls over the moment they die or faint.
			turn = PI * 0.5 * minf(1.0, (actor.dead_for if not alive else 1.0) * 5.0)
			lift = -8.0 * scale_by
		elif actor.running:
			turn = 0.3
		elif low:
			turn = 0.16
		if walking:
			lift -= absf(sin(_time * 11.0 + actor.phase)) * 5.0 * scale_by
		elif alive and not lying and _stare <= 0.0:
			lift -= (0.5 + 0.5 * sin(_time * 2.4 + actor.phase)) * 1.6 * scale_by
		draw_set_transform(at + Vector2(0.0, lift), turn, Vector2(scale_by, scale_by))
		# The dead are greyed out, and so, less, is anyone away on a segment.
		var grey := 0.0 if alive else 0.65
		if alive and actor.away:
			grey = 0.45
		var suit := _tint(actor, actor.suit, grey)
		var skin := _tint(actor, actor.skin, grey)
		var hair := _tint(actor, actor.hair, grey)
		var dark := _tint(actor, actor.suit.darkened(0.45), grey)
		var stride := sin(_time * 11.0 + actor.phase) * 5.0 if walking else 0.0
		draw_rect(Rect2(-10.0 + stride, -legs, 8.0, legs), dark)
		draw_rect(Rect2(2.0 - stride, -legs, 8.0, legs), dark)
		var waist := -legs
		var arms_up := actor.braced or actor.knock > 0.2
		draw_rect(Rect2(-19.0, waist - (62.0 if arms_up else 38.0), 6.0, 26.0), suit.darkened(0.15))
		draw_rect(Rect2(13.0, waist - (62.0 if arms_up else 38.0), 6.0, 26.0), suit.darkened(0.15))
		draw_rect(Rect2(-13.0, waist - 40.0, 26.0, 40.0), suit)
		draw_rect(Rect2(-7.0, waist - 32.0, 14.0, 13.0), _tint(actor, Color("f4ecff"), grey))
		draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(-7.0, waist - 21.0), str(slot + 1), HORIZONTAL_ALIGNMENT_CENTER, 14.0, 12, Color("07060c"))
		draw_head(self, Vector2(0.0, waist - 53.0), skin, hair, actor.hair_style, _face(actor))
		if actor.shielded and alive:
			draw_arc(Vector2(0.0, waist - 30.0), 44.0, PI * 1.1, PI * 1.9, 20, Color(BroadcastTheme.CYAN, 0.8), 2.5)
	# Everything from here is drawn upright, in stage space.
	draw_set_transform(Vector2.ZERO)
	var top := ground - (legs + 70.0) * scale_by
	if alive:
		# Defiance shows over their head, a mark for each point.
		for mark in range(mini(actor.defiance, 6)):
			draw_rect(Rect2(at.x - mini(actor.defiance, 6) * 3.5 + mark * 7.0, top - 9.0, 5.0, 5.0), BroadcastTheme.MAGENTA)
		if actor.away:
			# A sponsor's board in front of them: they are on an ad break.
			draw_rect(Rect2(at.x - 21.0 * scale_by, ground - 34.0 * scale_by, 42.0 * scale_by, 24.0 * scale_by), BroadcastTheme.GOLD)
			draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(at.x - 21.0 * scale_by, ground - 16.0 * scale_by), "AD BREAK", HORIZONTAL_ALIGNMENT_CENTER, 42.0 * scale_by, roundi(10 * scale_by), Color("07060c"))
		if actor.favourite:
			draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(at.x + 8.0, top - 4.0), "♥", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 15, BroadcastTheme.MAGENTA)
		if actor.star:
			draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(at.x - 20.0, top - 4.0), "★", HORIZONTAL_ALIGNMENT_CENTER, 40.0, 14, BroadcastTheme.GOLD)
		for drop in range(mini(actor.bleed, 3)):
			var fall := fmod(_time * 0.9 + drop * 0.33 + actor.phase, 1.0)
			draw_circle(Vector2(at.x - 8.0 + drop * 8.0, ground - 44.0 * scale_by + fall * 40.0 * scale_by), 2.0, Color(0.9, 0.1, 0.15, 1.0 - fall))
		if actor.wet:
			for drip in range(3):
				var fall := fmod(_time * 1.3 + drip * 0.4 + actor.phase, 1.0)
				draw_circle(Vector2(at.x - 12.0 + drip * 12.0, top + fall * 60.0 * scale_by), 1.8, Color(0.5, 0.85, 1.0, 0.9 - fall * 0.7))
		if actor.fainted:
			draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(at.x + 4.0, ground - 26.0 - 6.0 * sin(_time * 2.0)), "z z", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 13, BroadcastTheme.CYAN)
		if brink:
			draw_circle(Vector2(at.x + 15.0 * scale_by, top + 14.0 * scale_by + fmod(_time * 20.0, 10.0)), 1.8, Color(0.6, 0.85, 1.0, 0.9))
		if _targets.has(slot) and not actor.fainted:
			var bounce := top - 12.0 - absf(sin(_time * 5.0)) * 5.0
			draw_colored_polygon(PackedVector2Array([Vector2(at.x - 7.0, bounce - 9.0), Vector2(at.x + 7.0, bounce - 9.0), Vector2(at.x, bounce)]), BroadcastTheme.CYAN)
	elif actor.dead_for < 1.6:
		# A little ghost leaves.
		var rise := actor.dead_for / 1.6
		var ghost := Vector2(at.x, ground - (30.0 + rise * 70.0) * scale_by)
		draw_circle(ghost, 7.0 * scale_by, Color(1, 1, 1, 0.55 * (1.0 - rise)))
		draw_rect(Rect2(ghost.x - 7.0 * scale_by, ghost.y, 14.0 * scale_by, 10.0 * scale_by), Color(1, 1, 1, 0.55 * (1.0 - rise)))
	# Health and a name under the feet, as in any decent dungeon.
	var bar := Rect2(at.x - 26.0, ground + 5.0, 52.0, 5.0)
	if actor.hidden and alive:
		draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(at.x - 40.0, ground + 16.0), "NO SIGNAL", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 11, BroadcastTheme.MUTED)
		return
	draw_rect(bar, Color(0, 0, 0, 0.7))
	if alive:
		var ratio := float(actor.hp) / actor.max_hp
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), BroadcastTheme.SAFE.lerp(BroadcastTheme.DANGER, 1.0 - ratio))
	var caption := "%d/%d" % [actor.hp, actor.max_hp] if alive else "DEAD"
	draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(at.x - 40.0, ground + 23.0), caption, HORIZONTAL_ALIGNMENT_CENTER, 80.0, 11, BroadcastTheme.TEXT if alive else BroadcastTheme.DANGER)


## A figure's colour as the picture shows it: greyed when dead, washed blue
## when wet or chilled, white while a hit flashes.
func _tint(actor: Actor, base: Color, grey: float) -> Color:
	var colour := base.lerp(Color(base.v * 0.6, base.v * 0.6, base.v * 0.6), grey)
	if actor.chilled:
		colour = colour.lerp(Color("bfe9ff"), 0.3)
	elif actor.wet:
		colour = colour.lerp(Color("4fa8e8"), 0.22)
	return colour.lerp(Color.WHITE, actor.flash / FLASH_SECONDS)


func _draw_effect(effect: Dictionary) -> void:
	var slot := int(effect["slot"])
	var progress := float(effect["age"]) / FX_SECONDS
	var tall := _tall()
	var centre := Vector2(_slot_x(slot), _ground() - tall * 0.55)
	var fade := 1.0 - progress
	match str(effect["style"]):
		"zap":
			var bolt := PackedVector2Array()
			for step in range(7):
				bolt.append(Vector2(centre.x + (10.0 if step % 2 == 0 else -10.0) * (1.0 if step > 0 and step < 6 else 0.0), _ground() - tall * 1.3 + step * tall * 0.2))
			draw_polyline(bolt, Color(1.0, 0.95, 0.3, fade), 3.0)
		"fire":
			for flame in range(5):
				draw_circle(centre + Vector2((flame - 2) * 8.0, tall * 0.3 - progress * tall * (0.5 + 0.1 * flame)), (9.0 - flame) * fade + 2.0, Color(1.0, 0.45 + 0.1 * flame, 0.1, fade))
		"splash":
			for drop in range(7):
				var angle := PI + PI * drop / 6.0
				draw_circle(centre + Vector2(cos(angle), sin(angle)) * tall * 0.5 * progress + Vector2(0.0, tall * 0.4 * progress * progress), 3.0, Color(0.5, 0.85, 1.0, fade))
		"heal":
			for plus in range(3):
				var at := centre + Vector2((plus - 1) * 14.0, tall * 0.2 - progress * tall * 0.6 - plus * 5.0)
				draw_rect(Rect2(at.x - 5.0, at.y - 1.5, 10.0, 3.0), Color(BroadcastTheme.SAFE, fade))
				draw_rect(Rect2(at.x - 1.5, at.y - 5.0, 3.0, 10.0), Color(BroadcastTheme.SAFE, fade))
		_:
			var reach := tall * 0.55
			draw_line(centre + Vector2(-reach, -reach) * (1.0 - progress), centre + Vector2(reach, reach) * minf(1.0, progress * 2.0), Color(1, 1, 1, fade), 4.0)
			for ray in range(6):
				var out := Vector2.RIGHT.rotated(ray * TAU / 6.0)
				draw_line(centre + out * reach * 0.3 * progress, centre + out * reach * (0.4 + 0.6 * progress), Color(1.0, 0.85, 0.4, fade), 2.0)


func _draw_floater(floater: Dictionary) -> void:
	var age := float(floater["age"])
	if age < 0.0:
		return
	var slot := int(floater["slot"])
	var colour: Color = floater["color"]
	var text := str(floater["text"])
	var font_size := 24 if text.length() <= 3 else 15
	var at := Vector2(_slot_x(slot) - 60.0, _ground() - _tall() * 1.25 - age * 26.0)
	var fade := clampf((FLOAT_SECONDS - age) / 0.4, 0.0, 1.0)
	draw_string_outline(BroadcastTheme.HEADLINE_FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, 120.0, font_size, 5, Color(0, 0, 0, fade))
	draw_string(BroadcastTheme.HEADLINE_FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, 120.0, font_size, Color(colour, fade))
