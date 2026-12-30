# 41. Testing games with bots: play to the end, look at the camera, break it on purpose

How the arcade was tested. A bot isn't a judge of fun (14 has playtests with people). It finds everything else, every night, without getting tired.

## 1. One runner for everything

```
proof/run-tests.sh               all tests of all games
proof/run-tests.sh fight blade   only files with these words in the path
JOBS=2 LIMIT=120 proof/run-tests.sh castle
```

A test passes only if it prints `RESULT: PASS`, and prints no `FAIL` and no engine error. Exit code 0 alone isn't enough: Godot ends with 0 after some script errors.

Every test extends `TestKit`: `check(ok, "what")`, `near(...)`, `frames(60)`, `tap("jump")`. It fails by itself after ten minutes of game time, and also if it checked nothing.

`--fixed-fps 60` is the important word: each step counts as 1/60 s, and the computer runs as fast as it can.

The arcade has more than 100 test files. Each should take under a minute.

## 2. Six kinds of tests, cheap to dear

| Kind | Example | Time |
|---|---|---|
| 1. The data has no mistakes | every move has a clip, every bar of a tune is full | under 1 s |
| 2. One rule | a jump 6 steps after the edge works, 7 doesn't | 1 s |
| 3. A property for all | 1,000 seeds can be finished; 40 fights are the same with places swapped | 5-30 s |
| 4. Balance | 2,156 battles, nobody wins over 65 % | 15-60 s |
| 5. A bot plays to the end | from the title to the credits, with real buttons | 20-60 s |
| 6. Pictures | a script takes them, somebody **looks** | minutes |

## 3. A bot that plays to the end

- **Buttons only.** It may look at the state, it may not change it. A bot on real buttons found a crash in the first talk that no other test saw.
- **Two steps down, two steps up.** A press of one step gets lost.
- **Fixed seeds.** Same run every time, so a failure can be watched again.
- **Say where it's stuck.** "stuck in room c7 at (212, 96), goal: slide" after 90 s. Without this line you search for an hour. Switches like `TRACE=1` print more.
- **Care as a number.** One bot of *Hollow Tor* has care 0.6 and never dies, with 0.3 it fails at the last fight. So the difficulty has a place between two bots.
- **Long games in parts.** The second part starts from a saved game, and the test proves that the first part really had what this save says. Else you test a game nobody can reach.

*Measured:* *Murmur Vale* whole in 12,800 to 17,600 steps; *Brass and Boots* in 18,000 to 20,200; a whole run in the Turning House 28,485. About 830 steps per second in the 2D games, so 20 to 35 s.

## 4. The bot must look

The best lesson of the round. In *Lowcandle House* all tests were green, and the picture stood still while the hero walked for 1,745 steps behind the wall. The bot reads places, it needs no eyes. So every bot asks, in every step:

1. Is there a camera, and is it ours?
2. Is the hero inside the picture?
3. In 3D: is something between the eye and his chest? Is the eye inside a wall?

About ten lines. *Measured* after the repair: 0 blind steps in 2D. In *Hollow Tor* she is hidden for 14 to 25 of about 11,700 steps, never more than 10 in a row (97 steps before).

## 5. Break it on purpose

A test that never failed proves nothing. For each important test:

1. Take the repair out, or turn a number round.
2. See the test fail, for the right reason.
3. Put it back.

Better still: build the breaking into the test. The seeds test removes the key from a floor and wants a "no". The combo search runs without limits and must find an endless combo: 20 hits instead of 11. The online test changes one health point and wants both ends to name it.

**Tests lie too.** Checks here once compared with an old number, looked at a menu through a function instead of a key press, or used a hero who couldn't be hurt. Test menus with real key events.

## 6. Pictures by script

```
xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 -s shots.gd
```

- Wait for `RenderingServer.frame_post_draw`, then save.
- **A film strip** for motion: 12 pictures of one move beside each other. For a whole level one picture every 90 to 250 steps.
- Draw only the frames you save: 1,500 steps in full HD in 10 s, before that not done after 115 s.
- Then **look at each picture** and write down what is wrong. A picture nobody looked at isn't a test.
- **Take the pictures again after each change of the looks.** Old pictures lie: ours still showed the big white star when the game had lost it.
- **Count pixels.** Draw the same step with and without the sparks; the difference is what they hide (33 section 4). `games/arena/tools/measure_hits.gd`.
- What can be measured, measure: text at least 4.5:1 against its ground, both fighters inside the picture, hero lighter than the wall.

This has no graphics card, so it says nothing about frames per second.

## 7. Many builders, one repo

- One folder per game, one owner per kit. Two people repaired the same kit function in two ways; one had to go.
- Kits never use files of a game. Then a kit test can't break because of a level.
- `git merge-tree` shows conflicts before you merge.
- Run everything again after the merge: two green branches can be red together.
- Read the last lines of the program. "9 objects leaked" is a mistake too.

## 8. What bots can't tell you

Is it fun, fair, funny, too hard, too loud? Is the button where the thumb is? Do people understand the first minute? Only people can. Write "not checked" beside it, every time.

## 9. Judge motion: film the move

An AI sees no motion, only pictures. So lay each step of a move beside the others. One command, about 5 to 15 s a move:

```
kit/look/film.sh slash_1 stage=games/blade              played with the buttons, with foe, hit and freeze
kit/look/film.sh sheet=games/blade/art/sael clip=run    a clip of a baked sheet alone; rig=ren_hale clip=run: a 3D body
```

In your game: put the actor in group `look` with four small functions (CONTRACT, "Motion viewer"), or write `tools/look_stage.gd`. It writes `look_film/<move>/`:

| File | Look for |
|---|---|
| `film.png` | Is there a wind-up? Does the strike picture come with the hit, not before? Does the hit pose stand in the freeze? |
| `shape.png` | Is the pose readable as a black shape? The bar is the part of the outline that changed. |
| `path.png` | Is the way of the blade an arc? Does the smear lie on it? Feet: upright = stands, slanted = slides. |
| `pair.png` | Before above, after below. Comes by itself when you film a move again. |
| `clip.mp4` | For people: real time twice, then a quarter of the speed, with sound. |
| `facts.json` | The numbers; `faults`: the three gravest in plain words with the step; `hints`: the rest; `not_measured`: what it could not know. |

![A hammer lies stretched through the foe eight steps before the blow counts](design/motion/film-maul.png)

*Measured* in Lowcandle House: the hammer is already through the foe in step 7, the blow counts in step 15.

![Left the smear lies on the way of the blade, right it floats 20 px beside it](design/motion/path-smear.png)

**How the hit feels, as one number** (only with blows of kit action): each film also prints a score from 0 to 100 and the weakest thing, and filmed again it prints before and after. Its parts: steps before the hit and to come back, the freeze, the pose that stands, shake, sparks, sounds, each by the weight of the blow. Under it: what the hands are forgiven, in ms. The aims are in `kit/look/look_score.gd` with their source. 100 means the numbers are in their places, not that the hit is good: look at the pictures.

How to work: film, read `faults`, **look at the pictures**, mend one thing, film again, compare in `pair.png`. The feet say how to mend them: 0 % along with the body is right, 50 % is half a step, 100 % glides, more runs the wrong way, less than 0 has legs too fast.

The limits are opinion; "no faults" doesn't mean beautiful. A hint is no order: one sound at the hit or sparks over the blade can be wanted. The numbers are only as true as `look_points()`: see in `path.png` that the dots lie on the blade (`wrong_tip` says when nothing is drawn there). Weight, charm and rhythm need a person with `clip.mp4`.

## Ready prompt (any step)

```
Build it: a bot that plays {GAME} from the title to the end.
Read 41. Copy proof/arcade/kit/test and proof/run-tests.sh, look at games/{monsters/tests/mur_bot.gd / castle/tests/cas_bot.gd / warden/tests/war_bot.gd}.
1. Real buttons only, 2 steps down and 2 up, seed {7}. It prints where it is stuck.
2. In every step: our camera is on, the hero is in the picture{, nothing hides him}.
3. The whole test under 60 s. Longer games in parts with saves that are proven.
4. Break three things on purpose (a door, the camera, one rule). Show me the three failures, then put it back.
5. Report: steps, deaths, what only a person can judge.
```
