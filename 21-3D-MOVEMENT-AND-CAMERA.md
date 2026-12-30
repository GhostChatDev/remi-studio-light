# 21. 3D movement and camera: input, slopes, gravity, jump, camera limits, sensitivity, reduced motion

**Read this only when the brief's 1b Rules say `3D space`.** Scale, axes and layers are in [20-3D-FOUNDATIONS.md](20-3D-FOUNDATIONS.md). A 2D tiles game keeps 04 (px, px/s, seconds). A grid board has no gravity and no jump: skip this chapter.

Every number here was measured in the proof game `proof/relay-yard/` (Godot 4.7.2, headless, `--fixed-fps 60`). The tests are `tests/test_movement.gd` and `tests/test_yard.gd`. Units: metres, metres per second, seconds, degrees.

## 1. Input

| Action | Keyboard | Controller | Touch |
|---|---|---|---|
| move_left / right / forward / back | A D W S, arrows | left stick | left half: move stick |
| look_left / right / up / down | J L I K, mouse (captured) | right stick | right half: drag |
| jump | Space | A button | Jump button, bottom right |
| pause | P | Start | Pause button, top right |
| retry | R | Y button | Retry button, right side |

- Button actions are added in code with `device = -1`, so any controller works (20 section 2).
- A jump asked for in the air does nothing. A jump asked for while the controls are off (a finished run) does nothing. Both are tests. The air test starts a real jump, asks again 0.3 s later and checks the speed does not go back to 6 m/s (measured 1.75 -> 1.50 m/s); with the floor check removed it fails (0.00 -> 6.00 m/s).
- The touch buttons press the same actions as the keys (`Input.action_press`), so one code path serves keyboard, controller and touch. Tested: Jump reached 1.246 m, Pause pauses and resumes, Retry restarts a lost run.
- Pressing jump is read in `_physics_process`, the same fixed step as the movement, so it is never missed between frames.

## 2. Forward follows the view

The stick is rotated by the camera's yaw, so "forward" is where the camera looks.

- Measured: a real mouse move of -523.6 px turned the yaw to 1.5708 rad (90 degrees). Then forward moved the player (-2.500, 0.000) m in 0.5 s. The camera looked along (-1.000, 0.000). The two directions matched (dot product 1.0000).
- After the same turn, "right" walked along -Z (z -1.042 after 0.25 s).

## 3. Gravity and the jump (1.2 m high, 0.4 s to the top)

Pick the two numbers you want, then work out the rest. Do not tune gravity by hand.

```gdscript
const JUMP_HEIGHT: float = 1.2     # m
const JUMP_RISE_TIME: float = 0.4  # s to the top
const GRAVITY: float = 2.0 * JUMP_HEIGHT / (JUMP_RISE_TIME * JUMP_RISE_TIME)  # 15 m/s^2
const JUMP_SPEED: float = 2.0 * JUMP_HEIGHT / JUMP_RISE_TIME                   # 6 m/s
```

- Gravity is **15 m/s²**, not 9.8. Real gravity with a 1.2 m jump would take 0.49 s to the top. The shorter rise feels snappier.
- **Measured:** the top was reached in 24 frames = **0.400 s**. The height was **1.251 m**, 4.3% over 1.2 m. The step is 1/60 s, so each frame adds a little; the test allows 5%. If you need exactly 1.200 m, lower `JUMP_SPEED` slightly (we did not).
- The player lands back on the floor (feet 0.001 m from the start height).
- Not in this yard: coyote time, jump buffer, a shorter jump when you let go, a stronger gravity on the way down. *Hollow Tor* (`proof/arcade/games/warden/scripts/war_mover.gd`) has all four: 7 steps after the edge, 10 steps kept, 45 % of the rise left when you let go, gravity 21.5 up and 29 down (m/s²). It also climbs edges up to 2.2 m and glides.
- **Why 1.2 m:** it clears a 0.6 m box (the game's hazard) with room to spare and not a 2.5 m wall. Change it only with the level (11).

## 4. Slopes

The ramp is 15 degrees, 2 m wide and 4 m long.

- Measured: walking up it for 0.67 s lifted the feet to 0.406 m while the flat speed stayed 5.000 m/s and `is_on_floor()` stayed true.
- Measured: standing still on it for 1 s moved the feet 0.0000 m. The player does not slide.
- The default `floor_max_angle` of `CharacterBody3D` is 45 degrees, so a 15 degree ramp needed no setting. We did not test 30, 45 or steeper slopes, stairs or the speed on a downhill.
- A player that walks up a slope keeps its flat speed (the climb is extra). If your game wants the slope to slow the player, that is a design choice we did not build.

## 5. Camera limits

- **Pitch** is clamped to -60 degrees (down) and +30 degrees (up). Measured: a huge look up stopped at 30.0 and a huge look down at -60.0. The camera never flips over.
- **Yaw** wraps inside -180..180 degrees (`wrapf`), so it never grows without end.
- **Walls:** the 3 m arm shortens to 0.592 m in a corner and comes back to 3.000 m in the open (20 section 4).
- The camera turns only from real mouse moves, the right stick and the touch drag. A mouse move copied from a touch is ignored (20 section 5).

## 6. Sensitivity

- Mouse and touch: `radians = pixels x base x sensitivity`. Base: 0.003 rad/px (mouse), 0.005 rad/px (touch). Stick: 2.5 rad/s at full push.
- `set_sensitivity(value)` clamps the multiplier to **0.25 .. 4.0**. Measured: 2.0 turned twice as far as 1.0 (-0.600 vs -0.300 rad for 100 px); 100 gave 4.0; 0 gave 0.25.
- Let the player change it in the settings menu (12) and save it with the other settings (08). The proof game has the code but no menu yet.

## 7. Reduced motion

- With `reduced_motion = true` the stick turns the view at **half speed**. Measured over 0.5 s at full stick: 1.250 rad normal, 0.625 rad reduced.
- Mouse and touch stay direct: the player's hand sets the speed, so they are not a risk.
- The proof game has no shake, bob or field-of-view change, so there is nothing more to turn off. When you add them, put each one behind this same flag (15).
- Not checked: any real person with a motion problem. This is a rule from 15, built and measured, not a medical claim.

## 8. The tests

`test_movement.gd` (25 PASS lines, counted with `grep -c "^PASS"`): jump height and time, landing, no air jump, no jump with controls off, the 90 degree turn, right after the turn, ramp climb, no slide, both pitch limits, yaw wrap, sensitivity (x2, both clamps), reduced motion. We also took the jump out of `player.gd`: the two jump checks failed (0.000 m), then passed again with it back.

**Not proven here:** how it feels with a real controller or phone, a real phone press on the touch buttons, steep slopes, moving platforms. Coyote time and a jump buffer run in *Hollow Tor* (section 3), but no person has felt them yet.
