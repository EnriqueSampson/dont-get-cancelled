class_name Contestant
extends RefCounted

## One contestant: health, a perk, and what the season has made of them.

var display_name := ""
var quirk := ""
var perk := "plain"
var max_hp := 20
var hp := 20
## Episodes survived; at Content.STAR_FAME they are a star.
var fame := 0
## Stars grow defiant; past Content.DEFIANCE_TO_ACT they work against you.
var defiance := 0
## Extra damage on their next hit (Frost Vent).
var chill := 0
## Spectacle multiplier this room (Guilt Trip adds to it).
var spotlight := 1.0
## Blocks their next damaging hit (a star shielded them).
var shielded := false
## Damage taken this episode, weighted by bonuses: the show's raw material.
var spectacle := 0.0


func is_alive() -> bool:
	return hp > 0


func is_star() -> bool:
	return fame >= Content.STAR_FAME


func perk_name() -> String:
	return str(Content.PERKS[perk]["name"])


func reset_for_episode() -> void:
	chill = 0
	spotlight = 1.0
	shielded = false
	spectacle = 0.0
