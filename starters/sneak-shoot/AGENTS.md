# {{title}}: sneak and shoot from above, in 3D

`godot` plays it. `godot --headless -s tools/studio.gd -- check` before every pull request. A SCRIPT ERROR is red, also with exit code 0.

| You want | Change |
|---|---|
| speed, shots, outlaws, sight, words, camera | `game/data.gd`; what each does: `GUIDE.md` |
| the land, who walks where | `MAP`, `CREW`, `LATE`, `MEDS`, `PROPS` in `game/data.gd`, seen from above, one sign is one metre |
| the rules: sight, noise, minds, bolts, barrels | `game/rules.gd`. It draws nothing and runs without a screen; what happened in a step stands in `told` |
| picture, effects, buttons, what one reads | `game/main.gd`. It reads the rules and changes nothing in them |
| how the figures walk, aim, fall | `game/person.gd`: every bend is worked out there |
| another hero or outlaw | `tools/sculpt/people.py`: pieces of clay in groups (`hips chest head arm_l arm_r leg_l leg_r`), then `python3 tools/sculpt/people.py ranger` (needs numpy, no Blender) and `godot --headless --import`. `art/face.png` is his portrait |
| another crate, rock, house, ship | `python3 tools/sculpt/things.py crate`, the same way |
| sounds | `python3 tools/sculpt/sounds.py` makes all of `sound/`; `make.py` there makes figures, things and sounds |
| the look of clay and sand | `game/clay.gdshader`, `game/ground.gdshader` |
| pictures of a game played by the bot | `godot --fixed-fps 60 -s tools/film.gd`, then look in `shots/` |
| every tool in one list | `node tools/godot/cli.mjs list` |

## Next jobs
| Job | Sections (in the studio: `{{studio}}`) |
|---|---|
| Hitting, freeze, sparks | 36 §2-3 |
| Foes, bosses | 34 §4-6 |
| A second land | 29 §2-4 |
| Light, look | 27 §1-2, 25 §1-3 |
| Sound, menus | 30 §1-2 |

Rules: kits in `kit/` stay unchanged. Every number has a name. Never weaken a test. Own names and shapes only.
- After a change of numbers: `tests/test_play.gd` prints how often the three test players win.
- Big job: `TEAM.md`.
