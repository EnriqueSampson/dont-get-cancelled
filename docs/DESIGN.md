# Design notes

**Updated:** September 30, 2026

## Where this came from

The tower defense project (`~/tower-defense-roguelike`, "Frozen Gate TD LIVE!") reached a full playable build, and the developer's verdict after playing it was that the core loop was boring: the maze is a solved problem, pacing was slow enough to play at 4x, and the content felt shallow. The theme (a deadly game show run by a sarcastic System) was the part worth keeping. This prototype keeps the theme and replaces the game.

The developer's favourite games point the same way: Inscryption (favourite of all time), Hearth and Hamlet, Zero Stress King: Idle Defense, Graveyard Keeper 2. The common thread is a world that keeps growing, sprawling upgrade trees, a dark and funny premise played straight, low stress, and discovery.

## The pitch

You're the loyal showrunner of a deadly game show, working for the System. Each season is a run: hit every episode's viewer target or get cancelled.

**The hook, from the developer: push contestants as close to zero as possible without killing them.** Damage is spectacle, and spectacle is viewers. A survivor at exactly 1 HP pays the most; a death pays once and loses everything that contestant could have become. Hazards roll damage in a range, so every extra card is a gamble.

## Decided

- **Single player.** No networking.
- **The player's role:** the System's loyal showrunner at the start, who slowly turns (the long story).
- **The season:** 100 contestants go in. Survivors become stars, and stars try to break the System: they sabotage hazards and shield weaker contestants. Your best ratings are also your biggest threat.
- **Idle progression between runs** (the developer's preferred kind of incremental): reruns earn while away and feed a huge, sprawling Network tree of unlocks. Not built yet.
- **Naming:** contestants are "contestants", never "crawlers". Sponsors and copy are invented: no real brands, and nothing from *Dungeon Crawler Carl* (whose main plot is also stars breaking a game show from inside, so keep our own spin: the producer as protagonist and the keep-them-barely-alive mechanic).

## What the prototype tests

One question: **is landing someone at 1 HP as thrilling as it sounds?**

It has one season of five episodes, a four-room gauntlet, about 14 hazard cards, the close-call multiplier, five sponsors, a shop, and two star behaviours. It has no art, no sound, no meta-progression and no story. Things to notice while playing:

- Does "COULD DIE" on a card preview make you hesitate?
- Does the 1 HP jackpot feel great, or like arithmetic?
- Are stars turning on you interesting, or just annoying?

## If the answer is yes: the next layers

1. The idle Network tree between seasons (reruns, unlocks, formats, more sponsor slots).
2. Network executives as boss episodes that change the rules ("no fire this week").
3. Card mods in the shop (Inscryption-style sewing or sacrifice).
4. The System as a character with secrets, and the stars talking to the showrunner: the slow turn. Possibly two trees, the network's and the resistance's.
5. More star behaviours and contestant variety.
6. Art, sound, and the gauntlet as a watchable studio (the tower defense's 3D assets could be the "studio monitor").

## Open questions

- Is an episode's core verb right? Today it's "pick a card, pick a target, watch the roll". Alternatives discussed: a Balatro-style scoring puzzle (assemble segments for combos) or an Inscryption-style lane duel where contestants walk toward a gate.
- How much should a death pay? Today it's 1.5x once. Too high and killing is a strategy; too low and there's no temptation.
- Should the audience tire of deaths over a season (shock fatigue)?
- Balance today: a bot that never risks a kill passes episode 1 96% of the time and is renewed in 8% of seasons (`tests/balance_sim.gd`).
