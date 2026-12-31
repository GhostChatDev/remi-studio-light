# 47. Paint, 3D and pixels: one figure, three looks

The painted figures of the kit `paint` are true 3D bodies with paint on them. So one figure can be a moving painting, a 3D file for any program, or a pixel hero. This chapter is the formula for each way, and the two tools that do it.

![Left painted, then 96 and 48 px high; below the same two as 3D files with bones](design/arcade/paint-to-3d-and-pixel.webp)

## 1. The secret of the painted look

**3D body + painted skin + bones + light in two tones + dark line + brush strokes on top = a painting that moves.**

| Layer | What it does | Where |
|---|---|---|
| Body | round, simple shapes; hair and cloth as pieces of their own | `figure.txt` -> `tools/pictures/pnt_make.py` |
| Skin | the unfolded body, painted flat: colour, strokes, soft shade | `paint.webp` |
| Bones | about 70 to 120; scarf, coat and hair have chains of their own (section 5) | `figure.json`, `PntSolve`, `PntCloth` |
| Light | a warm side and a cool side, the border between them breaks on the strokes | `pnt_skin.gdshader` |
| Face | drawn at the last moment with few clear lines, so it can be read when small | `drawn_face` in the same shader |
| Line, rim, brush | laid over the finished picture | `pnt_line`, `pnt_show` |

## 2. Paint to 3D: a file with bones and moves

```
cd proof/arcade
xvfb-run godot --rendering-driver opengl3 --fixed-fps 60 -s res://kit/paint/tools/figure_glb.gd -- figure=res://kit/paint/cast/kesra out=/tmp/kesra.glb
```
Words: `clips=idle,walk,run,talk`, `plays=win,staff` (acts, once), `tall=1.0` (metres). It opens in Blender, Godot and other 3D programs. It takes about half a minute.

What the tool does, in order:
1. **Skeleton:** the bones become a true tree, at rest as the figure was modelled.
2. **Skin and paint** go along as they are. The marks that only our light reads (point colours, second places) stay out: another program takes them for colours and the figure turns odd.
3. **The face is baked.** Whatever is drawn at the last moment is missing in a file, and a person has no eyes. The tool lets the shader draw the face onto the unfolded skin.
4. **Moves are filmed as bones:** 30 keys a second. For a loop it looks for the two moments that are most alike, and the last 6 keys go over into the first.
5. The flat plate under the chin, which our light takes for a shadow, stays out: in true light it is a bar before the throat.

What gets lost: the brush strokes, the black line and the light in two tones are not in the file. In a 3D game give it a toon material and a line of its own (25, 27).

## 3. Paint to pixels

Two ways:
- **Many frames for a game:** bake from the body, `kit/sprite` (40 §1-4). It knows the shape and the distance, not only the picture.
- **A few pictures, or a quick look:** `tools/pictures/paint_to_pixel.py`, from any painted picture with a see-through ground.

```
python3 tools/pictures/paint_to_pixel.py out.png idle.png run_1.png run_2.png --tall 96 --colours 24
```

The formula:
1. **Size first.** 48 px high looks old, 96 shows a face. All pictures in the scale of the first one.
2. **One palette for all pictures**, 12 colours for small, 24 for large. Else the colours flicker. Measured in Oklab, where a wrong colour counts 1.9 times a wrong lightness.
3. **One pixel, one vote:** it takes the colour that covers most of its place. Never mix, that is blur.
4. **Rare colours count more** (count to the power of -0.22), or eyes and buckles vanish.
5. **Lonely specks go.**
6. **A line round it** in the colour beside it, very dark, not black.
7. **Blow up only by whole numbers:** 2, 3, 4 times.

Under about 60 px a small face is lost all the same: set its eyes by hand, two or three px each.

## 4. Which look for which game

| You want | Take |
|---|---|
| A storybook that moves | the painted figure as it is (`PntSkin.wear`) |
| A 3D game, a film, a picture from any side | section 2 |
| An arcade game of the 1990s | 40 §1-4, a first look with section 3 |
| A figure for a 3D printer | section 2, then make scarf, hair and fingers thicker: too thin as they are. Not tried |

## 5. The formula of the bones, in plain words

Think of a puppet inside the body.

1. **The bones hang on each other like a family.** The hips are the parent of all: hips -> belly -> chest -> neck -> head, and chest -> upper arm -> lower arm -> hand. A parent moves, and all its children go along.
2. **The skin is glued to the bones.** Each point of it knows whose it is, up to four bones, together always 100 %. A point at the elbow is half the upper arm's and half the lower arm's: so it bends softly.
3. **Only the bones move, the skin follows:**
   `new place of a point = where bone A would take it x share of A + where bone B would take it x share of B + ...`
   Elbow: `upper arm x 0.5 + lower arm x 0.5`.
4. **What hangs loose is a chain of small bones.** Each follows the one before it a moment later: scarf, coat, hair, tail.
5. **A move is a list of poses.** 30 times a second it says how each bone is turned. The end flows into the beginning, so a walk never stops.

| Your figure | Bones |
|---|---|
| simple body | about 20 |
| each finger | 2 |
| scarf, tail, plait | 4 to 8 in a chain |
| Remi, with fingers, eyelids, scarf | 68 |
| Nerin, with coat, cape and long hair | 118 |

**Usual faults:** an elbow that folds like paper (its points belong to one bone only: share them), a hand that stays behind (it hangs on the wrong parent), cloth that goes through the leg (the chain needs more bones, or to be pushed out: `PntCloth`).

## Not proven

- The 3D files were opened again in Godot only, three figures, their moves looked at as pictures. Not in Blender, not in another engine.
- Up close hair and fur look rough: the brush hides that in the painted game.
- Moods are not in the file: one calm face.
- The pixel tool was tried on two figures.

## Ready prompt

```
Take my painted figure {FOLDER} and give me {a 3D file | pixels, {HEIGHT} px high}.
Read 47. Run the tool of section 2 or 3. Open the result again and LOOK at it: from four sides and in each move for 3D, at 6 times its size for pixels.
Write down three things that are wrong, mend them, look again. Tell me what is lost compared with the painting.
```
