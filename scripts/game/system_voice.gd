class_name SystemVoice
extends RefCounted

## What the System says. It loves you, its loyal showrunner, as long as the
## numbers go up. "%s" is filled in by the caller.

const LINES := {
	"season_start": [
		"Welcome to the network, showrunner. A hundred contestants, five episodes. Don't get cancelled.",
		"Season one! The contestants signed the waivers. Mostly without reading them.",
	],
	"episode_start": [
		"Episode %s. Tonight's target: %s viewers. Make them hurt. Not too much.",
		"We're live! Episode %s. The network expects %s viewers. No pressure. Lots of pressure.",
	],
	"room": [
		"Next room. Mind the furniture; some of it bites.",
		"Moving on! The audience is hungry.",
		"New room, new opportunities for bodily harm.",
	],
	"one_hp": [
		"One hit point. The audience is on its feet.",
		"%s is hanging by a thread. This is what we pay you for.",
		"%s: one HP. I may need a moment.",
	],
	"low": [
		"%s is barely standing. Beautiful.",
		"Look at %s wobble. The viewers love a wobble.",
	],
	"death": [
		"Well. That's one way to leave a show.",
		"%s has left the program. Permanently. The sponsors are taking notes.",
		"The audience gasps. Then checks their phones. Shock doesn't last, showrunner.",
	],
	"dodge": [
		"Missed! The audience demands a refund.",
		"Nothing. Riveting. Truly.",
	],
	"sabotage": [
		"%s. Our legal department has been informed.",
		"%s. Stars. Ungrateful, every one of them.",
	],
	"shield": [
		"%s. How touching. How unprofitable.",
		"%s. Solidarity is bad for ratings.",
	],
	"heal": [
		"A bandage? On my show? ...Fine. For pacing.",
		"Healing them so you can hurt them again. I like the way you think.",
	],
	"passed": [
		"%s viewers! The network is pleased. For now.",
		"%s viewers. You live to air another episode.",
	],
	"cancelled": [
		"%s viewers. The network has... concerns. You're cancelled. Security will see you out.",
		"%s. Not enough. Cancelled. Clean out your desk, and the contestants.",
	],
	"renewed": [
		"Renewed! A second season! The contestants are... less thrilled.",
	],
	"star": [
		"%s survived again. A star is born. Keep an eye on them.",
	],
}


static func line(kind: String, args: Array = [], rng: RandomNumberGenerator = null) -> String:
	var pool: Array = LINES[kind]
	var index := rng.randi_range(0, pool.size() - 1) if rng != null else randi() % pool.size()
	var text := str(pool[index])
	var slots := text.count("%s")
	if slots == 0:
		return text
	var filled: Array = args.duplicate()
	while filled.size() < slots:
		filled.append("")
	return text % filled.slice(0, slots)
