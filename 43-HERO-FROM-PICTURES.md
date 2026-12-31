# 43. A hero from pictures: one picture, cut by Python, moved by the kit

You can make pictures, and you have Python. That is enough for a painted hero who can do every move of the move library, without paying for a picture of each move. `tools/pictures/hero.py`, which lies in every new game too, leads you: start with its first command and do what the last line of each answer says (`next: ...`).

**Not proven yet:** all numbers here come from two sample heroes painted by code (a slim one with soft paint, a stout bearded one with ink lines), with the usual faults of picture makers built in. Nobody has run a picture of a real picture maker through it. Look at every `sheet.png` with that in mind.

It needs Python 3.9 or newer with Pillow and numpy (`pip install pillow numpy`), no network. Sections 2 to 5 make the pack, sections 6 and 7 let him move in Godot.

## 1. Which way

| | A. pieces | B. split | C. poses |
|---|---|---|---|
| You have | nothing yet | one picture of the whole hero | a hero that must be drawn pose by pose |
| Pictures to make | 2 (the hero, his pieces) | 0 | one for each pose |
| New move later | no picture | no picture | new pictures |
| He changes from move to move | never | never | a little, it is told |
| You get | a pack | a pack | a sheet for `SprSheet` |
| Take it | **always, if you can**, also when a whole picture is there: `order --have <picture>` | the usual body, arms and legs apart, little cloth | big changes of shape, no side view |

All ways need a hero **seen from the side**. A picture from the front or at an angle can't be cut into a walking hero (B says nothing about this: you must see it).

## 2. Way A, step by step

1. **Order.** `--cloth` names up to three things that wave; `beard`, `plume` and `ears` go on the head. His body comes from words like stout, dwarf or lanky in `--who`, or from `--build` and `--heads`. The answer says how he is understood.
```
python3 tools/pictures/hero.py order --who "a young courier of the salt marsh, white swept hair" \
  --weapon "broad short sword" --cloth "long tail of hair, coat skirt, ochre scarf" --out art/hero
```
   It prints two texts. Give them to your picture maker **word for word**: size, places and ground colour are in them, and the tool counts on them. A hero who wears pink or purple: add `--key green`.
2. **Picture 1**, the whole hero, to `art/hero/raw/ref.png`. Look at it. Go on only if he is seen from the side, faces right and hides no limb. This is the picture the person should like: all that comes later copies it.
3. **Picture 2**, his pieces in 12 places, to `art/hero/raw/pieces.png`, with picture 1 as the reference.
4. **Cut.** `python3 tools/pictures/hero.py cut art/hero/raw/pieces.png --out art/hero`
   The tool takes the ground away, finds which piece is which (also when two changed places), turns slanted ones upright, finds the joints and brings all to one scale. Sizes stay as drawn when he is no usual body; one single piece out of scale is brought back and told. Names, numbers, lines and frames on the picture are taken away and told in brackets. What it can't mend it names, with the words to ask for: "forearm: a hand is on it. Ask: ...".
5. **Look** at `art/hero/raw/sheet.png`: red is the joint that hangs on the body, blue the other end, on the right he is put together. The eye decides, the numbers only help.
6. **Mend.** One bad piece: `order --again shin --why "a foot is on it"`, make that picture, then `cut <picture> --only shin`. One wrong joint: `joint art/hero thigh.from=61,40`; also `hand.size=0.8`, `scarf.hangs=trunk`, `head.eye=70,60`. What you set by hand in `pack.json` stays when a piece is made again. A told problem that is none: `check art/hero --ok coat`, only after you looked at that piece.
7. **Done** when `python3 tools/pictures/hero.py check art/hero` finds nothing and `sheet.png` looks right. Then he moves: §6.

## 3. Way B: a picture that is already there

**First look at the picture. A cape, a beard, long hair over the body, an arm across the trunk or a stout body: don't split it.** Half of him is hidden there and can only be guessed. Take way A with it: `order --who "..." --cloth "..." --have <picture>`, then only his pieces must be made.

Else: the hero stands with arms and legs apart, on a flat ground or already cut out.

1. `hero.py grid <picture> --out art/hero` writes `raw/grid.png`, with numbers on it, and a first guess to `raw/joints.json`. The guess only knows how people are built. It is wrong nearly always.
2. Read the true points off the grid and write them into `joints.json`: **the middle of the joint, not its edge**. `--zoom 600,1000` shows one place large. Do it once more after you moved the points.
3. `hero.py split <picture> --out art/hero`, then look at `sheet.png` as in way A. It tells how much of each piece it had to guess, and sends you to way A when that is too much.

Points 1 % of the height beside the true place still give good limbs. What was hidden (the shoulder side of the trunk, the top of the thigh, the grip) is painted in with the colours beside it: plain cloth, no pattern. Best is a hero with little on the trunk. The far arm and leg are the near ones, darker; `--far` cuts out the real ones.

## 4. Way C: a picture for each pose

1. `hero.py order --pose "sword high over the head, weight on the back foot" --out art/hero` gives the words, with picture 1 as the reference. Name the files after the move: `slash_1_anticipation.png`, `slash_2_strike.png`, `idle.png`.
2. `hero.py poses art/poses --out art/hero`. Without a list it guesses clip and phase from the names and writes `poses.json`. Mend it there:
```json
{"frames": [{"file": "slash_2_strike.png", "clip": "sword_1", "phase": "active", "steps": 4},
            {"file": "duck.png", "clip": "crouch", "phase": "loop", "steps": 8, "height": 0.7}]}
```
   Steps are 1/60 s. `ms` works too. An `atlas.json` of Ghost Code's sprite kit goes in as it is.
3. Look at `raw/poses_look.png`: same size everywhere, feet on the line. `height` puts a crouch right, `lift` a jump, `x` the place between the feet.
4. In the game: `SprSheet.open("res://art/hero/poses")`, then like every sheet (40 §1).

**A real pixel hero:** add `--pixel 72` (48 to 110). You get hard pixels, one palette of at most 24 colours for all frames, a closed dark outline and no lonely pixels. His eye is one dark pixel, found on `idle` and set in the same face in each frame; a frame where it got lost is told: set that pixel by hand. Look at every face. Show the hero only at 1, 2, 3, 4 times his size.

## 5. Faults and answers

| You see | Do |
|---|---|
| A pink rim | the hero wears pink, or the ground was not flat: order again, `--key green` for a pink hero |
| Pieces touch, or two are in one place | make the picture again with the same words, or both pieces alone. Don't cut it by hand |
| A limb is drawn bent | ask for it alone, "straight like a sausage": a bent one bends twice |
| He should be stout and comes out slim, or the other way round | `cut --as-drawn`, or order again with `--build stout` |
| A piece is missing or has a limb too much | `order --again <piece> --why "..."` |
| He faces left | the tool turns single pieces round; a whole picture B: `"faces": "left"` in `joints.json` |
| A hole at the elbow when he bends | the joint lies too near to the end: `joint` moves it into the middle of the round |
| Blurred beside other art | the picture was small: ask for 1500 px or more. Never blow it up |
| The colours of one piece are off | order that piece again; the reference picture must go along |

## 6. Moving the hero in Godot

![The pieces of a pack, the painted hero in four moves, the pixel hero in the same moves](design/arcade/hero-from-pictures.png)

You have a pack: a folder with `pack.json` and one picture for each piece of the hero. The kit `kit/pic` moves it. All 25 moves of kit draw fit every pack, so you draw no frames. Choose one of two ways:

| Your game | Way | What you write |
|---|---|---|
| Painted, 1920x1080, hero of 240 to 400 px | live: the pieces are bent in every step | `PicSkin.wear(hero, "res://art/hero")` |
| Pixel art, 480x270, hero of about 72 px | baked once into a sheet | `SprSkin.wear(hero, SprSheet.open("res://art/hero_px"))` |

**1. Look at the pack.** From the Godot project folder:

```
godot --headless -s kit/pic/tools/hero.gd -- pack=res://art/hero
```

It says "the pack is good", or in one line what is missing. Missing far pieces are taken from the near side. No cloth and no weapon are fine. A cloth with a name it does not know is told in one line too, and hangs behind him. When it bakes a pixel hero and finds no eye on his head, it says that as well.

You may write these words in `pack.json`. All of them can be left out:

| Word | Where | What it does |
|---|---|---|
| `"over": "trunk"` | at a piece | lays it right over that piece: an apron, a sash with a new name, a bracer over `lower` |
| `"over": "behind"` | at a cloth | hangs it behind everything else that hangs, and nothing is told |
| `"eye": [x, y]` | at `head` | says where the eye is, in px of the picture. The pixel hero needs it if his eye is not found |
| `"lines": true` or `false` | at the top | says if he is drawn with dark lines round his pieces. Usually the kit sees it itself |

**2a. The painted hero:**

```gdscript
var hero := ActHero.new()
hero.set_feel(ActFeel.preset("painted"))                 # 240 px; for 300 px: preset("pixel480").scaled(300.0 / 72.0)
world.add_child(hero)
var skin := PicSkin.wear(hero, "res://art/hero")
skin.light(Color("#fff0de"), Color("#8fd8ff"), Vector2(0.85, -0.5))     # colour of the room, rim light, where the rim comes from
FxFeel.wear(hero)
```

Call `light()` again in every new room. This makes him sit in the picture instead of on it.

**2b. The pixel hero:** bake once and again after each change of the pack, then wear the sheet with `ActFeel.preset("pixel480")`.

```
godot --headless -s kit/pic/tools/hero.gd -- pack=res://art/hero out=art/hero_px pixel=72
```

**3. Watch him before you go on.** Don't judge a move from one picture.

```
kit/look/film.sh combo stage=kit/pic pack=res://art/hero          # live, with a foe, moved by the buttons
kit/look/film.sh combo stage=kit/pic px=res://art/hero_px         # the pixel hero in the same room
kit/pic/tools/see.sh res://art/hero sword_1,run                   # single moves, baked
```

Open `film.png` and read the complaints it prints.

### A hero of Comet Kit

[Comet Kit](https://github.com/GhostChatDev/Comet-Kit) (MIT) makes moving heroes from words: `make_hero {"words":"blue knight, gold cape","for":"2d","height":160}`. In a side-action game:

`godot --headless -s tools/studio.gd -- hero knight comet=../knight-hero.json first`

`tools/comet.gd` lays his eight moves out for all 56 clips of the game; idle, walk and strike alone are enough. It finds wind-up and contact in the strike by itself, bends him from the hips for heavy blows, turns him for a sweep, gives all his pictures one small set of colours (24, or 16 when he is small), never mixes two, clears lonely dots, draws a thin line in his own dark colours, and measures where hand, blade and feet are, so the light follows his own weapon. `first`: he plays when the game begins; else he is chosen on the title. In 3D put the GLB (`"for":"godot"` or `"remi-adventure"`) into `art/` and its name into `BODY` in `game/data.gd` of an `adventure` or a `town`; `game/guest.gd` turns, sizes and completes him, and colours on the corners of a mesh are read too.

What is not there is not invented: he has no kicks, so they are blows, and a thrust without a dash is a cut. Tried with a knight, a wizard with a staff and a robot with three moves.

## 7. When he moves and something looks wrong

| You see | Do this |
|---|---|
| A joint sticks out or has a waist | The `from` or `to` of that piece is not in the middle of the joint. Move it in `pack.json`. |
| Elbow or knee ends in a point | The piece ends at the joint. Paint it on past the joint, as far as the limb is wide. |
| He floats or sinks | The foot picture has loose px below the sole. Clean it. |
| The pixel hero has no eye, or it is in the wrong place | Add `"eye": [x, y]` to the head piece. |
| Something hangs behind him and belongs before him, or the other way round | Add `"over": "trunk"` or `"over": "behind"` to that piece. |
| One sees his joints as soft ghosts, or hard round ends on a hero without lines | Add `"lines": true` or `"lines": false` to `pack.json`. |
| The beard hangs from the wrong place | Its `"at"` counts from the neck joint of the head. Move it to the chin. |
| His colours run together at 72 px | Give hair, skin, coat and boots clearly different colours. One stuff gets four tones, and there are eight stuffs at most, the first is his skin. |
| A crowd of painted foes is slow | Live cost 1.2 to 2.5 ms a step for each one, on a busy computer with 4 cores. Keep it for the hero and the boss, and bake the rest with `painted=300 clips=idle,run,...`: only the clips they need, it is slow and the sheet gets big. |

**The kit does these by itself.** If one is missing, look at the pack first.

- Two pieces of a limb share the bend at the joint, so there is no gap. Without dark lines their ends melt into each other. A hero drawn with dark lines keeps the round end of each piece with its line, as in `raw/sheet.png`.
- He is laid in the same order as in `raw/sheet.png`. What you approved there is what moves. Only a raised arm goes behind his head, so his face stays free.
- Nothing sinks into the floor: his toes and knees stay on it, a long or broad weapon turns up, is lifted, and at last points away from the eye. The head of a hammer keeps its shape.
- The far arm and leg are darker and cooler.
- The trunk bends, the neck bends, the wrists lead the weapon.
- Hair, scarf and coat hang in the world. A run, a turn or a stop pulls them along.
- The pose of the contact is there at once and stands still. Only then come freeze, spark and sound (FxFeel).
- In a fast blow the arm grows a little and the weapon leaves its way for one step.
- The pixel hero has one eye for all his pictures, set on whole pixels. His skin is a colour group of its own.
- His face turns to the nearest foe before him.

## 8. What was measured

On the two samples, 1024 px to 2048 px: at most 0.1 % of the edge is still pink. The mean fault of the soft edge is 0.05 of full cover, hair and thin straps 0.06. The edge keeps its colour: 19 of 20 of its pixels are within 16 of 255 beside an ink line, within 25 in soft paint. Joints lie within 1.2 % of the height. A sheet of 2048 px takes about 7 seconds, way B at 1536 px about 9, four poses about 5. Every built-in fault is found, and the good sheets give no false alarm.

`node --test design/source/pictures.test.js` runs its tests, or `python3 -m unittest discover -s tools/pictures/tests`. After a change of the tool, look at the pictures too.

## 9. A painted 3D hero from numbers, with bones

**For a 2D game:** `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb`, then the tool `sprites` makes flat pictures of him: `{"file":"bodies/hero.glb","name":"hero","look":"pixel","view":"side","height":64}`. They lie in `art/hero.png` and `.tres` for an AnimatedSprite2D. The script makes a whole hero without a drawing and without Blender: round shapes, a skin painted flat with the face on it, 20 bones, eight moves. For another hero copy `frog.py` and change shapes, colours and poses.

1. **Separate pieces**, arms a little away from the body: `shapes.py`. Near a joint the skin follows two bones, so it bends softly.
2. **A chain of joints**: the hips carry everything. What he holds hangs on the hand.
3. **The foot first, then the knee**: a pose says where the ball of each foot stands (`toe_l`, `toe_r`); `bones.py` works out hip, knee and ankle. On the ground the foot goes back as evenly as the ground does.
4. **Loose things get four bones** and are not posed at all: `bones.py` lets them come later than the body, blown by the wind of a run, and keeps them out of back and head.
5. **A move is a few key poses**: back slowly, wait, hit in two or three steps, hold, return.

In `adventure` and `town`: `BODY` in `game/data.gd` = `res://art/frog.glb`. A body with a picture for a skin keeps it and is lit in two tones; `STROKES = true` lays brush strokes over the finished picture. As pixels in side-action: photograph it with `tools/painted/shoot.gd`, then `studio hero frog comet=<sheet.json>` (section 6). `tools/pictures/tests/test_painted.py` measures feet, knees and scarf.

Not proven: a real phone. In a pixel run a foot still glides a little, because eight pictures cannot follow sixty steps a second.
