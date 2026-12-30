# Sound

Sound is half of game feel. A hit with no sound feels like a miss. A quiet room with good ambience feels alive.

Godot plays sound with `AudioStreamPlayer` (no position, for UI and music) and `AudioStreamPlayer2D` (fades with distance, for the world). Use `.ogg` for music and long loops, `.wav` for short effects (fast to start).

---

## 1. The sound list (SFX per category)

Make this list in step 9 for the game. Mark each: **must** (the game feels broken without it) or **nice**.

| Category | Sounds |
|---|---|
| **Player movement** | footsteps (3-4 variations per surface: stone, grass, metal, wood), jump, double jump, land (soft and hard), dash, wall slide (loop), slide, swim, climb |
| **Player combat** | swing/whoosh (light, heavy), hit (flesh, armor, shield), crit, block, parry, charge-up (loop + release), special, reload/cooldown ready |
| **Player state** | hurt (2-3 variations), low health (a soft heartbeat loop, never annoying), heal, death, respawn, level up, power-up |
| **Enemies** | per type: idle/noise, alert ("I see you"), attack tell (wind-up), attack, hurt, death; boss: intro roar, phase change, big attack tell |
| **World** | doors, switches, chests, breakable objects, platforms moving (loop), traps (tell + trigger), checkpoint, secret found |
| **Pickups** | coin (pitch rises in a chain), health, key, rare item (a special jingle) |
| **UI** | move/focus, confirm, back, error (not allowed), open menu, close menu, slider tick, toggle, purchase, notification |
| **Ambience** | per area: a base bed (wind, room tone, city hum), plus random one-shots (birds, drips, distant machines) every 3-12 s |
| **Music** | title, each area, combat, boss, victory sting, defeat sting, credits |
| **Voice (optional)** | grunts on jump/hit, short barks ("Got it!"), or a made-up gibberish language for dialogue blips |

## 2. Layering: one action, several parts

Big actions sound better as 2-3 short layers played together:
- **Attack = whoosh (the swing) + impact (on hit only) + tail (a short ring or debris).**
- **Jump = effort (cloth/voice) + push-off (foot).**
- **Explosion = crack (start) + body (boom) + tail (rumble, debris).**
- **Landing = thud + small dust/gravel.**

Rules:
- The impact plays on the **same frame** as the hit-stop starts.
- A miss plays only the whoosh. Players hear the difference between hit and miss.
- Low frequencies for heavy things, high for light and fast things.

## 3. Variation: never the same sound twice in a row

- **Pitch:** random between 0.92 and 1.08 (about plus or minus 8%). Footsteps 0.95-1.05. UI sounds: no variation.
- **Volume:** random plus or minus 1-2 dB.
- **Pool:** 3-5 recordings of common sounds (footsteps, hits), picked at random with no repeat.
- **Godot:** `AudioStreamRandomizer` does all three: add several streams, set `random_pitch` (1.08 means up to 8%) and `random_volume_offset_db` (2.0).
- **Pickup chains:** each pickup within 0.5 s of the last raises pitch by one semitone (x1.059), up to 8 steps, then resets. Very satisfying.
- **Limit copies:** at most 3-4 of the same sound at once (`max_polyphony` on the player node); the same sound cannot restart within 30-50 ms. Twenty coins at once must not be twenty times louder.

## 4. Volume levels and mixing targets

Work in dB. 0 dB is the loudest a bus may go. Lower = quieter (-6 dB is about half as loud to the ear's sense of level).

**Bus levels to start with:**
| Bus | Start level | Notes |
|---|---|---|
| Master | 0 dB, with a Limiter at -1 dB | Nothing ever clips |
| Music | -8 dB | Under the effects; the player must hear dangers |
| SFX | -2 dB | The important sounds |
| UI | -6 dB | Clear but not sharp |
| Ambience | -14 dB | Felt more than heard |
| Voice | -2 dB (if any) | Ducks music when someone speaks |

**Targets:**
- Peaks never above -1 dBFS on the Master (the Limiter makes sure).
- Loudness of the whole game playing: about -16 LUFS for phones and Web, about -18 to -23 LUFS on PC and consoles (measure a recording of 1 minute of play with a free loudness meter). Not exact science: compare with games you like, by ear, at the same volume.
- **Priority:** player actions and danger tells > enemy attacks > pickups > UI > ambience > music.
- Long sounds (loops) quieter than short sounds. A loop that is too loud gets tiring in 30 seconds.
- Mix on cheap earbuds AND speakers AND a phone speaker. Phone speakers drop the bass: important sounds need some mid/high content.

**Godot settings sliders:** the slider is 0-100%, the bus uses dB:
```gdscript
func set_bus_volume(bus_name: String, percent: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(idx, linear_to_db(clampf(percent / 100.0, 0.0001, 1.0)))
	AudioServer.set_bus_mute(idx, percent <= 0.0)
```

## 5. Godot audio buses

Set up once in step 1 (the bus layout is saved as `default_bus_layout.tres`):
```
Master   (Limiter: ceiling -1 dB)
├── Music     (Compressor with sidechain from Voice/SFX for ducking, optional)
├── SFX       (optional light Compressor)
├── UI
├── Ambience  (optional Reverb for caves/halls, switched per area)
└── Voice     (optional)
```
- Every sound player sets its `bus` property. A sound on Master directly is a bug.
- The settings menu has sliders for Master, Music, SFX (and UI, Ambience, Voice if the game has many sounds).
- **Pause menu:** lower Music by 6-10 dB and add a low-pass filter (AudioEffectLowPassFilter at about 800-1200 Hz) on the Music and SFX buses. Feels pro, costs nothing.
- **Web:** browsers block sound until the first click or tap. Start the music after the first input (the title screen "press any button" is perfect).

## 6. Ducking (making room)

- When a voice line, a boss roar or a big sting plays, music goes down 4-8 dB.
- Attack (how fast it goes down): 30-80 ms. Release (how fast it comes back): 300-600 ms.
- Simple way: a tween on the Music bus volume. Pro way: a Compressor on the Music bus with its sidechain set to the Voice bus.
- Never duck so often that the music "pumps" all the time.

## 7. Music

- **Loops:** each area track loops cleanly (60-150 s is common). The loop point must have no click: cut on a beat, or use the loop settings in the import (`loop` on, `loop_offset`).
- **Tempo by genre:** precision platformer and runner 120-160 BPM; action 130-170; horror: no steady beat, drones and silence; farming 80-110; puzzle 70-100; menus slower than gameplay.
- **Intensity layers (stems):** one track split into layers that play in sync: (1) pads/ambient, (2) melody, (3) drums, (4) combat percussion. Explore = 1+2; enemies near = add 3; boss = all. Fade layers in/out over 1-2 s.
- **Godot 4.3 and newer:** `AudioStreamSynchronized` plays stems in sync, each with its own volume. `AudioStreamInteractive` switches between clips on the beat or bar with transitions. For simpler games: two `AudioStreamPlayer` nodes and crossfade over 1-2 s.
- **Stings:** victory (2-4 s), defeat (2-3 s), secret found (1-2 s), level up (1-2 s). They duck the music briefly.
- **Silence is a tool:** in horror and big story moments, remove music completely. Ambience keeps the world alive.
- **Never:** music from other games or popular songs, even as a placeholder (placeholders leak into releases).

## 8. Adaptive music, simple rules
| Game state | Music |
|---|---|
| Menu / title | title track |
| Exploring, safe | layers 1+2 |
| Enemy alert / combat | add drums within 1 bar, or crossfade to the combat track in 1-2 s |
| Combat ends | wait 3-5 s (no flicker), then fade back over 2-4 s |
| Low health | low-pass the music slightly (cutoff 2-4 kHz), heartbeat layer |
| Boss | boss track, phase 2 adds a layer or switches to a variation |
| Pause | music -8 dB + low-pass |

## 9. UI sounds
- Short (50-200 ms), soft, no reverb tail. The same family of sounds across the whole UI (same instrument or texture).
- **Move:** very quiet tick. **Confirm:** bright, rising. **Back:** lower, falling. **Error:** short, dull, never harsh.
- Holding a direction in a menu repeats the move sound: limit it to every 80-100 ms.

## 10. Sound prompts (for an AI sound tool)

Use these with a sound tool when Ghost Code offers one. Short, concrete, with the length and "no music" or "no voice" where needed. Always describe; never name a game, film or artist.

**Sound effect**
```
Game sound effect: {what happens}, {material/size}, {feel: punchy / soft / crunchy / magical},
{length: 0.3 s}, dry (no reverb), no music, no voice, clean start, quick fade at the end.
```
Examples:
- "Game sound effect: a small paper kite catching a gust of wind, soft fluttering whoosh, light and airy, 0.6 s, dry, no music."
- "Game sound effect: a heavy punch landing on a metal-armored robot, deep thud with a metallic clank, punchy, 0.4 s, dry, no music, no voice."
- "Game sound effect: coin pickup, bright short chime, cheerful, 0.2 s, dry."
- "Game UI sound: menu confirm, soft wooden click with a rising sparkle, 0.15 s, dry."
- "Game ambience loop: windy cliff top, steady wind with distant seagulls and creaking wood, 30 s, seamless loop, no music."

**Music**
```
Instrumental game music loop for {place/moment}, {mood words}, {tempo: 120 BPM}, {instruments},
{length: 90 s}, seamless loop, no vocals, {intensity: calm exploring / tense combat / boss}.
Original composition.
```
Examples:
- "Instrumental game music loop for a cozy cliff town at sunset, warm and hopeful, 95 BPM, acoustic guitar, soft accordion, light hand percussion, 90 s, seamless loop, no vocals."
- "Instrumental boss battle music, urgent and heroic, 160 BPM, driving drums, distorted bass synth, brass stabs, 120 s, seamless loop, no vocals."
- Stems: ask for the same track several times "drums only", "pads only", same tempo and key (check they line up; often they will not, then use crossfades instead).

**Voice**
```
Short game voice line, {character: young, brave courier, female/male/neutral}, {emotion: determined},
says: "{line}", {style: clear, close mic, no reverb}, {length}.
```
Or for grunts: "Short game voice effort sound, young adult, jumping, light grunt, 0.3 s, no words, dry."
For made-up "gibberish" dialogue blips: "Very short cute voice syllable, high pitch, playful, 0.1 s, no real words, 6 variations."

**After making sounds:** listen to every file. Trim silence at the start (a late sound feels like lag). Normalize peaks to about -3 dBFS before import; set real levels with buses and `volume_db`, not by editing files again and again. Check the tool's licence lets you use the sound in a sold game (see 10).

## 11. The sound pass checklist (step 9)
- [ ] Every "must" sound from the list exists and plays at the right frame (impacts on the hit frame).
- [ ] Every sound player has a bus. Nothing plays on Master directly.
- [ ] Footsteps, hits and swings use variation (pitch, volume, 3+ files).
- [ ] Same sound limited to 3-4 copies; pickup chains rise in pitch.
- [ ] Music loops without clicks; music changes with game state (explore, combat, boss).
- [ ] Pause lowers and muffles the music.
- [ ] Settings have Master/Music/SFX sliders that save; 0% really mutes.
- [ ] Web: sound starts only after the first input. Phone: respects the mute switch where the platform does.
- [ ] Nothing clips: the Limiter on Master, peaks under -1 dBFS.
- [ ] Played 5 minutes on earbuds and a phone speaker: no sound is tiring or too loud.
- [ ] Every sound's source and licence written in `CREDITS.md`.
- [ ] Report says: "Sounds were not heard by Ghost Code (no speakers): please listen." (Ghost Code cannot hear. You must.)
