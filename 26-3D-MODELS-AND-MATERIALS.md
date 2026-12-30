# 26. 3D models and materials: where models come from, sizes, budgets, textures, import

For games with live 3D models. The 2D pipeline is in 13; folders, names, `CREDITS.md` and the batch checklist there also apply here. Numbers marked *measured* come from `proof/relay-yard/` (`tests/test_art.gd`, Godot 4.7.2).

## 1. Four ways to get a model

| Way | Cost | Good for | Weak at |
|---|---|---|---|
| **Built from code** (`art/geo.gd`) | free, ours | blocks, walls, rocks, trees, machines, simple people | faces, cloth, hands |
| **Free packs, CC0** | free | props, nature, buildings, animated people | your game looks like others: recolour with one shared palette |
| **Blender** (you or an artist) | time or money | heroes, bosses, anything players look at closely | learning time |
| **AI 3D tools** | often paid, rules differ | first ideas, far-away props | messy triangles, unclear rights: read their terms (10) |

Free CC0 sources to look at first: Kenney, Quaternius, Poly Haven, ambientCG. **Read the licence on the page of each download, every time,** and write it in `CREDITS.md`: name, author, link, licence, date.

**Mix them like this:** code or packs for the world, your effort on the hero. Then put everything through the same material and palette. That one step makes a mixed set look like one game.

## 2. Rules for every model

1. **1 unit = 1 metre.** A person is 1.6-1.9, a door 2.1, a table 0.75, a step 0.18.
2. **Origin at the feet** (or the base), in the middle. Then `position` is where it stands.
3. **Faces -Z.** Wrong way round? Turn it inside a parent node once, never in the code.
4. **Scale 1, 1, 1** and no rotation left over. In Blender: apply all transforms before export.
5. **As few materials as possible.** One shared material plus one that glows is enough for a whole game (*measured:* the walker uses 2).
6. **Moving parts are separate** or have bones. Everything else in one prop is joined into one mesh.
7. **Collision is a simple shape**, never the model itself: capsule for people, box for crates. Only level geometry may use its own triangles.

## 3. Budgets

Triangles are rarely the problem today. **Draw calls, see-through layers and full-screen effects** are.

| Thing | Phone | PC | Built here (*measured*) |
|---|---|---|---|
| Hero | 3,000-8,000 | 10,000-40,000 | 1,678 |
| Other person | 1,500-4,000 | 5,000-20,000 | 1,388 |
| Small animal | 800-2,000 | 3,000-8,000 | 864 |
| Tree | 200-800 | 1,000-5,000 | 249 |
| Rock, pot, crate | 50-300 | 300-1,500 | 56 |
| Landmark building | 2,000-6,000 | 10,000-50,000 | 2,700 |
| Whole picture | 100,000-300,000 | 1-3 million | 199,842 |
| Draw calls per picture | under 150 | under 1,500 | 107 |

The phone and PC columns are starting targets, not measurements: check them on your real phone in step 14. Triangles in the last rows are counted by Godot with shadows included.

**Cheaper without looking worse:** join still things that share a material; use `MultiMeshInstance3D` for hundreds of the same thing; let Godot make lower-detail versions on import; hide small things far away (`visibility_range_end`: grass 25 m, small props 40 m); let fog hide the cut.

## 4. Colour and textures

Three ways, from cheap to rich:
1. **Colours in the mesh** (used here). No texture, no stretching, tiny files. The surface shader adds grain by world position, so no seams either.
2. **One palette picture** for the whole game, 64 x 64 px, every face points at one colour square. Most free packs work like this. Change the picture and the whole game changes mood.
3. **Full textures:** colour, normal, roughness. 512 px for props, 1024 for the hero, 2048 only for something that fills the screen. Keep the same density everywhere: about 256-512 px per metre.

| Material | Roughness | Metallic | Note |
|---|---|---|---|
| Cloth, earth, plaster | 0.9-1.0 | 0 | |
| Wood, stone | 0.7-0.9 | 0 | |
| Skin, clay | 0.5-0.7 | 0 | |
| Plastic, wet stone | 0.2-0.4 | 0 | |
| Painted metal | 0.4-0.6 | 0 | paint is not metal |
| Bare metal | 0.2-0.5 | 1 | needs something to reflect: a sky or a probe |

Never pure black (keep above 5%) or pure white (below 85%): light has nothing to work with.

## 5. Import

- Use **glTF** (`.glb`). It carries sizes, colours, bones and animations. *Measured:* the walker went out to a `.glb` (292 KB) and back in with the same height (1.83 m), the same 1,678 triangles, its colours and all 4 animations.
- Names tell Godot what to do: `-col` adds collision, `-colonly` is collision with nothing to see, `-loop` makes an animation loop, `-noimp` is left out.
- Make an inherited scene of the imported file and add your own nodes there, so a new export never deletes your work.
- Textures: VRAM compressed for 3D, mipmaps on. Pixel-look textures: nearest filter, no compression.

```
assets/3d/people/walker.glb      art/style_3d.gd         one style, locked
assets/3d/props/crate_a.glb      art/surface.gdshader    one shared material
assets/3d/nature/pine_a.glb      CREDITS.md              one line per download
```

## 6. A test for every model

`tests/test_art.gd` checks each one without a screen: height within 12 cm, lowest point at the floor, triangles within budget, at most 2 materials, no face looking the wrong way. Copy it and add one line per model. It can't say if a model is beautiful: a person must look (24 section 8).

## Ready prompt (step 7, a batch of models)

```
Build it: a batch of 3D models for {GAME}: {LIST, at most 8}.
Read 24, 25, 26, STYLE-LOCK.md. Way: {code / this pack: LINK / my .glb files in FOLDER}.
1. For a pack: read its licence page, tell me the licence, write CREDITS.md. Not CC0 or not clear: stop and ask.
2. Metres, origin at the feet, facing -Z, the shared material, simple collision shapes.
3. Add every model to tests/test_art.gd: height, feet on the floor, triangles, materials.
4. Put all of them in one test scene next to the hero and a 2.1 m door. Report the numbers and "how it looks: not checked" unless you have a screen.
```
