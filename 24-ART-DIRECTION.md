# 24. Art direction: make every picture look like one game

For 2D and 3D games. 03 has the 2D styles, 25 has the 3D styles. This chapter comes before both: it is how you decide what your game looks like, and how you keep it that way for a year.

Outstanding art in a small game is almost never more detail. It is **fewer decisions, kept everywhere**.

## 1. The five decisions

Make them in this order. Each one is a line in `STYLE-LOCK.md`.

| # | Decision | Ask | Example (*Relay Yard*) |
|---|---|---|---|
| 1 | **Feeling** | What does the player feel in a still picture? | Cold outside, one warm thing |
| 2 | **Shape** | Which shape rules the world, which one breaks it? | Triangles and blocks; the lantern is the only round thing |
| 3 | **Light** | Where does it come from, and what does it mean? | Low sun behind; warm light = people |
| 4 | **Colour** | One big colour, one second colour, one small loud one | 70% violet dusk, 25% moss, 5% lantern orange |
| 5 | **Surface** | How is it made: paint, clay, paper, plastic, pixels? | Flat faces, no texture |

Now cover the picture and say the five answers from memory. If you can't, there are too many.

## 2. The squint tests

Do these on every screenshot. They find most problems in ten seconds.

1. **Squint, or shrink to 200 px wide.** Can you still find the hero, the danger and the way out? If not, fix light and dark first, never detail.
2. **Make it grey.** Hero and background must differ in brightness, not only in colour. (This also helps colour-blind players, 15.)
3. **Silhouette.** Fill each character black. You should know who it is and what they are doing.
4. **Flip it left to right.** Mistakes in balance jump out.
5. **Count the loudest spots.** One is a picture. Four is noise.

## 3. Building a picture in depth

| Layer | Brightness | Colour | Detail |
|---|---|---|---|
| Front frame (branches, posts) | darkest | almost none | shape only |
| Play area (hero, enemies, things to use) | strongest contrast | full | most |
| Middle (tower, houses) | middle | half | big shapes |
| Far (hills, sky) | light, close to the fog colour | faded | none |

- **Lead the eye:** a path, a row of trees or a beam of light that points at the goal.
- **Frame it:** something dark at one or both sides.
- **Rule of 70 / 25 / 5:** big calm areas, some medium, a little small detail. Beginners do 33 / 33 / 33 and it looks busy.
- **Three sizes of everything:** one large, two medium, five small rocks. Never five the same.

## 4. The colour script

One small strip of colours per area or story beat, in order. Paint it before any level art: it is one hour of work and decides the mood of the whole game.

```
Beat          big      second   loud     light          feeling
1 Arrival     #4b4a6b  #5f7f45  #ffb45a  low sun        curious
2 The sweeper #3a3f52  #6b6b6b  #d83a3a  grey, flat     watched
3 The choice  #2f2a5a  #8f2f3a  #ffb45a  lamp only      close, quiet
4a Sent       #16203a  #2c4a54  #fff0c4  far light      brave, cold
4b Kept       #6a3c3a  #a5517a  #ffd27a  warm, near     safe, guilty
```
- The saddest beat has the least colour. The loud colour is rarest where it matters most.
- Two areas next to each other never share their big colour.
- The loud colour belongs to **one meaning** (here: people and warmth). Never use it for a wall.

## 5. Characters, before any model or sprite

1. **Ten black silhouettes**, five minutes in total. Pick the one you'd recognise at 32 px.
2. **One shape per person:** the walker is a triangle with a round lamp, Odrun is a square, the fox is a comma.
3. **Three values:** dark, middle, light. The face gets the strongest contrast.
4. **One thing they carry** that says who they are.
5. **Line them up** at the right heights next to a door, on the darkest and the lightest background of the game.
6. Then the sheet (19) for 2D, or the model (26, 28) for 3D.

## 6. From idea to final art

| Step | What you make | Time | Stop if |
|---|---|---|---|
| Mood | 6-10 pictures: light, material, weather. Photos and nature, **never screens of one game** | 1 h | they don't agree with each other |
| Colour script | section 4 | 1 h | two beats feel the same |
| Key picture | **one** finished picture of real play, HUD included | 1-2 days | it fails the squint tests |
| Lock | `STYLE-LOCK.md` with real numbers, from the key picture | 1 h | someone else can't follow it |
| Batch | 5-10 assets at a time, put **into the key picture's scene** | repeat | one of them looks like a guest |

The key picture is the promise. Every later asset is judged next to it, in the game, not on a white page.

## 7. The style lock for 3D

Add this to the 2D lock in 03 Part 2:

```
## 3D
Style (25):            {number and name}
Faces:                 {flat / smooth}, about {n} triangles for the hero
Surface:               {one shared material, colours in the mesh / textures of 512 px}
Light:                 sun {colour, energy, angle}, ambient {colour, energy}
Fog:                   {colour, density}. Far hills end up at the colour {hex}
Lines:                 {none / colour, width px at 1080p}
Screen effects:        {list with numbers}
Camera:                {field of view, height, distance}
One warm thing:        {what gets the loud colour}
Never:                 {pure black, pure white, textures from photos, ...}
```

## 8. Checklist for every art batch

- [ ] Squint, grey, silhouette, flip: all pass, on a screenshot from the game.
- [ ] The loud colour is only on what it means.
- [ ] Sizes are right next to the hero.
- [ ] Nothing has more detail than the hero.
- [ ] It looks right in the darkest and the lightest area.
- [ ] It doesn't look like a certain other game (10). If someone says its name, change the shape or the colours.
- [ ] A person looked at it. Tests can count triangles; only eyes can see.

## 9. A lit room by code

For a pixel game the kit `proof/arcade/kit/stage` paints a whole room from data and lights it while you play: no picture from outside, no screen needed.

![The same hall with its moon at two places, and the same wood with its sun at two places](design/arcade/lit-rooms.png)

**The trick:** the picture holds no colours but steps of one ramp, dark to light. Light only adds a step or takes one away, so a shader can move it, and no colour appears that you did not choose.

```
godot --headless -s kit/stage/tools/stage.gd -- place=res://game/hall.gd look=hall.png x=200 swing=0.5 big=3     see it
godot --headless -s kit/stage/tools/stage.gd -- place=res://game/hall.gd out=res://art/hall                       bake it, then --import
var room := StgRoom.open("res://art/hall");  view.world.add_child(room);  room.light_on(hero)
room.light.swing = 0.6    room.light.power = 1.0    room.answer(place, 1.0)
```

- **Start from an example:** `kit/stage/places/wood.gd` (grown things) or `games/held_moon/hall.gd` (stone). The words of a stroke stand at the top of `stg_strokes.gd`, those of a place in `stg_bake.gd`.
- **Paint in this order:** far view, one light, big shapes one step apart, holes, then the edges that look at the light. Joints, leaves and windows last, in groups, and only where the eye should go.
- **Depth is contrast:** far layers use the two or three brightest steps, the layer behind the heroes the dark ones. A layer may have few steps, never a blur. The wood: sky 5, far trunks 4, middle ones 3, near ones 2.
- **The light is what the eye finds first:** two steps brighter than the sky round it and the only warm thing. Let far crowns, roofs or mist cut the lower edge of its glow.
- **Glow goes along with the light one sees.** A wall says `"still": true`: the light on it then keeps its place while the camera moves.
- **What hangs answers blows:** lamps, bells, vines, torn cloth (`stg_hang.gd`). Nothing near may cover what the player must read.
- **Calm behind the fight.** Where blows fall, the wall is one or two tones. The loud second ramp belongs to the light and to life.
- **Each thing has a side for the light:** pillars, arches and trunks shine on the other edge when it has gone over them.
- **Judge it moving:** `kit/stage/tools/film.gd` (needs a screen) shows a pan, a swing or a blow as one sheet of pictures.

The hall is 2400 px wide, eight layers, 50 KB. Not proven: pictures of 540 lines and more, and phones.

## Ready prompt (step 7, before the first real art)

```
Build it: the art direction for {GAME}. No final art yet.
Read 24, 03 (2D) or 25 (3D), WORLD.md and GAME-BRIEF.md.
1. Give me 3 directions. For each: the five decisions of 24 section 1, one style from 03 or 25, and why it fits the theme. I pick one. Stop and wait.
2. Write the colour script, one line per story beat.
3. Make ONE key picture of real play in that style, HUD included. Show it and answer the five squint tests honestly.
4. After my yes, fill STYLE-LOCK.md with the real numbers from that picture.
```
