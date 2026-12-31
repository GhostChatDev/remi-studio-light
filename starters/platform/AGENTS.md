# {{title}}

A 2D game in Godot 4.7 from the side, from the platform start: run, jump, spikes, a lever and its door, lights to gather. Nobody fights. The ground to build on: make it the game this person wants.

## First
1. Which kind shall it be? `node tools/godot/cli.mjs handbook routes game="jump and run"` names the plan of 44 kinds of 2D games that fits: rules, numbers, build order.
2. Change `ROOMS` and the numbers of `HERO` in `game/data.gd`, play, change again.
3. New things in a room (crates, keys, a chase): `game/room.gd`, with a test that a bot solves it.

## Commands (in this folder; on Windows Godot's `_console.exe`)
| | |
|---|---|
| Play | `godot` |
| Test all | `godot --headless -s tools/studio.gd -- check` (`check rules`: only those) |
| See it | `node tools/godot/cli.mjs game strip do="tap jump at 5, tap 3 at 15, hold right at 30 for 90"`; `tap 3` opens room 3 |
| Godot tools | `node tools/godot/cli.mjs list` |
| Apps | `node tools/apps/games.mjs android`, also `mac windows linux web ios`: into `build/apps` |

"Could not find base class": import once. Any SCRIPT ERROR is red, also with exit code 0.

## What to change where
| Wish | Place |
|---|---|
| Rooms, speed, jump, words, colours, thumb buttons | `game/data.gd` |
| Lever, door, lights, falling, looks | `game/room.gd` |
| Title, next room, end | `game/main.gd` |
| The test player | `tests/bot.gd` |

- He can do more (`off` in `HERO`): double jump, wall jump, dash. Take a name out; on a phone the dash needs its button in `THUMBS`.
- His pictures: `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero view=side height=34` turns a 3D body into 2D pictures, `art/hero.*`; he wears them at once.
- The bot fails in a room that a person can do? Teach him; do not make the room easier.
- Kits (sound, touch, saves, monsters ...): `node tools/godot/cli.mjs studio kit_add sound`. They lie in `kit/` and stay unchanged.
- After a change of the rules the old tests change with them, never taken out to get green. Own names, looks and tunes only.

## Next jobs: read only this
In the studio, `{{studio}}`: `grep "^36" CONTENTS.md` gives the lines of 36.
| Job | Sections |
|---|---|
| Moving, jumping | 04 §1-3, 36 §1 |
| Levels | 11 §1-3, 36 §7 |
| Camera | 04 §4, 36 §6 |
| Menus, saves | 12 §1-4, 08 §9 |
