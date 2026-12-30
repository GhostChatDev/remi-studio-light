# 45. The painted duel adventure: the formula of a whole game

What one finished game of ours taught us: a painted 2D action adventure with two heroes, four stories, 45 rooms and 96 fights, liked best by the person who plays it. Recipe 03 in 18 is the plan of such a game; this page is what was found while building it. Take the method and the numbers. Names, figures, places and tunes of your game are your own (10). Lengths are body heights of the hero, times are steps, 60 a second.

## 1. The formula on one page

1. **One sentence of feeling first**, in the player's words: "I draw a line through five of them, and it is beautiful here." Every blow, room and sound is held against it.
2. **One idea in everything.** The hero's tool is his weapon, his trail, his fishing rod, his bridge and the look of the menus. Pick a tool that can do six jobs.
3. **Crowds are the dance, duels are the heart.** About two light fights, then one duel. Small foes fall fast so that long rows stay a joy; the duel asks for everything learned.
4. **Balance ends a duel, not health** (§2).
5. **Two heroes, one row of blows** (§4).
6. **Each room does one thing no other room does:** wind, a press, sheets to hide behind, a bell. A room without its own trick is cut.
7. **A teacher, not a text:** each move has a room that needs it, one sign with the button, and a hint only after 20 seconds without progress.
8. **The person's hands decide**, bots and films come before them (§7).

## 2. The duel

A blade is met, not dodged for ever. Strokes and repels empty the foe's balance; standing back lets it fill again.

| Number | Value | Why |
|---|---|---|
| Repel: steps after the press in which it catches | 10, pressed again at once 7, 4, 0; whole after 30 steps of rest | pressing wildly must never pay |
| Block (button held) | a quarter of the damage goes through, a heavy blow takes 36 of the hero's 100 balance, a repel 3 | safe, but not for long |
| Balance of a boss, for each of its 2 or 3 lives | 160 to 250; small duelist 80 to 110; crowd foe 18 to 60 | |
| A repel takes | 11, 15, 21, 26 by the weight of the blow | a heavy blow met is worth more |
| A stroke that lands / is warded off (boss) | 0.35 / 0.12 of its damage; a small duelist up to 0.6 warded off | strokes alone never beat a boss |
| The right answer to a warning | 40 to 46 | reading pays most |
| Balance comes back | 12 a second after 60 quiet steps, slower the less health is left | so health matters too |
| Foe wards off, then answers | after 2 or 3 strokes, warned 18 to 26 steps | attack and defence are one flow |
| Rows of a foe | 1 to 4 blows, seldom 5 or 6, 18 to 48 steps apart, then open for 46 to 120 | a rhythm one can hear |
| Warning before a row | 28 to 60 steps, most from 30 to 46 | |
| They stand | 1 to 1.35 body heights apart, never inside each other | |

- **Three warnings, three answers.** Thrust: step in. Sweep: jump. Grab: get away. Each has its own shape, sound and colour, never colour alone. Two warnings never follow one another.
- **A repel is a picture of its own** each time, high, middle, low; the last of a chain throws the weapon arm wide. The world stops 5 steps, a wooden clack with a ring in it climbs with the chain. A block is dull and low: ears alone tell them apart.
- **Lives, not one long bar.** Each ends with one great stroke; then he stands up and fights in a new way. A card with his name, a song of his own that runs 1.1 times as fast in the last life, and a last trick: the ground is lit 58 steps before something falls, the first always where the hero stands, with room to stand between two.
- **Nobody strikes without a pose.** Two bosses had drawings for one of their six blows and stood still while they hit. A test now asks it of every blow of every duelist.

## 3. The crowd

- 1 to 12 foes in a fight, now and then more, most often 5 or 8, never more than 8 on the picture; the rest come when two places are free. One strikes at a time at the start, later 2 or 3.
- One second of quiet before them: it growls beside the picture and the grass moves nearer. They come from both sides, and nobody strikes in the first 90 steps.
- Each foe greets the hero once: crouch, spring up, settle (30 steps). So a fight has a beginning.
- A blow leaves a white star (6 steps), squashes the body (10) and throws its own ink. Fire makes them run and light others, water makes them slide, the fall of one frightens the small ones near it.
- Shooters stand 2.4 to 3.5 body heights away and show the shot for 46 steps. A repel sends it home.
- **Perfect dodge:** the roll pressed 13 steps or less before the blow. The world runs at 0.3 speed for 30 steps, and the next stroke within 75 counts 1.5 times. Each foe names the way that fits it: under a bite, over a sweep, aside from a thrust.

## 4. Two heroes, two buttons

- **Light and heavy** in one list: light light heavy, heavy light heavy, heavy heavy heavy. An ability is light, heavy, light and rests 10 seconds.
- **Change in the middle of a row:** the other one jumps in and strikes the next blow of that row, cannot be hurt for 14 steps, and the count goes on.
- With a full bar a whole row ends in the finisher of both by itself; nobody has to find a button for the best moment.
- A row is worth something only if **every** blow of it meets the foe the first one met. Test it for all rows and both heroes: the first heavy blow threw them out of reach.
- They are told apart at a glance: warm and cold light, short and tall, wood and ice.

## 5. The first minute

A dream comes before the first village: the hero in the middle of a night fight, foes at a third of their health, one large sign for one button at a time. Strike, heavy, ability, roll, the partner comes, finish together. A lesson ends when it is done; who only watches is shown it after 7 to 11 seconds. Nobody can fall, nothing is saved, under a minute. Then he wakes, small again, and the player knows what he will become.

## 6. Kind to everybody

- **Three ways to play change three numbers:** time to repel 1, 1.6, 2.4 times as long; damage 1, 0.75, 0.35; pace of warnings 1, 1.15, 1.35. The poses never change.
- Five difficulties: health of foes 0.7 to 1.6, their damage 0.6 to 1.55, and only from the fourth on more foes and one more who strikes at once.
- After the second fall in one room each further one makes it 12 % softer, down to 0.45, without a word about it.
- Every line in the settings has a test that it does something. A save after each thing worth keeping, with "Saved." in the corner; old saves go on when rooms are added.
- A game of luck may double a prize, but the player never bets and never loses.

## 7. How it became good

1. **The person's words stand above the plan**, copied word for word on top of each entry of the build log. Bugs go before new things.
2. **Four bots prove the duel** before anybody judges its feel: one only strokes, one only blocks, one presses wildly, one watches, repels and strokes with 15 mistakes in 100. Of 30 duels each: 0, 0, 0 and 26 won, the good one in 33 seconds (22 to 45). In the kindest way to play (§6) a hand with 35 mistakes in 100 won 8 of 10. Measured again on 28 December 2026.
3. **A mark by somebody who did not build it**, from films, picture by picture. The weakest part counts, not the mean. 7: one would pay for it. 9: nothing pulls the eye when enlarged. Two rounds that bring less than 0.3: stop polishing, try two other ideas side by side.
4. **One line for the whole game:** thick black (4 px) on houses and trees, medium (2 px) on figures, finer far away, none on the sky; a thin white one just inside, only on the side of the light.
5. **One light for blows near each other.** Several lamps at once made one yellow cloud that hid both fighters.
6. **Speed is found, not guessed:** one packet for all particles of a node, never a draw call in a loop; what a fight needs is loaded behind the curtain; foes take turns to be reckoned.
7. One room and one foe in final beauty, then the next. Never five half ones.

## 8. In this order

| | Step | Done when |
|---|---|---|
| 1 | The hero moves: run, two jumps, roll, a row of four | a person smiles in an empty room |
| 2 | One crowd of five | nobody waits to be hit |
| 3 | The teacher: three repels in a row | the bot that repels wins, the other three lose |
| 4 | The first boss with two lives | 25 to 60 seconds for the good bot, at most 6 tries for a person |
| 5 | Two rooms in final beauty | they still look good beside each other |
| 6 | The first minute, saves, settings | a stranger plays it without a word from you |
| 7 | Then room by room; the second hero once the first is loved | a bot goes from the title to the end after each |

## Not proven

- The duel rules are not in `kit/combo` of this studio yet: here they are numbers, to be written as data and tests of your own game.
- Nothing was measured on a real phone. The length of a story (an hour and a half was the aim) was not reached; bots need less than half.
- "Liked best" is the word of one person, the one who had it built. Strangers have not played it.

## Ready prompt (steps 1 to 4)
```
Read 45 and 18 recipe 03. Build steps 1 to 4 of 45 §8 for {GAME} with kit/combo, gray boxes, no art.
My hero's tool is {TOOL}; it has to do six jobs, write them down first.
Put the numbers of §2 and §3 into one data file, each with a unit. Write the four bots of §7 as a test:
30 duels each; only strokes, only blocks and wild presses win nothing or nearly nothing, repel and stroke
wins at least 8 of 10 in 25 to 60 seconds. Show me a film of one duel. Names and looks are our own.
```
