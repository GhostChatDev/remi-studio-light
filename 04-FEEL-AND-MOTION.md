# Game feel and motion

Game feel is how the game feels in your hands: the jump, the hit, the camera. It is the difference between "a game" and "a game I can't put down". It matters more than art.

**3D space games:** the numbers below are for 2D (px, px/s, tiles). For metres, axes and the measured 3D walking numbers, read [20-3D-FOUNDATIONS.md](20-3D-FOUNDATIONS.md) first.

**Rules:**
1. Every feel number is one named constant with a unit (`JUMP_HEIGHT_TILES = 3.5`) and is listed in `FEEL.json`. No magic numbers hidden in code.
2. Movement runs in `_physics_process` at a fixed 60 steps a second. Never tie speed to the frame rate.
3. Change **one number at a time**, by 10-20%, then play. Write what you changed in BUILD-LOG.md.
4. Measure, then look. A headless test (or the playtest tool) prints the real jump height and times. Then a human plays it and says how it feels.
5. Juice can be turned down: a "screen shake" and "flashes" setting (see 10 menus).

All numbers below are **starting points** for a 2D action game. Units: tiles (T) and seconds (s). With 16 px tiles, 1 T = 16 px; with 64 px tiles, 1 T = 64 px. They fit a hero of about 1.5 tiles (24 px with tiles of 16). **Is your hero 3 or 4 tiles tall, count in body heights:** 3 to 5.5 a second for the run, 1.6 to 2.1 for the jump (36 §1). With 8 T/s and 3 T a hero of 240 px is a slow giant who can hardly jump.

---

## 1. Movement (running)

| Number | Start value | Range | What it changes |
|---|---|---|---|
| Max run speed | 8 T/s | 5-11 | How fast. Precision games 7-9, action 8-10, heavy/horror 3-5 |
| Time to full speed | 0.08 s | 0.03-0.2 | Snappy (low) vs weighty (high) |
| Time to stop | 0.06 s | 0.03-0.2 | Low = tight. High = ice. Keep stopping a bit faster than starting |
| Turn-around boost | 2x accel | 1.5-3x | Pressing the other way stops faster than letting go |
| Air acceleration | 65% of ground | 50-100% | Air control. 100% = full control (most players like it) |
| Air drag (no input) | 30% of ground decel | 0-60% | Keeps jumps flowing when you let go mid-air |

**How to make it from the numbers:**
```gdscript
const TILE := 16.0
const RUN_SPEED := 8.0 * TILE          # px/s
const ACCEL_TIME := 0.08               # s to full speed
const DECEL_TIME := 0.06               # s to stop
var accel := RUN_SPEED / ACCEL_TIME    # px/s^2
var decel := RUN_SPEED / DECEL_TIME

func _physics_process(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	var target := dir * RUN_SPEED
	var rate := accel if dir != 0.0 else decel
	if dir != 0.0 and signf(dir) != signf(velocity.x) and velocity.x != 0.0:
		rate = accel * 2.0              # turn-around boost
	if not is_on_floor():
		rate *= 0.65 if dir != 0.0 else 0.3
	velocity.x = move_toward(velocity.x, target, rate * delta)
```

**Curves, in words:** a linear ramp (move_toward) is easy and feels clean. For a heavier character, use a curve that is fast at the start and slow near max speed (lerp toward the target by a fixed fraction each step: `velocity.x = lerp(velocity.x, target, 1.0 - exp(-12.0 * delta))`; higher number = snappier).

**Analog stick:** with a stick, speed follows how far the stick is pushed (walk at half push). For precision platformers, snap to full speed above 50% push: players expect "on or off".

---

## 2. Jumping

Design the jump with **height** and **time to the top**, not with raw gravity. Then compute:

```
gravity      = 2 * height / (time_to_apex ^ 2)
jump_speed   = 2 * height / time_to_apex
```

Example: height 3.5 T = 56 px (16 px tiles), apex 0.36 s:
gravity = 2 x 56 / 0.1296 = 864 px/s^2, jump speed = 2 x 56 / 0.36 = 311 px/s.

| Number | Start value | Range | Notes |
|---|---|---|---|
| Jump height (full hold) | 3.5 T | 2.5-4.5 | A tile or two more than the tallest step you want |
| Time to apex | 0.36 s | 0.30-0.45 | Lower = snappy, higher = floaty |
| Fall gravity multiplier | 1.8x | 1.5-2.5 | Falling faster than rising feels great. Precision: 2-2.2 |
| Variable jump cut | rise speed x0.5 on release | 0.4-0.6 | A tap jumps low, a hold jumps high. Minimum jump about 1/3 of max |
| Apex hang | gravity x0.5 when abs(vy) < 40 px/s and jump held | 0.4-0.7 | A tiny float at the top for aiming the landing |
| Max fall speed | 1.6x jump speed | 1.3-2x | Stops falling from feeling uncontrolled |
| Coyote time | 0.10 s | 0.08-0.15 | Jump still works just after walking off a ledge |
| Jump buffer | 0.10 s | 0.08-0.15 | A jump pressed just before landing still happens |
| Corner correction | 4 px | 2-6 px | Hitting a ceiling corner by a few pixels slides you past it |
| Ledge nudge | 3 px | 2-4 px | Missing a ledge top by a few pixels pops you up onto it |

**Order inside one physics step** (gets coyote and buffer right):
1. Read input. If jump was just pressed, set `buffer_timer = JUMP_BUFFER`.
2. If on the floor, set `coyote_timer = COYOTE_TIME`; else count it down.
3. If `buffer_timer > 0` and `coyote_timer > 0`: jump (`velocity.y = -jump_speed`), set both timers to 0.
4. If jump released while rising: `velocity.y *= JUMP_CUT`.
5. Pick gravity: rising = normal, falling = x fall multiplier, near apex with jump held = x apex hang.
6. Apply gravity, clamp to max fall speed, `move_and_slide()`.

**Extras some games want:**
- **Double jump:** the second jump 70-90% of the first, resets fall speed to zero first.
- **Wall slide:** slide speed 25-35% of max fall; wall jump pushes away 6-9 T/s and locks horizontal input for 0.1-0.15 s (or players climb one wall).
- **Dash:** 0.12-0.2 s, distance 3-5 T, gravity off during the dash, 0.05 s of freeze at the start (feels powerful), cooldown or one per air time.
- **Landing:** a 2-4 frame "land" squash; no control lock (locks feel bad).

---

## 3. Combat

### Frame data (60 frames = 1 second)
Every attack has three parts. They are the same every time, counted in frames.
- **Startup (anticipation):** before it can hit. The "tell".
- **Active:** the hitbox is on. Only these frames can hit.
- **Recovery:** after. You are open to a counter.

| Attack | Startup | Active | Recovery | Total |
|---|---|---|---|---|
| Player light / jab | 3-5 | 2-4 | 8-12 | about 15-20 |
| Player heavy | 10-16 | 3-5 | 16-24 | about 30-45 |
| Player dash attack | 4-6 | 4-8 | 12-18 | |
| Enemy basic attack | 18-30 (0.3-0.5 s) | 3-6 | 20-40 | |
| Boss big attack | 30-60 (0.5-1.0 s) | 4-10 | 30-60 | |

- **Cancel windows:** let the player cancel recovery into a dodge or jump after about half the recovery. It feels responsive.
- **Combo window:** the next press counts if it comes within 0.25-0.4 s (buffer it during the active and recovery frames).
- **Hitbox = drawing.** The hitbox matches what is drawn on the active frames. Hurtboxes a little smaller than the body (players forgive enemy misses; they never forgive being hit by air).
- **Telegraph:** every enemy attack gives at least 0.25 s of warning (a flash, a sound, a wind-up pose). Bosses 0.5 s or more.

### Hit feedback (all at once, on the same frame)
| Effect | Light hit | Heavy hit | Kill / boss break |
|---|---|---|---|
| Hit-stop, crowds (the one table: 36 §3) | 2-4 frames (33-67 ms) | 6 frames (100 ms) | 8 frames + a slow-mo tail |
| Hit-stop, duels | 8-10 frames | 12 frames | 16 frames + a slow-mo tail |
| Hit flash (target white) | 1-2 frames | 2-3 frames | 3-4 frames |
| Screen shake (trauma add) | 0.15-0.2 | 0.3-0.4 | 0.5-0.7 |
| Knockback | 2-4 T/s, 0.1 s | 6-10 T/s, 0.2 s | launch |
| Particles | 4-8 sparks | 10-16 + a ring | big burst |
| Sound | hit + small whoosh | layered impact | impact + bass drop |
| Rumble (controller) | weak 0.3 for 0.08 s | strong 0.6 for 0.15 s | strong 1.0 for 0.25 s |

**Hit-stop in Godot:** pause the two fighters (set their `process_mode` or a `frozen` flag) for N physics frames, or set `Engine.time_scale = 0.05` for a short time and bring it back with a timer that ignores time scale: `get_tree().create_timer(0.08, true, false, true)` (the last argument ignores time scale). Do not stop the whole game for long: the UI and sound keep running.

**Hit flash:** a tiny shader on the sprite with a `flash` amount (0 to 1) that mixes toward white. Tween it from 1 to 0 over 2-3 frames.

### Being hit (player)
- **I-frames (invincible after a hit):** 0.6-1.0 s, shown by blinking (sprite visible 4 frames, hidden 4 frames) or by a transparent tint.
- **Dodge roll i-frames:** 8-14 frames inside a 20-30 frame roll. Recovery at the end so it is not spammable.
- **Knockback on the player:** short (0.15-0.25 s), with control coming back gently. Never knock the player into a pit with no warning (or make pits forgiving).
- **Damage:** small numbers on purpose. Hearts or 3-6 hits for a basic enemy contact, so health is easy to read.

---

## 4. Camera

| Setting | Start value | Notes |
|---|---|---|
| Deadzone (horizontal) | 10-15% of screen width | Inside it, the camera does not move. Godot: Camera2D drag margins |
| Deadzone (vertical) | Platformer: follow only on landing or when 30% off center | Stops the screen bobbing on every jump |
| Look-ahead | 15-25% of screen width toward facing/moving direction | Ease it in over 0.3-0.5 s; do not flip instantly on a turn |
| Smoothing | Godot position smoothing speed 5-8 | Lower = lazier. Too low and the player leaves the screen |
| Fall look-down | Pull down 20-30% after falling 0.3 s | So players see where they land |
| Room limits | Camera2D limits per room/area | Never show outside the level |

**Screen shake (trauma method):**
- Keep one `trauma` value from 0 to 1. Events add to it (see the table above), capped at 1.
- Each frame: `shake = trauma * trauma` (squared: small hits barely shake, big ones really shake). At 180 lines squared alone rounds a light hit to nothing: use `trauma * (0.4 + 0.6 * trauma)`.
- Push the picture along the blow first, let it swing back in 4 frames, and let the noise come in behind it (tested: `ActJuice`, 36 §3).
- Offset = `max_offset * shake * noise(time)` on x and y, and rotation `max_angle * shake * noise`. Use smooth noise (`FastNoiseLite`), never pure random every frame (jittery).
- Max offset: about 1.5-2% of screen height (16-20 px at 1080p, 3-4 px at 180p pixel art). Max angle 1-3 degrees (0 for pixel art: rotation breaks pixels).
- Decay: trauma goes down by 1.5-3 per second (a big shake is gone in about 0.3-0.6 s).
- The shake moves the camera `offset`, not its position, so it never fights the follow logic.
- **Setting:** a "screen shake" slider (0-100%) multiplies everything.

**Zoom punch:** on a big hit, zoom in 3-8% over 0.05 s and back over 0.2 s. Pixel art: only whole-number zooms or skip it.

**Pixel art camera:** smooth in floats, then round the final camera position to whole pixels. Turn on physics interpolation (Project Settings > Physics > Common) if you see jitter between physics and drawing.

---

## 5. Juice

Juice = small extra effects that make actions feel alive. Each one is cheap. Together they feel expensive.

| Juice | Starting numbers |
|---|---|
| Squash on landing | scale x1.2, y0.8 for 0.06 s, back over 0.1 s |
| Stretch on jump | scale x0.85, y1.15 at take-off, back over 0.12 s |
| Keep the feet planted | scale from the feet (sprite offset so the origin is at the feet) |
| Dust puffs | 3-6 particles on landing, running starts, turns; 0.2-0.4 s life |
| Speed lines / trails | when speed > 80% of max or dashing; trail of 3-5 ghost copies fading over 0.15 s |
| Freeze frames | see hit-stop; also 0.1 s on picking up a key item |
| Slow-mo | the last enemy of a wave or a boss kill: time scale 0.3 for 0.5-1.0 s, eased back |
| Pickups | pop up, magnet to the player within 1.5-2 T, a sparkle, a rising pitch sound for chains |
| UI | numbers count up, buttons squash 0.95 when pressed, health bar shows damage as a lagging chunk |
| Enemy death | flash, freeze, burst, a small "pop" of scale before vanishing |

**Limits:** effects never hide the player or danger. Cap particles (about 200 on phones). Each effect has one number to turn it down.

---

## 6. The 12 animation principles, for sprites

1. **Squash and stretch:** bodies squash on impact and stretch in fast moves. Keep the volume about the same (wider = shorter).
2. **Anticipation:** a small opposite move before the big one (crouch before a jump, pull back before a punch). It is also the gameplay tell.
3. **Staging:** each pose reads in silhouette. One clear action at a time.
4. **Straight-ahead vs pose-to-pose:** draw key poses first (pose-to-pose), then in-betweens. Effects like fire can be straight-ahead.
5. **Follow-through and overlapping action:** hair, capes, tails, ears keep moving after the body stops and lag behind when it starts. Cheap in code: a spring on those parts.
6. **Slow in, slow out:** motion eases at the start and end of a move. In Godot tweens use `TRANS_SINE` or `TRANS_QUAD` with `EASE_IN_OUT`. Exception: attacks snap fast in the middle (ease-out hard).
7. **Arcs:** limbs and jumps move along curves, not straight lines.
8. **Secondary action:** small extra motion that supports the main one (a blink in idle, a hand adjusting a hat).
9. **Timing:** fewer frames = faster and snappier. Hold strong poses longer (the attack's contact frame held 2-4 frames).
10. **Exaggeration:** push poses further than real life. Games read at small size and fast speed.
11. **Solid drawing:** the character keeps the same volume and size in every frame (check drift!).
12. **Appeal:** clear, pleasing shapes; the hero is easy to like at a glance.

**See it, do not guess:** `kit/look/film.sh <move>` lays every step of a move side by side and names the worst faults: no wind-up, sliding feet, a smear beside the blade (41 §9).

### Frame counts per action (pixel or drawn)
| Action | Frames | Speed | Key frames |
|---|---|---|---|
| Idle | 4-8 | 6-8 fps (0.6-1.2 s loop) | breathe up, breathe down, blink once in a while |
| Run | 6-8 | 10-14 fps (cycle about 0.5-0.6 s) | contact, down, passing, up (x2 for each leg) |
| Jump rise | 1-2 | held | stretched |
| Jump apex | 1-2 | held | tucked |
| Fall | 1-2 | loop | arms up |
| Land | 2-3 | 15-20 fps | squash, recover |
| Attack | 4-8 | 12-20 fps | 1-2 anticipation (held), 1-2 active (smear), 2-4 recovery |
| Hurt | 2-3 | 12 fps | recoil, hold |
| Death | 6-12 | 10-12 fps | hit, fall, bounce, still (or burst) |
| Dash | 3-4 | 15-20 fps | lean, stretch, smear |

**Sync animation to gameplay:** the attack animation's active frames ARE the hitbox frames. Drive both from the same `AnimationPlayer` track (a method call or a property track that turns the hitbox on and off). Never time them separately.

**Run speed vs animation:** feet should not slide. If you change run speed, change the run animation's speed scale too.

---

## 7. Input feel

- **Frame rate:** 60 fps as the target on all platforms; physics at 60 steps per second. Offer a 30 fps cap only on very weak phones.
- **Latency:** aim for less than about 100 ms from button press to screen. Read input in the physics step it is used in. Offer a V-Sync toggle on PC (V-Sync adds a frame or more of delay).
- **Every press counts:** `Input.is_action_just_pressed()` in `_physics_process` can miss a press when frames and physics steps don't line up. Use the jump buffer, or catch presses in `_unhandled_input` and store them until the next physics step.
- **Controller deadzones:** Godot's default action deadzone is 0.5, which is too big. Set move actions to 0.2-0.25. Use `Input.get_vector()` for sticks (round deadzone, no faster diagonals).
- **D-pad and stick both work** for movement and menus.
- **Rumble:** `Input.start_joy_vibration(device, weak, strong, seconds)`. Light hits: weak 0.2-0.4 for 0.08-0.12 s. Big hits: strong 0.6-1.0 for 0.2-0.3 s. A "vibration" toggle in settings. On phones, use short haptics only for big moments.
- **Touch:** buttons at least 48 px (better 72-96 px) in device pixels, placed where thumbs rest, never over the action. A floating stick (appears where the thumb lands) beats a fixed one. Give jump a slightly larger hit area than it looks. Touch has no "hover", and players can't feel buttons: show a press state.
- **Remapping:** every action can be remapped (keyboard and controller) in settings (see 08).

---

## 8. FEEL.json (the budget file)

```json
{
  "tile_px": 16,
  "run": { "max_speed_tps": 8.0, "accel_time_s": 0.08, "decel_time_s": 0.06, "air_accel_pct": 65 },
  "jump": { "height_tiles": 3.5, "apex_time_s": 0.36, "fall_gravity_mult": 1.8, "cut_mult": 0.5,
            "coyote_s": 0.10, "buffer_s": 0.10, "max_fall_mult": 1.6 },
  "combat": { "light": [4, 3, 10], "heavy": [12, 4, 20], "hitstop_steps": [2, 4, 6, 8],
              "iframes_s": 0.8, "enemy_telegraph_min_s": 0.3 },
  "camera": { "lookahead_pct": 20, "smoothing_speed": 6, "shake_max_px": 4, "shake_decay_per_s": 2.0 }
}
```
A headless test reads it and checks the game: jump the player on a flat floor and print the measured height and apex time; walk off a ledge and press jump at 0.09 s (should jump) and 0.12 s (should not); press jump 0.09 s before landing (should jump). If the measured number is off by more than about 5%, the game is wrong, not the file.

---

## 9. Tuning: from feelings to numbers

| Player says | Try this (one at a time) |
|---|---|
| "Floaty" | Fall gravity x1.8 -> x2.2; apex time 0.40 -> 0.34 s; less apex hang |
| "Heavy / sluggish" | Accel time 0.15 -> 0.08 s; jump apex lower; shorter attack startup |
| "Slippery" | Decel time down; turn-around boost up; air drag up |
| "Twitchy / hard to control" | Accel time up a bit; max speed down 10%; bigger coyote and buffer |
| "Can't make that jump" | Check the level first. Then jump height +0.25 T or run speed +5% |
| "Hits feel weak" | More hit-stop (+20 ms), hit flash, a lower-pitched impact sound, knockback +20% |
| "Unfair deaths" | Longer telegraph, smaller hazard hitboxes, camera look-ahead, shorter respawn |
| "Boring fight" | Fewer hp on enemies (fights 3-6 hits), more enemy variety, faster recovery for the player |
| "Camera makes me sick" | Less shake, no rotation, slower smoothing changes, bigger deadzone |

**Test routine for each feel change:**
1. Change one number in the constants and FEEL.json.
2. Run the headless feel test and the smoke test.
3. Play the same test room for 2 minutes. Write one line: better, worse or same.
4. Keep it or roll it back. Never stack 5 changes and guess which one helped.
