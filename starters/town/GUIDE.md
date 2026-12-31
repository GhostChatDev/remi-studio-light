# GUIDE: change this number and see

| Change in `game/data.gd` | You will feel |
|---|---|
| `HERO.speed` 4.6 to 7.0 | a race instead of a walk |
| `HERO.fast` 1.55 to 2.2 | the run button is worth it |
| `HERO.jump` 1.35 to 2.6 | over the walls instead of up the stairs: a town of short cuts |
| `DAY` 2.6 to 1.5 | hardly time to ask anybody; at 5.0 it is a stroll |
| `CAMERA.high` 27 to 55 | a map; at 18 you stand among the houses |
| `CAMERA.far` 13.5 to 22 | a toy town |
| `HAZE` 30, 105 to 12, 35 | a town in the fog |
| `SEASONS.spring.grass` | another land with one colour |

In `game/town.json`: `sky` "day", "evening", "night"; `season` "spring", "autumn", "snow", "sand"; `mark` "tower", "mill", "beacon", "oak". `roof` and `who` of each house. `letter` true: somebody waits there. After a change of streets or houses `check` sends the test walker round.
