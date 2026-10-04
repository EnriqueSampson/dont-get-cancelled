class_name StageView
extends Control

## The wide shot: the room the contestants are in, drawn from simple shapes,
## with a figure for each contestant that reacts to what happens to them.
## It is only a picture. ShowFlow tells it what happened (react), when to
## catch up with the rules (sync) and when the group moves on (enter_room).
## Clicking a figure picks that contestant, like clicking their monitor.

signal picked(slot: int)
## Someone has just died on air, in `slot`: backstage, the room feels it.
signal death_aired(slot: int)

const StageSet := preload("res://scripts/ui/panels/stage_set.gd")
const StageHazards := preload("res://scripts/ui/panels/stage_hazards.gd")
const GameSettings := preload("res://scripts/ui/game_settings.gd")
const Wardrobe := preload("res://scripts/game/wardrobe.gd")
const WardrobeArt := preload("res://scripts/ui/wardrobe_art.gd")
## The show's big-moment effects (scripts/fx/): a sunburst behind the
## figures, and action lines and a shockwave over them.
const BurstShader := preload("res://scripts/fx/show_burst.gdshader")
const LinesShader := preload("res://scripts/fx/action_lines.gdshader")
const RippleShader := preload("res://scripts/fx/ripple.gdshader")
## How long the sunburst holds a big moment, and how long a big hit's
## action lines and shockwave take; a hit of IMPACT_FROM or more gets them,
## and so does one that leaves someone at exactly 1 HP.
const BURST_SECONDS := 1.3
const IMPACT_SECONDS := 0.55
const IMPACT_FROM := 5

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
	"kitchen": [Color("3a4a52"), Color("232c31")],
	"gantry": [Color("1c1a24"), Color("100f15")],
	"press": [Color("27324a"), Color("161d2c")],
	"finale": [Color("4b1327"), Color("2a0a16")],
	"corridor": [Color("25222d"), Color("131118")],
}
const SLIDE_SECONDS := 0.8
const FLASH_SECONDS := 0.18
const FLOAT_SECONDS := 1.2
const FX_SECONDS := 0.4
## How long the stage stays quiet before somebody says something: between
## this many seconds and this many.
const CHATTER_SECONDS := Vector2(7.0, 13.0)

## One contestant's figure: who they are, how they look, and the state the
## picture is showing (which trails the rules while a roll plays out).
class Actor:
	var contestant: Contestant
	## What they look like, with any prop they carry (see look_of).
	var look := {}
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
	## The cameras' pick for this room.
	var closeup := false
	## Seconds of white flash left, how hard they're being knocked about,
	## and seconds since they died (-1 while alive).
	var flash := 0.0
	var knock := 0.0
	var dead_for := -1.0
	var braced := false
	## Return to Monkey (the One-Man Show): hunched over like a gorilla.
	var hunched := false
	## Mute (the One-Man Show): says nothing.
	var mute := false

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
## The hazard on stage, while there is one: {kind, slots, age, struck (the
## age it struck at, or -1 while the reel spins)}. See StageHazards.
var _hazard := {}
## The room as a 3D set, made the first time a room that has one comes up
## (see StageSet.SETS). Where there is one, its picture is drawn in place
## of the drawn room; the figures and everything else are drawn over it.
var _set: StageSet
## What the contestants are saying: {slot, text, age, life}. See say().
var _bubbles: Array[Dictionary] = []
## Seconds until somebody says something to fill the silence.
var _chatter_in := 4.0
## What the next thing said to fill a silence is about (a Story.BARKS key).
var _next_line := "idle"
var _rng := RandomNumberGenerator.new()


## What contestants say is drawn on a layer of its own, above the stage
## and above anything a screen writes across it (the room's name and rule):
## a bubble covers those words while it is up, and can always be read.
var _speech: Control
## The big-moment layers, and how far into each one we are (-1 for not
## showing). While the sunburst is up the room's backdrop is cut away, the
## way the gallery cuts to the graphic.
var _burst_layer: ColorRect
var _lines_layer: ColorRect
var _ripple_layer: ColorRect
var _burst_age := -1.0
var _impact_age := -1.0


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_speech = Control.new()
	_speech.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speech.set_anchors_preset(Control.PRESET_FULL_RECT)
	_speech.z_index = 1
	_speech.draw.connect(func() -> void:
		for bubble in _bubbles:
			_draw_bubble(bubble))
	add_child(_speech)
	_burst_layer = _fx_layer(BurstShader, true)
	_ripple_layer = _fx_layer(RippleShader, false)
	_lines_layer = _fx_layer(LinesShader, false)


## A full-size layer drawn with `shader`, hidden until a moment calls for
## it; `behind` puts it under everything the stage draws.
func _fx_layer(shader: Shader, behind: bool) -> ColorRect:
	var layer := ColorRect.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.show_behind_parent = behind
	layer.visible = false
	var material := ShaderMaterial.new()
	material.shader = shader
	layer.material = material
	add_child(layer)
	return layer


## The show's big moment: the room cuts to a sunburst behind the figures,
## centred on the contestant in `slot`. "brink" (left at exactly 1 HP) is
## gold and magenta; "gasp" (a close call survived) is cyan and gold.
func burst(kind: String, slot: int) -> void:
	var material := _burst_layer.material as ShaderMaterial
	material.set_shader_parameter("colour_a", BroadcastTheme.CYAN if kind == "gasp" else BroadcastTheme.GOLD)
	material.set_shader_parameter("colour_b", BroadcastTheme.GOLD if kind == "gasp" else BroadcastTheme.MAGENTA)
	_aim(material, slot)
	_burst_age = 0.0
	_burst_layer.visible = true


## A big hit: action lines rush in on the contestant in `slot`, and a
## shockwave spreads out from them.
func impact(slot: int) -> void:
	for layer in [_lines_layer, _ripple_layer]:
		_aim(layer.material as ShaderMaterial, slot)
		layer.visible = true
	(_lines_layer.material as ShaderMaterial).set_shader_parameter("seed", _rng.randf() * 100.0)
	_impact_age = 0.0
	_fx_tick(0.0)


## Whether a big moment's sunburst is up (for the tests).
func bursting() -> bool:
	return _burst_age >= 0.0


## Points an effect at the middle of the figure in `slot`.
func _aim(material: ShaderMaterial, slot: int) -> void:
	var at := Vector2(_slot_x(slot), _ground() - _tall() * 0.55)
	material.set_shader_parameter("focus", at / Vector2(maxf(1.0, size.x), maxf(1.0, size.y)))
	material.set_shader_parameter("aspect", size.x / maxf(1.0, size.y))


## Moves the big-moment effects on by `delta` seconds.
func _fx_tick(delta: float) -> void:
	if _burst_age >= 0.0:
		_burst_age += delta
		if _burst_age > BURST_SECONDS:
			_burst_age = -1.0
			_burst_layer.visible = false
	if _impact_age >= 0.0:
		_impact_age += delta
		var share := minf(1.0, _impact_age / IMPACT_SECONDS)
		(_lines_layer.material as ShaderMaterial).set_shader_parameter("strength", 1.0 - share * share)
		var ripple := _ripple_layer.material as ShaderMaterial
		ripple.set_shader_parameter("radius", 0.05 + share * 1.3)
		ripple.set_shader_parameter("amount", 0.04 * (1.0 - share))
		if share >= 1.0:
			_impact_age = -1.0
			_lines_layer.visible = false
			_ripple_layer.visible = false


## The colour of a contestant's number, on their bib and on their monitor.
static func suit_of(contestant: Contestant) -> Color:
	return WardrobeArt.suit(look_of(contestant))


## How a contestant looks (see Wardrobe), with any prop they have been
## given on. Someone from an old save gets the look their name gives.
static func look_of(contestant: Contestant) -> Dictionary:
	if contestant.look.is_empty():
		contestant.look = Wardrobe.of_name(contestant.display_name)
	return WardrobeArt.wearing(contestant.look, contestant.gear)


## Draws a contestant's head (24 units across) centred on `head`, on any
## canvas that is being drawn. `face` is "calm", "low", "scared", "stare",
## "out" (unconscious) or "dead".
static func draw_head(canvas: CanvasItem, head: Vector2, look: Dictionary, face: String) -> void:
	WardrobeArt.paint_head(canvas, head, look, face)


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
	_bubbles.clear()
	_chatter_in = 2.5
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
			sync(slot)


## Shows the corridor and what the group has found in it; "" goes back to
## the room.
func show_encounter(encounter_id: String) -> void:
	_encounter = encounter_id


func _cast(contestant: Contestant) -> Actor:
	var actor := Actor.new()
	actor.contestant = contestant
	actor.look = look_of(contestant)
	actor.phase = (absi(contestant.display_name.hash()) % 628) / 100.0
	return actor


## The group walks into the episode's current room.
func enter_room(episode: Episode) -> void:
	_previous_room = _room
	_room = episode.rooms[episode.room]
	_slide = 0.0
	_bubbles.clear()
	# Somebody will have something to say about the new room.
	_chatter_in = SLIDE_SECONDS + 0.4
	_next_line = "enter"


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
	actor.hunched = _episode.solo and _episode.has_quirk("monkey")
	actor.mute = _episode.solo and _episode.has_quirk("mute")
	actor.star = contestant.is_star()
	actor.favourite = contestant == _episode.favourite
	actor.closeup = contestant == _episode.closeup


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


## The card `card_id` has been played on the figures in `slots`: the thing
## it names turns up and waits while the reel spins. Nothing, for a card
## that rolls no damage.
func cue_hazard(card_id: String, slots: Array[int]) -> void:
	var kind := StageHazards.kind_of(card_id) if not card_id.is_empty() else ""
	_hazard = {} if kind.is_empty() or slots.is_empty() else {"kind": kind, "slots": slots.duplicate(), "age": 0.0, "struck": -1.0}


## The roll has landed: the hazard strikes, and then clears away.
func strike_hazard() -> void:
	if not _hazard.is_empty() and float(_hazard["struck"]) < 0.0:
		_hazard["struck"] = _hazard["age"]


## Whether a hazard is on stage (cued, striking or clearing).
func has_hazard() -> bool:
	return not _hazard.is_empty()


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
			_remark(slot, "brink" if actor.contestant.hp == 1 else "hit", 0.8 if actor.contestant.hp == 1 else 0.3)
			if amount >= IMPACT_FROM or actor.contestant.hp == 1:
				impact(slot)
			# The gold sunburst is for the full jackpot: 1 HP after a scare
			# (or with the Surgeon's Kit), not a safe landing.
			if actor.contestant.hp == 1 and _episode != null and _episode.nailbiter(actor.contestant):
				burst("brink", slot)
		"bleed":
			actor.flash = FLASH_SECONDS
			actor.knock = 0.4
			_float(slot, "-%d" % amount, BroadcastTheme.DANGER)
		"heal":
			_effects.append({"style": "heal", "slot": slot, "age": 0.0})
			_float(slot, "+%d" % amount, BroadcastTheme.SAFE)
			_remark(slot, "heal", 0.3)
		"dodge":
			_float(slot, "MISS", BroadcastTheme.MUTED)
			_remark(slot, "dodge", 0.5)
		"blocked":
			_float(slot, "BLOCKED", BroadcastTheme.CYAN)
		"saved":
			_float(slot, "SAVED!", BroadcastTheme.GOLD)
			_remark(slot, "gasp", 0.6)
		"gasp":
			_float(slot, "GASP!", BroadcastTheme.GOLD)
			_remark(slot, "gasp", 0.6)
			# A close call that landed on 1 HP already has the jackpot's burst.
			if actor.contestant.hp != 1:
				burst("gasp", slot)
		"faint":
			_float(slot, "FAINTED", BroadcastTheme.CYAN)
		"buzz":
			_float(slot, "BUZZ +%d%%" % amount, BroadcastTheme.MAGENTA)
		"status":
			_float(slot, text, BroadcastTheme.CYAN)
		"closeup":
			_float(slot, "CLOSE-UP", BroadcastTheme.GOLD)
		"revived":
			actor.dead_for = -1.0
			_float(slot, "BACK!", BroadcastTheme.GOLD)
		"death":
			actor.knock = 1.4
			death_aired.emit(slot)
			# Somebody else saw that.
			var witnesses: Array[int] = []
			for other in range(_actors.size()):
				if other != slot and _can_speak(other):
					witnesses.append(other)
			if not witnesses.is_empty():
				_remark(witnesses[_rng.randi_range(0, witnesses.size() - 1)], "witness", 0.7)
		"shield":
			_float(slot, "SHIELDED", BroadcastTheme.CYAN)
		"segment":
			_float(slot, "AD BREAK", BroadcastTheme.GOLD)
		"run":
			_float(slot, "RUNNING!", BroadcastTheme.MAGENTA)
			_remark(slot, "defiant", 0.7)
		"escaped":
			_float(slot, "ESCAPED", BroadcastTheme.MAGENTA)
		"plug":
			_float(slot, "SPARED", BroadcastTheme.CYAN)
		"sabotage", "rally", "camera":
			_float(slot, "DEFIANCE!", BroadcastTheme.MAGENTA)
			_remark(slot, "defiant", 0.7)
		# The One-Man Show's.
		"nerve":
			_float(slot, "%s%d NERVE" % ["+" if amount > 0 else "", amount], BroadcastTheme.MAGENTA.lightened(0.3) if amount < 0 else BroadcastTheme.SAFE)
			if amount < 0:
				actor.knock = 0.5
				_remark(slot, "gasp", 0.4)
		"panic":
			actor.knock = 1.2
			actor.flash = FLASH_SECONDS
			_float(slot, "PANIC!", BroadcastTheme.MAGENTA)
			impact(slot)
		"will":
			_float(slot, text.get_slice(": ", 1) if text.contains(": ") else text, BroadcastTheme.CYAN)
		"memory":
			_float(slot, "HE REMEMBERS", BroadcastTheme.GOLD)
			burst("gasp", slot)
		"rise":
			_float(slot, "HE RISES!", BroadcastTheme.GOLD)
			burst("gasp", slot)
		"quirk":
			_float(slot, text.trim_prefix("NEW QUIRK: "), BroadcastTheme.SAFE if amount > 0 else BroadcastTheme.MAGENTA)
		"banana":
			_float(slot, "BANANA", BroadcastTheme.GOLD)


## Puts a speech bubble by a contestant's mouth for a few seconds. One
## bubble a contestant, and no more than two on the stage at once.
func say(slot: int, text: String) -> void:
	if text.is_empty() or not _can_speak(slot):
		return
	_bubbles = _bubbles.filter(func(bubble: Dictionary) -> bool: return int(bubble["slot"]) != slot)
	if _bubbles.size() >= 2:
		_bubbles.pop_front()
	_bubbles.append({"slot": slot, "text": text, "age": 0.0, "life": 1.5 + text.length() * 0.05})


## Whether the figure in `slot` is there, upright and in a state to talk.
func _can_speak(slot: int) -> bool:
	if slot < 0 or slot >= _actors.size():
		return false
	var actor := _actors[slot]
	return actor.dead_for < 0.0 and not actor.fainted and not actor.escaped and not actor.away and not actor.mute and actor.contestant.is_alive()


## Has a contestant say something about what just happened to them
## (Story.bark), `chance` of the time.
func _remark(slot: int, situation: String, chance: float) -> void:
	if _episode != null and _stare <= 0.0 and _can_speak(slot) and _rng.randf() < chance:
		say(slot, Story.bark(situation, _actors[slot].contestant, _rng))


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
	if not _hazard.is_empty():
		_hazard["age"] = float(_hazard["age"]) + delta
		var struck := float(_hazard["struck"])
		# Gone once it has struck and cleared, or if nothing ever came to strike.
		if (struck >= 0.0 and float(_hazard["age"]) - struck > StageHazards.STRIKE_SECONDS + StageHazards.LEAVE_SECONDS) or float(_hazard["age"]) > 15.0:
			_hazard = {}
	_stare = maxf(0.0, _stare - delta)
	_fx_tick(delta)
	if _shout_age >= 0.0:
		_shout_age += delta
		if _shout_age > 2.2:
			_shout_age = -1.0
	for bubble in _bubbles:
		bubble["age"] = float(bubble["age"]) + delta
	_bubbles = _bubbles.filter(func(bubble: Dictionary) -> bool: return float(bubble["age"]) < float(bubble["life"]) and _can_speak(int(bubble["slot"])))
	# When nothing has been said for a while, somebody fills the silence.
	_chatter_in -= delta
	if _chatter_in <= 0.0 and _slide >= 1.0:
		var talkers: Array[int] = []
		for slot in range(_actors.size()):
			if _can_speak(slot) and not _actors[slot].braced:
				talkers.append(slot)
		if not talkers.is_empty() and _encounter.is_empty():
			_remark(talkers[_rng.randi_range(0, talkers.size() - 1)], _next_line, 1.0)
		_next_line = "idle"
		_chatter_in = _rng.randf_range(CHATTER_SECONDS.x, CHATTER_SECONDS.y)
	_floaters = _floaters.filter(func(item: Dictionary) -> bool: return float(item["age"]) < FLOAT_SECONDS)
	_effects = _effects.filter(func(item: Dictionary) -> bool: return float(item["age"]) < FX_SECONDS)
	_update_set()
	queue_redraw()


# --- The 3D set -------------------------------------------------------------------

## Keeps the set, where the room has one, showing that room at this size.
func _update_set() -> void:
	var corridor := _corridor_set()
	var leaving := _slide < 1.0 and StageSet.has_set(_previous_room)
	if not GameSettings.stage_3d or size.x < 20.0 or not (not corridor.is_empty() or StageSet.has_set(_room) or leaving):
		return
	if _set == null:
		_set = StageSet.new()
		add_child(_set)
	var shown := corridor if not corridor.is_empty() else (_room if StageSet.has_set(_room) else _previous_room)
	var colours: Array = PALETTES.get(StageSet.base_of(shown), PALETTES["green"])
	_set.show_room(shown, colours[0], colours[1])
	_set.frame(size, _ground(), _tall())


## The set for the corridor the group has stopped in ("corridor:" and what
## they found), or "" when they're in a room.
func _corridor_set() -> String:
	return "" if _encounter.is_empty() else "corridor:%s" % _encounter


## What a figure's face is doing beyond its expression (WardrobeArt's
## `anim`): blinking, glancing about or at whoever is in trouble, talking,
## and how the brows sit.
func _anim(slot: int) -> Dictionary:
	var actor := _actors[slot]
	var glance := [0.0, 0.0, -1.3, 0.0, 0.0, 1.3, 0.0][int(_time * 0.5 + actor.phase * 3.0) % 7] as float
	for other in range(_actors.size()):
		if other != slot and (_actors[other].braced or _actors[other].knock > 0.2):
			glance = 1.4 * signf(other - slot)
	var anim := {"blink": fmod(_time + actor.phase * 1.7, 2.8 + fmod(actor.phase, 1.0) * 2.0) < 0.13, "glance": glance}
	if _bubbles.any(func(bubble: Dictionary) -> bool: return int(bubble["slot"]) == slot):
		anim["talk"] = 0.5 + 0.5 * sin(_time * 16.0)
	# Sullen is a look they keep to themselves; from Defiant on it shows.
	if actor.defiance >= int(Content.DEFIANCE_TIERS[1]["from"]):
		anim["brows"] = "angry"
	elif actor.hp > 1 and float(actor.hp) / actor.max_hp <= 0.3:
		anim["brows"] = "worried"
	return anim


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
	var tall := clampf(size.y * 0.42, 44.0, 104.0)
	# One man is the whole show: centre stage, and nearer the camera.
	return tall * 1.35 if _alone() else tall


func _slot_x(slot: int) -> float:
	return size.x * 0.5 if _alone() else size.x * (0.14 + 0.18 * slot)


## Whether the stage is the One-Man Show's: one man on it.
func _alone() -> bool:
	return _episode != null and _episode.solo


# --- Drawing ----------------------------------------------------------------------

func _draw() -> void:
	# Nothing to draw into yet (and a zero-sized polygon is an error).
	if size.x < 20.0 or size.y < 20.0:
		return
	var eased := 1.0 - pow(1.0 - _slide, 3.0)
	# While the sunburst is up the room is cut away and it shows behind the
	# figures instead.
	if _burst_age < 0.0:
		if not _encounter.is_empty():
			_draw_backdrop(_corridor_set(), 0.0)
		elif _slide < 1.0:
			_draw_backdrop(_previous_room, -eased * size.x)
			_draw_backdrop(_room, (1.0 - eased) * size.x)
		else:
			_draw_backdrop(_room, 0.0)
	draw_set_transform(Vector2.ZERO)
	# Darker toward the top, so the caption and the number read over the room.
	draw_rect(Rect2(0.0, 0.0, size.x, size.y * 0.5), Color(0, 0, 0, 0.28))
	_draw_hazard("back")
	for slot in range(_actors.size()):
		_draw_actor(slot)
	draw_set_transform(Vector2.ZERO)
	_draw_hazard("front")
	for effect in _effects:
		_draw_effect(effect)
	for floater in _floaters:
		_draw_floater(floater)
	_speech.queue_redraw()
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


func _draw_room(id: String, offset: float) -> void:
	var room_id := StageSet.base_of(id)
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
		"kitchen":
			# Counters, cupboards and a hob that glows.
			draw_rect(Rect2(0.0, ground - height * 0.22, width, height * 0.22), wall.lightened(0.2))
			for door in range(8):
				draw_rect(Rect2(width * (0.02 + door * 0.12), height * 0.12, width * 0.1, height * 0.2), wall.lightened(0.12))
			draw_rect(Rect2(width * 0.62, ground - height * 0.24, width * 0.12, height * 0.03), Color(1.0, 0.45, 0.15, 0.6 + 0.3 * sin(_time * 6.0)))
		"gantry":
			draw_line(Vector2(0.0, height * 0.18), Vector2(width, height * 0.18), Color("3a3d46"), 4.0)
			for lamp in range(4):
				var swing := sin(_time * 0.9 + lamp * 1.1) * 0.08
				var at := Vector2(width * (0.12 + lamp * 0.25), height * 0.18)
				var hang := at + Vector2(sin(swing), cos(swing)) * height * 0.12
				draw_line(at, hang, Color("3a3d46"), 2.0)
				draw_rect(Rect2(hang - Vector2(8.0, 0.0), Vector2(16.0, 10.0)), Color("6a6e78"))
			draw_colored_polygon(PackedVector2Array([Vector2(width * 0.46, height * 0.3), Vector2(width * 0.54, height * 0.3), Vector2(width * 0.66, ground), Vector2(width * 0.34, ground)]), Color(1.0, 0.95, 0.7, 0.08))
		"press":
			draw_rect(Rect2(width * 0.38, ground - height * 0.2, width * 0.24, height * 0.2), wall.lightened(0.15))
			draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(width * 0.38, height * 0.32), "PRESS", HORIZONTAL_ALIGNMENT_CENTER, width * 0.24, roundi(height * 0.14), wall.lightened(0.35))
			for flash in range(5):
				if fmod(_time * 2.3 + flash * 0.71, 1.0) < 0.06:
					draw_circle(Vector2(width * (0.1 + flash * 0.2), height * 0.6), height * 0.05, Color(1, 1, 1, 0.8))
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
	# One man has no group to stir up: his trust is on his monitor.
	if _alone():
		return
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
	# On their knees at 1 HP; knees bent the whole time when hunched.
	var legs := 16.0 if brink else (20.0 if actor.hunched else 30.0)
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
	elif actor.hunched:
		# Knuckles nearly on the floor, rocking side to side.
		turn = 0.42 + sin(_time * 3.0 + actor.phase) * 0.06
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
	var shade := func(base: Color) -> Color: return _tint(actor, base, grey)
	var stride := sin(_time * 11.0 + actor.phase) * 5.0 if walking else 0.0
	WardrobeArt.paint_figure(self, actor.look, _face(actor), str(Content.Solo.NUMBER) if _alone() else str(slot + 1), BroadcastTheme.HEADLINE_FONT, legs, stride, actor.braced or actor.knock > 0.2, shade, _anim(slot))
	var waist := -legs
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
		if actor.closeup:
			# A viewfinder: the corners of a frame round them, and a light.
			var half := 27.0 * scale_by
			var frame := Rect2(at.x - half, top + 2.0, half * 2.0, ground - top + 2.0)
			var arm := 9.0 * scale_by
			var tint := Color(BroadcastTheme.GOLD, 0.9)
			for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
				var point := frame.position + frame.size * corner
				draw_line(point, point + Vector2(arm if corner.x < 0.5 else -arm, 0.0), tint, 2.0)
				draw_line(point, point + Vector2(0.0, arm if corner.y < 0.5 else -arm), tint, 2.0)
			draw_circle(frame.position + Vector2(arm * 0.6, arm * 0.6), 2.2 * scale_by, Color(BroadcastTheme.DANGER, 0.5 + 0.5 * absf(sin(_time * 3.0))))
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


## A speech bubble beside a figure's head, with its tail at their mouth.
func _draw_bubble(bubble: Dictionary) -> void:
	var slot := int(bubble["slot"])
	var actor := _actors[slot]
	var scale_by := _tall() / 100.0
	var legs := 16.0 if actor.hp == 1 else 30.0
	var head := Vector2(_slot_x(slot), _ground() - (legs + 53.0) * scale_by)
	var font := BroadcastTheme.HEADLINE_FONT
	var font_size := clampi(roundi(size.y * 0.05), 8, 13)
	var words := font.get_multiline_string_size(str(bubble["text"]), HORIZONTAL_ALIGNMENT_LEFT, minf(170.0, size.x * 0.24), font_size)
	var box := Rect2(Vector2.ZERO, words + Vector2(12.0, 7.0))
	# To the right of the head and above it, or to the left if there's no room.
	var left := head.x + 15.0 * scale_by + box.size.x > size.x - 4.0
	box.position = Vector2(head.x - 15.0 * scale_by - box.size.x if left else head.x + 15.0 * scale_by, maxf(20.0, head.y - 14.0 * scale_by - box.size.y))
	var age := float(bubble["age"])
	var fade := clampf(minf(age / 0.12, (float(bubble["life"]) - age) / 0.3), 0.0, 1.0)
	var paper := Color(BroadcastTheme.TEXT, fade)
	var mouth := head + Vector2((-9.0 if left else 9.0) * scale_by, 5.0 * scale_by)
	var corner := Vector2(box.end.x - 6.0 if left else box.position.x + 6.0, box.end.y - 1.0)
	_speech.draw_colored_polygon(PackedVector2Array([corner + Vector2(-5.0, 0.0), corner + Vector2(5.0, 0.0), mouth]), paper)
	var style := StyleBoxFlat.new()
	style.bg_color = paper
	style.set_corner_radius_all(5)
	style.border_color = Color(BroadcastTheme.STUDIO, fade)
	style.set_border_width_all(1)
	_speech.draw_style_box(style, box)
	_speech.draw_multiline_string(font, box.position + Vector2(6.0, 3.0 + font.get_ascent(font_size)), str(bubble["text"]), HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 12.0, font_size, -1, Color(BroadcastTheme.STUDIO, fade))


## A figure's colour as the picture shows it: greyed when dead, washed blue
## when wet or chilled, white while a hit flashes.
func _tint(actor: Actor, base: Color, grey: float) -> Color:
	var colour := base.lerp(Color(base.v * 0.6, base.v * 0.6, base.v * 0.6), grey)
	if actor.chilled:
		colour = colour.lerp(Color("bfe9ff"), 0.3)
	elif actor.wet:
		colour = colour.lerp(Color("4fa8e8"), 0.22)
	return colour.lerp(Color.WHITE, actor.flash / FLASH_SECONDS)


## The hazard on stage, under the figures' feet ("back") or over them
## ("front"), on every figure it was played on.
func _draw_hazard(layer: String) -> void:
	if _hazard.is_empty() or not _encounter.is_empty():
		return
	var struck := float(_hazard["struck"])
	var strike := float(_hazard["age"]) - struck if struck >= 0.0 else -1.0
	for slot: int in _hazard["slots"]:
		if slot < 0 or slot >= _actors.size():
			continue
		StageHazards.draw(self, str(_hazard["kind"]), layer, float(_hazard["age"]), strike, _slot_x(slot), _ground(), _tall())
	draw_set_transform(Vector2.ZERO)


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
