# 25. 3D art styles: twelve looks from the same models

Use this when the game shows live 3D models (`3D space`, or a `Grid board` with a 3D look). 2D styles are in 03. Choose with [24-ART-DIRECTION.md](24-ART-DIRECTION.md) first.

**Every picture here is a real screenshot from Godot 4.7.2**, not a painting. The wanderer, the fox, the tower and the trees are the same models each time, built from code in `proof/relay-yard/art/`. Only the surface, light, sky, fog, lines and screen effects change. That is the lesson of this chapter: **a 3D style is mostly light and colour, not models.**

All twelve use the Compatibility renderer (the one for phones and web). They were drawn on a computer without a graphics card, so speed on a real phone is **not checked**.

## 1. How a style is written down

One entry in `proof/relay-yard/art/style_3d.gd`:

| Part | What it does | File |
|---|---|---|
| `facet` | flat faces or smooth ones | `geo.gd` |
| `surface` | cartoon steps, gloss, rim light, grain, clay dents, vertex snap | `surface.gdshader` |
| `sky`, `sun`, `ambient`, `fog` | the light. Change this first | `dusk_sky.gdshader` |
| `edges` | outlines and creases, found from depth, so any model works | `edges.gdshader` |
| `screen` | pixels, brush, toy blur, paper, colour steps | `screen.gdshader` |
| `glow` | bright things bleed light | Godot's Environment |

Copy one entry into your game, change its numbers once, and lock it (24 section 7). Draw the pictures again with:
`godot -s gallery/render.gd --resolution 1920x1080 -- ../../design/styles-3d`

## 2. The twelve styles

### 1. Low-poly flat
![Low-poly flat](design/styles-3d/01-low-poly-flat.webp)

- **Look:** Every face one flat colour. Calm, clean, timeless.
- **Good for:** Exploring, puzzle, relaxing games, and every first 3D game.
- **Work for a phone:** low.
- **Watch out:** Cheapest of all: no textures, no effects. Needs good colours, because there is nothing to hide behind.

### 2. Cel cartoon
![Cel cartoon](design/styles-3d/02-cel-cartoon.webp)

- **Look:** Three steps of light, dark ink lines, bright sky.
- **Good for:** Adventure, action, party.
- **Work for a phone:** middle.
- **Watch out:** Lines are in screen pixels: test them on a phone. Too many small parts turn into scribbles.

### 3. Clay stop-motion
![Clay stop-motion](design/styles-3d/03-clay-stop-motion.webp)

- **Look:** Soft dents, a gentle shine, a slight blur at the edges.
- **Good for:** Funny stories, puzzle, children.
- **Work for a phone:** middle.
- **Watch out:** Play the animations at 12 steps a second and it feels hand-made.

### 4. Early 3D console
![Early 3D console](design/styles-3d/04-early-3d-console.webp)

- **Look:** Fat pixels, shaking corners, thick fog, few colours.
- **Good for:** Horror, mystery, nostalgia.
- **Work for a phone:** low.
- **Watch out:** The fog hides the short view: use it. Offer a setting to switch the shaking and the dots off.

### 5. Toy diorama
![Toy diorama](design/styles-3d/05-toy-diorama.webp)

- **Look:** Shiny plastic, strong colours, only the middle is sharp.
- **Good for:** Builders, strategy, racing, a grid board.
- **Work for a phone:** high.
- **Watch out:** The blur works from a high, still camera. With a camera behind the hero it hides the way.

### 6. Painted
![Painted](design/styles-3d/06-painted.webp)

- **Look:** Brush strokes over everything, warm light, paper.
- **Good for:** Story games, quiet adventures.
- **Work for a phone:** high.
- **Watch out:** The brush melts small detail: enemies and pickups need big shapes and strong contrast.

### 7. Ink wash
![Ink wash](design/styles-3d/07-ink-wash.webp)

- **Look:** Grey washes, torn lines, one red sun, warm light only where people are.
- **Good for:** Short, poetic, action with few enemies.
- **Work for a phone:** high.
- **Watch out:** Use the one colour for one meaning. Danger must differ by shape, because it can't differ by colour.

### 8. Neon night
![Neon night](design/styles-3d/08-neon-night.webp)

- **Look:** Dark blocks, burning edges, a huge pink sun.
- **Good for:** Racing, rhythm, arcade shooting.
- **Work for a phone:** middle.
- **Watch out:** The floor is dark: mark edges and holes with light. Offer less glow in the settings (15).

### 9. Pixel 3D
![Pixel 3D](design/styles-3d/09-pixel-3d.webp)

- **Look:** Real 3D drawn as 320 x 180 pixels, with few colours and an outline.
- **Good for:** Adventure, tactics, RPG.
- **Work for a phone:** low.
- **Watch out:** Move the camera in whole pixels or it shimmers. Text and HUD stay sharp, above the effect.

### 10. Papercraft
![Papercraft](design/styles-3d/10-papercraft.webp)

- **Look:** Folded paper with light cut edges and soft daylight.
- **Good for:** Puzzle, story, children.
- **Work for a phone:** middle.
- **Watch out:** Everything should look foldable: no thin round things.

### 11. Storybook adventure
![Storybook adventure](design/styles-3d/11-storybook-adventure.webp)

- **Look:** Golden evening, soft rims of light, painted stone.
- **Good for:** Big adventures, RPG.
- **Work for a phone:** middle.
- **Watch out:** The nearest to a large studio look. It lives from the light: lock the time of day for each area.

### 12. Silhouette and fog
![Silhouette and fog](design/styles-3d/12-silhouette-fog.webp)

- **Look:** Dark shapes in layers of fog. Only lamps have colour.
- **Good for:** Scary or lonely games with a side or fixed camera.
- **Work for a phone:** low.
- **Watch out:** Players read shapes only: every danger needs its own outline and its own movement.

"Work for a phone" is an estimate from how many full-screen effects run: none or one cheap one (low), lines or glow (middle), a many-sample blur or brush (high). Measure on a real phone in step 14.

## 3. Which one?

| You want | Take |
|---|---|
| The surest first 3D game | 1 |
| It must run on old phones | 1, 4, 12 |
| A trailer people stop for | 2, 6, 7, 11 |
| Few models, much mood | 4, 7, 12 |
| Funny and warm | 3, 5, 10 |
| Fast play that stays readable | 1, 2, 8 |
| A game seen from above | 5, 9 |

**What about realistic?** A small team loses there: every photo-real object is compared with the real thing and with games made by hundreds of people. Style 11 with better models is as near as this studio goes on purpose.

## 4. Mistakes seen while making these pictures

They are real: each one happened here and was fixed.

- **The ground turned white.** Rim light treats flat ground seen from low down as one huge edge. Fix: rim only on upright faces (`upright` in `surface.gdshader`).
- **Nothing was drawn at all.** The shader set `POSITION` only inside an `if`. Set it always.
- **No outlines.** The full-screen square was facing away. Add `cull_disabled`.
- **The path looked like stairs.** One colour per ground square. Fix: smaller squares, and one colour per corner in the smooth styles.
- **Thick fog ate the hero.** Fog density 0.055 hides a tower at 20 m; 0.024 keeps it.
- **Faces were lost in the hood.** A weak, cool light near the camera with no highlight brings them back.

You can't find any of these with a headless test. **Someone has to look.**

## Ready prompt (step 7, 3D)

```
Build it: put 3D style {NUMBER} from 25 on {GAME}.
Read 24, 25, STYLE-LOCK.md and proof/relay-yard/art/style_3d.gd in the studio repo.
1. Copy surface, edges, screen and sky shaders and the one style entry. No other styles.
2. Every model uses the shared material. Lamps and windows use the glow material.
3. The HUD stays above the screen effects and sharp.
4. Add settings to switch off screen effects and glow. The game must stay readable without them.
5. Take a screenshot if you have a screen. If not, say "how it looks: not checked" and tell me which 3 places to stand and look at.
```
