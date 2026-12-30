# GUIDE: change this number and see

For whoever wants to try things, person or AI. Every line is one change in `game/bout.gd`, if nothing else is said. Change, save, press play. Undo it, try the next. When you like
something, run `godot --headless -s tools/studio.gd -- check rules`: it says what is unfair.

## In the first five minutes
| Change | You will feel |
|---|---|
| `RIVAL` 2 to 4 | he repels, sways and answers; you have to do the same |
| `POSTURE.repel` 150 to 400 | two good repels and he staggers: the duel is all about the last moment |
| `POSTURE.stagger` 84 to 160 | time to walk up and choose the ending |
| `POSTURE.sore` 4 to 99 | nobody goes through any more: hammering works again. Feel why it should not |
| `TIMES.health` 1.0 to 0.4 | one mistake and it is over |
| `RULES.pause_steps` [0, 4, 6, 9, 13] to [0, 1, 1, 2, 3] | the blows turn to air. So much of the weight lies in the standstill |
| `RULES.pause_steps` to [0, 8, 12, 18, 26] | every blow is a picture; too much after a minute |
| `window` of a level in `game/mind.gd` | how many steps before the blow your tap still repels |

## A row of your own
Each blow of the row is a line in `MOVES`, and `next` names the one that the same button brings. Put `"to": "kick"` into `cut` and the row is two blows long.
`"frames"`: steps to wind up, to hit, to come back. `"push"`: how far it sends him. `"posture"`: what it costs him.

## The rival
`LEVELS` in `game/mind.gd` is his whole character: `row` how long he strikes, `wait` how long he looks at you, `guard`, `repel`, `sway` how he takes your blows, `learns` how soon he
knows you. Write a sixth line "coward": `"wait": [90, 160], "sway": 0.6, "row": [1, 1]`, and let `RIVAL` pick it (`_init` in that file allows 1 to 5: make it 6).

## A finish of your own
`SCENES` says step by step what one sees: `me` and `they` are clips with their time, `way` where he stands, `strikes` when the world stands still. Change `strikes` to three of them, one step
later each, and it becomes another ending.

## Good first jobs for an AI
- "A blow with the shoulder": a line in `MOVES`, a move in `game/steps.gd` with a name of its own, bake, film, `check`.
- "Two players at one keyboard": `ring.mind = null`, and `ring.control_rival` gives his buttons.
- "Three rivals one after the other, each harder": `GameRing.level`, and a new duel in `game/main.gd` when one is won.

One thing at a time, and look at it before the next.
