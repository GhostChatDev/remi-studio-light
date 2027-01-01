# {{title}}

A Godot 4.7 duel from the side, two with blades: rows, repel, sway, posture, a finish. Make it this person's own.

## First: give hero and foe a look of their own
`BODY` in `game/hero_body.gd` and `game/foe_body.gd` (the rival): colours, bones, parts. Everybody else has these.
1. See: `godot --headless -s kit/draw/tools/draw.gd -- body=game/hero_body.gd look=shots/look.png clips=idle,run`, LOOK, change, again.
2. Bake: the same with `out=art/hero` instead of `look=` and `clips=`, then `godot --headless --import`. Before that `check` is red.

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
| How good the rival is: `RIVAL`, 1 to 5; what he does how often: `LEVELS` | `game/bout.gd`, `game/mind.gd` |
| Damage, reach, health, clock; all at once: `TIMES` | `MOVES`, `PEOPLE`, `RULES` in `bout.gd` |
| Posture, repel, sway, stagger: `POSTURE`; the finish as a scene: `SCENES` | there; the rules: `game/fight.gd` |
| His run and jump, words, hints, thumbs, picture, how wide the stage is (`ROOM`) | `game/data.gd` |
| Moves as pictures | `game/steps.gd`, then bake both bodies |
| Bars, camera, sparks, standstill | `game/ring.gd` |
| The place behind: colours, light | `game/place.gd`; see and bake: its first lines |
| Title, menus | `game/hud.gd`, `game/main.gd` |
| Free bodies, shaders, add-ons | `godot --headless -s tools/studio.gd -- shelf`, `-- add <name>` |

Numbers worth trying: `GUIDE.md`. After each `check rules` says what is unfair. Changed `ROOM` or `PICTURE`: bake the place.
New blow: a line in `MOVES`; a picture of its own: `steps.gd`.

## Next jobs: read only these sections
In the studio, `{{studio}}`: `grep "^32" CONTENTS.md` gives the lines of 32.
| Job | Sections |
|---|---|
| Moves, guard, throws, rows of hits | 32 §1-6 |
| A lesson for beginners | 32 §7 |
| The rival | 34 §1-3 |
| Two players | 35 §1-3, `ring.control_rival` |
| Art, sound | 24 §1-5, 40 |
| Shipping | 08 §9, 09 §1-5 |

## Rules
- Never change `kit/` or `addons/`. Your rules live in `game/`.
- Tests first, never weaken one. One step, one pull request, 400 lines. Big job: `TEAM.md`.
- Own names, looks, music. A game the person names is a feeling, no template.
- Say what you did not check.
