# 28. 3D characters and animation: parts or bones, walk without sliding, blending, faces

For live 3D characters. 2D sheets are in 19; the ideas about anticipation and timing in 04 and 19 are the same here. *Measured* numbers come from `proof/relay-yard/` (parts) and `proof/arcade/` (bones: *Last Lantern*, *Hollow Tor*).

## 1. Parts or bones?

| | Separate parts | Skeleton (bones) |
|---|---|---|
| What it is | arm, leg, head are own nodes that turn | one skin bent by `Skeleton3D` |
| Looks like | toy, puppet, robot, low-poly | real bodies and cloth |
| Make it with | code or any model tool | Blender, or a pack with bones |
| Proven here | yes: `art/people.gd` and `art/moves.gd` | yes, made by code: `proof/arcade/kit/rig`, 27 bones, 10 people, 77 clips (33). A body from Blender or a pack: no |

Start with parts for a first game and for styles 1, 3, 4, 5, 9 and 10. Coats, sleeves and boots hide the joints, which is why everybody in *Relay Yard* wears them.

The part tree, the same for everyone, so **one set of animations fits all**:
```
Hips
  Coat        Head
  ArmL  ArmR (Lantern)
  LegL  LegR
```
The walker and Odrun share every animation. Different sizes and widths come from the numbers in `WALKER` and `ODRUN`.

## 2. The moves a hero needs

| Move | Length | Loop | Key poses |
|---|---|---|---|
| idle | 2.5-4 s | yes | breathe: hips 1-2 cm, arms a little late |
| walk / run | 0.5-1.0 s per 2 steps | yes | legs apart, pass, legs apart, pass |
| jump up | the rise time (0.4 s) | no | arms up, one knee up |
| fall | - | yes | arms out, legs reach down |
| land | 0.1-0.2 s | no | squash, dust, sound |
| talk | 1.5-2 s | yes | one hand, head tilts |
| use | 0.3-0.5 s | no | reach, touch, back |
| attack | 0.4-0.8 s | no | ready, fast, hold, back (19) |

Make them in this order: idle, run, jump. Play the game with only those for a day.

## 3. No sliding feet

Sliding feet are the first thing that makes 3D look cheap. The rule:

`animation speed = speed on the ground / metres per cycle`

`Moves.STRIDE` is 2.6 m per cycle. At 5 m/s the walk plays 1.92 times as fast; at half speed, half as fast. The footstep sound fires every 1.3 m walked (half a cycle), not by a timer, so sound and foot agree at every speed.

## 4. Changing from one move to another

- **Blend 0.1-0.2 s** (0.15 here). Start a jump with less than 0.1 s, or the button feels slow.
- **The rules decide, the animation follows.** The player script never waits for an animation. `YardArt` looks at speed and floor and picks the move.
- **Turning:** the body turns to where it goes in about 0.15 s. The controls turn at once.
- For more than about 6 moves, use an `AnimationTree` with a state machine and a blend space for walk and run. None of our games uses one, so it isn't proven here. The arcade games let the rules say the clip and the place in it, and a script sets the bones: `RigBody3.pose("jab_l", "startup", 0.5)`, blending in 4 steps (33 section 3).
- Things held in the hand hang from the hand node: the lantern is a child of `ArmR`, with its light.

## 5. Life for free

Small code movements, on top of any animation:
- **Look at you:** Odrun turns to the player within 4 m, slowly. Before that he looks out to sea. That is his story, without a word.
- **Follow late:** coat hem, scarf, tail and ears arrive 0.1-0.2 s after the body. With bones they are chains with a little weight (`kit/rig/rig_tails.gd`), pushed out of the legs.
- **Breathing at different speeds** for each person, or a crowd looks like one machine.
- **A friend who follows:** the fox keeps 1.5 m, has no collision, and can't be lost or hurt.
- **Blink** every 3-6 s for 0.1 s if the eyes are visible.

## 6. Faces and talking

At 3 m from the camera nobody sees a mouth. Spend the work on **head, hands and pauses**. If you go close (23 section 4), then: brows first, eyes second, mouth last. Two mouth shapes, open and closed, following the typed letters are enough for text games.

## 7. Characters from Blender or a pack

- Use one skeleton for all people and share the animations through a `BoneMap` with Godot's humanoid profile when you import.
- At most 4 bones per point, 30-60 bones for a hero on a phone.
- Loops need the `-loop` name or the loop setting, and the last frame equal to the first.
- Keep the root in place: movement belongs to the code. Root motion only for attacks and climbing, if at all.

## 8. Falling bodies

In *Hollow Tor* a beaten foe becomes eleven rigid limbs on joints (Jolt), and the skeleton follows them (`war_ragdoll.gd`). So everybody falls in his own way, over walls and down stairs. After 150 steps the limbs are frozen, or a pile of the fallen costs time each step. A test checks that he lies on the floor and not in it.

## 9. Tests (`tests/test_art.gd`, `tests/test_show.gd`)

*Measured:* no pose sinks more than 6 cm into the floor (lowest 2.4 cm). The walk swings the leg from 0.62 to -0.62 rad and ends where it starts. Running plays walk, standing plays idle, a jump plays jump, with one sound each.

## Ready prompt (step 8)

```
Build it: the animations for {CHARACTER} in {GAME}: {LIST}.
Read 28, 19 (timing) and STYLE-LOCK.md. Characters are {parts from code / .glb with bones}.
1. idle, run, jump first. The rules never wait for an animation.
2. Animation speed = ground speed / metres per cycle. Footsteps by distance, not by time.
3. Blend 0.15 s, jump 0.05 s.
4. Tests: right move for run, stand, jump; loops end where they start; no foot more than 6 cm into the floor.
```
