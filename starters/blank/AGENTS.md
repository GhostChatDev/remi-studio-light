# {{title}}

A 2D game in Godot 4.7 from the blank start: a board from above, one who walks, lights to gather. Only the ground to build on: make it the game this person wants.

## First
1. Which kind shall it be? `node tools/godot/cli.mjs handbook routes game="farming"` names the plan of 44 kinds of 2D games that fits: rules, numbers, build order.
2. Write the rules into `game/rules.gd`, without a picture, and a test for each. Then show them in `game/main.gd`.
3. Numbers and words live in `game/data.gd`.

## Commands (in this folder; on Windows Godot's `_console.exe`)
| | |
|---|---|
| Play | `godot` |
| Test all | `godot --headless -s tools/studio.gd -- check` (`check rules`: only those) |
| See it | `node tools/godot/cli.mjs game strip do="tap enter at 10, hold right at 30 for 40"`; also `click 480 300 at 20` |
| Godot tools | `node tools/godot/cli.mjs list` |
| Apps | `node tools/apps/games.mjs android`, also `mac windows linux web ios`: into `build/apps` |

"Could not find base class": import once. Any SCRIPT ERROR is red, also with exit code 0.

## What to change where
| Wish | Place |
|---|---|
| Numbers, words, colours | `game/data.gd` |
| Who may do what, winning, losing | `game/rules.gd` |
| Keys, controller, touch, drawing | `game/main.gd` |
| Tests | `tests/test_*.gd`, each `extends TestKit` |

- His pictures: `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero view=above height=56` turns a 3D body into 2D pictures, `art/hero.*`; he wears them at once. Others: an AnimatedSprite2D with their `.tres`. The game stays 2D.
- Kits (sound, touch, saves, monsters ...): `node tools/godot/cli.mjs studio kit_add sound`. They lie in `kit/` and stay unchanged.
- After a change of the rules the old tests change with them, never taken out to get green. Own names, looks and tunes only.

## Next jobs: read only this
In the studio, `{{studio}}`: `grep "^07" CONTENTS.md` gives the lines of 07.
| Job | Sections |
|---|---|
| Next steps | 07 step 2, 07 step 5 |
| Moving, hitting | 04 §1-3 |
| Look of it | 24 §1-3, 47 §4 |
| Menus, saves | 12 §1-4, 08 §9 |
