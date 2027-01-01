# {{title}}

A Godot 4.7 endless run: he runs by himself, faster at each post, one jumps and cuts, the dark behind him. Make it this person's own.

## First: give hero and foe a look of their own
All of it is `BODY` in `game/hero_body.gd` and `game/foe_body.gd`: colours, bones, parts. Everybody else has these.
1. See: `godot --headless -s kit/draw/tools/draw.gd -- body=game/hero_body.gd look=shots/look.png clips=idle,run,sword_1`, LOOK, change, again.
2. Bake: the same with `out=art/hero` instead of `look=` and `clips=` (a minute), then `godot --headless --import`. Before that `check` is red.

## Commands (in this folder; on Windows Godot's `_console.exe`)
| | |
|---|---|
| Play | `godot` |
| Godot tools | `godot` in your app; in a shell `node tools/godot/cli.mjs list`. After each change `script check` |
| Test all | `godot --headless -s tools/studio.gd -- check` (`check rules`: only those) |
| Film a move | `node tools/godot/cli.mjs look move combo`, LOOK at `look_film/combo/film.png`, `faults` in `facts.json`. `look moves`: all names |
| Tune | `godot --headless -s kit/sound/tools/make_sounds.gd -- res://game/tune.txt`, import |
| Apps | `node tools/apps/games.mjs android`, also `mac windows linux web ios` or `all`: into `build/apps`. What the engine in `tools/web` lacks, `check` says |

"Could not find base class": import once. Any SCRIPT ERROR is red, also with exit code 0.

## What to change where
| Wish | Place |
|---|---|
| Pace, the dark, how often foes, boxes, spikes, holes and coins come, the pieces of the way | `game/road.gd` |
| Jump, blows, foe, words, picture size | `game/data.gd` |
| Glue of the pieces, posts, flag, hearts | `game/track.gd`, `game/run.gd` |
| The wood behind: colours, sun, trees | `game/place.gd`; see and bake: its first lines |
| Title, health, menus | `game/hud.gd`, `game/main.gd` |
| Free bodies, moves, shaders, add-ons | `godot --headless -s tools/studio.gd -- shelf`, then `-- add <name>`. Never change `addons/` |

New blow: a line in `MOVES`, its name in `chain`, `air_chain` or `specials`; `clip` is a move of `kit/draw/drw_moves.gd` or one of `own_moves` in the body.
New piece: draw it in `PIECES`, then `check rules`: a bot runs it, slow and fast, and says where he falls.

## Next jobs: read only these sections
In the studio, `{{studio}}`: `grep "^36" CONTENTS.md` gives the lines of 36.
| Job | Sections |
|---|---|
| Moving, hitting | 04 §1-3, 36 §1-3 |
| Foes, a boss | 36 §4-5, 34 §4-5 |
| More pieces, harder later | 11 §1-6, 14 §1-4 |
| Art, animation, sound | 24 §1-5, 40 |
| Saves, shipping | 08 §9, 12 §1-7, 09 §1-5 |

## Rules
- Never change `kit/`: `check` turns red. Your rules live in `game/`.
- Film after each changed number. Tests first, never weaken one. One step, one pull request, 400 lines.
- Own names, looks, music. A game the person names is a feeling, no template.
- Say what you did not check.
- Big job: `TEAM.md`.
