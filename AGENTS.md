# Remi Studio Light: only what makes games

**New project: one command.** Tool `start_game`, or with Godot 4.7: `godot --headless -s tools/studio.gd -- new side-action ../my-game "My Game"`.

From a sentence to a running game: `SKILL.md`. Commands: `node studio.mjs` (the same tools over MCP: `mcp.mjs`).

- Never write into this folder while making a game. Write into the game's folder.
- A game has its own `AGENTS.md`: what to change where, and its full tool list (`node tools/godot/cli.mjs list`).
- A kind of 2D game that `start_game` does not have: `game_plan` gives its plan and prompt. 2D pictures from a 3D body: `sprites`. A painted place or figure from words: `paint_place`, `paint_figure`. Hands of ice, fire ...: `element_hands`.
- Handbook: read sections, never whole chapters (tool `handbook`). The tables below are what it looks in.
- Chapters name example games and pictures of the full studio (GhostChatDev/remi-2d-and-3d-studio). They are not here. `game_kit`, `make_image` and `playtest`, which some of them name, are no tools of this folder: use `start_game`, `sprites`, `check_game`.
- Changing this studio: change it here. Its tests are listed in `README.md`.

## A. Kind of game (read once, at the start)

| Game | Read | Kits in `proof/arcade/kit/` |
|---|---|---|
| Castle to explore, metroidvania | 42 A5, 38 §1-4, 36 §1 | action draw feel sprite rig sound test |
| Roguelite, new run every time | 42 A5, 38 §5-7, 36 §1 | action draw feel sprite rig sound test |
| Blade action | 42 A4, 37 part B, 36 §1-2 | action draw feel sprite rig sound test |
| Painted combo action RPG | 18 recipe 3, 45 §1-3, 36 §1-2 | combo tale paint world action feel sound test |
| Run-and-gun | 42 A3, 37 part A, 36 §1 | action draw feel sprite rig sound test |
| 2D fighter | 42 A2, 32 §1-3 | fight rig sprite sound test |
| 3D fighter | 42 A1, 32 §1-3, 33 §1-4 | fight rig sound test |
| Creature RPG | 39 §1-3, 42 A6 | rpg sound test |
| 3D sword adventure (start: `adventure`) | 42 A7, 21 §1-5 | rig action sound test |
| Online or co-op | 42 A8, 35 §1-3 | net fight rig sound test |
| Other 3D game | 29 §1-2, 20 §1-2, 31 (one recipe) | rig sound test |
| Other 2D game | 48 (one of 44 plans), 02 (one genre: `grep "^48" CONTENTS.md`) | action sound test |

## B. Job (read when you do it)

| Job | 2D | More for 3D |
|---|---|---|
| Brief, idea | 01 §1-11, 07 step 0 | 01 §1b |
| Project, input, tests | 07 step 1, 08 §1, 08 §5, 41 §1 | 20 §1-4 |
| Move and jump | 04 §1-2, 04 §7, 36 §1 | 21 §1-5 |
| Hits, combos, shake, freeze | 04 §3, 04 §5, 36 §2-3 | 33 §4 |
| Blade light, dust, cloth, sparks: one line | 36 §8-9 | |
| Hand and arm of ice, water, fire, earth, wind, light; blade, breaking | 49 §1-2 | |
| Camera | 04 §4, 36 §6 | 21 §5, 33 §2 |
| Foes and bosses | 36 §4-5, 34 §4-5 | 34 §6 |
| Levels | 11 §1-6, 36 §7 | 29 §2-4 |
| Art style | 24 §1-5, 03 part 2, 03 (one style) | 25 §1-3, 27 §1-2 |
| Animation, judging motion | 04 §6, 19 §4-6, 41 §9 | 28 §1-5 |
| Pixel heroes by code | 40 §7 | |
| Pixels, 3D, 2D from 3D | 40 §1-4, 43 §9, 47 §3 | 47 §2 |
| Drawn sprites and sheets | 19 §2-3, 19 §8, 13 §3-6 | 26 §1-5 |
| Sound and music | 05 §1-4, 05 §7, 40 §5-6, 40 §8-9 | 30 §2 |
| Story, quests, talk; kit `tale`: also shop, crafting, levels, map | 22 §1-5, 23 §1-4 | |
| HUD, menus, settings | 12 §1-7 | 30 §1 |
| Saves | 08 §9 | |
| Playtest, balance | 14 §1-4, 41 §3-4 | |
| Accessibility | 15 §1-6 | 21 §7 |
| Speed, phones | 07 step 14, 13 §9 | 30 §3 |
| Export, store | 08 §10, 09 §1-5, 16 §1-4 | |
| Names, licences, what not to copy | 10 §1-4 | |
