# 37. Run-and-gun and blade action: weapons, too much animation, breaking bosses, ranks

Two games on the same kit (36), two opposite feelings. *Brass and Boots* (`proof/arcade/games/rungun`): one hit kills, everything explodes and is funny. *Emberline* (`games/blade`): you are fast, you can take hits, and you want to look good. The plans are in 02 (genres 1 and 4) and 18.

| | |
|---|---|
| <img src="design/arcade/rungun-scrap-crab.png" width="400" alt="Brass and Boots, the Scrap Crab loses parts"> | <img src="design/arcade/blade-foundry.png" width="400" alt="Emberline, a great slash in the foundry"> |

## Part A. Run-and-gun

### 1. Weapons as a table

Each gun is one line in `run_guns.gd`. Each must change **where you stand**, not only how much it hurts.

| Gun | Every | Ammo | Damage in 2 s at 60 px | Changes |
|---|---|---|---|---|
| Pea gun | 6 steps when tapped, 13 when held | no end | 10 | nothing, always there |
| Snare gun (heavy) | 4 | 200 | 30 | stand and sweep |
| Squeezebox (wide) | 26 | 30 | 70 | go near: the pellets live 11 steps |
| Hot horn (fire) | 4 | 120 | 30 | goes through people |
| Slide trombone (rockets) | 22 | 24 | 54 | far away, blast 30 px |
| Piccolo (beam) | 3 | 160 | 40 | hold the line |

The numbers are *measured* by firing at a target. Before that the best gun was simply the last one we built.

- **Aim is swept.** The barrel goes smoothly from ahead to up, and bullets leave the measured mouth of the barrel in every angle. A bullet from the belly kills the feel.
- Bombs: 10, two in the air at once. Knife when somebody is near: one button for both.
- One hit kills, 3 lives, then a continue.

### 2. Too much animation is the style

What sells this kind of game is waste. The game has 322 small pictures of 110 things, and 14 sheets of people, 5.1 MB together, all made by code.

- Soldiers cook, sleep, laugh at you (90 steps) and run away in fear (26 steps of shock first).
- Each death fits the gun: blown up, burnt (54 steps), cut, thrown.
- **Legs and arms are two sheets.** So he runs, aims and reloads at once, with few pictures.
- Every wall, crate and lamp breaks into its own pieces: at most 90 pieces and 40 explosions at once.
- At most 9 foes. More isn't harder, only unreadable.

### 3. Bosses that come apart

A boss is a machine of parts. Each part has its own health and its own box. An attack belongs to a part. Break the cannon and the cannon attack is gone; you see the hole. So the player chooses the order.

- The hit flash on something big is only 38 % white. Full white on half the screen hurts the eyes.
- Every 780 steps something useful falls down, so nobody stands there with an empty gun.
- Big attacks are drawn behind the people. Else the hero is lost.

### 4. How long and how hard

The bot plays the whole way with 8 to 9 continues in 18,000 to 20,000 steps, 5 to 5.6 minutes. A person will take longer; how long isn't known.

## Part B. Blade action

### 5. Speed you feel

| Number | Value |
|---|---|
| Run, dash | 2.15 and 4.0 px per step; dash 20 steps |
| First cut | touches 3 steps after the button |
| Button to a changed pose | 1 step (*measured*) |
| Jump out of a dash | 180 px instead of 125 (*measured*) |
| Great slash | hold 34 steps, 8 damage |

**You can always go on.** Holding the great slash doesn't stop the legs. Each blow that touches opens the door to a dash or a jump. Hits don't stop you, waiting does.

### 6. Readable in a fast game

The hero is brighter than the wall in about 45 % of his pixels. The foes were at 19-28 %: you lost them. Baked again with a lighter palette: 40-52 %. Measure this, don't argue about it. Also: only the hero has a scarf, only danger is this one red.

### 7. Ranks that reward courage

100 points: 25 for time, 25 for damage taken, 25 for foes beaten, 25 for style.

| S | A | B | C |
|---|---|---|---|
| 90 | 75 | 58 | 40 |

- The hit counter breaks after 100 steps without a hit.
- The same blow again is worth less each time: 20, 15, 10, 5, 4. In the air 10 more.
- 9,000 style points are full marks. A fall costs 8 points.
- A second attempt can only make the letter better.

The bot gets 60 to 65 points, a B, in 98 to 136 s per stage. A bot without taste should not get an S.

### 8. Trials teach

Ten small rooms, one task each: "blade, blade, blade", "lift and follow", "keep the speed". Each is data: these blows in this order, so many hits in the air, reach the flag. The game checks what really happened. Beaten once = done, fast = gold. This is a tutorial people play on purpose.

### 9. Wardens

Four bosses with 210 to 280 health, warnings of 20 to 60 steps, and a last move under a third of their health. Each gives you a skill, and each is weak to another one's skill: double damage and he staggers, then not again for 260 steps. *Measured* on one warden: 91 s without it, 37 s with it. So the order of the stages is a puzzle.

## 10. Mistakes we made

- **Text costs time.** Pixel text drawn new each step took 1.4 of 2.1 ms. Now 20 times a second.
- A bot that presses for exactly one step missed presses. Press 2 steps, let go 2.
- Nine leaked objects at the end, only seen by reading the last lines of the program.
- The camera of a big boss ran after him. It now moves at most 3 px per step.

## Not proven

If it's funny. If one-hit death is fair. How the guns sound. Two people at one machine were tested by bots, not by friends.

## Ready prompt (steps 3 and 4)

```
Build it: {GAME}, first level, gray boxes.
Read 36 and 37 part {A / B}. Copy proof/arcade/kit/action. Look at games/{rungun / blade} but write our own guns, people and jokes.
1. {4 GUNS / 5 BLOWS} as data, each changes where the player stands or what he can do next.
2. Measure: damage in 2 s at 60 px for each gun, or steps from button to hit for each blow. Put the table in the report.
3. 3 kinds of foes, each with a warning. One boss of 3 parts, one attack per part.
4. A bot plays it to the end with real buttons and checks in each step that the hero is in the picture.
```
