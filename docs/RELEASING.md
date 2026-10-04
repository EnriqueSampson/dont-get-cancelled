# Releasing a build

How to get a build to people. So far that means a private page on itch.io for friends.

## Build

```sh
tools/export.sh            # Windows, macOS and Linux zips into builds/
tools/export.sh macos      # or just one: windows, macos, linux
```

It needs Godot's export templates for the editor's version (installed for 4.7.2 on this Mac; otherwise Editor > Manage Export Templates). The script copies the project to a temporary folder and exports from the copy, leaving out the Godot AI editor plugin and its autoload, the tests, the Blender tools and the docs. Use the script, not the editor's Export button: the editor would ship the development autoload.

The version in the zip names comes from `application/config/version` in the project settings. Raise it before each release, so friends can say which build they played. The title screen shows it.

What comes out:

| File | What it is |
|---|---|
| `dont-get-cancelled-<version>-windows.zip` | `DontGetCancelled.exe` (the game data is inside it) and a README |
| `dont-get-cancelled-<version>-macos.zip` | `Don't Get Cancelled.app`, for Intel and Apple Silicon, ad-hoc signed |
| `dont-get-cancelled-<version>-linux.zip` | `DontGetCancelled.x86_64` and a README |
| `README.txt` | The same note for players, to paste into the itch page |

The top of `builds/` holds the current version's zips and the README, and nothing else: when the script runs, zips from any other version are moved to `builds/old/`. So everything at the top level is what to upload.

`builds/` is git-ignored.

## Before uploading

1. `godot --headless --path . --script res://tests/run_tests.gd`, `ui_smoke.gd` and `ui_fuzz.gd -- 30 1` all pass.
2. Open the Mac build once and play a room. Nobody has yet checked the Windows or Linux build on a real machine: the first friend on each is the test.

## itch.io

1. Create an account and a new project at itch.io/game/new. Kind of project: Downloadable. Pricing: No payments.
2. Upload the three zips and tick the platform for each.
3. Visibility: Draft or Restricted. A draft can be shared with a secret URL; Restricted can ask for a password. Either keeps it off the public listings.
4. Paste `README.txt` into the description. The part that matters is how to open an unsigned game.

Later uploads are quicker with itch's `butler` tool (not installed here):

```sh
butler push builds/dont-get-cancelled-0.3.0-windows.zip <user>/dont-get-cancelled:windows --userversion 0.3.0
butler push builds/dont-get-cancelled-0.3.0-macos.zip   <user>/dont-get-cancelled:mac     --userversion 0.3.0
butler push builds/dont-get-cancelled-0.3.0-linux.zip   <user>/dont-get-cancelled:linux   --userversion 0.3.0
```

## What friends will run into

- **The builds aren't signed.** Windows shows "Windows protected your PC" (More info, then Run anyway). macOS refuses a double-click the first time (right-click, Open), and on recent versions may call the app damaged: `xattr -cr "Don't Get Cancelled.app"` clears that. Signing and notarising for Mac needs an Apple Developer account ($99 a year).
- **Saves** are per machine, under the user's Godot data folder (`app_userdata/Don't Get Cancelled/saves/`). A new build reads the old saves.
- **Sound** is a first pass, picked by the developer on the sound desk. The pause menu can turn it down or off.
- **A new save asks which show to make first** (since 0.4.0: the standard season or the One-Man Show), and each show's first day with Dot runs the first time that show is made. A save from an earlier build that has aired a season goes to the Network; the One-Man Show's first day still runs the first time it's picked there.
