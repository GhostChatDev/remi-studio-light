# {{title}}: a 3D town to walk

`godot` plays it. `godot --headless -s tools/studio.gd -- check` before every pull request. A SCRIPT ERROR is red, also with exit code 0.

**Another town: say it.** `godot --headless -s tools/studio.gd -- place "a snowy harbour village on a steep hill, with a lighthouse"`. It throws 24 plans, measures them, walks the best three in gray boxes with all letters, puts the first into `game/town.json` and tests it dressed. LOOK at `shots/places.png` (the three as a map, no screen needed) and take another with `pick=2`. It knows: small, large; sea, harbour, island, river, pond; flat, hill, mountain; tower, mill, lighthouse, oak; market, forest; straight, winding; snow, autumn, desert; evening, night; `6 houses`, `three letters`; `no ...`.

| You want | Change |
|---|---|
| speed, jump, the length of the day, colours, camera, words | `game/data.gd`; what each does: `GUIDE.md` |
| one house, tree or street of the town | the signs in `game/town.json`; what each means: `game/town.gd`. Then `check` |
| how towns are thrown and judged | `tools/plan.gd`; the words it hears: `tools/wish.gd` |
| how houses look | `game/house.gd`: boxes and slopes. The well, stalls, boats, the landmark: `game/stuff.gd` |
| a house one walks into, from a sketch | `godot --headless -s kit/home/tools/house.gd -- sketch=plan.png wide=5 out=homes/mill`, mend `homes/mill.txt`, then `"plan": "res://homes/mill.txt"` in its line of `game/town.json` |
| ground, stairs, bridges, streets | `game/land.gd` |
| a hero of Comet Kit or from elsewhere | put the GLB into `art/`, its name into `BODY` in `game/data.gd`. idle, walk and strike are enough: `game/guest.gd` turns and sizes him and fills in the rest |
| who lives there, what they say | `FOLK`, `THANKS`, `WORDS` in `game/data.gd`; the way they describe: `hint()` in `game/main.gd` |
| the tones | `game/toon.gd`, `game/house.gdshader` |
| pictures | `godot --fixed-fps 60 -s tools/film.gd` (`-- gray`, `-- evening`), then look in `shots/` |
| every tool in one list | `node tools/godot/cli.mjs list` |

## Next jobs
| Job | Sections (in the studio: `{{studio}}`) |
|---|---|
| Moving, camera | 21 §1-5 |
| Places that lead people | 29 §2-4 |
| Quests, talk | 22 §1-5, 23 §1-4 |
| Light, look | 27 §1-2, 25 §1-3 |
| Sound, menus | 30 §1-2 |

Rules: kits in `kit/` stay unchanged. Every number has a name. Never weaken a test. Own names and shapes only.
- Gray first: `GRAY` in `game/data.gd` shows the town without its clothes. What one bumps into is the same.
- Big job: `TEAM.md`.
