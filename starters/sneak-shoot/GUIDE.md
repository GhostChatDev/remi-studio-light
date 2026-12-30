# GUIDE: change this number and see

| Change in `game/data.gd` | You will feel |
|---|---|
| `HERO.speed` 4.0 to 5.5 | you outrun everybody |
| `HERO.shots` 6 to 12 | hardly any loading, less thinking |
| `HERO.hears_shot` 11 to 5 | a quiet gun: you can shoot and stay unseen |
| `NOTICE` 0.35, 1.25 to 0.8, 2.5 | they need long to be sure; sneaking becomes easy |
| `KINDS` `cone` 75 to 120 | they see to the side, hiding becomes hard |
| `KINDS` `wind` 0.50 to 0.25 | no time to get behind a crate |
| `AT_ONCE` 3 to 1 | one at a time attacks, like in an old film |
| `CALLS` 8 to 0 | nobody calls his friends |
| `CAMERA.high` 16.6 to 24 | a map; at 11 you stand in the middle of it |

**The land:** paint `MAP`. `#` rock, `o` crate, `s` sacks, `B` barrel that blows up, `H T P S` house, tank, pump, ship, `.` sand. The house, tank and ship stand where `HOUSE`, `TANK`, `SHIP` say. Every place in `CREW` must be sand that one can walk to; `test_rules` says so when it is not.

**The three stars:** home with the core; nobody was sure of you before you had it; under `PAR` seconds. A quiet way to the core was found by computer from three different beginnings, in 23 to 31 seconds.
