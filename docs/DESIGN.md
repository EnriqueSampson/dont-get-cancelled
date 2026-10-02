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
- **The player's role:** the System's loyal showrunner at the start, who slowly turns (the long story). The turn is the player's choice: there is a loyal ending and a rebel one.
- **The System is a woman** (decided October 2, 2026). She is the boss of the show, and the announcer's voice is hers. Write her as "she".
- **The season:** 100 contestants go in. Survivors become stars, and stars try to break the System: they sabotage hazards and shield weaker contestants. Your best ratings are also your biggest threat.
- **Idle progression between runs** (the developer's preferred kind of incremental): reruns earn while away and feed a sprawling Network tree of unlocks. Built: 108 nodes across five trees so far (the Network, the Backlot, the Talent Agency, Your Desk, and the resistance), some of them bought in ranks.
- **A group of three to start** (decided October 2, 2026), growing to five through the Talent Agency. One or two was considered and dropped: with one contestant there is no choice of target.
- **Dot, the producer** (decided October 2, 2026). A new showrunner's first episode is their first day: no menu, no casting call, three contestants waiting, and Dot talking them through it. She is on the showrunner's side in a harassed, cheerful way, and she is not the System. After the first episode she never appears again.
- **The season finale is a boss** (decided October 2, 2026): one of eight rules that bend the whole episode, known from the start of the season. Before every other episode the showrunner picks the night from three, and the harder ones start with viewers already watching.
- **Naming:** contestants are "contestants", never "crawlers". Sponsors and copy are invented: no real brands, and nothing from *Dungeon Crawler Carl* (whose main plot is also stars breaking a game show from inside, so keep our own spin: the producer as protagonist and the keep-them-barely-alive mechanic).

## The frame (decided September 30, 2026)

You sit at a desk in a 3D control room, watching a wall of TVs: CCTV feeds of the gauntlet rooms, a vitals monitor per contestant, a ratings monitor, a sponsor monitor, and the cards on the desk in front of you. The interface is the fiction, as in Inscryption's table. Rooms have effects, and you see them on the feeds.

Other showrunners sit at desks like yours. The production is much bigger than your slice of it: you run a handful of the 100 contestants and the rest belong to other desks. That is where encounters come from: your group meets another desk's group, or finds a straggler and wants to help, and you choose what the show does about it.

`ROADMAP.md` says how this arrives in layers.

## What the prototype tests

One question: **is landing someone at 1 HP as thrilling as it sounds?**

It has one season of five episodes, a four-room gauntlet, about 14 hazard cards, the close-call multiplier, five sponsors, a shop, and two star behaviours. It has no art, no sound, no meta-progression and no story. Things to notice while playing:

- Does "COULD DIE" on a card preview make you hesitate?
- Does the 1 HP jackpot feel great, or like arithmetic?
- Are stars turning on you interesting, or just annoying?

**Verdict (September 30, 2026):** yes. The developer played it and the core loop is fun. The phased plan from here is in `ROADMAP.md`.

## If the answer is yes: the next layers

These are the layers as first listed; `ROADMAP.md` orders them into phases and adds two that come first (the roll itself, and depth within an episode).

1. The idle Network tree between seasons (reruns, unlocks, formats, more sponsor slots).
2. Network executives as boss episodes that change the rules ("no fire this week").
3. Card mods in the shop (Inscryption-style sewing or sacrifice).
4. The System as a character with secrets, and the stars talking to the showrunner: the slow turn. Possibly two trees, the network's and the resistance's.
5. More star behaviours and contestant variety.
6. Art, sound, and the gauntlet as a watchable studio (the tower defense's 3D assets could be the "studio monitor").

## Open questions

- ~~Is an episode's core verb right?~~ Settled by the playtest: "pick a card, pick a target, watch the roll" stays. The alternatives discussed (a Balatro-style scoring puzzle, an Inscryption-style lane duel) are dropped.
- How much should a death pay? Today it's 1.5x once. Too high and killing is a strategy; too low and there's no temptation.
- ~~Should the audience tire of deaths over a season?~~ Yes: each death pays 80% of the last.
- Balance today (`tests/balance_sim.gd`, 200 seasons each). With everything unlocked: a bot that never risks a kill is renewed in 43% of seasons, one that gambles when it pays on average in 24%, one that kills on purpose in none. As a new showrunner with only the starting pool: 59%, 43% and none. So the game is gentlest at the start and unlocks add danger as well as options. Gambling wins early episodes and loses seasons, because a death costs the fame that contestant had built and raises everyone's defiance; whether that is the right trade is open. The bots play plain hits only, don't use the casting call, don't stitch and don't chase a runner. The episode targets are 40, 75, 140, 240 and 380 thousand.
- Is there enough reason to hit more than one contestant? A tester saw none. Two answers were built on October 2, 2026: the audience tires of one face (each further hit on the same contestant in a room counts 25% less, down to 40%), and the close-up (a different contestant each room whose hits count 50% more). Whether the group should also be scored as a team waits on the next playtest; see `ROADMAP.md` ("The first outside playtest").
- Is money tight enough? It was cut on October 2, 2026 to the square root of the viewers (about a quarter of what it was). The bots can't say: they barely shop.
- Is a dangerous episode a real gamble, or free viewers? The bots do better on it, but they can't be hurt by half its themes.
- Do a hit (150% of the target) and a smash (200%) mean anything in the first two episodes, where the targets are low enough that both are close to automatic?
- Is the gasp bonus the right size? It is +3% payout per 1% of kill chance survived, which pays for itself within one episode up to a two-in-three kill chance.
