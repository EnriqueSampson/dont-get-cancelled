class_name Contestant
extends RefCounted

## One contestant: health, a perk, and what the season has made of them.

var display_name := ""
var quirk := ""
var perk := "plain"
## A prop they have been given (an id in Content.GEAR), or "". It can make
## them count as having a second perk: see has_trait().
var gear := ""
## What they look like (see Wardrobe): rolled with the cast. Empty for
## someone from a save made before looks were kept.
var look := {}
## How many earlier seasons they got out of alive, if they have come back.
var seasons := 0
var max_hp := 20
var hp := 20
## Episodes survived; at Content.STAR_FAME they are a star.
var fame := 0
## Times they have survived a hit that could well have killed them
## (Content.LEGEND_RISK) this season: each makes their hits count more.
var legend := 0
## Stars grow defiant; past Content.DEFIANCE_TO_ACT they work against you.
## A Loyal contestant's never rises.
## How many times they have been bribed this season: each costs more.
var bribes := 0
var defiance := 0:
	set(value):
		defiance = mini(value, defiance) if has_trait("loyal") else value
## Extra damage on their next hit (Frost Vent).
var chill := 0
## Damage they take on entering each room. A heal card stops it.
var bleed := 0
## Their next shock hit deals double.
var wet := false
## Terrified this room: hits on them roll only the lowest or highest number.
var fear := false
## Out cold this room: nothing can hit them. A Fainter does it once an episode.
var fainted := false
var has_fainted := false
## Spectacle multiplier this room (Guilt Trip adds to it).
var spotlight := 1.0
## Blocks their next damaging hit (a star shielded them).
var shielded := false
## Damage taken this episode, weighted by bonuses: the show's raw material.
var spectacle := 0.0
## Share added to their payout this episode for surviving hits that could
## have killed them (0.8 = +80%).
var gasp := 0.0
## Share added to their payout this episode by a card that works the crowd
## up (a Standing Ovation): 1.0 = double.
var hype := 0.0
## What their death pays, as a share of the full shock: set when they die,
## from shock fatigue and anything raising the stakes in that room.
var shock_scale := 1.0
## A star has covered their camera this room: you can't see their vitals.
var hidden := false
## An executive order says this one must survive the episode.
var protected := false
## Away filming a sponsor's segment this room: nothing can be aimed at them.
var on_segment := false
## Making a run for it: unless a hit lands on them this room, they escape
## when the group moves on.
var running := false
## Got away. They are out of the show, alive.
var escaped := false
## Hits they have taken in this room: the audience tires of seeing the same
## person hit, so each one counts for less (Episode.exposure).
var hits_here := 0
## The spectacle their last hit earned this episode, for a replay.
var last_hit := 0.0
## A Stubborn contestant has already refused to die this episode.
var dug_in := false
## Set-ups a card from the hand has put on them ("chill", "wet", "bleed",
## "fear") that no hit has paid off yet: paying one off adds to the buzz.
var primed: Array[String] = []
## Their 1 HP after a scare has already added to this episode's buzz.
var jackpot_buzzed := false
## Nerve, in the One-Man Show (Content.Solo): frights take it, and at 0 he
## panics. 0 for everyone else, who has none to speak of.
var nerve := 0
var max_nerve := 0
## His nerve's edge has already added to this episode's buzz.
var edge_buzzed := false
## He rose to his breaking point and got lucky: the next hit that would kill
## him leaves him at 1 HP.
var lucky_save := false
## What they mean to do against the show on the way into the next room (an
## act from Content.DEFIANCE_TIERS), or "": planned as each room opens,
## shown on their monitor, and called off if their defiance falls too low.
var plan := ""


## Still in the show: not dead, and not escaped.
func is_alive() -> bool:
	return hp > 0 and not escaped


## Whether a card can reach them: in the show, conscious and on the floor.
func can_be_hit() -> bool:
	return is_alive() and not fainted and not on_segment


## Whether a lethal hit would leave them at 1 HP instead: Stubborn, once
## an episode.
func refuses_death() -> bool:
	return (has_trait("stubborn") and not dug_in) or lucky_save


## Whether they have a perk, by nature or because of a prop they carry.
func has_trait(perk_id: String) -> bool:
	return perk == perk_id or (not gear.is_empty() and str(Content.GEAR[gear].get("grants", "")) == perk_id)


## What a prop adds to them, in words, or "" if they carry none.
func gear_text() -> String:
	return "%s. %s" % [Content.GEAR[gear]["name"], Content.GEAR[gear]["text"]] if not gear.is_empty() else ""


func is_star() -> bool:
	return fame >= Content.STAR_FAME


func perk_name() -> String:
	return str(Content.PERKS[perk]["name"])


## What lasts between episodes, for the save file.
func to_dict() -> Dictionary:
	return {"name": display_name, "quirk": quirk, "perk": perk, "max_hp": max_hp, "hp": hp, "fame": fame, "legend": legend, "defiance": defiance, "bribes": bribes, "gear": gear, "look": look, "seasons": seasons, "nerve": nerve, "max_nerve": max_nerve}


static func from_dict(data: Dictionary) -> Contestant:
	var contestant := Contestant.new()
	contestant.display_name = str(data["name"])
	contestant.quirk = str(data["quirk"])
	contestant.perk = str(data["perk"])
	contestant.max_hp = int(data["max_hp"])
	contestant.hp = int(data["hp"])
	contestant.fame = int(data["fame"])
	contestant.legend = int(data.get("legend", 0))
	contestant.nerve = int(data.get("nerve", 0))
	contestant.max_nerve = int(data.get("max_nerve", 0))
	contestant.gear = str(data.get("gear", ""))
	if not Content.GEAR.has(contestant.gear):
		contestant.gear = ""
	contestant.defiance = int(data["defiance"])
	contestant.bribes = int(data.get("bribes", 0))
	contestant.look = data.get("look", {})
	contestant.seasons = int(data.get("seasons", 0))
	return contestant


func reset_for_episode() -> void:
	chill = 0
	bleed = 0
	wet = false
	fear = false
	fainted = false
	has_fainted = false
	spotlight = 1.0
	shielded = false
	spectacle = 0.0
	gasp = 0.0
	hype = 0.0
	shock_scale = 1.0
	hidden = false
	protected = false
	on_segment = false
	running = false
	last_hit = 0.0
	hits_here = 0
	dug_in = false
	primed.clear()
	jackpot_buzzed = false
	edge_buzzed = false
	lucky_save = false
	plan = ""
	if has_trait("hothead"):
		defiance += 1


## Whether they have survived a roll tonight that could have killed them:
## the scare that pays the 1 HP jackpot in full (Content.NAILBITER_GASP).
func nailbiter() -> bool:
	return gasp >= Content.NAILBITER_GASP
