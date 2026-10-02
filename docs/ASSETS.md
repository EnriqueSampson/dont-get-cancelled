# Assets for the studio phase

**Updated:** October 1, 2026

## The rule

- **Free outside assets are welcome** where they fit: models, sound, music.
- **We build our own where they don't:** when nothing free covers it, or when a pack's look is wrong. The Blender pipeline (`tools/blender/`) is for that.
- **The contestant is ours.** The developer was shown a free mannequin and preferred the figure the game already draws, so that figure is now a model.

Everything below was confirmed to download from this Mac without a browser or an account. What is in the project so far is marked **in**.

## In the game now

![The Green Room on the programme monitor as a 3D set: contestants standing, kneeling and fallen among a sofa, a television and a bookcase](images/green-room-3d.png)

*The Green Room on the programme monitor. The figures are our model; the furniture is Kenney's, recoloured. Health, marks and the AD BREAK board are still drawn over the picture.*

- **The Green Room is a 3D set,** on both screens. It is the one room that is, as a feel test: every other room is still drawn, and so are the figures while they walk between rooms.
- **STAGE: 3D / DRAWN** in the menu (title screen and pause) switches it off, to compare.
- **It costs frames but not many.** With vsync off on this Mac, both screens stayed above 110 frames a second with the set showing. The set is redrawn on every other frame, at a low resolution: it is a camera feed.
- **How it is built:** `scripts/ui/panels/stage_set.gd` is a small 3D room with a fixed camera, placed so each model stands exactly where the stage would have drawn that figure. `stage_view.gd` draws its picture in place of the room and the figures and keeps drawing the rest over it. A room gets a set by adding it to `StageSet.SETS`.

## The contestants

![Sixty contestants, drawn: every one in different clothes, hats, glasses and hair](images/wardrobe-drawn.png)

*Sixty of a cast, as the stage draws them. The same sixty as models: [wardrobe-models.png](images/wardrobe-models.png). The twelve rare arrivals and the seven props: [wardrobe-eggs-and-props.png](images/wardrobe-eggs-and-props.png). The model in every pose the stage shows: [contestant-figures.png](images/contestant-figures.png).*

- **The body is one model,** `assets/models/contestants/contestant.glb` (about 2,000 triangles), built by `tools/blender/contestant.py`: a torso with a number bib, arms and legs in two halves, a head, six faces and ten animations (`still`, `idle`, `walk`, `run`, `brace`, `hit`, `low`, `brink`, `death`, `cheer`).
- **Everything they wear is data,** not modelling: `scripts/game/wardrobe.gd` decides what someone has on and `scripts/ui/wardrobe_art.gd` builds it from simple shapes, the same shapes for the drawn figure, the monitor portrait and the model. A T-shirt is a forearm in skin colour; a top hat is three cylinders.
- **To add a hat,** add a branch to `_hat()` in `wardrobe_art.gd` and an entry in `Wardrobe.HATS`. It then turns up on the stage, on the monitors, on the casting call and on the 3D set.

## Models to bring in

All CC0. Only the files a room uses are copied in, to `assets/third_party/<pack>/` with the pack's licence.

### Rooms and hazards

| Pack | Source | Licence | Size | What for |
|---|---|---|---|---|
| KayKit Mini-Game Variety Pack 1.2 | [itch.io](https://kaylousberg.itch.io/kay-kit-mini-game-variety-pack) | CC0 | 15 MB | Swipers, a spike roller, targets, bombs, gates, hoops, barriers, team-coloured floor tiles. The closest thing to a deadly obstacle course |
| KayKit Platformer Pack 1.0 (free tier) | [itch.io](https://kaylousberg.itch.io/kaykit-platformer) | CC0 | 22 MB (5 MB as glTF) | Platforms, arches, pipes, railings, springs, arrows and a FINISH sign, each in four colours. The set the rooms are built from |
| Kenney Platformer Kit | [kenney.nl](https://kenney.nl/assets/platformer-kit) | CC0 | 4.6 MB | Saw, spike blocks, spike traps, conveyor belt, bomb, lever, button, crates, barrels |
| KayKit Halloween Bits | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Halloween-Bits-1.0) | CC0 | 5 MB | The Chapel, and what a death leaves behind |
| KayKit Restaurant Bits | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Restaurant-Bits-1.0) | CC0 | 10 MB | The Sponsor Lounge, craft services, the Green Room |
| KayKit Space Base Bits | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Space-Base-Bits-1.0) | CC0 | 5 MB | Corridors and the Lift: sterile, corporate, slightly wrong |
| KayKit Dungeon Remastered | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Dungeon-Remastered-1.0) | CC0 | 26 MB | Only its traps, chains and cages, for the Armoury and Blade Hall. The rest is too medieval |

### Furniture and the control room

| Pack | Source | Licence | Size | What for |
|---|---|---|---|---|
| Kenney Furniture Kit (**in**: 13 models, 216 KB) | [kenney.nl](https://kenney.nl/assets/furniture-kit) | CC0 | 5 MB (2 MB as glTF) | Desks, desk chairs, computer screens and keyboards, a vintage television with an antenna, speakers, lamps, a coffee machine, sofas, plants, cardboard boxes |
| KayKit Furniture Bits | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Furniture-Bits-1.0) | CC0 | 3.5 MB | More of the same in the KayKit look: shelves, tables, rugs |
| KayKit Prototype Bits | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Prototype-Bits-1.0) | CC0 | 5.5 MB | Plain blocks, doors and signs for walls and anything we haven't found |

### Single models: Poly Pizza

[poly.pizza](https://poly.pizza) is a library of about 10,700 free low-poly models, one at a time, not in packs: search "television camera" and get dozens by different people. Each is CC0 or CC BY (credit the maker). It is switched on in the developer's Blender add-on, so Claude can search it and pull a model into Blender, then export it through our pipeline. Because the models come from many hands, check each against the room it goes in.

### What nothing free covers: build these

A television camera on a dolly, studio spotlights and rigging, a boom microphone, a host's podium, an applause sign, an ON AIR light. Poly Pizza has singles of some; where they don't match, they are boxes and cylinders in `tools/blender/`.

## Sound and music

Every sound in the game is a synthesised placeholder, and there is no music. None of this is in yet.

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

## Cards, icons and the screen

| Pack | Source | Licence | Size | What for |
|---|---|---|---|---|
| game-icons.net | [GitHub](https://github.com/game-icons/icons) | CC BY 3.0 (credit each artist) | 4 MB | **Card art.** Over 4,000 one-colour SVG icons: saws, blades, lightning, water, traps, hearts. Also perks, statuses and sponsor logos. They suit the cue cards because they print in one ink |
| Kenney Emotes Pack | [kenney.nl](https://kenney.nl/assets/emotes-pack) | CC0 | small | Speech bubbles over a contestant's head: anger, fear, hearts, a question mark. Shows defiance on the stage |
| Kenney Game Icons, Board Game Icons | [kenney.nl](https://kenney.nl/assets/game-icons) | CC0 | small | Interface icons: sound, full screen, pause, arrows, locks |
| Kenney Ranks Pack, Medals | [kenney.nl](https://kenney.nl/assets/ranks-pack) | CC0 | small | Fame, the desk ranking board, endings reached |
| Kenney Input Prompts | [kenney.nl](https://kenney.nl/assets/input-prompts) | CC0 | small | Key and mouse pictures for the help line and the handbook |
| Kenney Particle Pack, Smoke Particles, Splat Pack, Light Masks | [kenney.nl](https://kenney.nl/assets/particle-pack) | CC0 | small | Sparks, steam, splashes, something red, and spotlight cones for the Finale Stage |
| VT323, Share Tech Mono | [Google Fonts](https://github.com/google/fonts) | OFL | small | A monitor typeface for camera labels and timestamps. Anton stays the headline face |
| Special Elite | [Google Fonts](https://github.com/google/fonts) | Apache 2.0 | small | A typewriter face for the notes contestants leave |

## What needs the developer

- **A verdict on the 3D Green Room and on the contestants.** Play an episode's first room, then switch STAGE to DRAWN and play it again.
- **Ears.** Claude can't hear. The plan for sound is a page in the game that plays three candidates for each moment (three gasps, three hits, three stings for 1 HP), and you pick.
- **The gasp and the boo.** Freesound has both under CC0 but its downloads need a login: either download a few (search "crowd gasp", filter by "Creative Commons 0") and drop them in a folder, or we make a gasp from the applause recordings and see if it passes.

## Rules for anything from outside

1. **Free, and free to ship.** CC0 first. Attribution licences (CC BY, OFL) are fine and go in `CREDITS.md`. Nothing non-commercial, nothing "free for jams", nothing without a stated licence.
2. **Light.** This has to run on an older Intel Mac in GL Compatibility: low-poly, flat colours or one small texture, no normal maps.
3. **No real brands, and nothing from *Dungeon Crawler Carl*.**

## Order of work

1. **The developer plays the Green Room** and says whether a 3D feed is worth it.
2. **If yes, the rooms,** one at a time: a set in `StageSet.SETS`, with props from the packs above and a hazard or two.
3. **Sound:** the Kenney packs, the crowd, and the listening page.
4. **Card art,** if the cue cards want pictures.
5. **The control room:** furniture, then the studio props.
6. **Music,** last.

## Looked at and left out

| Pack | Why not |
|---|---|
| KayKit Character Animations (a mannequin with 131 clips) | Tried as the contestant and rejected: a toy with a fixed smile, not our figure |
| Kenney Mini Characters, Blocky Characters; KayKit Adventurers | Other people's characters. The contestant is ours |
| Quaternius Universal Base Characters | 129 MB of realistic bodies with normal maps: wrong look and too heavy for this Mac |
| Quaternius Universal Animation Library 1 and 2 | The free tier has 43 clips each, not the 120 advertised, and they need a skeleton our model doesn't have |
| itch.io packs with "game show" in the name | All paid ($4 to $15), or jam leftovers with no licence stated |
