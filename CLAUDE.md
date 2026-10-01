# CLAUDE.md

Throwaway prototype of **Don't Get Cancelled**: a single-player roguelike card game on a deadly game show, in Godot 4.7.2 (GL Compatibility; keep it for older Intel Macs). The player is the network's loyal showrunner: deal damage for ratings but keep contestants alive, ideally at 1 HP. It tests one question: is pushing someone to 1 HP thrilling? Keep it small and disposable until it answers that.

## Commands

`godot` means `~/Downloads/Godot.app/Contents/MacOS/Godot`.

```sh
godot --path .                                                 # play
godot --headless --path . --script res://tests/run_tests.gd    # rule checks; exit code = failures
godot --headless --path . --script res://tests/balance_sim.gd  # cautious bot over 200 seasons
godot --headless --path . --import                             # after adding a class_name script
```

This project treats "type inferred from a Variant" as an error: give such variables explicit types.

## Layout

- `scripts/game/` holds the rules, with no UI:
  - `content.gd`: every card, sponsor, perk and number;
  - `contestant.gd`;
  - `cast_generator.gd`: the 100-contestant cast;
  - `episode.gd`: rooms, hand, airtime and hits. Actions return event dictionaries for the UI.
  - `season.gd`: episodes, targets, budget and shop;
  - `system_voice.gd`: the System's lines.
- `scripts/ui/main.gd` builds the whole screen in code.
- `scripts/ui/broadcast/` holds the broadcast look (theme, studio backdrop, LIVE badge, System lower third). It's copied from the tower defense project at `~/tower-defense-roguelike`, so changes here don't flow back.

## Tone and content rules

- Contestants are "contestants", never "crawlers".
- Sponsors and copy are invented: no real brands, and no names or plot points from *Dungeon Crawler Carl*.
- The System loves the showrunner as long as the numbers go up. Stars slowly turn against the network.
