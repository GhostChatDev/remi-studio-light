# Start here: how to use the 2D and 3D Game Studio

This project turns Ghost Code into a small game studio. It makes 2D games, 2.5D board games (flat grid rules, shown with a 3D camera) and 3D games. You make ONE Ghost Code project with these files and use it for every game you make. Each game gets its own GitHub repo. The studio stays the same.

**3D is newer than 2D here.** Files 20 to 31 cover it, and the small game proof/relay-yard shows that they work together. Bodies with bones, foes who find their way, physics with Jolt and falling bodies are proven in the arcade (*Last Lantern* and *Hollow Tor*). Still not proven: baked light, AnimationTree (our poses come from code), models from Blender or a pack with bones, and speed on a real phone.

**Fighters, action, castles, monsters, co-op.** Files 32 to 42 come from proof/arcade: nine small games and rooms on shared, tested kits. If your game is of such a kind, start from its kit, not from nothing. The recipes are in 42 arcade recipes.

**AIs read little, on purpose.** AGENTS.md is the table of contents: kind of game and job, then the few sections to read. CONTENTS.md lists every section with its lines and size. Together the chapters are about 150,000 tokens; the reading for one job is a few thousand.

## What is in the box

| File | What it is for | When Ghost Code reads it |
|---|---|---|
| PROJECT-INSTRUCTIONS.md | Paste it into the project's Instructions box. The rules for every session. | Every session |
| 01-GAME-BRIEF-TEMPLATE.md | The form you fill for each new game. Section 1b picks the rules (2D tiles, grid board or 3D space) apart from the look. | Step 0, and whenever it is unsure |
| 02-GENRES.md | 33 genres: what makes each one fun, the numbers, the traps. | Step 0 and step 2 to 5 |
| 03-ART-STYLES.md | 28 art styles, sizes, palettes, picture prompts. | Step 7 and every art step |
| 04-FEEL-AND-MOTION.md | Game feel: jump, run, hits, camera, juice, with numbers. | Step 2, 3, 8, 13 |
| 05-SOUND.md | Sound effects, music, mixing, buses. | Step 9 |
| 06-STORY-AND-WORLD.md | Story shapes, characters, world bible, cutscenes. | Step 0, 12 |
| 07-BUILD-PLAN.md | Steps 0 to 16, each with a ready prompt. | Every step |
| 08-GODOT-TECH.md | Folders, scenes, input, saves, exports, Steam, phones. | Step 1 and most steps |
| 09-SHIP-CHECKLIST.md | Steam, App Store, Google Play: what they need. | Step 15, 16 |
| 10-ORIGINALITY-AND-SAFETY.md | Style vs copy, AI art, licences, fair money. | Always |
| 11-LEVEL-DESIGN.md | Teaching without words, pacing, room sizes, gates, difficulty numbers, heatmaps, levels in Godot. | Step 5 and every level batch (12) |
| 12-UI-HUD-AND-MENUS.md | HUD per genre, safe areas, sizes, controller focus, button prompts, menus, settings, themes, translation. | Step 5 (HUD), 10, 14 |
| 13-ASSET-PIPELINE.md | Art, sound and font folders, names, sheets, import settings, cut-outs, palette file, credits, size budgets. | Step 7, 8, 9 and every art batch |
| 14-PLAYTEST-AND-BALANCE.md | Running playtests, what to write down, a local play log, balance spreadsheets, difficulty modes. | Step 6 and content batches (12) |
| 15-ACCESSIBILITY.md | Remapping, hold or toggle, colour-blind cues, subtitles, flashes, assists, one-handed play, a checklist. | Step 10, 13 |
| 16-STORE-PAGE-AND-TRAILER.md | Store pictures, trailer shot list, description, tags, press kit, demo, wishlists, price, community, launch week. | Step 16 (and the store page early, after step 6) |
| 17-GAME-IDEAS.md | 30 small original game pitches, each with a genre, an art style and one special mechanic. | Step 0, when picking an idea |
| 18-GAME-RECIPES.md | 6 full recipes for a kind of game (gothic castle metroidvania, roguevania action, painted combo action RPG, side-view tactics shooter, arcade commando run-and-gun, 2.5D arena bomber party game): mechanics, numbers, art, sound, build order and a ready prompt. | Step 0, when you want that kind of game; step 7 for its art |
| 19-CHARACTER-AND-ANIMATION-SHEETS.md | Character sheets, turnarounds, pose and animation sheets, with picture examples. | Step 7 and 8, and every character batch (12) |
| 20 3D foundations | 3D space only: metres, axes, scenes, collision layers, measured in the proof game proof/relay-yard. | Step 1 and 2 of a 3D space game |
| 21 3D movement and camera | 3D space only: input, forward follows the view, gravity, a 1.2 m jump in 0.4 s, slopes, camera limits, sensitivity, reduced motion. Measured in proof/relay-yard. | Step 2 of a 3D space game |
| 22 Story bible and quests | Every game with a story: theme, arcs, villains, quests, side stories, one full worked example. | Step 0 (story) and content batches (12) |
| 23 Dialogue and cutscenes | Writing lines, choices, the tested dialogue system in proof/relay-yard, cutscene cameras, voice, translation. | Step 5 and 12, whenever people talk |
| 24 Art direction | 2D and 3D: five decisions, squint tests, colour script, key picture, the 3D style lock. | Step 7, before any final art |
| 25 3D art styles | 12 live 3D styles with real Godot screenshots and the settings to copy. | Step 7 of a game with live 3D models |
| 26 3D models and materials | Where models come from, sizes, budgets, textures, import, licences. | Step 7 and every 3D asset batch |
| 27 3D light and effects | Sun, night, fog, lamps, particles, screen effects, with numbers. | Step 7 and 13 |
| 28 3D characters and animation | Parts or bones (both proven), feet that do not slide, blending, small life. | Step 8 |
| 29 3D genres and levels | 12 kinds of 3D game, sizes in metres, leading the player. | Step 0 and 5, every 3D level |
| 30 3D interface, sound and speed | HUD in 3D, sound with a place, quality settings. | Step 9, 10 and 14 |
| 31 3D game recipes | 4 complete plans that start from the proof game. | Step 0 of a 3D game |
| 32 Fighting game rules | Steps, frame data, guard, throws, juggles, reading buttons, balance by machines. | Step 3 and 4 of any fighting game. |
| 33 3D fighting games | Camera, side steps, bodies with bones, contact, stages, what a big studio has that we don't. | Step 2, 8 and 13 of a 3D fighter. |
| 34 Computer opponents | Slow eyes, habits, five levels, attack tokens, fair warnings, walking foes in 3D. | Step 4, every game with foes. |
| 35 Online play | Rollback, replays, co-op with one host, what the real internet still needs. | Before step 2 if you want online, and again after step 6. |
| 36 2D action kit | Four heroes as numbers, dash, freeze, shake, foes that warn, bosses as data. | Step 2 to 4 of a side-view action game. |
| 37 Run-and-gun and blade action | Weapons, waste of animation, bosses that break apart, ranks, trials. | Step 3, 11 and 13 of these games. |
| 38 Castles and runs | Room graph, gates, proof that it can be finished, seeds, synergies. | Step 5 of a metroidvania or roguelite. |
| 39 Monster RPG | Rules, balance by thousands of battles, maps and stories as data, legal care. | Step 0, 3 and 12 of a creature game. |
| 40 Baked sprites and retro sound | Pixel sheets from 3D bodies, palettes, backgrounds, chip sound, tunes as text. | Step 7 and 9 of a pixel art game. |
| 41 Testing games with bots | Bots that play to the end and look at the camera, breaking things on purpose, one test runner. | Every step with tests. |
| 42 Arcade recipes | 8 plans that start from the tested kits in proof/arcade. | Step 0 of a fighter, action game, castle, monster RPG, sword adventure or co-op game. |
| 43 Hero from pictures | One picture of a hero, cut by Python into pieces that do every move. | Step 7, when the hero is painted and seen from the side. |
| 44 Godot tools for AI | Which tool in tools/godot for which moment, and the working loop. | From the first line of code on, when an AI builds the game. |
| 45 Painted duel formula | What a finished painted duel adventure taught us: duels, crowds, two heroes, the first minute, in numbers. | Steps 1 to 4 of an action adventure with sword or staff. |
| 47 Paint to 3D and pixel | One painted figure as a 3D file with bones and moves, or as pixel art: both formulas and their tools. | When you want a figure in another look or another program. |
| 48 2D game plans | A plan with a ready prompt for each of 44 kinds of 2D games: what to start from, the smallest version, numbers, build order. | Step 0, whenever you know which kind of 2D game it shall be. Read one. |
| 49 Element hands | A hand and arm that turn into ice, water, fire, earth, wind or light, the blade that grows out of the fist, how each breaks on the foe. Kit, tool and numbers. | When a hero shall fight with an element. |

## Setup, once (about 10 minutes)
1. In Ghost Code, make a new project. Name it "Game Studio" (or any name you like).
2. Open PROJECT-INSTRUCTIONS.md, copy everything, paste it into the project's Instructions box.
3. Add files 00 to 44, AGENTS.md and CONTENTS.md to the project as project files.
4. Pick the agent you build games with (a game agent, like Ghost Gamer, gets the game tools: game_kit, playtest, make_image).

## Make a game (every game)
1. **Make a new, empty GitHub repo** for the game (for example `cloud-diver`). Connect it to the session.
2. **Fill the brief.** Copy 01-GAME-BRIEF-TEMPLATE.md and fill it in. Short answers are fine. Not sure? Leave a line empty and write "help me pick". Look at the filled example at the bottom of 01.
   **Pick your rules (section 1b of the brief).** Rules are how the player moves. Look is only how it is drawn. Skip 1b for a normal 2D game: it stays 2D with tiles. How Ghost Code reads your brief:
   - Old 2D brief, or sprites baked from 3D models: 2D tiles. Nothing to change.
   - Grid game shown with 3D toy models and a fixed camera (like the arena bomber), and you wrote `Grid board` in Rules: `Grid board`, units in cells.
   - Explorer where ramps, heights or a wall hiding the hero change play, and you wrote `3D space` in Rules: `3D space`, units in metres (movement and camera: 20 and 21; art, light, characters, levels and sound: 24 to 30).
   - You leave Rules empty and the art, the camera or your 1b Look or Camera asks for live 3D models (for example "3D style", an orbit camera, or the arena bomber with toy 3D models): Ghost Code asks one question, "Do height and depth change how you play?" It never guesses from the art. Yes gives `3D space`. No gives `Grid board` if your brief says the game is played on a grid of cells, otherwise `2D tiles`. It tells you the result in one line.
   - You leave Camera blank in 1b and in section 1: 2D tiles uses the camera the genre in 02 names; Grid board uses fixed 3D angle (a tilted fixed view of the board, as the arena example in 01 does; for a flat view write top-down in section 1 or here); 3D space uses behind the player (orbit). The Rules pick it, never the Look. Ghost Code says it in one line.
   - Two lines of your brief disagree: Ghost Code shows both and asks which is right.
3. **Step 0:** start a new session, paste the step 0 prompt from 07-BUILD-PLAN.md and your brief. Ghost Code checks it, fixes holes, and saves it as GAME-BRIEF.md in the repo.
4. **Steps 1 to 16:** one new session per step. Copy the step's prompt from 07, fill the `{placeholders}`, paste, send.
5. **Merge, then play, then the next step.** Never start a step before the one before is merged.

## Golden rules for you
- **Your idea leads.** You bring the idea: a few lines, a sketch, screenshots of games you love. Ghost Code turns it into a complete game: it fills the gaps (core loop, levels, numbers, art style, sound, menus) from this handbook, asks before it changes your idea, and never swaps it for its own. Your pictures and the games you name are references for the look, the feel and the mechanics, never something to copy (10).
- **Start every message with "Build it:"** for a building step. (A message that starts with "Do ..." can be read as a question, and the session only reads.)
- **One step per session.** Long sessions forget and cost more.
- **Play every build yourself** after each merge (Web build on your phone, or the desktop build). Write 3 lines in the next prompt: what felt good, what felt bad, one thing to change.
- **Fun first, pretty later.** Steps 2 to 6 use gray boxes on purpose. If the gray box is not fun, art will not save it. Change the feel or the idea first.
- **Small game first.** Your first game should be "small" in the brief (one world, 30 to 90 minutes). Finish it. Then go bigger.
- **Ask for numbers, not adjectives.** "Jump feels floaty" is fine, but "make the fall faster, gravity x1.8 when falling" is better. File 04 has the words and the numbers.

## The order (short)
```
0 Brief -> 1 Skeleton -> 2 Movement -> 3 Main action -> 4 Enemy + hazard
-> 5 First level (vertical slice) -> 6 Playtest -> 7 Art style lock
-> 8 Animation -> 9 Sound -> 10 Menus + settings -> 11 Saves
-> 12 Content (many small batches) -> 13 Polish -> 14 Speed + phones
-> 15 Store builds -> 16 Launch
```
Steps 12 and 13 repeat many times. Everything else happens once.

Stop points (ask yourself before going on):
- **After step 6:** is the vertical slice fun for 5 minutes? If not, fix it or change the idea. It is cheap now and very expensive later.
- **After step 11:** is the game "done but small"? Ship a demo or a Web build to friends before making more content.

## Reuse it for the next game
1. Make a new repo. New brief. Same project, same files.
2. Copy what worked from the last game into the new brief ("Movement numbers: take FEEL.json from cloud-diver as a start"). Ghost Code can read your old repo if you connect it.
3. If you learned a lesson (a number that always works, a mistake to avoid), add it to the right handbook file (for example 04 or 08) so every future game gets it.
4. Keep PROJECT-INSTRUCTIONS.md the same unless a rule was wrong.

## What Ghost Code cannot check for you
- How it **looks** and **sounds**: the Godot checks run with no screen and no speakers. You are the eyes and ears. This includes a 3D camera: only you can see if a wall hides the hero.
- A **real phone** and a **real controller**: play on them yourself before a store release.
- **Fun:** only people playing can tell. Watch a friend play without helping.
- **Store and legal rules:** they change. File 09 and 10 say what to check, but read the store's own page before you submit.
