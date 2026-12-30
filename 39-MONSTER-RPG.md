# 39. Monster RPG: rules, balance, maps, stories as data, and legal care

For games where you find creatures, become friends and let them fight in turns. Genre 29 in 02 has the feeling. *Murmur Vale* (`proof/arcade/games/monsters`) is a small whole one: 18 creatures in 8 families, 46 moves, 8 types, 12 maps, 37 story scripts, 16 trainers, an ending. The kit is `proof/arcade/kit/rpg`. All its data is text.

![Murmur Vale, a wild creature in a gloomy mood](design/arcade/monsters-battle.png)

## 1. Legal care first

Everybody knows one famous game of this kind. The idea of collecting creatures is free. Its names, creatures, look, sounds and words are not, and some companies also hold **patents** on ways to catch creatures. It's commonly reported that such patents are about aiming and throwing something at a creature in an open field; we have not checked them, and this isn't legal advice.

So this handbook does three things:

1. **You catch by menu, inside a battle, with a song.** Nothing is aimed, nothing is thrown, no ball, no box. You choose one of three songs, and four notes sound.
2. **Own everything:** creatures drawn from our own shapes, own names, own type names, own words for "health" and "faint".
3. **Before you sell it, ask a lawyer** who knows games and patents in the countries where you sell. Put it into the plan as a step.

If you change the catching to something you aim or throw, or a creature you ride or send out in the field, stop and ask first.

## 2. A battle without a picture

`MonBattle` takes two choices and gives back a list of events: move, damage, status, fall, level. The picture shows them one after another. The same seed gives the same battle. So thousands can be played in seconds.

| Rule | Number |
|---|---|
| Damage | `((2 x level / 5 + 2) x power x attack / defence) / 50 + 2`, then the rest |
| Chance | the last roll is 85 to 100 % |
| Own type | x 1.5 |
| Good against, bad against | from the chart, in quarters: 4 is "as usual" |
| Sharp hit | 1 in 16, x 1.5 |
| Raised stat | +1 is 3/2, +2 is 4/2; -1 is 2/3; at most 6 |
| Status | burn, chill, sleep (2-4 turns), thorn; one at a time |
| Order | items and changes first, then quick moves, then speed, then a coin |
| Party, moves each | 6, 4 |

## 3. Catching with songs

A wild creature has a mood: restless, gloomy or wary. A small picture shows it. Each mood has its song.

- The right song counts 170 %, the wrong one 60 %.
- Less health helps, a status helps (x 1.5, sleep x 2).
- Four notes, one after the other. You see how near you were.
- The mood stays with 60 % each turn, so waiting is a choice.

*Measured*, 1,500 tries each, at a third of its health and with the right song: common creature 1.2 songs, rare one 1.9, a first creature met in the wild 3.0.

The last fight can't be won by force at all: four fitting songs end it. The story and the rules say the same thing.

## 4. Balance by thousands of battles

1. **The chart is fair by its shape.** Seven types, each beats two and is beaten by two. One plain type is even with all. Check it in code, not by eye.
2. **Every family against every family,** on levels 10, 24 and 36, 14 battles per pair, each with a clever computer.
3. Nobody under 35 % or over 65 %, no type under 38 % or over 62 %.

*Measured for this chapter:* 2,156 battles. Families win 39 to 60 %, types 46 to 54 %.

| Computer | Thinks about | *Measured* over 600 battles, same teams |
|---|---|---|
| 0 | nothing | |
| 1 | the hardest hit | beats 0 in 546 |
| 2 | who is first, what comes back, status, changing | beats 1 in 346, beats 0 in 567 |

Level 2 beats level 1 only in 58 %. That's right for this genre: luck and teams count too.

**Every move must be learned by somebody.** A test found the ones nobody had.

## 5. Maps are text

Letters are tiles: tree, grass, ledge, door. The kit knows ways, ledges and lines of sight. `problems()` finds rows of different length, unknown letters, doors into walls and doors without a way back.

| Walking | Value |
|---|---|
| Tile, picture | 16 px, 240 x 160 |
| Walk, run | 1 and 2 px per step |
| A short tap | turns only (5 steps) |
| Next step kept | 9 steps before the tile ends |
| Wild creature | 11 % per grass tile on the first way, never within 4 tiles of the last one |

A trainer sees 3 to 5 tiles ahead. You see him before he sees you: that is the puzzle of each way.

## 6. Stories are data too

```
["if", "starter", [["say", "gran_2"], ["heal"]], [["say", "gran_1"]]]
```

About twenty words: say, choose, battle, give, move a person, warp, set a flag. The checker reads all scripts and says "script gran line 3: unknown text". All words that people read are in one file per language. Only English is written.

**Saving:** one file with a check number, and the one before as a second copy. A test breaks a byte and wants the second copy.

## 7. Drawing 18 creatures without an artist

Each creature is a short list of shapes: balls, tubes, eyes (`MonPaint`). Every shape is shaded like a round body, gets lines and an outline, at most 16 colours. The same list, mirrored and without the face, is the view from behind. So one small list gives front, back and a two-picture idle.

Make the families on paper first. Each needs one idea you can say in five words: "a lamb with burning wool".

## 8. A story of the right length

*Measured* with a bot that uses only the buttons, once with each first creature: 33 to 44 battles, 2 to 4 lost, 12,800 to 17,600 steps with text shown at once. A person reads, so it takes much longer; how long isn't known. At most 65 battles are allowed: else it becomes work.

Creatures learn 2.5 times as fast as the plain formula, and those who only watch get half. In a short game nobody wants to train.

## Not proven

If the three first creatures are loved alike. If people see the mood picture. The harder thoughts of real players. Patents and names: not checked by a lawyer.

## Ready prompt (step 3)

```
Build it: battles of {GAME} without any picture.
Read 39 and 10. Copy proof/arcade/kit/rpg and kit/test.
1. 3 families of 2 forms, 6 types where each beats two and loses to two, 18 moves. All names our own; list them for the name search (10).
2. Catching happens by menu inside the battle. No aiming, no throwing, nothing in the field.
3. Tests: 1,000 battles and more, each family wins 35-65 %, each move is learned by somebody, the same seed gives the same battle.
4. Print the table of wins. Write into the report that a lawyer must look at it before we sell.
```
