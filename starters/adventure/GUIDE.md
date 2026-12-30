# GUIDE: change this number and see

| Change in `game/data.gd` | You will feel |
|---|---|
| `HERO.speed` 5.4 to 7.5 | everything is a chase |
| `HERO.jump` 1.75 to 2.6 | two steps at once, new ways over the land |
| `HERO.fall` 1.55 to 2.4 | heavier: up slowly, down hard |
| `BLOWS` `push` 8.0 to 16.0 | the third blow throws them into the water |
| `FOE.warn` 0.62 to 0.35 | no time to think; at 1.0 it is a lesson |
| `FOE.sees` 9 to 18 | they come from the other side of the island |
| `CAMERA.high` 27 to 55 | a map; at 12 you are in the middle of it |
| `SKY` "day" to "evening" or "night" | long shadows; at night the lanterns shine |
| `ISLE` "isles" to "tower" or "village" | another land |

A new island: copy one in `ISLES`, paint numbers into `land`, put a `f`, some `o` and a `C` into `things`. A step up of 1 he can jump, 2 he can not. A gap of one square of water he can jump.
