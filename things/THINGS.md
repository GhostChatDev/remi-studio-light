# A thing from a recipe

`node tools/godot/cli.mjs blender make path=things/chest.thing.json to=art/chest.glb sprite=art/chest.png` builds it in Blender (once: `node tools/setup.mjs blender`): a model with its moves, and the same as pixels for a 2D game. Straight things without moves (houses, fences), sounds and music come from our sprite kit: `node tools/kit.mjs`.

x: ahead (to the right in the sprite), y: away from us, z: up. **1 = one height of the hero.** It stands on z 0.

| Word | What |
|---|---|
| `colours` | name -> "#rrggbb". `metal` in the name shines, `glow` lights by itself |
| `parts` | solid shapes, each with `colour`, `at`, `turn` (degrees), `bone`, `round` (edges), `mirror` ("x", "y", "xy"), `repeat` (`count` with `step`, or `round_about` an axis through `middle`), `cut: true` (takes away from what stands there) |
| shapes | `box ball tube cone` with `size`; `ring` and `pipe` (`path`) with `thick`; `turned` (`profile`: [from the middle, height]); `plate` (`outline` in x and z, so `deep`) |
| `bones`, `moves` | `"lid": {"at": [0, 0.19, 0.27]}`; a move has `seconds`, `loop` and `keys`: bone -> [{"at": 0..1, "turn", "move", "size"}] |
| `use` | look, stand, break, carry, door: what a game does with it |
| `view`, `tilt` | how far the sprite is turned to us and seen from above |

Eleven ready ones lie here. Copy the nearest and change it. The answer of the tool says what is wrong: it floats, it is too heavy, a colour is not there.
