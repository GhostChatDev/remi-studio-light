---
name: remi-studio-light
description: Makes a small 2D or 3D Godot 4 game that plays, from a sentence, and checks and looks at it. Use when somebody asks for a game (fighter, platformer, run and gun, runner, boss fight, 3D adventure, sneak and shoot) or for work on a game this studio made.
---
# From a sentence to a running game

`S` is `node <this folder>/studio.mjs`. Run it from the game's folder. Never write into the studio. Long work answers `running`: run its `next`.

1. Pick the kind: `S start_game` lists them. "Godot: command not found" means: install Godot 4.7 first.
2. In an empty folder (README, licence, .gitignore may be there): `S start_game '{"kind":"side-action","title":"Name"}'`.
3. Read the game's `AGENTS.md`: what to change where. Change `game/`, never `kit/`.
4. `S check_game` must pass. A SCRIPT ERROR is red.
5. `S look` and LOOK at the picture. No screen: it shows only the art; see the game by web export or show_game.
6. Make one thing the person asked for. Then steps 4 and 5 again.
7. Stuck on how: `S handbook '{"words":"coyote time"}'`, then `S handbook '{"what":"36 §2"}'`. Never whole chapters.
8. More: `S add '{"what":"foe","name":"bat","like":"flyer","colour":"green"}'` (side-action); `S play_test` says too hard or too easy.
9. Commit the made files (Ghost Code: commit_made_files).
10. Say in plain words what was made, how to play it, and what you did not check. Own names, looks and tunes only.
