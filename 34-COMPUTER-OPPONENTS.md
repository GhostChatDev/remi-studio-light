# 34. Computer opponents: slow eyes, habits, levels, taking turns

A rival who reads your buttons isn't clever, he cheats. A good one has eyes, a memory and hands, and all three have limits. *Measured* numbers come from `proof/arcade`: the fighter's mind `kit/fight/fight_cpu.gd` and `fight_habit.gd`, the groups of *Hollow Tor* (`games/warden/scripts/war_fight.gd`) and the action kit.

## 1. The rule of slow eyes

**The rival sees the fight as it was some steps ago.** The kit keeps the last 64 pictures of the fight and gives him an old one. His own body he feels at once, as you do.

| Level | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| Sees it after (steps of 1/60 s) | 40 | 32 | 25 | 19 | 15 |
| Pause between two ideas | 34 | 24 | 15 | 9 | 6 |
| Picks something silly | 48 % | 32 % | 19 % | 10 % | 4 % |
| Guards what he sees | 22 % | 38 % | 54 % | 66 % | 74 % |
| Punishes an unsafe move | 6 % | 25 % | 55 % | 82 % | 95 % |
| Finishes a combo | 8 % | 30 % | 62 % | 88 % | 98 % |
| Gets out of a throw | 10 % | 25 % | 45 % | 65 % | 80 % |

15 steps are 0.25 s, a fast human. **Never go below that.** A jab of 10 steps then hits even level 5, as it should.

**Prove it.** Run the same fight twice. At one step, player 1 does something else. The rival may not change before his reaction time is over. *Measured (3D):* level 1 answers after 41 steps at the soonest, level 3 after 26, level 5 after 16.

He presses real buttons, the same as you, with the same motions. So he can't do what you can't.

## 2. Habits: he learns you

Always the same kick? He should wait for it. `FightHabit` keeps your last 8 attacks and how each began.

| Level | Notices | How often he uses it |
|---|---|---|
| 1 | never | 0 % |
| 2 | 5 of the last 6 | 25 % |
| 3 | 4 of 6 | 55 % |
| 4 | 3 of 5 | 85 % |
| 5 | 2 of 3 | 97 % |

A new fight starts without memory. When you change, he learns again. That is the trick: he makes you play better, and he feels alive.

## 3. Levels that differ

A level isn't more health. Test the ladder:

| *Measured* | 2D rules | 3D rules |
|---|---|---|
| Level 3 against 1 | 12 of 12 | 12 of 12 |
| Level 5 against 3 | 11 of 12 | 12 of 12 |
| One level more | 26 of 32 | 28 of 32 |
| Moves used in these matches | 48 of 48 | 162 of 178 |

The last line matters: a rival who uses six moves is boring at every level.

**Character** comes from wants: each move says what it is for (`want` in the data), and each person has another taste. The wrestler wants to be near. The kicker wants room.

In *Last Lantern* the five fights of a run go from one level under your choice to one level over it: -1, -1, 0, 0, +1.

## 4. Groups: attack tokens

Six foes who all strike are unfair. Six foes of whom one strikes are silly. So they ask for a **token**.

| *Hollow Tor* | Value |
|---|---|
| Tokens | 2: never more than two attack at the same time |
| Between two attack starts | 34 steps |
| A token is lost after | 240 steps without a strike |
| Who gets it | the nearer one first; one outside the picture and more than 3 m away gets none |

The others circle at 3 to 9 m, look at you and wait. It still looks dangerous. A test counts attackers in every step of every fight: never more than 2.

In 2D the action kit does it with the picture: a foe doesn't attack when less than three quarters of him are inside it, and shots can't start outside.

## 5. Warning: fairness in steps

| Who | Warning before the blow |
|---|---|
| Small foes in 2D | 20 to 34 steps |
| Bosses in 2D | 15 at the very least, 20 to 60 in *Emberline* |
| Foes in 3D | 22 to 54 |
| Second and third blow of a chain | 14 to 34: the first one was the warning |

- **He aims at the start.** In 2D the place is fixed when the warning begins. In 3D he turns with you until the last 4 to 14 steps, then he stops turning. Without that stop a roll is useless.
- **A sound for each warning,** a deeper one for heavy blows.
- The data check complains when a warning is too short. Nobody has to remember.

## 6. Walking in 3D

Foes in *Hollow Tor* walk on a map that is baked when the game loads: `NavigationRegion3D`, one `NavigationAgent3D` each, `NavigationLink3D` for gates that open later. *Measured:* 146-277 ms for the baking.

- Ask for a new way every 10 steps, not every step.
- **Stuck check:** less than 20 cm in half a second means he hangs on a stone. Then he feels his way round, each time to the other side.
- Far away he moves his bones only every third step. That took 3.0 ms down to 0.9 ms.
- 30 m from home he gives up and walks back.

## 7. Mistakes

- A rival who guards everything. 74 % is a lot already.
- Chance from the common generator: then the picture's sparks change the fight. The mind has its own, with its own seed.
- Making him harder with more health. The fight gets longer, not better.
- Trying only against yourself. Use the one-move players from 32.

## Not proven

All levels were tuned with machines. Whether level 1 is easy enough for a child and level 5 hard enough for a champion, nobody has tried.

## Ready prompt (step 4)

```
Build it: the opponent for {GAME}.
Read 34. Copy {kit/fight/fight_cpu.gd and fight_habit.gd / kit/action/act_foe.gd / games/warden war_fight.gd, war_foe.gd}.
1. He sees the game {15-40} steps late and presses the same buttons as the player.
2. Every attack warns: at least {20} steps, and the aim is fixed {8} steps before the blow.
3. In a group at most {2} attack at once.
4. Tests: the slow-eyes test from 34 section 1; a higher level wins at least 10 of 12; each move is used; never more attackers than tokens.
```
