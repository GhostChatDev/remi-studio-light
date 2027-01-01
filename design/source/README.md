# Picture source

Every picture in `design/` is drawn with code on an HTML canvas: no image files, no AI pictures. This folder holds that code. `index.html` loads the drawing toolkit and one picture script, and `render.js` opens it in Chromium and saves the canvas as a WebP of quality 88 (the character sheets, set `c`, as a PNG).

## How to render

Needs Node (18 or newer) and Playwright with Chromium. Run everything from this folder:

```
cd design/source
npm i playwright
npx playwright install chromium
node render.js g 33
```

`node render.js <set> <ids>` redraws one or more pictures. With no ids it redraws the whole set.

| Set | What it draws | Saved in | Example |
|---|---|---|---|
| `g` | Genre pictures (02), plus second pictures like `04b`, `11b`, `19b`, `33b`, `f2`-`f4` | `design/genres/` | `node render.js g 05 33` |
| `s` | Art style pictures (03), plus `04b` (the four biomes) | `design/styles/` | `node render.js s 12 28` |
| `r` | Recipe pictures (18), recipes 01-04 | `design/recipes/` | `node render.js r 01` |
| `c` | Character and animation sheets (19) | `design/sheets/` | `node render.js c 03` |

The id-to-file names are in the `NAMES` table at the top of `render.js`. Recipes 05 and 06 reuse the genre pictures `04b` and `33`.

## Check the links

From the repository root, `node design/source/check-links.js` checks that every picture link in every .md file points at a real file in `design/`, lists any picture (PNG or WebP) in `design/` that no page links to, and any leftover note from the old draft files. It fails if any of the three is not 0. The "Handbook Links" check runs it on every push.

## After rendering

- Open every picture you rendered and look at it: no overlapping or cut-off text, no empty areas.
- A line with `ERROR` or `PAGEERROR` means the script threw: that picture was not saved.
- Pictures are 1920x1080. Keep them original: our own characters, names, HUD and logos (10-ORIGINALITY-AND-SAFETY.md).
