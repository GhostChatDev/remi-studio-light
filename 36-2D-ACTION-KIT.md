# 36. 2D action kit: heroes, hits, foes that warn, bosses as data

One kit for side-view action: `proof/arcade/kit/action`. *Brass and Boots*, *Emberline* and *Lowcandle House* stand on it, and the *Feel Room* lets you try every number. The ideas are in 04; here are the numbers that run. Units: a picture of 320 x 180, tiles of 16 px, steps of 1/60 s, speeds in px per step.

![The Feel Room: the bar shows startup, active and recovery](design/arcade/feel-room.png)

## 1. Four heroes to start from

`ActFeel.preset("blade")` gives a whole hero. Then change numbers.

| | gunner | blade | hunter | runner |
|---|---|---|---|---|
| Feels like | arcade commando | fast robot swordsman | heavy castle hero | acrobat of a castle run |
| Run | 1.75 | 2.0 | 1.5 | 2.4 |
| Steps to full speed, to stand | 1, 1 | 4, 3 | 6, 5 | 5, 3 |
| Jump height | 52, always full | 50 | 46, falls 1.25 x faster | 54, second jump 44 |
| Escape | none | dash 3.5 for 24 steps | back dash 3.0 for 18, safe in steps 0-6 | roll 3.4 for 22, safe in 1-17 |
| In the air | full control | dash in the air, wall slide and kick | slow to turn; second jump is locked at first | ledges, two jumps |
| Weapon | gun every 7 steps, 8 ways | blade in three blows, gun | long blade, 42 px | blade, parry 9 steps |
| Health | 3 | 16 | 40 | 30 |

**One measure for every picture: body heights.** 2 px a step is fast for a hero of 26 px and slow motion for one of 240. `feel.in_bodies()` gives these numbers for your own hero:

| Preset | Height, px | Run, bodies a second | Jump, bodies | Reach of the first blow, bodies |
|---|---|---|---|---|
| gunner | 26 | 4.0 | 2.0 | 0.8 |
| blade | 26 | 4.6 | 1.9 | 1.3 |
| hunter | 28 | 3.2 | 1.6 | 1.5 |
| runner | 26 | 5.5 | 2.1 | 1.2 |
| pixel480 | 72 | 4.8 | 1.9 | 1.3 |
| painted | 240 | 4.0 | 1.7 | 1.3 |

- **Another picture size:** `ActFeel.preset("blade").scaled(1.5)` is 39 px tall, for 480 x 270. Every px grows, every step stays.
- **Drawn pixels, 480 x 270:** `ActFeel.preset("pixel480")`, 72 px tall. Three cuts that climb in weight, up + blow lifts the foe, **holding jump goes up behind it**, three cuts in the air hold both there, down + blow drops on it and bounces off. `final` is the one blow with 12 steps of freeze: down + blow, or `feel.lock("final")` until the game gives it away.
- **Painted, 1920 x 1080:** `ActFeel.preset("painted")`: four blows that grow, a launcher, a long time in the air (18, recipe 3).
- **Foes and bosses the same way, by the same number:** `ActFoe.make("walker", {...}).scaled(1.5)`, `ActBoss.from({...}).scaled(1.5)`. Size, speed, pull, sight, boxes, shots and the foes they call grow; steps, health and damage stay. Beside the painted hero: `scaled(9.2)`.

For all: 6 steps to jump after an edge, 5 steps a jump or dash press is kept, 12 for an attack press, 4 px of help at corners; a wall kick still works 5 steps after the stick left the wall and from 3 px away.

**Extras, off until you ask:** `apex_part = 0.5` floats at the top of a jump while the button is held, the height stays the same. `hard_rest = 4` keeps the legs still for 4 steps after a deep fall, every button still works. For a blow: `lunge_in = 3` (the whole step forward lies in the last 3 steps before the contact, then the foot stands), `follow` (px he goes up behind a launched foe while jump is held), `hold` (steps after which both are side by side again in the air), `still` (he stands in the air until the blow is over), `launch` below 0 (throws down). For a foe: `"bounce": 0.5` springs off the floor.

**A blow stops before the foe, not in him:** `feel.apart = 26` leaves 26 px of air between the two bodies, on the floor and in the air. Then the star lies on the blade and not on the hero's own chest, and he doesn't glide on through the freeze. A slam with a `lunge` slides over the foe before him while it winds up. `pixel480` has this; without the number (-1) a lunge goes on into the foe, as in the small heroes.

**The jump you ask for is the jump you get.** The kit works out gravity from height and steps to the top: `gravity = 2 x height / (steps x (steps + 1))`. So "50 px in 20 steps" is exactly 50 px. Then your level can be measured in jumps.

## 2. Blows

A blow is startup / active / recovery, like in 32. Blade: 3 / 4 / 12 with 2 damage; the third one 6 / 5 / 18 with 5.

**Each blow names its weight:** `"weight": "light"`, `"mid"`, `"heavy"` or `"finisher"`. The weight decides how long the world stops, shake, sparks, sound, and knock and stun if the blow names none. The damage only takes health, so a game with 300 health feels like one with 3. A blow without a weight is told by `problems()`.

**What may break off a blow?** Two lists for each blow: `cancel` (always) and `cancel_hit` (only if it touched). The second list is the reward. This table is the feel of your hero more than any speed.

## 3. The world stops

This is the one freeze table of the studio. In the code: `ActWeight`.

| Steps | light | mid | heavy | finisher |
|---|---|---|---|---|
| Crowds (`ActWeight.crowd = true`, the start value) | 2 | 4 | 6 | 8 |
| Duels, also 32 | 8 | 10 | 12 | 16 |
| Shots | 0 | 1 | 3 | 5 |

**While the time stands still, everyone looks at one picture. It must be the contact:** blade at the foe, foe already bent. So the first active step is the contact pose (`phase_at` gives t 0 there), the wind-up never shows it early, and the foe is drawn as hit in the same step. A blade still overhead in the freeze makes a good hit feel late.

Short for crowds, or a combo through five foes stands still. Long for duels, where one clean hit is the event. A guarded hit stops 3 steps at most, a parry 8, nothing more than 30.

Fire, poison and other small ticks don't stop the world. With 5 foes in one blow the longest stop counts, they aren't added.

**Shake:** two things at once. The picture is **pushed along the blow** (1.4, 1.9, 2.6 or 3.0 px by the weight), swings back in 4 steps and a little over. Then it trembles in slow waves, never by chance in each step. At 180 lines a light blow moves 1 px or a little more, a finisher 2 to 4, nothing more than 4; 11 steps and it is over. A taller picture shakes by the same part of its height. A `calm` switch takes shake, push and flash away (15).

## 4. Foes that warn

| Foe | Warning (steps) | Idea |
|---|---|---|
| walker | 22 | walks and strikes |
| shooter | 28 | stays and aims |
| flyer | 24 | above, comes down |
| charger | 34 | runs, hits the wall, is dizzy |
| shield | 26 | guards the front, needs 26 steps to turn |
| jumper | 20 | hops, then leaps at you |

Three kinds with three questions beat ten kinds with one.

## 5. Bosses as data

A boss is a table, not a script.

```
"phases": [{"from": 1.0, "order": ["run", "fan", "jump"], "rest": 36},
           {"from": 0.6, "pick": ["run", "wave", "jump", "rain"], "rest": 24},
           {"from": 0.25, "order": ["spiral", "wave", "run", "rain"], "rest": 14, "speed": 1.2}]
```

- 14 patterns are ready: strike, charge, leap, swoop, aimed, fan, ring, spiral, lob, rain, wave, beam, blink, summon.
- `order` can be learned, `pick` rolls dice. First phase `order`, or nobody learns.
- Between two phases 70 steps in which nothing hurts and all shots are gone. A rest for the hand and a stage for the boss.
- At the end 60 steps of slow motion: `ActStep.slow(60, 0.33)`. The number is the speed; it comes in within 3 steps and lets go over 12.
- `problems()` reads the table and complains: a warning under 15 steps, a pattern without a name, a phase that never comes.

## 6. Camera

It looks 28 px of 180 lines ahead after you have walked 12 steps one way, 1 px per step. **For a fast hero that is too little:** `feel.look_ahead = 0.22` lets him see 22 % of the width more of his way at full run, softly, less when he is slow. Good are 0.15 to 0.25; ask for a second of his run (`pixel480`: 60 steps, before it 49). During a blow it stands still. A camera that shows more also wakes foes earlier, so play your levels again when you change it. Rooms slide in 32 steps. Up and down it only follows the floor you stand on.

**The size of the picture is a setting of the game:** `ActPixelView.new(Vector2i(480, 270))`. The camera takes it from there, and look-ahead, feet line, shake and sparks grow with it.

| Picture | For | How it moves | Window to start with |
|---|---|---|---|
| 320 x 180 (start value) | heroes of 24 to 32 px | whole pixels | 1280 x 720 |
| 480 x 270 | heroes of 36 to 72 px, more room to fight | whole pixels | 960 x 540 |
| 1920 x 1080 | painted, heroes of about 240 px | camera and actors also between two pixels | 1280 x 720 |

**Set the window in `project.godot` with the picture** (`display/window/size/viewport_width`, `viewport_height`). Pixels only grow by whole steps: 480 x 270 fills 960 x 540 and full screens of 1920 x 1080, but in a window of 1280 x 720 it takes 56 % and the rest is a dark frame.

The rules stay on whole pixels in all three: the same buttons end at the same place.

**The worst fault of the round was here.** After a room change nobody was the camera, and the hero walked blind for 1,745 steps. All tests were green: the bot doesn't need a picture. Now the kit takes the camera back, and every bot test asks in each step whether the hero can be seen (41).

## 7. A level is text

`#` solid, `-` stand on it from above, `|` ladder, `^` spikes, `%` weak wall, `=` moving floor, letters for foes, `P` for the start. A level is read in a pull request, changed in seconds, and `ActMap.problems()` finds what is wrong.

## 8. All of it with one line

The kit `proof/arcade/kit/feel` gives a hero everything that makes a move felt. It needs the action kit and nothing else:

```
FxFeel.wear(hero, FxStyle.from({"loose": [{"kind": "tail"}, {"kind": "coat"}], "signature": ["great"]}))
```

![The same blow without the line and with it: at the contact, in the freeze, after it](design/arcade/feel-one-line.png)

It changes no rule: same steps, same places. It listens to the hero's signal `moved` and asks `look_points()` where hand, base and tip of the blade, neck, hip and feet are. An actor that doesn't say it gets a guess from its box, so begin with the line and give the true points later. If the sheet also names `tail`, `coat_n` and `coat_f` (near and far coat tail), hair and coat hang exactly there; else on neck and hip.

| Layer | What you see | Less motion |
|---|---|---|
| `trail` | light on the real way of the blade, thin at its tail, never a ring; thicker by weight. It gets thinner while the hit holds, so that the foe is seen, and leaves only a line | stays |
| `ghost` | after-images of a dash, a launcher, a signature move; only where he has really gone away, never on the contact | gone |
| `star`, `spark`, `debris`, `white` | a star at the contact, sparks along the push, pieces of the foe's material, one white picture of the foe | half the sparks and pieces |
| `dust` | steps at full run, start, turn, skid, jump, landing by weight, wall; pieces of the ground at weight 4; on wet ground drops and a ring instead | half |
| `squash` | whole rows of pixels, feet stay; body and `look_over()` as one; only for a hero whose picture is a node (`look_body()` or `set_skin`) | gone |
| `cloth` | `tail`, `scarf`, `braid`, `coat`, `cape`: they lag, whip after a cut and settle last | stays |
| `camera`, `light` | weight 4 or signature: the picture leans up to 7 px to the contact; for 6 steps light on the stones of the wall, behind everybody | gone |
| `slow`, `rumble` | the last foe of a fight falls slowly; the controller shakes by weight | stays |
| `wet` | `FxWet.make(rect)`: wet ground mirrors what stands on it | stays, still |

- **Colours and amounts are one resource, `FxStyle`:** ramps for blade, sparks, dust and debris by name, `"amount": {"dust": 0.5}`.
- **The same words as in the sound kit.** Grounds: stone, wood, metal, wet, earth, grass, sand, snow, water; the event says it with `ground`. Materials: stone, wood, metal, cloth, glass, magic; a foe says it with `material_name`, or with `"material": "wood"` in its data. Iron means metal, mud means earth (`FxStyle.SAME`). A word nobody knows looks like stone and is told once.
- **Switch a layer off:** `FxFeel.off("ghost")`. If the hero already draws a trail or a scarf of its own, take one of the two away: two are mush.
- **One wind:** `FxWind.base = 0.6`. Let grass and banners ask `FxWind.at(x)` too; heavy landings push the air for all.
- **Where cloth lies:** a `coat` is two tails. The far one hangs behind the body; the near one lies over the legs and under the front arm, if the arm is a picture of its own that `look_over()` returns, else behind too. Change it with `"place": "behind"`, `"mid"` or `"front"`.
- **Your own room answers a great blow:** `FxFeel.of(hero).lit` tells place and strength, for lamps and windows.
- **Check every move with the viewer.** Add `func look_smear(): return FxFeel.of(self).trail`, film, and look at `hidden` in `facts.json`: hero, blade and contact must be seen while the hit holds.

In the worst moment here, a great blow into three foes with tail and coat, nine of ten steps take under 1.5 ms (0.8 measured on the machine it was made on); a test measures it. Another test switches each layer off and is red if it stays, or if another one goes with it.

## 9. What he does: words to hear, clips to see

**Words.** Hero, foe and boss have one signal: `moved(what: String, how: Dictionary)`. It comes once, in the very step it happens, never while the world stands still. Hang sound, dust and blade light on it; the rules know nothing of them.

```
hero.moved.connect(func(what: String, how: Dictionary) -> void:
	if what == "land": SndBox.play("land_%d" % how.weight, hero.position))
```

| Hero | `how` | When |
|---|---|---|
| step | foot 0 or 1, speed | a foot comes down in the run |
| start, turn, skid | -, speed, speed | sets off; turns around; lets go of the stick at 0.7 of full speed or more |
| jump | kind: ground, wall, air | leaves the ground |
| apex | - | the top, once |
| land | speed, weight 1 to 4 | by the height fallen in body heights: from 0.4, 1, 2.5 and 5. A curb is no landing |
| dash, dash_end | kind: dash, air, roll, backdash; - | |
| wind, swing | move, weight; `wind` also startup | the blow begins; its first step that can hit, `startup` steps later |
| hit | move, weight, at, push, result, other, combo | for each one it touched. `at` is the place of the contact, `push` the way, `combo` counts blows until 50 steps pass without one |
| hurt, die | damage, push; - | |

| Foe, boss | `how` |
|---|---|
| warn, swing | type of the pattern; `warn` also startup: in so many steps it can hit |
| hurt, die | at, push; `hurt` also weight |
| bounce, land | speed; `land` also weight |

All carry `ground`: `"stone"`, or what you wrote into `stands_on`. With `startup` a sound can begin early, so that its loudest moment falls on the swing.

**Clips.** `hero.state()` gives `clip`, `phase` and `t` from 0 to 1. The names are always these, and `ActClips` knows what is shown when a sheet lacks one. So a sheet of idle, run and jump is enough to play, and each new clip makes it better.

| Clip | Phase | Steps | Without it |
|---|---|---|---|
| idle, run | loop | - ; `run` has foot 0 down at t 0, foot 1 at t 0.5 | run shows idle |
| start | active | 6 | run |
| turn | active | 8 | run |
| skid | active | 10 | run |
| jump, fall | active, loop | - | run, jump |
| apex | active, t 0.5 is the top | about 9 | fall |
| land | recovery | 5 | crouch, idle |
| land_hard (weight 3 and 4) | recovery | 16, or 6 while he runs on | land |
| dash, dash_end | active, recovery | - ; 8, or 5 while he runs on | run |
| hurt, ko | stun | - | hit_mid, hurt |
| a blow: the clip its ActAttack names | startup, active, recovery | its own | its nearest relation (`ActClips.INSTEAD`), at last sword_1, then cut. A sheet without cut shows its first clip, so draw every blow |

- **They are pictures only.** A turn or a skid never holds the hero: every button works in every step of it.
- **Show him your sheet once: `hero.wears(sheet)`**, foes too. He asks it which clips it has (`has`, or `has_clip` in a skin), how far one round of its run goes (`strides`) and how long it breathes (`steps`). `state()` then names only clips that are there, so body, front arm, blade and points always come from one clip, and a standing foot stands. Without `strides` a round of the run is 22 steps long.
- **The run goes on where `start` and `turn` end.** Draw their last picture like the run at t 0.35 and t 0.30 (`pixel480`, a stride of 83 px).
- **See them before you draw:** `kit/look/film.sh turn stage=kit/action feel=pixel480` films the placeholder doll; `song` is the whole combo.
- **Not proven:** nobody has held the pixel480 hero in his hands. A bot played his combo, early and late, and the films were looked at picture by picture.

## Not proven

The painted hero was played by tests, not by a person, and no painted game stands on him yet. No human hand has compared these heroes. "Feels like" is what the numbers aim at. Touch buttons are in `proof/arcade/kit/touch` (a finger becomes controller 1, the layout stands in `game.json`); only programs have pressed them, no thumb. Nobody has held a controller while `rumble` ran.

## Ready prompt (steps 2 to 4)

```
Build it: the hero of {GAME} in gray boxes.
Read 36 and 04. Copy proof/arcade/kit/action and kit/test, start from the preset {gunner / blade / hunter / runner}.
1. My changes: {RUN, JUMP, ESCAPE, WEAPON}. One room of text with an edge, a wall, a ledge and three foes.
2. The bar of the Feel Room over the picture: startup, active, recovery, jump height, speed.
3. Tests: the jump is as high as the number says; a jump 6 steps after the edge works, 7 doesn't; the hero can be seen in every step.
4. I play it in the browser before anything else is built.
```
