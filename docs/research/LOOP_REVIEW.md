# The core loop, reviewed (October 3, 2026)

What the sims say about how an episode and a season play, what that means against the principles in `PRINCIPLES.md`, and what to try. Written to start the next phase of work; the roadmap's "The core loop pass" turns it into a plan.

## How it was tested

Two sims, on the build as of October 3, 2026 (after rooms you find on the night, five rooms an episode, starting decks and the writers' pitch).

- **`tests/balance_sim.gd`** (existing): three simple bots, 120 seasons each. They only ever play cards that roll damage (plus Guilt Trip and Laugh Track), so they can't see set-ups, heals, room cards or showstoppers.
- **`tests/loop_report.gd`** (new): a bot that plays every card. At each decision it tries each play in hand on six copies of the episode (fresh dice, the same for every play), finishes the room on each copy with a greedy player, and takes the play that ends best on average, counting the damage still coming (bleeding, rooms that hurt on the way in, a cut-in) and what a death costs in later episodes. It can be told the most kill chance it will take on a play (`risk=`). It buys like a learner: cards it has found worth more than its deck's middle card, and it cuts its worst. 40 seasons a run, about 4 seconds a season. It is a far stronger player than the old bots, so its numbers are closer to what a good person would see, but it is still a bot.

## What the numbers say

**Renewals** (seasons renewed; a new showrunner with the house deck unless it says otherwise):

| Player | Renewed |
|---|---|
| Old cautious bot (never risks a kill) | 27 of 120 (22%) |
| Old gambler (takes risks that pay on average) | 13 of 120 (11%) |
| New bot, never risks a kill | 19 of 40 (48%) |
| New bot, takes up to a 35% kill chance | 17 of 40 (43%) |
| New bot, takes any risk that pays on average | 8 of 40 (20%) |
| New bot, 35%, with the writers' pitch | 16 of 40 (40%) |
| New bot, 35%, always the risky route | 11 of 40 (28%) |
| New bot, 35%, everything unlocked (five chairs) | 16 of 40 (40%) |

Forty seasons is a small sample: a difference of three or four renewals between two runs is within the noise, so read 19 against 17 as "about the same" and 19 against 8 as a real difference.

**Starting decks** (new bot, 35%, new showrunner): The Slow Burn 19, house 17, Crowd Work 12, High Rollers 11, Wet & Wired 9, The Surgeon's Kit 6 (of 40).

**A season's shape** (new bot, 35%, house deck): the median episode draws **3.5x, 2.6x, 2.9x, 2.5x and 1.3x** its target. With everything unlocked: 2.7x, 2.4x, 2.0x, 1.9x, 1.7x.

**Where the viewers come from** (new bot, 35%): the 1 HP jackpot 48%, alive above 1 HP 27%, gasps 20%, deaths 3%, bonuses 2%. The bot that never risks a kill gets 2% from gasps, and renews the most.

**Choices:** in 79% of decisions there are two or more plays worth making. Of those, the best beats the next best by under 5% in 19%, by 5-15% in 17%, by 15-35% in 24%, and by more than 35% (an obvious choice) in 39%. Only 6% of the plays it makes carry any chance of a kill (12% with no cap on risk).

**Variety:** two seasons' final decks share **80%** of their distinct cards (house deck, new showrunner), 80-89% for every starting deck, and 57% with everything unlocked.

**Cards** (new bot, everything unlocked; play rate = how often it was played when it was in hand):

- **Starters dominate the draws.** Pit of Mild Regret, Precision Laser, Swinging Blade, Bandage Drone, Flame Jet and Paper Cut Storm were each in hand for 650-1,100 decisions over 40 seasons. Most cards bought along the way were in hand fewer than 30 times. **A card you buy is a card you rarely see.**
- **Heals are the strongest cards in the game** by what they lead to: Medic Intern, Second Wind, Group Hug, Adrenaline Shot and Bandage Drone have the biggest edge (85,000-260,000 viewers a play over carrying on without them). Hurt, heal, hurt again is the strongest line, because HP is the fuel.
- **Guilt Trip** is the best set-up (played 60% of the time it's in hand).
- **Dead cards** (in hand often, played under 10%): Flame Jet (9%), Paper Cut Storm (14%, though it is in the starting deck), Collapsing Ceiling (4%), Confetti Cannon (6%), Encore (3%), Hush Money (6%), Sudden Death Round (6%); never played: Pep Talk, Spa Day, Leech Tank, Broken Glass Floor, Loaded Dice. Hits on everyone lose to single hits now that the close-up and overexposure reward picking one target per hit.
- **Set-up decks underperform:** Wet & Wired plays 30% set-ups and renews 9 of 40; The Surgeon's Kit (all exact damage) renews 6, the lowest, because exact damage is safe but small.

## What it means

### 1. Caution is still the winning strategy (principle 1)

Every way of measuring it agrees: the player who never risks a kill renews the most, and risk taken "when it pays on average" halves the renewal rate. The gasp is optional (2% of the winning bot's viewers). The roadmap's first problem from September ("the safest path is also the best one") is still the biggest one.

Why, from the rules:

- **A season is passed or failed against a threshold,** so what matters is the chance of clearing it, not the average. A gamble that pays more on average but sometimes kills someone lowers the chance of clearing, and a death keeps costing: the contestant's future episodes, their fame, the group's defiance, shock fatigue.
- **The jackpot is reachable without risk.** Exact-damage cards walk anyone to 1 HP, and 1 HP is half of all viewers.
- **There is no second chance.** One bad episode ends a season, so there is no room to gamble from.

### 2. A season doesn't grow, and the good runs don't explode (principle 5)

Early episodes draw three times their target; the finale draws barely more than it. Nothing in a season compounds much (fame is +20% an episode, sponsors are flat bonuses), and an episode's ceiling is still about "everyone ends at 1 HP". So early hits and smashes are free, the finale decides the season, and there is no moment when a build takes off, which is the best moment in Balatro and Slay the Spire.

Everything unlocked doesn't renew more than a new showrunner (40% against 43%). Unlocks add options, not power, which is healthy (Slay the Spire's unlocks work the same way). But there is nothing beyond the unlocks for a veteran: no difficulty ladder (principle 8).

### 3. The cards you buy don't get played, and seasons look alike (principles 2, 6, 7)

A thirteen-card starting deck that two or three bought cards join is mostly starters, so the shop's choices barely change what you do. The shop leans toward the kinds already in your deck, which makes the same starting deck end up the same deck (80-89% the same cards). The writers' pitch adds a free card after every episode and makes things slightly worse (40% against 43%), because more cards means seeing your best ones less. In Slay the Spire the free pick works because decks are small, removal is common and skipping is often right.

### 4. Some families don't work yet

Hits on everyone, set-ups without a payoff in the deck (Sprinkler Test in a house deck), and defiance cards are rarely worth playing. Exact damage is safe and too small to win with on its own. Heals are the best thing in the game, and a new player wouldn't guess that.

### 5. What is fine

Decisions are mostly real: four in five have more than one good play, and a third of those are close. The 1 HP jackpot is the biggest source of viewers, as the pitch says it should be. Deaths are rare in good play. Variety rises a lot with unlocks.

## Fundamentals the game doesn't have yet

Things most games in the genre have, which we don't:

1. **A difficulty ladder** for players who have won (Slay the Spire's ascension, Balatro's stakes, Monster Train's covenants, Hades' heat, Inscryption's challenges).
2. **One-shot tools** outside the deck (potions, tarots, Inscryption's items, Buckshot Roulette's), the usual answer to output randomness.
3. **Something that multiplies** (chips x mult, strength, scaling relics), so builds compound.
4. **Soft failure** (Inscryption's candles), so one bad episode isn't the end of forty minutes.
5. **Telegraphed threats** for defiance (intents), as the cut-in already is.
6. **A run history** saved on the player's machine: each season's deck, picks, skips, deaths and viewers, so a playtest can be read afterwards (Slay the Spire's run histories fed its balance).
7. **Build-arounds** that make a kind of card worth collecting (Inscryption's totems, Slay the Spire's character cards).

## What to try, ranked

Each is small enough to build and measure on its own. Numbers are starting points for the sims.

**A. Make risk the right call (for problem 1).**

1. **A nail-biter pays, a clean landing doesn't pay as much.** 1 HP pays x10 only if the hit that put them there could have killed them; reaching 1 HP with no risk pays x6. Exact damage stays useful for set-ups and safety, but the jackpot needs the held breath. One rule in `Content.close_call_multiplier`; the WORTH line shows it.
2. **A close call makes a legend.** Surviving a hit with a 30% or more chance of killing gives that contestant +10% to their hits for the rest of the season (a "legend" mark). Risk becomes an investment, not a one-off bonus.
3. **The network gives a warning.** The first missed target of a season is a warning, not a cancellation (two candles). The Stay of Execution nodes then add more. A missed target could still cost something: a sponsor walks, or the next target rises.
4. **Insurance you choose** (see C): a one-shot second take on a roll.

**B. Give a season an engine (for problem 2).**

5. **Hype, a multiplier you build.** A second number beside the viewers that multiplies the episode: set-ups landed, close calls survived, different contestants hit in a room (a streak) each add to it. Chips x mult, ours: spectacle x hype. The combos taken out on October 3 come back as hype rather than as a bonus on a hit.
6. **Sponsors that grow.** A few sponsors with a counter that climbs across the season (+2% viewers for every contestant ever left at 1 HP this season). Balatro's scaling jokers.
7. **Stars get tougher.** Each episode survived adds 2 to a contestant's maximum health, so a star is more fuel, not less, and keeping one is worth it.
8. **Steeper late targets, gentler early ones,** once the engine exists, so the season's shape follows it.

**C. Make cards matter (for problem 3).**

9. **A smaller starting deck** (nine or ten) without the dead starters (Flame Jet and Paper Cut Storm out of the house deck), so what you buy is drawn.
10. **The pitch as an upgrade, not another card:** take a card, punch up a card in the deck (+1 damage, or a sigil-like keyword), or skip and cut a card. Inscryption's campfire as a push-your-luck version: each further punch-up risks losing the card.
11. **Production tools:** three slots of one-shot tools for the showrunner, bought in the shop or won with a smash: a second take (reroll the last roll), a commercial break (end the room and keep the airtime for the next), a rewrite (swap a card in hand), a stunt double (the next hit on someone can't kill them).
12. **Two departments a season** (Monster Train's clans): pick two kinds of card at the start, and the shop and pitch draw from them and from the common cards. Seasons differ by pairing, not only by deck.
13. **Department banners** (Inscryption's totems): a season-long rule for every card of one kind (every water card also chills; every bleeding card also spotlights).

**D. Fix the families (for problem 4).**

14. **Hits on everyone** at one airtime less, or exempt from overexposure.
15. **Set-ups that pay once** (the October 3 note): a set-up from the hand is used up by its payoff, and a named **recipe** of two cards can be stitched into a showstopper (Vampire Survivors' evolutions).
16. **Defiance with intents and an upside:** a contestant shows what they'll do next room ("eyeing the exit"); at the top of the ladder a coin flip gives either an act against you or a **virtue** (a showstopping performance: their hits count double this room). Darkest Dungeon.

**E. The long game (for fundamentals 1 and 6).**

17. **The sweeps ladder:** after a renewal, switch on a hardship for more royalties (fewer airtime, crueller finales, no warning, a rival desk that cuts in every episode). Twenty steps.
18. **A season log:** each finished season written to `user://history/` (deck, picks, skips, deaths, viewers per episode), and a page on the Network that lists them. The developer's playtests become data.

**Parked, for later phases:** a ratings war against a rival desk on one shared meter (Inscryption's scales); stars who bring their own cards (Cobalt Core); dead stars who come back as cards made from them (Inscryption's death cards); Wendell, Dana and the System commenting on exactly what happened last season (Hades).

## Re-running this

```sh
godot --headless --path . --script res://tests/loop_report.gd -- 40 fresh risk=0       # and risk=0.35, risk=1
godot --headless --path . --script res://tests/loop_report.gd -- 40 fresh risk=0.35 wired   # a starting deck
godot --headless --path . --script res://tests/loop_report.gd -- 40 risk=0.35            # everything unlocked
```

Four runs in parallel take about three minutes on a four-core machine. A balance change should be measured with both sims, before and after; the design-review skill (`.claude/skills/design-review/`) says what to read in them.
