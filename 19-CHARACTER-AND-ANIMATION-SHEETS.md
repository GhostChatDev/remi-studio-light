# 19. Character and animation sheets

How to plan a cast of characters, lay them out on one sheet, size them for your style, count and time their frames, and get the sheets into Godot 4.4. The 12 animation principles and attack frame data are in 04 (sections 3 and 6). File names, sheet basics and import settings are in 13. This chapter is the step in between: from "we need 10 characters" to "they walk and swing in the game".

**Three rules:**
1. **Plan the whole cast on one sheet before you animate anyone.** Problems (two characters that look the same, one that is too dark) are cheap to fix on a sheet and expensive after 200 frames.
2. **One shape idea, one main color, one silhouette per character.** If you cannot say a character's idea in three words, it is not ready.
3. **Timing is written down in ticks** (1 tick = 1/60 s), in a table, before the frames are drawn. The table is the contract between art and code.

All names in this chapter (Orla Vey, Runa and the rest) were made up for this handbook and have **not** been searched. Run the search test before you use one (10 section 1).

---

## 1. Plan the cast

![Fantasy RPG cast sheet: 10 original classes with big pixel portraits, name ribbons and 4-direction chibi walk sprites](design/sheets/01-fantasy-rpg-cast.png)

**Silhouette first.** Fill each character with black in your head (or for real: a black layer). Can you still tell who it is? Each character needs one thing nobody else in the cast has:

| Character (sheet above) | Shape idea | What makes the silhouette |
|---|---|---|
| Mage | tall triangle | pointed hood, long robe, staff taller than her head |
| Warrior | wide block | big shoulder pads, spiky hair, cape |
| Knight | square + plume | flat-topped helmet, plume, kite shield |
| Villager | bell | wide skirt, basket circle in front |
| Bandit | big round top | huge messy hair over a thin body, raised curved blade |
| Blacksmith | wide, low | broad body, short legs, hammer hanging low |

**One color code per class.** Give each class one main hue and use it everywhere: the outfit, the name ribbon, the class icon, the health bar frame, the menu tab. Players learn "blue = mage" in minutes.
- Pick the main hues around the color wheel first, then check them in grayscale: two characters with the same value (lightness) blur together at small size.
- Keep **3 main colors per character** (outfit, accent, hair) plus skin and metal. More colors look busy at 16-24 px.
- Shared parts stay shared: one skin ramp set, one metal ramp, one leather ramp for the whole cast. This is what makes them look like one game (the style lock, 03 part 2).
- Ramps shift hue: shadows toward blue/purple, lights toward yellow (03 part 1).

**Vary size and proportion, not only color.** A kid, a big blacksmith and a thin rogue next to each other read instantly. Same height and same build for everyone = a lineup of clones.

**Faces at small size.** At 60-80 px tall a face is about 12-14 px wide: eyes are 2x3 px, the mouth is 1-2 px. Bangs down to the eyebrows and hair locks along the cheeks frame the face and make it read. A highlight pixel in each eye on the same side (the light side) gives life.

---

## 2. The cast sheet layout

![Survival RPG cast sheet: 10 original survivors on paper, class ribbons with small icons](design/sheets/02-survival-rpg-cast.png)

A cast sheet shows every character as:
1. **One big front pose** (the "hero art"): about 3-4 times the in-game sprite height. It shows the outfit details the small sprite only hints at.
2. **A name ribbon** in the class color, with a small class icon.
3. **The 4 walk directions** under it at true game size: down, left, right, up.

**Why it helps:**
- You see the whole cast at once, so the "two characters look the same" problem jumps out.
- The big pose and the small sprites sit together, so you check that the small sprite still reads as the same person (same main color in the same place, same hair shape).
- It is the reference for everyone who draws more frames, and for picture prompts (03 part 4). One sheet beats ten descriptions.
- It doubles as a store page or devlog picture (16).

**Rules for the sheet:**
- Same light direction, same outline rule, same palette for every character (03 part 1).
- Small sprites at the **real game size and a whole-number zoom**, never smoothed.
- Feet on one line per row; soft shadow under every character.
- Background calm and plain: dark slate or light paper. The characters are the only busy thing.
- File: `art/ref/cast_sheet.png`. It is a reference, not a game texture.

---

## 3. Sizes per style

Pick the in-game size from your base resolution (03 part 1). Draw the big sheet pose 3-4 times bigger.

| Style | Base resolution | Tile | Walk sprite (in game) | Big pose / dialogue portrait |
|---|---|---|---|---|
| Chibi top-down pixel | 320x180 | 16 px | 16x24 px (head about half the height) | 48-64 px |
| 16-bit pixel | 320x180 or 384x216 | 16 px | 24-32 px tall | 64-80 px |
| 32-bit pixel | 480x270 | 16-24 px | 32-48 px tall | 72-96 px |
| Detailed pixel | 640x360 | 32 px | 48-64 px tall | 96-128 px |
| HD (hand-drawn, vector, painted) | 1920x1080 | 64-128 px | 160-300 px tall on screen; an action hero about 240 px | 600-1000 px (dialogue art) |

- **The size decides the speed.** A bigger hero with the same px a second is slower. Count in body heights: an action hero runs 3 to 5.5 a second and jumps 1.6 to 2.1 (36 §1). `feel.scaled(1.5)` makes the same hero 1.5 times as tall.
- **Painted action** (03 style 23): hero 240 px tall, 220-260. Above that the jump and the fight no longer fit into the picture.
- **Pixel art:** draw at the real size. A 24 px sprite is drawn on a 24 px grid, then shown at 4x or 6x by the engine. Never draw big and shrink.
- **HD art:** draw each frame at the size it is shown (or up to 2x if the camera zooms in), never smaller. An HD frame cell is at most 512x512 (13 section 9).
- **Cell size** = the biggest pose (with the weapon and the smear) plus padding. Measure the widest attack frame first; every animation of that character uses the same cell size.

The lineup below is about 60 px tall per character at 480x270: the "detailed pixel" end of 32-bit pixel art.

![Pixel character lineup: 15 original full-body characters on grey with soft shadows and names above](design/sheets/03-pixel-character-lineup.png)

What makes a lineup like this read: a different hair shape for each (bob, mohawk, curls, ponytail, hood, hat), a different outline at the bottom (skirt, long coat, dress, shorts, big boots), one prop each (book, lantern, umbrella, shovel), and two or three heights.

---

## 4. How many frames

Speeds and key poses per action are in 04 section 6. This table adds what you need for a **budget**: how many directions you draw and what the whole set costs.

| Animation | Frames (low / good) | Loop? | Directions to draw (top-down) | Notes |
|---|---|---|---|---|
| Idle | 2 / 4 | yes | 3 (down, up, side) | breathing: 1 px up and down; blink every few seconds |
| Walk | 4 / 6 | yes | 3 | 4 frames = step, pass, step, pass |
| Run | 6 / 8 | yes | 3 | lean forward, longer stride, arms bent |
| Attack (per hit) | 3 / 5-6 | no | 3 | anticipation, smear, impact, recovery (section 5) |
| Hurt | 1 / 2 | no | 1-3 | recoil pose, then a hold; flash white in code (04) |
| Death | 4 / 6-8 | no | 1 | hit, fall, bounce, still; one direction is usually enough |

- **Mirroring:** draw the right side and flip it for the left (`flip_h`). That is why the table says 3 directions, not 4. Draw the left side for real only when the character is lopsided (a sword in one hand, a side parting, an eye patch) and it matters.
- **Side view games** (platformers, brawlers) draw 1 direction and mirror it.
- **Budget example**, one top-down hero at "good": idle 4 x 3 + walk 6 x 3 + run 8 x 3 + 3 attacks x 5 x 3 + hurt 2 x 3 + death 6 = **111 frames**. An NPC that only walks: idle 2 x 3 + walk 4 x 3 = **18 frames**. Plan your cast with these numbers (07, art steps).
- **8 directions** double the work for a small feel gain. Use them only for games where aiming in diagonals is the point (twin-stick, 02).

---

## 5. Attacks: anticipation and smears

![Attack animation with smears: Runa's 3-hit light combo in 15 frames, pale smear arcs with a teal blade trail, dust puffs, dashed hitboxes and a timing strip](design/sheets/04-attack-animation-smears.png)

Every hit has four parts (frame data in 04 section 3):

1. **Anticipation (held):** a pose that goes the **opposite** way: pull the sword back, crouch, raise it behind the head. It is the longest frame of the hit (3-6 ticks) and it is the tell for the other player. Bigger hit = longer and further back.
2. **Smear (1-2 ticks):** the frame where the blade moves too fast to see. Draw the **path**, not the sword.
3. **Impact (2-4 ticks + hit-stop):** the contact pose, held. Spark at the tip, dust at the feet, a ground crack for the big one.
4. **Recovery (4-6 ticks):** settle back toward the ready pose. A thin leftover of the smear on the first recovery frame, then nothing.

**How to draw a smear:**
- A **crescent** along the arc of the blade tip: thick at the leading end (where the blade is now), thin at the tail (where it came from).
- **Pale and solid**, close to white but tinted toward the background (here a warm off-white). Pure white everywhere looks like a hole in the picture.
- A 1-2 px **colored rim** on the outer edge is the blade trail. One accent color for the whole character (Runa's is teal) so every attack is "hers".
- On the smear frame the sword itself can be half hidden or gone. The smear IS the sword for that tick. With baked sheets `SprSmear` draws it from the way of the blade (40 §3).
- The arc **covers the hitbox**. If the smear reaches somewhere, the hitbox reaches there too (the dashed boxes in the picture): players believe what they see.
- Add 2-4 **speed lines** in the direction of the swing and a **dust puff** when a foot slams down. Dust is 3-6 small round puffs, light on top, dark underneath, fading over 3-4 frames.
- **Follow-through:** hair, scarves and capes trail behind the move and keep going after it stops (04 section 6). Runa's scarf flies backward on the lunge and drops on the recovery.

**A combo of three** should feel like it grows: hit 1 short and flat, hit 2 a rising arc, hit 3 the big one with the longest wind-up, the biggest smear, the ground hit and the longest hit-stop.

---

## 6. Frame timing tables

Write the timing as **ticks per frame** (60 ticks = 1 second), one row per animation, in `art/ANIMATIONS.md` next to ART-LOG.md. Code reads the same numbers.

| Ticks | Milliseconds | Feels like |
|---|---|---|
| 1 | 17 | a flash (smears only) |
| 2 | 33 | very fast |
| 3 | 50 | snappy |
| 4 | 67 | normal action frame |
| 6 | 100 | a short hold |
| 8 | 133 | walk frame (7.5 fps) |
| 12 | 200 | idle frame, a strong hold |

**Runa's combo** (the strip at the bottom of the picture):

| Hit | Frames | Ticks per frame | Total |
|---|---|---|---|
| Ready | 1 | 4 | 4 |
| Hit 1 (flat slash) | 2-5 | 3 - 1 - 3 - 4 | 11 |
| Hit 2 (rising slash) | 6-9 | 3 - 1 - 3 - 4 | 11 |
| Hit 3 (overhead slam) | 10-14 | 6 - 2 - 3 - 4 - 5 | 20 |
| Back to ready | 15 | 4 | 4 |
| **Whole combo** | 15 | | **50 ticks (0.83 s)** |

**More starting tables:**

| Animation | Ticks per frame |
|---|---|
| Idle, 4 frames | 12 - 8 - 12 - 8 (blink: swap one frame for 4 ticks every 3-5 s) |
| Walk, 4 frames | 8 - 8 - 8 - 8 |
| Run, 6 frames | 5 - 4 - 5 - 5 - 4 - 5 |
| Hurt, 2 frames | 4 - 10 |
| Death, 6 frames | 6 - 6 - 4 - 4 - 8 - hold |

- Hold the **anticipation** and the **impact**; rush everything in between.
- Hit-stop (freezing both fighters on impact, table in 36 §3) is added by code on top of these numbers, not drawn as extra frames.
- If an animation feels slow, cut ticks from recovery first, never from anticipation (that is the tell) or the impact hold (that is the punch).

---

## 7. Naming files and folders

Follow 13 section 2. For characters with directions, add the direction:

| What | Pattern | Example |
|---|---|---|
| One frame | `{who}_{action}_{dir}_{frame}.png` | `orla_walk_down_01.png` |
| One animation strip | `{who}_{action}_sheet.png` | `orla_walk_sheet.png` (rows: down, left, right, up) |
| A whole character | `{who}_sheet.png` | `runa_sheet.png` |
| Big pose / portrait | `{who}_portrait.png` | `orla_portrait.png` |
| Cast sheet | `cast_sheet.png` in `art/ref/` | |

```
art/
  ref/        cast_sheet.png   palette.hex   ANIMATIONS.md (timing tables)
  hero/       runa_sheet.png   runa_portrait.png
  npcs/       orla/  brann/  mira/       (one folder per character)
  enemies/    ...
  fx/         fx_dust_sheet.png  fx_smear_sheet.png
```
- **Directions always in the same order:** down, left, right, up. Rows in the sheet, frame names and animation names all use it.
- **Animation names in Godot** match the file words: `idle_down`, `walk_side`, `attack_1`, `attack_2`, `attack_3`, `hurt`, `death`.
- Smears drawn into the character frames stay in the character sheet. Smears used by many characters (a generic slash) go in `fx/` as their own sheet.

---

## 8. Exporting a sprite sheet

- **A grid of equal cells.** One animation per row, frames left to right, in play order. The cell is the size of the biggest frame of that character (section 3).
- **Same baseline:** the feet sit on the same pixel row in every cell, the body in the same spot. Otherwise the character jumps when the frames play (13 section 3).
- **Padding:** 1-2 px of empty space around each frame inside the cell for pixel art, 2-4 px for HD. With Linear filtering, frames without padding bleed into each other.
- **Power of two is not needed.** Godot 4 loads a 288x192 sheet as happily as a 256x256 one. If you use VRAM compression (mostly phones), keep width and height multiples of 4. Stay at or under 2048 x 2048 (13 section 9).
- **Transparent background** (PNG with alpha). If the tool needs a key color, use `#ff00ff` and cut it out (13 section 6).
- **No trimming** of empty space per frame unless your importer stores the offsets. A trimmed frame without its offset is a jumping character.
- Export from the source file (`.aseprite`, `.kra`, `.psd` in `source/art/`), never by hand-editing the PNG.
- **Test (headless):** every sheet's width and height divide by its cell size; every row has the frame count written in ANIMATIONS.md.

---

## 9. Godot 4.4 setup

Pick one way per character (13 section 5 says which). The pixel-art project settings come from 03 part 1.

### A. SpriteFrames + AnimatedSprite2D (simple characters, NPCs, effects)
1. Add an **AnimatedSprite2D**. In the Inspector, Sprite Frames > New SpriteFrames, then click it to open the SpriteFrames panel.
2. Add an animation per row (`walk_down`, ...), then **Add frames from sprite sheet** (the grid icon), set the horizontal and vertical counts, select the frames of that row.
3. Set the **FPS** and **Loop** per animation. Each frame also has a **duration** (a multiplier).

**Ticks trick:** set the animation speed to **60 FPS** and each frame's duration to its **ticks** from the timing table. Then the animation plays exactly the table.

The same, built from a sheet in code (useful in a tool script or a test):
```gdscript
# Builds one animation from a row of a sheet. ticks: [3, 1, 3, 4] etc.
func add_row(frames: SpriteFrames, anim: StringName, sheet: Texture2D,
		cell: Vector2i, row: int, ticks: Array[int], loop: bool) -> void:
	frames.add_animation(anim)
	frames.set_animation_speed(anim, 60.0)      # 60 fps: duration 1 = 1 tick
	frames.set_animation_loop(anim, loop)
	for i in ticks.size():
		var tex := AtlasTexture.new()
		tex.atlas = sheet
		tex.region = Rect2(i * cell.x, row * cell.y, cell.x, cell.y)
		frames.add_frame(anim, tex, float(ticks[i]))
```
Play with `$AnimatedSprite2D.play(&"walk_down")`, mirror with `flip_h = true`, and listen to `animation_finished` (non-looping) or `frame_changed`.

### B. Sprite2D (hframes / vframes) + AnimationPlayer (the hero, bosses, attacks)
1. A **Sprite2D** with the sheet as `texture`; set `hframes` (columns) and `vframes` (rows). Now `frame` (or `frame_coords`) picks a cell.
2. An **AnimationPlayer** next to it. Make an animation per move with a **value track** on `Sprite2D:frame`, update mode **Discrete**, one key per frame at the cumulative time (ticks / 60).
3. On the **same timeline** add the hitbox track (`Hitbox/CollisionShape2D:disabled` false on the active frames, true after), a sound track (`AudioStreamPlayer2D:playing`, or a method call), and any small movement (04 section 6). Set the player's **callback mode process** to **Physics** so the hitbox changes in step with the physics.

Built in code from a timing table:
```gdscript
func make_anim(first_frame: int, ticks: Array[int], active: Array[int]) -> Animation:
	var anim := Animation.new()
	var tf := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(tf, ^"Sprite2D:frame")
	anim.value_track_set_update_mode(tf, Animation.UPDATE_DISCRETE)
	var th := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(th, ^"Hitbox/CollisionShape2D:disabled")
	anim.value_track_set_update_mode(th, Animation.UPDATE_DISCRETE)
	var t := 0.0
	for i in ticks.size():
		anim.track_insert_key(tf, t, first_frame + i)
		anim.track_insert_key(th, t, not active.has(i))   # hitbox on only in active frames
		t += ticks[i] / 60.0
	anim.length = t
	anim.loop_mode = Animation.LOOP_NONE
	return anim

func _ready() -> void:
	var lib := AnimationLibrary.new()
	lib.add_animation(&"attack_1", make_anim(1, [3, 1, 3, 4], [1, 2]))
	$AnimationPlayer.add_animation_library(&"", lib)
```
Hit 1 of Runa's combo: frames 2-5 of the sheet (index 1 is the second cell), smear and impact (indexes 1 and 2) are active.

### C. AnimationTree for directions and blends
When a character has walk and idle in 4 directions plus attacks, an **AnimationTree** keeps the logic out of your code:
1. Add an **AnimationTree**, set its `anim_player` to the AnimationPlayer, and its Tree Root to a new **AnimationNodeStateMachine**.
2. Inside, add states `idle` and `walk`, each an **AnimationNodeBlendSpace2D** with 4 points: down, left, right, up, each pointing at that direction's animation. Set the blend space's **Blend Mode** to **Discrete**: sprite frames must switch, not cross-fade.
3. Add `attack_1` (an AnimationNodeAnimation) with transitions from `idle`/`walk` and back (switch mode "At End" for the way back).

```gdscript
@onready var tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = tree.get(&"parameters/playback")
var facing := Vector2.DOWN

func _physics_process(_delta: float) -> void:
	var dir := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if dir != Vector2.ZERO:
		facing = dir
	# The blend space editor draws +y upward; 2D input has +y downward. Flip y once, here.
	var blend := Vector2(facing.x, -facing.y)
	tree.set(&"parameters/idle/blend_position", blend)
	tree.set(&"parameters/walk/blend_position", blend)
	if playback.get_current_node() == &"attack_1":
		return      # let the attack finish; its "At End" transition goes back by itself
	if Input.is_action_just_pressed(&"attack"):
		playback.travel(&"attack_1")
	elif dir != Vector2.ZERO:
		playback.travel(&"walk")
	else:
		playback.travel(&"idle")
```
- If "down" plays when you walk up, your blend points use the other y direction: flip the sign in one place, not in every point.
- The tree works on top of the AnimationPlayer: the hitbox and sound tracks inside each animation still run.
- Diagonal input picks the nearest of the 4 points in Discrete mode, which is what a 4-direction game wants.

---

## 10. Checklist (every character)
- [ ] On the cast sheet, next to everyone else; passes the black-silhouette test and the grayscale test.
- [ ] One shape idea, one main color (matching its UI color), 3 main colors at most.
- [ ] In-game size from the table in section 3; cell size from its widest frame.
- [ ] Frame counts and directions from section 4; mirrored where it is safe.
- [ ] Every attack has a held anticipation, a 1-2 tick smear, a held impact and a recovery; the hitbox matches the smear.
- [ ] Timing table in `art/ref/ANIMATIONS.md`; the game uses the same ticks.
- [ ] Sheet: equal cells, same baseline, padding, named by section 7, under 2048 x 2048.
- [ ] Set up in Godot with one of the ways in section 9; plays at the right speed next to the hero on a real screen.

---

## Ready prompt (cast and animation part of step 7)
```
Build it: the cast and animation part of step 7, for {GAME}. Read 19, 04 sections 3 and 6, 13 sections 2-5, and STYLE-LOCK.md.
- Cast plan in art/ref/CAST.md: for each of {CHARACTERS}, the shape idea in 3 words, main color (hex from the palette), size in px, and its animation list with frame counts and directions (19 sections 1, 3, 4). Add the frame budget total.
- art/ref/ANIMATIONS.md: a timing table per animation in ticks (19 section 6), with the active frames of every attack marked.
- For each character with art: import its sheet, set it up as {AnimatedSprite2D / Sprite2D + AnimationPlayer / AnimationTree} (19 section 9), with animation names from 19 section 7.
- Attacks: the hitbox is on only in the active frames, on the same AnimationPlayer track timeline.
- Tests: every sheet divides evenly by its cell size; every animation's frame count and ticks match ANIMATIONS.md; every attack's hitbox is enabled exactly in its listed active frames.
Report which characters still have no art, and the frame budget left.
{FEEDBACK}
```
