# Remi Studio Light

Remi 2D and 3D Studio with only what makes games. About 80 MB.

**What you can do with it:** say "make me a game" to Ghost Code, Claude or another coding app. It makes a small game that plays, checks it, and shows you a picture of it.

**Eleven kinds to start from:** blank (an empty 2D game that runs, for any other kind), platform (run and jump, nobody fights), side-action, castle, duel (fighter), endless-run, run-shoot, jazz (boss fight), adventure (3D), sneak-shoot (3D), town (3D).

**Any other kind of 2D game:** there is a plan with a ready prompt for 44 kinds, from tower defense and farming to card games, puzzles and quizzes (`light/2D-GAMES.md`, tool `game_plan`). It is not a finished game: it is what a coding app needs to build one.

**3D as the helper for 2D:** one command turns a 3D body with bones into flat pictures for a 2D game, as pixels or painted, from the side, from above or in all directions (tool `sprites`). Every picture has the same size, light and line, and a new move costs no drawing.

## How to use it
- **Ghost Code:** pick this repository with the + menu, next to your game's repository. Then say what game you want.
- **Claude Code, Cursor and other apps that speak MCP:** open this folder and say yes to the server `remi`. From another folder, its start file is `mcp.mjs`, run with `node`.
- **A terminal:** `node studio.mjs` lists the tools.

You need Godot 4.7 and Node 18 or newer. `node tools/setup.mjs godot` fetches Godot.

## What is not here
The web page, the design pictures, the example games and the game templates made of them (they stay in GhostChatDev/remi-2d-and-3d-studio), and some songs that a command can make again.

## Changing this studio
This is the source of the tools, kits, starters and handbook: change them here. All tests:
```
node --test --test-concurrency=1 tests/light.test.mjs
node --test tools/godot/tests/*.test.mjs tools/kit.test.mjs
node --test design/source/*.test.js
python3 -m unittest discover tools/engine/tests
proof/run-tests.sh
```

## Licences
What you may do with this studio: `LICENSE`, the same as in the full studio. The games you make with it are yours. Notices of other people's parts came along as they are: `tools/web/LICENSE.txt` and `COPYRIGHT.txt` (the Godot engine), `starters/sneak-shoot/art/OFL.txt` (a font).
