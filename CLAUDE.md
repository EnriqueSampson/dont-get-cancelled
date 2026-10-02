# CLAUDE.md

Throwaway prototype of **Don't Get Cancelled**: a single-player roguelike card game on a deadly game show, in Godot 4.7.2 (GL Compatibility; keep it for older Intel Macs). The player is the network's loyal showrunner: deal damage for ratings but keep contestants alive, ideally at 1 HP. It tested one question: is pushing someone to 1 HP thrilling? The playtest answer was yes (September 30, 2026), so it now grows in phases, each ending in a playable build that answers one question. The concept, what's decided and the open questions are in `docs/DESIGN.md`, and the phases are in `docs/ROADMAP.md`: read both before design work.

## Commands

`godot` means `~/Downloads/Godot.app/Contents/MacOS/Godot`.

```sh
godot --path .                                                 # play, in the 3D control room
godot --path . res://scenes/Main.tscn                          # play on the flat screen
godot --headless --path . --script res://tests/run_tests.gd    # rule checks; exit code = failures (a test stopped by a script error counts as one)
godot --headless --path . --script res://tests/ui_smoke.gd     # plays every kind of roll through both screens
godot --headless --path . --script res://tests/ui_fuzz.gd -- 40 7 # random play through 40 seasons on both screens from seed 7; add "trace" to print every step. Fails if it stalls, and a watchdog ends it if one frame never finishes
godot --path . --script res://tests/ui_shots.gd -- /some/folder    # renders the menus, every tree, both game screens mid-episode, the shop, your corner (new and full) and every room to PNGs (needs a renderer: no --headless; never touches the save). Look at these after changing anything on screen. On Linux without a display: xvfb-run -a godot --path . --rendering-driver opengl3 --script .... Add `figures` after the folder for the contestant model alone
godot --headless --path . --script res://tests/balance_sim.gd  # three bots (cautious, gambler, butcher) over 200 seasons
godot --headless --path . --script res://tests/balance_sim.gd -- 200 fresh  # the same, as a new profile with only the starting pool
godot --headless --path . --script res://tests/balance_sim.gd -- 200 plug   # the same, with the resistance's kill switch in every season
godot --headless --path . --import                             # after adding a class_name script
tools/export.sh                                                # release zips for Windows, macOS and Linux in builds/ (see docs/RELEASING.md)
```

This project treats "type inferred from a Variant" as an error: give such variables explicit types.

A layout that never settles hangs a frame until the engine's message queue overflows and Godot aborts with a crash report. The one that happened: a `ScrollContainer` whose bar showed and hid in turn, because the content (a flow of tiles of different heights) got shorter when the bar made the page narrower. Give such a container `SCROLL_MODE_RESERVE`. A wrapping `Label` also reports its height from the width it has had so far, so don't size anything from one before its first layout.

After adding a `class_name` script while the editor is open, restart the editor (quit it, run `--import`, start `godot-dgc` again). An editor that was open when the script appeared never registers the class: it reports it as "not declared", and it can later write its stale class list over `.godot/global_script_class_cache.cfg`, after which the headless tests fail with "Could not find type". `--import` with the editor closed repairs it.

## Tooling

- **Godot AI MCP** (`godot-ai` in `.mcp.json`): drives the Godot editor (scenes, nodes, screenshots, running the game). It needs the editor open on *this* project: start it with `godot-dgc` (`~/.local/bin/godot-dgc`), which puts `uv` on PATH and turns telemetry off. Launching Godot from Finder breaks the server. The plugin uses ports 8000 and 9500, so only one Godot editor can use it at a time: close the tower defense editor (`godot-td`) first. The editor plugin is vendored in `addons/godot_ai/` (do not edit it) and adds the `_mcp_game_helper` autoload.
- **GDScript language server** (`gdscript@claude-code-gdscript`, enabled in `.claude/settings.json`): attaches to the running editor (`GODOT_LSP_MODE=attach` in the git-ignored `.claude/settings.local.json`), so diagnostics describe whichever project that editor has open. If they complain that this project's classes don't exist, the editor is on another project.
- **Blender MCP** (`blender` in `.mcp.json`): needs Blender 4.5 LTS running (`/Applications/Blender.app`; its MCP add-on listens on port 9876). 4.5 is the last Intel-Mac release.
- **Model pipeline:** write a script on top of `tools/blender/placeholder_common.py` (primitives, sRGB materials, keyframed actions, one merged vertex-coloured mesh per moving part, `.glb` export to `assets/models/`), run it with `blender -b --python tools/blender/<model>.py`, then `--import`. Load models with `ActorModel.instantiate()` (`scripts/models/actor_model.gd`): Godot's glTF import doesn't enable vertex colours, and that helper does, plus animation, bounds and tint helpers. Don't export with `--factory-startup` on this Mac (it skips the numpy fix Blender needs here). A model the game recolours or poses in parts is different: animate it with `pose_action` (whole poses across several pivots) and export with `export_glb(path, bake_colors=False, merge_tracks=True)`, which keeps the materials by name and makes one animation per name. `tools/blender/contestant.py` is the example. Free outside assets are welcome too; we build our own where none fits or the look is wrong (the contestant). `docs/ASSETS.md` lists the packs, and anything brought in goes in `assets/third_party/<pack>/` with its licence and a line in `CREDITS.md`.

## Layout

- `scripts/game/` holds the rules, with no UI:
  - `content.gd`: every card, sponsor, room, perk, type of contestant (`TYPES`), prop (`GEAR`), encounter, backstage event and number. A new card effect is a field here plus its handling in `episode.gd`;
  - `contestant.gd`: `has_trait()` is how to ask whether someone has a perk, because a prop (`gear`) can make them count as having a second one;
  - `wardrobe.gd`: what a contestant looks like (`look`): the tables of hats, glasses, tops and so on, what each type of contestant leans toward, the rare arrivals, and the roll. It deals in ids only. A look comes from the contestant's name and the season's seed, never from the season's dice. It has no `class_name`: reach it as `CastGenerator.Wardrobe`;
  - `cast_generator.gd`: the 100-contestant cast (names, quirks, and perks from the ones the season can use);
  - `episode.gd`: rooms, hand, airtime, hits, encounters and executive orders. Actions return event dictionaries for the UI.
  - `season.gd`: episodes, targets, casting, the rival desks, budget, shop and backstage events;
  - `network.gd`: the five trees (`TREES`: the Network, the Backlot, the Talent Agency, Your Desk, the resistance), their nodes and the season formats. A node unlocks content by id, adds perks to every season (once per rank, for a node with `"ranks"`), changes the starting deck, or opens a format;
  - `story.gd`: the story beats, endings, Channel 13's transmissions (`CHANNEL`, watched on the set in your corner) and what colleagues and contestants say, all as data keyed to the profile's record;
  - `profile.gd`: what carries over between seasons (royalties, nodes owned, the back catalogue of reruns), saved to `user://profile.json`. A `Season` made without a profile has every card, sponsor and room; made with one, only what the tree has unlocked;
  - `system_voice.gd`: the System's lines.
- Saves: three slots at `~/Library/Application Support/Godot/app_userdata/Don't Get Cancelled/saves/slot_N.json` (`Profile.slot_path`), and `settings.json` beside the folder (volume, full screen, last slot). A save from before there were slots (`profile.json`) becomes slot 1 on the first launch. The game opens on a title screen (`scripts/ui/panels/menu_overlay.gd`), which is also the pause menu on Esc. The tests never touch any of it: they set `ShowFlow.save_dir = ""`, which keeps the profile in memory and skips the title screen. A season is saved as each episode starts and again when it ends, so quitting mid-episode replays that episode and quitting in the shop comes back to the shop.
- `scripts/ui/show_flow.gd` runs the game on screen and plays each roll out (spin, held beat, landing). It owns no layout: a screen builds the panels in `scripts/ui/panels/` (programme, vitals, ratings, sponsors, desk, results overlay), hands them over and calls `start()`.
- There are two screens. `scripts/room/control_room.gd` (`scenes/ControlRoom.tscn`, the main scene) is the 3D control room: `monitor.gd` puts a panel on a wall monitor through a SubViewport, `desk_3d.gd` is the hand as cue cards (same interface as the 2D `DeskPanel`), and the pointer is a ray the room works out itself. `scripts/ui/main.gd` (`scenes/Main.tscn`) is the flat screen. A change to a panel shows up in both.
- `scripts/room/corner.gd` is your corner behind the chair (S): the rerun set, the tape shelf, and a prop for every node with a `"prop"` (`Network.PROPS`) plus a trophy per renewal, built from primitives. The wall's sets go from worn to serviced (Your Desk) to black and gold (Head of Programming) through `Monitor.set_condition()`. A new prop needs an entry in `PROPS`, a `"prop"` on its node and a builder in `corner.gd`; check it with `tests/ui_shots.gd` (`controlroom_corner_new.png` and `_full.png`).
- `scripts/room/ending_walk.gd` gets you up from the desk: a story beat with a `"walk"` (the two endings) is played out in the control room before its note (`ShowFlow.play_ending`), and a click skips it. It also owns the exit door.
- `scripts/ui/panels/stage_view.gd` is the picture of the room and the contestants, drawn with `_draw()`. The contestants are always drawn in 2D (the developer prefers them to models): figures from `WardrobeArt.paint_figure()`, with faces that blink, glance and talk (`_anim()`), and speech bubbles (`say()`; the lines are `Story.bark()`). Every room has a 3D set behind them (`StageSet.SETS` in `scripts/ui/panels/stage_set.gd`): a SubViewport with a fixed camera, framed so the floor meets the figures' feet. A set is a list of props (a model from `assets/third_party`, a plain shape, a sign, a light), each with where it goes and how it moves; the format is documented at the top of that file. A room with nothing moving is rendered once; one with something moving, every other frame. The ROOMS setting in the menu switches the sets off and shows the drawn backdrops in `_draw_room()`, which the corridor still uses. It only shows what `ShowFlow` tells it (`react`, `sync`, `enter_room`). A new room needs a palette and a drawn backdrop in `stage_view.gd` and a set in `StageSet.SETS`; check both with `tests/ui_shots.gd` (`rooms_N.png`).
- `scripts/ui/wardrobe_art.gd` turns a look into colours and a list of simple shapes ("pieces") on parts of the body, and draws them: `paint_figure()` and `paint_head()` in 2D (the stage, the monitor portraits, the casting call) and `attach()` onto the model. A new hat is one `match` branch in `_hat()` and an entry in `Wardrobe.HATS`, and it then shows everywhere. Check with `tests/ui_shots.gd` (`wardrobe_drawn.png`, `wardrobe_models.png`, `wardrobe_eggs_and_props.png`).
- `scripts/ui/panels/handbook_overlay.gd` is the in-game handbook (H). Its text is built from the constants in `content.gd` and `network.gd`; a new rule needs a line there.
- `scripts/ui/sound_board.gd` synthesises placeholder sounds at start-up; there are no audio files.
- `scripts/models/actor_model.gd` and `tools/blender/` are the 3D model pipeline. So far it makes the showrunners at the other desks (`tools/blender/showrunner.py` to `assets/models/showrunners/`); the rest of the room is primitives built in code. The contestant model is not used in the game: `tools/blender/contestant.py` makes its body and faces (`assets/models/contestants/contestant.glb`, one file for everyone), and `scripts/models/contestant_figure.gd` dresses it for one contestant (body colours and the wardrobe's pieces), shows a face and plays its animations; it has no `class_name`, so load it with `preload`.
- `scripts/ui/broadcast/` holds the broadcast look (theme, studio backdrop, LIVE badge, System lower third). It's copied from the tower defense project at `~/tower-defense-roguelike`, so changes here don't flow back.

## Tone and content rules

- Contestants are "contestants", never "crawlers".
- Sponsors and copy are invented: no real brands, and no names or plot points from *Dungeon Crawler Carl*.
- The System loves the showrunner as long as the numbers go up. Stars slowly turn against the network.
