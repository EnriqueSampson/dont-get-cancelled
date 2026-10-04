# Godot notes: what changed after the model's training

Claude's knowledge of Godot thins out after about 4.3, and this project runs on 4.7.2. These notes cover the changes since then that matter here: GDScript, 2D and UI, the GL Compatibility renderer, shaders, animation and the command line. Read them before reaching for an API you aren't sure of, and check against the class reference when in doubt.

**Source.** Trimmed from the Godot engine reference in [Claude Code Game Studios](https://github.com/Donchitos/Claude-Code-Game-Studios) (`docs/engine-reference/godot/`, MIT, © 2026 Donchitos), which was verified against Godot 4.6 on February 12, 2026. Left out: 3D physics (Jolt), navigation, networking, C#, GDExtension, export platforms and editor keybindings. Nothing here covers 4.7 itself yet: add what we find.

**Checked here.** Every API claim below marked ✔ is tested by `tools/godot_notes_check.gd` on the Godot this project runs (4.7.2 when it was written). Run it after upgrading Godot; a claim that stops holding fails it:

```sh
godot --headless --path . --script res://tools/godot_notes_check.gd
```

## GDScript (4.5 and later)

- ✔ **Variadic functions.** A rest parameter is written `...name`, comes last, and is typed `Array` or left untyped (`values: Variant...` doesn't parse). A lambda can take one too, so `func(...args)` connects to a signal with any number of arguments.
  ```gdscript
  func log_values(prefix: String, ...values: Array) -> void:
  	for value: Variant in values:
  		print(prefix, ": ", value)
  ```
- ✔ **`@abstract`** classes and methods. An abstract method has no body; subclasses must override it.
- ✔ **Lambdas capture locals by value** (every Godot 4): a lambda can't reassign the caller's variable (`var hit := false` then `func(): hit = true` leaves `hit` false). Share state through a Dictionary, an Array or an object and change its contents. This bites in tests that wait on a signal.
- **Script backtraces** are available in release builds.
- ✔ **`Resource.duplicate_deep()`** (4.5): explicit deep copies of nested resources. `duplicate()` keeps its old behaviour.

## Core

- ✔ `FileAccess.store_*` return `bool` (4.4; they were `void`).
- ✔ `Quaternion()` is the identity (4.6; it was zero).
- 4.4 added optional parameters to `OS.execute_with_pipe` (`blocking`) and `RegEx.compile` / `create_from_string` (`show_error`).

## UI (4.5 and 4.6)

- ✔ **`FoldableContainer`** (4.5): a collapsible section with a header.
- ✔ **Disabling a whole branch** (4.5): `Control.mouse_behavior_recursive` and `focus_behavior_recursive` switch mouse or focus handling off for a node and everything under it, without touching each child's `mouse_filter`.
- **Two kinds of focus** (4.6): mouse and touch focus is now separate from keyboard and gamepad focus, and each draws its own feedback. `grab_focus()` is the keyboard kind. Nothing here uses keyboard focus yet (no `grab_focus()`, and most buttons set `focus_mode = FOCUS_NONE`), so this matters once we add keyboard or gamepad navigation.
- **Screen readers** (4.5): Control nodes are exposed through AccessKit.
- `RichTextLabel.push_meta` takes an optional `tooltip` (4.4).

## Rendering, for a GL Compatibility project

Most of what changed in rendering is for Forward+ and Mobile. In Compatibility (OpenGL 3.3, which this project keeps for older Intel Macs):

- **Not available:** `Compositor` and `CompositorEffect` (they need RenderingDevice, which Compatibility doesn't have; the classes exist ✔ but do nothing here), screen-space reflections, and the 4.6 SSR overhaul. Post-processing here is a `canvas_item` shader on a `ColorRect`, as `scripts/fx/backstage.gdshader` does.
- **Check before relying on it:** SMAA (4.5), stencil buffers (4.5), the Shader Baker (4.5) and glow moving before tonemapping (4.6) were announced mainly for the other renderers. Test them in this project before building on them.
- ✔ `Shader.set_default_texture_parameter()` takes a `Texture`, not a `Texture2D` (4.4). The shading language's `sampler2D` and `texture()` didn't change.
- **From this project, not the source:** a shader that reads the screen (`hint_screen_texture`) once left every picture drawn after it white on the developer's Mac (Intel Iris). Check any screen-reading shader with `tests/ui_shots.gd` on that Mac before merging (see the roadmap's shaders entry).

## Animation (we use it for the showrunner models)

- **AnimationMixer** (4.3) is the base class of AnimationPlayer and AnimationTree: `playback_active` is now `active`, `method_call_mode` is `callback_mode_method`, and the skeleton signal `bone_pose_updated` is `skeleton_updated`.
- ✔ **Bone constraints** (4.5): `AimModifier3D`, `CopyTransformModifier3D`, `ConvertTransformModifier3D`, as children of a `Skeleton3D`.
- ✔ **IK is back** (4.6) as `SkeletonModifier3D` nodes: `TwoBoneIK3D`, `FABRIK3D`, `CCDIK3D` and others (the source calls them TwoBoneIK, FABRIK and so on; the class names end in `3D`).

## Audio

Nothing in the audio API changed from 4.4 to 4.6.

## The command line and tools

- `--check-only` with `-s <file>` fails (exit 1) on valid code that names an autoload, and `--import` or `--quit-after` exit 0 on a parse error: neither is a parse check. Our tests catch script errors themselves (a test stopped by one counts as a failure).
- A fresh clone has no `.godot/` class cache: run `godot --headless --path . --import` before the headless tests, or they fail with "Could not find type" (see `CLAUDE.md` for the editor-open version of this).
- ripgrep has no `gdscript` type (`.gd` is registered as GAP), so `rg --type gdscript` errors without searching. Filter with `--glob "*.gd"`, or `glob: "*.gd"` in the Grep tool.

## Old APIs that still turn up (all from 4.0 to 4.3)

| Don't | Do |
|---|---|
| `yield()` | `await some_signal` |
| `connect("signal", obj, "method")` | `some_signal.connect(callable)` |
| `instance()` | `instantiate()` |
| `OS.get_ticks_msec()` | `Time.get_ticks_msec()` |
| `get_world()` | `get_world_3d()` / `get_world_2d()` |
| `TileMap` | `TileMapLayer`, one node a layer |
| `YSort` | `Node2D.y_sort_enabled` |
| `$NodePath` looked up in `_process()` | an `@onready var` |
| untyped `Array` / `Dictionary` where the type is known | `Array[Type]`, and explicit types (this project treats a type inferred from a Variant as an error) |
