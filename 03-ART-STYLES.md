# Art styles

28 styles, each with the rules that keep it looking like one game: base resolution, scale, palette, outlines, frame counts, and picture prompts.

**The one big rule:** pick ONE style, write a style lock sheet (below), and make every picture follow it. Mixed styles look cheap faster than simple art does.

---

## Part 1. Rules for every style

### Screen size and scale
Most players use a 16:9 screen (1920x1080), the Steam Deck is 16:10 (1280x800), phones are about 19.5:9 to 20:9.

| Base resolution | Scale to 1920x1080 | Good for |
|---|---|---|
| 256x144 | 7.5x (not whole: use 7x with borders, or "expand") | very chunky retro, horror |
| 320x180 | 6x | 16-bit pixel, horror, small tiles (16 px) |
| 384x216 | 5x | 16-bit with a bit more room |
| 480x270 | 4x | 32-bit pixel, tiles 16-24 px |
| 640x360 | 3x | detailed pixel, tiles 32 px |
| 1920x1080 | 1x | all HD styles (hand-drawn, vector, painterly, bake) |

Godot settings (Project Settings, Display > Window), written by step 1 or step 7:
- **Pixel art:** viewport width/height = the base resolution; stretch mode `viewport`; aspect `expand` (phones and the Deck see a little more world instead of black bars); scale mode `integer`; default texture filter `Nearest` (Rendering > Textures); turn on Rendering > 2D > "Snap 2D Transforms to Pixel".
- **HD art:** viewport 1920x1080; stretch mode `canvas_items`; aspect `expand`; filter `Linear`; mipmaps on for art drawn bigger than it is shown.
- Keep the **important action inside the middle 16:9 box**. With `expand`, extra space on wide phones or the Deck shows only background, never needed information.

### Pixel art rules (all pixel styles)
- **One pixel size for everything.** A sprite is never scaled up 1.5x or rotated in a way that makes pixels of two sizes. Rotate only by 90 degrees or redraw.
- **The camera moves in whole pixels.** Smooth it, then round the final position. Jitter of half pixels is the number one pixel-art bug.
- **AI pictures are not real pixel art.** The picture model draws "pixel-looking" pictures at a big size. Always: shrink to the real size with nearest-neighbor, snap every color to the palette, then clean stray pixels by eye. Never show the big picture shrunk by the engine.
- Characters should read as a shape when filled black (silhouette test).

### Palette rules (all styles)
- Write the palette as hex codes in STYLE-LOCK.md. The game uses only those.
- **Color ramps:** each material gets a ramp of 3-5 shades. Shift hue as you go: shadows slightly cooler (toward blue/purple), lights slightly warmer (toward yellow).
- **Value (light/dark) first.** Grayscale your screenshot: the player, the dangers, and the floor must still read. If not, fix the values, not the hues.
- **Color jobs:** background = low contrast, low saturation. Play layer = medium. Player, enemies, pickups, dangers = highest contrast. Dangers share one color family (for example red/orange) and players learn it.
- **Color-blind safe:** never only red vs green to tell good from bad. Shape and motion differ too.

### Outlines
- **No outline:** soft, painterly, modern. Needs strong value contrast instead.
- **Dark outline (1 px pixel / 3-8 px HD):** clear, cartoony, best readability on phones.
- **Selective outline ("selout"):** the outline takes a darker shade of the fill next to it, lighter where light hits. Classy pixel look.
- **Rule:** characters and things you can touch get outlines; backgrounds do not (or thinner and lighter). This alone separates layers.

### Light
- **One light direction for the whole game**, written in the lock sheet (for example "top-left, 45 degrees"). Every sprite, tile and background is lit from there.

### Animation frame counts (starting points, more in 04)
| Action | Low (retro) | Medium | High (smooth) | Speed |
|---|---|---|---|---|
| Idle | 2-4 | 4-6 | 8-12 | 6-10 fps |
| Run | 4-6 | 6-8 | 10-12 | 10-14 fps |
| Jump (rise, top, fall) | 1+1+1 | 2+1+2 | 3+2+3 | held frames |
| Land | 1 | 2 | 3-4 | 15-20 fps |
| Attack | 3 | 4-6 | 8-10 | 12-20 fps, first frames held |
| Hurt | 1-2 | 2-3 | 3-4 | 12 fps |
| Death | 3-4 | 6-8 | 10-14 | 10-12 fps |

### Background layers (parallax)
Use 3-5 layers. Far layers: lighter, bluer (or darker in night scenes), lower contrast, less detail.

| Layer | Scroll speed (x of camera) | Detail |
|---|---|---|
| Sky | 0.0-0.05 | gradient, maybe a sun/moon |
| Far (mountains, skyline) | 0.1-0.2 | big shapes, 2-3 colors |
| Mid (trees, buildings) | 0.3-0.5 | some detail, still muted |
| Near background | 0.6-0.8 | more detail, darker |
| Play layer | 1.0 | full contrast |
| Foreground (optional) | 1.1-1.3 | dark, blurry, rare, never covers the player for long |

Each layer is drawn so its left and right edges join (seamless). In Godot: `Parallax2D` with `scroll_scale` and `repeat_size` set to the layer's width.

### Backgrounds for cutting out
Every sprite, enemy, prop, UI piece and effect is made on a background that is easy to remove:
- **Transparent background** if the tool gives real transparency (check: the file is a PNG with an alpha channel, the corners are see-through).
- Otherwise a **flat key color**: pure magenta `#ff00ff`. Use pure green `#00ff00` if the character has pink or purple in it. Ask for: "flat solid background, no gradient, no floor shadow, no texture, no vignette".
- Then cut it out (the sprite kit does key, align, pack and a drift check when offered), and **check edges at 400% zoom**: no colored halo. A thin dark outline hides most halos.
- Backgrounds and tiles do not need a key.

---

## Part 2. The style lock sheet

Step 7 writes this as `STYLE-LOCK.md` in the game's repo. Every art prompt starts by reading it.

```
# STYLE LOCK: {game title}
Style: {one of the styles below}
Base resolution: {320x180}, scale {6x}, pixel snapping {on}
Tile size: {16 px}    Hero height: {24 px / 2 tiles}
Light: from {top-left, 45 degrees}, one light, shadows {1 hard step}
Palette ({24}) colors: {#1a1c2c #5d275d #b13e53 ...}
  Hero colors: {#...}   Danger colors: {#...}   Pickup colors: {#...}
Outline: {1 px selective, darkest ramp color, never pure black}
Proportions: hero is {2.5} heads tall, big hands and feet
Shape language: hero = {round}, enemies = {sharp}, safe places = {soft squares}
Frame counts: idle {4}, run {8}, jump {2+1+2}, attack {5}, hurt {2}, death {6}
Reference pictures: art/ref/hero_sheet.png, art/ref/palette.png, art/ref/tiles_ref.png
Prompt prefix (copy it EXACTLY into every prompt):
  "{style words}"
Never: {gradients on sprites, pure black outlines, soft glows on pixel art, text inside pictures}
File names: art/{type}/{name}_{action}_{frame}.png, e.g. art/hero/pell_run_03.png
```

**How to use it:**
1. Make the **hero sheet first**: one picture of the hero from the side (and front if needed), neutral pose, on the key background. Approve it by eye.
2. Every later pose, enemy and prop uses the hero sheet as the **reference picture** and the **exact same prompt prefix**.
3. After each batch, put the new art next to the hero in one test scene and look at it on the real screen size. If it drifts (colors, line weight, size), redo it now, not later.
4. If the style changes, change the lock sheet first, then the art.

---

## Part 3. The 28 styles

Most style pictures show the same scene (a wanderer with a lantern, a fox, a ruined tower at dusk), so you can compare them side by side. A few styles (21 and 25 to 28) show their own scene instead, because the shared side-view scene can't show what makes them special (a top-down camera, a cutaway room, a fight). Our wanderer still appears in most of them.

Each style lists its rules and its **style words** (the prompt prefix). The prompt templates in Part 4 use `{STYLE WORDS}`.

### 1. 16-bit pixel art
![16-bit pixel art](design/styles/01-16-bit-pixel.webp)

- **Look:** classic console era, chunky, bright and readable.
- **Base:** 320x180 (6x) or 384x216 (5x). Tiles 16x16. Hero 16-32 px tall (24 is a sweet spot).
- **Palette:** 16-32 colors total, ramps of 3-4. Strong contrast for the hero.
- **Outline:** 1 px, dark or selective. Never anti-aliased edges against the background.
- **Animation:** idle 4, run 6-8, attack 4-6, at 8-12 fps.
- **Style words:** "16-bit pixel art sprite, crisp hard pixels, limited palette of about 24 colors, 1-pixel dark selective outline, flat shading with 2-3 shades, no anti-aliasing, no gradients, side view, light from top-left"
- **Example (character):** "{STYLE WORDS}. A young courier with a paper kite on their back, round friendly shapes, big hands and feet, 2.5 heads tall, red scarf, standing idle pose, full body, centered, on a flat solid #ff00ff background, no floor shadow."
- **Example (background):** "{STYLE WORDS}. Far background layer: a cliff town at sunset, simple house silhouettes in muted purple and orange, low detail, no characters, seamless left and right edges, wide 3:1 image."

### 2. 32-bit pixel art (detailed pixel)
![32-bit pixel art](design/styles/02-32-bit-pixel.webp)

- **Look:** richer pixel art: more frames, light effects, bigger sprites.
- **Base:** 480x270 (4x) or 640x360 (3x). Tiles 16-32. Hero 48-64 px.
- **Palette:** 32-64 colors, ramps of 4-6. Allowed: glowing effects drawn in pixels, rim light.
- **Outline:** selective outline or none with strong rim light.
- **Animation:** idle 6-8, run 8-12, attack 6-10, at 12-15 fps. Smears for fast attacks.
- **Style words:** "detailed 32-bit pixel art, hard pixels, rich palette of about 48 colors with hue-shifted ramps, selective outline, rim light from behind, dynamic pose, no anti-aliasing against the background, no gradients, side view"
- **Example (character):** "{STYLE WORDS}. A hooded wanderer with a glowing lantern sword, slim, cloak flowing, ready stance, full body, centered, 64 pixels tall, flat solid #ff00ff background."
- **Example (background):** "{STYLE WORDS}. Mid background: overgrown stone ruins in a misty forest, moss, broken arches, muted greens and blues, no characters, seamless edges."

### 3. Low-res pixel horror
![Low-res pixel horror](design/styles/03-low-res-pixel-horror.webp)

- **Look:** few pixels, few colors, a lot of darkness. The mind fills in the rest.
- **Base:** 256x144 or 320x180. Hero 16-24 px.
- **Palette:** 4-12 colors, low saturation, one accent color (red or sickly green) used rarely. Dithering for gradients.
- **Outline:** none or 1 px darkest color. Light shapes define form.
- **Animation:** low frame counts are fine (idle 2-4, walk 4-6); monsters move with few frames and long holds (unsettling).
- **Extras:** a subtle film grain or scanline shader (strength 5-10%), vignette, darkness with `CanvasModulate` and `PointLight2D`. Give players an option to lower grain and flicker.
- **Style words:** "low resolution pixel art, very limited palette of 8 colors, desaturated greys and browns with one deep red accent, ordered dithering, heavy shadows, eerie, hard pixels, no anti-aliasing"
- **Example (enemy):** "{STYLE WORDS}. A tall thin figure with too-long arms and no face, standing still, full body, centered, 32 pixels tall, flat solid #00ff00 background."
- **Example (background):** "{STYLE WORDS}. Background: an empty hallway of an old house at night, one dim lamp, peeling wallpaper, deep black corners, no characters, seamless edges."

### 4. Hand-drawn cartoon (HD)
![Hand-drawn cartoon (HD)](design/styles/04-hand-drawn-cartoon-hd.webp)

![Hand-drawn cartoon: one hero, four biomes](design/styles/04-hand-drawn-cartoon-biomes.webp)

Each biome gets its own color family (cold teal stone, red grass under pink clouds, fresh greens, deep night teal), while the hero and the line work stay the same, so a long game keeps feeling new without a new art style.

- **Look:** like a modern TV cartoon: clean lines, flat colors, lively.
- **Base:** 1920x1080. Hero 250-400 px tall. Line weight 4-6 px at 1080p, the same on every character.
- **Palette:** per character 6-10 flat colors + 1 shadow tone (a darker, slightly bluer version). The world palette is softer than the characters.
- **Outline:** dark colored lines (dark brown or navy instead of pure black looks warmer).
- **Animation:** 12 fps ("on twos") feels hand-made; 8-12 frame runs, 6-10 frame attacks. Or use cut-out (style 6) to save drawing.
- **Style words:** "2D hand-drawn cartoon, clean confident ink lines of even weight, flat colors with one cel-shaded shadow tone, expressive, appealing shapes, modern animated series look, side view"
- **Example (character):** "{STYLE WORDS}. A stubby raccoon mechanic with oversized goggles and a wrench, cheerful, standing idle, full body, centered, flat solid #ff00ff background, no floor shadow."
- **Example (background):** "{STYLE WORDS}, softer and less saturated than the characters, no outlines. Mid layer: a junkyard with stacked cars and a sunset, no characters, seamless edges."

### 5. 90s cartoon, thick outlines
![90s cartoon, thick outlines](design/styles/05-90s-cartoon-thick-outlines.webp)

- **Look:** loud Saturday-morning energy: chunky shapes, bold black lines, extreme poses.
- **Base:** 1920x1080. Line weight 6-10 px at 1080p. Hero 300-450 px.
- **Palette:** saturated primaries and neons, 1 hard shadow tone, sometimes a highlight shape (a white "shine" stroke).
- **Animation:** strong squash and stretch, smear frames, impact frames held 2-3 frames. 12 fps.
- **Style words:** "1990s cartoon style, very thick bold black outlines, saturated loud colors, hard cel shadows, exaggerated proportions, energetic action pose, smooth vector-like shapes"
- **Example (enemy):** "{STYLE WORDS}. A big-jawed mutant biker gremlin with a spiked helmet, snarling, crouched to pounce, full body, centered, flat solid #00ff00 background."
- **Example (background):** "{STYLE WORDS} but with thinner lines and darker colors for the background: a neon city street at night, no characters, seamless edges."

### 6. Cut-out / vector puppet
![Cut-out / vector puppet](design/styles/06-cut-out-vector-puppet.webp)

- **Look:** smooth, clean, flat or soft-shaded parts moved like a puppet. Cheap to animate, very smooth motion.
- **Base:** 1920x1080. Hero 300-450 px.
- **Parts:** head, torso, hips, upper arm, forearm, hand (x2), thigh, shin, foot (x2), plus extras (hair, tail, cape). Each part is its own picture, with 4-8 px of empty space around it and **round overlap at joints** (the end of an upper arm is a circle so rotating it never shows a gap).
- **Swaps:** 2-4 mouth shapes, 3 hand shapes (open, fist, point), eyes open/closed, maybe 2 head angles.
- **Palette:** flat colors, maybe one soft shadow. Same line weight on all parts.
- **Animation:** keys every 4-8 frames, interpolated at 60 fps. Avoid floaty: use easing and holds (see 04).
- **Godot:** a Node2D tree (or `Skeleton2D` + `Bone2D`) with `Sprite2D` parts and an `AnimationPlayer`. Pivot (offset) at each joint. The cutout-kit, when offered, has a ready rig format and checks.
- **Style words:** "flat vector character art for cut-out animation, clean shapes, even outlines, flat colors with one soft shadow, front-three-quarter side view, neutral T-pose with arms slightly away from the body"
- **Example (parts sheet):** "{STYLE WORDS}. Parts sheet of the same character: head, torso, upper arms, forearms, hands, thighs, shins, feet, each part separate with space between them, joints drawn as round ends, flat solid #ff00ff background." (Check every part. Usually you must fix joints by hand or redo parts one by one.)

### 7. Silhouette
![Silhouette](design/styles/07-silhouette.webp)

- **Look:** black shapes against glowing color. Mysterious, elegant, cheap to draw, strong mood.
- **Base:** 1920x1080 (or pixel 480x270 for a pixel silhouette).
- **Palette:** the play layer is near-black (`#0a0a0f`); the background is a 2-3 color gradient (sunset, fog, moonlight). Far layers fade into the gradient.
- **Detail:** only shapes. Eyes may glow (the only detail). Rim light (a thin bright edge) on the side of the light.
- **Readability:** dangers need a recognizable shape (spikes, teeth) or a glow. Test with players: can they tell a hazard from a decoration?
- **Style words:** "pure black silhouette art, crisp shapes, no interior detail, thin glowing rim light on one side, against a soft gradient sky, elegant and moody"
- **Example (character):** "{STYLE WORDS}. A small child with a big umbrella, walking, full body, centered, pure black figure on a flat solid #ff00ff background, no rim light (the game adds it)."
- **Example (background):** "Layered silhouette landscape, misty forest, 4 layers fading from dark to light into an orange-pink sunset gradient, no characters, seamless edges."

### 8. Neon / synthwave
![Neon / synthwave](design/styles/08-neon-synthwave.webp)

- **Look:** dark world, glowing lines, cyan, magenta and yellow, grids and sunsets.
- **Base:** 1920x1080, or pixel 480x270 with neon pixels.
- **Palette:** background near-black blue/purple (`#0d0221`, `#1b0f3b`); neons: cyan `#00f0ff`, magenta `#ff2bd6`, yellow `#ffe600`, one more max. Neons only on important things.
- **Glow:** the Web export uses the Compatibility renderer, so do not count on heavy post-process glow. Fake it: a blurred copy of the sprite behind it with additive blending (`CanvasItemMaterial`, blend mode Add), or glow drawn into the art.
- **Style words:** "synthwave neon style, dark navy and purple background, glowing cyan and magenta outlines, bright neon edges, minimal shading, retro-futuristic 1980s look, clean shapes"
- **Example (character):** "{STYLE WORDS}. A hover-skater with a visor helmet, crouched speed pose, full body, centered, glowing edges in cyan and magenta, flat solid #00ff00 background."
- **Example (background):** "{STYLE WORDS}. Far layer: a huge striped sunset sun behind dark mountain shapes and a glowing grid floor going to the horizon, no characters, seamless edges."

### 9. Painterly / watercolor
![Painterly / watercolor](design/styles/09-painterly-watercolor.webp)

- **Look:** soft, hand-painted, a storybook. Beautiful, but characters can get lost.
- **Base:** 1920x1080. Paper texture overlay at 5-15% opacity on the whole screen.
- **Palette:** limited per area (5-8 colors per scene), soft edges, color bleeding.
- **Readability:** the play layer and characters get **harder edges, higher contrast and a thin outline** than the backgrounds. Otherwise the player disappears.
- **Animation:** cut-out or few frames with soft edges; avoid fast pixel-like motion.
- **Style words:** "storybook watercolor painting, soft washes, visible paper grain, gentle color bleeding, muted natural palette, delicate ink line, warm light"
- **Example (character):** "Storybook watercolor character with a clean thin ink outline and stronger contrast than the background. A fox girl traveler with a satchel, standing, full body, centered, flat solid #00ff00 background, no paper texture."
- **Example (background):** "{STYLE WORDS}. Mid layer: rolling hills with a small windmill, morning fog, no characters, seamless edges."

### 10. Chibi / cute
![Chibi / cute](design/styles/10-chibi-cute.webp)

- **Look:** big heads, small bodies, round shapes, happy.
- **Proportions:** 2-3 heads tall. Eyes large, set low on the face. Hands simple (mittens).
- **Palette:** pastels with one saturated accent per character; outlines are a darker version of each fill color (not black).
- **Animation:** bouncy: squash and stretch 10-20%, idle bounce, happy hops.
- **Base:** HD 1920x1080 or pixel 384x216 for pixel chibi.
- **Style words:** "cute chibi style, 2.5 heads tall, big sparkly eyes, round soft shapes, pastel colors with one bright accent, soft colored outlines, kawaii, clean flat shading"
- **Example (character):** "{STYLE WORDS}. A tiny witch with a huge hat and a broom, happy wave, full body, centered, flat solid #00ff00 background."
- **Example (background):** "{STYLE WORDS}, no outlines, softer colors. Mid layer: a candy-colored village with round houses, no characters, seamless edges."

### 11. Pre-rendered 3D sprites (Blender bake)
![Pre-rendered 3D sprites](design/styles/11-pre-rendered-3d-sprites.webp)

- **Look:** 3D models turned into 2D frames. Every frame matches, any angle is possible, smooth animation.
- **How:** a 3D model (GLB or Blender file you own) is rendered from a fixed orthographic camera with fixed lights. The bake-kit, when offered, does this: one camera fitted over all frames, 3 fixed lights, flat 3-band shading. Note: Blender in the sandbox is not proven yet; test small first. Proven without Blender: `proof/arcade/kit/sprite` bakes sheets from 3D bodies inside Godot (40).
- **Settings:** render at 2x the size shown, then shrink (sharper edges). Side view: 1 angle (mirror for the other side). Top-down: 8 directions. 12-24 fps baked, or fewer for a retro feel.
- **Pixel look option:** render small (64-128 px), no anti-aliasing, then palette-snap.
- **Consistency:** the same camera, lights and shading for every character. Write them in the lock sheet.
- **Prompt (for a model to build in 3D, or a reference picture):** "Character turnaround sheet for a 3D model: front, side, back views, T-pose, simple stylized proportions, flat colors, plain grey background." (The game frames come from the bake, not from the picture model.)

### 12. Ink (brush and paper)
![Ink (brush and paper)](design/styles/12-ink-brush-and-paper.webp)

- **Look:** black brush ink on paper, one red accent (seals, blood, banners). Calm, sharp, dramatic.
- **Base:** 1920x1080, paper texture background.
- **Palette:** ink black, 2-3 greys (diluted ink), warm paper, one red. That's it.
- **Lines:** brush strokes that vary from thick to thin. Characters solid ink with paper-colored gaps for detail.
- **Animation:** strong poses with ink-splash smears; fast cuts between poses (holds of 3-6 frames) feel like brush art.
- **Style words:** "Japanese-inspired sumi ink brush painting, black ink with varied stroke width, diluted grey washes, warm off-white paper texture, one red accent, minimal, dramatic negative space"
- **Example (character):** "{STYLE WORDS}. A wandering swordsman in a straw hat, drawing his blade, full body, centered, ink on a flat solid #00ff00 background, no paper texture."
- **Example (background):** "{STYLE WORDS}. Far layer: misty mountains and a lone pine tree, lots of empty paper, no characters, seamless edges."

### 13. 4-colour handheld pixel
![4-colour handheld pixel](design/styles/13-4-colour-handheld-pixel.webp)

- **Look:** an old monochrome handheld: four shades of one green-grey, a tiny screen, every pixel counts.
- **Base:** 160x144 (a nearly square 10:9 screen). Tiles 8x8 (often grouped into 16x16 blocks). Hero 16x16 or 16x24. Integer scale with a border: 7x on 1920x1080 (1120x1008 picture, the rest is border), 5x on the Steam Deck (800x720).
- **Palette:** exactly 4 colors of one hue, darkest to lightest, for example `#1e2a1e #4a5e46 #8c9e78 #c8d4b0`. The lightest is the "screen". No 5th color, not even in the menus. A settings option can swap the 4 colors (grey, amber, blue) with a small shader that maps each shade to a new one.
- **Outline:** 1 px in the darkest shade. The background is usually the lightest shade, so sprites need that dark edge to stand out. Simple checker dithering (2 shades in a 1-pixel checker) is the only "gradient".
- **Animation:** very few frames: idle 2, walk 2-4, attack 2-3, at 6-8 fps. Hit flash: swap to the inverted palette for 2-4 frames.
- **Godot:** viewport 160x144, stretch mode `viewport`, scale mode `integer`, aspect `keep`, filter `Nearest`. For a drawn border instead of black bars: run the game in a 160x144 `SubViewport`, show it with a `TextureRect` scaled 7x (filter Nearest) in the middle of a 1920x1080 border picture.
- **Style words:** "4-color monochrome handheld pixel art, exactly four shades of one pale green-grey, 8x8 tile grid, tiny low resolution, crisp hard pixels, 1-pixel outline in the darkest shade, simple checker dithering only, no anti-aliasing, no other colors, side view"
- **Example (character):** "{STYLE WORDS}. A small explorer with a too-big backpack and a walking stick, round head, standing idle, full body, centered, 16 pixels tall, flat solid #ff00ff background."
- **Example (background):** "{STYLE WORDS}. Far layer: rolling hills and one windmill under an empty sky, the sky in the lightest shade, the hills in the two middle shades, no characters, seamless left and right edges, wide 3:1 image."

### 14. Isometric pixel art
![Isometric pixel art](design/styles/14-isometric-pixel.webp)

- **Look:** a little diorama seen from above at an angle: blocks, stairs and rooms you feel you could pick up.
- **Base:** 480x270 (4x) or 640x360 (3x). Floor tiles are 2:1 diamonds: 32x16 (small) or 64x32 (detailed). A block one level high adds 16 px (32x16 tiles) or 32 px (64x32 tiles), so a full block picture is 32x32 or 64x64. Hero about 1.5 blocks tall in play: 24-32 px on 32x16 tiles, 48-64 px on 64x32 (a close-up or story scene can show it up to about 3 blocks tall, as in the picture).
- **Palette:** 24-48 colors. Every block shows 3 faces in 3 values: top lightest, left face middle, right face darkest (light from the top-left).
- **Outline:** 1 px dark (or selective) on the outer edge of objects and characters; inside a block, faces are told apart by value only. Diagonal lines go in clean 2-across-1-down pixel steps.
- **Animation:** 4 diagonal directions: draw 2 (down-right and up-right) and mirror them for the other 2. 8 directions = draw 5, mirror 3. Walk 4-6 frames per direction at 8-10 fps.
- **Godot:** a TileSet with tile shape `Isometric`, layout `Diamond Down`, tile size 32x16 (or 64x32); tall block pictures are taller than the tile, so set each tile's Texture Origin until the diamond sits on the grid. Turn on `y_sort_enabled` on the TileMapLayer and on the parent Node2D that holds the characters, so tall blocks and characters sort by their Y (set a tile's Y Sort Origin to its foot). One TileMapLayer per height level, each moved up by one block height (16 or 32 px). Convert positions with `local_to_map()` and `map_to_local()`.
- **Style words:** "isometric pixel art, 2:1 diamond tiles, clean 2-to-1 pixel lines, crisp hard pixels, limited palette of about 32 colors, each block with a light top, a mid-tone left face and a dark right face, light from the top-left, 1-pixel dark outline on objects, no anti-aliasing, no perspective"
- **Example (character):** "{STYLE WORDS}. A small gardener robot holding a watering can, facing down-right toward the viewer, standing idle, full body, centered, 32 pixels tall, flat solid #ff00ff background."
- **Example (background):** "{STYLE WORDS}. A small floating island diorama on grass blocks: a ruined stone well, two round trees and a cobble path, 6x6 tiles, on a flat solid #ff00ff background, no characters." (Isometric games rarely use parallax layers: the world itself is the background. Use this as a reference picture, then build it from tiles.)

### 15. Papercraft
![Papercraft](design/styles/15-papercraft.webp)

- **Look:** a world cut from colored paper and card, layered like a shoebox theatre, each layer casting a soft shadow on the one behind.
- **Base:** 1920x1080. Hero 250-400 px. 3-6 paper layers deep.
- **Palette:** 8-14 matte card colors, slightly dusty (no neon); paper white is warm (`#f2ebdc`), never pure white. Each piece is one flat color; shading comes only from shadows and folds.
- **Outline:** none. Edges are hand-cut: slightly uneven, some with a 1-3 px lighter edge (the paper's white core showing).
- **Animation:** cut-out (style 6) fits perfectly: parts turn at round pins like paper puppets. Keys held on twos (12 fps) feel handmade; idle wobble ±1-2 degrees.
- **Extras:** every layer casts a soft drop shadow down-right: offset 4-12 px, blur 6-16 px, 25-40% black; nearer layers cast bigger, softer shadows. Paper fibre texture on top at 10-20% (multiply). Folds = a light line next to a dark line. In Godot the shadow is a copy of the sprite behind it with `modulate` black at about 30% and an offset; bake the blur into the art (cheaper than a blur shader on Web and phones).
- **Style words:** "layered papercraft diorama, cut colored paper and card, matte paper fibre texture, slightly uneven hand-cut edges, soft drop shadow under each layer, visible folds, flat colors, no outlines, warm soft light from the top-left"
- **Example (character):** "{STYLE WORDS}. A paper mouse postman with a satchel, made of separate cut-paper pieces (head, body, arms, legs, tail) joined at round pins, side view, standing, full body, centered, no drop shadow (the game adds it), flat solid #00ff00 background."
- **Example (background):** "{STYLE WORDS}. Mid layer: rolling paper hills with folded paper trees and a little paper bridge, dusk colors, no characters, seamless edges."

### 16. Flat geometric
![Flat geometric](design/styles/16-flat-geometric.webp)

- **Look:** a moving poster: circles, triangles and rectangles, calm, modern and very easy to read.
- **Base:** 1920x1080. Hero 120-250 px in play (simple shapes read well even small); up to about 350 px for a close-up, title or story picture. Shapes can be drawn by Godot itself, so they stay sharp at any size.
- **Palette:** 4-6 colors for the whole screen: 1 background, 2 for the world, 1 for the hero, 1 for danger (+1 accent). Flat fills, no gradients. A new palette per level is an easy way to make levels feel different.
- **Outline:** none. Shapes are told apart by color and value only, so check the grayscale test (Part 1) often.
- **Animation:** mostly code: scale, rotate, squash and stretch 10-20%, Tweens with ease-out over 0.15-0.3 s. Characters need few or no drawn frames (a circle with two eyes can carry a whole game).
- **Extras:** long flat shadows: every object casts one shadow at 45 degrees toward the bottom-right (light from the top-left), 20-30% darker than the ground, 2-4x the object's size long.
- **Godot:** build shapes with `Polygon2D` (turn on `antialiased`) or draw them in `_draw()` (`draw_circle()`, `draw_colored_polygon()`); or import SVG files (Godot turns them into sharp textures at the size you choose). The collision shapes can be the same polygons.
- **Style words:** "flat geometric vector art, made only of circles, triangles and rectangles, no outlines, flat solid fills, very small palette of 5 colors, long flat diagonal shadows toward the bottom-right, minimal modern poster design, no gradients, no texture"
- **Example (character):** "{STYLE WORDS}. A round bird made of a circle body, a triangle beak and two small triangle wings, standing, side view, full body, centered, no shadow, flat solid #ff00ff background."
- **Example (background):** "{STYLE WORDS}. Far layer: stacked triangle mountains and a circle sun at dusk, three colors only, no characters, seamless edges."

### 17. Comic book / halftone
![Comic book / halftone](design/styles/17-comic-halftone.webp)

- **Look:** a printed comic page come alive: bold ink, dot shading, punchy print colors.
- **Base:** 1920x1080. Hero 300-450 px. Ink lines vary from 2 to 10 px at 1080p: thick on the outside and the shadow side, thin inside.
- **Palette:** the 4 print colors, cyan, magenta, yellow and black, on off-white paper (`#f4ecd8`). Other colors are mixes of them (red = magenta + yellow, green = cyan + yellow). Flat fills plus halftone dots for shading.
- **Outline:** bold black ink of varying weight, plus "spot blacks" (big solid black shadow shapes).
- **Animation:** strong key poses held 2-4 frames at 12 fps; speed lines and a single impact frame (flat or inverted colors) on big hits. Sound words like "WHAM" are our own lettering, drawn or set in a licensed font.
- **Extras:** halftone dots 6-12 px apart at 1080p, bigger dots in shadow; misregistration: the color layer shifted 2-4 px from the ink layer. A Godot `canvas_item` shader can do the halftone: rotate the UV by 45 degrees, make a grid with `fract()`, and draw a dot whose radius comes from the pixel's brightness. Put it on each sprite (dots move with the sprite, like print), not on the whole screen (screen dots shimmer when things move, and a full-screen shader costs more on phones and Web).
- **Style words:** "comic book art, bold black ink lines of varying weight, spot blacks, halftone dot shading, four-color print look in cyan, magenta, yellow and black on off-white paper, slight color misregistration, dynamic pose, punchy"
- **Example (character):** "{STYLE WORDS}. A masked courier on roller skates with a messenger bag, leaning into a fast turn, full body, centered, no paper texture, no text, flat solid #00ff00 background."
- **Example (background):** "{STYLE WORDS}, thinner ink and lighter dots than the characters. Mid layer: rooftops with water towers and laundry lines at sunset, no characters, no text, seamless edges."

### 18. Rubber-hose 1930s cartoon
![Rubber-hose 1930s cartoon](design/styles/18-rubber-hose-1930s.webp)

- **Look:** an early animated short: black and white, bouncy, everything alive (even the trees dance), old film grain and scratches.
- **Base:** 1920x1080. Hero 250-400 px. Lines 4-6 px at 1080p, even weight, round ends.
- **Palette:** black, a warm white and 3 greys, for example `#111111 #5a5a5a #9a9a9a #d8d8d8 #f5f2e8`. Big black fills for bodies, white for faces, gloves and shoes.
- **Outline:** solid black, even weight. Shapes are round: pear bodies, bendy tube limbs with no elbows or knees, pie-cut eyes (a black oval with a wedge cut out), white cartoon gloves.
- **Animation:** everything bounces to the music: idle loops timed to the beat (at 120 BPM one bounce every 0.5 s); squash and stretch 20-30%; a big wind-up before every move; drawn on twos (12 fps).
- **Extras:** one screen shader for film grain (5-10%), a few vertical scratches and dust specks, a slight flicker (brightness ±3%) and a vignette. Give players a setting to turn flicker and grain off.
- **Our own only:** the look is a style from a whole era and free to use. Its famous characters are not. **Never copy, redraw or "almost" redraw any known cartoon character** (no famous mice, cats, rabbits, ducks or ink-blot people). Some early films are public domain now, but their characters are still trademarks. Invent our own characters and run the silhouette test (10).
- **Style words:** "1930s rubber hose cartoon style, black and white, bendy noodle limbs with no elbows, pie-cut eyes, white cartoon gloves, round bouncy shapes, even black ink lines, old film grain and scratches, vintage hand-drawn animation look, original character"
- **Example (character):** "{STYLE WORDS}. Our own character: a jolly hot-water bottle with stubby legs, a bow tie and a little cap, mid-bounce dance pose, full body, centered, no film grain, flat solid #00ff00 background."
- **Example (background):** "{STYLE WORDS}, softer greys and thinner lines. Mid layer: a crooked farmhouse and smiling trees on rolling hills, no characters, seamless edges."

### 19. Woodblock print
![Woodblock print](design/styles/19-woodblock-print.webp)

- **Look:** a carved and printed picture: flat areas of color, carved outlines, the grain of the wood showing through. Calm and crafted.
- **Base:** 1920x1080. Hero 250-400 px.
- **Palette:** 6-8 inks: indigo `#2b3a67`, light indigo `#6a7fa8`, rust `#a0442c`, ochre `#c9973f`, soft green `#7f9a6b`, cream paper `#efe4cc`, dark key ink `#2a2420`. Each area is one flat color. The only gradient is a band at the top of the sky (and sometimes the bottom of water), dark to light over the top 15-25% of the picture.
- **Outline:** carved key-block lines in dark key ink (not pure black), 3-6 px at 1080p, slightly uneven edges, ends that taper like a knife cut. Colors may sit 1-2 px off the lines, like a print.
- **Animation:** few frames with holds (8-12 fps), or cut-out (style 6). Water, clouds and wind as stylized patterns (combed lines, little curls) that loop. No soft blurs.
- **Extras:** wood grain texture over the flat areas at 8-15% (multiply), plus a light paper texture; in Godot one tiling grain texture in a shader on each layer, or one overlay on a CanvasLayer.
- **Style words:** "traditional woodblock print style, flat areas of color, carved dark outlines with slightly uneven edges, visible wood grain texture, gradient band at the top of the sky, limited palette of indigo, rust, ochre, soft green and cream paper, calm composition"
- **Example (character):** "{STYLE WORDS}. A traveling tea seller carrying two baskets on a shoulder pole, walking, full body, centered, no wood grain, flat solid #ff00ff background."
- **Example (background):** "{STYLE WORDS}. Far layer: a quiet bay with gentle combed waves, a small distant island and an indigo band at the top of the sky, no characters, seamless edges."

### 20. Low-poly flat
![Low-poly flat](design/styles/20-low-poly-flat.webp)

- **Look:** a world folded from flat triangles, like cut gems or paper models in 2D. Each facet one color, crisp and calm.
- **Base:** 1920x1080. Hero 200-350 px. Low triangle count: a hero 20-60 triangles, a rock 6-15, a mountain 10-40. Facets at least 20-30 px across at 1080p, or they turn into noise.
- **Palette:** 3-5 tones per material (one for each facet angle) from one hue; 4-6 materials per scene. Facets that face the top-left are lightest, facets that face the bottom-right are darkest (light from the top-left).
- **Outline:** none: edges come from the color change between facets. Optional 1-2 px darker outline on the hero only, for phones.
- **Animation:** cut-out (style 6) works well: each limb is one faceted shape. Or bend the polygons in Godot with `Skeleton2D` and bones. Smooth 60 fps tweens, or 12 fps holds for a stop-motion feel.
- **Godot:** art as PNG or SVG; or built in code with `Polygon2D`: one node per facet, or one polygon whose facets do not share corners (shared corners blend the colors).
- **Style words:** "low-poly flat 2D art, made of flat-shaded triangles, each facet one solid color, low triangle count, no gradients, no outlines, no texture, light from the top-left so facets facing up-left are lightest, clean geometric shapes, crisp edges"
- **Example (character):** "{STYLE WORDS}. A mountain goat made of about 40 triangles, curved horns, standing on a rock, side view, full body, centered, flat solid #ff00ff background."
- **Example (background):** "{STYLE WORDS}. Far layer: faceted mountains and a pine forest at dusk, cool purples and blues, no characters, seamless edges."

### 21. Retro-modern arcade HD
![Retro-modern arcade HD](design/styles/21-retro-modern-arcade-hd.webp)

- **Look:** "arcade revival": hand-drawn HD fighters with old arcade energy. Thick, confident black ink, bold cel shading, loud colors, big poses and big hit effects, in front of a richly painted stage. The fighting-game look; see the second picture in 02, genre 15.
- **Base:** 1920x1080. Hero 450-650 px tall in a fighting game (a boss up to 1.3x the hero), 300-400 px in other genres. Big, readable silhouettes: fill the hero with black in your head and the move should still read.
- **Palette:** per character 8-12 strong, saturated colors, each with 1-2 hard shadow tones (darker and shifted toward purple or blue) and 1 sharp highlight shape on the lit edge. One rim light color per scene (warm from the key light, cool from the moon or an energy effect). The stage is painted, softer and lower in contrast than the fighters: lighter, hazier, less saturated.
- **Outline:** near-black ink on characters, 4-8 px at 1080p, tapering at the ends and heavier on the shadow side (bottom-right if the light is top-left); thinner 2-4 px lines inside (folds, muscles, hair). No black lines on the stage: thin colored lines or none.
- **Animation:** 12-15 fps for most moves, 24 fps for the fastest frames. Idle 6-10 frames, walk 8-12, light attack 6-8 (2 wind-up, 1-2 active, 3-4 recovery), heavy attack 10-14, special move 16-30, hit reaction 3-5, knockdown 10-14. Smear frames (one stretched, blurred-shape frame) on fast swings; impact frames: a flash frame (the hit sprite all white or inverted) plus a 2-4 frame hit stop (both fighters freeze) on every hit. Effects (impact stars, speed lines, energy trails, dust) are separate sprites on top.
- **Godot:** characters as `Sprite2D` sprite sheets or `AnimatedSprite2D` frames at native HD (scale 1, no smoothing tricks); a `CanvasItem` material or a small shader for the white hit flash and the rim tint; the stage as a `ParallaxBackground` (Godot 4.3+: `Parallax2D`) with 3-4 layers; HUD on a `CanvasLayer`.
- **Style words:** "retro-modern arcade 2D fighting game art, hand-drawn HD sprite, thick confident black ink lines that taper, heavier line on the shadow side, bold cel shading with two hard shadow tones and a sharp highlight, strong saturated colors, rim light, dynamic anime-influenced action pose, big readable silhouette, side view"
- **Example (character):** "{STYLE WORDS}. Our own street brawler: a young man in a cropped red jacket with white trim, black tank top, jeans, white fist wraps and a white headband with long tails, lunging forward with a straight punch, full body, centered, flat solid #ff00ff background, no floor shadow, no effects."
- **Example (background):** "{STYLE WORDS}, but painted, softer and lower in contrast, no black outlines, no characters. Fighting stage: a city street under a concrete overpass at dusk, invented shop signs, hazard stripes, road barriers, crates, a traffic light, warm sunset light through the far end, wide 16:9, room for the fighters in the middle."

### 22. 3D-to-pixel
![3D-to-pixel](design/styles/22-3d-to-pixel.webp)

- **Look:** pixel art whose forms look like 3D models rendered down to pixels: solid, rounded volumes, hard bands of light, crisp silhouettes, light that wraps around the edges. Every frame comes from the same model, so motion stays smooth and on-model.
- **Base:** 480x270 (4x) or 640x360 (3x). Hero 48-80 px tall. Render at exactly the game size, one sample per pixel: no anti-aliasing and no shrinking afterwards (shrinking blurs the edges).
- **Palette:** 48-112 colors. Per material a ramp of 4 cool tones for the key light plus 1-2 warm tones for a second light (lantern, fire, magic). Snap every rendered frame to the palette so all frames match.
- **Light:** one key light (here the moon, top-left) cut into 3-4 hard bands (a toon ramp: no gradients, no dithering on the characters). A second, warm point light lights only the edges that face it (lit edges toward the lantern: the normal-map look). Glow effects are drawn as pixels: hard rings plus a little ordered dithering.
- **Outline:** few or selective: a dark line only where the depth jumps inside the model (an arm in front of the body) and on the silhouette's shadow side. The lit side has no line; its light band separates it from the background.
- **Animation:** animated in 3D (rig + keys), rendered at 8-12 fps for a pixel feel (15-24 for smooth). Idle 6-8, run 8-12, attack 6-10. The same camera and lights for every animation: side view 1 angle (mirror the other side), top-down 8 directions.
- **Godot:** make the models in Blender and render them at the game resolution with anti-aliasing off through the handbook's bake-kit, when offered (fixed orthographic camera, fixed lights, toon ramp; Blender in the sandbox is not proven yet, see style 11). Export a normal map with every frame. In Godot give each `Sprite2D` / `AnimatedSprite2D` a `CanvasTexture` (diffuse + normal map), texture filter Nearest, and light it with a `PointLight2D` (the lantern) so the edges facing the light catch it.
- **Style words:** "3D-rendered pixel art, low-resolution render of a 3D model, hard pixels, no anti-aliasing, toon shading with 3-4 hard light bands from one top-left light, solid rounded volumes, selective dark outline only on depth edges and the shadow side, warm rim light on edges facing a second light, limited palette, side view"
- **Example (character):** "{STYLE WORDS}. Our own lighthouse keeper: a stocky woman in a yellow rain coat and tall boots, holding a lit oil lamp, walking pose, full body, centered, 72 pixels tall, flat solid #ff00ff background."
- **Example (background):** "{STYLE WORDS}. Mid background: a ruined round watchtower and faceted boulders on a grassy ridge at dusk, cool blue bands in the shadows, no characters, seamless edges."

### 23. Painted HD action
![Painted HD action](design/styles/23-painted-hd-action.webp)

- **Look:** a hand-painted world with action-game characters on top: soft painterly backgrounds full of haze, light shafts and depth; crisper, more saturated characters that read at a glance. Moody and atmospheric, but fast.
- **Base:** 1920x1080, hero 240 px tall (220-260), so that a jump, a launched foe and two or three attackers fit into the picture. Speeds in body heights, not in tiles (36 §1): `ActFeel.preset("painted")`. Paint the background layers at 1x or larger (4K shown at half) so the brush texture stays crisp.
- **Palette:** world: low to medium saturation, 2-3 hue families (here dusk purple and teal), lighter, cooler and hazier with distance. Characters: saturated, 6-10 colors each, one soft shadow tone and painted highlights. One warm and one cool light per scene (warm lantern on the front, cool moon rim on the back).
- **Outline:** thin colored lines (2-3 px at 1080p: a dark shade of the local color, or one deep color around the whole silhouette) or none. No lines on the background. Shadow shapes have soft edges (blurred 2-4 px); the silhouette stays sharp.
- **Animation:** fluid: 15-24 fps for moves and attacks (often drawn over a rough 3D or blocking pass). Idle 8-12, run 10-12, attack 10-16 with smears and painted effect sprites (slashes, sparks, dust). Draw the hero's key poses and smears; cut-out parts (style 6) are good for foes and quiet moves. A hit flash, and a hit stop by the weight of the blow (36 §3).
- **Godot:** big painted textures for the layers with mipmaps on and filtering on (Linear Mipmap), so they stay smooth when the camera moves or zooms; characters as sprite sheets at native size. Layers in `Parallax2D` (3-5 layers; haze and light shafts as their own semi-transparent layers, shafts with an additive `CanvasItemMaterial`).
- **Style words:** "hand-painted HD 2D action game art, painterly background with soft brush strokes, atmospheric haze and light shafts, distant layers lighter and hazier, characters crisper and more saturated with soft cel shading, painted highlights and a strong rim light, thin colored outlines, moody dusk lighting, side view"
- **Example (character):** "{STYLE WORDS}. Our own hero: a lean river courier with a patched green cloak, a long braid and a hooked spear, dashing forward, full body, centered, flat solid #00ff00 background, no haze."
- **Example (background):** "{STYLE WORDS}, no characters. Far layer: a sunken forest temple with tall broken columns, light shafts through the canopy, drifting pollen, cool greens and warm gold light, seamless edges."

### 24. Steampunk cartoon HD
![Steampunk cartoon HD](design/styles/24-steampunk-cartoon-hd.webp)

- **Look:** clean, chunky cartoon shapes in a world of brass, copper and steam: rivets, gears, pipes and valves worked into the buildings, the props and even the animals. Warm, toy-like and friendly.
- **Base:** 1920x1080. Hero 250-350 px tall. Few, large details: a rivet at least 6-10 px across at 1080p, a gear tooth at least 10 px.
- **Palette:** warm metals and teal: brass `#e6ae44`, copper `#d8703c`, patina teal `#5ab0a0`, teal `#2e8c8c`, leather `#8a5432`, stone `#b0a08a`, glow `#ffd070`, dark-brown ink `#2a1810`. Each material has two tones (base + one shade with a slightly soft edge); metals add one small bright shine.
- **Outline:** even dark-brown ink (not black), 4-5 px on characters and props at 1080p, 3-4 px on small parts. Distant layers have no lines.
- **Animation:** bouncy and a little mechanical: idle 6-8, walk 8-10 at 12 fps. Gears turn, pistons pump and steam puffs loop as separate pieces; limbs bend with bones instead of redrawing.
- **Godot:** `Polygon2D` (a base polygon + a shade polygon per part) or `Sprite2D` with the soft shading painted in; limbs on bones with `Skeleton2D` + `Bone2D`; gears as their own nodes turning in a looping `AnimationPlayer` track; steam as `GPUParticles2D`.
- **Style words:** "steampunk cartoon 2D game art, clean chunky shapes, even dark-brown outlines, soft two-tone shading, warm palette of brass, copper and teal, rivets, gears, pipes and steam worked into the design, toy-like and friendly, light from the top-left, side view"
- **Example (character):** "{STYLE WORDS}. Our own tinkerer: a round little mechanic with a copper boiler backpack, brass goggles, rolled-up sleeves and a giant wrench, waving, full body, centered, flat solid #ff00ff background."
- **Example (background):** "{STYLE WORDS}, no outlines, softer colors. Far layer: a hillside town of brick chimneys, water towers and a small airship at sunset, teal shadows and an amber sky, no characters, seamless edges."

### 25. Hi-bit top-down pixel
![Hi-bit top-down pixel](design/styles/25-hi-bit-top-down-pixel.webp)

- **Look:** modern pixel art from a high 3/4 top-down camera: a big, richly detailed world, small characters on soft drop shadows, painterly light (sun shafts, leaf shadows, glowing windows). Not the side view of styles 1 and 2, and not the diamond grid of style 14: the ground is a flat square grid seen from above, and walls and roofs show their front face.
- **Base:** 640x360 (3x at 1080p) or 480x270 (4x). Ground tiles 16x16; houses and trees are big multi-tile props (6-10 tiles wide). Hero 24-32 px tall (about 2 tiles): small against the world.
- **Palette:** 48-64 colors in ramps of 4-6 with hue shift: lights go warm (gold), shadows go cool (teal, violet). Paint with clusters of color, not noise. Dither only for light shafts, soft shadow edges and water depth. One warm key light from the top-left; cast shadows fall down-right.
- **Outline:** no black outlines. Each edge uses the darkest shade of its own ramp (selective outline); characters get a 1 px warm rim on the sun side. Shapes separate by value and by their shadows.
- **Animation:** 4 directions (draw down, up and side, mirror the side); idle 4-6, walk 6, run 8 at 10-12 fps; grass and leaves sway in 3-4 frames; water ripples loop in 4-8 frames; lights flicker in 2-3 frames.
- **Godot:** Project Settings `rendering/textures/canvas_textures/default_texture_filter` = Nearest, viewport 640x360 with `display/window/stretch/mode` = `viewport` and `display/window/stretch/scale_mode` = `integer`; turn on `rendering/2d/snap/snap_2d_transforms_to_pixel` so the camera doesn't shimmer. Ground on a TileMapLayer with terrain sets (paths and water edges join by themselves). Turn on `y_sort_enabled` on the world Node2D and the prop layers so the hero walks behind houses and trees. Drop shadow: a child Sprite2D with `show_behind_parent` on. Leaf shadows: one big Sprite2D with a dappled texture and a CanvasItemMaterial with `blend_mode` Multiply, swayed slowly by a Tween. Light shafts: a Sprite2D with `blend_mode` Add (dither drawn in the art). Lamps: PointLight2D with a hard-edged pixel light texture; time of day: CanvasModulate.
- **Style words:** "hi-bit pixel art, modern top-down 3/4 view, crisp hard pixels, rich palette of about 56 colors with hue-shifted ramps, warm golden light and cool teal-violet shadows, no black outlines, selective dark outlines, small characters with soft dithered drop shadows, dappled leaf shadows, dithered sun shafts, lush detailed foliage, no anti-aliasing, no smooth gradients"
- **Example (character):** "{STYLE WORDS}. A small traveling cook with a big round backpack of pots and a wooden ladle, 2.5 heads tall, walking pose facing down, full body, centered, 28 pixels tall, flat solid #ff00ff background, no floor shadow."
- **Example (background):** "{STYLE WORDS}. A riverside market square seen from above: stone paving, three stalls with striped cloth roofs, crates of fruit, a willow tree with leaf shadows, a small canal with lily pads, warm late-afternoon light, no characters, 640x360." (Top-down games use tiles, not parallax layers: use this as a reference picture, then build it from 16x16 tiles and big props.)

### 26. Cozy chunky pixel
![Cozy chunky pixel](design/styles/26-cozy-chunky-pixel.webp)

- **Look:** a bright, busy little world you want to live in. Chunky pixel shapes, a thick dark-brown outline on everything (the ground too), a saturated teal sky and leaf greens, and a small story in every corner: someone cooking, someone fishing, a grumpy giant vegetable. Side view, built from stacked grassy ledges. Unlike 16-bit pixel (1) it is daylight-bright, outlines the terrain as well as the characters, and gives people big heads and tiny bodies. Our wanderer and the fox stand on the ground in the picture.
- **Base:** 384x216 (5x) or 320x180 (6x). Tiles 16x16. Villagers 16-20 px tall, with a head about half their height. Leave 40-50 px between ledges so 3-4 layers fit on one screen.
- **Palette:** 48-80 colors in ramps of 3-5 that shift hue: shadows lean purple-brown, lights lean yellow. Teal sky `#2cc0cc`, leaf greens `#2f8e3e` `#4cb84a` `#8ade4e`, warm earth `#6e3e2a` `#97582f` `#bf7a40`, one ink color `#2b1a14`. Each prop gets one strong accent (a red roof, an orange pumpkin, a yellow machine).
- **Outline:** 1 px dark brown (`#2b1a14`), never black, around every character, prop and block of earth, plus a line where grass meets dirt. Far layers (clouds, distant mesas) have no outline and use pale, low-contrast colors.
- **Animation:** idle 2-4 (a blink and a bob), walk 4-6, actions 4-6, at 8-10 fps. Fill the world with small loops of 4-8 frames: water stripes scroll, steam puffs rise, birds hop, leaves fall.
- **Godot:** viewport 384x216, stretch mode `viewport`, scale mode `integer`, default texture filter `Nearest`. Build the ledges with a `TileMapLayer` and a terrain set, so grass caps and edges tile themselves. Waterfalls, steam and smoke are `AnimatedSprite2D` loops or `CPUParticles2D` with a pixel puff texture. Villagers walk on `Path2D` + `PathFollow2D` or run small state machines. Turn on `rendering/2d/snap/snap_2d_transforms_to_pixel` so nothing lands between pixels.
- **Style words:** "cozy chunky pixel art, bright side view, thick 1-pixel dark-brown outline on every object and on the terrain, tiny big-headed villagers, chunky rounded shapes, saturated teal sky and leaf greens, warm brown earth, hue-shifted color ramps, crisp hard pixels, no anti-aliasing, no gradients, stacked grassy ledges full of small details"
- **Example (character):** "{STYLE WORDS}. A tiny baker in a flour-dusted apron with a long loaf under one arm, head as big as the body, waving, full body, centered, 20 pixels tall, flat solid #ff00ff background."
- **Example (background):** "{STYLE WORDS}. Mid layer: a cliff village on three grassy ledges joined by ladders and a rope bridge, a waterfall, round fruit trees, small round doors in the rock, no characters, seamless left and right edges, wide 3:1 image."

### 27. Stylized 3D, top-down
![Stylized 3D, top-down](design/styles/27-stylized-3d-top-down.webp)

- **Look:** the soft, toy-like 3D of many mobile action games, seen from a high camera tilted 50-60 degrees down, so you see the tops of things and a little of their fronts. Models are chunky and rounded with 2-3 cel bands per surface. There is soft ambient occlusion where things meet the ground, a contact shadow under every unit, and long, cool shadows from a warm, low sun. Pre-rendered 3D (11) is a side-view bake and low-poly flat (20) has hard facets. This style has round forms, soft occlusion and a top-down view. Our wanderer is the hero in the green ring in the picture.
- **Base:** 1920x1080, or 1080x1920 for a phone held upright. On screen: hero 70-110 px tall, common enemies 50-70 px, brutes 1.8-2.5x the hero. Hundreds of units must stay readable, so give them big heads or caps and put colored rings on the ground (green for the hero, red for elites and bosses).
- **Palette:** a gently muted world (violet-grey asphalt, sage grass, dusty blue buildings) under saturated game colors: hero ring `#62f04c`, elite rings `#ff4a36`, green and red HP bars, cyan and teal XP gems, and one bright prop color (yellow vans `#f2b632`). Warm light from the top-left. Shadows are cool blue-purple, never plain grey or black.
- **Outline:** none in real 3D. A drawn version can use a thin dark line in each part's own color (2-3 px at 1080p), on units and props only. Edges read by value: top faces lightest, faces turned away darkest, and a light bevel on top edges.
- **Animation:** smooth: run, attack, hit and die loops of 12-24 frames at 24-30 fps. Common enemies can share one shamble loop, each starting at a random frame. Hits get a 2-frame white flash and a small squash; damage numbers pop up and fade in about 0.6 s.
- **Godot (way 1, real 3D):** a `Camera3D` with `projection` set to Orthogonal (`size` about 20-30), tilted 50-60 degrees down, and one `DirectionalLight3D` with `shadow_enabled` on. For the toon look, use a `StandardMaterial3D` with `diffuse_mode` Toon and `specular_mode` Toon, or a `ShaderMaterial` (`shader_type spatial;`) whose `light()` cuts the light into 2-3 bands. Soft AO comes from SSAO in the `Environment` (Forward+ only). On Mobile and Compatibility (Web), bake AO into the textures instead and put a soft dark blob (a `MeshInstance3D` with a `QuadMesh`) under each unit. Draw big hordes with `MultiMeshInstance3D`. HP bars are `Sprite3D` with billboard on, or 2D bars placed with `Camera3D.unproject_position()`. Put the HUD and the touch joystick on a `CanvasLayer`.
- **Godot (way 2, pre-rendered sprites baked to 2D):** model and light the characters in Blender with the same tilted orthographic camera. Render 8 directions (16 for the hero) as sprite sheets, with the toon ramp and AO baked in and the contact shadow as its own sprite. In Godot each unit is an `AnimatedSprite2D` with one animation per direction, picked from the angle of its move vector. The world is 2D (`TileMapLayer` plus prop sprites), with `y_sort_enabled` on the parent `Node2D` so units and props overlap correctly. This is lighter for phones and the Web, but the camera angle can never change. (The bake-kit from style 11, when offered, does the rendering.)
- **Style words:** "stylized 3D mobile game art, top-down three-quarter view from a high orthographic camera, chunky rounded toy-like models, soft cel shading with 2-3 bands, soft ambient occlusion, soft contact shadow under every character, long cool blue-purple cast shadows, warm low sun from the top-left, gently muted world with bright gameplay colors, clean readable silhouettes"
- **Example (character):** "{STYLE WORDS}. Our own ranger: a stocky beekeeper in a mesh hat and padded jacket, holding a brass smoke-puffer, running toward the bottom-left, seen from 55 degrees above, full body, centered, no ground ring, flat solid #ff00ff background."
- **Example (background):** "{STYLE WORDS}, no characters. Ground tile of an overgrown city crossroads seen from the same camera: cracked asphalt, faded lane lines, grass in the cracks, a toppled bus shelter, rubble, square 2048x2048, edges that tile seamlessly."

### 28. Isometric pixel diorama
![Isometric pixel diorama](design/styles/28-isometric-pixel-diorama.webp)

- **Look:** a detailed cutaway room, like a doll's house built from pixels: the two front walls are cut open so you look inside, the floor sits on an isometric 2:1 grid, and every corner is full of small props (shelves, plants, books, cables) and tiny characters busy with their own jobs. Warm light falls in through the windows; shading is dithered. Unlike isometric pixel (14), which shows a wide open map, this style shows one or a few rooms up close, and the room itself is the screen.
- **Base:** 480x270 (4x) or 640x360 (3x). Floor tiles 32x16 (2:1), walls 2-3 tiles high (about 48-64 px). Characters 16-24 px tall, small next to the furniture. One room of 8x8 to 12x12 tiles fills most of the screen.
- **Palette:** limited, 24-40 colors in ramps of 3-4. Warm wood, plaster and lamp yellow inside, cool blue-violet for the night outside and the cut wall edges. Dither (checker or 2x2 pattern) only for soft light pools under windows and lamps and for shadow edges. Light from the windows on one side, the same in every room.
- **Outline:** 1 px selective outline, the darkest shade of each object's own ramp, on props and characters. The cut wall tops get a clean flat cap in one dark color so you see where the wall was opened. Lines follow the 2:1 rule: 2 pixels across for 1 pixel up, never a smooth diagonal.
- **Animation:** small and many: idle 2-4 frames, walk 4-6 at 8-10 fps, in 4 diagonal directions (draw 2, mirror 2). Room loops of 2-4 frames: a screen flickers, a fan turns, steam rises, a cat's tail swishes.
- **Godot:** a `TileMapLayer` whose `TileSet` has `tile_shape` Isometric, `tile_layout` Diamond Down and `tile_size` 32x16 for the floor; walls and big furniture on a second `TileMapLayer` or as `Sprite2D` props. Turn on `y_sort_enabled` on the room `Node2D` and on the layers, and set each tile's or sprite's Y-sort origin at its foot, so characters walk behind desks and in front of them correctly. Walls that hide the player fade out: put an `Area2D` behind each wall, and on `body_entered` tween that wall's `modulate:a` down to about 0.3 (back to 1 on `body_exited`). Pixel settings as in style 14: default texture filter Nearest, stretch mode `viewport`, scale mode `integer`. Window light: `PointLight2D` with a pixel light texture, or the light pools drawn in the tiles.
- **Style words:** "isometric pixel art diorama, cutaway room with the front walls cut open, 2:1 isometric grid, crisp hard pixels, limited palette of about 32 colors, warm window light and cool night outside, dithered shading and light pools, 1-pixel selective outlines, many small detailed props, tiny characters, no anti-aliasing, no gradients"
- **Example (character):** "{STYLE WORDS}. A tiny night-shift librarian with a cardigan, round glasses and a stack of books, walking toward the bottom-left in isometric view, full body, centered, 20 pixels tall, flat solid #ff00ff background, no floor shadow."
- **Example (background):** "{STYLE WORDS}, no characters. A cutaway clock-repair workshop on a rainy night: a long workbench with tiny gears, wall shelves of clocks, a hanging lamp, a window with rain outside, a small kitchen corner, isometric 2:1, room fills the frame." (Use it as a reference, then build the room from 32x16 tiles and prop sprites.)

### Which style for which genre
Starting points, not rules. Numbers are the styles above.

| Genre (02) | Good styles | Why |
|---|---|---|
| 1. Precision platformer | 16-bit pixel (1), flat geometric (16), neon (8) | crisp edges make hitboxes easy to trust |
| 2. Metroidvania | 32-bit pixel (2), hand-drawn HD (4), silhouette (7), 3D-to-pixel (22), painted HD action (23) | many tiles stay consistent; each area gets its own mood |
| 3. Action roguelite | 32-bit pixel (2), comic halftone (17), hand-drawn HD (4), 3D-to-pixel (22), painted HD action (23) | lots of effects and enemies that must read fast |
| 4. Run-and-gun | rubber-hose (18), 90s cartoon (5), 32-bit pixel (2), retro-modern arcade HD (21) | big readable bosses, strong squash and stretch |
| 5. Beat-'em-up | 90s cartoon (5), comic halftone (17), 32-bit pixel (2), retro-modern arcade HD (21), painted HD action (23) | chunky hits and impact frames |
| 6. Shmup | neon (8), 16-bit pixel (1), flat geometric (16) | bullets pop on a dark, calm background |
| 7. Endless runner | flat geometric (16), silhouette (7), low-poly flat (20) | shapes read at speed; chunks are cheap to make |
| 8. Kart racing | chibi (10), 16-bit pixel (1), pre-rendered 3D (11) | cute racers; a 3D bake gives every turning angle |
| 9. Puzzle-platformer | painterly (9), silhouette (7), papercraft (15), cozy chunky pixel (26) | calm thinking pace, strong mood; a cozy world rewards looking around |
| 10. Horror platformer | low-res pixel horror (3), silhouette (7), ink (12) | darkness and few details let fear fill the gaps |
| 11. Top-down adventure | hi-bit top-down (25), 16-bit pixel (1), 4-colour handheld (13), isometric pixel (14) | tile worlds full of secrets; light and leaf shadows give each area a mood |
| 12. Tower defense | isometric pixel (14), flat geometric (16), chibi (10), stylized 3D top-down (27) | clear board view from above, units readable when small |
| 13. Farming / life sim | cozy chunky pixel (26), 16-bit pixel (1), hi-bit top-down (25), chibi (10), isometric pixel (14) | warm, cozy, many small items and villagers that read well |
| 14. Deckbuilder | comic halftone (17), hand-drawn HD (4), woodblock (19) | card art is still pictures, so detail is cheap |
| 15. Fighting game | retro-modern arcade HD (21), 90s cartoon (5), hand-drawn HD (4), 32-bit pixel (2) | big sprites and clear poses for reading moves |
| 16. Physics puzzle | flat geometric (16), papercraft (15), low-poly flat (20) | the art shapes can be the collision shapes |
| 17. Survivors-like | stylized 3D top-down (27), 16-bit pixel (1), low-res pixel horror (3), neon (8) | hundreds of units stay readable; ground rings and HP bars do the work, phone-friendly |
| 18. Twin-stick shooter | neon (8), flat geometric (16), 32-bit pixel (2), steampunk cartoon HD (24) | bullets and enemies pop on a dark floor |
| 19. Stealth | silhouette (7), comic halftone (17), 32-bit pixel (2), isometric pixel diorama (28) | light and shadow are the gameplay; a cutaway shows every guard and hiding spot |
| 20. Tactics RPG | isometric pixel (14), 16-bit pixel (1), woodblock (19), steampunk cartoon HD (24) | heights and grid cells read clearly |
| 21. Party RPG | 16-bit pixel (1), hi-bit top-down (25), chibi (10), 4-colour handheld (13), cozy chunky pixel (26) | many characters and monsters at low cost; towns and a village hub look rich |
| 22. Rhythm action | neon (8), rubber-hose (18), flat geometric (16) | everything can pulse and bounce on the beat |
| 23. Tile-matching puzzle | flat geometric (16), chibi (10), papercraft (15) | pieces need clear, different shapes and colors |
| 24. City builder | isometric pixel (14), low-poly flat (20), flat geometric (16) | many buildings readable from above |
| 25. Visual novel | hand-drawn HD (4), painterly (9), comic halftone (17) | big portraits and backgrounds, few animations |
| 26. Arcade sports | 90s cartoon (5), chibi (10), flat geometric (16), retro-modern arcade HD (21) | loud, fast and teams easy to tell apart |
| 27. Co-op party game | chibi (10), papercraft (15), flat geometric (16) | 4 players stand out by color and shape; cheerful |
| 28. Side-view tactics shooter | steampunk cartoon HD (24), hand-drawn HD (4), cut-out vector (6) | big readable crew in side view; the room cutaway is the board |
| 29. Creature-collecting RPG | hi-bit top-down (25), 16-bit pixel (1), chibi (10) | many cute creatures stay cheap; small sprites in a big, readable world |
| 30. Studio / business management sim | isometric pixel diorama (28), isometric pixel (14), chibi (10), flat geometric (16) | a busy room reads at a glance; tiny staff and clear stat icons |
| 31. 2D soulslike | painted HD action (23), 32-bit pixel (2), hand-drawn HD (4) | moody worlds; big, clear wind-up poses |
| 32. Survival scavenger | hi-bit top-down (25), low-res pixel horror (3), 16-bit pixel (1) | lots of small loot that reads from above; night light sets the fear |
| 33. Arena bomber | stylized 3D top-down (27), pre-rendered 3D (11), 16-bit pixel (1), chibi (10) | a toy-like 2.5D board; four players told apart by color at a glance |

---

## Part 4. Prompt templates (all styles)

Replace `{STYLE WORDS}` with the style's words from the lock sheet (exactly the same every time). Always attach the hero sheet (or the closest approved picture) as the reference when the tool allows it.

**Character (hero, NPC)**
```
{STYLE WORDS}. {Who: species, age, body shape, clothes, colors from the palette: hex codes}.
{Pose: idle / run frame / jump / attack wind-up}. {Facing right}. Full body, centered,
{hero height} tall, {N} heads tall. Same character as the reference picture: same colors,
same proportions, same line weight. Flat solid #ff00ff background, no floor shadow,
no gradient, no text, nothing cut off at the edges.
```

**Pose for an animation frame**
```
{STYLE WORDS}. The SAME character as the reference picture, now in pose: {exact pose,
e.g. "running, left leg forward, right arm forward, body leaning 10 degrees"}. Same size,
same camera angle, same colors, feet at the same height. Flat solid #ff00ff background.
```
Tip: picture models are bad at exact frame-to-frame motion. Make key poses only (contact, passing, top) and let code, cut-out or tweens do the in-betweens. Check drift (size, colors) on every frame.

**Enemy**
```
{STYLE WORDS}. An enemy: {what it is, made up: "a floating jellyfish lantern with sharp
fins"}. Shape language: {sharp, angular} so it reads as dangerous. Danger colors: {hex}.
{Pose: idle / wind-up with a clear tell}. Facing left. Full body, centered,
{size in tiles}. Flat solid #00ff00 background, no floor shadow.
```

**Tiles (terrain)**
```
{STYLE WORDS}. A tileset for {grass cliff / stone dungeon / metal factory}: {N} tiles of
{16x16} on a grid: top edge, middle fill, left edge, right edge, inner and outer corners,
a single floating platform. Light from {top-left}. Edges line up perfectly so tiles join
without seams. Orthographic side view, no perspective.
```
Tiles from picture models rarely line up. Expect to fix edges by hand, or make one tile at a time and test the join in Godot (a TileMapLayer test room).

**Background layer (parallax)**
```
{STYLE WORDS}, {lower contrast and less saturated than the play layer}.
{Layer: far / mid / near} background for {place}. {Main shapes}. No characters,
no text, no UI. Seamless: the left edge continues the right edge. Wide image {3:1}.
{Far: lighter and bluer / Near: darker and more detailed}.
```

**UI**
```
{STYLE WORDS}. Game UI kit: {a 9-slice panel frame, a button in normal / hover / pressed,
a heart icon full / half / empty, a coin icon}. Simple, readable at small size, matching
the game's palette {hex}. Each piece separate with space between them, flat solid
#ff00ff background, no text inside the pictures.
```
Never put text in pictures: real text comes from the game (it can be translated and stays sharp). Fonts: see 10.

**VFX (effects)**
```
{STYLE WORDS}. Effect sprite sheet: {hit spark / dust puff / explosion / slash arc /
pickup sparkle}, {6} frames in a row, left to right, from start to fade out, each frame
the same size {64x64}, centered in its cell. Bright colors {hex} that pop against the
background. Flat solid #000000 background (for additive blending) or #ff00ff (for normal).
```
Tip: many effects look better made in Godot (`GPUParticles2D` or `CPUParticles2D` with a small texture) than drawn. Use pictures for hand-made shapes (slashes, explosions), particles for dust and sparks. Note: `CPUParticles2D` is the safer choice on the Web build.

**Never in a prompt:** the name of another game, its characters, a studio or an artist. Describe the look in your own words (see 10).

---

## Part 5. Quick checks after each art batch
1. **Same size?** Put the new art next to the hero in a test scene at real screen size.
2. **Same palette?** Pixel art: every color is in the palette list (a small script can count). HD: eyedrop 5 spots and compare.
3. **Same light?** Highlights on the same side.
4. **Clean edges?** 400% zoom: no halo, no stray key pixels.
5. **Reads at a glance?** Squint at the screenshot or shrink it to 25%: hero, danger and floor still clear.
6. **Silhouette test:** fill sprites black. Can you tell the hero from enemies?
7. **On a phone:** the hero is at least about 48 px tall on screen (in real device pixels: bigger is better).
