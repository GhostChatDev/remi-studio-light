# 32. Fighting game rules: steps, guard, throws, juggles, buttons, balance

For games where two people fight on one screen, in 2D or 3D. The rules are one kit for both: `proof/arcade/kit/fight`. *Last Lantern* (3D) and *Lantern Row* (2D) use it. All numbers here stand in the code or came out of a test. The 3D part (camera, side steps, stages) is in 33, the computer rival in 34, online play in 35.

![Lantern Row, a fight in the glassworks](design/arcade/street-glassworks.png)

## 1. Rules without a picture

One step is 1/60 s. `FightSim` takes the buttons of both players and works out the next step. It knows no nodes, no animation and no clock.

- **Whole numbers only.** Places in millimetres, speeds in mm per step. So the same buttons always give the same fight. Replays and online play need this (35).
- **The picture asks, the rules answer.** The rules say "launcher, startup, step 6 of 14". The picture finds a pose for it.
- **Both blows are looked at first, then both are applied.** So two blows in the same step trade, and nobody wins because he is player 1. *Measured:* 40 of 40 fights end the same with the two places swapped, in both rule sets.

| | `arena_3d` | `classic_2d` |
|---|---|---|
| Rounds to win, round time | 3, 60 s | 2, 80 s |
| Standing still guards | yes | no, hold away |
| Button press kept early | 8 steps | 5 steps |
| Hit pause, light to heavy | 8, 10, 12, 16 steps | 7, 9, 12, 16 steps |
| Counter hit | 120 % damage, +6 steps | 120 %, +3 steps |
| Forward dash, back dash | 18, 24 steps | 18, 22 steps |
| Damage through guard, special moves | 0 | 10 % |

## 2. What a move is

Every move is one line of data: when it hits, where, how hard, and what comes after.

| Word | Meaning |
|---|---|
| startup | the first step that can hit. Startup 10 = nothing for 9 steps, then the blow |
| active | how many steps it can hit |
| recovery | steps until you may act again |
| advantage | who may move first after it. +3 = you, three steps earlier. -13 = the other one, thirteen steps earlier |
| height | high, mid, low, overhead or throw |

**Write the advantage, not the stun.** You know what you want ("on guard this gives -13"). The kit works the stun out of it. Change the recovery later and the advantage stays.

| Move | Startup / active / recovery | Damage | On hit | On guard |
|---|---|---|---|---|
| Tove, jab (3D, 173 health) | 10 / 2 / 15 | 7 | +8 | +1 |
| Tove, launcher | 15 / 3 / 28 | 14 | up in the air | -13 |
| Tove, super | 16 / 4 / 38 | 48 | down | -20 |
| Suna, light punch (2D, 940 health) | 4 / 2 / 9 | 28 | +3 | +1 |
| Suna, heavy punch | 9 / 3 / 18 | 82 | +3 | -3 |

Rules of thumb that worked here: the fastest blow is worth little; what launches must be unsafe on guard; what is safe must not lead to much.

## 3. Guard and throw: the triangle

- **Guard beats blows.** Hold away. Standing stops high, mid and overhead, not low. Crouching stops low. In 3D a mid hits a croucher; in 2D only an overhead does.
- **Throws beat guard.** They only reach somebody who stands on the floor and isn't stunned. The other one gets out with the right button inside a short window.
- **Blows beat throws,** because they are faster, and a jump or a crouch goes under them.

Nobody dies from damage through guard: the last health point stays. A 2D back dash can't be thrown in its first 6 steps.

## 4. Combos, and how they end

A combo is a hit that comes before the stun of the last one is over. Three things keep it short:

| Limit | 3D | 2D |
|---|---|---|
| Damage of hit 1, 2, 3 ... | 100, 100, 85, 70, 60, 50, 42 ... 20 % | 100, 90, 80, 70, 60, 50 ... 20 % |
| Stun gets shorter | after 4 hits, 1 step per hit | after 3 |
| Falls faster in the air | 1 mm more every 3 hits | every hit |
| Juggle points | 8 | 3 |
| Hits after which the body falls out | 12 | 10 |

A launch gives points to spend. Each move in the air costs some. At zero the body can't be hit again. A wall hit (3D only) or a floor bounce makes a combo longer: one of the two, once in a combo.

**Cancel:** a 2D blow that touched may turn into a special or a super for 12 steps. Only from the moves the data names.

## 5. Reading buttons

- Directions are number-pad digits, seen as if you face right. Fireball = 2, 3, 6 and a punch.
- Time for a whole motion: 14 steps for a quarter circle, 22 for a half circle, 30 for two quarters. A charge needs 40 steps of holding.
- The button may come up to 6 steps after the last direction.
- **The more exact command wins.** With "forward, down, forward" and "down, forward" both read, the longer one is meant.
- Left and right together count as nothing.
- **One press does one thing.** A press that closed a menu must not also hit.

## 6. Balance by machines

People feel balance. Machines find holes. We use four checks, and each one found something.

1. **Mistakes in the data** (`FightCheck`). Can every command be pressed? Has every move an animation? Is there a ring of moves that never ends?
2. **The search for the worst combo** (`FightLab`). It tries thousands of ways and keeps the best ones. At most 50 % of a bar, at most 9 hits in 3D and 6 in 2D, even at the wall, with full meter, after a counter hit.
3. **Players who know one move** (`FightOneTrick`). One player for each move and each string. He does nothing else, against a good computer player. At most 6 % of them may win. *Measured:* level 5 loses to 1 of 65 and to 1 of 70. One axe kick was +3 on guard: its player won 28 % of 36 matches. At -1 he won 0.
4. **Everybody against everybody.** Nobody under 35 % or over 65 %.

*Measured for this chapter:*

| Check | Result |
|---|---|
| Worst combo, 3D, open floor | 29-35 % of a bar, 4-7 hits |
| Worst combo, 3D, wall + meter + counter | 30-49 % |
| Worst combo, 2D (two of the four fighters) | 21-23 %; 32-49 % with everything |
| Does the search find endless combos? | yes: without the limits it hits 20 times and goes on, with them 11 |
| Wins of the four 3D fighters, 30 matches each | Tove 43 %, Idris 53 %, Nima 63 %, Orso 40 % |
| A round | 37 s |
| Speed of the rules | 17,600-19,800 steps in a second, with other programs running |

Thirty matches are few: 63 % can be luck. Believe a number after some hundred.

## 7. Teach it, and let a program take the lesson

Both fighters have lessons: ten steps in *Last Lantern*, eleven in *Lantern Row*, which also has seven combos to try for each fighter.

- **One new thing per step.** Walk, guard, guard low, side step, punish, throw ... The other one does only what this step needs, slowly (in *Last Lantern* at 0.45 to 0.7 of the speed when he strikes).
- **Done only when the rules say so:** "a guard happened", not "the key was pressed".
- **Say what went wrong** in one line: "Nearer. An arm is long, a throw is short."
- **A program takes every lesson** and plays every combo with nothing but buttons, against each of the four fighters. If a number changes and a combo breaks, the test says it before a beginner does. It also checks that doing nothing is never enough.

## 8. Mistakes we made

- The body in the picture and the body of the rules were not in the same place. Then a kick "misses" and hits. Ask the skeleton where the foot is on the first active step, and write that reach into the data.
- A combo from the design that never worked. Every combo in the data is now played by a test.
- Two kits fixed by two people at once. One owner for each kit.

## Not proven

No person has fought here yet. "Balanced" means balanced between computer players of the same level. No tournament player has looked at it, and no real arcade stick was tested.

## Ready prompt (step 3 of a fighting game)

```
Build it: two fighters in gray boxes for {GAME}.
Copy proof/arcade/kit/fight and kit/test. Read 32, and 33 if it is 3D. Rules: {arena_3d / classic_2d}.
1. Write {NAME A} and {NAME B} as data: 8 moves each (light, heavy, low, overhead or mid, launcher, throw, special, super). Advantage in the data, not stun.
2. Boxes only. Show startup, active and recovery in three colours, and the advantage as a number.
3. Tests: FightCheck finds nothing, worst combo at most 50 % of a bar, one-move players win at most 6 %, the two places swapped give the same fight.
4. Say what was measured, and that no person has played it yet.
```
