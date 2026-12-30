# 38. Connected castles and runs: rooms, gates, seeds, and proof that it can be done

Two ways to use the same rooms: **a castle** that is always the same and opens slowly (metroidvania), and **a run** that is new each time (roguelite). *Lowcandle House* (`proof/arcade/games/castle`) has both: the House with 40 rooms, and the Turning House, built new from 45 hand-made rooms. *Measured* numbers come from its tests.

| | |
|---|---|
| <img src="design/arcade/castle-doorman.png" width="400" alt="Lowcandle House, the Doorman"> | <img src="design/arcade/castle-turning-house.png" width="400" alt="The Turning House, a fight in the air"> |

## 1. The one question

Can the player always reach the end? In a castle a mistake is a locked game after three hours. In a run it's one bad seed in a thousand, and somebody finds it. People can't check this by playing. A program can.

## 2. Rooms are text, the map is a graph

A room is a small picture of letters: walls, planks, spikes, foes, doors. One screen is 20 x 12 tiles. Doors sit at fixed rows, so all rooms fit together. The castle is a graph: rooms are points, ways are lines, and each line says **which skill it needs**.

| Skill | Opens |
|---|---|
| second jump | high edges |
| slide | low gaps |
| great leap | shafts |
| mist | bars |

Skills are bits (1, 2, 4, 8). "What can I reach with jump and slide?" is one search.

## 3. Ask the real hero, not your head

You draw a gap of 7 tiles. Can he jump it? Don't work it out on paper. `CasReach` puts the **real hero with his real physics** into an empty world, presses the buttons and writes down the curve, 110 steps long, for each move: jump, late jump, short jump, hop, double jump, leap and fall. Then it lays these curves into the rooms and searches on from where he lands.

| *Measured* jumps | Height |
|---|---|
| House, one jump and two | 46 and 85 px |
| Turning House | 54 and 96 px |

- Change the jump height in the data and all rooms are checked again by themselves.
- **The bot uses the same curves as its buttons.** Of 193 jumps only 10 landed somewhere else than the search had said. So search and game agree.

## 4. The castle: gates and order

- 40 rooms, 4 parts, 12 kinds of foes, 4 bosses.
- **The skills work in 5 orders.** The test tries each order and asks: can the next one be reached, and can you get back out of every room? One order is boring, all orders can't be built.
- Every new skill opens something you have **seen** before. If not, it's a key, not a skill.
- Hero: 40 health, 5 more each level. Beaten bosses make later foes 22 % stronger, so the way back isn't empty.
- One idea of its own: a library lends you armour at once. Pay by finding new rooms; until then you take 20 % more damage. So greed sends you exploring.

## 5. The run: a plan first, then rooms

Don't place rooms at random. Make a plan and fill it:

`start - fight - branch (key / treasure / shop) - ... - locked door - lord`

1. Take the plan of the floor and shuffle the branches.
2. For each place pick a hand-made room of that kind that fits.
3. Check: the key can be reached without the key; there is no way around the lock; every room can be reached; no door opens into a wall.
4. Wrong? Try again with the same dice, up to 60 times. *Measured:* 5 tries at most.

*Measured:* 1,000 of 1,000 seeds can be finished, all 1,000 floors are different, every one of the 45 rooms comes up, 15.5 rooms per floor (never under 13). The test also breaks a floor on purpose: without its key, it must be refused.

**Hand-made rooms, random order.** Fully random rooms look random. 45 good rooms are enough for three floors.

## 6. Growing stronger without breaking it

| In a run | Between runs |
|---|---|
| 2 weapons, 2 things to throw, scrolls: might +15 %, wit +20 %, life +15 | a list of 8 lasting unlocks for 12 to 45 cinders |
| floors: foe health x 1, 1.7, 2.6 | a floor's lord gives 12 cinders, more on harder steps |

**Synergies** are second natures on weapons: "burns", "+ damage to who burns", "+ from behind". Two together are the fun of this genre, and the danger.

- **Add, never multiply.** +50 % and +60 % are +110 %, not x 2.4. Five of them multiplied end in thousands.
- **A roof:** no blow does more than 4 times its own damage; burning and bleeding together at most 1.5 blows per second.
- A test tries every three natures together. *Measured:* the best three would do more than 4 times, and the roof holds them at 4.00. If your game reaches the roof with one pair, that pair is the only way to play.

Difficulty has 5 steps: foe health x 0.85 to 1.65, harm x 0.75 to 1.8, flasks 3 down to 1. Harder pays up to 3 times the cinders.

## 7. Same seed, same castle

Everything random comes from one seed that you can type in at the start and read in the menu. Then a bug report is one number, and friends can race. Never use the common generator for sparks **and** rooms.

## Not proven

The bot won a whole run only on the easiest step (28,485 steps, about 8 minutes). The harder steps are numbers, not experience. The House was walked to its end by a bot in parts, each part with a saved game that is checked against the one before.

## Ready prompt (step 5)

```
Build it: the first part of {GAME}: {CASTLE of 10 rooms / RUN with one floor}.
Read 38, 11 and 36. Copy proof/arcade/kit/action and kit/test. Take the ideas of games/castle/scripts/cas_rooms.gd, cas_reach.gd {and cas_plan.gd} for our own hero.
1. Rooms as text, doors at fixed rows. Two skills. Each skill opens something seen before.
2. Curves from our own hero, not from numbers on paper.
3. Tests: every room can be reached and left with the skills one has; {1,000 seeds can be finished}; the key is never behind its own door.
4. A bot walks it with real buttons. Print how many jumps landed elsewhere.
5. The seed is on the pause screen.
```
