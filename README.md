# Remi Studio Light

Remi 2D and 3D Studio with only what makes games. About 80 MB.

**What you can do with it:** say "make me a game" to Ghost Code, Claude or another coding app. It makes a small game that plays, checks it, and shows you a picture of it.

**Eleven kinds to start from:** blank (an empty 2D game that runs, for any other kind), platform (run and jump, nobody fights), side-action, castle, duel (fighter), endless-run, run-shoot, jazz (boss fight), adventure (3D), sneak-shoot (3D), town (3D).

**Any other kind of 2D game:** there is a plan with a ready prompt for 44 kinds, from tower defense and farming to card games, puzzles and quizzes (`light/2D-GAMES.md`, tool `game_plan`). It is not a finished game: it is what a coding app needs to build one.

**Painted pictures from words:** `paint_place` paints a whole place (sky, far hills, trees, ground, weather, hour) and `paint_figure` a person or a frog that moves, ready for Godot, with a picture of each. Needs Python with Pillow, numpy and scipy.

**Hands that turn into ice, water, fire, earth, wind or light:** `element_hands` puts them into a game: the arm becomes the matter, a blade grows out of the fist, and it breaks on the foe (chapter 49).

**3D as the helper for 2D:** one command turns a 3D body with bones into flat pictures for a 2D game, as pixels or painted, from the side, from above or in all directions (tool `sprites`). Every picture has the same size, light and line, and a new move costs no drawing.

## How to use it
- **One line, for every folder on your computer** (needs only Node 18 or newer). It says what it will do and asks first:
  ```
  curl -fsSL https://remi.ghostchat.tech/connect.js | node - claude-code        Mac, Linux
  irm https://remi.ghostchat.tech/connect.js | node - claude-code               Windows, PowerShell
  ```
  Instead of `claude-code`: `claude-desktop`, `cursor`, `codex`, `gemini`, `vscode`, `windsurf`.
- **Ghost Code:** pick this repository with the + menu, next to your game's repository. Then say what game you want.
- **Claude Code, Cursor and other apps that speak MCP:** open this folder and say yes to the server `remi`. From another folder, its start file is `mcp.mjs`, run with `node`.
- **A terminal:** `node studio.mjs` lists the tools.

You need Godot 4.7 and Node 18 or newer. `node tools/setup.mjs godot` fetches Godot.

## What is not here
The web page, the design pictures, the example games and the game templates made of them (they stay in GhostChatDev/remi-2d-and-3d-studio). A download as one file also leaves out some songs that a command can make again.

## Changing this studio
This is the source of the tools, kits, starters and handbook: change them here. All tests:
```
node --test --test-concurrency=1 tests/light.test.mjs
node --test tools/connect.test.mjs
node --test tools/godot/tests/*.test.mjs tools/kit.test.mjs
node --test design/source/*.test.js
python3 -m unittest discover tools/engine/tests
proof/run-tests.sh
```
GitHub runs all of them on every push (`.github/workflows/proof-checks.yml`).

## The handbook
Read one section, never a whole chapter (tool `handbook`).

| Chapter | What is in it |
|---|---|
| [00-START-HERE.md](00-START-HERE.md) | Setup, how to make a game, golden rules |
| [01-GAME-BRIEF-TEMPLATE.md](01-GAME-BRIEF-TEMPLATE.md) | The form for each new game |
| [02-GENRES.md](02-GENRES.md) | 33 genres: feeling, core loop, numbers, mistakes, how to build each in Godot |
| [03-ART-STYLES.md](03-ART-STYLES.md) | 28 art styles: sizes, palettes, outlines, picture prompts, which style suits which genre |
| [04-FEEL-AND-MOTION.md](04-FEEL-AND-MOTION.md) | Game feel with numbers |
| [05-SOUND.md](05-SOUND.md) | Sound effects, music, mixing |
| [06-STORY-AND-WORLD.md](06-STORY-AND-WORLD.md) | Story shapes, characters, world bible |
| [07-BUILD-PLAN.md](07-BUILD-PLAN.md) | Steps 0 to 16, each with a ready prompt |
| [08-GODOT-TECH.md](08-GODOT-TECH.md) | Folders, scenes, input, saves, exports |
| [09-SHIP-CHECKLIST.md](09-SHIP-CHECKLIST.md) | What Steam, the App Store and Google Play need |
| [10-ORIGINALITY-AND-SAFETY.md](10-ORIGINALITY-AND-SAFETY.md) | Style vs copy, AI art, licences, fair money |
| [11-LEVEL-DESIGN.md](11-LEVEL-DESIGN.md) | Teaching without words, pacing, difficulty, level checklist |
| [12-UI-HUD-AND-MENUS.md](12-UI-HUD-AND-MENUS.md) | HUDs, menus, controller focus, button prompts, scaling, languages |
| [13-ASSET-PIPELINE.md](13-ASSET-PIPELINE.md) | Folders, names, sprite sheets, import settings, credits |
| [14-PLAYTEST-AND-BALANCE.md](14-PLAYTEST-AND-BALANCE.md) | Running playtests, balancing with numbers |
| [15-ACCESSIBILITY.md](15-ACCESSIBILITY.md) | Remapping, colour-blind safety, subtitles, assists |
| [16-STORE-PAGE-AND-TRAILER.md](16-STORE-PAGE-AND-TRAILER.md) | Store page, trailer shot list, demo, launch week |
| [17-GAME-IDEAS.md](17-GAME-IDEAS.md) | 30 original small game pitches |
| [18-GAME-RECIPES.md](18-GAME-RECIPES.md) | 6 full game plans: mechanics, numbers, art, sound, build order and a ready prompt |
| [19-CHARACTER-AND-ANIMATION-SHEETS.md](19-CHARACTER-AND-ANIMATION-SHEETS.md) | Character sheets, turnarounds, pose and animation sheets |
| [20-3D-FOUNDATIONS.md](20-3D-FOUNDATIONS.md) | 3D space only: metres, axes, scenes and collision layers, measured in the proof game |
| [21-3D-MOVEMENT-AND-CAMERA.md](21-3D-MOVEMENT-AND-CAMERA.md) | 3D space only: input, gravity, a 1.2 m jump, slopes, camera limits, sensitivity, reduced motion |
| [22-STORY-BIBLE-AND-QUESTS.md](22-STORY-BIBLE-AND-QUESTS.md) | 2D and 3D: theme, character arcs, villains, quests, side stories, and one full story bible filled in |
| [23-DIALOGUE-AND-CUTSCENES.md](23-DIALOGUE-AND-CUTSCENES.md) | 2D and 3D: writing lines, choices that matter, the working dialogue system, 3D cutscene cameras, voice, translation |
| [24-ART-DIRECTION.md](24-ART-DIRECTION.md) | 2D and 3D: five decisions, squint tests, colour script, key picture, the 3D style lock |
| [25-3D-ART-STYLES.md](25-3D-ART-STYLES.md) | 12 3D art styles, each a real Godot screenshot of the same scene |
| [26-3D-MODELS-AND-MATERIALS.md](26-3D-MODELS-AND-MATERIALS.md) | 3D models and materials: where models come from, sizes, budgets, textures, import, licences |
| [27-3D-LIGHT-AND-EFFECTS.md](27-3D-LIGHT-AND-EFFECTS.md) | 3D light and effects: sun, night, fog, lamps, particles, screen effects, with numbers |
| [28-3D-CHARACTERS-AND-ANIMATION.md](28-3D-CHARACTERS-AND-ANIMATION.md) | 3D characters and animation: parts or bones, feet that do not slide, blending, small life |
| [29-3D-GENRES-AND-LEVELS.md](29-3D-GENRES-AND-LEVELS.md) | 3D genres and levels: 12 kinds of 3D game, sizes in metres, leading the player |
| [30-3D-INTERFACE-SOUND-AND-SPEED.md](30-3D-INTERFACE-SOUND-AND-SPEED.md) | 3D interface, sound and speed: HUD in 3D, sound with a place, quality settings |
| [31-3D-GAME-RECIPES.md](31-3D-GAME-RECIPES.md) | 3D game recipes: 4 complete plans that start from the proof game |
| [32-FIGHTING-GAME-RULES.md](32-FIGHTING-GAME-RULES.md) | Steps, frame data, guard, throws, juggles, reading buttons, balance by machines |
| [33-3D-FIGHTING-GAMES.md](33-3D-FIGHTING-GAMES.md) | Camera, side steps, bodies with bones, contact, stages, what a big studio has that we don't |
| [34-COMPUTER-OPPONENTS.md](34-COMPUTER-OPPONENTS.md) | Slow eyes, habits, five levels, attack tokens, fair warnings, walking foes in 3D |
| [35-ONLINE-PLAY.md](35-ONLINE-PLAY.md) | Rollback, replays, co-op with one host, what the real internet still needs |
| [36-2D-ACTION-KIT.md](36-2D-ACTION-KIT.md) | Four heroes as numbers, dash, freeze, shake, foes that warn, bosses as data |
| [37-RUN-AND-GUN-AND-BLADE-ACTION.md](37-RUN-AND-GUN-AND-BLADE-ACTION.md) | Weapons, waste of animation, bosses that break apart, ranks, trials |
| [38-CASTLES-AND-RUNS.md](38-CASTLES-AND-RUNS.md) | Room graph, gates, proof that it can be finished, seeds, synergies |
| [39-MONSTER-RPG.md](39-MONSTER-RPG.md) | Rules, balance by thousands of battles, maps and stories as data, legal care |
| [40-BAKED-SPRITES-AND-RETRO-SOUND.md](40-BAKED-SPRITES-AND-RETRO-SOUND.md) | Pixel sheets from 3D bodies, palettes, backgrounds, chip sound, tunes as text |
| [41-TESTING-GAMES-WITH-BOTS.md](41-TESTING-GAMES-WITH-BOTS.md) | Bots that play to the end and look at the camera, breaking things on purpose, one test runner |
| [42-ARCADE-RECIPES.md](42-ARCADE-RECIPES.md) | 8 plans that start from the tested kits in proof/arcade |
| [43-HERO-FROM-PICTURES.md](43-HERO-FROM-PICTURES.md) | One picture of a hero, cut by Python into pieces that do every move |
| [44-GODOT-TOOLS-FOR-AI.md](44-GODOT-TOOLS-FOR-AI.md) | The tools in tools/godot: which one when, the working loop of an AI, what not to believe |
| [45-PAINTED-DUEL-FORMULA.md](45-PAINTED-DUEL-FORMULA.md) | The formula of a whole painted duel adventure: duels won by balance, crowds, two heroes, the first minute, all with numbers |
| [47-PAINT-TO-3D-AND-PIXEL.md](47-PAINT-TO-3D-AND-PIXEL.md) | One painted figure as a 3D file with bones and moves, or as pixel art: the formulas and two tools |
| [48-2D-GAME-PLANS.md](48-2D-GAME-PLANS.md) | A plan with a ready prompt for each of 44 kinds of 2D games, from tower defense and farming to cards, quizzes and puzzles |
| [49-ELEMENT-HANDS.md](49-ELEMENT-HANDS.md) | A hand and forearm that turn into ice, water, fire, earth, wind or light, the blade that grows out of the fist, and how each breaks on the foe |

## Licences
What you may do with this studio: `LICENSE`, the same as in the full studio. The games you make with it are yours. Notices of other people's parts came along as they are: `tools/web/LICENSE.txt` and `COPYRIGHT.txt` (the Godot engine), `starters/sneak-shoot/art/OFL.txt` (a font).
