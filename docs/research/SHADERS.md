# Shaders: where to get them, and what we built

Written October 3, 2026, when the developer asked whether godotshaders.com had anything worth bringing in. Read with the art direction in `DESIGN.md` ("Decided").

## The art direction, as shaders see it

Two worlds and a cost:

- **Backstage is gloomy.** The control room is dark, the monitors are old CRTs, the picture is grainy and soft at the edges. Effects here are dirty: grain, vignette, scanlines, colour fringing, tearing.
- **The show is bright and pops.** On the programme feed (and the flat screen's stage) it is a Japanese variety show: sunbursts, halftone dots, manga speed lines, hard cuts, loud colour. Effects here are clean and cartoonish.
- **The cost is felt.** Contestants are scared and dying, and we are the reason. The pop is what the audience sees; backstage, the room reacts to what it costs. A held lethal roll makes the room's edges pulse dark red; a death drains the colour out of the room and tears the monitors.

## Where to get shaders

| Source | Licence | Notes |
|---|---|---|
| [godotshaders.com](https://godotshaders.com/shader/) | Per post: CC0, MIT or GPL v3 (some are Shadertoy ports, which keep Shadertoy's licence) | The biggest library for Godot. The licence covers the code only, not textures or media in the post. MIT needs a credit line; **don't use GPL** (it would bind the whole game). Many posts are Godot 3 or Forward+ only: check they run on GL Compatibility. Blocked from the cloud sandbox (the proxy returns 403), so browse it on the Mac. |
| [GDQuest's Godot shaders](https://github.com/gdquest-demos/godot-shaders) | MIT (code); some textures are not | Well-written 2D and 3D examples (dissolve, outline, shockwave, water). The shockwave uses a non-commercial texture: rewrite it without the texture, as `ripple.gdshader` does. |
| [Juice Shaders Lite](https://github.com/janeduardo19/juice-shaders-lite) | MIT | Hit flash, wobble, squash: per-sprite effects. They need a sprite per figure, which our stage doesn't have (see below). |
| [Ultimate Retro Shader Collection](https://github.com/Zorochase/ultimate-retro-shader-collection) | MIT | CRT, VHS, dithering, palette. Our monitors already have a CRT shader of their own; useful for ideas. |
| [Godot Asset Library](https://godotengine.org/asset-library/asset?category=3) (category "Shaders") | Per asset, usually MIT | Packs that install as addons. |
| itch.io shader packs | Per pack; read it | Some are free, some paid; licences vary from CC0 to "no redistribution". |
| [Shadertoy](https://www.shadertoy.com/) | CC BY-NC-SA 3.0 unless the author says otherwise | **Non-commercial by default: learn from it, don't copy it.** Ports on godotshaders.com keep this licence. |
| [The Book of Shaders](https://thebookofshaders.com/) | Learning | The best introduction to writing them ourselves. |

Anything brought in goes in `assets/third_party/<pack>/` or keeps its licence header, with a line in `CREDITS.md`, as for models and sound.

## Candidates on godotshaders.com worth comparing

Found by search, not opened (the site is blocked here). Check each post's licence and renderer before using it.

- **For the monitors (backstage):** "VCR Analog Distortions" ([test-crt-vcr](https://godotshaders.com/shader/test-crt-vcr/)), ["VHS and CRT monitor effect"](https://godotshaders.com/shader/vhs-and-crt-monitor-effect/), ["Retro VHS Glitch"](https://godotshaders.com/shader/retro-vhs-glitch-for-godot-4/). Our `monitor.gdshader` already does scanlines, curvature, fringing, a rolling band and now tearing; the VHS ones add tracking noise and colour bleed that could go on the worn sets (`Monitor.set_condition()`).
- **For the show (on stage):** ["Actionlines Comic – Anime"](https://godotshaders.com/shader/actionlines-comic-anime/) (CC0), ["Speed lines"](https://godotshaders.com/shader/speed-lines-shader-for-godot-4/), ["SunBurst effect"](https://godotshaders.com/shader/sunburst-effect/), a [dot pattern](https://godotshaders.com/shader/dot-pattern-shader/) for halftone, and a [manga hit-impact post-process](https://godotshaders.com/shader/screen-sampled-black-and-white-manga-hit-impact-post-process-shader/). We built our own versions of these (below), because ours had to fit the stage's single drawing pass. If one of theirs looks better, it can replace ours: the uniforms are similar.

## Why we built our own instead of importing

- **The stage is one `_draw()` pass.** `StageView` draws the backdrop, every figure, the hazards and the floating numbers itself; the figures aren't sprites. Per-sprite shaders (hit flash, outline, dissolve, wobble) have nothing to attach to. Screen-wide effects do fit: a `ColorRect` child with a `canvas_item` shader covers the stage, either behind the figures (`show_behind_parent`) or over them.
- **The licences we could check didn't fit:** the shockwave we would have taken needs a non-commercial texture.
- **They're short.** Each of ours is under 60 lines, procedural (no textures), and written for GL Compatibility.

## What we built

All in `scripts/fx/`, all `canvas_item`, no textures, no third-party code (so nothing in `CREDITS.md`).

| Shader | Where | When |
|---|---|---|
| `show_burst.gdshader` | Behind the figures on the stage (both screens) | A **hard cut to a sunburst** for 1.3 seconds: rays turning round the contestant, a hot white centre and halftone dots. Gold and magenta when a hit leaves someone at exactly 1 HP; cyan and gold for a gasp (a near miss on a lethal roll). The room behind is cut away while it shows. |
| `action_lines.gdshader` | Over the figures | **Manga speed lines** converging on whoever took a big hit (5 or more, or one that leaves them at 1 HP), redrawn 12 times a second like a cel animation, fading over 0.55 seconds. |
| `ripple.gdshader` | Over the figures, under the lines | A **shockwave ring** from the hit contestant that bends the picture and splits its colour as it spreads. |
| `backstage.gdshader` | Over the whole control room (3D screen only) | **Grain, a vignette and a little fringing** all the time. **Dread:** while a roll that could kill is held (the programme's hush), the edges pulse dark red like a heartbeat. **Cold:** when someone dies on air, the room loses its colour and goes blue, and comes back over 2.5 seconds. |
| `monitor.gdshader` (changed) | Every wall monitor | A new `tear` uniform: a torn band rolling down the picture, with a shiver and colour split. On a death the programme monitor and the dead contestant's monitor tear (`Monitor.tear(seconds)`). |

The stage's effects are in `StageView` (`burst()`, `impact()`, `_fx_tick()`), started by `react()`. The room's are in `ControlRoom._update_grade()`, driven by two signals: `ProgrammePanel.breath(held)` and `StageView.death_aired(slot)`.

Check them with `tests/ui_shots.gd`: `controlroom_` and `main_` `impact.png`, `sunburst.png`, `dread.png` and `death.png`. `tests/ui_smoke.gd` checks that each starts and clears.

## Next, if they're liked

- The halftone and sunburst as the backdrop of the shop's and the results' title cards (the show's pages between episodes).
- VHS tracking noise on the worn sets, gone once they're serviced.
- A slow blood-red tint creeping into the programme feed's colours as the season's death toll rises (the slow turn, felt).
- A freeze frame with a coloured outline (a "ZOOM" cut-in) when a star does something defiant.
