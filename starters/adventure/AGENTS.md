# {{title}}: a 3D adventure

`godot` plays it. `godot --headless -s tools/studio.gd -- check` before every pull request. A SCRIPT ERROR is red, also with exit code 0.

| You want | Change |
|---|---|
| speed, jump, blows, foes, colours, camera, words | `game/data.gd`; what each does: `GUIDE.md` |
| the land | `ISLES` in `game/data.gd`: rows of signs, seen from above; `SKY` the time of day |
| another hero or foe | a recipe: `{{studio}}/people/*.json`, then `python3 {{studio}}/tools/pictures/people.py <recipe> game=. glb=art/hero.glb` (Blender once: `node {{studio}}/tools/setup.mjs blender`) |
| a hero of Comet Kit or from elsewhere | put the GLB into `art/`, its name into `BODY` in `game/data.gd`. idle, walk and strike are enough: `game/guest.gd` turns and sizes him and fills in the rest. With jab, cross, kick and hit (a low poly person of Comet Kit) he fights with those |
| another thing | a recipe: `{{studio}}/things/*.thing.json`, then `node tools/godot/cli.mjs blender make path=<it> to=art/<name>.glb` and a line in `THING` |
| the look | `game/toon.gd` (tones), `game/line.gdshader` (the thin line), `game/toon.gdshader` (white touches) |
| shafts of light, a sea that mirrors, haze | `AIR = true` in `game/data.gd`; how: `game/air.gd` |
| sounds | `SndBox.play`, `SndLayers.play` (kit/sound) |

## Next jobs
| Job | Sections (in the studio: `{{studio}}`) |
|---|---|
| Moving, camera | 21 §1-5 |
| Hitting, foes | 36 §2-3, 34 §4-5 |
| Land, places | 29 §2-4 |
| Light, look | 27 §1-2, 25 §1-3 |
| Sound, menus | 30 §1-2 |

Rules: kits in `kit/` stay unchanged. Every number has a name. Never weaken a test. Own names and shapes only.
- Big job: `TEAM.md`.
