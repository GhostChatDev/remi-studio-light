# 30. 3D interface, sound and speed: what to add to 12, 05 and 08 when the game has depth

*Measured* numbers come from `proof/relay-yard/` on a computer without a graphics card. **Nothing in this chapter has been checked on a real phone.**

## 1. Interface

Menus, sizes and focus are in 12 and don't change. New in 3D:
- **Outline every HUD text.** The background can be any colour. `RunGame.style_label` gives light letters a dark line of 7 px.
- **Scale with the screen:** `window/stretch/mode = "canvas_items"`, aspect `expand`. Without it our text was half as big at 1920 x 1080 as at 960 x 540. Nobody notices this at the size they work in: **look at two sizes.**
- **Signs in the world:** put them on a flat layer with `camera.unproject_position()`, clamp to the edge of the screen, hide them behind the camera (`is_position_behind`).
- **The talk button shows only in reach** (1.8 m) and is itself a touch button.
- **Crosshair only** if the player aims.
- **HUD off** on the title and during endings.
- **Settings a 3D game needs:** look speed, invert up and down, field of view (first person: 70-110), less motion, screen effects, camera shake. The proof game has language, music, sounds, effects, less motion and instant text. Look speed exists in code (21) but has no menu entry yet.

## 2. Sound with a place

- `AudioStreamPlayer3D` for things with a position, `AudioStreamPlayer` for music, interface and the hero.
- Two numbers matter: `unit_size` (full volume up to here) and `max_distance` (silent from here, and then it costs nothing).

| Sound | unit_size | max_distance |
|---|---|---|
| Small machine (the sweeper) | 1.5 m | 9 m |
| Campfire | 2 m | 12 m |
| Voice | 3 m | 18 m |
| Waterfall | 8 m | 50 m |
| Explosion | 15 m | 120 m |

- **You should hear danger before you see it.** Make its reach larger than the camera's view of it.
- Different floors, different steps. Pitch changes by 15% each time, so it never sounds like a machine gun.
- One quiet bed per place (sea, wind, room). Silence sounds broken.
- Rooms: an `Area3D` with its own audio bus and a little reverb.
- **Every sound here is made from maths** by `sound/make_sounds.gd`: 10 sounds, 1.6 MB, nothing to license. Good enough to find the timing. Replace them one by one when you have better ones.
- **Test sounds without ears:** every sound goes through one `play(id)` that also counts. The test asks "one jump, one jump sound". How it sounds is for you to judge.

## 3. Speed

60 pictures a second is 16.6 ms for everything. Look in this order, because this is the order in which games are slow:

1. **Too many pixels.** Phones first. Set `scaling_3d_scale` to 0.7-0.8: the 3D gets softer, the text stays sharp. Offer it as "Quality".
2. **Screen effects and glow.** Off on "Low".
3. **Shadows.** Shorter distance, smaller map (2048 on phones).
4. **See-through things** on top of each other: grass, smoke, water. Prefer solid shapes.
5. **Draw calls.** Join still things, share materials.
6. **Scripts.** Look at Godot's profiler before you guess.
7. **Triangles.** Last.

*Measured in Relay Yard at 1920 x 1080:* 107 draw calls, 199,842 triangles with shadows, 62 MB of picture memory, and 0.42 s to build the whole yard from code.

| | Low | Medium | High |
|---|---|---|---|
| 3D size | 0.7 | 0.85 | 1.0 |
| Shadows | 20 m, 1024 | 35 m, 2048 | 60 m, 4096 |
| Screen effects, glow | off | on | on |
| Grass | 30% | 60% | 100% |
| For | old phones, web | new phones | PC |

- **Renderer:** Compatibility for phones and the web (the proof game uses it), Forward+ for PC-only games that want more lamps and finer light.
- **First-time stutter:** show every effect once behind the loading screen, so its shader is ready.
- **Heat:** play 15 minutes on the phone, not 1. Offer 30 pictures a second.

## 4. Checklist

- [ ] HUD readable at 1280 x 720 and 3840 x 2160, on the brightest sky.
- [ ] Every danger can be heard with the eyes closed, and seen with the sound off (15).
- [ ] Low, Medium, High really change the frame time. Measured, with the numbers written down.
- [ ] 15 minutes on the weakest phone you support.

## Ready prompt (step 14, 3D)

```
Build it: speed and quality settings for {GAME}.
Read 30 and 08. First measure: draw calls, triangles, picture memory, script time, in the 3 heaviest places. Show me the table.
Then add Low / Medium / High from 30 section 3 and measure again. Change no models and no rules.
A real phone is my job: tell me which build to install, where to stand and which number to read.
```
