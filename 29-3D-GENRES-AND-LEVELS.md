# 29. 3D genres and levels: twelve kinds of 3D game, and how big things are

For `3D space` games. Genres for 2D and the grid board are in 02; what makes a level good (teach, test, twist, rest) is in 11 and stays true. This chapter adds what changes when there is depth.

## 1. Twelve 3D genres

"Hard" is for one person with Ghost Code: 1 is a first game, 5 is years. Numbers are starting targets, not measured, except where chapter 21 says so.

| # | Genre | Fun in one line | Core numbers | Hard | Classic mistake |
|---|---|---|---|---|---|
| 1 | **Small 3D adventure** | One place, people with problems, a few keys | run 5 m/s, a talk every 60-90 s | 1 | a big empty map |
| 2 | **3D platformer** | The jump itself | jump 1.2-2.5 m, forgive 0.1 s, shadow under the hero | 2 | you can't see where you land |
| 3 | **Walking story** | A place tells what happened | walk 2-3 m/s, something to find every 20 s | 1 | too slow, notes too long |
| 4 | **3D puzzle rooms** | "Oh! That's how." | one new idea per 3 rooms, reset at once | 2 | a jump test inside a thinking game |
| 5 | **Horror** | What you hear but don't see | torch 8 m, enemy 0.9x your speed | 2 | showing the monster early |
| 6 | **Arena action** | A dance with 3-6 enemies | dodge 0.4 s, 2 attack at once, lock on 12 m | 3 | camera inside a wall |
| 7 | **First-person shooter** | Point, click, answer | field of view 90, run 6-8 m/s, hit answer in 0.05 s | 3 | no feeling of the shot |
| 8 | **Arcade racer** | On the edge of losing control | 40-60 m/s, corner every 3-6 s, view widens 10 degrees | 3 | real car physics |
| 9 | **Toy builder** | Make it and watch it live | grid 1 m, undo, camera 45 degrees from above | 2 | menus before fun |
| 10 | **Survival camp** | Dusk is coming | day 8-12 min, bag 12-20 places | 4 | hunger as a nagging clock |
| 11 | **Stealth** | Seen or not seen | view 12 m and 70 degrees, 1 s to react | 3 | you don't know why you were seen |
| 12 | **Open-world RPG** | That mountain, I can go there | a sight every 40 s of walking | 5 | starting here |

**First 3D game: 1, 3 or 4.** The proof game *Relay Yard* is genre 1 in its smallest form.

## 2. How big is everything?

These follow from the measured hero in 21 (1.8 m tall, 5 m/s, jump 1.2 m high, 0.8 s in the air). If you change the hero, work them out again.

| Thing | Size | Why |
|---|---|---|
| Door | 1.4 x 2.4 m | real doors feel like letterboxes with a camera behind you |
| Corridor | 3 m wide, 3 m high | the camera arm is 3 m |
| Small room | 8 x 8 m | below that the camera hits a wall all the time |
| Fight room | 16 x 16 m | 3 s from side to side |
| Safe gap | 2.8 m | 70% of the longest flat jump (5 m/s x 0.8 s = 4 m) |
| Hard gap | 3.4 m | 85% |
| Jump-up ledge | 0.9 m | 75% of 1.2 m |
| Wall you can't jump | 1.6 m or more | clearly higher than the jump |
| Walkable ramp | up to 30 degrees | 21 section 4 |
| Low cover | 1.0 m | |
| Step | 0.18 m, but use a hidden ramp | feet and camera stay calm |

## 3. Leading people through depth

- **A landmark** is visible from almost everywhere: tower, lamp, mountain. Players steer by it without a map.
- **Show the goal, then turn away from it.** See the gate first, then find the key.
- **Light, movement, colour,** in that order, pull the eye.
- **Wide, narrow, wide.** A narrow way before a view makes the view.
- **Loops, not dead ends:** the way back opens a short cut.
- **Height is a reward:** from above, players see where they have been.
- **Danger is drawn on the floor:** a shadow, a red light, a turning brush. Depth is hard to judge, so give the hero a round shadow under the feet in jumping games.

**Seen in the proof game:** the sweeper first moved in an empty strip and players could walk round it without noticing. It now guards the key. *A danger must stand between the player and something they want.* And the first version hit players who stood on the key: always test that the reward spot itself is safe.

## 4. Build a level in five passes

1. **Paper:** a map from above with one line for the way and numbers in metres.
2. **Gray boxes,** exact sizes from section 2, no art. Walk it. Time it.
3. **Play it with three people.** Change the boxes, not the art.
4. **Dress it:** real models in the same places, **collisions unchanged**. `Yard.dressed = false` still shows our boxes, and all movement tests give the same numbers with and without art.
5. **Light** (27), then sound (30).

**A town from a sentence** (`starters/town`, `studio.gd -- place "a snowy village by a river"`) does passes 1, 2 and 4 by itself: it throws 24 plans, measures each (new ways, hero in the picture, landmark in the picture, ups and bridges), sends a walker that can not jump through the best in gray boxes, and shows three that differ as a map. Learned there: measure what is **on the screen**, not what a free line of sight allows. The first camera (38 degrees down) never showed the tower that the measure called "seen"; 27 degrees does.

**A house from a floor plan** (kit `home`, in every new `town`): a few lines of signs, or a small picture of a sketch (dark walls, red doors, blue windows, a gap is a door), become walls, doors that open, windows, a roof, furniture and collision, without Blender: `godot --headless -s kit/home/tools/house.gd -- sketch=plan.png wide=9 out=homes/mill`. It writes the signs it understood, so that a person mends one letter instead of the drawing. Learned there: take a drawn wall as one line and round it once, not square by square; measure gaps in px, not in squares; and an ink outline must not throw a shadow.

## 5. Tools in Godot

- `CSGBox3D` and friends for gray boxes; turn them into meshes before you ship.
- `GridMap` for rooms made of pieces: 2 m or 4 m tiles.
- `NavigationRegion3D` with `NavigationAgent3D` for enemies who walk. Bake again after every change. Proven in *Hollow Tor* (`proof/arcade/games/warden`): baked when the game loads in 146-277 ms, `NavigationLink3D` for gates that open later, a check for foes who hang on a stone. The numbers are in 34 section 6.
- `Area3D` for "the player is here".

## Ready prompt (step 5, 3D)

```
Build it: gray box level {NAME} for {GAME}, genre {NUMBER} in 29.
Read 11, 20, 21 and 29. Boxes only, no art.
1. First the map as text: rooms with sizes in metres, the way through, the landmark, where the goal is first seen, where it gets hard, where it rests. Wait for my yes.
2. Sizes from 29 section 2. Write a test that walks and jumps the main way from start to end with real input.
3. Test that every pickup spot and every start point is safe for 3 seconds.
4. Report how long the way takes, and tell me where to look for a bad camera.
```
