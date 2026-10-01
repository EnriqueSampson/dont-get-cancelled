# Free assets for the studio phase

**Written:** October 1, 2026. Nothing listed here is in the project yet. This is the shopping list, and what was checked to make it.

## The short version

- **Take two families and stop:** KayKit (Kay Lousberg) and Kenney. Both are public domain (CC0), both are chunky toy-like low-poly, and they sit together without looking like a collage.
- **The contestant is the KayKit mannequin:** a boiler suit, a blank white head and a fixed smile. Recoloured per contestant, it is the game's joke in one figure: someone is about to be hit by a swinging blade and is still smiling for the camera.
- **Nothing free is made for a game show.** Every pack on itch.io with "game show" in the name is paid ($4 to $15), or is a jam leftover with no licence stated. The look comes from obstacle-course and office packs, plus a few studio props we build ourselves.
- **Claude can bring in almost all of it.** For every pack marked "Claude" below, the download was confirmed to work from this Mac without a browser or an account, itch.io pages included. Eleven of them were downloaded and opened to see what is inside. The exceptions are in [What needs you](#what-needs-you).
- **Sound is the part that can't be chosen without you.** Claude can fetch the files and wire them up, but can't hear them.

![Five KayKit mannequins recoloured to five suit colours, in five poses: idle, hit, cheering, crouching, dead](images/asset-proof-contestants.png)

*The check that it works: the KayKit mannequin loaded in Godot 4.7.2 on this Mac (GL Compatibility), with its suit recoloured in code and animations taken from three separate files. Left to right: idle, hit, cheering, crouching, dead. The props behind are placed carelessly; only the figures matter here.*

## Rules for what we take

1. **Free, and free to ship.** CC0 first. Attribution licences (CC BY, OFL) are fine and go in a credits file. Nothing non-commercial, nothing "free for jams", nothing without a stated licence: the game is on itch.io now and may be sold later.
2. **One look.** A pack that doesn't match the two families needs a strong reason.
3. **Light.** This has to run on an older Intel Mac in GL Compatibility. Low-poly, flat colours or one small texture, no normal maps.
4. **No real brands, and nothing from *Dungeon Crawler Carl*.** That rules out fantasy adventurers as contestants.

## Get these

"Fetch" says who can download it: **Claude** means the download works from this Mac without a browser or an account.

### People

| Pack | Source | Licence | Size | What for | Fetch |
|---|---|---|---|---|---|
| KayKit Character Animations 1.1 (free tier) | [itch.io](https://kaylousberg.itch.io/kaykit-character-animations) | CC0 | 14 MB | **Contestants.** One mannequin (6,916 triangles, a 23-bone rig) and 131 animation clips in eight files | Claude |
| Kenney Mini Characters | [kenney.nl](https://kenney.nl/assets/mini-characters) | CC0 | 2.4 MB | **The studio audience and crew.** 12 clothed figures at 723 triangles each, 32 clips (idle, sit, yes, no, die). Cheap enough for a crowd | Claude |

What the stage shows today, and the clip that replaces it:

| The stage shows | Clip |
|---|---|
| Standing | `Idle_A`, `Idle_B` |
| Walking on as the room changes | `Walking_A` |
| Flinching while the roll spins | `Dodge_Backward`, `Melee_Blocking` |
| Hit and knocked back | `Hit_A`, `Hit_B` |
| Badly hurt | `Crouching` |
| At 1 HP | `Sit_Floor_Idle`, `Crawling` |
| Dead | `Death_A` then `Death_A_Pose` |
| Survived a gasp | `Cheering` |
| A Fainter | `Lie_Down`, `Lie_Idle` |
| Making a run for it | `Running_A` |
| A Pleader, or a star asking for the mic | `Waving` |
| Showrunners at the other desks | `Sit_Chair_Idle`, `Working_A` |

The mannequin replaces the showrunner models from our own Blender pipeline too, if we want one look for everyone in the building.

### Rooms and hazards

| Pack | Source | Licence | Size | What for | Fetch |
|---|---|---|---|---|---|
| KayKit Mini-Game Variety Pack 1.2 | [itch.io](https://kaylousberg.itch.io/kay-kit-mini-game-variety-pack) | CC0 | 15 MB | Swipers, a spike roller, targets, bombs, gates, hoops, barriers, team-coloured floor tiles. The closest thing to a deadly obstacle course | Claude |
| KayKit Platformer Pack 1.0 (free tier) | [itch.io](https://kaylousberg.itch.io/kaykit-platformer) | CC0 | 22 MB (5 MB as glTF) | Platforms, arches, pipes, railings, springs, arrows and a FINISH sign, each in four colours. The set the rooms are built from | Claude |
| Kenney Platformer Kit | [kenney.nl](https://kenney.nl/assets/platformer-kit) | CC0 | 4.6 MB | Saw, spike blocks, spike traps, conveyor belt, bomb, lever, button, crates, barrels | Claude |
| KayKit Halloween Bits | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Halloween-Bits-1.0) | CC0 | 5 MB | The Chapel, and what a death leaves behind | Claude |
| KayKit Restaurant Bits | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Restaurant-Bits-1.0) | CC0 | 10 MB | The Sponsor Lounge, craft services, the Green Room | Claude |
| KayKit Space Base Bits | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Space-Base-Bits-1.0) | CC0 | 5 MB | Corridors and the Lift: sterile, corporate, slightly wrong | Claude |
| KayKit Dungeon Remastered | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Dungeon-Remastered-1.0) | CC0 | 26 MB | Only its traps, chains and cages, for the Armoury and Blade Hall. The rest is too medieval | Claude |

### The control room

| Pack | Source | Licence | Size | What for | Fetch |
|---|---|---|---|---|---|
| Kenney Furniture Kit | [kenney.nl](https://kenney.nl/assets/furniture-kit) | CC0 | 5 MB (2 MB as glTF) | Desks, desk chairs, computer screens and keyboards, a vintage television with an antenna, speakers, lamps, a coffee machine, sofas, plants, cardboard boxes | Claude |
| KayKit Furniture Bits | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Furniture-Bits-1.0) | CC0 | 3.5 MB | More of the same in the KayKit look: shelves, tables, rugs | Claude |
| KayKit Prototype Bits | [GitHub](https://github.com/KayKit-Game-Assets/KayKit-Prototype-Bits-1.0) | CC0 | 5.5 MB | Plain blocks, doors and signs for walls and anything we haven't found | Claude |

### Cards, icons and the screen

| Pack | Source | Licence | Size | What for | Fetch |
|---|---|---|---|---|---|
| game-icons.net | [GitHub](https://github.com/game-icons/icons) | CC BY 3.0 (credit each artist) | 4 MB | **Card art.** Over 4,000 one-colour SVG icons: saws, blades, lightning, water, traps, hearts. Also perks, statuses and sponsor logos. They suit the cue cards because they print in one ink | Claude |
| Kenney Emotes Pack | [kenney.nl](https://kenney.nl/assets/emotes-pack) | CC0 | small | Speech bubbles over a contestant's head: anger, fear, hearts, a question mark. Shows defiance on the stage | Claude |
| Kenney Game Icons, Board Game Icons | [kenney.nl](https://kenney.nl/assets/game-icons) | CC0 | small | Interface icons: sound, full screen, pause, arrows, locks | Claude |
| Kenney Ranks Pack, Medals | [kenney.nl](https://kenney.nl/assets/ranks-pack) | CC0 | small | Fame, the desk ranking board, endings reached | Claude |
| Kenney Input Prompts | [kenney.nl](https://kenney.nl/assets/input-prompts) | CC0 | small | Key and mouse pictures for the help line and the handbook | Claude |
| Kenney Particle Pack, Smoke Particles, Splat Pack, Light Masks | [kenney.nl](https://kenney.nl/assets/particle-pack) | CC0 | small | Sparks, steam, splashes, something red, and spotlight cones for the Finale Stage | Claude |
| VT323, Share Tech Mono | [Google Fonts](https://github.com/google/fonts) | OFL | small | A monitor typeface for camera labels and timestamps. Anton stays the headline face | Claude |
| Special Elite | [Google Fonts](https://github.com/google/fonts) | Apache 2.0 | small | A typewriter face for the notes contestants leave | Claude |

### Sound

Every sound in the game is a synthesised placeholder today, and nobody has listened to them. These replace them.

| Pack | Source | Licence | What for | Fetch |
|---|---|---|---|---|
| Kenney Casino Audio | [kenney.nl](https://kenney.nl/assets/casino-audio) | CC0 | The desk: cards sliding, placed, fanned, shuffled; chips for the budget | Claude |
| Kenney Interface Sounds, UI Audio | [kenney.nl](https://kenney.nl/assets/interface-sounds) | CC0 | Buttons, the shop, the Network tree | Claude |
| Kenney Impact Sounds | [kenney.nl](https://kenney.nl/assets/impact-sounds) | CC0 | Hits: punch, metal, glass, plank, a heavy bell | Claude |
| Kenney Digital Audio, Sci-fi Sounds | [kenney.nl](https://kenney.nl/assets/digital-audio) | CC0 | The System, static, a cut-in, a hijacked feed | Claude |
| Kenney Music Jingles | [kenney.nl](https://kenney.nl/assets/music-jingles) | CC0 | 85 stings in five sets (steel drum, pizzicato, sax, 8-bit, hit): the 1 HP fanfare, target met, cancelled, a sponsor's ident | Claude |
| Kenney Voiceover Pack | [kenney.nl](https://kenney.nl/assets/voiceover-pack) | CC0 | An announcer, male and female: "final round", "congratulations", "game over", "you win", "you lose", "correct", "wrong", "hurry up", "time over", and 1 to 10 | Claude |
| BigSoundBank | [bigsoundbank.com](https://bigsoundbank.com) | CC0 | **The crowd,** which Kenney doesn't have: applause from 150 and 600 people, cheers, drum rolls | Claude |
| OpenGameArt, CC0 only | [opengameart.org](https://opengameart.org) | CC0 | Spare applause ("Applause in a large hall or church") | Claude |

Still missing after all of that: **a crowd gasp and a crowd boo.** The game's central sound is the gasp. Freesound has them under CC0 but needs an account (see below).

### Music

There is no music in the game. Two sources, and they do different jobs.

| Source | Licence | What for | Fetch |
|---|---|---|---|
| Kevin MacLeod, [incompetech.com](https://incompetech.com) | CC BY (credit required) | Named tracks with a known character. Candidates, all confirmed to download: *Happy Happy Game Show* (title screen, the Network), *Local Forecast – Elevator* (the shop: hold music), *Lobby Time* (casting, backstage), *Sneaky Snitch* or *Scheming Weasel* (corridors), *Hidden Agenda*, *Covert Affair* or *Spy Glass* (the resistance), *Deadly Roulette* (Finale Stage), *Volatile Reaction* (cut-in, showdown) | Claude |
| Tallbeard Studios, [Music Loop Bundle](https://tallbeard.itch.io/music-loop-bundle) | CC0 (per its page) | Over 200 seamless loops, in eleven zips of 28 to 152 MB. For episode beds that loop for minutes without a credit line | Claude |

The tracks were chosen by title and reputation. Nobody listened to them in this session. Each is 2 to 10 MB as MP3; eight of them add about 50 MB to the build, so pick four or five.

## What nothing free covers

Looked for and not found under a usable licence: **a television camera, studio spotlights and rigging, a boom microphone, a host's podium, an applause sign, an ON AIR light.** The things that say "television studio".

Two ways to get them:

1. **Build them in our Blender pipeline** (`tools/blender/`). They are boxes and cylinders, the pipeline already makes vertex-coloured models, and they would match exactly. This is the recommendation: about eight small models.
2. **Poly Pizza** has single models of most of them, many CC0. Claude can pull them through the Blender add-on, which is running but has Poly Pizza switched off (see below).

## Looked at and left out

| Pack | Why not |
|---|---|
| Quaternius Universal Base Characters | 129 MB of realistic bodies in underwear with normal maps. Wrong look, too heavy, and they would need clothes |
| Quaternius Universal Animation Library 1 and 2 | Good and CC0, but the free tier has 43 clips each, not the 120 advertised (the rest are in the paid tier), on a 13,700-triangle mannequin that doesn't match the props. KayKit gives more for less |
| KayKit Adventurers | Same rig as the mannequin, but knights, mages and rogues |
| Kenney Blocky Characters | 72 triangles and no skeleton: too stiff for a figure the whole game is about watching |
| Quaternius Sci-Fi Essentials Kit | 159 MB for a few animated screens |
| itch.io: Game Show Assets, TV Set, Office Details Pack | Free, but no licence stated, or "for jam projects" |
| itch.io: Game Show Music Pack, Game Show SFX, announcer voice packs, Applause Sound Effects Pack | Paid ($4 to $10). If one thing is ever bought, the $4 music pack is the one |

## What needs you

- **Your ears.** Claude can't hear. The plan for sound is that Claude brings in a short list for each moment (three gasps, three hit sounds, three stings for 1 HP) and builds a page in the game that plays them, and you pick.
- **The gasp and the boo.** Freesound has both under CC0 but downloads need a login. Either download a few yourself (search "crowd gasp" and "crowd boo", filter by "Creative Commons 0") and drop them in a folder, or we synthesise a gasp from the applause recordings and see if it passes.
- **Poly Pizza and Poly Haven, if wanted.** In Blender: press N in the 3D viewport, open the MCP panel, tick "Use assets from Poly Pizza" (it asks for a free API key from poly.pizza/settings/api) and "Use assets from Poly Haven". Not needed if we build the studio props ourselves.
- **A yes on the look.** The picture at the top is the decision. If a smiling mannequin in a boiler suit isn't the contestant you had in mind, say so before anything is brought in: the rest of the list follows from it.

## How it comes in

- **Where:** `assets/third_party/<pack>/`, with the pack's own licence file beside it. Only the files the game uses, and only the glTF versions: the whole "get these" list should come to roughly 30 MB that way, before music (an estimate from the glTF folders measured so far). The original zips are not committed.
- **Credits:** `CREDITS.md` at the top of the project, and a credits page in the handbook. CC0 packs get a thank-you; game-icons.net artists and Kevin MacLeod get the credit line their licences ask for.
- **Characters:** `ActorModel` (`scripts/models/actor_model.gd`) already loads a model and plays its animations. The mannequin's clips come in separate files that share a skeleton, so they are merged into one library at load, and each contestant gets a copy of the texture with the suit recoloured (that is what the test above did).
- **Where they show:** the stage on the programme monitor is drawn from shapes today (`stage_view.gd`). The roadmap's plan is a small 3D room rendered into that monitor: fixed camera, low resolution, a low frame rate. That is the first place to try the mannequin, with one room, before any other pack is brought in.
- **Fetching from itch.io:** a free page there gives its files after two clicks ("No thanks, just take me to the downloads", then "Download"). A short script does the same two requests. It works only for files the page gives away, and it was used here for seven packs.

## Order of work

1. **One room, as a feel test.** The mannequin and the Mini-Game Variety Pack on the programme monitor, in the Green Room, with idle, hit, 1 HP and dead. Check the frame rate. This answers the roadmap's open question about whether a 3D feed is worth it.
2. **Sound.** The Kenney packs, the crowd and the listening page; then you pick.
3. **Card art.** A game-icons.net icon for each of the 53 cards.
4. **The rest of the rooms,** one pack at a time, as the feel test allows.
5. **The control room:** furniture, then the studio props from Blender.
6. **Music,** last, once the sounds are settled and it is clear how much room they leave.
