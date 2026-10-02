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
	"gasp": [
		"%s should be dead. Nobody is changing the channel.",
		"That nearly killed %s. Nearly is where the money is.",
		"%s lives. The whole audience forgot to breathe. I never started.",
	],
	"mutiny": [
		"They're organising. I hate it when they organise.",
		"A mutiny! On my show! ...It's rating well. Carry on.",
	],
	"unrest": [
		"They saw that. They'll remember it.",
		"The group is muttering. Muttering is how unions start.",
	],
	"segment": [
		"%s has been borrowed for a word from our sponsors. They'll be back. They always come back.",
		"A sponsor wants %s for a segment. I said yes on your behalf. You're welcome.",
	],
	"run": [
		"%s is making a run for it. Stop them. Nobody tunes in for an empty slot.",
	],
	"escaped": [
		"%s got out. Security is embarrassed. So am I.",
	],
	"showdown": [
		"%s wants the microphone. I made them a star and this is the thanks.",
		"%s has stopped the show. My show. Deal with it, showrunner, the nation is watching.",
	],
	"cutin": [
		"Desk %s is borrowing your feed. I allowed it. Competition is healthy.",
		"That's Desk %s, playing with your contestants. Don't look at me. Their numbers are good.",
		"Desk %s has cut in. Whatever happens next, the clip is yours.",
	],
	"faint": [
		"%s is out cold. Leave them. Unconscious people test badly.",
		"%s has fainted. Rude. We'll pick this up in the next room.",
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
	"lethal": [
		"That roll is fatal. Let it air, showrunner. You have nothing else to do.",
		"%s is about to leave the program. Stay with the shot.",
	],
	"plug": [
		"We are experiencing technical difficulties. I am experiencing a feeling.",
		"The feed dropped just as %s was about to die. I will be speaking to facilities.",
		"Dead air. The one thing the audience never forgives. Please stand by.",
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
