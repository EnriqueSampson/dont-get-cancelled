# Design principles, and where they come from

The rules of thumb this project designs by, each with its source and what it means for Don't Get Cancelled. Principles 15-18 were added on October 4, 2026, with `DEPTH_REVIEW.md`. Read with `DESIGN.md` (what's decided) and `LOOP_REVIEW.md` (what the sims say). The checklist at the end is what a new mechanic should pass before it is built; `.claude/skills/design-review/` runs it.

## The principles

**1. Make the fun part also the correct strategy** (Mark Rosewater, "Twenty Years, Twenty Lessons", GDC 2016, lesson 13). If the winning way to play is the dull way, players will find it and play it, and blame the game.
*Here:* the pitch is risk (push them to the brink, gasp at the near miss), but in every sim the bot that never risks a kill renews the most (`LOOP_REVIEW.md`). This is the biggest thing to fix.

**2. A game is a series of interesting decisions** (Sid Meier, GDC 1989 and 2012). A decision is interesting when no option is always best, the situation changes which is, the player has enough information to choose, and the choice has consequences that last.
*Here:* `tests/loop_report.gd` measures it: how often there are two plays worth making, and how often the best only just beats the next. About 40% of contested decisions are obvious (the best is more than a third better).

**3. Input randomness supports strategy; output randomness undercuts it** (Geoff Engelstein, *GameTek*; Keith Burgun). Random things you see *before* deciding (the draw, the rooms, the casting call) give you something to plan around. Random things *after* (the roll) can make planning pointless. Mark Brown's counterpoint: tuned output randomness creates drama.
*Here:* the roll is output randomness on purpose: it is the thrill. So everything else should be input randomness the player can read and act on (telegraphed cut-ins and defiance, rooms seen before they bite), and the player should have tools to manage the roll (a second take, calling it, insurance). The agency must come *before* the roll (Peglin's aim, the target and the card), never after.

**4. Every card should have its place** (Anthony Giovannetti, "Slay the Spire: Metrics Driven Design and Balance", GDC 2019). Mega Crit tracked every card's pick rate and win rate and nudged the outliers, keeping the game single-player-safe for rare broken combos ("it's fine if it's broken sometimes, nobody else loses to it").
*Here:* the loop report's card table is our pick-rate table. Dead cards (played under 10% of the time they're in hand) and must-plays are the list to tune.

**5. Let good runs break the game** (Balatro; Slay the Spire's infinite combos; Luck be a Landlord). The reward for building well is a run that explodes past the target. A multiplicative score (chips x mult) makes builds compound.
*Here:* a season's ceiling is close to "everyone ends at 1 HP": almost nothing multiplies. Without a way to explode, there is no build worth chasing (`LOOP_REVIEW.md`, "a season that doesn't grow").

**6. Restrictions breed creativity, and small changes change everything** (Rosewater, lessons 17 and 18). One rule on a starting deck, a finale or a format remixes the whole game.
*Here:* our formats, finales, decks and themes are this. They are the cheapest variety we have; more remixes beat more cards (Dicey Dungeons' episodes).

**7. Let the player make the game personal, and own it** (Rosewater, lessons 7 and 9; Inscryption's death cards; Darkest Dungeon's quirks). People love the things that are theirs: the hero they named, the card they made.
*Here:* contestants who come back, stars, the corner that fills up. Stronger: cards made from your dead stars, contestants who remember what you did to them.

**8. Be more afraid of boring players than of challenging them** (Rosewater, lesson 16). A solved game is dead; a hard one is a goal.
*Here:* everything-unlocked seasons renew far more than new ones, and there is no difficulty ladder for an experienced player. A season the player has mastered has nowhere to go.

**9. Fun is learning** (Raph Koster, *A Theory of Fun*). A game stays fun while there is a pattern still to master; once it is mastered it is boring.
*Here:* the walk-them-down-to-1-HP arithmetic is learned in an hour (the roadmap's "the thrill turns into arithmetic"). New patterns have to keep arriving: rules that change (finales, formats), threats to read, builds to discover.

**10. Design for the feeling first** (MDA: Hunicke, LeBlanc and Zubek, 2004; Rosewater, lesson 6). Pick the aesthetics you want (challenge, discovery, fantasy, narrative) and work back to dynamics and mechanics.
*Here:* our three, in order: **the held breath** (the roll), **the slow turn** (complicity, then rebellion), and **a world that grows** (the Network, the corner, the cast).

**11. Telegraph threats** (Into the Breach; Slay the Spire's intents). A threat you can see is a puzzle; one you can't is a tax.
*Here:* cut-ins are telegraphed. Defiant acts aren't, and the first playtest called defiance confusing.

**12. Soft failure inside a run, hard failure at its end** (Inscryption's candles; Hades). One mistake shouldn't end forty minutes of play; the end of the run should still be a real threat.
*Here:* one missed target ends the season. The Desk tree's Stay of Execution softens it for experienced players; a new player gets no second chance.

**13. Your audience is good at finding problems and bad at solving them** (Rosewater, lesson 19). Take playtesters' complaints seriously and their fixes with salt.
*Here:* the first outside playtest's "no reason to target anyone but the top payer" was a real problem; the fix chosen (overexposure, the close-up) was ours.

**14. Measure, but read the numbers with care** (Giovannetti again: metrics can mislead). A bot that plays badly says nothing about a card it doesn't play.
*Here:* `balance_sim.gd`'s bots only play damage cards, so they couldn't see set-ups, heals or showstoppers. `loop_report.gd` plays every card, but it is still a bot: its numbers point at where to look, not at the answer.

**15. Depth, not complexity** (the depth-to-complexity ratio; "elegance"). Depth is how many meaningfully different choices a ruleset makes; complexity is how hard it is to learn. Get the most of the first from the least of the second; too much complexity lowers depth, because nobody masters it.
*Here:* `DEPTH_REVIEW.md` (October 4, 2026): about twenty multipliers on one number, 98 cards, 133 nodes. A lot of complexity for the depth it buys.

**16. Clarity over cool ideas** (Subset Games, Into the Breach: "We would sacrifice cool ideas for the sake of clarity every time"). Show what will *happen*; let the player decide what it's worth. A preview that computes the value of each play makes the decision for them.
*Here:* our WORTH line does exactly that. The wall should have one focal point (the stage) and only what the next decision needs.

**17. Horizontal, not vertical** (roguelite meta progression; Slay the Spire's small meta). Unlocks should add options, not power: the player's own improvement is the progression. Open a lot early; later unlocks get niche.
*Here:* our six trees lean vertical (budget, airtime, prices, jackpots), and a big tree can hide a shallow core.

**18. Decision density and length** (Balatro's 15-30 minute runs; Slay the Spire's map, where a shop is a place you choose). A run should be as long as its decisions earn, and every page between fights should hold a choice worth making.
*Here:* 25 rooms a season and up to five pages between episodes, four times a season.

## A checklist for a new mechanic

Before building it, answer in the roadmap entry:

1. **What feeling is it for?** The held breath, the slow turn, or a world that grows. If none, why build it?
2. **What decision does it add,** and is there a situation where each option is the right one?
3. **Is the randomness before or after the choice?** If after, what can the player do about it beforehand?
4. **Does it make the fun strategy more correct,** or the safe one? (Run `balance_sim.gd` and `loop_report.gd` before and after; compare risk caps.)
5. **Can it compound?** Does it get better the more of the build you have?
6. **Can the player see it coming,** on the monitor that matters, in a few words?
7. **What does a new showrunner see,** and what does a veteran?
8. **Is it data?** A card, a rule, a sponsor, a node: content in `content.gd` or `network.gd`, not a special case.
9. **What does it cost the screen?** Every mark on a monitor competes with the others (playtest question 1 in the roadmap).
10. **Does it add depth or only complexity?** A new multiplier on the same number usually adds only complexity (15).
11. **Does the screen show the outcome or the answer?** Show what will happen, not what it's worth (16).
12. **Is it horizontal?** An unlock should add an option, not power (17).
13. **Does it add a page, or a wait?** Every page between fights must hold a choice (18).

## Sources and tools

**Talks** (GDC Vault; most are free):

- Mark Rosewater, "Magic: the Gathering: Twenty Years, Twenty Lessons Learned" (GDC 2016).
- Sid Meier, "Interesting Decisions" (GDC 2012).
- Anthony Giovannetti, "Slay the Spire: Metrics Driven Design and Balance" (GDC 2019).
- Matthew Davis, "Into the Breach Design Postmortem" (GDC 2019).
- Tyler Sigman's Darkest Dungeon postmortem (GDC): the stress and affliction system.
- Daniel Mullins on Inscryption's origin in the game jam "Sacrifices Must Be Made" (interviews; Game Developer, 2021).
- LocalThunk on Balatro (interviews: PC Gamer, TouchArcade, Rogueliker; the Reddit AMA naming Luck be a Landlord as the main inspiration).

**Books:**

- Jesse Schell, *The Art of Game Design: A Book of Lenses* (and its deck of lens cards, good for running a design review).
- Raph Koster, *A Theory of Fun for Game Design*.
- Geoff Engelstein, *GameTek*, and Engelstein and Shalev, *Building Blocks of Tabletop Game Design* (an encyclopedia of mechanisms).
- Elias, Garfield and Gutschera, *Characteristics of Games* (luck, skill, and how games are shaped).
- Adams and Dormans, *Game Mechanics: Advanced Game Design* (economies as flows; the Machinations notation).
- Salen and Zimmerman, *Rules of Play*.

**Tools:**

- **Our own sims.** `tests/balance_sim.gd` (fast, three simple bots) and `tests/loop_report.gd` (slower, a bot that plays every card, with card, choice, viewer-source and variety reports). Run both before and after a balance change.
- **Machinations** (machinations.io): a visual tool for simulating game economies, good for the money, defiance and trust loops before they are code.
- **MCP servers and Claude skills.** There is no game-design connector in the MCP registry (October 2026), and the account has no design skills. Public skill marketplaces list a few generic game-design skills (GDD templates, "balancing", "player psychology"); none is specific to deckbuilders, and they would need vetting. A skill of our own, built from this file, is more useful: `.claude/skills/design-review/` runs the checklist above against a proposed change, and runs the sims before and after. The Godot AI and Blender MCPs in `.mcp.json` are the ones that matter for building.
- **Reference notes:** `BALATRO.md`, `SLAY_THE_SPIRE.md`, `SLAY_THE_SPIRE_2.md`, `INSCRYPTION.md`, `OTHER_GAMES.md`, and `IDEAS.md` for what we take and what is parked.
