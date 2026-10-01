# Assets for the studio phase

**Updated:** October 1, 2026

## Decided

- **We model everything ourselves,** in the Blender pipeline (`tools/blender/`). The developer looked at the free character packs and preferred the figures the game already draws.
- **No third-party model packs.** The ones that were looked at are listed at the end, for the record.
- **Still open:** sound and music, which can't be modelled. The free sources for those are below, waiting on a yes or no.

## The contestant, as a model

![Eleven contestants in a row: standing, walking, braced, hit, badly hurt, on their knees, cheering, staring, running, fainted, dead](images/contestant-figures.png)

*Left to right: standing, walking, braced for a roll, hit, badly hurt, on their knees at 1 HP, cheering, staring into the camera, running, fainted, dead. From the stage's raised camera: [contestant-figures-raised.png](images/contestant-figures-raised.png).*

This is the figure `stage_view.gd` draws, built as a model: a boiler suit with a number bib, darker legs, a big round head, the same three haircuts (or none) and the same six faces.

- **One file serves everyone:** `assets/models/contestants/contestant.glb`, 210 KB, about 3,100 triangles with every haircut and face in it.
- **Built by** `tools/blender/contestant.py`. Change the script, run it, and the model changes.
- **Dressed in the game** by `scripts/models/contestant_figure.gd`: it sets the suit, skin and hair colours from the same look the drawn figure uses (`StageView.look_of`), shows one haircut and one face, and puts the number on the bib.
- **Ten animations:** `idle`, `walk`, `run`, `brace`, `hit`, `low`, `brink`, `death`, `cheer`, `still`.
- **Not in the game yet.** The stage still draws its figures. The model is only in the screenshot test: `godot --path . --script res://tests/ui_shots.gd -- <folder> figures`.

It is a first version, made to be judged from the picture. Things that are easy to change in the script: proportions, how big the head is, the haircuts, how far a hit knocks them back.

## What to model next

In the order that gets a 3D room onto the programme monitor soonest.

| What | Models | Notes |
|---|---|---|
| **One room, as a feel test** | A floor, three walls, a door | The Green Room: sofa, table, a plant, a clock. Rendered into the programme monitor with the contestants in it, fixed camera. Answers whether a 3D feed is worth it, and what it costs in frame rate |
| **Hazards, one per kind of hit** | Swinging blade, pit, laser emitter, mimic box, wrecking ball, vent, flame jet, anvil, bucket, taser, guillotine | About eleven models cover the 53 cards: most cards are a variation on one of these (Razor Wire and Paper Cut Storm share the blade, every water card shares the bucket and a sprinkler) |
| **Studio props** | Television camera on a dolly, spotlight, lighting truss, boom microphone, applause sign, ON AIR light, sponsor's AD BREAK board | The things that say "television studio". No free pack had them either |
| **The other 14 rooms** | A set of wall and floor pieces, plus two or three props a room | Blade Hall, the Splash Zone, the Dark Corridor, the Boiler Room, the Infirmary, the Sponsor Lounge, the Confessional, the Meat Locker, the Viewing Gallery, the Prop Armoury, the Ball Pit, the Chapel of Rest, the Service Lift, the Finale Stage |
| **The control room** | Desk, chair, tube television, ranking board, the shelf of tapes | Built from primitives in code today (`control_room.gd`). Moving them to Blender is tidier, not prettier, so it comes last |
| **The studio audience** | The contestant figure in grey, seated | Reuses `contestant.py` with a sitting pose |

## Sound and music: the part we can't model

Every sound in the game is a synthesised placeholder, and there is no music. These are free, and all were confirmed to download from this Mac without a browser or an account.

### Sound

| Pack | Source | Licence | What for |
|---|---|---|---|
| Kenney Casino Audio | [kenney.nl](https://kenney.nl/assets/casino-audio) | CC0 | The desk: cards sliding, placed, fanned, shuffled; chips for the budget |
| Kenney Interface Sounds, UI Audio | [kenney.nl](https://kenney.nl/assets/interface-sounds) | CC0 | Buttons, the shop, the Network tree |
| Kenney Impact Sounds | [kenney.nl](https://kenney.nl/assets/impact-sounds) | CC0 | Hits: punch, metal, glass, plank, a heavy bell |
| Kenney Digital Audio, Sci-fi Sounds | [kenney.nl](https://kenney.nl/assets/digital-audio) | CC0 | The System, static, a cut-in, a hijacked feed |
| Kenney Music Jingles | [kenney.nl](https://kenney.nl/assets/music-jingles) | CC0 | 85 stings in five sets (steel drum, pizzicato, sax, 8-bit, hit): the 1 HP fanfare, target met, cancelled, a sponsor's ident |
| Kenney Voiceover Pack | [kenney.nl](https://kenney.nl/assets/voiceover-pack) | CC0 | An announcer, male and female: "final round", "congratulations", "game over", "you win", "you lose", "correct", "wrong", "hurry up", "time over", and 1 to 10 |
| BigSoundBank | [bigsoundbank.com](https://bigsoundbank.com) | CC0 | **The crowd,** which Kenney doesn't have: applause from 150 and 600 people, cheers, drum rolls |
| OpenGameArt, CC0 only | [opengameart.org](https://opengameart.org) | CC0 | Spare applause ("Applause in a large hall or church") |

Still missing after all of that: **a crowd gasp and a crowd boo.** The game's central sound is the gasp. Freesound has them under CC0 but downloads need an account.

### Music

| Source | Licence | What for |
|---|---|---|
| Kevin MacLeod, [incompetech.com](https://incompetech.com) | CC BY (credit required) | Named tracks with a known character. Candidates: *Happy Happy Game Show* (title screen, the Network), *Local Forecast – Elevator* (the shop: hold music), *Lobby Time* (casting, backstage), *Sneaky Snitch* or *Scheming Weasel* (corridors), *Hidden Agenda*, *Covert Affair* or *Spy Glass* (the resistance), *Deadly Roulette* (Finale Stage), *Volatile Reaction* (cut-in, showdown) |
| Tallbeard Studios, [Music Loop Bundle](https://tallbeard.itch.io/music-loop-bundle) | CC0 (per its page) | Over 200 seamless loops, in eleven zips of 28 to 152 MB. For episode beds that loop for minutes without a credit line |

The tracks were chosen by title and reputation. Nobody listened to them. Each is 2 to 10 MB as MP3; eight of them add about 50 MB to the build, so pick four or five.

### Small things for the screen (optional)

Not models, and not needed. Listed in case they save time.

| Pack | Licence | What for |
|---|---|---|
| [game-icons.net](https://github.com/game-icons/icons) | CC BY 3.0 (credit each artist) | Over 4,000 one-colour icons, if the cue cards want pictures instead of the glyphs they have |
| VT323, Share Tech Mono ([Google Fonts](https://github.com/google/fonts)) | OFL | A monitor typeface for camera labels and timestamps. Anton stays the headline face |
| Special Elite ([Google Fonts](https://github.com/google/fonts)) | Apache 2.0 | A typewriter face for the notes contestants leave |

## What needs the developer

- **A verdict on the contestant model** from the picture above: keep going, or what to change.
- **A yes or no on outside sound and music.** If yes: Claude can't hear, so the plan is a page in the game that plays three candidates for each moment (three gasps, three hits, three stings for 1 HP) and you pick.
- **The gasp and the boo.** Either download a few from Freesound (search "crowd gasp", filter by "Creative Commons 0") and drop them in a folder, or we make a gasp from the applause recordings and see if it passes.

## Rules for anything from outside

1. **Free, and free to ship.** CC0 first. Attribution licences (CC BY, OFL) are fine and go in a `CREDITS.md` and a credits page in the handbook. Nothing non-commercial, nothing "free for jams", nothing without a stated licence.
2. **Only the files the game uses,** in `assets/third_party/<pack>/` with the pack's licence file beside them.
3. **No real brands, and nothing from *Dungeon Crawler Carl*.**

## Poly Pizza

[poly.pizza](https://poly.pizza) is a website with about 10,700 free low-poly 3D models, run by one developer. It is a library of single models, not packs: search "television camera", get thirty of them by thirty different people. Each model is either CC0 or CC BY (credit the maker). It has a free API, and the Blender add-on Claude drives can search it and drop a model straight into the open Blender scene; that is switched off at the moment and needs a free API key to switch on.

Given the decision above, it has no job here. The one use that fits is as reference: pull someone's television camera into Blender to see how few shapes it takes, then build ours. Its models come from many hands, so used directly they would not match each other or ours.

## Model packs looked at and not used

All of these download fine and most are CC0. They are here so nobody looks again.

| Pack | Why not |
|---|---|
| KayKit Character Animations (a mannequin with 131 clips) | Tried as the contestant and rejected: a toy with a fixed smile, not our figure |
| KayKit Mini-Game Variety, Platformer, Halloween, Restaurant, Space Base, Dungeon packs; Kenney Platformer Kit, Furniture Kit, Mini Characters | Good obstacle-course and furniture sets, but someone else's look |
| Quaternius Universal Base Characters | 129 MB of realistic bodies with normal maps: wrong look and too heavy for this Mac |
| Quaternius Universal Animation Library 1 and 2 | The free tier has 43 clips each, not the 120 advertised |
| itch.io packs with "game show" in the name | All paid ($4 to $15), or jam leftovers with no licence stated |
