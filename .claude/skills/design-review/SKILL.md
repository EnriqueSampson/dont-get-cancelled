---
name: design-review
description: Review a proposed game-design change for Don't Get Cancelled (a new card, rule, sponsor, node, format or system) against the project's design principles, and measure it with the balance sims before and after. Use when the developer proposes a mechanic, asks "is this a good idea", asks for balancing or tuning, or before building anything that changes how an episode or a season plays.
---

# Design review

A review answers one question: does this change make the game more fun *and* keep it strategic and challenging? It ends in a short written verdict for the roadmap entry, backed by numbers.

## 1. Read first

- `docs/DESIGN.md` (what's decided), the top of `docs/ROADMAP.md` (the state of the build and what's next), `docs/research/PRINCIPLES.md` (the principles and the checklist) and `docs/research/LOOP_REVIEW.md` (what the sims say about the loop today).
- If the idea borrows from another game, the matching note in `docs/research/` (`BALATRO.md`, `SLAY_THE_SPIRE.md`, `SLAY_THE_SPIRE_2.md`, `INSCRYPTION.md`, `OTHER_GAMES.md`) and `IDEAS.md` (it may already be parked, with a reason).

## 2. Answer the checklist

From `PRINCIPLES.md`, in a sentence each:

1. What feeling is it for: the held breath, the slow turn, or a world that grows?
2. What decision does it add, and when is each option right?
3. Is its randomness before or after the choice, and what can the player do about it?
4. Does it make the fun strategy more correct, or the safe one?
5. Can it compound with the rest of a build?
6. Can the player see it coming, in a few words on the right monitor?
7. What does a new showrunner see, and what does a veteran?
8. Is it data (`content.gd`, `network.gd`), not a special case?
9. What does it cost the screen?

A "no" isn't a veto; it's what the roadmap entry has to address.

## 3. Measure it

Run these before the change (on the current code) and after, and compare:

```sh
godot --headless --path . --script res://tests/balance_sim.gd -- 120 fresh      # three simple bots, fast
godot --headless --path . --script res://tests/loop_report.gd -- 40 fresh risk=0     # the planner, never risking a kill
godot --headless --path . --script res://tests/loop_report.gd -- 40 fresh risk=0.35  # the planner, taking small gambles
```

Add `pitch`, a deck id (`wired`, `slowburn`, `surgeons`, `rollers`, `crowd`), `risky`/`dangerous`, or drop `fresh` (everything unlocked) when the change touches those. `godot` may be `/usr/local/bin/godot` in a cloud session; on the developer's Mac it is `~/Downloads/Godot.app/Contents/MacOS/Godot`.

Read, in this order:

- **Renewals** and each episode's median against its target (is the season's shape right: no free early episodes, no finale cliff?).
- **Risk:** does the `risk=0.35` run renew at least as often as `risk=0`? If caution still wins, the change hasn't helped principle 1.
- **The card table:** a new card should be played a fair share of the times it's in hand (roughly 15-60%); under 10% is a dead card, over 80% a must-play. Edge says what a set-up or heal is really worth.
- **Choices:** the share of contested decisions, and how many are obvious (best beats next by >35%).
- **Viewer sources:** what share comes from the 1 HP jackpot, gasps, deaths. The pitch wants the jackpot and gasps to dominate.
- **Variety:** how much two seasons' final decks overlap (lower is more varied).

Numbers point at where to look; they don't decide. A bot is not a person (`PRINCIPLES.md`, 14).

## 4. Write it up

In the roadmap entry for the change (the house style: plain sentences, what changed and why, the sim numbers in a small table, what the sim can't tell us), and if the idea is parked instead, a line in `docs/research/IDEAS.md` with the reason.
