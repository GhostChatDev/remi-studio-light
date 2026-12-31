# 27. 3D light and effects: sun, night, fog, lamps, particles, screen effects

Light is the cheapest way to make a small game look expensive. The two pictures below are the same yard, the same models and the same materials. Only the light changed (`set_night` in `proof/relay-yard/art/yard_art.gd`).

![Relay Yard, evening](design/proof/relay-yard-01-title.webp)
![Relay Yard, night, the light was kept](design/proof/relay-yard-04-ending-kept.webp)

## 1. Build the light in this order

Look after every step. Stop when it looks right.
1. **Sky** colours. They decide the mood, and the fog copies them.
2. **Ambient:** the colour of the shadows. Choose the opposite of the sun: warm sun, cool shadows.
3. **Sun:** one `DirectionalLight3D`. From the side or from behind (30-60 degrees off the view). Light from straight behind the camera is flat.
4. **Fog:** the colour of the sky at the horizon. It gives depth and hides the end of the world.
5. **Lamps:** a few `OmniLight3D` with a meaning: home, danger, goal.
6. **A weak fill** near the camera if faces get lost, with `light_specular = 0`.
7. **Glow and screen effects**, last and least.

| Time | Sun colour, energy | Ambient colour, energy | Fog colour, density | Says |
|---|---|---|---|---|
| Morning | `#ffe2bd` 1.5 | `#a9b8e0` 0.7 | `#e6dcc6` 0.012 | hope, start |
| Noon | `#fff6e6` 1.6 | `#a8c0dc` 0.75 | `#cfe6ea` 0.006 | safe, busy |
| Evening (the game) | `#ffbe78` 1.9 | `#5f74b8` 0.8 | `#e8ab80` 0.013 | longing |
| Night (the endings) | `#8fa8ff` 0.12 | `#5f74b8` 0.42 | `#141a33` 0.013 | danger, or closeness by a lamp |
| Fog | `#e8e0b8` 0.4 | `#4a6a70` 0.25 | `#b9c6a8` 0.024 | lost |

**Changing the time of day:** move all of it together: sun, sky, ambient, fog. We first darkened only the brightness of the sky, and the night came out brown. Night needs its own blue colours.

## 2. Light that helps the player

- The brightest, warmest spot on the screen is **where to go**.
- Red light belongs to danger only. The sweeper has a small red lamp in front, so you see it come round a corner.
- Pickups carry their own light (energy 1.6, reach 3.5 m): you find the key in the corner of your eye.
- Never hide a hole or a danger in the dark without a second sign: an edge, a sound, a movement.

## 3. What light costs

- **One sun with shadows.** Shadow distance 40-60 m, not the default 100: sharper and cheaper. We use 45 m.
- **Lamps without shadows.** Turn shadows on for at most 1-2 near the player.
- In the Compatibility renderer each object takes light from at most 8 lamps (a project setting). Big floors made of one mesh reach that first: cut them into pieces of 4-8 m or use fewer lamps.
- **Baked light** (`LightmapGI`) is for still places on weak phones: beautiful and cheap to run, but slow to work with. Use it when the level is final. Not used in any of our games, the arcade too, so not proven here.

## 4. Effects (particles)

An effect says "that counted". Three parts, all short:

| Event | Flash (0-0.1 s) | Burst (0.2-0.6 s) | Rest (0.5-1.5 s) |
|---|---|---|---|
| Pick up | the thing grows 1.2x | 20-40 warm sparks, up | a few drift down |
| Land | - | 8-12 dust balls, sideways | shrink away |
| Hit | white for 2 frames | 10-20 bits, away from the hit | smoke, 3-5 |
| Magic | ring grows to 1.5 m | sparks along the ring | glow fades |
| Gate opens | lamp to 100% in 3 s | - | hum, light stays |

- **Shrink particles instead of fading them.** See-through layers are the slowest thing on a phone, and shrinking works in every art style.
- `CPUParticles3D` runs everywhere, up to a few hundred at once. `GPUParticles3D` for thousands on PC.
- At most 3 effects at the same moment. If everything sparks, nothing does.
- Weather: a box of particles that follows the camera, 8-12 m around it, not over the whole level.
- 2D: the same table with `CPUParticles2D`, sizes from 04.

## 5. Screen effects

They live in one file, `art/screen.gdshader`, under the HUD, so text stays sharp. Rules:
- One main effect per style (25). Two fight each other.
- **Always a setting to switch them off** ("Screen effects" on the title). *Tested:* everything in the group hides and the game goes on.
- Flashes: never more than 3 per second, and none that fill the screen (15).
- Blur never touches the thing the player must read.

## 6. Checklist

- [ ] The squint test (24) passes in the darkest corner.
- [ ] Shadows have a colour, not black.
- [ ] The far end of the world disappears in fog.
- [ ] Warm light means one thing, red light means one thing.
- [ ] Effects off, glow off: still playable.
- [ ] Looked at on a phone in daylight. Dark games disappear there.

## Ready prompt (step 7 or 13)

```
Build it: the light for {AREA} in {GAME}. Mood: {ONE LINE FROM THE COLOUR SCRIPT}.
Read 24, 27 and STYLE-LOCK.md. Follow the order in 27 section 1. Change light only, no models.
Give every number a name in one place. Add a settings switch for screen effects and glow if there is none.
Tell me 3 places to stand and what I should see. Say "how it looks: not checked" if you have no screen.
```
