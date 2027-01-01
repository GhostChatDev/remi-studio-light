# {{title}}

A Godot 4.7 castle seen from the side: joined rooms, skills that open ways, a seat to rest, a light seen at the beginning and reached at the end. Make it this person's own, step by step.

## First: give hero and foe a look of their own
`BODY` in `game/hero_body.gd` and the other `*_body.gd`: colours, bones, parts. Everybody else has these.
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
| The castle, jump, blows, walker, words, picture size | `game/data.gd` |
| Skills, the one that flies, all at once: `TIMES` | `game/halls.gd` |
| How rooms are found, seat, waking up, how it looks | `game/castle.gd` |
| Map in the corner | `game/chart.gd` |
| The place behind: colours, light | `game/place.gd`; see and bake: its first lines |
| Title, health, menus | `game/hud.gd`, `game/main.gd` |
| Free bodies, moves, shaders, add-ons | `godot --headless -s tools/studio.gd -- shelf`, then `-- add <name>` |

New room: draw in `ROOM`, 20 x 12 signs are one picture; an opening in a wall is a door. Then bake the place and `check rules`: it says what can not be reached and where one is stuck.
New skill: a letter in `SKILLS`, that letter in `ROOM`, a gate that needs it. A jump nobody could do before: also in `MOVES` of `tests/reach.gd`.

## Next jobs: read only these sections
In the studio, `{{studio}}`: `grep "^38" CONTENTS.md` gives the lines of 38.
| Job | Sections |
|---|---|
| More rooms, gates | 38 §1-4, 11 §1-6 |
| A new castle each time | 38 §5-7 |
| Foes, a lord | 36 §4-5, 34 §4-5 |
| Moving, hitting | 36 §1-3 |
| Art, sound | 24 §1-5, 40 |
| Saves, shipping | 08 §9, 09 §1-5 |

## Rules
- Never change `kit/` or `addons/`. Your rules live in `game/`.
- Tests first, never weaken one. One step, one pull request, 400 lines.
- Own names, looks, music. A game the person names is a feeling, no template.
- Say what you did not check.
- Big job: `TEAM.md`.
