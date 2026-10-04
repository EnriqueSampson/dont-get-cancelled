# The One-Man Show: design notes

**Updated:** October 4, 2026

The One-Man Show is a prototype format on the branch `one-man-show`: one contestant, played on his body and his nerve, with a will of his own and a story he remembers across clones. `ROADMAP.md` has what is built and the numbers; `DESIGN.md` has why. This file is what comes next: two systems to build (quirks, and what happens when his nerve runs out) and the decisions already made on the rest.

## Decided so far

- **Layout:** the control room cut down to three big screens (his vitals, the show, the next room), the cards on the desk, Wendell and Dana at the edges. **His file** lies on the desk and opens over the wall: his meters explained, his quirks, what he remembers. The episode screen stays at two bars and his intent; the depth lives in the file. (Mockups: the "One-Man Show Layouts" design canvas, artboards B and "B + dossier".)
- **Both games in one build.** The group game stays as it is. Everything for him is switched on by the format, so a playtest build can offer both.
- **His look** starts as the default (black hair, a plain blue shirt) and changes through a mix of story beats, the shop and the Network trees.
- **His will** should grow: more intents, and less predictable.
- **The story** needs expanding.
- **Two tutorials:** his own the first time you play the One-Man Show, and Dot's first day the first time you play a standard season.

## 1. Quirks

Darkest Dungeon's heroes become people through quirks: lasting traits, good and bad, that come from what happened to them. His file is built around them, so they come first.

**What a quirk is:** a name, one small rule, and the line that says how he got it ("Got it panicking in the Dark Corridor, episode 2"). Some help you, some hurt, a few do both.

**How he gets them:** from what happens to him, never at random and never bought. Each quirk has a trigger, checked when an episode ends (or when the moment happens). Starting set:

| Quirk | Rule | How he gets it |
|---|---|---|
| Afraid of the Dark | -1 nerve entering a dark room | breaks in a dark room |
| Flinches | frights take 1 more nerve | breaks twice in one season |
| Resentful | trust from kindness is halved | stopped from running twice |
| Glass Jaw | hits on him deal +1 | dies to a single hit of 6 or more |
| Butterfingers | one fewer card in the first hand | his breaking point tears up your cards |
| Showboat | laughs count +25%, kindness earns no trust | three laughs at his expense in one season |
| Daredevil | survives a hit with a 30% or more kill chance: nerve +2 | survives three such hits, ever |
| Thick Skin | the first fright each room takes 1 less | rises at his breaking point (below) |
| Old Hand | +2 nerve | reaches the finale alive three times |
| Trusts the Ceiling | trust can't fall below 0 | told the truth in three talks |

**And some bad ones that are funny** (the developer's), because a bad quirk should be a story as well as a cost:

| Quirk | Rule | How he gets it |
|---|---|---|
| Mute | he won't speak: no lines on the stage, and no talks | his mic cut three times in one season |
| Return to Monkey | he goes through the rest of the run hunched over like a gorilla; now and then (1 room in 4) he eats a banana (+3 HP) and you get a **Banana Peel** card (1 damage: he steps on it and falls, and the audience roars) | breaks at 3 HP or less |

**Limits:** three good and three bad at a time, as in Darkest Dungeon's five and five but smaller. A new one past the limit replaces the oldest of its kind, and the file says so. No locking.

**They outlast seasons, and mostly outlast clones** (decided October 4). Alive at the end of a season, he keeps every quirk. When he dies, at least one leaves with the old body, and the rest may stay: **bad quirks are stickier than good ones** (each good one leaves with a 50% chance, each bad one 25%; if none leaves that way, one does anyway, twice as likely a good one). The man you play in season six is someone the first five made.

**Getting rid of a bad one:** for royalties, between seasons, on the Network screen (a price that rises each time); some talks offer to; and a few good quirks cancel a bad one of the same kind (Thick Skin ends Flinches). The Network screen becomes more of a backstage for this; how far to take that is parked in `research/IDEAS.md` ("The parking lot").

**Data:** `Solo.QUIRKS`, `{id: {name, text, good, trigger, ...effect keys}}`, with the effects in keys the episode already reads where possible (nerve on entering a room, spectacle by card kind, fright and heal amounts, trust gains). `Season.solo_record["quirks"]` holds them, with the line about how each was earned.

## 2. The breaking point (nerve at 0)

Today a panic is one of four bad things at random. Darkest Dungeon's version is better: at the limit the hero makes a **resolve check**, and usually breaks (an affliction), but sometimes **rises** (a virtue). That turns nerve 0 from a penalty into a gamble, and gives the held breath a second place to live.

**When a fright takes the last of his nerve, he breaks or he rises:**

- **The odds** (a starting point, to playtest): 25% that he rises, +5% for every point of trust above 0, and quirks move it (Daredevil +10%, Flinches -10%). The preview says it before you play: "AT 0: 35% HE RISES · 65% HE BREAKS".
- **Breaks** (as now): bolts (the room is over), breaks down (spectacle, trust -1), lashes out (two cards torn up), curls up (nothing reaches him this room). A break has a 1 in 3 chance of leaving a bad quirk that fits it.
- **Rises** (new): **Stands His Ground** (nerve back to full, and his hits count double this room), **Plays to the Gallery** (buzz +25%), **Gets Lucky** (the next hit that would kill him leaves him at 1 HP instead), **Takes Charge** (+1 airtime this room). A rise has a 1 in 3 chance of leaving a good quirk.
- **After either,** his nerve comes back to 4 as now, or to full after Stands His Ground.
- **Words:** "panic" becomes "his breaking point" on screen; BREAKS and RISES are what the stage shouts.

## 3. His look

He wears the default until something changes it, from three places:

- **The story:** some memories come with a piece (the back office: a lanyard from the files; outside: a raincoat).
- **The shop:** clothes as props. Props already carry small effects (`Content.GEAR`), so some clothes do something and some are only for show.
- **The Network trees:** whole outfits unlocked for him.

You dress him from his file. At low trust he may refuse to wear what you picked: one more place his will shows.

## 4. His will

- **More intents,** including ones that belong to a room (praying in the Chapel, raiding the Studio Kitchen) and ones that offer you something ("he'll take the next hit for the show if you give him a card": a bargain).
- **Less predictable:**
  - At low trust you see a **hunch** ("he might run, or sulk") instead of the exact intent.
  - A fright partway through a room can **change his mind**, and the monitor says so.

  What he could do stays visible. Only which one is uncertain, so it's a puzzle to read rather than a tax.

## 5. The story

To expand. Today there are six talks and six memories, ending at "outside". Still needed:

- An ending, or a few.
- More talks, and Wendell and Dana with arcs of their own.
- Branching paths in the gauntlet that he learns across runs.
- The duel: a room shared with another desk's contestant, on one meter.

## 6. Tutorials

- **A new save** goes to the Network with the two shows offered side by side. Whichever you start first teaches itself.
- **His first day:** Dot again, on the new layout, in about ten steps:
  1. His monitor.
  2. His intent.
  3. A fright.
  4. The edge of his nerve.
  5. A kindness.
  6. The next room.
  7. A talk.
  8. Opening his file.
- **Dot's first day** for the group game stays as it is, the first time you play a standard season.

## The order to build in

1. Quirks and the breaking point: the rules, the sims (`loop_report.gd -- oneman carry`), and the file page. **Built October 4** (the rules, and quirks on the monitors, the results page and the Network; the file page comes with the layout): see the roadmap.
2. The layout: three screens and his file, for his format only. **Built October 4.**
3. His tutorial, and the new save's choice of show. **Built October 4.**
4. His will, his look, and the story, in that order. **Built October 4** (the story to a first pair of endings; branching paths and the duel still to come).

Then a playtest build with both games.

## The checklist (`research/PRINCIPLES.md`)

| | Quirks | The breaking point |
|---|---|---|
| Feeling | a world that grows: he becomes someone | the held breath |
| Decision | whether to risk the moments that earn them; whether to pay to remove one | whether to push him to 0, knowing the odds |
| Randomness | earned by what you did, not rolled (the 1 in 3 after a break or rise excepted) | the check is after the choice, but its odds are on the preview, and trust and quirks move them |
| Fun strategy more correct? | good quirks come from risk (Daredevil, Thick Skin) | a rise is the upside that makes riding his nerve worth it |
| Compounds | yes, across seasons | through quirks and trust |
| Seen coming | the file, and a stamp when one is new | "35% HE RISES" on the preview |
| New player / veteran | none at first / a man with a history | the same rule, better odds as trust grows |
| Data | `Solo.QUIRKS` | `Solo.RISES`, `Solo.BREAKS` |
| Screen cost | none in an episode; a page in the file | one line on the preview |

## Answered (October 4)

- Bad quirks are stickier than good ones.
- No locking. A death takes at least one quirk; surviving a season keeps them all; removing one costs royalties between seasons.
- 25% plus trust to rise is the starting point; playtesting will tell.
