---
name: playtest-report
description: Turn the developer's notes from playing Don't Get Cancelled into a structured playtest report, answering the roadmap's open questions, or, before a session, list what to watch for. Use when the developer says they played a build, pastes play notes or feedback (their own or a friend's), asks to write up a playtest, or asks what to look out for in the next one.
---

# Playtest report

A playtest is how this project answers the questions a sim can't: does the held breath feel earned, is the wall readable, is a page one too many. Each roadmap entry ends with those questions ("What the sims can't say", "For the developer", the "State of the build" list). This skill turns notes from play into answers to them, and keeps what was found where the next piece of work will see it.

Two modes. Pick by what the developer gave you:

- **Before a session** (no notes, "what should I look for?"): build the checklist in step 1 and stop there. Keep it short enough to have open while playing: the ten or so questions that matter most for what has changed since the last playtest.
- **After a session** (notes, pasted or in a file, or feedback from someone else): the whole of it.

## 1. Gather the open questions

Read, newest first:

- `docs/ROADMAP.md`: the entries since the last playtest report (`docs/playtests/`, by date), and in each its "What the sims can't say", "For the developer" and "Still to do" lines; the "State of the build" playtest questions.
- `docs/DESIGN.md`: "Open questions".
- `docs/research/PRINCIPLES.md`: the three feelings we design for (principle 10): **the held breath**, **the slow turn**, **a world that grows**.

List each question with the entry it came from. These are what the report has to answer.

## 2. Read the notes, and sort them

Go through the notes once for each of these, and put every observation in exactly one place:

1. **Answers to the open questions.** For each question from step 1: what the notes say about it, quoted or closely paraphrased, and a verdict (yes / no / mixed). **If the notes don't speak to a question, say "not covered".** Don't infer an answer from something nearby: an unanswered question is the next session's checklist, and a guessed answer hides it.
2. **Bugs:** something broke rather than played badly (a crash, a stall, a wrong number, a page that won't close, text that doesn't fit). For each: what happened, on which screen (the control room or the flat screen), and how to make it happen again if the notes say. Note the build (the commit or version, if given).
3. **Feel**, by the three feelings: where the held breath landed or fell flat, where the player felt complicit or wanted to rebel, where the world felt like it grew. Moments of delight go here too.
4. **Confusion:** what the player didn't understand, and what they did about it (opened the handbook, guessed, gave up). Name the monitor or page. This is principle 11 (telegraph threats) and checklist question 9 (what it costs the screen).
5. **Balance:** too easy, too hard, a dead card, a must-play, a strategy that always wins. These go to the `design-review` skill and the sims before anything is tuned: a feeling about a number is a place to look, not a measurement.
6. **Polish:** friction that blocks nothing (a sound, a delay, a layout).

**Keep the problem apart from the suggested fix** (principle 13: players are good at finding problems and bad at solving them). Write down what the player said should change, but under the problem it was about, marked as their suggestion.

Note what the session didn't reach (a format, a tree, the ending, the first day) so nobody reads silence as approval.

## 3. Write the report

Write it to `docs/playtests/YYYY-MM-DD.md` (the date played; add `-name` for someone else's session), in the house style: plain sentences, short sections, no scoring scales. The shape:

```markdown
# Playtest, <date> (<who>, <build>)

<One paragraph: what was played (how many seasons or episodes, which screen, a new or an established save) and the one-line verdict.>

## The questions
| Question (from) | Answer | What the notes say |
|---|---|---|

## Bugs
## How it felt
## Where it confused
## Balance (to measure, not yet tuned)
## Polish
## Not reached this time
## What to do next
<Three at most, most important first, each pointing at a roadmap phase or a fix.>
```

## 4. Put it where the work will see it

- Add a short line to each roadmap entry whose questions were answered: "**Playtest (date):** <the answer in a sentence>. See `docs/playtests/<file>`."
- A question still open stays open; don't rewrite it as answered.
- An open question in `DESIGN.md` that the playtest settled: move it to "Decided" only if the developer agrees.
- Offer to fix the bugs (small, clear ones can be fixed straight away, with a rule check or a smoke check for each) and to take the balance points through `design-review`.

Don't change the game's rules or numbers from a playtest report alone: measure first.
