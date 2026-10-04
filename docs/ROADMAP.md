# Roadmap

**Updated:** October 4, 2026

## The subtraction pass (October 4, 2026, on `one-man-show`)

The seven steps recommended in `research/DEPTH_REVIEW.md`, for both shows. The developer's worries were that both shows are surface level, the screens cluttered, the tree doubtful, the shop too often and the runs too long. The review's diagnosis: the game solved itself on screen, its depth was multipliers rather than tensions, and nothing pushed back. Each step is its own commit.

1. **Previews show outcomes, not worth.** Pointing a card at someone says what it takes, what it leaves them at, and the kill chance (TAKES 3-7 · LEFT AT 4-8 · 20% KILL CHANCE), never what it's worth in viewers. The player values it.
2. **The multipliers that just happen are retired:** fame's bonus, the close-up, the audience's favourite, overexposure, and the perks, sponsors, orders and themes that only multiplied (`Content.RETIRED`). A hit counts its spotlight and its legend, nothing else. The multipliers the player builds stay: the buzz, legends, his nerve edge.
3. **One page between episodes.** The ratings, the writers' pitch, anything backstage, the casting call and the storyboard are one page with one START at the foot (`ResultsOverlay._compose()`). **The shop is a shop night:** one of each week's three ideas on the storyboard carries a green note, and the studio shop is on the page only after that episode (or after A SMASH, which now opens it whatever the night). Budget keeps until then. The pitch is still every episode: it's the steady drip.
4. **Four episodes of four rooms** (16 rooms, from 25), and the season's log now records how long each episode and each page took to play (`Season.clock()`; the history's summary has `minutes`), so the next playtest says how long a season really is. Backstage comes up once, before the third episode. Targets recalibrated (below).
5. **Rooms that act.** Every room after the first has a threat (`"threat"` in `Content.ROOMS`): THE PENDULUM, 3 to whoever is healthiest; THE WAVE, 1 to everyone; SOMETHING IN THE DARK, 3 to someone it names as you walk in; THE PYRO, 1 to everyone as you wrap. It comes up on the programme monitor as the group walks in, stays on its victim's monitor, and lands as they leave, like a hit: it pays, and it can kill. The puzzle is Into the Breach's: someone just above the threat is someone it lands at 1 HP, and someone at it is someone you have to heal or give up. **In the One-Man Show the rooms go for his nerve**, not his body: as damage they killed him walking between rooms and made his early episodes free.
6. **A smaller, horizontal tree:** 59 nodes, from 133. The trees open more kinds of thing (cards, rooms, sponsors, formats, starting decks, open calls, props, chairs), in bigger packs, mostly one step from each root. **What made every season easier moved to the sweeps ladder:** each level cleared earns a reward for good (petty cash, the Blue Pencil, a trade discount, healthier newcomers, a third ad slot, craft services, the money shot, better lawyers, a bigger opening hand, a stay of execution). The ladder is now where the game gets easier, by getting harder first. Old saves keep what was merged and get their royalties back for the rest (`Network.MERGED`, `Network.REFUNDED`). The perk code for the removed nodes is left in `Season`, unused, for whatever earns it next.
7. **The wall:** a contestant's monitor is their face, name and health (one number) and one line: the most urgent thing coming for them (the room's threat, a cut-in that could kill, what a grudge will do next room, a run for it). What they'd pay, the next multiplier, their perk and every other status are on the tooltip, which the control room shows under the wall. The ratings monitor is the viewers against the target, the buzz, and how far to the next name. His show's side monitors are a title and a line each.

**Measured** (planner = `loop_report.gd`, a new profile, 30-40 seasons; "before" is the build before the pass, five episodes of five rooms):

| Renewed | Never risks a kill | Up to 35% risk |
|---|---|---|
| The group, before (40 seasons) | 22 of 40 (55%) | 29 of 40 (73%) |
| **The group, after (30 seasons)** | **10 of 30 (33%)** | **13 of 30 (43%)** |
| His show, before (40 seasons) | 22 of 40 (55%) | 25 of 40 (63%) |
| **His show, after (30 seasons)** | **18 of 30 (60%)** | **18 of 30 (60%)** |

| | The group, before | The group, after | His show, after |
|---|---|---|---|
| Deaths an episode (risk-taker) | 0.47 | 0.69 | 0.13 |
| Viewers from contestants at 1 HP (cautious / risk-taker) | 23% / 18% | 9% / 6% | 24% / 15% |
| Obvious choices (best beats next by >35%) | 34% / 41% | 36% / 40% | 38% / 41% |

- **Risk still pays in the group** (13 to 10), and ties in his show (18 each). The targets were set over two rounds of sims: episodes 1-4 at 120k, 150k, 215k and 200k (before the finale's rule and the group-size scale), and his show at 0.55 of those (from 0.45 on five episodes).
- **The group game is now hard,** harder than before the pass: a third to under half the seasons renew, and the cautious bot's finale is a cliff (median 0.9x). Shorter episodes earn less, and room threats add deaths. A person may read threats better than the bot (it plans for the threat it can see, but not for the room after), so this is the first thing to watch in a playtest; if it's confirmed, the finale's target is the lever.
- **The concern: 1 HP is a smaller share of the viewers** in the group (6-9%, from about 20%). Threats take people to 1 HP *safely* (no scare, so no full jackpot), and the bot doesn't use them to set up a scare first. That's the pitch's moment getting rarer, and it needs a decision: let a threat that lands someone at 1 HP count as a scare (a near thing on live TV), or leave it and see whether people play the threats better than the bot does.
- **Obvious choices are unchanged** (about four in ten contested decisions). The bot reads outcomes, not the screen, so step 1 (no worth on screen) can't move this number; only a person can say whether the decision now feels like theirs.
- **The decks are no more alike than before** (58-70% shared, as before): the shop opening less often hasn't narrowed the decks the bot ends with.

**What the sims can't say,** and what playtesting should: whether a decision feels like yours without the worth on screen; whether one page reads as calm or as long; whether a shop night is a choice or a chore; whether a threat on a monitor is read before the card is played; whether a season now takes 20-30 minutes; and whether the one line on a monitor is the right line.

**Not checked:** the screenshots (`tests/ui_shots.gd`) render blank in this session (the display is a remote-desktop one), so nothing here has been looked at on screen. The rules (894 checks), the smoke test (303) and `ui_fuzz.gd -- 20 7` pass.

## Version 0.4.0 (October 4, 2026)

Everything since 0.3.0, packaged from the branch `one-man-show`, with **both shows in one build** for playtesters to compare:

- **The standard season:** risk that pays (the scare jackpot, legends, a warning), the buzz, departments and banners, the sweeps ladder, the season log, production tools, defiance you can see coming, crowd shots, and hazards on the stage.
- **The One-Man Show:** his wall, his file, his first day, quirks and his breaking point, his will, his wardrobe and his story.

A new save asks WHICH SHOW?, and each show teaches itself the first time it's played. The players' README asks the question the build is for: which show would you rather keep playing?

Checked before packaging: 940 rule checks, 309 smoke checks, `ui_fuzz.gd -- 30 1`, and the Mac build starting headless with no errors. Nobody has played it yet in a window.

## Both games: production tools, defiance you can see coming, early episodes that matter, and crowd shots (October 4, 2026, on `one-man-show`)

Three of the loop review's "what to do next" (`research/LOOP_REVIEW.md`), for both games.

- **Production tools** (the review's C11, the fundamental the pass never built; principle 3: tools to manage the roll).
  - A season holds a **kit** of up to three one-use cards (`Season.kit`, `Content.KIT_SIZE`). They aren't in the deck: every tool in the kit is dealt into the first hand of every episode until it's played, and played, it's gone.
  - Four for both games:
    - **The Stunt Double:** the next hit that would kill them leaves them at 1 HP.
    - **Commercial Break:** ends the room and carries its unspent airtime into the next.
    - **The Rewrite:** a fresh hand.
    - **The Applause Sign:** buzz +15%.
  - One each: **A Quiet Word** for the group (defiance -3) and **Smelling Salts** for him (+4 nerve).
  - The shop sells one a visit (a TOOL tile, saying how full the kit is), and **A SMASH puts one in the kit**.
  - The cards are grey with ⚙, and the handbook explains them.
- **Defiance you can see coming** (the review's D16; principle 11: a threat you can see is a puzzle).
  - A defiant contestant now decides as each room opens whether they'll act on the way into the next one, and what. Their monitor says it: NEXT ROOM: SABOTAGE A CARD, or QUIET FOR NOW, and the tooltip explains.
  - Bring their defiance below the threshold before you leave the room (a heal, Pep Talk, Group Hug, A Quiet Word) and they think better of it.
  - The odds of acting are as before; only when you learn the act has moved.
- **Early episodes that matter** (the review's "something at stake early"): A HIT now also starts next week's buzz 5% higher, and A SMASH 10%. The first two episodes are easy to beat; now beating them by a lot feeds the engine.
- **Hits on everyone are crowd shots** (the review's D14; the family that didn't work). A card that hits everyone no longer counts toward overexposure and isn't cut by it: the audience sees a crowd, not one face. Flame Jet costs 1 airtime, not 2.
- **Near misses pay half as much again in the One-Man Show** (`Solo.GASP_SCALE`, 1.5). With tools and the rest in, the planner found caution winning in his show: a death ends his episode, and his nerve gives a jackpot that can't kill him. x2 was too much: the bot chased the bigger gasps into more deaths.

**Measured** (planner = `loop_report.gd`, 40 seasons, a new profile; "before" is the core loop pass's step 4 for the group, and his show as it stood after his story):

| | Never risks a kill | Up to 35% risk |
|---|---|---|
| The group, before | 18 | 23 |
| The group, with tools and early stakes | 23 | 27 |
| **The group, with crowd shots too** | **22** | **29** |
| The One-Man Show, with tools and early stakes | 22 | 16 |
| His show with gasps x2 | 22 | 17 |
| **His show with gasps x1.5** | **22** | **25** |

- **Risk is the right call in both games again,** and by more in the group than ever (29 to 22). The group's risk-taker's finale draws 2.3x its target.
- **Flame Jet is played 13% of the time it's in hand,** up from 4%. Hits on everyone are back to being an option, if a modest one.
- **What the sims can't say:** whether a defiant contestant's plan reads at a glance, whether players use tools or hoard them, and whether the warmer buzz after an early smash is noticed.

**Tried and left out: weaker heals.** The review found heals the strongest cards, so Bandage Drone (a starter) was tried smaller and dearer, with the planner, 40 seasons each:

| Bandage Drone | Never risks a kill | Up to 35% risk |
|---|---|---|
| As it is (heal 3-6, 1 airtime) | 22 | 29 |
| Heal 2-4 | 30 | 21 |
| 2 airtime | 24 | 25 |

Both took the risk-taker's lead away. A heal is the cushion that makes a gamble survivable, so weaker heals punish the gambler most. Bandage Drone stays as it is; if heals need reining in, it should be in a way that leaves the cushion (a heal that can't take someone above half, say).

## The One-Man Show: his will, his look, and his story (October 4, 2026, on `one-man-show`)

Step 4 of `ONE_MAN_SHOW.md`'s order, overnight.

- **His will, more of it and harder to read.**
  - **Five new intents:** hiding (blocks the next hit), wanting a deal (be kind and everything he earns after counts double), and three a room gives him: praying in the Chapel, raiding the fridge in the Studio Kitchen, waving to the Viewing Gallery.
  - **Hunches:** at trust -1 or lower you can't read him. His monitor shows two things he might mean, one of them true, and he only mutters.
  - **Changes of mind:** a fright that doesn't break him changes his mind one time in five, unless a card has made it up for him.
- **His look.** Thirteen pieces over the default (`Solo.WARDROBE`), from three places:
  - **The story:** remembering the vat gives a lab coat, the back office a lanyard, your voice a headset, the number wristbands, outside a hi-vis jacket.
  - **The shop:** in his seasons it offers one piece a visit (cap, sunglasses, cardigan, bow tie, striped shirt, top hat).
  - **The Network:** a new Backlot node, The Costume Department (50, after Finishing School), gives a suit and chef's whites.

  You dress him from his file; at trust -2 or lower he won't change for you. His file says what he's wearing.
- **His story** goes on past "outside", in four new talks:
  - **Wendell's note** in the back office.
  - **The woman at Desk 05** (after three deaths).
  - **The car park**, after he's been outside. It gives THE PLAN.
  - **The power**, which gives THE SWITCH.
- **It can end two ways** (`Solo.ENDINGS`):
  - **He gets out.** With THE SWITCH, in a finale, on the way to the last room he goes for the power. Leave him unhurt in that room and the vat goes dark, he's gone, and the finale is lost.
  - **The network discontinues him.** Sell him out three times: REPORT IT, REPORT WENDELL, TELL THE NETWORK. Each pays, and Dana approves.

  Either way the next season the network casts someone new (Theo Vance, 48; Rudy Okafor, 49; Mal Ferris, 50; then just numbers), who remembers nothing. The profile keeps how each story ended (`Profile.solo_endings`).
- **Wendell and Dana between seasons:** seven notes on the Network, keyed to his story (`Story.BEATS`, new conditions `solo_memory`, `solo_deaths`, `solo_seasons`, `solo_betrayals`, `solo_ending`): the tank, one contestant, the back office, good instinct, the switch, and the two endings.
- **A campaign** (`loop_report.gd -- 40 fresh oneman carry risk=0.35`): 14 of 40 renewed. All four named contestants got out ("free"), about ten seasons each. Letting him go costs that finale, which is part of why renewals are lower than in a fresh run.
- **Tests:** 926 rule checks, 309 smoke checks, fuzz.

## The One-Man Show: his wall, his file, and his first day (October 4, 2026, on `one-man-show`)

Steps 2 and 3 of `ONE_MAN_SHOW.md`'s order, built overnight while the developer slept.

- **His wall** (the layout the developer picked, mockup B). A season of his puts up a wall of its own in the control room, built the first time it's needed:
  - **Left:** his set, with the ratings over his monitor.
  - **Middle:** the show, much bigger than the group's programme monitor.
  - **Right:** next door, with the room ahead and the rest of the night, and the sponsors and the System under it.
  - **Above:** an LED ticker of the night's numbers and what Wendell and Dana say about him.

  The panels are the same ones the group's wall uses, borrowed and given back (`Monitor.hold`), so a standard season puts every panel back where it was. The flat screen keeps the earlier one-man layout (his monitor and four notes).
- **His file.** Click him on either screen, or his set in the control room. It's a manila spread in a typewriter face (Special Elite, Apache 2.0):
  - **The left page:** his face, what he wears, his record, and his three meters with what each level means and his odds of rising.
  - **The right page:** his quirks, stamped JUST IN until the file has been opened, and what he remembers.

  His monitor says "CLICK HIM FOR HIS FILE · 1 NEW" when something's new. Esc puts it back.
- **Two first days.** A new save asks WHICH SHOW? (a page of the title menu), and each show teaches itself the first time it's made, from the new save or later from the Network:
  - **Dot's first day** for the standard season, as before.
  - **His**, with Dot again, in eleven steps on his wall: the two meters, a hit and a fright, his will, trust, the room ahead, his breaking point, his file (`Tutor.SOLO_STEPS`).

  Each has its own "seen" flag, and a first day left halfway starts again from the top.
- **Group leftovers out of his seasons:** five sponsors that need a group (Megaphone, Riot Gear, Good Cop, Pay-Per-View, The Daily Gawp) and the demands "hurt everyone" and "no mutiny". His bib says 47.
- **Tests:** 902 rule checks, 309 smoke checks (his wall going up and coming down, his file, the choice of show, his whole first day), fuzz. Shots: `*_oneman_wall.png`, `*_oneman_file.png`, `*_oneman_first_day.png`, `title_show.png`.

## The One-Man Show: quirks and his breaking point (October 4, 2026, on `one-man-show`)

Step 1 of `ONE_MAN_SHOW.md`'s order, with the developer's answers built in.

- **Quirks.** Twelve to start (`Solo.QUIRKS`), earned from what happens to him, never rolled or bought. Eight are bad, four good:
  - Bad: Afraid of the Dark, Flinches, Resentful, Glass Jaw, Butterfingers, Showboat, and two funny ones from the developer. **Mute** (no lines on stage, no talks) comes from cutting his mic three times in a season. **Return to Monkey** comes from breaking at 3 HP or less: he goes hunched over like a gorilla, and now and then eats a banana (+3 HP) and leaves you a **Banana Peel** (1 damage, 3 spectacle).
  - Good: Daredevil, Thick Skin, Old Hand, Trusts the Ceiling.
  - Some are earned by counting over a season or a career (`Solo.QUIRK_COUNTS`); some in the moment, with a 1-in-3 chance after a break or a rise.
  - He holds three of each kind; a new one pushes out the oldest. There's no locking.
  - He keeps them all through a season he survives. When he dies, at least one goes, and bad ones are stickier (each good one goes with 50%, each bad one 25%). A big killing hit leaves Glass Jaw.
  - A bad one can be taken away on the Network between seasons for royalties, 40 and then 20 more each time.
  - They show on the monitor beside his, on the results page as they come (NEW QUIRK, and "gone with the old body" after a death), and on the Network under the One-Man Show.
- **The breaking point** replaces the panic. When a fright takes the last of his nerve he rises 25% of the time, +5% per point of trust, with quirks moving it. Otherwise he breaks as before.
  - Rising is one of four: he stands his ground (full nerve, and he counts double this room), plays to the gallery (buzz +25%), gets lucky (the next killing hit leaves him at 1 HP) or takes charge (+1 airtime).
  - The preview shows the odds before you play: "67% HIS BREAKING POINT · THEN 35% HE RISES, 65% HE BREAKS".
- **A campaign** (`loop_report.gd -- 30 fresh oneman carry risk=0.35`, one profile for 30 seasons): 17 renewed, 13 deaths, 26 breaking points, trust ending at +1, the whole story reached, and three good and three bad quirks at the end.
  - The first version spiralled: 5 renewals of 30, trust stuck at -5, 22 escapes. The bot spams laughs, so it earned Showboat ("kindness earns no trust"), then Resentful (trust gains halved, rounded down), and nothing could win him back.
  - Now Resentful rounds up, so a +1 still counts, and Showboat makes kindness pay 25% less spectacle instead. Two bad quirks should hurt, but never lock the relationship for good.
  - The bot never earns Mute, Return to Monkey or Afraid of the Dark: those come from play it doesn't do.
- **Tests:** 16 new rule checks, all passing (901 in all), plus smoke and fuzz. Shots: `*_oneman_monkey.png` and `network_oneman.png`.

## A prototype: the One-Man Show (October 3, 2026, on the branch `one-man-show`)

The developer's idea after the core loop pass (`DESIGN.md`, "Proposed: the One-Man Show"): one contestant with a name and a story instead of a group. It's built as a **season format beside the standard one**, so both can be played in the same build and compared. The question: **is one man as fun as a group, more, or less?**

**How to play it:** on the Network, pick THE ONE-MAN SHOW where the formats are and start a season. It's there from the start, for any save.

**What's in it:**

- **One man, Eli Marsh (a placeholder name), contestant 47,** the same every season, in a default black hair and blue shirt: no casting call, no group, no departments. A card aimed at a contestant plays on him with one click. He stands centre stage.
- **Body and nerve.** His health works as ever (24 HP; exactly 1 HP is the jackpot). Nerve (10) is the second meter. Frights take it, and the nerve they take is spectacle. Kindness and pep talks give it back, and he sleeps off half of what he lost between episodes. On his last nerve his viewers count x2.5, with 2 left x1.6, with 3 left x1.25, multiplied with whatever his health pays. A fright that takes the last of it makes him **panic**, and he does something of his own: bolts (the room ends), breaks down (big spectacle, trust -1), lashes out (two cards torn from your hand) or curls up (nothing reaches him this room). The preview says "NERVE -2-4 · 33% HE PANICS".
- **His will.** As each room opens he means to do something: steel himself, play to the camera, freeze up, patch himself up, ask for a word, dare you, sulk, pocket your props, run. He says it aloud on the stage, and the monitor beside his explains it. Most of it happens as he leaves the room, so you have the room to work with it or against it. Some cards change his mind: Dangle the Prize, a Pep Talk, Cut His Mic, Dare Him.
- **Trust,** from -5 to 5, lasting from season to season, decides which intents he picks. Laughs at his expense cost it (Pie in the Face, Slime Time, the Chicken Suit, a lie); kindness earns it. Stopping him running costs 1. A grudge halves between seasons ("the vat takes the edge off").
- **The vat.** When he dies the episode ends. The next one has a new clone of him, and he remembers a little more. Six memories outlast seasons, and each opens something:
  - **The Vat** (his first death): he can talk to you once an episode, in a corridor, and the audience hears it.
  - **The Back Office** (from a talk): the shop can stitch. This is the developer's example of the story unlocking a mechanic.
  - **Your Voice** (trust 4, or telling him your name): Dare Him joins the shop.
  - **The Number** (the talk after two deaths): +2 nerve for good.
  - **The Loading Bay** (from a talk): in the next finale he runs. Let him go and the finale is lost.
  - **Outside** (if you let him go).
- **Talks:** six multiple-choice conversations (`Solo.TALKS`), in order as he earns them, each answer moving his trust, his nerve, the viewers or the story.
- **The wall.** His monitor shows health, nerve, trust and his intent. The control room's other four monitors stop being static and show what he means to do, the next room, which clone he is and what he remembers, and Wendell (Desk 02, on the contestants' side) and Dana (Desk 05, all business) saying what they think of him. The rooms ahead are shown on the programme monitor, and their rules read as being about him.
- **14 cards of his own** (frights, laughs, kindness, cards that change his mind), plus 17 standard cards that suit one man. His cards are in no other season's pool.

**Measured** (`loop_report.gd -- 30 fresh oneman`; the bot plays every card, but it doesn't understand trust or his will, so those are untested by it):

| | One-Man Show | The group (step 4, new showrunner) |
|---|---|---|
| Renewed, never risks a kill | 12 of 30 (40%) | 18 of 40 (45%) |
| Renewed, up to 35% risk | **18 of 30 (60%)** | 23 of 40 (58%) |
| A season's shape (35% risk) | 2.6x, 3.3x, 3.6x, 1.9x, 1.8x | 4.1x, 2.9x, 2.1x, 1.7x, 2.4x |
| Viewers from gasps | **38%** | 18% |
| Decisions with two plays worth making | 55% | 81% |
| Of those, obvious (best beats next by >35%) | 46% | 40% |
| Plays that could kill | 4% | 8% |

- **Risk is still the right call:** 18 against 12. The held breath is a bigger share of the show than ever (gasps 38% of viewers): one man means every scare is on him.
- **There are fewer real choices per decision** (55% against 81%), as feared: "who" is gone. Nerve, trust and his will are meant to replace it, and the bot can't see them. The playtest has to.
- **A campaign** (`-- 30 fresh oneman carry`, one profile through 30 seasons): 14 renewed. He reaches all six memories and all six talks: clone 14, 13 deaths, 19 panics. The first version made him run in every finale once he knew about the loading bay (finales fell to 0.4x the target), so it's now once. Making a caught runner cost 2 trust started a spiral (low trust, more running, lower trust: 5 renewals of 30), hence 1, and a grudge halves between seasons.
- Targets for one man are 45% of a group of five's (`Solo.TARGET_SCALE`), set from the sim.

**What to look for when playing it, against a standard season:**

1. Is it less cluttered, and does the wall read faster?
2. Do you care about him more than about a group? Does his line on entering a room land?
3. Do two meters feel like a balancing act, or like two health bars?
4. Is his will something to play with or against, or something that happens to you?
5. Does a panic feel like drama or like a penalty?
6. Do the talks make you want to see the next one? Does dying feel like losing, or like the story moving on?
7. Is there enough to decide with one target? Where did you feel you had no real choice?

**The developer's first answers** (October 3, after looking at it):

- **The layout would have to start from scratch,** and so would the first day (Dot's tutorial). The wall was built for five; one man needs his own screen. Layout first, before more playtesting.
- **He isn't someone to care about yet.** He should start from a default (black hair, a plain blue shirt), and his look should change through upgrades and the story. Done for the default (`Solo.LOOK`); what changes it isn't designed yet (`solo_record["look"]` is where it would go).
- **The meters are worth going deeper,** as in Darkest Dungeon.
- **His will works:** something to play with, and unpredictable.
- **Panics and the talks:** not sure yet; it needs more playtesting, after the layout.
- **The layout** (three mockups on a design canvas: the stage as the screen, three big screens, a dossier beside the show): **the control room cut to three big screens** (his vitals, the show, the next room; the cards on the desk; Wendell and Dana at the edges), **plus his file on the desk**, a dossier that opens over the wall with his meters explained, his quirks as they come in (flagged when one is new) and what he remembers. The meters going deeper (Darkest Dungeon's quirks) lives in the dossier, so the episode screen stays at two bars and an intent.
- **Both games in one build.** The group game stays, and the One-Man Show sits beside it, so playtesters can try both and say which they prefer. Anything built for him (the layout, a first day of his own) is switched on by the format and leaves the group game as it is. Before that build: flesh the one-man idea out more.

**Not built yet:** branching paths he learns across runs, and a room shared with another desk's contestant on one meter (the duel). Also missing:

- The control room's camera labels still say CONTESTANT 2-5.
- Sponsors and finales written for a group (Fan Club, Packed House) are still in his pool.
- Sound for his panics, beyond the gasp.

## The core loop pass, step 5: the long game (October 3, 2026)

The last step of the pass, for two of the review's missing fundamentals: a difficulty ladder for a showrunner who has won (principle 8: after step 4 a veteran renewed three seasons in four), and a run history, so a playtest can be read afterwards.

**What changed:**

- **The sweeps ladder.** After the first renewal, the Network screen offers SWEEPS beside the format and the deck: OFF, then a level for each hardship cleared so far plus one. Each level adds one hardship to the ones below it and pays 10% more royalties (`Content.SWEEPS`, `SWEEPS_ROYALTIES`). Renew at a level and the next one opens (`Profile.sweeps_cleared`). Each button's tooltip names its hardship, the line under the format lists every hardship in force, and the ratings monitor says SWEEPS N all season.

  | Level | Hardship |
  |---|---|
  | 1 | Tighter targets: every target 10% higher |
  | 2 | No warnings: the first miss cancels |
  | 3 | Overheads: cards, sponsors and props cost 20% more |
  | 4 | Thinner contestants: 2 less health (never below 6) |
  | 5 | Early cut-ins: the other desks cut in from episode 2, and each cut-in is a step crueller |
  | 6 | Short-staffed: a card fewer in the opening hand |
  | 7 | Hungry rivals: the other desks draw 15% more |
  | 8 | Old grudges: everyone arrives with 1 defiance |
  | 9 | Slow healing: survivors heal 20% between episodes, not 30% |
  | 10 | Sweeps week: targets another 10% higher, the finale's 15% on top |

  It's data: a hardship is a dictionary of keys that `Season.apply_sweeps()` adds up, so a new one is a line in `content.gd`. The level is saved with a season in progress.
- **The season log.** A season writes down what happens as it goes (`Season.log`): every episode (viewers against target, warning, deaths, buzz, rooms), every pitch answer, card bought, sponsor signed, card cut or stitched. When it ends, the profile keeps a summary of the last 30 (`Profile.history`) and writes the whole log, with the final deck and sponsors, to `season_NNN.json` in a folder beside the save (`slot_N_history/`). **SEASON HISTORY** on the Network screen lists the seasons: renewed or cancelled, deck, departments, sweeps, each episode against its target, deaths and royalties.
- The handbook has both. `balance_sim.gd` and `loop_report.gd` take `sweeps=N`.

**The checklist:** the feeling is a world that grows, with the held breath kept: the hardships are all ones that make caution costlier (less health to walk down, no second chance, earlier cut-ins). The decision is which level to play, and it's made before the season, with every hardship listed: no new randomness. It's invisible to a new showrunner (no row before a renewal) and costs one row on the Network screen and three words on the ratings monitor.

**Measured** (everything unlocked, the veteran's case; old bots = `balance_sim.gd`, 120 seasons; planner = `loop_report.gd`, 30 seasons):

| Sweeps | 0 | 3 | 5 | 8 | 10 |
|---|---|---|---|---|---|
| Old cautious bot (of 120) | 67 | 41 | 33 | 18 | **5** |
| Old gambler (of 120) | 59 | 39 | 37 | 24 | **20** |


| Sweeps (planner, of 30) | 0 | 5 | 10 |
|---|---|---|---|
| Never risks a kill | 21 | 12 | **3** |
| Up to 35% risk | 23 | 16 | **9** |
| Risk-taker's finale against its target | 4.9x | 2.9x | 1.6x |

- **A real ladder:** renewals fall steadily level by level, with no cliff, and the top is hard without being closed.
- **The higher the level, the more risk pays.** At sweeps 0 the cautious bot renews more than the gambler (67 to 59); from level 5 the gambler leads, and at 10 by four to one. Thinner contestants and no warning take away the careful line's margin, which is the direction principle 1 wants for a veteran.
- **The planner agrees,** and more sharply: risk leads at every level, by 2 seasons at sweeps 0, 4 at sweeps 5, and three to one at sweeps 10. At sweeps 0 a veteran renews three seasons in four; at 10, under a third even taking risks, and the careful player one in ten. A season at the top still explodes when it works (the median fourth episode at sweeps 10 drew 1.2 million viewers, 3.4x its target).
- The planner is slow with five contestants (30-35 s a season on four cores at once), so these are 30 seasons each, not 40.
- **What the sims can't say:** whether a player feels the ladder as a goal or a chore (the +10% royalties a level is the only carrot beyond the number), and whether the history page gets read. The logs are for us as much as for them: the next playtest can be read from the files.

## The core loop pass, step 4: departments (October 3, 2026)

The review's third problem, part two: seasons look alike. The shop leaned toward the kinds of card already in the deck, so the same starting deck ended as the same deck (principle 6: small rule changes are the cheapest variety). Monster Train's clans and Inscryption's totems, in our clothes.

**What changed:**

- **Two departments a season.** A new season opens on a page of three departments; pick two. A themed starting deck's own department is always one of the three (Wet & Wired's is Water & Power). The shop and the writers' pitch lean toward the two departments' cards (three times as likely as anything else) instead of toward the deck's kinds, so the same deck goes somewhere different each season. Plain hits belong to nobody and turn up as before.
- **Each department flies a banner:** a rule every card of its kinds plays by all season, stamped in blue along the foot of the card (in hand, in the shop and in the pitch):

  | Department | Its cards | Banner |
  |---|---|---|
  | Water & Power | water, shock | also chills 1 (the next hit on them deals +1) |
  | The Blood Bank | bleeding | bleeds 1 more |
  | Surgery | exact damage | also chills 2: preps the patient for the next hit |
  | The Casino | wide rolls | also terrifies them for the room |
  | The Big Top | hit everyone | +1 damage |
  | Stagecraft | set-ups, grudges | warms the crowd up: +5% buzz |
  | Welfare | heals | calms 1 more |

  A banner's chill or terror is a set-up from the hand like any other, so the next hit pays it off for the buzz (step 3): the banners and the engine feed each other.
- The first day has no departments (Dot has enough to explain), and today's broadcast takes the first two on offer. The handbook lists them all.

**Tried and changed:** the first banners had Surgery and Stagecraft draw a card. Card draw is raw power, and it went to the careful player: the planner that never risks a kill went from 14 to 23 renewals of 40, level with the one taking small gambles (25). Chill and buzz push toward the next, bigger hit instead.

**Measured** (planner = `loop_report.gd`, 40 seasons; it takes the first two departments on offer, so it doesn't use the choice):

| | Before | Banners that drew cards | Final |
|---|---|---|---|
| New showrunner, never risks a kill | 14 of 40 | 23 | **18** |
| New showrunner, up to 35% risk | 26 | 25 | **23** |
| Everything unlocked, never risks a kill | 21 | 23 | **29** |
| Everything unlocked, up to 35% risk | 20 | 30 | **30** |
| Final decks share (new / everything unlocked) | 62% / 43% | | **55% / 41%** |
| The cards two seasons added share | 27% / 13% | | **20% / 10%** |

- **Seasons differ more,** most of all in what they add: two new showrunners' seasons now share a fifth of the cards they picked up, from over a quarter. The starting deck is still most of a final deck, so the bigger change is in play (the banners), which the overlap can't see.
- **Risk still leads for a new showrunner** (23 against 18), by less than after step 3.
- **A veteran's seasons got easier:** 29 and 30 renewals of 40, and the risk-taker's finale draws 4.4x its target (1.6 million viewers). Good runs now take off, which principle 5 asks for; that a veteran renews three seasons in four is what the sweeps ladder (step 5) is for.
- **What the sims can't say:** whether picking departments feels like a choice or a form to fill in, and whether the stamp on a card is read. The bot never picks, so how much the choice is worth is untested.

## The core loop pass, step 3: an engine (October 3, 2026)

The review's second problem: a season doesn't grow, nothing multiplies, and no build ever takes off (principle 5). Step 1's legends started on it; this step gives the episode a multiplier you build, lets it carry, and adds sponsors that grow. It was measured a piece at a time, and two pieces were taken out again.

**What changed:**

- **The buzz.** One multiplier on the whole episode's viewers, starting at x1. The audience adds to it as the night goes: **+10% for a scare survived** (a gasp worth the jackpot: `NAILBITER_GASP`), **+15% the first time a scared contestant is left at exactly 1 HP**, and **+10% for a set-up from your hand paid off**: someone you soaked, then shocked; chilled, then hit; cut, then Salt in the Wound; terrified, then a wide roll (`Content.BUZZ`). A set-up a room put on them doesn't count, and nothing counts for a hit that kills: the crowd cheers a combo, not a body. It's the combo idea parked on October 3, in the form that worked: only set-ups from the hand, used up by their payoff (`Contestant.primed`).
- **Half of it carries.** Each episode's buzz starts at half of what the last one ended on above x1 (`BUZZ_CARRY`): the audience is still talking about it next week. A good season builds on itself.
- **Two sponsors that grow** (Balatro's scaling jokers), both feeding where each episode's buzz starts: **Tally-Ho Clickers** (+5% for every time anyone has ended an episode at exactly 1 HP this season; in the starting pool) and **Hall of Fame Frames** (+10% for every legend made this season; Regional Sales unlocks it). Their slot on the sponsors monitor says how far they've got (+15% BUZZ).
- **On screen:** BUZZ x1.35 beside the target on the ratings monitor, BUZZ +10% over the contestant on stage and on their monitor, a line on the results page saying what built it, and a section in the handbook.

**Tried and taken out:**

- **Stars get tougher** (+2 maximum health for every episode survived). It made a season grow, but for the careful player: the planner that never risks a kill went from 15 to 27 renewals, the one taking small gambles stayed at 26, and the old cautious bot doubled (34 to 62 of 120). More health is more safe damage on the way to 1 HP. Parked in `IDEAS.md`, with a note that it should come from risk (health for a legend) if it comes back.
- **Higher targets.** With an engine, the review's plan was to raise the targets to the new shape. Every way tried hurt the risk-taker most: all five up (risk 17, caution 15) and only the first two (risk 17, caution 16, with nine seasons lost in the first episode). A higher bar punishes variance, and the risk-taker's nights vary more. Easy early episodes are what let a showrunner gamble and build the buzz, so the targets stay where they were.

**Measured** (planner = `loop_report.gd`, 40 seasons, new showrunner, house deck; old bots = `balance_sim.gd`, 120 seasons; each column adds to the one before, except the struck ones):

| | Before | Buzz | + carry | (+ tougher stars) | + growing sponsors | (+ higher early targets) |
|---|---|---|---|---|---|---|
| Planner, never risks a kill | 16 of 40 | 13 | 15 | 27 | **14** | 16 |
| Planner, up to 35% risk | 20 | 25 | 26 | 26 | **26** | 17 |
| Old cautious / gambler (of 120) | 27 / 24 | 32 / 19 | 34 / 33 | 62 / 40 | **24 / 25** | 18 / 21 |

- **Risk is now clearly the right call:** 26 renewals against 14, the widest gap yet (step 2 ended at 20 against 16). The careful player can still renew, on set-ups paid off.
- **The season grows:** the risk-taker's median episode draws 284,000, 273,000, 393,000, 522,000 and 540,000 viewers (before: 218,000 to 369,000, with a dip at the finale). Against the targets that is 3.1x, 2.0x, 1.9x, 2.2x and 1.7x: the finale is no longer the cliff it was (1.2x).
- **Where the risk-taker's viewers come from:** the buzz 34%, gasps 21%, the jackpot 20%, alive above 1 HP 21%. An episode ends on x1.39 on average, from 0.9 scares, 0.4 jackpots and 1.0 set-up paid off. The careful player ends on x1.16, almost all of it set-ups.
- **With everything unlocked** (five chairs, every card) it is closer: the risk-taker renews 20 of 40 (14 before this step), the careful planner 21. The bigger pool has more set-ups, and the careful player pays off one an episode. The risk-taker's finale draws 2.0x its target there. So the gap is for a new showrunner; a veteran's careful line is as good. The sweeps ladder (step 5 of the pass) is where a veteran should be pushed.
- **Variety** is about where step 2 left it: two seasons' final decks share 62% of their cards.
- **What the sims can't say:** whether the buzz is felt as it builds (BUZZ +10% is one more thing flying off a contestant), whether a player notices the carry, and whether the set-up payoffs teach the families (wet then shock) better than the card texts did. The set-up share of plays didn't move in the sim (23-24%): the bot already played set-ups when they paid.

## The core loop pass, step 2: cards that matter (October 3, 2026)

The review found that a card you buy is a card you rarely see (thirteen starters swamp it) and that seasons end with the same deck (two seasons' final decks shared 74-84% of their cards). Two changes, measured one at a time:

- **Ten-card starting decks.** Every starting deck lost its three weakest cards: the house deck its Flame Jet, Paper Cut Storm and one Pit of Mild Regret (the review's dead starters); the others the same kind of thing (Wet & Wired's Sprinkler Test, the extra Paper Cut Storms). With ten cards every card in the deck comes round every episode (an episode draws thirteen), so what you buy is played. A Lean Crew (Your Desk) now takes a Pit out of the house deck, not the Paper Cut Storm it no longer has.
- **The Surgeon's Kit is the careful build.** Its exact damage is the safe route the scare rule pays less for, so its rule is now that 1 HP always pays the full jackpot, scare or no scare (`"full_jackpot"`). The safe line is still there for whoever picks it.
- **The writers' pitch shapes the deck, and every season has it.** After every episode, over the shop, do one thing for free: take one of the three pitched cards; **punch up** a card you already have (+1 damage, +2 on a coin, +2 healing, 1 more bleeding or calming, or 1 airtime cheaper: `Content.punch`, which reuses the stitching machinery, so a card is improved once, punched up or stitched); or **cut** a card from the deck. Or pass and keep $10. Punch-up and cut open the deck wall to pick the card. The Writers' Room's pitch meeting, which used to be what gave you the pitch, now has one card in every pitch come punched up.
- **A safe 1 HP pays x5,** not x6 (step 1): the same as "barely breathing". 1 HP is a jackpot only after a scare. The smaller decks gave the careful player a Precision Laser in most hands, and x6 was no longer enough to make the scare worth it.

**Measured** (planner = `loop_report.gd`, 40 seasons, new showrunner, house deck; old bots = `balance_sim.gd`, 120 seasons):

| | Step 1 | + 10-card decks | + the new pitch | + safe x5 |
|---|---|---|---|---|
| Planner, never risks a kill | 13 of 40 | 23 | 21 | 16 |
| Planner, up to 35% risk | 23 | 20 | 20 | **20** |
| Old cautious / gambler (of 120) | 22 / 28 | 31 / 24 | 25 / 16 | 27 / 24 |
| Two seasons' final decks share | 74-84% | 74-75% | 62-66% | **60-63%** |

- **Seasons differ more:** final decks share 60-63% of their cards, from 74-84%. That's the pitch: the bot took a card about three times in four and cut one most of the rest.
- **Bought cards get played:** a Snapping Mimic bought along the way was in hand 130 times over 40 seasons, against about 40 before.
- **Measured risk still leads,** by less than in step 1 (20 against 16). The smaller decks favour the careful player, and the x5 safe jackpot is what kept the scare worth taking.
- **What the sims can't say:** whether punching up feels as good as a new card (the bot hardly punches up, because it can't price a card it hasn't played), and whether ten cards feels thin in the first episode.

## The core loop pass, step 1: risk that pays (October 3, 2026)

The first step of the pass below, built and measured. The question: can the held breath be the right way to play, not just the fun one (principle 1)?

**What changed:**

- **The jackpot needs a scare.** Exactly 1 HP pays x10 only for a contestant who has survived a roll tonight that could have killed them (a gasp of 0.15 or more, which a 5% kill chance pays: `Content.NAILBITER_GASP`). Walked down to 1 HP without one, they pay x6 (`SAFE_JACKPOT_SHARE`; Thread & Needle: x12 instead of x20). (Step 2 lowered this to x5.) Their monitor says SAFELY AT 1 HP and "x10 if they survive a scare first"; the ratings label the row the same way.
- **A close call makes a legend.** Surviving a hit with a 30% or better chance of killing (`LEGEND_RISK`) makes the contestant a legend for the season: their hits count 15% more (`LEGEND_BONUS`), again for every such hit. LEGEND! on the stage, LEGEND +15% on their monitor, saved with them.
- **One warning a season.** The first missed target isn't a cancellation (`Content.WARNINGS`): the ratings say it's a warning, and the next episode's target is 10% higher. The finale gets no warning. The Stay of Execution nodes still forgive near misses on top.
- The handbook and Dot's line on the jackpot say all three.

**The checklist:** the feeling is the held breath. The decision: take a roll that could kill, now, for the full jackpot and a legend, or land them safely for less; both are right at different times (a contestant with health to spare is the one to scare). The randomness is the roll, after the choice, as before; what the player does about it is choose whom to scare, and the warning means one bad roll no longer ends the season. Legends compound over a season (a star who is a legend is worth building around). The player sees it on the monitor (SAFELY AT 1 HP, LEGEND). It's data: four constants and one field.

**Measured** (new showrunner, house deck; planner = `loop_report.gd`, 40 seasons; old bots = `balance_sim.gd`, 120 seasons):

| Player | Before | Jackpot rule only | All three |
|---|---|---|---|
| Planner, never risks a kill | 19 of 40 | 10 | 13 |
| Planner, up to a 35% kill chance | 17 | 10 | **23** |
| Planner, any risk that pays on average | 8 (review) | 5 | 12 |
| Old cautious bot | 27 of 120 | 14 | 22 |
| Old gambler | 13 of 120 | 10 | **28** |

- **Measured risk now wins,** in both sims, by a margin outside the noise (23 against 13). Reckless play is still punished. The jackpot rule alone only closed the gap and made the season harder for everyone; it needed a reward that lasts (legends) and room to fail once (the warning).
- **The risk-taker's season grows:** its finale draws 1.9x the target (before: 1.3x), because legends compound. The cautious player's finale falls short (0.9x).
- **Where the risk-taker's viewers come from:** gasps 32% (before 20%), the jackpot 31% (before 48%).
- What the sims can't say: whether the scare feels earned or arbitrary to a person, and whether SAFELY AT 1 HP reads as a punishment. That's for the next playtest.

## Shaders: the show pops, the room pays (October 3, 2026)

The developer asked whether godotshaders.com had shaders worth bringing in, and set the art direction (now in `DESIGN.md`): backstage dark and gloomy among old CRTs, the show bright and outlandish like a Japanese game show, and the cost (scared, dying contestants, and us the cause) felt in the room. `docs/research/SHADERS.md` has the sources, their licences and the candidates to compare. godotshaders.com is blocked from the cloud sandbox, and the per-sprite shaders elsewhere don't fit a stage drawn in one pass, so four short procedural shaders of our own went in (`scripts/fx/`), with no third-party code:

- **The jackpot and the gasp cut to a sunburst** on stage (both screens): rays, halftone dots and a hot centre on the contestant for 1.3 seconds, gold and magenta at exactly 1 HP, cyan and gold for a near miss.
- **Big hits get manga speed lines and a shockwave** that bends the picture round the contestant (5 or more damage, or a hit to 1 HP).
- **The control room has a grade:** grain and a vignette always; while a roll that could kill is held, the edges pulse dark red like a heartbeat; when someone dies on air, the room goes cold and grey-blue and the programme monitor and theirs tear.

Checked with `tests/ui_smoke.gd` and `tests/ui_shots.gd` (`impact`, `sunburst`, `dread` and `death` shots for each screen). **For the developer:** look at them in play, and compare the godotshaders.com candidates in `SHADERS.md` on the Mac (the VHS ones for the worn sets especially). Are the stage effects too much on the small programme monitor? Is the dread pulse felt, or missed?

- **Fixed on merge:** the shockwave first bent the stage by reading the screen (`hint_screen_texture`). On the developer's Mac (Intel Iris, GL Compatibility) that left every picture drawn after it white: the whole of `tests/ui_shots.gd` came out blank after the first stage. It now draws a ring of light with magenta and cyan edges instead, with no screen read. The control room's grade still reads the screen and renders correctly. A screen-reading shader should be checked with `ui_shots.gd` on this Mac before it is merged.
## The core loop pass (proposed, October 3, 2026)

The developer asked for a step back: test and balance the core loop, look at what other games do (Inscryption above all), and find the fundamentals we might have missed, so the game is as fun as possible while staying strategic and challenging, with replay value and room for many card combinations and strategies.

What was done (all in `docs/research/`):

- **`INSCRYPTION.md`** and **`OTHER_GAMES.md`**: notes on Inscryption, Darkest Dungeon, Into the Breach, Luck be a Landlord, Monster Train, Cobalt Core, Papers Please, Frostpunk, Buckshot Roulette, Dicey Dungeons, Hades, Vampire Survivors, Loop Hero and others, each with what to borrow. They join the Balatro and Slay the Spire notes.
- **`PRINCIPLES.md`**: the fourteen rules of thumb we design by (Rosewater's lessons, Sid Meier's interesting decisions, input against output randomness, Slay the Spire's metrics, Balatro's explosions, MDA, Koster), what each means for this game, a nine-question checklist for any new mechanic, and the talks, books and tools worth having. There is no game-design MCP server or skill worth installing; instead, a project skill, **`design-review`** (`.claude/skills/design-review/`), runs the checklist and the sims on a proposed change.
- **`tests/loop_report.gd`**, a new sim: a bot that plays every card by trying each play on copies of the episode. It is about twice as strong as the old bots (48% of new seasons renewed, against 22%), and it reports each card's play rate and worth, how close the choices are, where the viewers come from, and how alike two seasons' decks end up.
- **`LOOP_REVIEW.md`**: what the two sims say, what it means, and a ranked list of things to try.

**What the review found,** in short:

1. **Caution is still the winning strategy.** The bot that never risks a kill renews the most (48%); one that takes every risk that pays on average renews 20%. Gasps are 2% of the winner's viewers. The fun part (the held breath) isn't the correct strategy, which breaks the first principle.
2. **A season doesn't grow.** Early episodes draw three times their target and the finale barely more than it. Nothing multiplies, so no build ever takes off.
3. **Bought cards rarely get played,** because the thirteen starters dominate the draws, and **seasons look alike**: two final decks share 80-89% of their cards for every starting deck. The writers' pitch makes it slightly worse.
4. **Some families don't work:** hits on everyone, set-ups without a payoff, defiance cards, and exact damage on its own. Heals are the strongest cards in the game.
5. **Fine as it is:** four decisions in five have more than one good play, the 1 HP jackpot is half of all viewers, and deaths are rare in good play.

And seven fundamentals of the genre we don't have: a difficulty ladder, one-shot tools, something that multiplies, soft failure, telegraphed defiance, a saved run history, and build-arounds.

**The proposed phase, before phase 7's art:** one playable build that answers **"Does taking the risk feel like the right call, and does a good season feel like it's taking off?"**, built and measured a step at a time, each step checked with both sims before the next:

1. **Risk that pays:** a nail-biter jackpot (1 HP pays x10 only after a hit that could have killed; x6 after a safe one), close calls that make a contestant a legend for the season, and a warning before the first cancellation.
2. **An engine:** hype, a multiplier built during an episode (set-ups landed, close calls, a streak of different contestants hit); a few sponsors that grow over a season; stars whose maximum health grows. Then retune the targets to the new shape.
3. **Cards that matter:** a smaller starting deck without the dead starters, a pitch that can punch up or cut a card instead of only adding one, and three slots of one-shot production tools.
4. **Variety:** two departments a season instead of one deck; department banners.
5. **The long game:** the sweeps ladder (a stacking difficulty ladder after a first renewal), and a season log saved for reading playtests.

The full list, with numbers to start from, is "What to try" in `LOOP_REVIEW.md`. None of it is built yet: this is a proposal for the developer to choose from.

## State of the build (October 1, 2026)

Every phase below has a first version, and none of phases 4 to 7 has been played by the developer yet. The next step is a playtest, not more features. What it should answer, in order:

1. **Is the wall readable now?** A contestant's monitor can carry a perk, defiance, a multiplier, a favourite mark, a cut-in warning and four statuses. Press H for the handbook if something isn't clear, and note what sent you there.
2. **Does risk tempt you yet?** Phase 1's answer was "mostly no". Since then: gasps pay more, a cut-in forces a roll you didn't choose, the showdown offers a gamble, the chaos and defiance cards pay for danger, and the kill switch (below) is a safety net you pay for after the roll.
3. **Is defiance fun or a tax?** Runners, mutinies, sponsor segments and the showdown are all new since the last playtest.
4. **Do you want another season after a cancellation?** The Network tree, the reruns and today's broadcast are there to make the answer yes.
5. **Is there too much between episodes?** Ratings, shop, a backstage event (before episodes 2 and 4) and a casting call are four pages.

Not checked by anyone: every sound (they are synthesised placeholders and nobody has listened to them), and the story beats beyond the first two.

## Getting up from the desk (October 1, 2026)

The last item in phase 6: "eventually getting up from the desk". Free walking around the room stays in the parking lot. This is the moment it was written for: the endings.

- **The rebel ending** (finishing The Last Broadcast). When the Network comes up with the ending due, it gives way to the room instead. You stand up from the chair and turn to the hall, and walk down it past Desks 04 to 06. Wendell's chair is already empty, because he's at the doors. The EXIT door swings open on daylight, you step towards it, and the screen fades to white. Then "THE LAST BROADCAST" note comes up. Wendell's chair stays empty for good after that.
- **The loyal ending** (buying Head of Programming). You stand and walk the other way down the hall, past Wendell, then stop and look back. Someone new is sitting in your chair under a DESK 03 sign, at your wall of sets, with your corner behind them. The screen fades to black, and then "HEAD OF PROGRAMMING" comes up.
- A click skips to the end of either walk. Putting the note away puts you back in the chair, facing the wall: play carries on after both endings, as before. The help line and the colleagues' speech lines are hidden during the walk, since the lines face your chair and would read backwards from the aisle.
- **The flat screen** has no room to walk out of, so the note just comes up there.
- It's data: a beat with a `"walk"` (both ending beats in `Story.BEATS`) is played out by `scripts/room/ending_walk.gd` before its note. That script also owns the exit door now.
- `tests/ui_shots.gd` shoots the rebel walk at the open door and the loyal walk looking back.

## Channel 13 (October 1, 2026)

Phase 6's "a channel that shouldn't exist". Its question is "do you want to know what the System is hiding?", so this is the first place the game starts answering it.

- **The set in your corner gets one channel too many.** After Wendell has been in touch (his note hands over the resistance tree) and two seasons have aired, a note from the green room says where to look: turn round (S) and click the rerun set. It changes to Channel 13 through a burst of static, keeps a little snow on it, and the footer under the reruns says the channel is there from then on. On the flat screen, which has no corner, the Network shows a CHANNEL 13 button instead.
- **Transmissions.** The contestants leave eight, one at a time and in order, as you earn them: the first is there at once, and the rest wait on trust, seasons played, an earlier transmission, the Pirate Signal or an ending. Each opens as a note ("TRANSMISSION 3 OF 8") and pays 1 trust the first time it's watched. **The story they tell is a first draft and is yours to rewrite** (it is all data in `Story.CHANNEL`): there are always exactly a hundred contestants, some cast four times and told each time it's their first; nobody applied; Wendell has never met a viewer in thirty-one years; ask the System for one viewer's name and it changes the subject; the door that isn't on the plan goes outside. That points at the System's numbers being made up, and gives the rebel ending's "Viewers: all of them" a second meaning. The loyal and rebel endings each get a transmission of their own afterwards.
- **Still breathing.** With nothing new to show, the channel lists the people you sent home alive (written out, or let go when they ran), newest first, up to 40. Seasons record them, and they're saved with the profile.
- The handbook says nothing about the channel, like the rest of the resistance: the green room's note is the only pointer.
- A fix on the way: a burst of static on a monitor used to clear any static the set was holding, so a contestant's covered camera came back clear whenever the whole wall flickered (the plug being pulled, for one). Static now settles back to what the set is holding.
- `tests/ui_shots.gd` shoots a transmission over the corner and the set left on Channel 13.

## Your desk grows (October 1, 2026)

The last part of phase 5 that wasn't built: unlocks you can see in the room. The wall view has no space to spare (the monitors and a hand of eight cards fill it), so the growth goes where there is room: the sets themselves, and the corner behind the chair.

- **Worn sets.** A new showrunner's eight sets were bought one at a time from wherever was selling: the casings don't match, three have a corner taped up, some are missing a knob, and most have a faint mains hum crawling up the picture. Every number on them reads as before. Your Desk (the root of that tree, 40 royalties) gets them serviced. Head of Programming replaces them with black-and-gold sets.
- **Your corner (S).** It used to be a cabinet, the rerun set and the tape shelf. A new showrunner's corner is now still in moving boxes ("DESK 03 MISC.", "FRAGILE"). Your Desk clears them, and 14 more nodes across every tree put something there:

  | Tree | Node | What turns up |
  |---|---|---|
  | The Network | Late-Night Slots | a small set per rank, playing reruns |
  | | Better Lawyers | a filing cabinet marked LEGAL |
  | | The Vault | a safe |
  | | Craft Services | a coffee machine and a No.1 mug |
  | | The Water Cooler | a water cooler |
  | | Regional Sales | your first sponsor's poster |
  | | Head of Programming | a brass nameplate on the wall |
  | The Backlot | The Backlot | a prop crate |
  | | Human Resources | a pot plant |
  | The Talent Agency | The Talent Agency | a red phone |
  | Your Desk | The Money Shot | a neon sign: 1 HP, HANGING BY A THREAD |
  | | A Friend in Scheduling | a clock on network time (the real time) |
  | | A Standing Deal | the deal, framed |
  | The resistance | The Whisper Network | a radio tuned to 13 |

  Every renewal adds a gold cup to a trophy shelf, up to five. The System's camera is still there once it has put one up.
- **Each node says so.** A node's description on the Network ends with what it puts in the room ("Behind you: a water cooler."). The handbook has a line on it, and the room changes the moment a node is bought. Before this, the tape shelf only grew the next time the Network was opened.
- **Not built: a better seat.** You sit in the chair, so no view shows it. If it matters, it needs a view of the desk itself (looking down), which the frame section always planned for.
- `tests/ui_shots.gd` shoots the corner new and full. The frame rate hasn't been measured on the Mac with the corner in place. It only draws while you face it, and it is about 60 boxes with one extra light (the neon).

## The kill switch (October 1, 2026)

Phase 6 still lacked a choice inside an episode that defies the network outright. This is it.

- **A node on the resistance tree,** The Kill Switch (6 trust, after A Mole in Legal): a switch under your desk that cuts the power to the floor. That makes 10 nodes on the resistance tree and 96 in all.
- **Once an episode, a fatal roll stops and asks.** When a hit from your own card, another desk's cut-in or a corridor is about to kill someone, the reel stops on LETHAL before the death airs, and you choose. *Let it air:* they die and the shock pays, as before. *Pull the plug:* the hit never lands (they keep the HP they had, and it earns nothing), nobody saw anyone die (the group's grief is taken back), the contestants give 1 trust, and the episode loses 15% of its viewers to dead air. Bleeding out on the way into a room can't be stopped. A hit on everyone can only save the first to die.
- **On screen:** the desk says "Kill switch armed" under the airtime while it is. In the room every monitor drops to static when the plug is pulled. The ratings show the dead air as a line of its own, the handbook has a line on it, and the System writes to you the first time it happens ("TECHNICAL DIFFICULTIES"). Wendell has a new line once you own it.
- **Sim, 200 seasons, everything unlocked, every season with the switch** (`balance_sim.gd -- 200 plug`): the cautious bot pulls every plug it can and the gambler only for someone the audience already knows. Cautious renewed in 88 (86 without), gambler in 92 (76 without), with half the deaths (0.3 an episode against 0.6). The gambler pulls a plug in 43% of episodes. With 25% dead air instead of 15% it is 84 and 86. So the switch is the first thing in the game that makes gambling the better strategy, which is what playtest question 2 is looking for. It sits at the end of the resistance tree, so only a player who has earned about 15 trust gets it.
- `tests/ui_shots.gd` now also shoots the kill switch's question and the moment after the plug is pulled, on both screens.

## Up next

Asked for by the developer and not built yet, in no fixed order:

- **More of the control room from the kits.** The rival desks have chairs and clutter now; the desks themselves, your own desk and the aisle are still boxes.

## Hazards on the stage (October 3, 2026)

The roll is the moment the game is about, and until now it was a number on a monitor and a 0.4-second flash on the figure. Now the thing a card names turns up in the room.

- **It arrives before the reel spins** (half a second, `StageHazards.ARRIVE_SECONDS`), **waits through the spin** (longer on a roll that could kill, and through the held beat and the kill switch's question), and **strikes as the result lands**, in step with the flinch and the number. Then it clears away. If the plug is pulled, it leaves without striking.
- **Twenty-two hazards, drawn over the figures** (`scripts/ui/panels/stage_hazards.gd`), so they show on both screens and with the 3D rooms switched off, and a falling anvil lands on the figure rather than behind them. A swinging blade on a rod; a trapdoor under their feet; a laser sight settling on their chest, then the beam; a mimic chest creaking open, then lunging; a wrecking ball pulled back, then swung through; a ten-tonne anvil hanging over their head while its shadow grows, then dropped; a frost vent puffing, then ice; a coin flipping, dice tumbling, a prize wheel spinning, a mystery box rattling; paper sheets circling, then slicing; barbed wire coiling round their legs; flame nozzles with pilot lights, then jets of fire; cracks spreading overhead, then rubble; sparks crackling, then a bolt; a bucket tipping, then the pour; a hose dripping from the edge of the picture, then the jet; a salt shaker; a guillotine; a confetti cannon; and for anything else, a spotlight narrowing on them, then the impact.
- **Every card that rolls damage has one,** named in `StageHazards.CARDS` or picked by its kind of damage (a smoke check makes sure none is left out). A card that hits everyone brings it on everyone. Another desk's cut-in brings its card's hazard too.
- `tests/ui_shots.gd` draws every hazard waiting and mid-strike (`hazards_cue_N.png`, `hazards_strike_N.png`).
- Each play takes half a second longer for it. A click still skips the whole roll.

## Rooms you find on the night, five of them, and less on screen (October 3, 2026)

From the developer's notes on the last build:

- **The rooms of an episode are unknown until the group walks in.** The storyboard no longer sketches them ("The rooms: we find out on the night."), and along the top of the programme monitor a room nobody has entered is "? ? ?". The Finale Stage, always last, is named. Another desk's cut-in still marks its room with ⚠, and the caption warns of it a room ahead. UP NEXT is gone.
- **A room's name and rule fade.** They come up as the group walks in, stay five seconds and fade, so the stage is clear to watch. Pointing at a room's name along the top shows its rule again: a tooltip on the flat screen, the bubble under the wall in the control room.
- **Five rooms an episode, not four.** The first day has the Sponsor Lounge as its fourth. A longer episode draws more viewers, so the targets rose about 15%, to 115,000, 170,000, 230,000, 300,000 and 370,000 (the first day keeps 40,000). Sim, 120 seasons (cautious / gambler): a new showrunner renews 27 / 13 (four rooms: 31 / 17), everything unlocked 46 / 25 (39 / 27). Five rooms with the old targets was 41 / 15 and 62 / 33: easier for the careful, not for the reckless, who get one more corridor to kill someone in.
- **Less on screen.** The controls line along the top is gone; the controls are a page of their own (CONTROLS, from Settings on the title screen or from the pause menu). An empty chair's monitor says EMPTY CHAIR and nothing else. While a card is in hand, the contestants' descriptions stay hidden: the preview is all there is to read.
- **The casting call.** The green room is taller and its figures smaller, so nobody's head is cut off by the heading; stars sit beside heads, not over them, and the QUIET PLEASE sign is gone. A newcomer's tile only notes what changes play: "KNOWN: HITS +20%" (instead of "ALREADY KNOWN") and whether they got out of an earlier season. Which open call they came from isn't shown, since it only shaped their perk and clothes (see the parking lot). The green room's empty sofas carry no label: the sofa says it.
- **The trees have room.** The root sits on its own, the column headings in a strip of their own under it, and the rows and columns have gaps between them, so nothing touches.

## A UI pass: pages that fit, a corridor with depth, and a fuller hall (October 3, 2026)

- **Pages between episodes fit the window.** The button that moves you on (TO THE SHOP, TO THE CASTING CALL, START THE EPISODE, BACK TO THE NETWORK) now sits in a footer under the page, always on screen, while the page above it scrolls if it must. The ratings and the shop are two pages: the ratings end on TO THE SHOP with the budget on the button, and the shop page holds the writers' pitch, the offers and the deck. At 1280 x 800 neither scrolls. The casting call's tiles are shorter: each names the newcomer's perk, and what the perk does is written in a line under the tiles for whoever the pointer is on, instead of being cut off inside the tile.
- **Empty chairs are static.** A contestant monitor with nobody in its chair is snow, with EMPTY CHAIR and "The Talent Agency can fill it" showing through.
- **The airtime glow** on the 3D desk was a dim gold disc that mixed with the navy desk into brown. The lit dots are now saturated gold in a pale ring.
- **Three logos redrawn:** Thread & Needle (a cream spool and needle on red, from thin lines on cream), Ruthless Talent Agency (black shades and a grin on gold, from dark on black) and Riot Gear Rentals (a bright helmet with an orange visor on navy).
- **The corridor is a 3D set.** A backstage corridor with studio doors, an ON AIR light, strip lights (one of them failing), cable runs and an extinguisher. Whatever the group has found stands at the far end, built for each encounter (`StageSet.CORRIDOR_FINDS`): another desk's group, a straggler on the floor, a dead camera, a sponsor's booth, a first-aid kit, a tour rope, a catering table, a fan with a sign, a vending machine, an understudy in a pool of light, a sparking fuse box, stairs, a glowing exit, the finale's microphone. `tests/ui_shots.gd` shoots them all (`corridors_N.png`).
- **The hall has furniture.** Every rival showrunner sits in an office chair from the furniture kit, and each desk has collected things: bins, boxes, a coat rack, plants; Wendell's has his radio, his books and a coffee machine, and Dana's is kept clear. The stage sets' model loader (`StageSet.model()`) is shared with the room for it.

## More cards for the thin families, and cards that fit their text (October 3, 2026)

With the shop now leaning toward the deck, a bigger pool helps instead of drowning the offers. Water had 4 cards, shock 5, bleeding 5 and hits on everyone 5, and none of water, shock or bleeding had a rare. Nine new cards (91 in all), each unlocked by a node that already unlocked its family, so no new nodes:

| Card | Kind, rarity | What it does | Unlocked by |
|---|---|---|---|
| Wave Pool | water, uncommon, 2 | 2-3 to everyone, all wet | Waterworks |
| Jumper Cables | shock, uncommon, 1 | 1 shock (2 if wet), their hits +50% this room | Waterworks |
| Tesla Coil | shock, rare, 2 | 3-5 shock to everyone | The Electricians |
| Ice Bath | water, rare, 1 | no damage, wet, next hit +3 | The Fire Brigade |
| Paper Shredder | bleeding, uncommon, 2 | 1 to everyone, all bleed 1 | Sharp Objects |
| The Long Goodbye | bleeding, rare, 1 | they bleed 3 a room | The Glaziers |
| Stampede | everyone, uncommon, 2 | 2-5 to everyone | Heavy Rigging |
| Group Hug | heal, uncommon, 1 | heal everyone 1-2, defiance -2 | Human Resources |
| Studio Earthquake | everyone, rare, 3 | 3-7 to everyone, never the last point | The Punch-Up (Writers' Room) |

All of them are data: their effects were already in the game. `tests/ui_shots.gd` now also renders every card in the game on one sheet (`cards.png`, sorted by kind). It showed thirteen cards whose text ran off the bottom of the card (Open Mic, Standing Ovation, It Was All a Stunt, Nothing Can Go Wrong, The Finishing Touch and others). Their wording is shorter now; what they do hasn't changed.

## A flatter season (October 3, 2026)

The sims showed the season's shape was wrong. What an episode can draw hardly grows across a season: its ceiling is roughly "everyone ends at 1 HP", and a new showrunner's cautious bot drew a median of 182k, 196k, 311k, 258k and 258k. The targets grew 9.5 times, from 40,000 to 380,000. So episodes 1 and 2 were a SMASH almost every time (95% and 86%), each handing over a free reroll and a rare card, and then the finale decided the season on its own.

- **The targets are now 100,000, 150,000, 200,000, 260,000 and 320,000** (from 40,000, 75,000, 140,000, 240,000 and 380,000), still scaled by the group's size (a group of three needs 80%).
- **The first day keeps 40,000** (`Content.FIRST_DAY_TARGET`): Dot is teaching, not testing.
- **Sim, 120 seasons** (cautious / gambler): a new showrunner renews 31 / 17 (31 / 21 before); everything unlocked, 39 / 27. Episode 1 is a SMASH 64% of the time for a new showrunner (from 95%), and cancellations now come from every episode, not mostly the finale. The cautious bot loses episode 1 in 7% of seasons, and the butcher is gone by episode 2.
- On the wall of the control room, a chair nobody is in now says so (EMPTY CHAIR, and that the Talent Agency can fill it) instead of a black monitor.

## Decks that steer the shop (October 3, 2026)

More cards make a shop worse unless something steers it: three offers from a pool of seventy mostly don't fit what you're doing. This borrows from Slay the Spire (small themed pools, a free pick of three after each fight) and Balatro (starting decks, vouchers that change the shop). The notes are in `docs/research/` (`BALATRO.md`, `SLAY_THE_SPIRE.md`, `SLAY_THE_SPIRE_2.md`, and `IDEAS.md` for what to borrow and what is parked).

- **Starting decks** (`Content.DECKS`). A season starts with one of six decks, picked beside the format on the Network (DECK: HOUSE, WET & WIRED, ...; the tooltip lists the cards). The house deck is the old one, and the Desk tree's deck nodes still change it, and only it. The rest are a new column on Your Desk, STARTING DECKS, bought in a chain (50 to 90 royalties):

  | Deck | The pile | Its rule |
  |---|---|---|
  | Wet & Wired | buckets, sprinklers, three Joy Buzzers, a Dunk Tank | everyone walks into the first room of every episode wet |
  | The Slow Burn | three Razor Wires, the Rose Bush, a Medic Intern | bleeding never kills: it stops at 1 HP |
  | The Surgeon's Kit | three Lasers, two Tacks, Trust Fall | exactly 1 HP pays 25% more |
  | High Rollers | Mystery Box, Loaded Dice, Rigged Coin, the Wheel | a gasp pays 50% more |
  | Crowd Work | two Guilt Trips, Laugh Track, Adrenaline Shot, Hush Money | 1 more card in every opening hand |

- **The shop leans toward your deck.** Every card has a kind (`Content.kind_of`, the same kinds the cards are coloured by; water and shock count as one). After the rarity is picked, a card of a kind the deck already holds is twice as likely as one it doesn't (`SHOP_LEAN`). Something new can still turn up.
- **The writers' pitch** (Writers' Room, a new column, THE PITCH MEETING). After every episode the writers pitch three cards over the shop: take one into the deck for free, or pass on all of them and keep $10. A Bigger Whiteboard makes it four; A Staff Writer makes the first uncommon or better. The pitch leans toward the deck too, comes from dice of its own, survives a save, and is gone if left unanswered. The old column there is now THE SLUSH PILE.
- **Shop tools** (Your Desk, Procurement, after A Loyalty Card). The Spike (two ranks): once a visit, spike a card on offer; another takes its place and it is never offered again that season, in the shop or the pitch. On Hold: a card on offer can be put on hold, and it is offered first in every shop (tagged ON HOLD) until it is bought or let go. Both are buttons under the cards.
- The handbook has a line for each, the tree descriptions say what a deck is, and nodes that give a deck are coloured like formats.

**Sim, 120 seasons, a new showrunner** (cautious / gambler renewals): house 31 / 21, Wet & Wired 41 / 24, Slow Burn 52 / 25, Surgeon's Kit 41 / 30, High Rollers 32 / 18, Crowd Work 55 / 28. The pitch, taken by bots that only want damage, moves the house deck to 32 / 24. High Rollers started out as a free reroll on a pile of two Mystery Boxes and two Coins, and renewed 17 / 23: too many deaths with three contestants. It now has one of each and a Laser, and pays for gasps instead. Crowd Work is the strongest for bots; it is also the last and dearest.

**The house numbers are down** from 46 / 41 before the first season grew (below): the pool now holds set-ups, water and bleeding cards from the start, and the bots don't play them, so for them the shop got worse. That says more about the bots than the game. Teaching them set-ups is the next part of the balance pass.

## A bigger first season (October 3, 2026)

A new showrunner now has seven rooms between the Green Room and the Finale Stage (from two), so the storyboard's three routes go different ways; 23 cards (from 14) with every kind among them (Tack on the Chair, Mystery Box, Loaded Dice, Bucket of Water, Sprinkler Test, Joy Buzzer, Razor Wire, Adrenaline Shot, Hush Money); and five corridor encounters (from three). The trees that used to unlock those now unlock new things: three rooms with 3D sets (the Studio Kitchen sends everyone in wet and chilled, the Lighting Gantry spotlights the healthiest, the Press Room makes the close-up triple), six cards (One-Armed Bandit, Wheel of Misfortune, Dunk Tank, Cattle Prod, The Rose Bush, Ice Pack) and two encounters (the studio tour, catering).

## Card rarity, and the Writers' Room (October 2, 2026)

Every card now has a rarity: common, uncommon, rare or a showstopper (`"rarity"` on each card, names and shop weights in `Content.RARITIES`).

- **On the card:** stars between the cost and the kind (★ uncommon, ★★ rare, ★★★ showstopper, written in the rarity's colour), and an edge in that colour: blue, amber, magenta. Common cards are as they were. Both desks, the shop and the deck wall show it, and the tooltip and the deck wall's close-up name it.
- **In the shop:** an offer picks a rarity first (common 60, uncommon 28, rare 10, showstopper 2, among the rarities the season has), then a card of it. Prices are each card's own: the new rares are $50-55 and the showstoppers $85-100. A SMASH's extra card is now rare or better, or the best the season has. That finishes what A SMASH was meant to be.
- **The existing 53 cards:** 19 common, 30 uncommon, and 4 rare (The Finishing Touch, Cue Cards, Overtime, Encore). Nothing that used to be unlocked is locked away by its rarity: rarity only decides how often a card turns up and how it is marked.

**The Writers' Room,** a sixth tree (nine nodes, 122 in all). Its root (40 royalties) unlocks an uncommon card; then three columns:

| Second drafts (rare) | Showstoppers | The pitch (the shop's odds) |
|---|---|---|
| Second Drafts (60): Keyhole Surgery, A Word from Our Sponsors | The Season Arc (130): The Stunt Double, Nothing Can Go Wrong | A Better Slush Pile (60, two ranks): rare cards and showstoppers turn up 50% more often |
| The Punch-Up (80): A Close Shave | Sweeps Week Stunts (170): The Big Red Button, Standing Ovation | A First-Look Deal (110): the first card in every shop is uncommon or better |
| | The Twist Ending (210): It Was All a Stunt | The Headliner (180): a SMASH's extra card is a showstopper |

**The new cards:**

- **Camera Two** (uncommon, free): the close-up moves to someone.
- **Keyhole Surgery** (rare, 1 airtime): exactly 4 damage.
- **A Close Shave** (rare, 2): 4-10 damage, but it never takes the last point, so it can't kill.
- **A Word from Our Sponsors** (rare, free): +1 airtime, and nobody is overexposed any more.
- **The Stunt Double** (showstopper, 3): anyone drops to exactly 1 HP, whatever they had, and every point of it is spectacle.
- **Nothing Can Go Wrong** (showstopper, 1): for the rest of the room nobody can die; a hit that would kill leaves them at 1 HP, so every big roll is safe.
- **The Big Red Button** (showstopper, 3): everyone standing is left at exactly 1 HP four times in five, and dies the fifth; whoever lives gets the gasp for it.
- **Standing Ovation** (showstopper, 2): every living contestant pays double at the end of the episode. Their monitor says "ovation +100%".
- **It Was All a Stunt** (showstopper, 2): the last contestant to die tonight gets up at 5 HP, with all their spectacle. It can't be played until someone has died.

To the screens these are new effects: a revival brings the monitor and the figure back, the ratings page shows "x 2 ovation", the preview says "80%: LEFT AT 1 HP" for the button and "THE CLOSE-UP MOVES HERE" for Camera Two. The handbook has a rarity line, and a line for the new tree.

The tree tabs lost their "THE" and got a little smaller, and the royalties too, to fit six.

**Sim, 200 seasons** (with bribing): a new showrunner is renewed in 46 seasons (cautious) and 41 (gambler), from 55 and 39; with everything unlocked, 81 and 55, from 98 and 66. The drop is the shop: the useful uncommon cards (Precision Laser, Frost Vent, Surgical Strike) used to turn up as often as Paper Cut Storm, and now turn up half as often. The bots never buy or play a showstopper (they only buy cards that roll damage), so the unlocked numbers say nothing about what the new cards do for a person. Whether the showstoppers are too strong for their price is a playtest question: The Stunt Double and Standing Ovation can each win an episode on their own, which is the brief.

## A title screen with a menu (October 2, 2026)

The game used to open on the three save slots. It now opens on a front page: the name, a line-up of seven contestants who blink, and a menu.

- **Continue** goes straight into the save last played, and says which it is ("Save 1 · Season 8, episode 3"). It isn't there until there is a save.
- **New game** leads to the save slots, with the empty ones marked START HERE. A slot in use can be carried on or deleted from there. If every slot is in use it says so.
- **Load game** leads to the same slots, for carrying a save on. It isn't there with no saves.
- **Settings** is a page: volume, full screen, rooms in 3D or drawn, and the sound desk. They used to be a row of buttons under the slots. The pause menu keeps its own row.
- **Credits** is a page of its own, built from the handbook's credits so there is one list to keep. **Handbook** opens the handbook, and **Quit** quits.
- Esc on any page goes back to the front page. The studio's lights are behind all of it.

`tests/ui_shots.gd` shoots the front page and each page (`title.png`, `title_new.png`, `title_load.png`, `title_settings.png`, `title_credits.png`). Not in the 0.3.0 build.

## Version 0.3.0 (October 2, 2026)

Everything since 0.2.0, packaged: sound, index cards, the deck wall, the first day with Dot, a group of three, the close-up, hits and smashes, slower money, finales, the storyboard, the green room, sponsor logos, the defiance ladder and bribes. `tools/export.sh` now keeps only the current version's zips at the top of `builds/` and moves older ones to `builds/old/`.

The first day was brought up to date before the build: Priya Fenwick arrives Sullen, and in the second room Dot points at her monitor and says what defiance is, what feeds it and what takes it off. Her note on the casting call covers bribes, and her note on the storyboard points at the finale's rule. Fourteen steps.

## Defiance has a ladder, bribes have a price list, and logos go everywhere (October 2, 2026)

From the developer.

- **Defiance in three tiers.** A contestant used to do nothing below 2 defiance and then pick from one list of six acts. Now what they do depends on how far it has gone (`Content.DEFIANCE_TIERS`), and their monitor names the tier:
  - **Sullen (from 1):** they sulk (their own hits count 25% less for the room) or rally the group (everyone heals 2). A nuisance.
  - **Defiant (from 2):** they sabotage a card, shield someone from their next hit, steal the mic or cover a camera. The old list, without the run.
  - **Mutinous (from 4):** they make a run for it, stir up the others (everyone else's defiance rises by 1) or wreck two of your cards. New and nasty: a mutinous contestant feeds the group's unrest by themselves.
  The chance is still 20% a room for each point, up to 80%. The showdown still needs a star at 2.
- **A bribe takes one point off, and costs more each time.** It used to wipe a contestant's defiance for a flat $30. Now their first bribe is $10, their second $20, their third $30, for the rest of the season (`BRIBE_PRICE`, `BRIBE_STEP`). So keeping a small grudge small is cheap, and buying a mutinous star back down is not.
- **The Talent Agency's contracts make it easier:** Retainers is now 25% off bribes for each of two ranks (it was $10 off), and two new nodes follow Signing Bonuses: A Quiet Word (70 royalties: the first bribe at every casting call is free) and Golden Handcuffs (100: a bribe takes 2 off, not 1). 113 nodes in all.
- **The resistance tree is turned round.** The two nodes that switch defiance trouble off were the cheapest and came first: The Whisper Network (3 trust) and A Word in the Green Room (4). They are now the last nodes on their branches, at 14 and 10. The help comes first: Solidarity, Smuggled Bandages and A Mole in Legal from Wendell, then The Decoy, The Staff Exit and The Kill Switch. The Pirate Signal needs Solidarity, The Staff Exit and A Mole in Legal, so the road to the rebel ending is no longer through them. The whole tree costs 55 trust, from 45. The Whisper Network also stops the new sulking and wrecking. A save that already owns either node keeps it. The "this line is ours" beat now comes with Solidarity.
- **Sponsor logos** are on the sponsors' monitor beside each name, and on the ratings page beside every row a sponsor is behind (and what one asked for).

**Sim, 200 seasons.** The bots now bribe between episodes with what the shop leaves them (the cautious one every point it can, the gambler only to keep people out of Defiant):

| | cautious | gambler |
|---|---|---|
| A new showrunner | 55 | 39 |
| Everything unlocked | 98 | 66 |

Without bribing, the same bots are renewed in 26 and 43, and 90 and 51: so paying grudges off is worth about what a sponsor is, which it never was at $30 a wipe. They spend about $65 a season on it.

## A storyboard, a green room, logos, and dangerous nights with teeth (October 2, 2026)

From the developer, after a few seasons with the slower money ("money felt tight enough").

- **Dangerous episodes were easy.** A dangerous night now has two themes, not one: a risky theme and a nastier one on top. Two new nasty themes: Open Wounds (everyone starts the night bleeding 1) and Stage Fright (everyone is terrified all night). Sim, 200 seasons, always taking the dangerous night: a new showrunner is renewed in 35 seasons (cautious) and 43 (gambler), against 44 and 35 on regular nights, and with everything unlocked 83 and 77 against 88 and 69. The cautious bot loses two and a half times as many contestants on it. So it is now a gamble that suits a gambler, which is the idea. A person is still the test.
- **Procurement,** a sixth column on Your Desk, for when money is tight (111 nodes in all):
  - **The Blue Pencil** (50 royalties, three ranks): the shop cuts one card a season for free for each rank, with or without the Cutting Room.
  - **A Bulk Order** (70): the first card bought in every shop is half price.
  - **A Loyalty Card** (90): sponsors cost 25% less.
  - Trade Discount (10% off cards and sponsors, two ranks) was already on the tree, under The Books.
- **Tonight's episode is a storyboard.** Three sheets of paper taped to a cork board, written by hand: the idea's themes in marker, what they do in pen, the night's four rooms sketched as numbered frames in the rooms' colours, a yellow sticky note for the viewers already watching, and a red tick on the one being shot. "By way of" is gone: the frames show the route, and the two rooms that differ have their rules written under them.
- **The casting call is two places.** The green room, in green, with a sofa for every chair the desk has: the people coming back stand in it with their name, health, perk and the buttons that act on them (write out, bribe) underneath. An empty chair says so. Below it, the stage door, where the newcomers queue as before. Pick one and they appear in the green room with a NEW tag, so the group for the night can be read in one place.
- **Sponsors have logos.** Each of the 27 has a plate in its own colours with an emblem drawn from simple shapes (`scripts/ui/sponsor_art.gd`): a coffin, a tape measure, two dice, a megaphone. In the shop a sponsor is now a tile the size of a card with its logo across the top, and it no longer stretches to fill the row. `tests/ui_shots.gd` renders them all to `sponsors.png`.
- **The trees' column headings** sit on dark plates drawn over the links and the nodes' glow.
- **Looking round.** Left twice now turns you all the way round to your corner, as right twice already did, and each goes round its own way.
- The note about Channel 13 says "Turn around and click it."

## Slower money, a finale with a rule, and a choice of episode (October 2, 2026)

From the developer, after playing the first day.

**Fixed:**

- Dot says "I've got six other desks to mind" and "You've got 2 left", and her title is LEAD PRODUCER.
- **Speech bubbles could be unreadable** where they met the room's rule on the programme monitor: the rule was drawn over them. Bubbles are now on a layer above anything a screen writes across the stage, with a thin outline, so a bubble covers the words under it while it is up.
- **Blade Hall's pendulums merged into one shape** when they crossed: four copies, one colour, one depth. Each now hangs a little further back than the last, in its own shade of steel, with a dark edge behind it.

**Money comes slower.** An episode used to pay $1 per thousand viewers, so a 200,000-viewer first episode paid $200 against cards that cost $15 to $45: the whole shop, every time. It now pays four times the square root of the thousands watching (`Content.BUDGET_RATE`, `Content.budget_for`): 50,000 viewers is $28, 200,000 is $57, 500,000 is $89. That is one or two cards a shop, or a sponsor. Four times the viewers is twice the money, so a huge night still pays more, and the ratings monitor still counts it up as you play. Prices are unchanged.

**The season finale has a rule of its own.** Episode 5 used to get an ordinary executive order. It now gets one of eight finales (`Content.FINALES`), picked when the season starts and named on every page where you choose an episode, so there are four episodes to get ready for it:

| Finale | What it does |
|---|---|
| The Accountant | 1 less airtime in every room |
| The Walkout | your sponsors do nothing tonight |
| The Blackout | every camera is covered in the second and third rooms |
| The Reboot | being known counts for nothing |
| The Insurers | every death costs a quarter of the viewers |
| The Focus Group | no close-ups, and repeat hits in a room count 50% less each |
| The Record | the target is 30% higher |
| The Long Walk | everyone takes 2 damage on the way into every room |

Executive orders are now on episode 3 only. A finale is made of the same kind of keys as an order, plus new ones (the comment over `ORDER_EPISODES` in `content.gd` lists them), so a ninth is one line.

**A choice of episode.** After the casting call there is a new page, TONIGHT'S EPISODE, with three to pick from (`Season.routes`):

- **A regular episode:** no theme.
- **A risky episode:** a theme that makes the night harder, and 15% of the target already watching when it opens.
- **A dangerous episode:** a nastier theme, and 30%.

Each has its own pair of middle rooms, where the season has enough rooms to differ. There are ten themes (`Content.THEMES`): Grudge Night, Razor's Edge, The Lightning Round, Endurance Night and Camera Crew Strike are risky; The Marathon, Skeleton Crew, No Safety Net, A Jaded Crowd and Live from the Dark are dangerous. The night's theme is on the ratings monitor, and the System announces it. The finale has no choice: its page is the finale's rule, in full. The first day's first episode has none either. Dot has a last note on this page instead of on the casting call.

**Sim, 200 seasons.** Renewed seasons, cautious bot and gambler:

| | regular | always risky | always dangerous |
|---|---|---|---|
| A new showrunner | 44 and 35 | 39 and 44 | 46 and 51 |
| Everything unlocked | 88 and 69 | | 108 and 74 |

Before today's changes those were 46 and 44, and 105 and 81. So the game is a little harder on the regular route, mostly from the finale.

**What the sim can't tell us:**

- **Whether money is tight enough.** The bots only ever buy the sponsor and the cards that hurt, and finish a season with about $170 unspent either way. A person is the test: one or two things a shop is the aim.
- **Whether the dangerous route is priced right.** The bots do better on it, but half the dangerous themes cost a bot nothing: it sees through covered cameras, it never heals, and damage on the way into a room is spectacle to it. The head start was 25% and 50% and is already down to 15% and 30% because of this. If a person also finds the dangerous night a free lunch, the themes need teeth before the head start needs cutting again.

**Not built:** a finale *room* with its own set and rule. The finale's rule covers the whole episode, and it ends on the Finale Stage as before.

## The first outside playtest, and what it changed (October 2, 2026)

A tester who had never seen the game played it cold. What they said, in the order they said it:

1. There's little reason to target anyone but whoever pays the most right now. More randomness could mix it up.
2. They thought a room was one action, not three.
3. With several people in the group there's no reason to get everyone low: punish and heal one person.
4. Even after the handbook, it wasn't clear why a high-damage card beats a low-damage one.
5. "Airtime = energy" made sense after a while but wasn't communicated.
6. Scoring wasn't understood: does a 1-damage card count the same as an 8-damage one? Maybe a point score on each card.
7. An idea: weigh the team, not just each person added up.

And from the developer: a guided first episode; maybe fewer contestants at the start; maybe the audience tires of one contestant; and what is the reward for beating the target by a lot?

Most of it is one problem: **the game never said what a hit is worth**. Damage is spectacle and the finish multiplies all of it, so 8 damage is worth eight times 1, but nothing on screen said so. The handbook also told players to "pick one or two and work on them", which is the dull strategy the tester found.

**Built:**

- **What a hit is worth.** Point at a card and every contestant's monitor now has a second line: `WORTH +12K VIEWERS`, or a range when the roll decides (`WORTH -4K TO +70K`, the low end being the roll that kills them). It is the change in that contestant's gold number, with the gasp counted in. This answers 4 and 6 without a number printed on the card, because what a card is worth depends on who it lands on (`Episode.hit_worth`).
- **The audience tires of one face** (the developer's idea, and the answer to 1 and 3). Each hit on a contestant after their first in a room counts 25% less than the one before, down to 40%. Their monitor says OVEREXPOSED and the WORTH line shows it at once: the second blade on the same person is visibly worth less than the first on someone else. A new room is a fresh start. Numbers are `OVEREXPOSURE_PER_HIT` and `OVEREXPOSURE_FLOOR`.
- **Airtime says what it is.** The desk's small print now reads "A card costs the ● in its corner. Airtime refills in every room." In the control room, "refills every room" sits under the dots.
- **Viewers are money, and the screen says so.** The ratings monitor has a line under the bar: `PAYS $43 TO THE SHOP`, and until the target is met, how far there is to go. Budget was always $1 per thousand viewers with no cap, so beating the target by a lot already bought more. Nobody could see it.
- **A guided first episode.** First built as an orientation run by the System; rebuilt the same day as the first day, with a producer (below).
- **The handbook** no longer says to work on one or two. It has sections for overexposure and for viewers as money, and says what airtime is.

**Sim, 200 seasons** with overexposure in: everything unlocked, cautious renewed in 94 and gambler in 78 (96 and 74 before); a new profile, 46 and 52 (51 and 61). So it costs a new showrunner a little and nobody much, but the bots already spread their hits more than a person does. The real test is whether a person stops tunnelling on one contestant.

**Decided by the developer the same day, and built:**

- **A group of three, and chairs to unlock.** A new showrunner runs three contestants, not five. The Talent Agency has a new column, THE STAGE: A Fourth Chair (40 royalties) and A Fifth Chair (80). That makes 108 nodes. The network expects more of a fuller stage, so the targets are 80% of the old ones for three, 90% for four and unchanged for five (`Content.GROUP_TARGET_SCALE`). A season with no profile behind it (today's broadcast, the tests) has all five.
- **The close-up** (more randomness in who to hit). On the way into every room the cameras settle on one contestant at random, never the same one twice running: a viewfinder round them on the stage, CLOSE-UP on their monitor, a line on the programme monitor. Their hits count 50% more in that room (`Content.CLOSEUP_BONUS`). Someone on an ad break or with a covered camera isn't picked.
- **A hit and a smash** (the reward for beating the target). 150% of the target is A HIT: one free reroll in the shop that follows. 200% is A SMASH: the free reroll, and one more card on offer. The ratings monitor chases the next one while you play ("A HIT AT 48K"), the ratings page names the one you reached, and it is saved with the season. When card rarity exists, the smash's extra card becomes a guaranteed rare. Data: `Content.RATINGS_TIERS`.
- **Airtime lights up.** Point at a card (or pick one up) and the dots it would spend glow gold and pulse, on both desks. If there aren't enough, they all go red.
- **The first day** (replaces the orientation). Picking an empty save slot no longer opens the Network: you are at the desk, on air.
  - **Dot, your producer,** is a new character: bob, round glasses, cardigan, lanyard, headset. She is drawn like a contestant, in the corner over the sponsors' monitor, and she talks. The System still says her own lines on her own monitor.
  - **Three contestants are waiting** (`Content.FIRST_DAY_CAST`): Barry Thistlewood, Priya Fenwick, and Gus Pennywhistle, who is Lucky. There is no casting call before the first episode. The rooms are fixed (the Green Room, Blade Hall, the Splash Zone, the Finale Stage), one corridor has another desk's group in it, and there is no executive order, cut-in or audience favourite to distract.
  - **Each mechanic comes up as the episode reaches it.** The target, spectacle and the multiplier (three notes to read). A first card on the healthiest. Airtime. A card on Gus, which he dodges: the first hit on a Lucky contestant on the first day always misses (`"rigged_dodge"`), and Dot owns up to it. Reading WORTH, and the audience tiring of one face. NEXT ROOM. In the second room: the room's rule and the close-up, and then the desk is yours. A word in the corridor. A word in the last room about finishing low, the gasp and the bandage. Then a note from her on the ratings page (the shop, a hit and a smash) and one on the casting call (survivors, empty chairs), and she is gone.
  - While a step names a card, the desk plays nothing else. "I've done this before" sends her away at any point. Either way she never comes back on that save. A first day quit halfway starts again from the top.
  - The steps are data: `STEPS` and `NOTES` in `scripts/ui/orientation.gd`.

**Still open:**

- **Team scoring.** Wait for a playtest with overexposure and the close-up in. If the group still doesn't matter, add an ensemble bonus: +10% for every living contestant who finishes badly hurt or worse.
- **Points on the card.** The WORTH line is the answer for now. If testers still ask, print the average roll on the card ("≈5").

**Sim, 200 seasons, after all of it** (`balance_sim.gd -- 200 fresh`, with `chairs4` or `chairs5` for the bigger groups). Renewed seasons, cautious bot and gambler:

| | cautious | gambler |
|---|---|---|
| A new showrunner, three chairs | 46 | 44 |
| The same with a fourth chair | 66 | 53 |
| The same with a fifth | 66 | 78 |
| Everything unlocked, five chairs | 105 | 81 |

So three chairs is about where a new showrunner was before (46 and 52), and each chair is a real upgrade. The close-up is what lifted the five-chair numbers (they were 46 and 52 on a new profile, 94 and 78 unlocked): the bots always chase it.

**Something the sim shows about the tiers:** the early targets are so far under what a competent episode draws that the bots smash episodes 1 and 2 almost every time (about 95% and 85%), episode 3 a little over half the time, episode 4 a quarter to a half, and episode 5 one time in ten. So a hit or a smash only becomes something to push for from the third episode. If that feels like a participation prize early on, the fix is tiers that step up with the episode, or stiffer early targets.

**Not checked by a person:** how Dot's notes read at playing speed, whether twelve of them is too many, and how the airtime glow looks in motion.

## The shop shows cards, and the deck has a wall (October 2, 2026)

- **The shop's card offers are the cards themselves:** the same index cards as the hand, a little larger, each with its price on a sticker. One that can't be afforded is greyed; one that has been bought says BOUGHT.
- **The deck wall.** YOUR DECK in the shop opens a page with every card in the deck laid out in rows, sorted by kind, by name or by cost.
  - Click a card to see it at twice the size beside the wall, with what kind it is, what it costs to play and how many copies you hold.
  - **CUT THIS CARD** and **SEW A CARD INTO THIS** are buttons under it. When one can't be used it says why underneath: the service isn't unlocked, the budget is short, the deck is at its smallest, the card is already stitched.
  - Sewing: every other card on the wall then carries a sticker saying what it would add, the ones with nothing to give are greyed, and picking one shows the card the two would make before anything is paid.
  - The wall is where any later deck service goes (upgrading a card, copying one): each is a button under the close-up.
- Cutting used to happen the moment a card's chip was clicked. It now takes a click to look and a click to cut.

Not done: dragging cards about the wall. A deck has no order (it is shuffled every room), so there is nothing for a new position to mean yet; sorting is the only way they move.

## Index cards, and the sound notes (October 2, 2026)

**The cards are index cards,** the kind a writers' room pins to a board. The developer asked for hand-written cards in marker, with colour for the kind of card.

- A red line under the heading and blue rules below it. The name is in marker (Permanent Marker), what the card does is in pen (Patrick Hand), on the lines. Cost is dots in the top left, the card's mark in the top right. A card that can't be played has the reason in red marker; in the control room it is on a strip of tape.
- **The colour of the stock is the kind of card:** cream for a plain hit, blue for exact damage, violet for a wide roll, orange for hit-everyone, mint for a heal, yellow for shock, aqua for water, salmon for bleed, pink for defiance, tan for a card that changes the room. There are no rarities in the game, so colour means kind only.
- The same cards are on both desks, and the shop's offers and the deck's chips are in the same colours and hand, so a deck can be read at a glance.

**Sound notes from the developer's first listen,** all done:

- Buying on the Network's trees has its own, quieter sound (12 dB under a shop purchase).
- The music drops by 9 dB on the casting call.
- The episode's music starts the moment the episode does. It wasn't silence in the file: the tracks cross-faded over 1.2 seconds, which is silent for most of it. A new track now comes in at once, a little under its level, and the old one slips out. *Lobby Time* does open with 1.3 seconds of silence, which is skipped.
- The receipt note "in five different hands" now says what it meant: five people have each written "still here" in their own handwriting.

`tests/ui_shots.gd` no longer needs its window to be in front: Godot stops drawing a window hidden behind others, so the test keeps a small one on top in a corner and draws everything into viewports.

## Sound and music (October 2, 2026)

Every sound was a synthesised placeholder and there was no music. Now every moment has a real sound, there is music, and there is a page for choosing between them, because the one thing Claude can't do is listen.

- **A sound for every moment.** 28 cues (29 with the boo, below), from picking up a card to the show being cancelled: card sounds for the desk, a punch for a hit (lower for a big one), a cheer and a sax sting for exactly 1 HP, applause when the target is met, an announcer ("Ready", "Final round", "Congratulations", "Game over"), and stings for a death, a renewal, a cancellation and another desk cutting in.
- **Music,** fading from one track to the next: one for the title screen and the Network, one during an episode (it drops while the reel holds its breath), one between episodes.
- **The sound desk** (Esc, then SOUND DESK). Every cue is listed with what it is for. ◀ and ▶ step through everything it could be, each one playing as you land on it; a pick is saved at once and the game uses it from then on. ★ goes back to the game's pick. Any cue can be silence, and the old synthesised sounds are still on the list to compare.
- **Where the sounds come from.** Five of Kenney's sound packs in whole (about 430 sounds, so there is plenty to step through), sixteen crowd and drum-roll recordings from BigSoundBank cut to a few seconds each, three from OpenGameArt, and six tracks by Kevin MacLeod. All public domain except the music, which needs a credit: it is on a new last page of the handbook, and in `CREDITS.md`.
- **How the picks were made.** By file name, and by measurement: a script decoded each jingle and measured its length and whether its pitch rises or falls, so a rising one is the fanfare and a falling one is the death. Each cue's volume was set the same way, from its measured loudness. Nobody has heard any of it.
- **The gasp is real now.** The developer set up a Freesound API key, and 26 public-domain crowd reactions came in through it: sixteen gasps, five boos, groans, an "aww". The game's gasp is the most downloaded and best rated of them ("Crowd gasp", rated 4.8 by 193 people), a second one plays when someone dies, and a boo plays when the show is cancelled. That makes 29 cues. They were chosen by their ratings, not by ear.
- **Cost:** about 38 MB more in the project and in each build, 29 MB of it the six music tracks. Three of them will go once three are picked.

**The developer's picks (October 2, 2026),** made by ear on the sound desk and now the game's:

- A switch for buttons, a plate for a hit, a long recorded drumroll, a low tone for a miss. The card sounds, the stings, the cheer, the boo and the crowd at a death stayed as first chosen.
- **The gasp** is the crowd gasp, cut down to its first gasp: the recording gasped twice. The runner-up ("reaction") had over a second of dead air before it, which is gone too.
- **The System is a woman.** The announcer's four lines are the woman's voice, and that voice is the System's.
- **Music:** *Lobby Time* on the title screen and the Network, *Happy Happy Game Show* during an episode, *Local Forecast - Elevator* between episodes. The other three tracks are out of the project, which takes about 11 MB back.
- The volumes of the new picks were set by measurement again, so a few will sound louder or quieter than they did on the sound desk (the hit is louder, the buttons quieter).

## Every room is a set (October 1, 2026)

The developer liked flat contestants in a 3D room "for sure", so all fifteen rooms have a 3D set now. Each shows its rule, as the drawn rooms did.

| Room | What is in it |
|---|---|
| The Green Room | Sofa, television, bookcase, coffee machine. "REMEMBER: YOU SIGNED THE WAIVER" |
| Blade Hall | Four blades on pendulums swinging between the contestants, two saws turning, spikes along the wall |
| The Splash Zone | Water over the floor, a bath, a shower, pipes that drip |
| The Dark Corridor | One swinging bulb, and four pairs of eyes that blink |
| The Boiler Room | A tank, a furnace that flickers, pipes, two cogs turning |
| The Infirmary | Two beds, a drip stand, a heart monitor, a red cross |
| The Sponsor Lounge | Sofas, a bar with stools and drinks. "TONIGHT'S SUFFERING IS SPONSORED" |
| The Confessional | A wooden booth, a camera on a stand with a red light, candles. "TELL US EVERYTHING" |
| The Meat Locker | Hams, ribs and a fish swinging on hooks, blocks of ice, icicles, two fridges |
| The Viewing Gallery | Two rows of audience behind glass, shifting in their seats, and an APPLAUSE sign that blinks |
| The Prop Armoury | Weapon racks, swords and spears on the wall, blasters on a table, targets. "PROPS. PROBABLY." |
| The Ball Pit | Ninety balls, soft-play blocks, a slide. "SOFT PLAY (TERMS APPLY)" |
| The Chapel of Rest | A stained-glass window, an altar with candles, pews, a coffin |
| The Service Lift | Steel doors, a floor indicator blinking B3, a button panel, containers |
| The Finale Stage | Red curtains, a podium with a trophy, speakers, sweeping spotlights, FINALE in gold with chasing bulbs |

- **How a set is made.** A room is a list of props in `StageSet.SETS`: a model from a kit, a plain shape, a sign, a light, a scatter of balls or a row of audience, each with where it goes and, if it moves, how (swing, spin, bob, blink, drip, flicker). Adding to a room is adding a line.
- **Where the models come from.** 74 models from eight of Kenney's kits, all public domain, under 2 MB in all, listed in `CREDITS.md`. The blades, the booth, the tank, the lift, the stage and the audience are plain shapes built in code.
- **Frame rate.** The stage alone, at the control room's size, vsync off: the slowest room as a set ran at 83 frames a second (the Viewing Gallery), against 88 for the slowest drawn room. A room where nothing moves is rendered once; one where something does, on every other frame.
- **Not done:** the corridor between rooms (where encounters happen) is still drawn. ROOMS: DRAWN in the menu still shows the old drawn rooms.

## Flat contestants in rooms with depth (October 1, 2026)

The developer, on seeing the wardrobe drawn: "I like this art style more, I think I prefer it over the 3D contestants." So the contestants are 2D for good, with more life in their faces, and the rooms behind them can be 3D.

- **The contestants are drawn, everywhere.** The 3D Green Room is now a backdrop only: the furniture has depth, and the flat figures stand in front of it, like cut-outs on a set. The contestant model is no longer on the stage (it is still built and still in the screenshot test, in case the hall wants it).
- **Faces move.** Everyone blinks, on their own beat. Eyes glance about, and turn to whoever the reel is spinning on. Someone with enough defiance to act has angry brows; someone badly hurt has worried ones. A mouth opens and closes while its owner is talking.
- **They talk.** A speech bubble comes up by a contestant's mouth for a couple of seconds: walking into a room, taking a hit ("Not the face!"), being left at 1 HP ("Tell my cat I love her."), surviving a gasp, watching someone die, dodging, acting against the show, or just to fill a silence every 7 to 13 seconds. A type has its own small talk (office temps: "Per my last email..."), so do the rare arrivals (the ghost: "Boo.") and some perks (a Loyal contestant, hit: "Thank you, Network."). Never more than two bubbles at once, and none while the stage is hijacked. About 120 lines, in `Story.BARKS` and its neighbours.
- **The 3D room costs nothing now.** Nothing in it moves, so it is rendered when the room or its size changes and then left alone.
- The menu's switch is now ROOMS: 3D / DRAWN.

(Only the Green Room had a set at this point. The developer liked the mix, and the other fourteen followed: see above.)

## Who turns up (October 1, 2026)

The developer, after seeing the contestant as a model: the contestants need work. Make them vary wildly (hats, glasses, trousers, shirts, jackets, with easter eggs), let a skill tree unlock types of contestant who dress a certain way, let someone who makes it out come back in a later season, and let contestants be equipped with things that boost them, behind some progression. First versions of all four are in.

- **A wardrobe.** Every contestant has a look: one of 6 skin tones, 8 hair colours and 9 haircuts, maybe a beard, and a hat, glasses, a top, bottoms, a jacket and something extra, each in one of 14 colours. A hundred walk-ins come out as a hundred different outfits (it is a test). The look is rolled from the contestant's name and the season's seed, so it takes nothing from the season's dice and the same name looks different next season. It is saved with the contestant.
- **Rare arrivals.** About one contestant in 45 is something else: a traffic cone for a hat, a paper bag over the head, a sponsor's mascot, a ghost in a sheet, a crew member who took the wrong door, someone who ran Desk 04 until last season. Twelve of them, each with its own line.
- **The number is the identity now.** Clothes are any colour, so the bib carries the contestant's colour, and their monitor's number matches it.
- **One definition, three pictures.** A look is drawn by the same code on the stage's drawn figures, on the monitor portraits and on the 3D model, so they always agree. A casting call now shows each candidate as they will look.
- **Types of contestant** (the Talent Agency, two new columns: Open Calls and Street Casting). Six open calls each add a type to the cast: students, office temps, gym regulars, the loading dock, the bingo hall, drama school. A type dresses its own way (the loading dock wears hard hats and hi-vis) and, when someone of that type would have had no perk, half the time gives them one the type runs to (gym regulars are Tough or Hardy). So clothes tell you something. A new showrunner's cast is all walk-ins.
- **Coming back** (Where Are They Now, in the Casting column). The profile remembers up to 12 people who got out of a season alive: the finalists of a renewed season, anyone written out, anyone who escaped. With the node, one of them answers each casting call, up to 3 a season, rested, looking as they did, and already known to the audience (their hits count 20% more, or 40% for someone who has got out twice). If they die this time they don't come back again. Nobody comes back from today's broadcast.
- **Props** (the Talent Agency's Props column: The Prop Cupboard, The Stunt Coordinator, The Armoury Key). The shop offers one prop a visit. You buy it and hand it to a survivor, who carries it until they leave the show, one each, and you can see it on them. Six of the seven make the carrier count as having a perk on top of their own: Crash Helmet (Tough), Staff Lanyard (Loyal), Their Own Microphone (Ham), Lucky Rabbit's Foot (Lucky), Foam Sword (Dramatic), Prop Shield (Stubborn). The Padded Vest adds 5 health. They cost $20 to $50.
- **Numbers:** the Talent Agency has 24 nodes (from 14) and the five trees 106 in all. Sim, 200 seasons, everything unlocked: cautious renewed in 96, gambler in 74, butcher in 0 (86, 76 and 2 before: typed contestants have perks more often, and the perks they run to are mostly helpful). A new showrunner: 51 and 61, unchanged.

Not done, and worth knowing before playing it: the bots never buy a prop, so props are not in those numbers; props go to survivors only, not to newcomers at the casting call; and nobody has played any of this yet.

## Deeper upgrades and a visual tidy-up (October 1, 2026)

The build went up on itch.io for friends. While waiting for their feedback, the developer asked for a deeper upgrade tree and cleaner visuals.

**Upgrades**

- **Ranks.** Some upgrades can be bought more than once: Petty Cash, Late-Night Slots and Better Lawyers three times, Craft Services, The Physio, Severance, Retainers and Signing Bonuses twice. Each rank adds the effect again and costs 60% more than the one before. A box shows its ranks as pips (●●○) and the price of the next.
- **A fifth tree, Your Desk** (17 nodes), for how a season plays rather than what is in it:
  - *The desk:* +1 airtime in the first room, +1 card drawn per room, +1 airtime on the Finale Stage.
  - *The roll:* The Money Shot (exactly 1 HP pays 10% more, five ranks) and Reaction Shots (gasps pay 10% more, three ranks).
  - *The books:* more budget per viewer (three ranks), cheaper cards and sponsors (two ranks), a free reroll each shop visit, half-price cutting and stitching.
  - *The deck:* three changes to the deck every season starts with, and a sponsor already signed.
  - *The safety net:* a first target 20% lower, slower rival desks (three ranks), and A Stay of Execution: once a season (twice at rank 2), missing a target by less than 10% isn't a cancellation.
- That makes 95 nodes in five trees and 109 purchases to make with royalties, 8,600 royalties in all. Old saves keep what they own, at rank 1.

**Visuals**

- **The Network screen.** The tabs are the heading now (the old title is gone, which is what makes room for five). A box is coloured by what it adds, with a legend underneath: upgrades, cards, sponsors, places, formats. It is filled once owned, lit when the next purchase can be afforded, and dark until revealed.
- **Contestant monitors.** The multiplier is on the left and what it comes to is beside it in large figures, on one line. The small print under it says how to do better, and carries the gasp. Previews are short enough never to be cut off ("ON AN AD BREAK · CAN'T BE TARGETED").
- **Cue cards.** The name is at the top in gold, the cost is pips in the coloured band, and the rest of the card is what it does.
- **The ratings** are a table: who, how, how many, with the numbers in a column.
- **The help line** in the control room is one quiet line along the top of the wall. It used to sit under the cards.
- `tests/ui_shots.gd` now also captures both game screens mid-episode, the corridor, the shop, backstage and the handbook, which is how these were checked.

## Getting it to friends (October 1, 2026)

The plan is a build on itch.io for friends to try. Before that:

- **A title screen.** The game opens on it: three save slots, each saying what is in it (seasons aired and renewed, royalties, nodes owned, the season under way, when it was last played), with CONTINUE or NEW GAME, and DELETE behind a confirmation. Handbook, sound (100%, 60%, 30%, off), full screen and quit are along the bottom. The save that existed before slots becomes slot 1.
- **A pause menu on Esc,** from anywhere: resume, handbook, sound, full screen, save and go to the title screen, save and quit. Mid-episode it says that leaving restarts the episode from its casting call. Esc still puts a chosen card back first.
- **Builds.** `tools/export.sh` makes Windows, macOS and Linux zips in `builds/` from a clean copy of the project, without the development plugin, tests or docs. The game has an icon and a version (0.1.0, shown on the title screen). The Mac build has been booted; the Windows and Linux builds have not been run on a real machine. See `docs/RELEASING.md`.
- **Saving between episodes.** A season used to be saved only as an episode started, so closing the game in the shop replayed the episode just finished. It is now saved when an episode ends too, and again on the way out through the pause menu, and a game left in the shop comes back to the shop with its budget and its backstage event.

## Content pass (October 1, 2026)

The developer's call after the second playtest: "at this point we just need more content: more cards, more perks, more contestant names, more skill trees, more of just everything." What went in:

| | Before | Now |
|---|---|---|
| Cards | 35 | 53 |
| Perks | 7 | 16 |
| Sponsors | 19 | 26 |
| Rooms (middle) | 8 | 13 |
| Corridor encounters | 6 | 11 |
| Backstage events | 8 | 12 |
| Executive orders | 5 | 8 |
| Sponsor demands | 5 | 9 |
| Formats | 5 | 7 |
| Trees | 2 | 4 |
| Tree nodes | 43 | 78 |
| First names, surnames, quirks | 30, 20, 20 | 100, 70, 60 |

- **Two new trees, a tab each on the Network screen.** The Backlot (20 nodes) is content: card packs, rooms, corridors, backstage events, sponsors and two formats. The Talent Agency (14 nodes) is the cast: perks, bigger and better casting calls, healthier newcomers, cheaper contracts. Both cost royalties and each opens with its own root (30). The resistance gained two nodes: a mole in legal (a broken executive order costs half as much) and the decoy (another desk's cut-in never lands on anyone at 3 HP or less).
- **New card rules,** not only new numbers: The Finishing Touch (4 HP or less drops to exactly 1), Slow-Motion Replay (their last hit counts again), Encore (the last card played comes back), Cue Cards (draw 2), Overtime (+2 airtime for everyone's patience), Salt in the Wound (3 damage per point of bleeding), The Scapegoat and Pep Talk (move defiance around).
- **New perks** change more than damage: a Ham's gasps pay half as much again, a Stubborn contestant survives one lethal hit an episode at 1 HP, a Loyal one's defiance never rises, a Hothead arrives angry and pays more, a Beloved one's death pays double and angers everyone twice over, a Veteran arrives already known, a Hardy one heals double, plus Brittle and Conductive. They enter the cast through the Talent Agency's scouting nodes; a new showrunner's cast has only the original seven.
- **Casting:** Second Auditions sends a casting call back once for a fresh set, Headhunters makes the first candidate in each call already known, and nobody in a cast shares a name.
- **All new content sits behind the new trees,** so a new showrunner's season is unchanged (still 14 cards and 5 sponsors). Today's broadcast uses everything.
- **Sim, 200 seasons:** everything unlocked, cautious renewed in 86, gambler in 76, butcher in 2. A new showrunner: 51 and 61, as before.

Two things this pass broke, both found by the random-play test and fixed:

- **A crash.** With nine candidates on a casting call, the page could need a scrollbar; the scrollbar narrowed the page, the tiles reflowed into rows that fitted, the scrollbar went, the page widened, the rows grew, and so on for ever inside one frame, until the engine's message queue overflowed and Godot aborted. The scrollbar's width is now always reserved, the page is wider, and nine candidates fit in two rows. The test has a watchdog now: a frame that never finishes ends the run with a message instead of a crash report.
- **A stale pick in the shop** when the stitch service wasn't available: an out-of-range card index. The pick is dropped when the service or the deck changes.

## Where we are

The prototype answered its question: the developer played it and the core loop is fun. So the core verb stays (pick a card, pick a target, watch the roll) and the work from here deepens it instead of replacing it.

Reading the rules and the balance sim alongside that verdict, five things stand between "fun for one season" and "fun for fifty":

1. **The safest path is also the best one.** The jackpot pays for where a contestant ends, not for the risk taken to get there. Precision Laser (exactly 2) and Pit of Mild Regret let a careful player walk someone down to 1 HP with no chance of a kill. As players get better, the thrill turns into arithmetic.
2. **HP is the fuel, and survivors come back nearly empty.** A 20 HP contestant left at 1 HP heals to 7, so next episode they can take 6 damage before 1 HP, against 19 for a rookie. Then they become a star and sabotage you. Stars have no upside today, so the best move is to kill them, which is the opposite of the pitch ("your best ratings are also your biggest threat").
3. **Targets grow and output doesn't.** The cautious bot's median stays between 114k and 169k viewers from episode 1 to 5 while the target climbs from 40k to 200k. Nothing in a run compounds enough.
4. **Rooms are refills.** The four rooms differ in name only.
5. **The roll is instant and silent.** The moment the game is about has no build-up.

## How we build

- Every phase ends in a playable build and one question answered by playing it. The tower defense project was built in full before its core turned out to be boring; this one earns each layer.
- Rules first: new mechanics go into `scripts/game/` with tests and a sim run, then into the UI.
- Content stays data in `content.gd`, and every card, sponsor and room gets an unlock tier from the start, so the Network tree has things to hand out later.
- Low stress: no timers and no reflexes. The tension comes from the roll.

## The frame: one desk in a big control room

Decided by the developer (September 30, 2026): the game is played from a seat in a 3D control room. Other showrunners sit at desks like yours, watching their own walls. The production is much bigger than your desk: you run one small slice of the 100 contestants, and the rest are somebody else's.

**Your wall:**

- **Programme monitor:** the large one, showing the room your contestants are in.
- **Room feeds:** one CCTV per gauntlet room. You can see what's waiting in the next room before you send them in.
- **Vitals monitors:** one per contestant, with HP as a heart trace that goes ragged near 1 HP and flat at 0.
- **Ratings monitor:** the live viewer count and the episode target.
- **Sponsor monitor:** the ad slots. A sponsor's ident plays when its effect fires.
- **The desk:** the hand of cards, airtime, and the next-room button.

**The rest of the room:**

- **Other desks.** The "contestants left" count falls during your episode because other desks are losing people too. A board ranks the desks, and a desk that gets cancelled is an empty chair next episode.
- **Colleagues.** The showrunners near you talk, give tips, and later take sides.
- **Encounters.** Because the gauntlet is shared, your group runs into things that aren't yours: another desk's group, a straggler from a cancelled desk. You choose how the show handles it (phase 4).

**How it's built:** you stay seated, with a few fixed views (the wall, the desk, the room) rather than free movement. Each monitor shows a 2D panel rendered to a texture, cards are objects on the desk, and you pick a target by clicking their vitals monitor. The room starts as a greybox. Screen effects go on the feeds only; cards and numbers stay crisp.

## Phases

### 1. Make the roll a moment

**Question:** with a safe card in hand, do you play the risky one anyway?

This phase stays on the flat screen so the rule changes can be played within days.

**Playtest (October 1, 2026):** fun, but the answer to the question was mostly no. The developer played it safe and didn't get past the second episode, where the cautious bot passes 97% of the time. Two things follow. The gasp alone doesn't make risk tempting, so risk should become something a build pays for (chaos cards and sponsors in phase 2) rather than a rule that applies to everyone. And the bot's edge is focusing hits on one or two contestants, which the screen doesn't teach.

**Status (October 1, 2026):** built and played once. The gasp pays +2% of a contestant's payout per 1% of kill chance survived, and only if they finish the episode alive. Over 200 seasons the cautious bot is renewed in 75, the gambler in 91 (with 0.8 deaths an episode) and the butcher in 4. The sounds are synthesised placeholders nobody has listened to yet.

- **Gasp bonus.** Surviving a hit that could have killed pays extra spectacle, scaled by the chance it had to kill. The preview shows that chance as a percentage, not just "COULD DIE".
- **The roll plays out.** The number spins down, the HP bar drains, and a could-die roll holds a beat before it lands.
- **A live viewer count** that jumps with each hit, instead of one tally at the end.
- **First sounds:** drumroll, hit, crowd gasp, death sting, 1 HP fanfare.
- **The screen in panels.** Split `main.gd` into the panels that will become monitors (programme, vitals, ratings, sponsors, desk), so the control room phase moves them into the room instead of rewriting them.
- **Bot personalities in the sim:** cautious, gambler, and butcher (kills on purpose). The gambler should out-earn the cautious bot and the butcher should get cancelled; every later change is checked against all three.

### 2. A reason to plan the episode

**Question:** do two episodes with the same hand play differently?

Moved ahead of the control room after the first playtest: the loop needed variety and power more than a new frame.

**Status (October 1, 2026):** built, waiting on a playtest.

- An episode now runs the Green Room, two rooms drawn from eight, and the Finale Stage. The screen shows the current room's rule and the next room's.
- 32 cards, 16 sponsors and 8 perks. The low-HP reactions are perks (Pleader, Fainter, Jumpy), so you can see them before you commit.
- Statuses: bleed, wet and terrified, alongside chill.
- Each contestant's monitor shows how far down their next multiplier is, to teach focusing hits.
- Over 200 seasons the cautious bot is renewed in 55, the gambler in 65 and the butcher in 1. Both are lower than before the new content (75 and 91). The bots ignore every card that isn't a plain hit and buy sponsors blind, so they understate what a player can do; they do plan around bleeding and the Boiler Room.

- **Rooms with rules.** Each room draws one rule from a pool: single-target hits roll higher in Blade Hall, wet contestants take double from the next shock in the Splash Zone, every hit counts for more on the Finale Stage.
- **Rules you can see coming.** The next room's rule is on screen before you send them in. In the control room it becomes the thing you see on that room's CCTV feed (water on the floor, blades already swinging).
- **Statuses that tick between rooms.** Bleed (1 damage on entering each room) turns an early 1 HP into a liability; wet and fear set up combos.
- **Contestants react at low HP:** beg (free spotlight), faint (can't be hit this room), panic.
- **About 30 cards** (from 14), written around builds: precision (exact damage), chaos (wide ranges, coin flips, big gasp bonuses), yo-yo (heal and hurt again, since healing refuels spectacle), crowd (hit everyone), shock (deaths).
- **About 15 sponsors** (from 5), each pushing one build.

### 3. The control room

**Question:** does the same game feel better from the chair, and is it still easy to read?

**Status (October 1, 2026):** built as a greybox, waiting on a playtest.

- The game now opens in the room (`scenes/ControlRoom.tscn`). The flat screen is still there (`scenes/Main.tscn`) for comparison; both are driven by the same flow code.
- Your wall has eight monitors showing the same panels as the flat screen: ratings, programme (with the System's lower third) and sponsors on top, a monitor per contestant below. Cue cards stand on the desk, fanned toward the chair; you click a card, then a contestant's monitor.
- A and D look down the hall: five other desks with figures at glowing walls, a ranking board at the left end and the exit at the right. The other desks' numbers are made up and don't affect play yet.
- Between episodes, the ratings and the shop still come up as a flat overlay, not as something in the room.
- Frame rate on this Mac: 56 to 57 frames a second facing the wall and looking down the hall, measured with the game window in the background.

**Second pass (October 1, 2026), after the first look:** the developer wanted it to read as old TV sets, and wanted to see the contestants, "think Slay the Spire".

- The monitors are now tube sets: a casing with a chin for the camera label, knobs and a recording light, and curved glass with rounded corners, scanlines, grain and a burst of static when the room changes.
- The programme monitor shows the stage: the room drawn from simple shapes (one backdrop per room) with a figure for each contestant. Figures flinch while a roll spins on them, flash and get knocked back when hit, show damage numbers over their heads, slump when badly hurt, kneel at 1 HP and fall over when they die. They walk on as the backdrop slides when the group changes room. Clicking a figure targets them, the same as clicking their monitor.
- Each contestant's monitor carries their number in their suit colour, to match the figure.
- The System's line moved under the ratings monitor to give the stage the whole programme screen.
- The frame rate has not been re-measured since these changes (F3 shows it).

- **A greybox room:** your desk, your wall of monitors, and the seated views.
- **The panels on the monitors,** with a light CCTV treatment on the feeds (scanlines, camera label, timestamp).
- **Cards on the desk** and target picking on the vitals monitors.
- **Other desks as set dressing:** silhouettes lit by their own screens, and a desk ranking board on the far wall. They don't affect play yet.
- **A frame-rate check** on this Mac before anything else is added to the room.

### 4. A season worth 100 contestants

**Question:** do two seasons feel different, and does getting cancelled make you start another?

**Status (October 1, 2026):** built, waiting on a playtest.

- **Casting.** A season opens on a casting call, and every episode after the shop has one: pick the newcomers from two more candidates than there are places. Returning survivors can be written out (they go home alive) or bribed out of their defiance.
- **Stars pay.** Every episode survived makes a contestant's hits count 20% more. Defiant stars can now also rally the group, steal the mic (1 less airtime) or cover a camera, which turns that contestant's monitor to static for a room.
- **Shock fatigue.** Each death on your desk pays 80% of what the last one paid.
- **Encounters.** One corridor an episode (two from episode 3) stops the group at one of six encounters, each a choice. The stage shows the corridor, and an option that could kill someone names them.
- **Other desks matter.** Five rival desks air alongside you. After each episode the desk with the fewest viewers this season is cancelled, which can be you even if you hit the target. In the room, a cancelled desk goes dark and its chair empties.
- **Executive orders.** Episodes 3 and 5 come with one of five network rules.
- **Shop.** Reroll the offers (the price rises each time) and cut cards from the deck.
- **Retuned:** the later targets are steeper (130,000, 220,000 and 340,000) now that fame compounds, and the gasp pays +3% per 1% of kill chance, up from +2%.
- **Sim, 200 seasons:** cautious renewed in 76, gambler in 52, butcher in 1. The gambler out-earns the cautious bot in episodes 1 and 2 and falls behind from episode 3, because every death now also throws away a contestant's fame.

Everything on the list below is now built. Events between episodes, a rival showrunner playing hazards on your group and the finale showdown came later (see Backstage, Cut-ins and The showdown below).

**Added later (October 1, 2026):**

- **Stitching.** The shop will sew two cards from your deck together for $40: the second is destroyed and what it leaves on its target (chill, bleed, wet, terror, shock, a spotlight, lowest-or-highest rolls) goes into the first. A card can be stitched once.
- **Sponsor demands.** If you have a sponsor, one of them wants something each episode (no healing, a 1 HP finish, nobody dying, one hit of 8 or more, everyone hurt) and pays $20 to $30 into the budget if it gets it. The sponsor monitor shows the demand and whether it is met so far.
- **The audience's favourite.** Each episode one contestant is the favourite: their hits count 30% more, and if they die the episode loses 25% of its viewers. The targets went up a little with it (75,000, 140,000, 240,000 and 380,000 from episode 2).

- **Backstage.** Before the casting calls for episodes 2 and 4, something comes up behind the scenes and you pick how to handle it: an agent wanting a raise for your best-known contestant, a leak to the press, the crew's list of demands, a box from the prop department. The choices trade budget, healing, defiance, trust, a card for the deck, viewers already watching when the next episode opens, and the next target itself. Four events are in the starting pool and four more (fan mail, lunch with an executive, a call home, the medic's report) come from a new Network node, The Water Cooler. An event comes up once a season at most. Episodes 3 and 5 already bring an executive order, so every gap between episodes now has news.
- **Cut-ins: a roll you didn't choose.** From episode 3, one of the other desks cuts into your feed once an episode. As your group walks into one room, that showrunner plays a hazard on one of your contestants, picked at random: Pit of Mild Regret in episode 3, Swinging Blade in 4, Snapping Mimic in 5. It pays you like any hit, gasp included, and it can kill. You can see it coming: the room is marked ⚠ on the programme monitor from the start of the episode, the "up next" line gives the damage range, and anyone it could kill says so on their own monitor. When it lands, the reel spins as it does for your own cards. A shield or a sit-in can stop it.
- **The showdown.** In the season's last episode, if a star with 2 or more defiance is still alive, the angriest of them stops the group in the corridor before the Finale Stage and asks for the microphone. Give it to them (their defiance goes to 0, everyone else's falls by 1, 2 trust, 1 less airtime on the Finale Stage), settle it on air (they take 4-8 damage, +30,000 viewers, and a gasp if it could have killed them and didn't), or cut their mic (their hits count double on the Finale Stage, and their defiance rises by 2). It replaces whatever encounter was waiting in that corridor.
- **A defiance build.** A new Network node, Labour Relations, adds three cards and three sponsors that treat a grudge as something to spend. Hush Money takes 2 off a contestant's defiance. Make an Example deals 3-6 and takes 1 off everyone else's. Open Mic triples a contestant's hits for the room and adds 2 to their defiance. Riot Gear Rentals pays +4% viewers for every point of unrest when the episode ends, Good Cop Coffee Co. calms the angriest contestant by 1 in every room, and Pay-Per-View Uprisings pays 40,000 viewers when the group mutinies. That makes 35 cards, 19 sponsors and 32 nodes. Sim with it: cautious renewed in 92 of 200, gambler in 65, butcher in 2.
**Playtest notes, round two (October 1, 2026):** the developer found the contestant description missing, ad slots arbitrary, the two start buttons unexplained, stitching unclear, sit-ins meaningless and Lucky unbalanced. What changed:

- **The contestant description.** Hovering a contestant's monitor in the room shows a bubble under the wall with a line for each thing about them: their perk, their fame, what defiance does at their level, and a line for every mark and status on their monitor. It is wrapped to a fixed width. It used to spill off the screen: a wrapping label reports its height from the width it has had so far, which before its first layout is nothing, so the bubble came out thousands of pixels tall. It also hides under any dialog now. The flat screen still uses the tooltip.
- **Ad slots are a progression.** A new showrunner's season holds 1 sponsor. Regional Sales adds a second slot, National Sales a third and A Fourth Ad Slot the fourth. A season made without a profile (today's broadcast, the tests, the sim) has 3. The sponsor monitor says how many are used ("SPONSORS 1/4") and, while there are more to be had, where they come from. A shop sponsor you can't take says why on the tile: "NO FREE AD SLOT: YOU HAVE 1 OF 1".
- **Cutting and stitching are unlocks.** The Cutting Room and Wardrobe, on the craft branch, add them to the shop. Without them the shop shows the deck and says what unlocks the services. That moves Preferred Vendor, Celebrity Season and Shoestring Season one row down. The tree has 34 nodes.
- **Stitching, rebuilt.** The old rule (the kept card gains what the other leaves on its target) meant a stitched card could only take from or give to cards that left something, and a card could never be stitched twice, so after one stitch the choices dried up. Now the kept card also gains +1 damage if both cards deal damage, so any two hazard cards can be stitched. A stitched card still can't be stitched again, and the shop says so. The flow is: pick the card to keep; every other card in the deck then shows what it would add, and those with nothing to add are greyed with the reason as their tooltip; pick one; the shop shows the new card, how much airtime it costs and which card is destroyed; a button sews them together. The new card's text quotes its new damage.
- **The two ways into a season.** The Network shows START SEASON and TODAY'S BROADCAST side by side, each with a caption. The first is your show, with the cards, sponsors and perks your Network has unlocked, and what it earns buys more of the tree. The second is a one-off that is the same for every showrunner today, with everything unlocked and none of your perks, and a bonus for the first finish each day.
- **Sponsor segments replace sit-ins.** A sit-in made no sense. Instead, once you have a sponsor, it may borrow a popular contestant for a segment as the group enters a room (never the last): they are off the floor for that room, so nothing can be aimed at them, and the sponsor pays $10. One contestant a room at most. The chance is 6% for every episode survived, with the audience's favourite counting as 2 more, up to 30%, and the most popular is asked first. A contestant on a segment doesn't act against the show that room. The stage shows an AD BREAK board in front of them and their monitor says why they can't be targeted. The defiant acts are now sabotage, shield, rally, steal the mic, cover a camera, and run.
- **Lucky.** A Lucky contestant still dodges 25% of hits, but the crowd loves a near miss: a dodge now earns half the hit's spectacle. Their gasps are paid on the hit's chance of killing them if it lands, not on the lower odds after the dodge: a Lucky contestant facing a hit that kills on 60% of its rolls dies 45% of the time and gasps for 60%. Before, the dodge made every gasp a quarter smaller, so Lucky was worse for gambling.
- **Sim, 200 seasons, with all of this:** everything unlocked, cautious renewed in 85, gambler in 62, butcher in 2. A new showrunner, with one ad slot, no cutting and no stitching: cautious 49, gambler 59. That is a real drop from 100 and 92: episodes 1 to 3 are unchanged and the loss is in episodes 4 and 5, where a second and third slot matter. Both slots are cheap (30 and 55 royalties), so a second season will have them.

- **The handbook.** H opens the showrunner's handbook from anywhere: six pages (the job, the desk, the cast, defiance, the season, the Network) that explain every rule above. Its numbers are read from `content.gd` and `network.gd`, so it stays true when the game is retuned.
- **A shop fix.** Switching between cutting and stitching, or cutting a card, used to draw new offers for free. The offers now stay until you pay for new ones.
- **Sim, 200 seasons, with backstage, cut-ins and the showdown:** everything unlocked, cautious renewed in 90, gambler in 57, butcher in 0 (89 and 58 before the showdown); a new showrunner, 100, 92 and 0. The cautious bot always takes the quiet option backstage and the gambler the first it can pay for. Both keep everyone above the most a coming cut-in could do. Before cut-ins the numbers were 69 and 48, and 117 and 78: a cut-in is free spectacle for a group that is ready for it.

**Defiance pass (October 1, 2026), after a playtest:** the developer couldn't tell why cards went grey, and asked for defiance to be a bigger part of the game.

- **Anyone can be defiant,** not only stars. Everyone gains 1 when they watch someone die; a heal card eases 1; corridor choices and bribes move it as before. From 2, each point is a 20% chance per room that the contestant acts, up to 80%.
- **New acts:** (the sit-in described here was replaced by sponsor segments, below) and, from defiance 4, a run for it: land a hit on them in that room or they leave the show alive.
- **Unrest** is the group's defiance added up, shown as a meter on the stage. At 10 the group mutinies, once an episode: a strike (2 less airtime), a blackout (every camera covered) or a barricade (2 cards lost). Then everyone's defiance drops by 2.
- **Nothing happens silently now.** A card that can't be played says why along its foot (NEEDS 2 AIRTIME, BANNED BY ORDER). The airtime readout lists what changed it (-1 mic stolen, +1 Sponsor Lounge). Whatever a contestant does against the show goes up on the programme monitor for a few seconds, as well as in the System's line.
- **The System's line no longer spills.** Under the ratings monitor it has three rows, and a longer line is shown in pages.
- **Sim, 200 seasons:** cautious renewed in 85, gambler in 67, butcher in 0.

- **Casting.** Before each episode, pick the newcomers from a few candidates with visible HP, perks and quirks. The cast of 100 becomes a resource you spend, and other desks are spending it too.
- **Stars pay.** Fame multiplies a contestant's spectacle, so keeping a star alive is tempting and dangerous. More behaviours (rally the group, steal the mic, attempt an escape, cover a camera so a contestant's vitals go to static) and ways to answer them (bribe, write them out, a finale showdown).
- **Shock fatigue.** Each death in a season pays less than the last.
- **Encounters.** Between rooms, your group can run into something on a corridor feed, and you choose what the show does with it. Each choice trades between viewers now, HP, defiance, budget and how your colleagues see you.
  - *Another desk's group.* Let them fight (both groups take damage, big spectacle, real kill risk), swap a contestant, or steer them apart. While the groups share a room, the other showrunner can play hazards on your contestants: a roll you didn't choose.
  - *A straggler from a cancelled desk.* Your contestants want to help. Air the rescue as a heartwarming segment (viewers, and defiance rises), let them join the group, cut to commercial, or spring a trap on the rescuers.
  - Also: a camera blind spot, a sponsor stunt, contraband, a door that isn't on the floor plan.
- **Other desks matter.** The ranking board affects you: finishing bottom is its own way to get cancelled, and killing another desk's contestants pays you and costs you a colleague.
- **Executive episodes.** Mid-season and finale episodes bring a network executive, calling in on a monitor of their own, with a rule: "no fire this week", "the sponsor's nephew must survive", "someone dies tonight".
- **A deeper shop:** remove a card, reroll, and card mods (sew two cards together).
- Season length and the target curve get retuned here, once runs can compound.

### 5. The Network

**Question:** after a cancelled season, is there something you want to buy and a reason to come back tomorrow?

**Status (October 1, 2026):** built, waiting on a playtest.

- **The game now opens on the Network**, and every season ends there. A finished season, cancelled or renewed, pays royalties at once (1 per 10,000 viewers, plus 20 for a renewal).
- **Reruns.** The best three seasons sit in the back catalogue and earn royalties by the hour, for up to 8 hours away. A season's rate comes from its viewers and from how many contestants it left at exactly 1 HP. The Network tells you what came in while you were gone.
- **The tree** had 34 nodes in eight branches at this point (see the content pass at the top for the Backlot and the Talent Agency). You see one step ahead of what you own. It adds the cards, sponsors, rooms and encounters that used to be available from the start, improves every season's opening (budget, casting calls, hand, healing, shop, a fourth sponsor slot), grows the catalogue, and opens three formats.
- **A new showrunner starts with the prototype's pool:** 14 cards, 5 sponsors, two middle rooms and three encounters.
- **Formats:** Celebrity Season, Shoestring Season and Blood Sport.
- **The room:** S turns to a shelf behind the chair, with a set playing your reruns and a tape for each season in the catalogue.
- **The save** is one JSON file (`user://profile.json`). A season in progress is saved as each episode starts, so closing the game costs the episode you were in and no more. The Network offers to resume it, or to abandon it (it is then filed as cancelled).
- **A new showrunner's game is the gentlest.** With only the starting pool, the cautious bot is renewed in 118 of 200 seasons and the gambler in 85; with everything unlocked it is 86 and 47. Unlocks add variety and danger, not power alone.

- **Today's broadcast** (added October 1, 2026). The Network offers one season a day that is the same for every showrunner: the cast, rooms and shop come from the date, everything is unlocked, and none of your Network's perks apply. The first one you finish each day pays 15 royalties on top, plus 5 for each day in a row before it (up to 5 days). You can play it again the same day for a better score, and the Network shows your best. For a new showrunner it is also a look at the cards and rooms they haven't unlocked yet.

- **Your desk grows** (added later, see above): worn sets that get serviced, and a corner behind the chair that fills up as the trees do.

Not built: a better seat. The tree's unlocks are otherwise content, numbers and the things in the room.

- **A save file.**
- **Reruns.** Every finished season, renewed or cancelled, joins the back catalogue and earns while you're away, at a rate set by its best moments.
- **The Network tree:** large, branching and partly hidden. It unlocks cards, sponsors, room rules, sponsor slots, starting budget, executives, encounters and formats.
- **Your desk grows.** Unlocks are things in the room: you start at a cramped desk with a couple of worn-out sets, and the tree adds monitors, equipment and a better seat in the room. Reruns play on a set in the corner.
- **Formats:** season-level variants, such as a celebrity season where everyone starts as a star.
- **"While you were gone"** summary on return.

### 6. The turn

**Question:** do you want to know what the System is hiding?

**Status (October 1, 2026):** a first version is built, waiting on a playtest. It is a skeleton: nine beats and two endings, enough to find out whether the turn is worth more writing.

- **Trust.** The contestants give it for mercy: a quiet choice in a corridor, an episode nobody dies in, someone sent home alive, a runner you let go. Springing a trap loses it. It is banked when a season ends.
- **Story beats** arrive on the Network screen as notes, one at a time, when your record earns them: the green room's first note after season one, Dana at Desk 05 with advice from the top of the board, Wendell at Desk 02 once you have 3 trust, the System installing a camera over your desk after a renewal.
- **The resistance tree** is a second tab that Wendell's note opens, paid for in trust: six nodes that stop defiant contestants going after you, put a bandage in every opening hand, calm the group, improve healing and make escapes pay.
- **The hijacked line.** Once the contestants have Channel 13, they take the System's line in the third room of an episode, and every figure on the stage turns to look into the camera.
- **Colleagues.** Looking down the hall, Wendell and Dana each have a line over their desk that changes with your record, and nothing if their desk has been cancelled.
- **Two endings.** Loyal: buy Head of Programming, the node at the foot of the Network tree. Rebel: buy the Pirate Signal, then finish The Last Broadcast, a season that ends the moment anyone dies. Play carries on after either.
- **The System** greets a season with a line that follows your record, and the shop's receipts carry notes from the contestants as trust grows.

- **The kill switch** (added later, see above): once an episode, the plug can be pulled on a fatal roll before it airs.
- **Channel 13** (added later, see above): the set in your corner gets a channel that shouldn't exist, where the contestants tell you what the System is hiding.

- **Getting up from the desk** (added later, see above): each ending walks you out of your chair before its note.

Phase 6 is built. Walking around the room freely is in the parking lot.

- The System becomes a character whose lines follow your record, and stars start talking to you: notes left in the shop, a hijacked lower third.
- **The room has sides.** One colleague is the network's favourite, another is quietly helping the stars, and the System has a camera on all of you.
- **The resistance tree:** a second tree, paid for in trust earned by sparing stars, showing mercy in encounters and defying the network.
- **The wall misbehaves.** A hijacked feed, a star looking straight into the camera, a channel that shouldn't exist, and eventually getting up from the desk.
- Secrets and endings: stay loyal, or bring the show down.

### 7. The studio

**Status (October 1, 2026):** a first slice, the parts that could be checked by looking.

- **Portraits.** Each contestant's monitor shows their face and number, drawn as their figure on the stage is, and it changes with their health.
- **Card marks.** Every card carries a coloured band and a glyph for its kind: plain hit, exact damage, wide roll, hit-everyone, heal, shock, water, bleed, or a card that changes the room.
- **The hall.** Wendell and Dana are now recognisable figures, every desk has a sign, the rival walls have backs, and there are strip lights and ON AIR signs.
- **Frame rate** with all of it, in a 1278 by 799 window: 64 frames a second facing the wall, 128 looking down the hall.

- **The first Blender models.** The showrunners at the other desks are modelled and animated through the pipeline (`tools/blender/showrunner.py`): a seated figure with an idle loop, in three versions (Wendell, Dana and everyone else).

Still to do: everything that needs ears, and most of the art. The sounds are still synthesised placeholders nobody has listened to and there is no music. The room itself is still primitives and the stage is drawn shapes.

**The studio, second slice (October 1, 2026):** the developer went looking for free assets. The rule that came out of it: free outside assets are welcome, and we build our own where none fits or the look is wrong. `docs/ASSETS.md` has the list (models, sound, music), what is in so far, and the order to bring the rest in.

- **The contestant is a model** (`tools/blender/contestant.py`, `scripts/models/contestant_figure.gd`): the drawn figure in 3D, with its suit, bib, haircuts and faces, and ten animations (idle, walk, run, brace, hit, low, brink, death, cheer, still). One 210 KB file serves every contestant. A free mannequin was tried first and turned down.
- **The Green Room is a 3D set,** on the programme monitor and the flat screen: the feel test this phase's open question asked for. The furniture is Kenney's Furniture Kit (CC0), recoloured. Only that room has a set; the others are drawn, and so are the figures while they walk between rooms. Health, marks and floating numbers are drawn over the picture as before. STAGE: 3D / DRAWN in the menu switches it off. (Since changed: the figures are drawn, and the set is the room behind them. See "Flat contestants in rooms with depth".)
- **Frame rate:** with vsync off, both screens stayed above 110 frames a second with the set showing. The set is redrawn every other frame at a low resolution.
- **Next:** the developer plays it. If a 3D feed is worth it, the other fourteen rooms get sets one at a time, then sound.

- 3D rooms, contestants and hazards inside the feeds, through the Blender pipeline. CCTV is forgiving: fixed cameras, low resolution and a low frame rate suit placeholder models and this Mac's GPU.
- The control room's art pass: the greybox becomes a place, and colleagues become characters you can recognise.
- Card art, contestant portraits, music and the full sound pass (phase 1 only adds the sounds the roll needs).

## Parking lot

Ideas without a phase yet:

- Contestant relationships: rivals and couples, where one's death changes the other.
- **Open calls that matter in play.** Today the Talent Agency's open calls (the loading dock, the bingo hall, ...) only shape a newcomer's perk odds and clothes, so the casting call no longer names them. They could become a reason to cast together: two or more from the same call bond (a loading-dock crew draws a card more a room, a bingo-hall table heals each other a little), or a call carries a small bonus of its own. Then the call is worth showing again.
- Calling the roll: bet on the result before it lands for a bonus.
- **Combos.** Built and taken out again on October 3, 2026, to be thought through. The first try named the set-up and payoff pairs the cards already have (wet then shock, chilled then any hit, bleeding then Salt in the Wound, terrified then a wide roll, a spotlight then any hit, a room bonus then a hit-everyone card) and paid 25% more spectacle for each. In the sim they came once every four to eight cards. What was wrong with it:
  - Many weren't the player's doing: the Finale Stage's bonus made every hit-everyone card one, the Confessional, the Dark Corridor, Stage Fright and the Splash Zone set people up without a card.
  - A set-up that lasts the room (a spotlight, terror, a room bonus) made the same combo on every hit after it, each with a shout and a line.
  - Combos whose set-up gets used up (wet, chill, salt on bleeding) were fine.
  Ideas for next time: only a set-up played from the hand counts, and the combo uses it up; make a fuss the first time each lands in an episode and not after; or something different altogether (a room streak for hitting different contestants, or Balatro-style recipes of card kinds).
- Trading with colleagues: a card, a contestant, a favour.
- **A ratings war** (Inscryption's scales): an episode, or a format, where your desk and a rival's share one meter and every hit tips it.
- **In memoriam:** a star who dies can come back in later seasons as a card made from them (Inscryption's death cards). Your seasons write the card pool.
- **Stars who bring their own cards** (Cobalt Core): one or two cards in the deck for as long as that star is in the group.
- **The Network remembers:** a line from Wendell, Dana or the System about exactly what happened last season ("You let the Lucky one run. Twice."), as Hades does after every death.
- Standing up and walking around the control room, as in Inscryption. The seat you've upgraded becomes something you can see, and the room can hold game-changing items and puzzles. Phase 6's "getting up from the desk" would start here.

## Open questions

- How steep should shock fatigue be, and should a death ever be the right call?
- Does a season stay at five episodes once casting and executives exist?
- Is the episode target a fixed number, a place on the desk ranking, or both?
- How often do encounters happen: every corridor, or one or two an episode?
- Does one 3D room feed come early as a feel experiment, or wait for phase 7?
