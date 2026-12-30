# GUIDE: change this number and see

For whoever wants to try things, person or AI. Every line is one change in `game/data.gd`. Change, save, press play. Undo it, try the next. When you like something, run
`godot --headless -s tools/studio.gd -- check rules`: it says what is unfair or can not be won any more.

## In the first five minutes
| Change | You will feel |
|---|---|
| `HERO.run_speed` 5.75 to 7.5 | everything is a chase; jumps get longer by themselves |
| `HERO.jump_height` 138 to 180 | he hangs over the foes; try `"rise_steps"` 24 with it, or he shoots up |
| `HERO.fall_ratio` 1.5 to 2.2 | heavier: up slowly, down hard |
| `HERO.jump_cut` 0.35 to 1.0 | every jump is the same height, however short you press |
| `EDGE.damage` 2.0 to 5.0 | the last moment decides the fight |
| `HERO.parry` 10 to 5 | guard wants a master; at 20 anybody can do it |
| `FOE.pattern.warn` 28 to 16 | no time to think; at 45 it is a lesson |
| `FOE.hp` 18 to 6 | one row and it is gone: rooms full of foes become fun |

## The weight of a blow
A blow is a line in `MOVES` (write a whole line of the preset anew, its name decides). Three words make its weight:
- `"weight"`: "light", "mid", "heavy", "finisher". The world stands still for 2, 4, 6 or 8 steps; shake, sparks and sound follow. This is the one that matters.
- `"startup"`: steps until it lands. 3 is a needle, 12 a hammer.
- `"freeze"`: the standstill by itself, if you want it other than the weight says. Try 14 on one blow only.

Film it, before and after: `node tools/godot/cli.mjs look move combo`, then look at `look_film/combo/film.png`.

## The arts
Numbers in `game/arts.gd`. A game that shall have only some of them names them in `game/data.gd`: `const ARTS := ["weave", "end"]`.

| Buttons | What he does |
|---|---|
| F held, then down or up | under the blow, or back from it (`WEAVE`) |
| F held, then X or V beside a foe | a throw over him, or a shove |
| X or V beside a foe that stands open | the last word; three blows thrown back open it (`BALANCE`) |
| V over a foe that lies there | a fist to the ground |
| X held and let go | the drawn cut, longer is harder (`SHEATH`) |
| V in the air | a kick all round |

## The room
`ROOM` is drawn with letters: `#` wall, `-` plank, `^` spikes, `f` foe, `o` coin, `G` the light. Put three `f` side by side. Then dig a pit and lay spikes in it.
The digits are the way of the test player: move them when the way changes.

## A foe of your own
1. `FOE.pattern`: when it warns, how long it strikes (`active`), how far it jumps (`lunge`), how long it stands open (`recover`).
2. `game/foe_body.gd`: its colours and parts. Then bake (first lines of `game/hero_body.gd`).
3. `game/moves.gd`, `FOE`: how it takes a blow. Each has a name of its own.

## Good first jobs for an AI
- "Give the hero a kick that throws foes back": one line in `MOVES`, its name in `HERO.chain`, a move in `game/moves.gd`, a film, `check`.
- "A second foe that keeps its distance and throws": 34 §1-3 in the studio, `kind` "shooter" in `kit/action/act_foe.gd`.
- "The light only burns when all foes are gone": `reached()` in `game/room.gd`, and a test beside `_there()` in `tests/test_rules.gd`.

One thing at a time, and look at it before the next.

## Weapons
`WEAPON` in `game/data.gd` is a name in `game/arms.json`: saber, great, twins, spear, hammer, scythe, pencil.
| Try | Where |
|---|---|
| Another row of blows, a slower or a heavier hand, another light | `STYLES` in `game/armory.gd` |
| A new blow for one weapon | `BLOWS` in `game/armory.gd`, its picture in `game/moves.gd`, then bake the hero |
| A weapon of your own | its paths in `game/arms.json`; `python3 tools/pictures/arms.py game/arms.json look=shots/arms.svg` shows the line, `... art/arms` bakes it; a style in `armory.gd` |
