# {{title}}

A 2D game in Godot 4.7 from the side, made from the platform start: run, jump, spikes, a lever and its door, lights to gather. Nobody fights. It is the ground to build on: make it the game this person wants.

## First
1. Which kind shall it be? The studio's tool `game_plan` has a plan for every kind of 2D game (precision platformer, puzzle platformer, quiet horror ...).
2. Change `GameData.ROOMS` and the numbers of `HERO` in `game/data.gd`, play, change again.
3. New things in a room (crates, keys, a chase): `game/room.gd`, with a test that a bot solves the room.

## Commands (in this folder; on Windows Godot's `_console.exe`)
| | |
|---|---|
| Play | `godot` |
| Test all | `godot --headless -s tools/studio.gd -- check` (`check rooms`: only those) |
| See it | the studio's tool `look`: `tap jump at 10`, `hold right at 30 for 90` are the hands; `tap jump at 5`, then `tap 3 at 20` opens room 3 |
| Godot tools | `node tools/godot/cli.mjs list` |
| Apps | `node tools/apps/games.mjs android`, also `mac windows linux web ios`: into `build/apps` |

"Could not find base class": import once. Any SCRIPT ERROR is red, also with exit code 0.

## What to change where
| Wish | Place |
|---|---|
| Rooms, speed, jump, words, colours, thumb buttons | `game/data.gd` |
| Lever, door, lights, falling, how things look | `game/room.gd` |
| Title, next room, end | `game/main.gd` |
| The test player | `tests/bot.gd` |

- He already has more moves (`off` in `HERO`): double jump, wall jump, dash, ledges. Take a name out of the list and he can do it; for a phone the dash also needs its button in `THUMBS`.
- His pictures: the studio's tool `sprites` turns a 3D body with bones into 2D pictures. With `name` hero, `view` side and `height` about 34 they lie in `art/hero.*` and he wears them at once. The game stays 2D.
- Kits lie in `kit/` and stay unchanged; more of them: the studio's tool `add`, what=kit.
- The test player is simple. If he fails in a room that a person can do, teach him (`tests/bot.gd`) or give the test a list of presses for it; do not make the room easier for him.
- After a change of the rules the old tests are changed with them, never taken out to get green.
- Own names, looks and tunes only.

## Next jobs: read only this
In the studio, `{{studio}}`: `grep "^36" CONTENTS.md` gives the lines of 36.
| Job | Sections |
|---|---|
| Moving, jumping | 04 §1-3, 36 §1-3 |
| Levels | 11 |
| Phones, saves, exports | 08, 09 |
