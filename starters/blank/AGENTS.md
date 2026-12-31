# {{title}}

A 2D game in Godot 4.7, made from the blank start: a board from above, one who walks, lights to gather. It is only the ground to build on: make it the game this person wants.

## First
1. Which kind shall it be? The studio's tool `game_plan` has a plan with rules, numbers and build order for 44 kinds of 2D games.
2. Write the rules into `game/rules.gd`, without a picture, and a test for each. Then show them in `game/main.gd`.
3. Numbers and words live in `game/data.gd`.

## Commands (in this folder; on Windows Godot's `_console.exe`)
| | |
|---|---|
| Play | `godot` |
| Test all | `godot --headless -s tools/studio.gd -- check` (`check rules`: only those) |
| See it | the studio's tool `look`: `click 480 300 at 20` or `hold right for 40` are the hands |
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

- His pictures: the studio's tool `sprites` turns a 3D body with bones into 2D pictures. With `name` hero, `view` above and `height` about 56 they lie in `art/hero.*` and he wears them at once. Other figures: an AnimatedSprite2D with their `.tres`. The game stays 2D.
- Kits (sound, touch, saves, monsters ...): the studio's tool `add`, what=kit. They lie in `kit/` and stay unchanged.
- After a change of the rules the old tests are changed with them, never taken out to get green.
- Own names, looks and tunes only.

## Next jobs: read only this
In the studio, `{{studio}}`: `grep "^07" CONTENTS.md` gives the lines of 07.
| Job | Sections |
|---|---|
| Next steps in order | 07 |
| Moving, hitting | 04 §1-3 |
| Phones, saves, exports | 08, 09 |
