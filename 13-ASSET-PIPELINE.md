# Asset pipeline

How art, sound and fonts get from a picture tool into the game, clean and tidy, so the 200th file is as easy to find and fix as the first. The look itself (styles, palettes, prompts, the style lock) is in 03; licences are in 10; sound design is in 05. This chapter is the plumbing.

**Three rules:**
1. Every file has **one place, one name, one licence line**. A file without a CREDITS.md line never goes into a build.
2. **File names never change** once a scene uses them. New versions replace the file; git keeps the old one; the batch is written in ART-LOG.md (section 7).
3. **Code checks what code can check:** names, sizes, leftover key color, palette colors, credits. You check the look.

---

## 1. Folder layout

08 section 1 has the top folders. Inside them:
```
art/
  ref/          hero_sheet.png  palette.hex  palette.png  palette.gpl  tiles_ref.png
  hero/         pell_sheet.png  (or pell_run_01.png ... frames)
  enemies/      beetle/  gull/
  tiles/        w1_forest/  w2_docks/
  bg/           w1_forest/  (far, mid, near layers)
  ui/           frames/  icons/  glyphs/
  fx/
  prompts.md    (every picture prompt, 10 section 2)
  ART-LOG.md    (art batches, section 7)
audio/
  sfx/          player/  enemies/  ui/  world/
  music/
  amb/
fonts/          pixel_font.ttf  LICENSE_pixel_font.txt
source/         (with an empty .gdignore file inside)
  art/          big AI originals, .aseprite / .kra / .psd / .blend files
  audio/        project files, long recordings
```
- **`source/` has an empty `.gdignore` file:** Godot never imports or exports what is inside. Big originals stay safe in git without bloating the game.
- Keep each source file under about 10 MB. Bigger ones (long videos, huge layered files) go in a cloud folder, with a link in ART-LOG.md.
- Store art (capsules, trailer) lives in `store/` with its own `.gdignore` (16).

---

## 2. File naming rules

All names lower_snake_case, English words, no spaces, no version numbers (08 section 1).

| Kind | Pattern | Example |
|---|---|---|
| Sprite frames | `{who}_{action}_{frame}.png`, frames 01, 02... | `pell_run_03.png` (the STYLE-LOCK pattern in 03) |
| Sprite sheet | `{who}_sheet.png` or `{who}_{action}_sheet.png` | `beetle_walk_sheet.png` |
| Tiles | `{area}_tiles.png` | `w1_forest_tiles.png` |
| Background layers | `{area}_{layer}.png` | `w1_forest_far.png` |
| UI | `ui_{what}_{state}.png` | `ui_button_pressed.png` |
| Effects | `fx_{what}_sheet.png` | `fx_dust_sheet.png` |
| Sound effects | `sfx_{who}_{action}_{variant}.wav` | `sfx_pell_jump_02.wav` |
| Music | `mus_{place}_{mood}.ogg` | `mus_w1_calm.ogg` |
| Ambience | `amb_{place}.ogg` | `amb_docks_night.ogg` |
| Fonts | `{name}.ttf` + `LICENSE_{name}.txt` | `round_pixel.ttf` |

**Test:** a headless check walks `art/`, `audio/`, `fonts/` and fails on upper case, spaces, or a name that does not fit the table.

---

## 3. Sprite sheets and atlases

**A sprite sheet** is many frames in one picture, on a grid.
- Every cell the **same size**. One animation per row (or one strip per animation).
- The feet on the **same pixel row** in every cell, the body centered: otherwise the character jumps around when the frames play.
- An empty border in each cell: 1-2 px for pixel art, 2-4 px for HD (Linear filtering can bleed in the next frame's colors).
- In Godot: a Sprite2D with `hframes` and `vframes` set, animated by changing `frame`; or the SpriteFrames editor, which can split a sheet into frames by grid.

**An atlas** packs many small different pictures (icons, props, pickups) into one picture. Fewer separate textures usually means faster drawing, mostly on phones and the Web. Use an AtlasTexture (a region of the atlas) for each piece. A TileSet is already an atlas.

Keep every sheet and atlas at most **2048 x 2048** (section 9).

---

## 4. Import settings: pixel art vs HD

In Godot 4 the **filter is not an import setting**: it comes from the project default (Project Settings > Rendering > Textures > Canvas Textures > Default Texture Filter) and can be changed per node (`texture_filter`). 03 part 1 sets the project side. The import side, per picture, in the Import dock:

| Setting | Pixel art | HD art |
|---|---|---|
| Default texture filter (project) | Nearest | Linear (Linear Mipmap if mipmaps are on) |
| Compress > Mode | Lossless | Lossless (VRAM Compressed only for very large pictures on phones; check the look) |
| Mipmaps > Generate | off | off; on only for art shown at less than half its size (zoomed-out views, far layers) |
| Process > Fix Alpha Border | on (does no harm) | on (stops dark edges around cut-out sprites) |
| Snap 2D transforms (project, Rendering > 2D) | on | off |

- Set the options on one picture, then use the Import dock's **Preset** menu to make them the default for new pictures. To fix many at once: select them in the FileSystem dock, change the options, press **Reimport**.
- Commit the `.import` files (08 section 1): they hold these settings.
- **Fonts:** a pixel font gets antialiasing off and hinting off in its import options, and is used only at whole multiples of its size (12 section 3).
- **Sound:** `.wav` for short effects, `.ogg` for music and ambience, loop set in the import options for music and ambience (05).

---

## 5. AnimatedSprite2D or AnimationPlayer?

| | AnimatedSprite2D (with SpriteFrames) | AnimationPlayer |
|---|---|---|
| Best for | simple loops: idle, walk, pickups, effects, props | the hero, bosses, attacks; anything that must line up with hitboxes, sounds or movement; cut-out rigs |
| Timing | frames per second per animation, plus a longer duration per frame if needed | exact times on a timeline, many properties at once |
| Hitbox sync | needs code on the `frame_changed` signal | a track turns the hitbox on in exactly the active frames (04 section 6) |
| Setup | fast: drop frames in, press play | more steps, more control |

**House rule:** the hero and bosses use an **AnimationPlayer** that changes a Sprite2D's `frame` and, on the same timeline, the hitbox, the sound and any small movement. Simple enemies, effects and props use **AnimatedSprite2D**. Pick one per character, not both.

---

## 6. Cutting out #ff00ff keys

03 ("Backgrounds for cutting out") says how to ask for a clean key background. Then:
1. **Pixel art:** shrink to the real size with nearest-neighbor first (03 part 1). Then only exact `#ff00ff` becomes transparent. Any pixel that is "almost magenta" is a mistake: snap it to the palette by hand or by script.
2. **HD art:** pixels very close to `#ff00ff` become transparent; edge pixels a little further away become half transparent, and their pink tint is taken out. Then check the edges at 400% zoom (03).
3. **Tool:** a hero from one painted picture: `python3 tools/pictures/hero.py --help` leads you (43). Else the sprite kit when offered (key, align, pack, drift check). If not, a small Python (Pillow) or GDScript tool in `tools/` (never exported). Ghost Code says which one it used.
4. **Test, on every PNG in `art/`:** no visible pixel is still magenta-ish.
```gdscript
# in tests/test_art.gd
func key_pixels_left(path: String) -> int:
	var img := (load(path) as Texture2D).get_image()
	if img.is_compressed():
		img.decompress()
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.1 and c.r > 0.8 and c.g < 0.3 and c.b > 0.8:
				n += 1
	return n        # must be 0
```
Art that really has bright pink or purple in it uses the green `#00ff00` key (03), and the test checks for green in those folders instead.

---

## 7. STYLE-LOCK, the palette file and art batches

**STYLE-LOCK.md** (03 part 2) is the rule book for every picture. Two more files keep it honest:

**The palette file.** One master list, three formats, all in `art/ref/`:
| File | What | Used by |
|---|---|---|
| `palette.hex` | one hex color per line, no `#` (the master) | tests, scripts |
| `palette.png` | one 8x8 square per color, in a row | picture tools, the eye |
| `palette.gpl` | the same colors as a GIMP palette (plain text) | most pixel editors can load it |

- **Test (pixel art):** every visible pixel of every PNG in `art/` (not `art/ref/`) is a color from `palette.hex`. One stray color fails the test and names the file.
- **HD art:** no exact test; Ghost Code compares 5 spots per picture to the palette and says how far off they are (03 part 5).
- **Changing the palette:** write the change in STYLE-LOCK.md as a new palette version ("Palette v2: 2 water blues added"), update all three files, re-run the test on all art.

**Art batches.** Art comes in batches of 5-20 pictures of one kind (one enemy's animations, one tile set). Each batch gets a line in `art/ART-LOG.md`:
```
| Batch | Date       | What                            | Prompt prefix | Palette | Tool (plan)        | Status   |
| B04   | 2027-01-12 | beetle walk 6, hurt 2, death 6  | v2            | v1      | make_image (paid)  | approved |
| B05   | 2027-01-14 | w1 tiles redo (edges too soft)  | v2            | v1      | make_image (paid)  | redo     |
```
- The commit message names the batch (`art: batch B04, beetle animations`), so git history finds any version.
- "Prompt prefix v2" means the exact prefix in STYLE-LOCK.md at that version. Changing the prefix is a new version, written in STYLE-LOCK.md.
- A batch is approved only after the checks in 03 part 5, on a real screen, by you.

---

## 8. Licence notes per asset (CREDITS.md)

10 sections 2-4 say which licences are OK. CREDITS.md records what we used, one row per file group:
```
## Art
| Files               | Made by / source                       | Licence or terms                         | Link          | Credit line              |
| art/hero/*          | make_image ({tool}, {plan}), cleaned   | ours; tool terms allow commercial use    | {terms page}  | -                        |
| art/ui/glyphs/*     | {pack} by {author}                     | CC0                                      | {pack page}   | "Input icons by {author}"|
## Sound   ## Music   ## Fonts   ## Code and plugins (Godot: MIT, GodotSteam: MIT)
```
- Write the date you read the terms: tools change their terms.
- **Test:** every folder under `art/`, `audio/` and `fonts/` is covered by a row; every font has its `LICENSE_` file next to it.
- The credits screen (12 section 6) is made from this file.

---

## 9. PNG size budgets

A picture's memory in the game is about **width x height x 4 bytes**, whatever its file size on disk.

| Asset | Max size in pixels | Memory when loaded |
|---|---|---|
| Pixel hero sheet (all animations) | 512 x 512 | 1 MB |
| Pixel tile set | 256 x 256 to 512 x 512 | 0.25-1 MB |
| Pixel background layer | 640 x 180 to 1280 x 360 | 0.5-1.8 MB |
| HD character frame | 512 x 512 | 1 MB each |
| HD sheet or atlas | 2048 x 2048 | 16 MB |
| HD background layer | 1920 x 1080 to 3840 x 1080 | 8-17 MB |
| UI icon | 16 px (pixel) / 64-128 px (HD) | tiny |

- **2048 x 2048** is the safe largest picture everywhere, including the Web build. Bigger works on most PCs and newer phones; don't count on it.
- Whole-game download budgets are in 08 (Web under about 30-50 MB, phones under about 150-200 MB). HD backgrounds are usually the biggest part: reuse layers between levels, tint them instead of redrawing.
- A lossless PNG optimizer (for example `oxipng`) shrinks files with no change to the picture. Run it on each batch.
- **Test:** list every PNG over its row's size. Ghost Code reports the total art size per folder in the step's report.

---

## 10. Asset checklist (every batch)
- [ ] In the right folder, named by the table in section 2.
- [ ] Cut out: no key pixels left (test), edges checked at 400%.
- [ ] Pixel art: only palette colors (test). HD: 5 spots checked against the palette.
- [ ] Import settings right for the style (section 4); `.import` files committed.
- [ ] Under the size budget (section 9).
- [ ] A line in ART-LOG.md and a row in CREDITS.md; the prompts saved in `art/prompts.md`.
- [ ] Originals in `source/`, not in `art/`.
- [ ] Looked at next to the hero on a real screen, by you (03 part 5).

---

## Ready prompt (step 7, pipeline part: one session before the step 7 prompt in 07)
```
Build it: step 7, pipeline part, for {GAME}. Read 13 and 03 part 2. No new art yet: the pipeline only.
- Make the folders from 13 section 1, with source/ and store/ holding an empty .gdignore.
- If STYLE-LOCK.md does not exist yet, write it first (03 part 2, step 7 item 1 in 07) with my style {STYLE}.
- art/ref/palette.hex, palette.png and palette.gpl from STYLE-LOCK.md's palette; art/ART-LOG.md with the table header; CREDITS.md with the sections from 13 section 8.
- Import defaults for {pixel / HD} art (13 section 4); say which settings you could set by file and which I must click in the editor.
- tests/test_art.gd: names follow 13 section 2; no key pixels left; pixel art uses only palette colors; every PNG is under its size budget; every art, audio and font folder has a CREDITS.md row.
- Run the tests on the art we have now and list what fails, without fixing the art in this step.
Then step 7 (07) makes the first real art through this pipeline.
```
