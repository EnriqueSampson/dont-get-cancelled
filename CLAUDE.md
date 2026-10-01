# CLAUDE.md

Throwaway prototype of **Don't Get Cancelled**: a single-player roguelike card game on a deadly game show, in Godot 4.7.2 (GL Compatibility; keep it for older Intel Macs). The player is the network's loyal showrunner: deal damage for ratings but keep contestants alive, ideally at 1 HP. It tests one question: is pushing someone to 1 HP thrilling? Keep it small and disposable until it answers that. The concept, what's decided, the planned layers and the open questions are in `docs/DESIGN.md`: read it before design work.

## Commands

`godot` means `~/Downloads/Godot.app/Contents/MacOS/Godot`.

```sh
godot --path .                                                 # play
godot --headless --path . --script res://tests/run_tests.gd    # rule checks; exit code = failures
godot --headless --path . --script res://tests/balance_sim.gd  # cautious bot over 200 seasons
godot --headless --path . --import                             # after adding a class_name script
```

This project treats "type inferred from a Variant" as an error: give such variables explicit types.

## Tooling

- **Godot AI MCP** (`godot-ai` in `.mcp.json`): drives the Godot editor (scenes, nodes, screenshots, running the game). It needs the editor open on *this* project: start it with `godot-dgc` (`~/.local/bin/godot-dgc`), which puts `uv` on PATH and turns telemetry off. Launching Godot from Finder breaks the server. The plugin uses ports 8000 and 9500, so only one Godot editor can use it at a time: close the tower defense editor (`godot-td`) first. The editor plugin is vendored in `addons/godot_ai/` (do not edit it) and adds the `_mcp_game_helper` autoload.
- **GDScript language server** (`gdscript@claude-code-gdscript`, enabled in `.claude/settings.json`): attaches to the running editor (`GODOT_LSP_MODE=attach` in the git-ignored `.claude/settings.local.json`), so diagnostics describe whichever project that editor has open. If they complain that this project's classes don't exist, the editor is on another project.
- **Blender MCP** (`blender` in `.mcp.json`): needs Blender 4.5 LTS running (`/Applications/Blender.app`; its MCP add-on listens on port 9876). 4.5 is the last Intel-Mac release.
- **Model pipeline:** write a script on top of `tools/blender/placeholder_common.py` (primitives, sRGB materials, keyframed actions, one merged vertex-coloured mesh per moving part, `.glb` export to `assets/models/`), run it with `blender -b --python tools/blender/<model>.py`, then `--import`. Load models with `ActorModel.instantiate()` (`scripts/models/actor_model.gd`): Godot's glTF import doesn't enable vertex colours, and that helper does, plus animation, bounds and tint helpers. Don't export with `--factory-startup` on this Mac (it skips the numpy fix Blender needs here).

## Layout

- `scripts/game/` holds the rules, with no UI:
  - `content.gd`: every card, sponsor, perk and number;
  - `contestant.gd`;
  - `cast_generator.gd`: the 100-contestant cast;
  - `episode.gd`: rooms, hand, airtime and hits. Actions return event dictionaries for the UI.
  - `season.gd`: episodes, targets, budget and shop;
  - `system_voice.gd`: the System's lines.
- `scripts/ui/main.gd` builds the whole screen in code.
- `scripts/models/actor_model.gd` and `tools/blender/` are the 3D model pipeline (unused by the 2D prototype so far).
- `scripts/ui/broadcast/` holds the broadcast look (theme, studio backdrop, LIVE badge, System lower third). It's copied from the tower defense project at `~/tower-defense-roguelike`, so changes here don't flow back.

## Tone and content rules

- Contestants are "contestants", never "crawlers".
- Sponsors and copy are invented: no real brands, and no names or plot points from *Dungeon Crawler Carl*.
- The System loves the showrunner as long as the numbers go up. Stars slowly turn against the network.
