# {{title}}

A Godot 4.7 run and shoot: a hero with a gun runs over wet roofs, eight ways to point, kettles that spit, and a big one at the end. Make it this person's own, step by step.

## First: give hero and foe a look of their own
`BODY` in `game/hero_body.gd`, `foe_body.gd`, `flyer_body.gd`, `stove_body.gd`, `boiler_body.gd`: colours, bones, parts. Everybody else has these.
1. See: `godot --headless -s kit/draw/tools/draw.gd -- body=game/hero_body.gd look=shots/look.png clips=idle,aim_f,aim_up`, LOOK, change, again.
2. Bake: the same with `out=art/hero` (foe, flyer, stove, boiler) instead of `look=` and `clips=`, then `godot --headless --import`. Before that `check` is red.

## Commands (in this folder; on Windows Godot's `_console.exe`)
| | |
|---|---|
| Play | `godot` |
| Godot tools | `godot` in your app; in a shell `node tools/godot/cli.mjs list`. After each change `script check` |
| Test all | `godot --headless -s tools/studio.gd -- check` (`check rules`: only those) |
| Film a move | `node tools/godot/cli.mjs look move combo`, LOOK at `look_film/combo/film.png` |
| Tune | `godot --headless -s kit/sound/tools/make_sounds.gd -- res://game/tune.txt`, import |
| Apps | `node tools/apps/games.mjs android`, also `mac windows linux web ios` or `all`: into `build/apps` |

"Could not find base class": import once. Any SCRIPT ERROR is red, also with exit code 0.

## What to change where
| Wish | Place |
|---|---|
| Roof, gun, jump, kettle, words, picture size | `game/data.gd` |
| Recoil, sounds of the gun, the other foes, the big one and its phases, all at once: `TIMES`, the colour of all that hurts: `DANGER` | `game/kitchen.gd` |
| How he points | `game/aims.gd` |
| Rain, steam, muzzle, how shots look | `game/steam.gd` |
| Arena, light, who begins where again | `game/roof.gd` |
| The town behind | `game/place.gd`; see and bake: its first lines |
| Title, health, menus | `game/hud.gd`, `game/main.gd` |
| Free bodies, moves, shaders, add-ons | `godot --headless -s tools/studio.gd -- shelf`, then `-- add <name>` |

A new foe: a letter in `FOES`, that letter in `ROOM`, a body, a sheet. Then `check rules`: it says whether one can dodge it.

## Next jobs: read only these sections
In the studio, `{{studio}}`: `grep "^36" CONTENTS.md` gives the lines of 36.
| Job | Sections |
|---|---|
| Moving, shooting | 37 part A, 36 §1-3 |
| Foes, bosses | 36 §4-5, 34 §4-5 |
| Longer roofs | 11 §1-6, 14 §1-4 |
| Art, sound | 24 §1-5, 40 |
| Saves, shipping | 08 §9, 09 §1-5 |

## Rules
- Never change `kit/` or `addons/`. Your rules live in `game/`.
- Film after each changed number. Tests first, never weaken one. One step, one pull request, 400 lines.
- Own names, looks, music. A game the person names is a feeling, no template.
- Say what you did not check.
- Big job: `TEAM.md`.
