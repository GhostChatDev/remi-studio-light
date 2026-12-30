# 40. Baked sprites and retro sound: a pixel art game without files from others

Look like 1995, made by code, and it can be made again tomorrow. Two kits: `proof/arcade/kit/sprite` turns 3D bodies into pixel sheets, `kit/sound` makes effects and tunes. *Lantern Row*, *Brass and Boots*, *Emberline* and *Lowcandle House* use them.

![Lantern Row: fighters and crowd from one tool, the fighters about 110 px high](design/arcade/street-quarry.png)

## 1. Why bake

Hand-drawn fighters need hundreds of pictures each. If the timing of a kick changes, they are drawn again. Here the kick is a clip on a 3D body (33). The tool takes the pictures. New timing = run the tool again.

It happens inside Godot: `SprBake` needs a screen (`xvfb-run` is enough), no Blender. The finished PNG is in the repo; the game never bakes.

## 2. What the tool does, in order

1. A flat camera looks at the body, 28 degrees turned and 6 down. Each frame is taken twice: once in plain colours, once as shape and distance. Four small pixels for each finished one.
2. **One pixel, one vote.** The most common colour wins. Small things (eyes, buckle) count 2.2 times, or they vanish.
3. **One palette for the whole sheet,** decided before the first frame. Else the colours flicker.
4. **Light in steps,** always from above. No smooth shading.
5. A line inside where an arm lies in front of the body.
6. Lonely pixels go away.
7. A dark line around it, in the body's own dark colour, not black.

| | Small hero, 26-64 px | Fighter, about 110 px |
|---|---|---|
| Shades | 3 | 4 |
| Colours | 16 | up to 32 |
| Shadow of an arm on the body | none | 3 px |
| Loose specks removed under | 7 px | 20 px |
| Frames | a few per clip | 528 to 618 |

With small settings a big fighter looks like a small one blown up. That was the biggest step in *Lantern Row*.

## 3. Frames come from the rules

Number of frames = startup / 1.6 (3 to 12), active / 2 (2 to 5), recovery / 2.6 (4 to 10), and the first active step has its own picture. No list by hand. All pictures of *Lantern Row*, with stages, portraits and crowd, are 4.0 MB.

- **Fast things need more pictures, not fewer.** At first it was startup / 2 and recovery / 3, about 430 frames for a fighter. Swings and falls jumped. Then each clip got more pictures (a throw 20 instead of 12). At last the bake measured its own frames and added more only where much of the body moves; so the frames of a sheet may lie unevenly in time. Together 1.3 MB more.
- **With only 2 or 3 pictures, take them where the poses are, not at even places.** At first the two pictures of a startup were its start and its end: the stance, and already the blow. The wind-up in between was in no picture, in 52 of 64 blows of two games. Now the body says where its poses are (`RigPlaces`): startup = the wind-up at its widest, then the way to the blow; active = the contact first, then the way through; recovery = the way back. `test_baked_poses` finds pictures that stand twice and wind-ups that show the hit.
- **A blade that goes round the body hides at its key poses.** Seen from the side, the wind-up of a flat cut is behind the back and the next picture already lies in the foe. Look at a strip of 12 places and choose by eye (`RigPlaces.BY_EYE`).
- **The streak comes from the same bake as the pictures.** Placed by hand it fitted the pictures of last month: after a new bake 0 to 26 % of it lay on the way of the blade. Now the bake writes the way of the tip into the JSON (`"ways"`) and `SprSmear` draws along it: from the contact on, never before, with the blade free beside it. A cut seen from its edge and a stab get a thin lens. `test_smears` holds it: at least half of the streak lies where the blade passed, and what is seen ends where the box that hits ends.
- **The hand that strikes must be the hand that holds.** The low punch of the kit is one of the left hand; with a sword in the right one the fist hit and the sword stayed at home.
- **Hands must stand out from the body.** Pale wraps, dark shirt front. A fist in front of a chest of the same colour is a blow nobody sees.

- **Equal pictures are stored once.** Every sheet is a PNG and a JSON: where, how big, and where the feet are.
- **Never move sprites by half pixels.** The whole game is drawn small (320 x 180, 480 x 270) and blown up by whole numbers. In a painted HD picture it is the other way round: there whole pixels make slow things tremble. `ActPixelView.new(size)` knows both (36 §6).
- **Hero lighter than the wall.** Measure it: see 37 section 6.
- Second player: the same sheet, another palette, by a shader with at most 32 colours. A bug here made each second player too dark; only a picture showed it.

## 4. Palettes, tiles, backgrounds

14 palettes of 16 colours with names like *harbour* or *frost*. Light and dark steps are searched in a colour space that fits the eye (Oklab), so a yellow gets an orange shadow and not a grey one.

Six places (ruins, jungle, castle, desert, factory, harbour) are painted by code in layers that move at different speeds, with ground tiles in the same colours. Draw four quarters of a tile and the kit makes all 16 edges.

For a deep fighting stage, floor rows slide at different speeds: 0.70 at the back, 1.00 at the feet, 1.2 in front. People at the back: at most 80 px high, 60 % of the colour strength. Else you look at them.

## 5. Sound by maths

A voice is a wave (pulse, triangle, saw, sine, noise, 4-bit wave) with a pitch that falls, a loudness that fades and a filter. An effect is two to five voices. 22 are ready: hits, guard, jump, dash, coin, door, warning ...

**A blow has three parts:** a deep thump (weight), a crack in the first 30 thousandths of a second (contact), a tail of noise (room). Heavy blow: the thump starts at 170 Hz and falls to 44.

```
"hit_light": thump 420 -> 190 Hz, 0.09 s  +  crack of noise, 0.03 s  +  noise that gets duller, 0.14 s
```

| Loudness wanted | Value |
|---|---|
| step | 0.07 |
| menu | 0.10 |
| light, middle, heavy hit | 0.22, 0.28, 0.36 |
| last blow | 0.38 |

The kit measures the loudness of the finished sound and brings it there, lows count less, like the ear. So nothing is suddenly too loud.

- `SndBox.play("hit_heavy", position)` is all a game needs. 16 at once; the oldest gives way.
- Pitch differs by 6 % each time, or ten hits sound like a machine gun.
- It counts what was asked for, even without a loudspeaker. So a test can say: "this kick made its sound".

## 6. Tunes as text

```
bpm 106
A p1 @soft o5 l8 | e4 g4 >c4. <b | b4 g4 d4 g4 |
A w  @tuba o2 l4 | c g >c< g | <b >g< b >d |
A d  l4 | k r k r | k r k k8 k8 |
play A B
```

Five channels like an old console: two pulses, one bass wave, one noise, one of drums. Notes are letters; every bar is counted, and a bar that isn't full is an error with its place. Eight tunes are in the kit, the games add their own.

Rendering takes about 1 s for a tune here and an estimated 5 s on a phone, so the finished loops lie in the repo: 0.7 MB each, 8 bits, 22,050 Hz. The end runs into the start, echo too.

A tune in text can be read in a review, moved by two half notes, played faster for the last round.

## 7. Drawn pixel heroes by data

The third way beside baking a 3D body and drawing by hand: `proof/arcade/kit/draw` paints flat parts like a pixel artist (one lamp, five tones, a seam where parts meet, a dark line round everything), and code makes the pictures in between.

![The same moves on two bodies: run, first blow, drop point, launcher and last blow of the winder and of the anchor smith; below, the stone porter with moves of its own](design/arcade/drawn-heroes.png)

- **One line dresses anybody**, hero or foe: `SprSkin.wear(hero, SprSheet.open("res://art/hero"))`. It shows body and "over" picture, turns with him, and answers `look_points()`, `look_body()`, `look_over()` for feel and viewer.
- **A body is data, a move is data, and neither knows the other.** Hips count in leg lengths, hands in arm lengths. So the same moves fit a slim swordswoman and a broad smith with an anchor. Copy a file in `kit/draw/bodies` for your own hero; read the guide at the top of `drw_moves.gd` for your own move.
- **The library has a hero's whole life:** idle, run, start, turn, skid, crouch, jump, apex, fall, wall_slide, land, land_hard, dash, dash_end, hurt, ko, and nine blows (`sword_1` to `sword_3`, `sword_up`, `sword_air`, `sword_air_2`, `sword_air_3`, `sword_down`, `sword_final`). A foe brings idle, walk_f, hit_mid, launched, knockdown, dizzy, ko and one clip for each pattern (`strike` asks for `hook`).
- **A clip that is not there gives a warning** and stands in `sheet.missing`; the first clip of the sheet is shown instead. So bake idle first, and let a test ask that `missing` is empty.
- **Draw the poses that count, not the pictures.** By itself the kit makes arcs, hips that sink, a head that comes late, holds that drift, tails and coats that follow, and feet that stand. More pictures come only where much moves, and the contact has its own.
- **Moves join.** A clip may begin with a pose out of another (`"run@0.4"`), so that starting, turning and stopping have no jump.
- **The wind-up decides.** Against the way of the blow, with the whole body, reached early and held. The picture before the contact must not show the blow yet.
- **A small face needs one place.** Tilted by a few degrees, eyes of three pixels fall apart. `"head_still"` in the body keeps the head at one angle, the same pixels in every picture, until he really falls. Paint the eyes after the hair, as a group of their own, or the fringe swallows them; a round chin of five pixels looks young, a pointed one looks cut. Example: `starters/side-action/game/hero_body.gd`.
- **Judge the black shape first:** `draw.gd ... look=look.png` puts it under every picture. If hood, tail and blade are one lump, no colour helps.
- **Look at it moving:** `kit/draw/tools/see.sh sword_1 drw_winder` films it, with a strip, the paths and the faults it can measure.
- **Bake the whole library when you build, not at the first start:** `godot --headless -s kit/draw/tools/draw.gd -- body=... out=...`. The winder with 25 moves became 397 pictures (0.8 MB) in 55 s, on 4 cores that others were using too. `DrwBake.open(...)` bakes at the first start and keeps the sheet: good for trying a few clips, too slow for a player. No screen needed.
- The sheet also knows where hand, tip, head and feet are in each picture (`SprSheet.points`), and how far one round of running goes (`strides`), so that feet stand on the floor.

Which way? A 3D body for many fighters with many moves; drawn by data for a few figures that must look painted.

## 8. A blow in layers: one line for a hero

```
SndLayers.listen(hero)                          # hears hero.moved(what, how): step, jump, land, dash, wind, swing, hit ...
SndLayers.listen(foe, {"as": "foe", "size": 1.4})     # what it is made of stands in its data: "material": "metal"
```

- **Grounds** (`hero.stands_on`): stone, wood, metal, wet, earth, grass, sand, snow, water. **Materials** of a foe: stone, wood, metal, cloth, glass, magic. The dust and the pieces of the feel kit go by the same words. Iron, brass, dirt, ice and the like mean one of them; an unknown word sounds like stone and is told once.

Each event is a line of layers in `SndLayers.TABLE`; a style may replace any of them: `{"hit_4": "crack_4 | body_4 | on_magic_2 +3 | tail_4"}`.

| Weight of the blow | Loudness | Share under 150 Hz | Length |
|---|---|---|---|
| 1 quick | 0.19 | 0.00 | 0.12 s |
| 2 middle | 0.25 | 0.18 | 0.16 s |
| 3 heavy | 0.30 | 0.43 | 0.38 s |
| 4 the last one | 0.38 | 0.51 | 0.55 s |

- **Crack, body, material, tail.** The body starts 2 to 5 ms after the crack: contact first, then weight.
- **The blade comes before the blow.** It is loudest two steps before the touch, then it makes room.
- **Never the same twice.** Each part has 2 to 4 brothers; pitch and loudness move a little.
- **At most three blows at once.** The heaviest wins, the others go 6 dB down.
- **Heard where it is seen.** A game in a `SubViewport` with its own camera puts it into the group `game_picture`; `ActPixelView` does it. Without that a hero 2,400 px into the room was silent.
- You can't hear? `godot --headless -s kit/sound/tools/hear.gd -- hit weight=1,2,3,4 out=/tmp/hear` prints attack, length, low and high, and draws the sound.

## 9. Music that reacts

```
SndBand.start("held_moon")     # one tune in 8 layers that run in step
SndBand.listen(hero)           # its blows play a phrase, note by note, and heat the music up
SndBand.finale()               # the signature blow: all stops, a bell and one full chord; back on a bar line, at least 2 s later, in another mood
```

- **Heat 0 to 1.** Calm: clock, low organ, plucked wire. Then bass (0.30), drums (0.45), a high part (0.70). Layers come and go on the bar line, never between.
- **Every blow is right.** The n-th blow plays the n-th note, moved to the nearest one that fits the running chord, always higher than the last.
- **Room for the blow.** Weight 3 and 4 turn the music down by 4 and 8 dB for a moment.
- A band tune is one page of text with `layer`, `phrase`, `sting` and `shot` lines (`kit/sound/bands/held_moon.txt`). `make_sounds.gd` bakes it: 64 s are 3.3 MB and load in 25 ms.

**What makes a tune one can hum** (counted by `test_tune.gd`):

1. A motif of 3 to 7 notes with one wide leap, and a rest on its top note. Here D F E, then up to C; B flat hangs, A lets go.
2. Say it again, but further: the tops are C, D, E. Then answer with the same shape upside down.
3. Strong beats lean on a note outside of the chord and let go. Long notes are inside.
4. One surprise: bar 13 of 32 lands on a chord the key doesn't have.
5. The middle part has another rhythm. No shape more than three times in a row.
6. The highest note comes once, near the end.

## Not proven

**Nobody has heard the sounds.** Length, loudness, pitch and clean loops are measured; if it's beautiful, ears must say. That goes for the tune of section 8 too: `hear_band.gd` writes it down as WAV files for them. The pictures were looked at one by one, by a machine and not by an artist.

## Ready prompt (steps 7 and 9)

```
Build it: the hero sheet and the first ten sounds for {GAME}.
Read 40, 03 and STYLE-LOCK.md. Copy proof/arcade/kit/sprite, kit/rig, kit/sound.
1. A look as data; a job file with {HEIGHT} px, the clips {LIST}, frames from the timing in the data.
2. Bake with kit/sprite/tools/bake.gd. Look at the sheet at 4 times its size and write down three things that are wrong. Repair them. Again.
3. Hero in front of our darkest and lightest wall: print the share of pixels that are clearly lighter.
4. Ten effects as voices, one tune of 16 bars as text. Tell me the lengths and loudness, and say that you could not hear them.
```
