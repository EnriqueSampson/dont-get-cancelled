# Design notes

**Updated:** October 3, 2026

The rules of thumb we design by, and notes on the games we borrow from, are in `research/` (`PRINCIPLES.md`, `INSCRYPTION.md`, `OTHER_GAMES.md`, `BALATRO.md`, `SLAY_THE_SPIRE.md`); the latest review of the core loop is `research/LOOP_REVIEW.md`.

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
- **Idle progression between runs** (the developer's preferred kind of incremental): reruns earn while away and feed a sprawling Network tree of unlocks. Built: 122 nodes across six trees so far (the Network, the Backlot, the Talent Agency, the Writers' Room, Your Desk, and the resistance), some of them bought in ranks.
- **A group of three to start** (decided October 2, 2026), growing to five through the Talent Agency. One or two was considered and dropped: with one contestant there is no choice of target.
- **Dot, the producer** (decided October 2, 2026). A new showrunner's first episode is their first day: no menu, no casting call, three contestants waiting, and Dot talking them through it. She is on the showrunner's side in a harassed, cheerful way, and she is not the System. After the first episode she never appears again.
- **The season finale is a boss** (decided October 2, 2026): one of eight rules that bend the whole episode, known from the start of the season. Before every other episode the showrunner picks the night from three, and the harder ones start with viewers already watching.
- **The art direction** (decided October 3, 2026): two worlds and a cost. **Backstage** is an evil game show's control room, dark and gloomy, full of old CRT sets: grain, vignettes, scanlines, tearing. **The show** on those sets is bright and pops like a Japanese variety show: fantastical, funny, cartoonish and outlandish, with sunbursts, halftone dots, speed lines and hard cuts. **The cost** is never hidden: the contestants are scared and dying, and the showrunner is why, so backstage feels it (the room's edges pulse red while a lethal roll is held, and a death drains the colour from the room and tears the monitors). The more the show pops, the worse the room should feel. Shaders and where to get them: `docs/research/SHADERS.md`.
- **Naming:** contestants are "contestants", never "crawlers". Sponsors and copy are invented: no real brands, and nothing from *Dungeon Crawler Carl* (whose main plot is also stars breaking a game show from inside, so keep our own spin: the producer as protagonist and the keep-them-barely-alive mechanic).

## Proposed: the One-Man Show (October 3, 2026)

The developer's idea, after the core loop pass: the wall had become visually messy, so drop the group and make the game about **one contestant**, a protagonist with a name and a story. The show still has a hundred contestants and every desk runs one; ours is the same man every season, because when he dies the network makes another. He starts to realise it, and asks for our help. The aim: more personality, less clutter, a contestant you care about, and a story that grows as you play (Hades: death moves the story on).

What it keeps: the hook (push him to the brink, ideally 1 HP), the cards, the roll, the shop, the season and its targets. What it adds, from the conversation that shaped it:

- **Meters to balance.** His body (health, the 1 HP jackpot) and his nerve (frights take it; at 0 he panics). The edge of each pays, and they multiply.
- **A will of his own,** to read and to manipulate: each room he means to do something, shown before it happens; cards change his mind; how far he trusts you decides what he wants.
- **Clones and memories.** Death ends the episode, not the man. Each clone remembers a little more, and what he remembers opens parts of the game (the example: he finds the back office, and that's how stitching is unlocked).
- **Talking to him,** early on, between rooms, with the audience listening: multiple-choice conversations that move his trust, his nerve and the story.
- **The two desks beside yours:** Wendell (Desk 02), on the contestants' side, and Dana (Desk 05), all business.
- Later, if it works: branching paths in the gauntlet that he learns across runs (Zelda, Hades), and rooms shared with another desk's contestant on one meter (a duel).

It is built as a prototype format beside the standard season, so the two can be played against each other. The question: **is one man as fun as a group, more, or less?** `ROADMAP.md` has what was built and what to look for; `ONE_MAN_SHOW.md` has what comes next (quirks, his breaking point) and the decisions made since.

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
- **Should caution win?** (October 3, 2026, `research/LOOP_REVIEW.md`.) A bot that plays every card renews 48% of a new showrunner's seasons if it never risks a kill, 43% if it takes up to a 35% chance, and 20% if it takes every risk that pays on average; the old simple bots agree (22% cautious, 11% gambling). The pitch is the held breath, so the answer should be no. The review's first proposal is a jackpot that pays most after a hit that could have killed.
- **Should a season grow?** Early episodes draw three times their target and the finale barely more than it: nothing multiplies. The review proposes hype, a multiplier built during an episode.
- Is there enough reason to hit more than one contestant? A tester saw none. Two answers were built on October 2, 2026: the audience tires of one face (each further hit on the same contestant in a room counts 25% less, down to 40%), and the close-up (a different contestant each room whose hits count 50% more). Whether the group should also be scored as a team waits on the next playtest; see `ROADMAP.md` ("The first outside playtest").
- ~~Is money tight enough?~~ The developer says yes (October 2, 2026), after it was cut to the square root of the viewers.
- Is a dangerous episode a real gamble now that it has two themes? The developer found one theme easy.
- Do a hit (150% of the target) and a smash (200%) mean anything in the first two episodes, where the targets are low enough that both are close to automatic?
- Is the gasp bonus the right size? It is +3% payout per 1% of kill chance survived, which pays for itself within one episode up to a two-in-three kill chance.
