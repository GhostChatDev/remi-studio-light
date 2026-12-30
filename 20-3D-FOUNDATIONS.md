# 20. 3D foundations: scale, axes, units, scenes, collision layers

**Read this only when the brief's 1b Rules say `3D space`.** A 2D tiles game keeps px, px/s, seconds and tiles (04, 08). A grid board uses cells. This chapter is for metres.

Everything here was built and measured in the proof game `proof/relay-yard/` (Godot 4.7.2, typed GDScript, Compatibility renderer). Its headless tests run on every push in the Proof Checks workflow. Nothing in this chapter is advice we did not run.

## 1. One unit is one metre

- **1 Godot unit = 1 metre.** Write every 3D number in metres, metres per second, seconds and degrees, with the unit in the constant's comment.
- **Put a 1 m reference cube in every graybox room.** It shows the scale at a glance and catches a model imported 100 times too big.
- **Human scale:** the proof game's player is a 1.8 m capsule with a 0.3 m radius. Doors, ramps and corridors are sized against it.

| Thing | Proof game value | Why it works |
|---|---|---|
| Player capsule | 1.8 m high, 0.3 m radius | Adult height; walls stop its centre 0.3 m from the face (measured) |
| Run speed | 5.0 m/s | Measured: 5.000 m in 1 s at full speed |
| Reach full speed / stop | 0.1 s / 0.1 s | Measured: 6 frames (0.100 s) from rest to 5 m/s, 6 frames to a stop |
| Gravity | 9.8 m/s² | Real gravity; jump numbers come in 21 |
| Yard | 12 x 12 m | Crossed in about 2.4 s at 5 m/s |
| Ramp | 15 degrees, 2 m wide, 4 m long | In the room; climbing it is not tested yet (21) |
| Corner wall | 2.5 m high L shape | Taller than the camera pivot, so it blocks the camera |
| Camera arm | 3.0 m SpringArm3D, pivot 1.5 m above the feet | Measured: 3.000 m in the open, 0.592 m in the corner |

All of these numbers live in the game's `FEEL.json` and as named constants in the scripts (the same rule as 04).

## 2. Axes

Godot's 3D axes: **+X is right, +Y is up, -Z is forward.** A camera and a `Node3D` look down their own -Z.

- **Move on X and Z, never on Y.** Y is for gravity and jumps. A stick's `y` (down is +) maps to +Z, so pushing up moves the player to -Z, forward.
- **Rotate the stick by the camera's yaw**, so "forward" means "where the camera looks". From the proof game's `player.gd`:

```gdscript
var stick := read_move()
var dir := Vector3(stick.x, 0.0, stick.y).rotated(Vector3.UP, view_yaw)
var target := dir * RUN_SPEED
```

- **Diagonals:** `Input.get_vector()` already clamps the stick to length 1. When you add a second source (touch), clamp the sum again with `limit_length(1.0)`. Measured: a diagonal covered 5.000 m in 1 s, the same as straight (ratio 1.0000).
- **Turns:** the proof game keeps yaw and pitch as two numbers in radians (`wrapf` the yaw, `clampf` the pitch to -60..30 degrees) and sets `rotation = Vector3(pitch, yaw, 0.0)`. Measured: a 100 px mouse move turned the yaw by exactly -0.300 rad. We did not compare this with other ways of turning.
- **Controllers:** made in code, a joypad event uses device 0 unless you set `device = -1` (all controllers, as the Input Map editor does). Measured: without it, a second controller (device 1) moved the player 0.000 m; with it, 2.500 m in 0.5 s.

## 3. Scenes

The proof game keeps scenes small and builds the test room from code:

```
proof/relay-yard/
  project.godot          Compatibility renderer, 60 physics ticks per second
  main.tscn              one Node3D with yard.gd
  FEEL.json              every number above
  scripts/yard.gd        floor, edge walls, ramp, corner wall, reference cube, light
  scripts/player.gd      CharacterBody3D: capsule, movement, gravity
  scripts/camera_rig.gd  pivot -> SpringArm3D -> Camera3D, mouse and stick look
  scripts/input_setup.gd every action with a key and a controller axis
  scripts/touch_controls.gd left half move stick, right half look drag
  tests/test_yard.gd     headless tests (godot --headless --fixed-fps 60 -s tests/test_yard.gd)
```

- **A graybox from code is fine.** Boxes and capsules made in `_ready()` are easy to measure and to change in one pull request. Later steps can move pieces into `.tscn` files; keep the sizes in constants either way.
- **The camera rig is its own node with `top_level = true`.** It follows the player's position in `_physics_process`, so it never inherits the player's rotation.
- **Commit the `.uid` files** that Godot 4.4 and newer writes next to each script, and ignore `.godot/` and `build/` (08).

## 4. Collision layers

Name the layers once and use the same numbers everywhere. The proof game uses two:

| Layer | Bit value | Who is on it | Who checks it (mask) |
|---|---|---|---|
| 1 world | 1 | floor, walls, ramp, cube (`StaticBody3D`) | player, camera arm |
| 2 player | 2 | the capsule (`CharacterBody3D`) | nobody yet |

```gdscript
# player.gd
collision_layer = 2   # layer 2: player
collision_mask = 1    # bumps into layer 1: world
# camera_rig.gd
arm.collision_mask = 1
arm.add_excluded_object(player.get_rid())
```

- **The camera arm checks only the world** (mask 1) and excludes the player. With that setup it measured 3.000 m in the open, so the capsule never shortened it. We did not test the arm without the exclusion.
- **The arm uses a 0.2 m sphere shape.** With it, the arm measured 0.592 m in the corner and 3.000 m back in the open. We did not compare it with a plain ray.
- **Walls stop the player at the capsule's radius.** Measured: walking into a wall face at z = 4.8 for 2 s stopped the player's centre at z = 4.500 (4.8 - 0.3), with 0.000 m/s left into the wall.

## 5. Tests that prove the foundations

Run them headless with `--fixed-fps 60`, so every frame is exactly 1/60 s and the numbers repeat on every run. The proof game checks:

1. Every action has a key and a controller axis; the touch controls are in the scene.
2. Real input moves the player: the W key, the left stick and the touch stick each moved it 2.500 m in 0.5 s, in the right direction.
3. 5 m in 1 s at full speed, within 5% (measured 5.000 m).
4. A diagonal is no faster than straight (measured ratio 1.0000).
5. A wall stops the player (measured z 4.500 against a face at 4.8).
6. The camera arm is 3 m in the open, gets shorter in a corner (0.592 m) and comes back (3.000 m).
7. A mouse move copied from a touch does not turn the view or capture the mouse.

**Headless trap:** with no screen, Godot always reports the mouse as visible, even right after you set `MOUSE_MODE_CAPTURED` (measured: mode 0). Test your own "capture asked for" flag instead of `Input.mouse_mode`.

**Not proven here:** how the room looks on screen, a real phone, a real controller, and climbing the ramp. Movement feel beyond walking (jump, slopes, camera limits) is in 21.
