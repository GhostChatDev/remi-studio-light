# 2D game plans: 44 kinds

For every kind of 2D game: what to start from, what is already built, the smallest version that is fun, numbers, pictures, build order, traps and a **ready prompt** for a coding app. They are plans to build from, not finished games. Take one, never read them all: `handbook routes game="farming"` finds it by plain words, `handbook read what="48 §13"` gives it.

- Longer about the first 33 kinds (feeling, common mistakes, scope): 02, the section with the same number.
- `<studio>` is the folder of this studio. The commands are typed in the folder of the game, a new and empty one at first.
- **All of these games are 2D.** 3D is only the helper: `tools/pictures/sprites.mjs` turns a 3D body, or a still thing such as a tower or a tree, into flat pictures of one size, one light and one line. Bodies lie in `bodies/`, their pictures in `art/`.
![One 3D body, and the flat pictures made of it](design/arcade/one-body-many-pictures.webp)

- Numbers of kinds 34 to 44 are starting values, not measured. Seven were tried: an AI that knew nothing else built a small game from the prompt alone (1, 9, 12, 13, 18, 37, 40). None was played on a phone.

## 1. Precision platformer
Also called: hard jumping game, tight platformer, die and retry, room by room jumping, spikes and jumps, parkour from the side, platformer, jump and run, jumping game, jump over spikes, platform game, difficult jumps

**In one line:** You fail fast, learn one room, and finally clear it.
**Start from:** `studio new` kind `platform`: rooms of one screen as text, run and jump, spikes, a new try at once after a fall, a bot that must get through every room. New: a death count on the screen, your rooms, wall jump or dash if you want them (take the name out of `off` in `HERO`).
**Already built:** `action` gives jump height as an exact number, coyote time, press buffer, wall slide, wall kick, dash, spikes and levels written as text. `sound` has jump, hurt and coin. `touch` gives thumb buttons. `test` runs rules without a screen. `feel` can add dust and squash.
**First version:** 1 hero, 10 one screen rooms, spikes, a respawn point in each room, a death counter.
**Numbers:**
- Run speed: 7-9 tiles/s
- Time to full speed: 0.05-0.1 s
- Jump height: 3-4 tiles
- Time to apex: 0.3-0.38 s
- Fall gravity: 1.8-2.2 times
- Coyote time: 0.1 s
- Jump buffer: 0.1 s
- Respawn: 0.3-0.5 s
- Spike hitbox: 2-4 px smaller than the art

**Pictures:** `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=side height=32 frames=8`. `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare` makes a first hero.glb (43 §9). The start wears `art/hero.tres` by itself. Set `size` in `HERO` to match: a tile is 24 px. Spikes and tiles are drawn by code.
**Build order:**
1. Set run and jump numbers. Test: jump height equals the number.
2. Add coyote and buffer. Test: a late press works inside the window, not after.
3. Add spikes and respawn. Test: death to control is under 0.5 s.
4. Add rooms and checkpoints. Test: each death returns to the last room.
5. Draw 10 rooms. Test: a bot with real buttons clears each one.

**Traps:**
- The hero slides when you stop.
- The landing is off screen.
- A new thing in every room: one idea per 8 to 12 rooms is enough.

**Ready prompt:**
```
Make {NAME}, a 2D precision platformer. The hero is {HERO}, the world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=platform folder=. title="{NAME}". It already has rooms as text, spikes and a new try after a fall; read its AGENTS.md. First version: 10 one screen rooms, spikes, a respawn point per room, a death counter. A tile is 24 px; the hero is about 32 px tall. Run 7-9 tiles/s, jump 3-4 tiles, apex 0.3-0.38 s, fall gravity 1.8-2.2 times, coyote 0.1 s, buffer 0.1 s, respawn under 0.5 s. No foes. Every rule gets a test without a screen. Never weaken a test. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", and fix what you see. Our own names, looks and sounds. The game stays 2D.
```
**Read more:** 02 genre 1, 04 §2, 36 §1, 36 §7, 38 §3, 11 §1

## 2. Metroidvania
Also called: explore and unlock, ability gates, one big map, castle exploring, backtracking adventure, side view explorer, find abilities, connected castle, one big connected world

**In one line:** A locked place you remember opens with your new skill.
**Start from:** `studio new` kind `castle`. It has joined rooms, skills that open ways, a seat to rest and a map in the corner.
**Already built:** The castle game has rooms as text, two skills that open ways, and a `check` that says what cannot be reached. `action` gives the hero, foes and bosses as data. `stage` paints lit side view rooms. `sound` and `touch` give audio and thumb buttons. New: your map, saving to disk (the starter keeps it only while it runs) and a boss.
**First version:** 10 rooms, 2 skills, 2 gates, 1 boss, 1 rest seat, about 15 minutes.
**Numbers:**
- New screen sized room: every 30-90 s
- New ability: every 45-90 minutes in a full game
- Save points apart: at most 3-4 minutes
- Map found on a first finish: 60-70%
- Full small game: 3 areas, 4 abilities, 3 bosses
- Full small game rooms: about 120
- Full small game length: 4-6 hours

**Pictures:** the start draws and bakes its own bodies, 72 px tall: change `BODY` in `game/hero_body.gd` and the other `*_body.gd`. A further figure or thing from a 3D file: `node tools/pictures/sprites.mjs file=bodies/friend.glb name=friend look=pixel view=side height=72`; a first body: `python3 -B <studio>/tools/painted/frog.py bodies/friend.glb` (43 §9). Doors, walls and seats: code.
**Build order:**
1. Draw the map on a grid, then as text rooms. Test: every room is reachable.
2. Add two skills and their gates. Test: each gate is shut without its skill.
3. Check the way back. Test: no room traps the hero.
4. Fill the map screen and save it. Test: seen rooms survive a reload.
5. Add the boss. Test: a bot beats it and gets the reward.

**Traps:**
- A world too big to finish.
- A wall nobody knows is breakable.
- Walking back with nothing new.

**Ready prompt:**
```
Make {NAME}, a 2D explore and unlock adventure. The hero is {HERO}, the world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=castle folder=. title="{NAME}", then read its AGENTS.md. First version: 10 rooms, 2 new skills, 1 boss, a rest seat, a map that fills in. Show each locked way before the player gets its skill. Save seats at most 3-4 minutes apart. Test without a screen that every room can be reached and left, in every skill order you allow. Never weaken a test. The start draws its own hero and foes: change BODY in game/hero_body.gd and the other *_body.gd and bake them as its AGENTS.md says. The studio tool sprites (a 3D body becomes 2D pictures) is for further figures and things. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". Our own names, looks and music. The game stays 2D.
```
**Read more:** 02 genre 2, 38 §1, 38 §3, 38 §4, 18 recipe 1, 42 A5

## 3. Action roguelite
Also called: run based action, one more run, random dungeon runs, pick one of three upgrades, roguelike action, permadeath action, roguelite, roguelike, rogue lite, dungeon run

**In one line:** Each run is different, and you always want one more.
**Start from:** `studio new` kind `castle`. It has rooms as text and a reach check. New: the run plan, a seed, gluing rooms in random order (its map is one fixed text), the pick of 3, and a hub. `side-action` alone has only one room.
**Already built:** `action` gives the hero, foes that warn, bosses as data and hit weight. `feel` makes hits felt. `sound` and `touch` help. The run rules are new. Chapter 38 explains them.
**First version:** 1 floor made from 20 hand made rooms, 5 foe kinds, 12 upgrades, 1 boss, about 10 minutes.
**Numbers:**
- Run length: 15-40 min in a full game
- One room: 30-90 s
- Upgrade choice: every 1-2 rooms
- Choices offered: 3
- First boss: at 8-12 min
- First win: around attempt 10-20
- Permanent power: at most 20-30% of the total
- Full small game: 4 floors, 20 room pieces, 10 enemies, 30 upgrades, 2 bosses

**Pictures:** the start draws and bakes its own bodies, 72 px tall: change `BODY` in `game/hero_body.gd` and the other `*_body.gd`. A further figure or thing from a 3D file: `node tools/pictures/sprites.mjs file=bodies/friend.glb name=friend look=pixel view=side height=72`; a first body: `python3 -B <studio>/tools/painted/frog.py bodies/friend.glb` (43 §9). Upgrade cards and crates: code.
**Build order:**
1. Make a floor plan from a seed. Test: same seed, same floor.
2. Fill it with hand made rooms. Test: 1,000 seeds can all be finished.
3. Add the pick of 3. Test: three different choices, effects add up.
4. Add death, kept currency and hub. Test: unlocks survive, run state resets.
5. Add the boss and save mid run. Test: a reload gives the same run.

**Traps:**
- Fully random rooms look random.
- Upgrades that only add a little damage.
- Multiplied bonuses that break the game.

**Ready prompt:**
```
Make {NAME}, a 2D action roguelite. The hero is {HERO}, the world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=castle folder=. title="{NAME}", and read its AGENTS.md. First version: 1 floor, 20 hand made rooms in seeded order, 5 foes, 12 upgrades with a pick of 3, 1 boss, a small hub. Rooms take 30-90 s. Bonuses add, never multiply. Test without a screen: same seed gives the same run, and 1,000 seeds can be finished. Never weaken a test. The start draws its own hero and foes: change BODY in game/hero_body.gd and the other *_body.gd and bake them as its AGENTS.md says. The studio tool sprites (a 3D body becomes 2D pictures) is for further figures and things. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". Our own names and looks. The game stays 2D.
```
**Read more:** 02 genre 3, 38 §5, 38 §6, 38 §7, 18 recipe 2

## 4. Run-and-gun
Also called: run and shoot, side scrolling shooter, jump and shoot, eight way shooting, arcade commando, boss rush shooter, shooting while running, soldier shooter, shooting game from the side

**In one line:** Run, jump and shoot through chaos, and barely live.
**Start from:** `studio new` kind `run-shoot`. It has a gunner, eight way aim, foes that spit, rooftops and a big boss.
**Already built:** `action` gives the gunner preset, pooled shots, boss patterns and warnings. `draw` paints bodies by code. `feel` adds hit effects. `sound` and `touch` help. New: your weapons, stages and bosses.
**First version:** 1 level of 4 minutes, 4 guns, 3 soldier kinds, 1 boss with 3 parts, 3 lives.
**Numbers:**
- Your bullets: 900-1400 px/s at 1080p (a quarter of that in the starter's 270 px picture)
- Enemy bullets: 200-450 px/s
- Fire rate: 6-10 shots/s
- Boss phases: 3, each 20-40 s
- Boss warning: 0.4-0.8 s
- Player hitbox: 40-60% of the sprite
- Full small game: 5 stages of 4-6 minutes
- Weapons: 4

**Pictures:** the start draws and bakes its own bodies, 72 px tall: change `BODY` in `game/hero_body.gd` and the other `*_body.gd`. A further figure or thing from a 3D file: `node tools/pictures/sprites.mjs file=bodies/friend.glb name=friend look=pixel view=side height=72`; a first body: `python3 -B <studio>/tools/painted/frog.py bodies/friend.glb` (43 §9). Crates, bullets and pickups: code.
**Build order:**
1. Tune run, jump and aim. Test: shots leave the barrel in all eight ways.
2. Make guns a table. Test: measure damage of each in 2 s.
3. Add foes with warnings. Test: every shot can be dodged.
4. Lay out the level as text. Test: a bot reaches the end.
5. Add the boss in parts. Test: a broken part stops its attack.

**Traps:**
- Enemy bullets the colour of the sky.
- Shots from off screen.
- Too much screen shake.

**Ready prompt:**
```
Make {NAME}, a 2D run and gun. The hero is {HERO}, the world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=run-shoot folder=. title="{NAME}", and read its AGENTS.md. First version: 1 level of 4 minutes, 4 guns that each change where you stand, 3 foe kinds, 1 boss with breakable parts, 3 lives. Enemy bullets are bright, round and slower than yours. Boss warning 0.4-0.8 s. Test each rule without a screen and never weaken a test. The start draws its own hero and foes: change BODY in game/hero_body.gd and the other *_body.gd and bake them as its AGENTS.md says. The studio tool sprites (a 3D body becomes 2D pictures) is for further figures and things. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". Our own names, looks and music. The game stays 2D.
```
**Read more:** 02 genre 4, 37 part A, 36 §5, 18 recipe 5, 42 A3

## 5. Beat-'em-up
Also called: brawler, street fighting walk, punch and kick waves, side scrolling fighter, crowd combat, co-op brawling, beat em up, fight many enemies on the street, street gang fight

**In one line:** Every punch lands hard and a whole crowd falls.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. None of the other 2D kinds has a floor where you walk up and down. That lane, the depth hit test and the screen lock are new.
**Already built:** `action` gives attack data and hit weight; its hero and foes fall by gravity, so lane walkers are your own. `combo` has strings, launcher, air combos and crowds that take turns, built for side view without lanes. Use it as a guide. `feel`, `sound`, `touch` and `test` help. Grabs and throws are new.
**First version:** 1 hero, 1 stage, 3 locked waves, 3 foe kinds, a 3 hit chain, 1 boss.
**Numbers:**
- Hit stop: 4 frames per hit
- Last hit of a combo: 6-8 frames
- Combo window: 0.25-0.4 s
- Attackers at once: at most 2-3
- Enemy wind up: 0.4-0.6 s
- Depth hit range: ±12-20 px
- Full small game: 5 stages of 8-12 minutes
- Full small game cast: 8 foe types, 5 bosses, 2 heroes

**Pictures:** `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=painted view=side height=200 frames=10`. `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb` makes a first body (43 §9). Barrels and backgrounds are drawn by code.
**Build order:**
1. Walk on a lane floor with x, depth and jump height. Test: the shadow stays on the floor.
2. Add the 3 hit chain. Test: hits need the depth range.
3. Add knock down and hit stop. Test: exact frames per hit.
4. Add foes with attack turns. Test: never more than 3 attack.
5. Add waves, lock and boss. Test: a bot clears the stage.

**Traps:**
- All foes attack together.
- Missing by 2 px in depth.
- Long fights with spongy foes.

**Ready prompt:**
```
Make {NAME}, a 2D beat em up. The hero is {HERO}, the world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=action,feel,sound,touch. It gives a small board game that runs; replace its rules, picture and tests with this game. Build a walking lane with depth and draw order by y. First version: 3 locked waves, 3 foes, a 3 hit chain, knock down, 1 boss. Hit stop 4 frames, 6-8 on the last hit. At most 2-3 foes attack at once. Rules get tests without a screen (test_*.gd extending TestKit). Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". Our own names and looks. The game stays 2D.
```
**Read more:** 02 genre 5, 36 §2, 36 §3, 34 §4, 18 recipe 3

## 6. Shoot-'em-up (shmup)
Also called: shmup, bullet hell, space shooter, vertical shooter, plane shooter, flying and dodging, spaceship game, space game, shoot aliens, airplane game

**In one line:** You weave calmly through a storm of pretty bullets.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. All other 2D kinds have a hero on ground. Free flight, scrolling, focus mode and bombs are new.
**Already built:** `action` has one node that holds all shots (`ActShots`), with fans, rings and aimed shots. It holds 96 by default. Its boss patterns (ring, spiral, rain) show how to write attacks as data. For hundreds of bullets, raise `cap` and measure, or write your own list. `sound`, `touch` and `test` help.
**First version:** 1 ship, 1 stage of 3 minutes, 4 foe kinds, 3 power levels, a bomb, 1 boss.
**Numbers:**
- Player hitbox: 2-6 px at 320x240
- Normal speed: 4-5 px/frame
- Focus speed: 2 px/frame
- Enemy bullets: 1.5-4 px/frame
- Bullets on screen: up to 300-800, pooled
- Stage length: 3-5 min
- Full small game: 5 stages, 3 ships

**Pictures:** `node tools/pictures/sprites.mjs file=bodies/ship.glb name=ship look=pixel view=above height=32`. A still ship works, no bones needed: use the `still_up` picture. No ship.glb yet: draw it by code first (`draw_colored_polygon`), or bring any `.glb` of your own. Bullets and gems are drawn by code.
**Build order:**
1. Fly and focus. Test: both speeds, ship stays on screen.
2. Fire and pool shots. Test: the pool never grows past its cap.
3. Write patterns as data. Test: same step, same bullet places.
4. Add hits, bomb and power. Test: only the small dot gets hit.
5. Add stage and boss. Test: a bot finishes it, and 800 bullets are timed.

**Traps:**
- Bullets lost in the background.
- Random patterns nobody can learn.
- Slowdown on phones.

**Ready prompt:**
```
Make {NAME}, a 2D vertical shoot em up. The ship is {HERO}, the world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=action,sound,touch. It gives a small board game that runs; replace its rules, picture and tests with this game, in a tall picture. First version: 1 stage of 3 minutes, 4 foes, fixed patterns, focus button, bomb, 1 boss. At 320x240 scale the hitbox is a 2-6 px dot, speed 4-5 px a frame, focus 2. Move bullets in one loop, pooled, circle checks. Rules get tests without a screen (test_*.gd extending TestKit). Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". Our own names and looks. The game stays 2D.
```
**Read more:** 02 genre 6, 36 §5, 11 §2, 14 §5

## 7. Endless runner / auto-runner
Also called: endless runner, auto runner, one button game, jump and slide, run forever, high score runner, vertical jumper, jump higher and higher, keep jumping up, runner, running game, run and jump forever

**In one line:** One thumb, quick reflexes, and one more try.
**Start from:** `studio new` kind `endless-run`. The hero already runs alone, jumps and cuts, the way is glued from pieces, and the best distance is kept.
**Already built:** The starter has pieces as text and speed numbers in `game/road.gd`, a die that glues them, a saved best, and a bot that tries the pieces. `action` moves the hero. `stage` paints the place. `sound` and `touch` help. New: your slide, coins goals, missions and themes.
**First version:** 1 hero, 1 theme, 12 pieces of your own, coins, a best score, restart in one tap.
**Numbers:**
- Start speed: 6-8 tiles/s
- Speed rise: 2-4% every 10 s
- Top speed: about 1.8 times start
- One piece: 3-6 s long
- First obstacle: not before 3 s
- Reaction time at top speed: 0.35-0.5 s or more
- Restart: under 2 s
- Full small game: 40 pieces, 3 themes

**Pictures:** the start draws and bakes its own bodies, 72 px tall: change `BODY` in `game/hero_body.gd` and the other `*_body.gd`. A further figure or thing from a 3D file: `node tools/pictures/sprites.mjs file=bodies/friend.glb name=friend look=pixel view=side height=72`; a first body: `python3 -B <studio>/tools/painted/frog.py bodies/friend.glb bare` (43 §9). Boxes, coins and spikes: code.
**Build order:**
1. Set speed and its rise (the starter raises it by distance). Test: speed at 0, 500 and 1500 tiles.
2. Keep two actions, jump and slide or cut. Test: each button does its one thing.
3. Draw pieces and tags. Test: a bot passes each, slow and fast.
4. Glue by a seeded die. Test: every join can be passed.
5. Check score, best and restart. Test: the best score survives a reload.

**Traps:**
- Two hard pieces glued together.
- Too many buttons.
- So fast that seeing is guessing.

**Ready prompt:**
```
Make {NAME}, a 2D endless runner. The hero is {HERO}, the world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=endless-run folder=. title="{NAME}", and read its AGENTS.md. First version: 12 hand made pieces, coins, a best score, one tap restart under 2 s. At most two actions. Speed rises 2-4% every 10 s up to about 1.8 times. At top speed leave at least 0.35 s to react. Test without a screen that a bot passes every piece and every join. Never weaken a test. The start draws its own hero and foes: change BODY in game/hero_body.gd and the other *_body.gd and bake them as its AGENTS.md says. The studio tool sprites (a 3D body becomes 2D pictures) is for further figures and things. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". Our own names and looks. The game stays 2D.
```
**Read more:** 02 genre 7, 36 §1, 11 §6, 41 §3

## 8. Kart or combat racing (2D: top-down or side view)
Also called: kart racing, top down racer, drift racing, item racing, combat racing, small car races, racing game, car game, race cars, karting, motorbike race, driving game, where you drive, horse race, horse riding, boat race, truck game

**In one line:** You are behind, grab a lucky item, and win at the line.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs, top down. None of the other 2D kinds drives a car. Grip, drift, laps, items and rival drivers are all new. A side view racer could instead begin from `endless-run`, with lanes and ramps.
**Already built:** No kit has car or race rules. `sound` makes effects and music by code. `touch` gives thumb buttons. `test` runs rules without a screen. `add` brings each into the empty project.
**First version:** 1 track, 3 laps, 4 racers, 1 boost pad, drift boost, 3 items.
**Numbers:**
- Top speed: 10-16 tiles/s
- Drift tiers: 0.6 s, 1.2 s, 2.0 s
- Drift boost: 1.2, 1.35, 1.5 times
- Boost length: 0.5-1.0 s
- Item roll: about 1 s
- Lap: 30-60 s
- Rival speed: within ±5-8% of the player
- Race: 2-4 min
- Full small game: 8 tracks, 6 racers, 6 items

**Pictures:** `node tools/pictures/sprites.mjs file=bodies/kart.glb name=kart look=painted view=eight height=64`. No kart.glb yet: draw it by code first, or bring any `.glb` of your own. A still kart works, no bones needed: you get `still_down`, `still_right`, `still_up` and two diagonals; left is flip_h. Track, boxes and pads are drawn by code.
**Build order:**
1. Drive with own grip: split speed into forward and side. Test: side speed dies off.
2. Add drift and boost. Test: each tier at its time.
3. Add track, checkpoints and laps. Test: cutting the track does not count.
4. Add rivals on a racing line. Test: they finish 100 races.
5. Add items by place. Test: each item has a counter.

**Traps:**
- Walls that stop you dead.
- Catch up so strong that skill is useless.
- A camera that hides turns.

**Ready prompt:**
```
Make {NAME}, a 2D top down racing game. The driver is {HERO}, the world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,touch. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 1 track, 3 laps, 4 racers, drift with three boost tiers at 0.6, 1.2 and 2.0 s, 3 items from a spinning box. Walls scrape, never stop. Rivals stay within 5-8% of your speed. Money never buys items. Rules get tests without a screen (test_*.gd extending TestKit). Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", with your own do= presses. Our own names, looks and tracks. The game stays 2D.
```
**Read more:** 02 genre 8, 34 §1, 34 §3, 04 §4

## 9. Puzzle-platformer
Also called: puzzle platformer, brain platform game, switches and crates, puzzle rooms, gravity flip puzzle, think and jump, side view puzzles, push boxes, crate pushing puzzle, logic platformer, warehouse box pushing puzzle

**In one line:** Look, think, try, and see that the answer was there all the time.
**Start from:** `studio new` kind `platform`: side view, run and jump, rooms of one screen as text, a lever that opens a door, a new try after a fall, a bot that solves every room. Nobody fights. New: the puzzle idea, crates, undo, reset by a button.
**Already built:** kit `action`: text maps (`ActMap`) and single blocks that are doors, crates or moving platforms (`ActSolid`). Kit `touch`: thumb buttons. Kit `sound`: effects. Kit `test`: tests without a screen. The puzzle rules are new.
**First version:** 1 idea (switches that open doors), 10 rooms, 2 twists, 1 reset button.
**Numbers:** room solve time 1-5 min; 4-8 rooms per twist; 1 safe room for each new twist; reset 0.3 s; undo stack 100+ steps if moves are single steps; 1 core idea; full small game 6 twists and 50 rooms.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=side height=34 moves=idle,run,jump`: the start wears `art/hero.tres` by itself. No body yet: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare` makes a frog; copy the script for your own (43 §9). Crates and switches: a still 3D thing works in `sprites` too, or draw them by code.
**Build order:**
1. Room state as plain data: positions and switches. Test: load a room, read back the same state.
2. Switch and door rule. Test: press the switch, the door is open.
3. Reset and undo. Test: 100 moves, undo all, state equals the start.
4. Ten rooms as text. Test: a list of inputs solves each room.
5. Win screen, room select, optional hints. Test: solved rooms stay solved after a reload.
**Traps:** Perfect timing hides the puzzle. Loose physics pieces make answers random. Two ideas at once confuse.

**Ready prompt:**
```
Make {NAME}, a 2D puzzle-platformer. The hero is {HERO}. The world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=platform folder=. title="{NAME}", and read its AGENTS.md. It has rooms as text, a lever and a door. One idea only: switches open doors. First version: 10 rooms, 2 twists, each twist first in a safe room. Reset takes 0.3 s. Undo holds at least 100 switch and crate changes. No answer may need fast reflexes. Keep room state as plain data. Write tests without a screen for every rule and one input list that solves each room. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 9, 36 §7, 11 §1, 11 §9, 41 §3

## 10. Atmospheric horror platformer
Also called: horror platformer, scary side scroller, creepy platform game, dark atmosphere game, hide and escape, spooky adventure, small hero big monster, horror game, scary game, run away from a monster, ghost game, haunted house, monster chases me

**In one line:** You are small, the world is wrong, and you still walk on.
**Start from:** `studio new` kind `platform`: side view walking and jumping, rooms of one screen as text, a new try after a fall. Nobody fights. Its tile is 24 px, speeds are px a step (3 tiles/s is 1.2): slow it down in `HERO`. New: darkness, hiding, chases.
**Already built:** kit `action`: text maps and a camera. Kit `sound`: one place that plays effects and music. Kit `test`: tests without a screen. Add kit `stage` for rooms painted by code with one light whose power and swing you set. Hiding, chase and checkpoints are new.
**First version:** 1 chapter, 5 rooms, 1 monster, 2 small puzzles, 1 chase, no words.
**Numbers:** walk 2.5-4 tiles/s; run 5-6 tiles/s; jump 1.5-2.5 tiles; respawn 1-2 s with a fade; quiet time 30-90 s between scares; at most 1 big scare per 3-5 min; full small game 2-3 hours, 5 chapters, 3 chases.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/child.glb name=hero look=pixel view=side height=48 frames=12 moves=idle,walk,run,jump`. A body comes from `python3 -B <studio>/tools/painted/frog.py bodies/child.glb bare` or your copy of it (43 §9). Lamps and furniture are layers of the `stage` place.
**Build order:**
1. Slow walk, run and low jump. Test: measured speeds and jump height match the numbers.
2. Light and dark with the floor always visible. Test: each room has a light on the walking path.
3. Hiding and a monster that looks. Test: hidden hero is not found, seen hero is chased.
4. Checkpoint and fast respawn. Test: death returns to the checkpoint within 2 s.
5. One scripted chase. Test: an input list reaches the safe door.
**Traps:** A scare every minute goes numb. A dark floor feels unfair. Loud music kills the fear.

**Ready prompt:**
```
Make {NAME}, a quiet 2D horror platformer. The hero is {HERO}, small and weak. The world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=platform folder=. title="{NAME}" kits=stage, and read its AGENTS.md. No double jump, no fight. Tile 24 px: walk 3 tiles per second, run 5.5, jump 2 tiles. First version: 1 chapter, 5 rooms, 1 monster, 2 puzzles, 1 chase, no words. Respawn in 1.5 s at a checkpoint. The path must always be visible. Silence between sounds. Every rule gets a test without a screen. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". Own names, looks and sounds. The game stays 2D.
```
**Read more:** 02 genre 10, 04 §1, 05 §7, 11 §5, 36 §6

## 11. Top-down action-adventure
Also called: top down adventure, overhead adventure, dungeons and keys, explore and fight, sword and map game, temple adventure, secrets and tools, adventure from above, adventure game, treasure hunt, explore an island from above, boat adventure, treasure in a maze, find the way out of a labyrinth

**In one line:** A world of secrets where each new tool opens new places.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. `studio new` has no 2D top-down kind. New: 8-way walking, top-down rooms, sword arc, tools, keys and foes.
**Already built:** kit `rpg`: maps from lines of text (`MonMap`), event scripts as data (`MonStory`), safe saves (`MonSave`). `MonMap` steps cell by cell in 4 ways, so free 8-way walking is yours. Kit `sprite`: tiles from lines of text. Kit `touch`: thumb controls. Kit `sound`, kit `test`. All action rules are new.
**First version:** 1 small overworld, 1 dungeon of 8 rooms, 1 sword, 1 tool, 3 foe types, 1 boss.
**Numbers:** walk 5-6 tiles/s; attack arc 90-140 degrees; startup 3-5 frames; contact knockback 3-5 tiles; i-frames 0.75-1 s; dungeon 30-60 min; an upgrade every 15-25 min.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=eight height=32 moves=idle,walk,strike`. Moves get the endings down, down_right, right, up_right, up; left is `flip_h`. No body yet: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb` makes a frog; copy the script for your own (43 §9). Tiles, chests and doors: `SprPaint`.
**Build order:**
1. Walk with `Input.get_vector()` on a text map. Test: diagonal speed equals straight speed, walls stop.
2. Sword arc and health. Test: foes ahead and diagonal are hit, i-frames hold.
3. Rooms, keys and boss key. Test: the boss room is reachable and not without the key.
4. One tool that opens a new way. Test: the way is shut without it.
5. Boss, hearts, save. Test: a saved game loads the same.
**Traps:** Faster diagonals. Sword misses at corners. A big empty overworld.

**Ready prompt:**
```
Make {NAME}, a 2D top-down action-adventure. The hero is {HERO}. The world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=rpg,sprite,touch,sound. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: a small overworld, one dungeon of 8 rooms, a sword, one tool, 3 foes, 1 boss. Walk 5.5 tiles per second in 8 directions, same speed on diagonals. Sword arc 120 degrees, i-frames 0.8 s. Every dungeon must be solvable. Write tests without a screen for each rule. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" (give game strip your own key presses). Own names, looks and tunes. The game stays 2D.
```
**Read more:** 02 genre 11, 08 §5, 11 §4, 38 §4, 39 §5

## 12. Tower defense
Also called: td, tower defence, towers and waves, defend the base, lane defense, build and defend, wave defense, defend my castle, protect the castle, stop the waves, tower game

**In one line:** Your plan holds while the wave breaks against it.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. No 2D kind of `studio new` has placing and watching. All rules are new: path, towers, waves, money.
**Already built:** kit `sound`: effects and music. Kit `sprite`: small pictures and tiles from lines of text, pixel fonts. Kit `test`: tests without a screen. Kit `touch` only if you add on-screen buttons. No kit has tower rules.
**First version:** 1 map, 3 towers (single, splash, slow), 3 enemy types, 10 waves, sell and fast-forward.
**Numbers:** waves 20-40 per full map; a wave 20-60 s; wave hp grows 8-15% per wave; boss every 10 waves; sell gives back 50-80%; build time 0 s; speed 2x and 3x; full game 4-6 tower roles.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/creep.glb name=creep look=pixel view=above height=32 moves=walk`. A first body: `python3 -B <studio>/tools/painted/frog.py bodies/creep.glb` (43 §9). A tower as a `.glb` without bones also goes through `sprites` (one still picture per side). Ground: `SprPaint`. Range circles: code.
**Build order:**
1. Path and walkers with fixed 60 Hz logic. Test: a walker reaches the end and takes one life.
2. Place, target and shoot. Test: a tower hits the first enemy in range.
3. Money, upgrade, sell. Test: the purse is right after each action.
4. Waves as a data list. Test: all 10 waves spawn the right count.
5. Balance. Test: a bot wins with a mix and loses with one tower type.
**Traps:** One tower beats all. Hidden armor rules. Range not shown.

**Ready prompt:**
```
Make {NAME}, a 2D tower defense seen from above. The defenders are {HERO}. The world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sprite,sound. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 1 map, 3 towers (single target, splash, slow), 3 enemy types, 10 waves, sell for 70 percent, 2x and 3x speed, a preview of the next wave. Wave health grows 12 percent each time. Show range and damage. Keep all stats in data files. Test every rule without a screen, and let a bot prove the map can be won. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" (give game strip your own key presses). The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 12, 12 §1, 14 §4, 14 §6, 41 §3

## 13. Farming / life sim
Also called: farming game, life sim, grow crops, cozy village game, farm and friends, harvest game, slow life, farm, farming, garden game, fishing game, catch fish, animals and crops, island life

**In one line:** Small daily jobs, a growing farm, and a town that knows your name.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. No 2D kind of `studio new` walks top-down. New: top-down walking, crops, energy, friendship.
**Already built:** kit `tale`: talk, people, quests, bag, shop, crafting, a day clock and saves in three slots, from data; its rooms (`TalRoom`) are side view, do not use them. Adding it also brings `action`, `rpg`, `sound`, `touch`, `test`. Kit `rpg`: maps from text. Kit `sprite`: tiles and plants from lines of text. Crops are new.
**First version:** 1 field, 4 crops, 3 townsfolk, 1 shop, 1 season of 10 days, sleep and save.
**Numbers:** day 12-14 min real time; crops 3-12 days; season 28 days, or 10-14 when small; energy for 70-80% of the wishes; friendship 10 hearts; a scene every 2 hearts; full small game 8-10 people, 20 crops.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/farmer.glb name=farmer look=pixel view=above height=48 moves=idle,walk`. No body yet: `python3 -B <studio>/tools/painted/frog.py bodies/farmer.glb bare` makes a frog; copy the script for your own (43 §9). Crops, fences and houses: `SprPaint`, one picture per growth step.
**Build order:**
1. Walk on a text map. Test: walls and water stop the farmer.
2. Day clock, sleep, new day. Test: one day passes in the set steps.
3. Till, plant, water, harvest as cell data. Test: a watered crop is ripe on its day.
4. Sell, buy, energy. Test: money and energy add up.
5. Townsfolk, gifts, save each night. Test: a loaded game equals the saved one.
**Traps:** Too many systems on day one. A full bag too soon. A clock that hurries.

**Ready prompt:**
```
Make {NAME}, a warm 2D farming life game seen from above. The farmer is {HERO}. The place is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=tale,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. Use tale for clock, talk, bag, shop and saves; read its files first. It wants one room in world.json as start.room with a letter for each person, never drawn; your own state goes into now.farm and is saved along; screens.hud.shows hides what of the HUD a farm has not (the bag's Level page stays). First version: 1 field, 4 crops of 3 to 8 days, 3 neighbors, 10 days, a day of 12 minutes, energy that forces choices. Save every night. Test every rule without a screen. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" (give game strip your own key presses). Own names, looks and tunes. The game stays 2D.
```
**Read more:** 02 genre 13, 08 §9, 22 §5, 23 §3, 39 §5

## 14. Deckbuilder roguelike
Also called: card battler, deck building, card combat run, build a deck, card dungeon, roguelike cards, turn based cards, card game with fights, cards, collect cards and fight

**In one line:** Your deck is a machine you built, and it just fired.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. No 2D kind of `studio new` has turns or cards. All card rules, the branching map and the screens are new.
**Already built:** kit `sound`: effects and music. Kit `sprite`: small pictures from lines of text and pixel fonts. Kit `test`: tests without a screen. No kit has card rules.
**First version:** 1 hero, 10 start cards, 20 reward cards, 5 enemies, 1 boss, 1 act of 8 rooms, 5 relics.
**Numbers:** start deck 10 cards; hand 5; energy 3; a fight 3-6 turns; a run 30-60 min; 3 acts of about 15 rooms; rarity 60/30/10; elite every 4-6 rooms.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/beast.glb name=beast look=pixel view=side height=128 moves=idle,strike,hurt`. A body: copy `python3 -B <studio>/tools/painted/frog.py bodies/beast.glb bare` (43 §9). Cards are `Control` nodes with a frame, big short text and a small icon from `SprPaint`.
**Build order:**
1. Battle as pure data: draw, play, discard, shuffle. Test: no card is lost or doubled.
2. Effects and enemy intent. Test: a strike card does 6 damage; the shown intent happens.
3. Hand on screen with tap to play and end-turn undo. Test: undo restores the state.
4. Card reward, branching map, shop, rest, remove a card. Test: every path reaches the boss.
5. Balance by many seeded runs. Test: same seed gives the same run.
**Traps:** Tiny text on phones. Too many keywords. A boss trick with no warning.

**Ready prompt:**
```
Make {NAME}, a 2D card battle run. The hero is {HERO}. The world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sprite,sound. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 10 start cards, hand of 5, energy 3, 20 reward cards, 5 enemies, 1 boss, a branching map of 8 rooms, 5 relics, card removal. Enemies show their next move. Cards are readable on a phone. Battle rules are pure functions with seeded chance and tests without a screen. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" (give game strip your own clicks). Own card names and art, no casino look. The game stays 2D.
```
**Read more:** 02 genre 14, 12 §3, 14 §4, 38 §5, 38 §7

## 15. Fighting game (2D, 1 vs 1)
Also called: fighting game, versus fighter, 1 on 1 fight, duel game, martial arts fight, arena brawl for two, punch and kick game, fight game, two fighters, fighting with special moves, boxing, boxing game, wrestling, karate

**In one line:** Read the other one, block, and punish.
**Start from:** `studio new` kind `duel`. A side view duel with blades: guard, rows of blows, a throw, sway, best of 3, a computer rival with levels. New: your own attack moves and frame numbers, a fighter select, a second player's controls, a training screen.
**Already built:** kit `fight`: whole number rules, fighters as data (two 2D ones), a computer opponent, checks for endless combos. Kit `draw`: pixel bodies and moves by code. Kit `stage`: the painted place. Kit `look`: films a move. Kit `net`: rollback, much later. Kits `sound`, `touch`, `test`.
**First version:** 2 fighters, 1 stage, light, heavy, 1 special, throw, best of 3, computer rival, local 2 players.
**Numbers:** light startup 4-5, active 2-3, recovery 8-10 frames; heavy 10-15, 3-4, 18-25; throw startup 5-7; hit-stop 8-16 frames; round 60-99 s; input buffer 2-4 frames; logic 60 Hz. The starter's numbers differ: they are `MOVES` in `game/bout.gd`.
**Pictures:** the starter's bodies are drawn by kit `draw`: change `BODY` in `game/hero_body.gd` and `game/foe_body.gd`, then bake. Later, `node tools/pictures/sprites.mjs file=bodies/fighter.glb name=fighter look=pixel view=side height=72`, only once the body has every move name the duel uses, plus code to show it.
**Build order:**
1. Own look for both bodies. Test: `studio check` is green after baking.
2. Moves with frame data. Test: startup and recovery match the table.
3. Block, throw, combo limit. Test: no endless combo is found.
4. Rival levels and second player (`control_rival` in `game/ring.gd`). Test: a higher level wins more often.
5. Training screen with hitboxes. Test: a recorded input gives the same result twice.
**Traps:** Float timers. Unclear hitboxes. Many fighters before one feels right.

**Ready prompt:**
```
Make {NAME}, a 2D one against one fighting game. The first fighter is {HERO}. The world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=duel folder=. title="{NAME}", and read its AGENTS.md. First version: 2 fighters, 1 stage, light, heavy, 1 special, throw, block, best of 3, a computer rival and local two players. Fixed 60 Hz, whole frame counts. Light starts in 5 frames, heavy in 12, input buffer 4. No endless combo. Big touch buttons. Rules stay in game/, never change kit/ or weaken a test. Test rules without a screen. The start draws its own hero and foes: change BODY in game/hero_body.gd and the other *_body.gd and bake them as its AGENTS.md says. The studio tool sprites (a 3D body becomes 2D pictures) is for further figures and things. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. After every step run "node tools/godot/cli.mjs studio check", "node tools/godot/cli.mjs game strip" and "look move" of the same tool. Own names, moves and looks. The game stays 2D.
```
**Read more:** 02 genre 15, 32 §2, 32 §4, 32 §6, 34 §1, 35 §1, 36 §3

## 16. Physics puzzle
Also called: physics game, aim and release, knock it down, topple the tower, launch and smash, chain reaction puzzle, physics puzzle, slingshot, catapult, throw things, ragdoll

**In one line:** Set it up, let go, and watch it fall just right.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. No 2D kind of `studio new` has aiming or loose bodies. New: levels, aiming, materials, goals. Godot's `RigidBody2D` does the falling.
**Already built:** kit `sound`: hits and music. Kit `sprite`: small pictures and tiles from lines of text. Kit `test`: tests without a screen. No kit has these physics rules.
**First version:** 1 tool (a launcher), 2 materials (wood, stone), 10 levels, quick retry, ghost of the last shot.
**Numbers:** a level 30 s-3 min; physics 60 Hz; objects 0.5-4 tiles; at most 100 active bodies on phones; retry under 0.5 s; full small game 60 levels, 4 materials, 3 tools.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/critter.glb name=critter look=pixel view=side height=64 moves=idle,hurt` for the target or helper. A body: `python3 -B <studio>/tools/painted/frog.py bodies/critter.glb bare` (43 §9). Blocks and crates: `SprPaint`, or a still `.glb` through `sprites`.
**Build order:**
1. Level as data, bodies frozen until release. Test: nothing moves before release.
2. Aim and launch with a path preview. Test: same aim gives the same landing.
3. Materials that break, hold or slide. Test: a hard hit breaks wood, not stone.
4. Goal, stars, retry. Test: retry restores every body.
5. Ten levels. Test: a saved shot solves each level headless.
**Traps:** Tiny fast things pass through walls, so use `continuous_cd`. Lucky solutions. Different physics settings per platform.

**Ready prompt:**
```
Make {NAME}, a 2D physics puzzle. The helper is {HERO}. The world is {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sprite,sound. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: one launcher, wood and stone, 10 levels, a ghost of the last shot, retry in under 0.5 s. Physics at 60 Hz, bodies frozen until release, objects from half a tile to 4 tiles, at most 100 bodies. Levels are data. For every level keep one shot that solves it and test that without a screen. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" (give game strip your own clicks). The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 16, 08 §14, 11 §1, 14 §6, 41 §2

## 17. Survivors-like (bullet heaven)
Also called: survivors, bullet heaven, horde survival, auto shooter, auto attack game, swarm survival, level up and survive, zombie survival waves, thousands of enemies, survive the horde

**In one line:** You start weak, only walk, and end as a storm that clears the screen.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. None of the other 2D kinds walks freely seen from above. Walking, the swarm, auto weapons and level up are all new.
**Already built:** kit `test` (checks without a screen), `sound` (effects and music made by code), `touch` (a stick for one thumb), `sprite` (`SprFont` for numbers, `SprPaint` for gems). The swarm rules are new.
**First version:** 1 map, 1 hero, 3 enemy types, 4 weapons, 4 passives, 1 evolved weapon, 1 boss, a 5 minute run.
**Numbers:** move 4-6 tiles/s. XP pull radius 1.5-2.5 tiles. Level up every 10-20 s early. Later every 40-90 s. 100-400 enemies on screen. 1 of 3 upgrades per level. Grid cells 2-4 tiles. Speed test with 500 enemies.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=above height=48 moves=idle,walk`. Draw gems, shots and pickups from text lines with `SprPaint`. First make the body: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb` gives a frog with these moves; copy the script for your own figure (43 §9).
**Build order:**
1. Walking and a timer. Test: speed is the same on a diagonal.
2. One manager moves all enemies, with a grid. Test: 500 enemies step, and neighbours are found.
3. Auto weapons and damage. Test: a weapon fires on its own time and hits the nearest.
4. Gems, XP, 3 choices. Test: enough XP gives one level and 3 different upgrades.
5. Weapon plus passive evolves, boss at a set time, save. Test: the pair gives the big weapon.
**Traps:**
- Physics bodies for every enemy.
- Upgrades that change nothing to see.
- Sparks that hide the enemy shapes.
**Ready prompt:**
```
Make {NAME}, a 2D survival game seen from above, in this empty folder. {HERO} holds out in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,touch,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 1 map, 3 enemy types, 4 weapons, 4 passives, 1 weapon plus passive pair that makes a bigger weapon, 1 boss, 5 minutes. Weapons fire by themselves. Move 5 tiles/s, pull radius 2 tiles, a level every 15 s early, pick 1 of 3. Move enemies in one manager with a spatial grid, no physics bodies, and test 500 of them. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", called the same way. Make figures with the sprites tool. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Every rule gets a test without a screen. The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 17, 14 §4, 14 §6, 04 §5, 43 §9

## 18. Twin-stick shooter
Also called: twin stick, arena shooter, top down shooter, room shooter, move and aim shooter, wave shooter, shooting game from above, shooter from above, shoot zombies from above, top down gun game

**In one line:** Run one way, shoot the other, and let nothing touch you.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. `run-shoot` is side view with gravity and eight aim directions. Free walking, full angle aim and arenas are new.
**Already built:** kit `action` has `ActShots`, one capped list of bullets with `fire`, `fan` and `ring`. It was made for side view: with no map and no camera it knows no walls, so walls are your work; set `cap` for many bullets; not tried top-down. Its hero and foe bodies fall, so do not use them. `touch` gives one thumb stick; the aim stick is new. Also `sound`, `test`.
**First version:** 1 hero, 1 arena, 3 enemy types, 2 weapons, a dash, 5 waves.
**Numbers:** move 6-8 tiles/s. Fire 8-12 shots/s. Your bullets 15-25 tiles/s, enemy bullets 4-8. Dead zone 0.2 move, 0.25-0.3 aim. Spawn warning 0.6-1.0 s. Dash 3-4 tiles in 0.15 s. Hitbox 50-60% of the sprite. A wave lasts 30-60 s.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=painted view=eight height=96 moves=idle,run`. Left views are `flip_h`. Floor, crates, bullets and warning marks are drawn by code. First make the body: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb` gives a frog with these moves; copy the script for your own figure (43 §9).
**Build order:**
1. Move and aim apart. Test: a let go stick keeps the last aim.
2. Bullets and hits. Test: the fire rate is right after 60 steps.
3. Warning, then enemy. Test: no enemy exists before the warning ends.
4. Dash with i-frames. Test: a bullet passes during the dash.
5. Waves and pickups. Test: the next wave starts when the last enemy falls.
**Traps:**
- Enemies that appear on top of the player.
- Aim snapping to the right when the stick is free.
- One assist setting for mouse and stick.
**Ready prompt:**
```
Make {NAME}, a 2D arena shooter seen from above, in this empty folder. {HERO} fights in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=action,sound,touch. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 1 arena, 3 enemy types, 2 weapons, a dash, 5 waves. Left stick or keys move at 7 tiles/s. Right stick or mouse aims at any angle and keeps the last direction. Fire 10 shots/s. Warn 0.8 s before every enemy appears. Hitbox about half the sprite. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", called the same way. Make figures with the sprites tool. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Every rule gets a test without a screen. The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 18, 04 §3, 34 §4, 12 §5, 43 §9

## 19. Stealth
Also called: sneaking game, stealth puzzle, hide from guards, heist game, vision cones, sneak and hide, stealth, spy game, thief game, do not get caught, ninja sneaking

**In one line:** The guard passes one step away and never sees you.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. No 2D kind walks freely from above, and `sneak-shoot` is 3D. Guards, sight and noise are new.
**Already built:** kit `rpg` has `MonMap`, a map made of text lines that knows what is solid and finds paths (its own sight is only a straight line in four directions, so cones are new), and `MonSave` for checkpoints. `sound` plays steps and alarms, `touch` gives a stick, `test` checks rules. Its battle rules are not needed.
**First version:** 3 levels, 2 guard types, 1 tool (a stone), shadows, checkpoints.
**Numbers:** cone 60-90 degrees, 5-8 tiles, half in darkness. Spotted after 0.5-1.5 s. Search 5-10 s, full alert 15-30 s. Sneak 2-3 tiles/s, run 5-6. Noise: run 4-6 tiles, walk 1-2, sneak 0. Stone heard 5-7 tiles away. Checkpoint every 1-3 min.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/guard.glb name=guard look=painted view=eight height=96 moves=idle,walk,run`. Walls, shadows and cones are drawn by code. First make the body: `python3 -B <studio>/tools/painted/frog.py bodies/guard.glb` gives a frog with these moves; copy the script for your own figure (43 §9).
**Build order:**
1. Map, sneak and run. Test: walls stop both speeds.
2. Guard routes with waits. Test: after one round he is back at the start.
3. Sight: distance, angle, then a ray. Test: a wall blocks sight.
4. Calm, suspicious, alert, search, calm. Test: a short glimpse does not lose the game.
5. Noise, stone, goal, checkpoint. Test: a stone pulls the guard to that spot.
**Traps:**
- Cones or noise the player cannot see.
- Losing at the first glimpse.
- Random guard routes.
**Ready prompt:**
```
Make {NAME}, a 2D stealth game seen from above, in this empty folder. {HERO} sneaks through {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=rpg,sound,touch. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 3 levels, 2 guard types, a throwing stone. Guards have visible cones, 75 degrees and 6 tiles, fixed routes, and states calm, suspicious, alert, search. Spotting takes 1 s. Sneak 2.5 tiles/s and silent, run 5.5 and loud. Show how hidden I am. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", called the same way. Make figures with the sprites tool. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Every rule gets a test without a screen. The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 19, 34 §1, 11 §5, 41 §3, 43 §9

## 20. Tactics RPG (grid, turn-based)
Also called: tactics, turn based strategy, grid battles, strategy rpg, board style battles, squad tactics, tactical battles, strategy game on a grid, chess like battles with soldiers

**In one line:** Every turn is a small thinking puzzle, and your plan wins.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. No 2D kind has a grid or turns. All battle rules are new.
**Already built:** kit `rpg` gives `MonMap` (a map from text lines; its flood counts steps, so write your own with terrain costs) and `MonSave` (saves with a second copy). Its battle is for creatures, not for a grid. `sound`, `test`, and `sprite` (`SprFont` for damage numbers) help too.
**First version:** 3 battles on 10x10 maps, 4 units against 5, 3 classes, undo before acting.
**Numbers:** map 10x10 to 16x16. 4-6 units against 5-10. Move 3-6 tiles. Bow range 2-5. Death after 2-4 hits. Most hit chances 70-95%. Battle 10-25 min. Enemy action 0.3-0.6 s, with fast forward.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/knight.glb name=knight look=pixel view=above height=48 moves=idle,walk,strike`. Above fits a flat square grid; use `iso` only for a diamond map. Tiles and range marks are drawn by code. First make the body: `python3 -B <studio>/tools/painted/frog.py bodies/knight.glb` gives a frog with these moves; copy the script for your own figure (43 §9).
**Build order:**
1. Grid with move costs. Test: the reachable cells match a hand count.
2. Turns, move and undo. Test: undo puts the unit back.
3. Attack preview and hit. Test: an archer on high ground hits for the shown number.
4. Enemy AI that scores moves. Test: it takes a free kill and avoids a death trap.
5. Three maps, levels, saves. Test: a bot can win each map.
**Traps:**
- Hidden math.
- Slow enemy turns.
- Permanent death with no casual option.
**Ready prompt:**
```
Make {NAME}, a 2D turn based tactics game on a square grid, in this empty folder. {HERO} leads a small squad in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=rpg,sound,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 3 hand made 10x10 maps, 4 units against 5, 3 classes. Show move range, hit chance and damage before the click. Moves 3-6 tiles, most hits 70-95%, undo before acting, fast forward for enemies. Keep rules as plain data with a seeded random. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", called the same way. Make figures with the sprites tool. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Every rule gets a test without a screen. The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 20, 14 §4, 34 §3, 12 §1, 43 §9

## 21. Party RPG (turn-based party battles)
Also called: turn based rpg, party rpg, rpg with a team, classic rpg, battle menu rpg, heroes and quests, role playing game, rpg, fantasy adventure with a party, heroes against a dragon

**In one line:** Your little band grows up together, and each fight is a puzzle.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. The other 2D kinds are action games. The party battle is new.
**Already built:** kit `tale` gives talks, quests, bag, gear, shop, levels, chests, map, saves and screens from data files; it leaves fighting to you. Its rooms are side view, so a map seen from above is new (`MonMap` of `rpg` can hold it). Adding `tale` also brings `action`, `rpg`, `sound` and `touch`. `rpg` has a turn battle for creatures, one active per side, so take it as an example only. Also `sound`, `touch`, `test`.
**First version:** 1 town, 1 dungeon, 3 heroes, 6 enemy types, 1 boss.
**Numbers:** fight 30-90 s, boss 3-8 min. A level every 2-4 fights early. Weakness 1.5x, resist 0.5x. Healing item gives 30-50% hp. 3-5 status effects. Speed 1x, 2x, 4x. 4-6 menu choices on a phone.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=painted view=side height=160 moves=idle,walk,strike,hurt`. Enemies face the party with `flip_h`. For walking on the map make a second set with view `above`. Backgrounds and icons are drawn by code. First make the body: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb` gives a frog with these moves; copy the script for your own figure (43 §9).
**Build order:**
1. Battle rules as data: turn order by speed. Test: the fastest acts first.
2. Skills and elements. Test: fire on a weak foe does 1.5x.
3. Battle screen with turn order. Test: a whole fight ends from commands alone.
4. Town, dungeon, visible enemies. Test: touching one starts that fight and it stays beaten.
5. Items, levels, save point, boss. Test: a bot beats the boss without grinding.
**Traps:**
- Grinding to pass the story.
- Healers that only heal.
- Intros you cannot skip.
**Ready prompt:**
```
Make {NAME}, a 2D party RPG with turn based fights, in this empty folder. {HERO} and friends travel through {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=tale,sound,touch. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 1 town, 1 dungeon, 3 heroes, 6 enemy types, 1 boss. Write the battle rules yourself, apart from drawing: turn order by speed, weakness 1.5x, resist 0.5x, 3 status effects, speed 1x, 2x, 4x. The map is seen from above and enemies are visible on it. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", called the same way. Make figures with the sprites tool. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Every rule gets a test without a screen. The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 21, 39 §2, 39 §4, 22 §3, 43 §9

## 22. Rhythm action
Also called: rhythm game, music game, beat game, tap to the beat, note highway, fight on the beat, rhythm, dancing game, dance game, drum game, piano game

**In one line:** Your hands and the music become one.
**Start from:** `studio new` kind `jazz` when the game is a fight on the beat: it has a tune, a chart in beats and a sound delay measure. For falling notes, use `studio new` kind `blank`; the note lane, windows and grades are new.
**Already built:** `jazz` brings `game/chart.json`, `game/tune.txt` and `game/delay.gd`, which learns a late sound from 8 taps (it does not set a picture offset). Kit `sound` makes your own music from lines of text, and `SndBox` counts sounds for tests. Play the song with your own `AudioStreamPlayer`, so you can read its position. `touch` and `test` help too.
**First version:** 1 song, 2 charts, tap notes only, calibration, a grade screen.
**Numbers:** Perfect ±40-50 ms. Good ±80-100 ms. Miss beyond ±130-150 ms. Note travel 1.0-2.0 s. Offset -300 to +300 ms in 5 ms steps. Easy 1-2 notes/s, hard 5-8. Lead-in at least 2 s. Practice speed 75%.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/singer.glb name=singer look=painted view=side height=200 frames=8 moves=idle,jump,strike`. Notes, lanes and hit lines are drawn by code. First make the body: `python3 -B <studio>/tools/painted/frog.py bodies/singer.glb bare` gives a frog with these moves; copy the script for your own figure (43 §9).
**Build order:**
1. Song clock from the audio position. Test: it never goes backwards.
2. Chart in beats. Test: beat to seconds is right for the BPM.
3. Judge presses. Test: each window edge gives the right word.
4. Calibration for sound and picture. Test: 16 late taps give that offset.
5. Combo, grade, hold notes. Test: a perfect bot gets the top grade.
**Traps:**
- A clock made by adding up frame times.
- No calibration.
- Charts no person has played.
**Ready prompt:**
```
Make {NAME}, a 2D rhythm game, in this empty folder. {HERO} plays in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,touch. It gives a small board game that runs; replace its rules, picture and tests with this game. Make one own tune as text, in the format told in kit/sound/snd_song.gd, and play it with your own AudioStreamPlayer. First version: 1 song, easy and hard chart, calibration, grade screen. Take time from the audio playback position plus time since the last mix, minus latency. Charts hold beats. Perfect 45 ms, Good 90 ms, Miss past 140 ms. Lead-in 2 s. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", called the same way. Make figures with the sprites tool. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. Every rule gets a test without a screen. Own names, looks and music. The game stays 2D.
```
**Read more:** 02 genre 22, 40 §6, 05 §7, 04 §7, 43 §9

## 23. Tile-matching puzzle (match-3 / falling blocks)
Also called: match three, falling blocks, puzzle board, swap puzzle, gem matching, block puzzle, combo puzzle, match 3, bubble shooter, jewel game, tile game, merge game, merge things, falling bricks, stacking blocks, block stacking game, colour matching

**In one line:** One swap, and the board tumbles into chains.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. The other 2D kinds move a hero; this is a board. The rules are new.
**Already built:** no kit has board rules. `test` checks them without a screen, `sound` gives clicks and music, `sprite` paints pieces from text lines (`SprPaint`) and letters (`SprFont`).
**First version:** one rule only (swap or falling), 1 board, 5 piece types, 10 levels.
**Numbers:** board 7x7 to 9x9, or 10x20 for falling. 5-6 piece types. Swap 0.15-0.2 s. Clear 0.2-0.3 s. Fall 15-25 tiles/s. Hint after 4-6 s. Level 20-40 moves. Falling: 1 row per 0.8-1.0 s down to 0.05 s, lock delay 0.5 s.
**Pictures:** draw the pieces with `SprPaint`, each with its own shape and color. A cheering side figure: `node tools/pictures/sprites.mjs file=bodies/friend.glb name=friend look=painted view=front height=200 moves=idle,win`. First make the body: `python3 -B <studio>/tools/painted/frog.py bodies/friend.glb bare` gives a frog with these moves; copy the script for your own figure (43 §9).
**Build order:**
1. Board as numbers, find matches. Test: rows and columns of 3 are found.
2. Gravity and refill. Test: no holes stay.
3. Start and dead boards. Test: 1000 seeds give no ready match and always a move.
4. Swaps, chains, special pieces. Test: 4 in a row makes the special piece.
5. Level goals as data. Test: a bot wins every level.
**Traps:**
- Pieces that differ only by color.
- Long chains at slow speed.
- Copying the shapes and colors of a known game.
**Ready prompt:**
```
Make {NAME}, a 2D matching puzzle, in this empty folder. {HERO} cheers beside a board in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: swap and match 3, 8x8 board, 5 piece types with different shapes, chains, 10 levels with 20-40 moves. Keep the board as an array with pure functions and a seeded random. Swap 0.18 s, clear 0.25 s, hint after 5 s, reshuffle when no move exists. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", called the same way. A cheering figure may come from the sprites tool. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. Every rule gets a test without a screen. Own pieces, names and looks. The game stays 2D.
```
**Read more:** 02 genre 23, 14 §6, 04 §5, 40 §4, 43 §9

## 24. City builder / management
Also called: city builder, town builder, village sim, management game, colony builder, build and grow, city game, build a city, building a town, build houses and roads, zoo builder, theme park, train game, railway builder, hospital builder

**In one line:** Three huts become a busy town that you understand.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. `town` is 3D and no 2D kind builds on a grid. Building, needs and the economy are new.
**Already built:** no kit has city rules. `rpg` offers `MonSave`, a save with a second copy. `sprite` paints tiles from text lines, `touch` gives thumb buttons, `sound` and `test` as usual.
**First version:** 64x64 map, roads, 5 buildings, 3 resources, 3 milestones.
**Numbers:** map 64x64 to 128x128. 3-6 resources. First need after 2-3 min. New building every 5-10 min. One tick each 1-2 s at 1x; speeds 1x, 2x, 3x. 50-200 walkers drawn. Full refund within 5 s, then 50%. Autosave every 5 min.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/villager.glb name=villager look=pixel view=above height=24 frames=6 moves=walk`. This fits a flat grid; use `iso` only for a diamond map. Draw houses, roads and overlays as tiles. First make the body: `python3 -B <studio>/tools/painted/frog.py bodies/villager.glb bare` gives a frog with these moves; copy the script for your own figure (43 §9).
**Build order:**
1. Grid, place, remove, refund. Test: the refund is right before and after 5 s.
2. Road link. Test: a house with no road gets nothing.
3. Tick with chains (wood, planks, houses). Test: 100 ticks give the expected stock.
4. Needs, overlays, warnings. Test: a house without water is marked.
5. Milestones, speed, autosave. Test: save and load give the same town.
**Traps:**
- Problems you cannot see.
- A shortage that spirals with no warning.
- One heavy node for each person.
**Ready prompt:**
```
Make {NAME}, a 2D city builder seen from above, in this empty folder. {HERO} founds a town in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sprite,rpg,sound,touch. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 64x64 map, roads, 5 buildings, 3 resources in a chain, 3 milestones, pause and speed 1x to 3x. Simulate plain data on a timer, one tick per second, apart from drawing. Show each need as a map overlay with clear warnings. Full refund within 5 s. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", called the same way. Make figures with the sprites tool. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. Every rule gets a test without a screen. The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 24, 14 §4, 12 §1, 12 §3, 43 §9

## 25. Visual novel / narrative adventure
Also called: visual novel, story game, choice game, dating sim, interactive story, dialogue game, romance game, story with choices, talking game, love story, read a story, novel

**In one line:** A choice you made early comes back and matters.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. No walking is needed.
**Already built:** kit `tale` plays talks from a readable `talks.txt` with choices and moods (`TalTalk`), has a talk box with letters appearing and a log, portraits (`TalFace`: drawn faces, or your own picture for each mood under "faces" in people.json) and saves. Its talk speeds are fixed (about 20, 45, 90 a second, instant), so 35 needs your own box on `TalTalk`. It has 3 save slots, so many slots, thumbnails, auto mode and skip read lines are new. It brings `action`, `rpg`, `sound` and `touch` with it. Backgrounds are new.
**First version:** 1 chapter, 3 characters, 4 backgrounds, 5 choices, 2 endings.
**Numbers:** text 20-60 characters/s, default 35. Auto wait 1.5-3 s plus 0.03-0.05 s per character. 2-3 rows per line. A choice every 5-15 min. 3-5 endings in a full small game. 30-60 save slots. Text 28 px at 1080p, 32+ on phones.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/mira.glb name=mira look=painted view=front height=320 frames=4 moves=idle`. First `python3 -B <studio>/tools/painted/frog.py bodies/mira.glb bare` makes a sample body (43 §9); copy it for your figure. Per mood, change its face and cut one frame to a png. Paint backgrounds by code.
**Build order:**
1. Branch chart and script. Test: every talk can be reached and every path ends.
2. Box and portraits. Test: the first press shows the line, the second goes on.
3. Choices and flags. Test: a flag set early changes a later line.
4. Saves in many slots. Test: load returns the same line and flags.
5. Auto, skip read lines, hide box. Test: skip stops at an unread line.
**Traps:**
- Choices that change nothing.
- Branches that never join.
- Saving only at chapter ends.
**Ready prompt:**
```
Make {NAME}, a 2D visual novel, in this empty folder. {HERO} lives a story in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=tale. It gives a small board game that runs; replace its rules, picture and tests with this game. First draw the branch chart and write the script in talks.txt ("== name", "who mood: words", "> answer -> talk"; format in kit/tale/tal_script.gd). First version: 1 chapter, 3 characters with moods, 4 backgrounds, 5 choices, 2 endings. Write your own talk box on TalTalk: text 35 characters/s plus instant, 28 px at 1080p, a log, save anywhere, skip read lines. Branches join again. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", called the same way. Make figures with the sprites tool. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. Every rule gets a test without a screen. Own names, faces and words. The game stays 2D.
```
**Read more:** 02 genre 25, 23 §1, 23 §3, 22 §4, 43 §9

## 26. Arcade sports
Also called: sports game, arcade ball game, disc game, street sports, two player sports, ball and goal, goal game, couch versus sports, football game, soccer game, soccer, football, basketball, tennis, volleyball, hockey

**In one line:** fast, silly three minute matches where two friends shout at one ball.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. None of the other 2D kinds moves a team over a field. Ball, goals, passing and team AI are all new.
**Already built:** `sound` (effects such as throw, block, hit and coin, plus music, made by code). `touch` (thumb buttons that press the same actions as keys and pads). `sprite` (paints palettes, fonts and backgrounds by code). `test` (base for tests without a screen). The sport rules are new.
**First version:** 1 original disc sport seen from above, 1 arena, 3 against 3, pass, shoot, tackle, sprint, 1 computer level, 2 minute matches.
**Numbers:** match 2-4 min; field 1-3 screens wide; run 6-9 tiles/s; sprint 1.3x for 3-5 s of stamina; shot charge 0.3-1.0 s; a pass rolls to a stop in 2-3 s; one goal every 30-60 s; AI reaction 0.15-0.3 s.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/player.glb name=player look=pixel view=eight height=40 frames=8`. A first body with bones: handbook 43 §9. Team colors come from two copies of the body. Disc, goals, field lines and crowd are drawn by code.
**Build order:**
1. Ball with friction and wall bounce; test: a pass stops within 2-3 s.
2. One player: run, sprint, pick up, pass, charged shot; test: stamina ends after the set time.
3. Goals, score, clock, kick-off; test: a ball in the goal adds 1 and resets.
4. Brain for AI and human, same actions, attack and defend roles; test: 100 matches end with no stuck ball.
5. Marker, auto switch, follow camera; test: control goes to the nearest player.
6. Versus, cup, celebration; test: the cup reaches one winner.
**Traps:**
- A keeper that saves everything.
- The player cannot tell which figure is theirs.
- Hard mode that gives secret speed.
**Ready prompt:**
```
Build {NAME}, a 2D arcade sports game, in this empty folder. {HERO} leads a team in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,touch,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. Invent one disc sport with 3 or 4 rules. First version: top view, 1 arena, 3 against 3, pass, charged shot, tackle, sprint, one computer level. Match 2 minutes, charge 0.3 to 1.0 s, sprint 1.3x, AI reaction 0.2 s. Keep all rules apart from drawing and test them without a screen. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Own names, looks and sounds only. The game stays 2D.
```
**Read more:** 02 genre 26, 34 §1, 34 §3, 04 §4, 05 §1

## 27. Co-op party game
Also called: party game, couch co-op, local multiplayer, four player game, mini games, play with friends, same screen game, multiplayer game, co op, coop, game for two players, play with my brother, two players on one phone

**In one line:** four people on one couch, laughing and saving each other at the last second.
**Start from:** `studio new` kind `platform`: side view rooms of one screen as text, run and jump, nobody fights. New: joining, one device per player, a shared camera and the rounds.
**Already built:** `action` (the hero reads its buttons through a `control` callable, so each player can get its own device; `ActMap` builds levels from text). `feel` (dust, squash, camera shake). `sound` (effects and music). `test`. The camera of the kit follows one hero, so the group camera is new. The `net` kit is built on fighting rules; do not plan online here.
**First version:** 2 to 4 players, 1 co-op goal (carry a crate to the door), 5 one-screen levels, drop in and drop out.
**Numbers:** 4 players at most; co-op level 3-8 min; party round 1-3 min; camera zoom 1.0 to 0.8, eased over 0.3-0.5 s; off screen player pulled back after 2-3 s; respawn 2-3 s near a friend; join takes under 1 s.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=side height=34 frames=8`. 34 px fits the start, which wears `art/hero.tres` by itself. A first body: handbook 43 §9. Give each player a color and a shape marker drawn by code. Crates and doors are drawn by code.
**Build order:**
1. Dictionary from device to player, join screen; test: a fake pad 2 event moves only player 2.
2. Four heroes with their own `control`; test: each follows its own bits.
3. Group camera and pull back; test: zoom stays in 0.6-1.0.
4. Shared crate and door; test: the crate moves only with enough players.
5. Drop out, unplugged pad pauses; test: the round goes on after a leave.
6. Five levels and results; test: a bot team finishes each level.
**Traps:**
- A camera so far out that nobody sees.
- Joining only from the main menu.
- Keyboard and pad 0 share device number 0; tell them apart by event type.
**Ready prompt:**
```
Build {NAME}, a 2D co-op party game. {HERO} and friends play in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=platform folder=. title="{NAME}", and run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" first. First version: 2 to 4 local players, drop in and drop out, one carry-the-crate goal, 5 one-screen levels. Give each hero its own control function for its own device. One shared camera, zoom 1.0 to 0.8. Respawn 2 s near a friend. Each player has a color and a shape. Test joining, devices and crate rules without a screen. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Own names and looks only. The game stays 2D, no online.
```
**Read more:** 02 genre 27, 35 §6, 36 §1, 15 §3, 42 A8

## 28. Side-view tactics shooter
Also called: turn based shooter, aim and fire tactics, ricochet shooter, squad tactics, side view strategy, manual aim tactics, turn based artillery, artillery game, take turns shooting, tanks take turns

**In one line:** you aim by hand, bounce a shot off a wall and save your crew.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. The other 2D kinds move one hero in real time. Turns, action points, aiming and bounces are new.
**Already built:** `action` (`ActMap` reads rooms from lines of text with solid tiles, one-way platforms and ladders, and makes wall bodies). `sound` (shot, hit, block, door effects). `touch` (thumb buttons). `sprite` (fonts, palettes, tiles by code). `test`. All tactics rules are new.
**First version:** 3 rooms joined by hand, 3 crew, 3 guns, 2 enemy types, 1 goal (reach the exit).
**Numbers:** 2 AP per unit per turn; move up to 5 tiles for 1 AP; crew 8-14 hp; gun damage 3-8; headshot x1.5; cover x0.5; laser sway 1.5-3 degrees over 1.5-2.5 s; 1 bounce, 2-3 for a ricochet gun; enemy action 0.5-1.0 s.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/crew.glb name=crew look=painted view=side height=96 frames=8`. A first body: handbook 43 §9. Crates, metal walls, loot and the laser are drawn by code. Metal walls must look clearly different.
**Build order:**
1. Grid rooms and standing points with `AStar2D`; test: a unit reaches every point.
2. Turn state machine and AP; test: shooting ends the unit's turn.
3. One ray function with bounce, used by preview and shot; test: both paths are equal.
4. Head, body and cover damage; test: a head hit behind cover gives the set number.
5. Enemy that moves, aims with error; test: it never shoots through solid walls.
6. Loot, exit, crew levels, fast forward; test: a bot wins a mission in 6-12 turns.
**Traps:**
- Sway so big that aim is luck.
- A preview that shows every bounce.
- Enemies that fire from places you cannot see.
**Ready prompt:**
```
Build {NAME}, a 2D side view tactics shooter, in this empty folder. {HERO} leads a crew through {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=action,sound,touch,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 3 hand-made rooms, 3 crew, 3 guns, 2 enemy types, reach the exit. Each unit has 2 action points; moving up to 5 tiles costs 1, shooting costs 1 and ends its turn. Aim by hand with a swaying laser, 2 degrees. Headshot x1.5, cover x0.5, one bounce off metal. Preview and shot use the same function. Test rules without a screen. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 28, 18 recipe 4, 34 §1, 34 §5, 11 §8

## 29. Creature-collecting RPG
Also called: monster collecting game, catch monsters, creature battler, pet battle rpg, monster tamer, collect and evolve, monster rpg, catch and train animals, creature collecting

**In one line:** find, catch and raise your own team, then win together.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. Walking on a tile map seen from above is not in the other 2D kinds. Walking, the map screen and the battle screen are new.
**Already built:** `rpg` (creatures, types, moves and items from JSON; turn battles without pictures; party and box; levels and evolving; map data with grass and ledges, but no drawing; story scripts; safe saves; pixel creature art from shape lists). Catching is by song: low health, status and a song that fits the creature's mood raise the chance. `sound`, `touch`, `test`.
**First version:** 3 starters, 9 creatures, 4 types, 1 town, 1 route, 1 boss.
**Numbers:** start level 5; party 6, moves 4; wild battle 30-60 s; new species every 5-10 min; strong hit 2x, weak 0.5x; a level every 2-3 fights early; evolution near levels 16 and 32; encounters every 10-20 grass steps.
**Pictures:** the hero: `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=above height=32 frames=4`. Creatures are painted by `rpg` from shape lists, front and back. Tiles are drawn by code. A first body: handbook 43 §9.
**Build order:**
1. Data files; test: the data check reports no problems.
2. Battle with type chart; test: a strong move does double damage.
3. Song catching; test: low health raises the chance, one seed gives one result.
4. Map, grass, walking; test: paths give no encounters.
5. Party, box, save; test: save then load gives the same team.
6. Boss and balance; test: a bot wins without long grinding over 1000 battles.
**Traps:**
- A type chart nobody can remember.
- Starters that are not equal.
- Battle text that cannot be sped up.
**Ready prompt:**
```
Build {NAME}, a 2D creature collecting RPG, in this empty folder. {HERO} explores {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=rpg,sound,touch. It gives a small board game that runs; replace its rules, picture and tests with this game. Read handbook 39 §1 first. First version: 3 starters, 9 invented creatures, 4 types with clear strengths, 1 town, 1 route, 1 boss. Party 6, 4 moves, start level 5, strong 2x, weak 0.5x. Use the kit's battle and song catching. Test battles, catching and saves without a screen. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. All creatures, names and looks are our own. The game stays 2D.
```
**Read more:** 02 genre 29, 39 §1, 39 §2, 39 §4, 42 A6

## 30. Studio / business management sim
Also called: tycoon game, business sim, office management, company builder, run a shop, management game, startup sim, shop game, business game, money simulator, manage a company, run a store

**In one line:** grow a tiny team into a busy company, one risky launch at a time.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. This game is clicks, clocks and numbers. None of the other 2D kinds has that. The whole simulation and its screens are new.
**Already built:** `sound` (menu, coin and level up effects, music). `touch` (thumb buttons for keys and pads). `rpg` (`MonSave` writes a save with a second copy). `sprite` (fonts and palettes by code). `test`. The business rules are new.
**First version:** 1 office, 3 staff, 3 topics x 3 kinds of product, 1 milestone choice, review and sales screen.
**Numbers:** 1 game week every 5-10 s at 1x; speeds 1x, 2x, 4x; small project 8-16 weeks; cash for 6 months of costs; hype falls 2-5% per week; sales drop 20-30% per week after week 2; review score 1-10; each bug costs 0.1-0.3 points; 8-15 staff at most.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/worker.glb name=worker look=pixel view=iso height=48 frames=8`. A first body: handbook 43 §9. Desks, walls, icons and bars are drawn by code.
**Build order:**
1. Data stepped one day at a time, apart from screens; test: a year runs with no screen.
2. Project points, bugs, release; test: same team and seed give the same score.
3. Money, salaries, hype, warnings; test: a warning comes before cash hits zero.
4. Review that names its reasons; test: a low score lists a cause.
5. Office view, clock buttons, walking staff; test: 4x gives four times the days.
6. Hiring, upgrades, autosave; test: load equals save.
**Traps:**
- Hidden formulas; players must see why they failed.
- Staff that are only numbers.
- Waiting as the main thing to do.
**Ready prompt:**
```
Build {NAME}, a 2D business management sim, in this empty folder. {HERO} starts a small company in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,touch,rpg,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 1 office, 3 staff with names and skills, 3 topics by 3 product kinds, pause and 1x 2x 4x. A week takes 7 s. Cash lasts 6 months, hype falls 3% a week, review 1 to 10 with written reasons. Keep the simulation as plain data and test it without a screen. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Invented companies, names and looks only. The game stays 2D.
```
**Read more:** 02 genre 30, 12 §1, 12 §3, 14 §4, 14 §6

## 31. 2D soulslike
Also called: hard action game, punishing combat, boss fight game, dodge roll fighter, stamina combat, dark action adventure, die and retry action, souls like, very hard boss fights, difficult sword fights

**In one line:** each death teaches one more move, until you beat the boss.
**Start from:** `studio new` kind `castle`. It gives joined rooms and a seat to rest on, seen from the side. New: stamina, dropped currency, healing flask, enemy reset and careful slow attacks.
**Already built:** `action` (blows with weight, foes that warn, bosses as data, parry, hit stop). `feel` (blade light, dust, camera). `look` (films a move and names faults). `stage` (lit side view rooms). `sound` (effects and music that reacts). `draw` (pixel hero and foes from data). `touch`, `test`.
**First version:** 3 rooms, 1 checkpoint, 2 foe types, 1 shortcut, 1 boss with 4 attacks and 2 phases.
**Numbers:** stamina 100; light hit 12-18; roll cost 15-20; refill 30-45 per s after 0.4-0.8 s; roll 0.5-0.7 s with 0.2-0.3 s safe; wind-up 0.5-1.0 s; 3-5 flask charges healing 35-50%; walk back to boss under 30 s.
**Pictures:** the start draws and bakes its own bodies, 72 px tall: change `BODY` in `game/hero_body.gd` and the other `*_body.gd`. A further figure from a 3D file: `node tools/pictures/sprites.mjs file=bodies/keeper.glb name=keeper look=pixel view=side height=72`; a first body: `python3 -B <studio>/tools/painted/frog.py bodies/keeper.glb` (43 §9). Shrine and flask: code.
**Build order:**
1. Stamina for attack, roll, block; test: no action at empty stamina.
2. Committed attacks and roll safety; test: a hit in the safe window does no harm.
3. Checkpoint heals and resets foes; test: foes return after rest.
4. Drop and recover currency; test: a second death removes the old drop.
5. Shortcut and level up; test: the opened door stays open after load.
6. Boss as data; test: a bot can dodge every attack.
**Traps:**
- Wind-ups too short to see.
- Long walks back to the boss.
- Hitboxes larger than the swing.
**Ready prompt:**
```
Build {NAME}, a 2D side view hard action game. {HERO} crosses {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=castle folder=. title="{NAME}", and run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" first. First version: 3 rooms, 1 checkpoint, 2 foes, 1 shortcut, 1 boss with 4 attacks and a second phase at half health. Stamina 100, roll 0.6 s with 0.25 s safe, wind-ups 0.5 to 1.0 s, 4 flask charges. Currency drops on death. Test these rules without a screen, film moves with "node tools/godot/cli.mjs look move", and run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Own names and looks only. The start draws its own hero and foes: change BODY in game/hero_body.gd and the other *_body.gd and bake them as its AGENTS.md says. The studio tool sprites (a 3D body becomes 2D pictures) is for further figures and things. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. The game stays 2D.
```
**Read more:** 02 genre 31, 36 §3, 36 §4, 36 §5, 04 §3, 41 §9

## 32. Survival scavenger
Also called: survival game, scavenging, loot and survive, hunger and thirst, craft and survive, shelter game, day and night survival, survive on an island, zombie apocalypse, camping survival, crafting game

**In one line:** one more building before dark, or go home now?
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. Walking all ways seen from above is not in the other 2D kinds. Needs, searching, noise and night are new.
**Already built:** `tale` (bag with item counts, crafting from patterns, loot chances, three save slots with a backup, a clock of days and minutes, screens). It was made for story adventures and has no slot limit, weight or hunger. It needs `action`, `rpg`, `sound`, `touch` and `test`.
**First version:** 1 shelter, 3 buildings, 15 items, 5 recipes, 1 enemy type, survive 5 days.
**Numbers:** day 10-20 min; hunger empties in 1.5-3 game days; thirst twice as fast; starving costs 1-2% health per game hour; search 1-4 s; 10-20 bag slots; loot trip 3-8 min; 60-70% of containers hold something; 2-3x more enemies at night.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=painted view=above height=96 frames=8`. A first body: handbook 43 §9. Shelves, boxes, walls and item icons are drawn by code. Night is a CanvasModulate tint with PointLight2D lamps.
**Build order:**
1. Needs ticking with game time; test: hunger is empty after the set days.
2. Item data, bag limit; test: a full bag refuses one more.
3. Containers with loot rolled once from a seed; test: a reload gives the same loot.
4. Search bar, noise, enemy that hears; test: noise brings the enemy.
5. Shelter, crafting, sleep; test: a recipe takes its parts.
6. Night and goal; test: a bot survives 5 days.
**Traps:**
- Needs so fast that it becomes chores.
- So much loot that nothing is tense.
- One bad day that cannot be repaired.
**Ready prompt:**
```
Build {NAME}, a 2D top view survival scavenger, in this empty folder. {HERO} lives in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=tale. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 1 shelter, 3 buildings, 15 items, 5 recipes, 1 enemy type, survive 5 days. A day lasts 12 minutes, hunger empties in 2 days, thirst in 1, search takes 2 s, the bag has 12 slots, night brings twice the enemies. Test needs, loot and crafting without a screen. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Own names and looks only. The game stays 2D.
```
**Read more:** 02 genre 32, 11 §4, 12 §1, 14 §4, 41 §3

## 33. Arena bomber (grid maze bombs)
Also called: bomb game, maze bomber, bomb arena, grid party battle, blast the crates, last one standing, couch battle, bombs, bomb the blocks

**In one line:** box your friend in with bombs, and try not to catch yourself.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. Grid walking with corner help is not in the other 2D kinds. Keep it flat 2D, not the 2.5D option in the genre notes.
**Already built:** `sound` (blast, coin, warn and ko effects, music). `touch` (thumb buttons). `sprite` (palettes and fonts by code). `test`. The board, bombs, blasts and computer players are new.
**First version:** 1 arena, 2 players and 2 computer players, 3 power-ups (bomb, length, speed), sudden death, first to 3.
**Numbers:** arena 13x11 cells; walk 3.5-4.5 cells/s; corner assist within 30-40% of a cell; bomb timer 2.5-3.0 s; blast shown 0.5 s; start 1 bomb and length 2, caps 8; crates fill 60-70%; round 2-3 min; sudden death in the last 30-60 s.
**Pictures:** `node tools/pictures/sprites.mjs file=bodies/critter.glb name=critter look=pixel view=above height=32 frames=6`. A first body: handbook 43 §9. Blocks, crates, bombs, fire and power-ups are drawn by code.
**Build order:**
1. Board as data, moves without physics; test: a player cannot enter a block.
2. Corner assist; test: pressing up near a gap slides into it.
3. Bomb timer, plus shaped blast, chains; test: two touching bombs blow in the same frame.
4. Crates, power-ups, caps, sudden death; test: no cap is passed and the ring fills.
5. Computer players with a danger map; test: 200 rounds with few self kills.
6. Join, device per player, results; test: first to 3 ends the match.
**Traps:**
- No corner assist, so players snag.
- Blasts drawn larger than the hit cells.
- Computer players walking into their own fire.
**Ready prompt:**
```
Build {NAME}, a 2D arena bomb game, in this empty folder. {HERO} and rivals fight in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,touch,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 13 by 11 grid seen from above, 2 players and 2 computer players, 3 power-ups, sudden death, first to 3. Walk 4 cells per second with corner assist, bomb timer 2.7 s, plus shaped blast with chain reactions. Keep the board as plain data with no physics and test every rule without a screen. Make the figures with the studio tool sprites, which turns a 3D body into 2D pictures: node tools/pictures/sprites.mjs. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Own characters, names and arenas. The game stays 2D.
```
**Read more:** 02 genre 33, 18 recipe 6 (its rules, not its 3D look), 34 §1, 34 §3

## 34. Classic arcade (snake, brick breaker, paddle ball, one-tap flyer)
Also called: snake game, snake that grows, brick breaker, break the blocks, paddle ball, bat and ball game, one tap game, fly through the gaps, tap to fly, old arcade game, high score game, simple game for kids

**In one line:** One simple move, a rising pace, and just one more try.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. Its board from above, with one who walks cell by cell, is nearest to snake; balls, paddles and flying also need new movement. Pick one of the four first.
**Already built:** Kit `sound`: effects and music. Kit `touch`: thumb buttons. `test` runs rules without a screen. No kit has snake, ball or paddle rules.
**First version:** 1 of the four games, 1 screen, a score, a saved best score, restart with one press.
**Numbers:** starting values, not measured. Snake: 6-8 steps/s, up to 12, board 20x12. Ball: 45% of the screen height a second, +3% per 10 hits, never flatter than 20 degrees. Paddle 16% of the width. Flyer: gap 3 hero heights, a new gate every 1.6 s. Restart under 0.5 s.
**Pictures:** Body: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare` makes a frog; for your own figure change a copy of the script and run it with `PYTHONPATH=<studio>/tools/painted`. Then `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=side height=64`. Balls, walls and bricks are drawn by code.
**Build order:**
1. Fixed 60 Hz rules in `game/rules.gd`. Test: the same seed and presses give the same game.
2. Moving and bouncing or turning. Test: a fast ball never passes through a brick; a snake cannot turn back onto itself.
3. Score, losing, restart. Test: each way of losing ends the round once.
4. Rising pace and saved best score. Test: speed stops at its top; load equals save.
5. Sound, shake, sparks. Test: a bot plays 1000 rounds without a stuck ball.
**Traps:**
- A ball that loops sideways for ever.
- Two quick turns in one step get lost: keep a short queue.
- Hit shapes larger than the picture feel unfair.

**Ready prompt:**
```
Make {NAME}, a small 2D arcade game of snake. {HERO} leads the tail through {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,touch. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: a 20x12 board, 6 steps a second rising to 12, one kind of food, a wall or your own tail ends the round, score, saved best score, restart with one press, swipe, thumb buttons and keys. Put the rules in game/rules.gd and test each without a screen. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Make figures with the sprites tool from a 3D body. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. The game stays 2D. Own names and looks.
```
**Read more:** 04 §5, 05 §1, 08 §5, 14 §6, 41 §3

## 35. Idle / clicker
Also called: clicker game, tapping game, idle game, incremental game, number goes up, tap to earn, tap the button game, idle factory, auto collect game, upgrade game, money making game, game that plays itself

**In one line:** Tap, buy a helper, and watch the numbers run on their own.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. This game is clocks, buttons and numbers; all of its rules and screens are new.
**Already built:** Kit `sound`: coin and buy sounds, music. Kit `rpg`: `MonSave` writes a save with a second copy. Kit `touch` only for on-screen keys; big buttons take taps. `test` runs rules without a screen. No kit has an economy.
**First version:** 1 big tap button, 5 helpers, 10 upgrades, offline earnings, autosave.
**Numbers:** starting values, not measured. Tap gives 1. Helper price grows 1.15 times per buy. Each new helper costs about 10 times the last and earns about 7 times as much. First helper costs 15 and earns 0.5 a second. An upgrade doubles one helper. Something new every 30-90 s early on. Offline: 50% rate, at most 8 h. Autosave every 10 s.
**Pictures:** Body: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare` makes a frog; for your own figure change a copy of the script and run it with `PYTHONPATH=<studio>/tools/painted`. Then `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=side height=64`. Buttons, counters and coins are drawn by code.
**Build order:**
1. Money, helpers, prices as data in `game/data.gd`. Test: the tenth price is right.
2. Income by elapsed time. Test: one big step equals many small ones.
3. Buy and upgrade. Test: money never goes below zero.
4. Save and offline earnings. Test: load equals save; a clock set back gives nothing.
5. Screen, short number names, pop-ups. Test: a bot reaches the last helper within 30-60 min of game time.
**Traps:**
- Walls where nothing happens for ten minutes.
- Huge numbers that overflow whole numbers: use floats and short names.
- Saving only on quit; phones kill apps without asking.

**Ready prompt:**
```
Make {NAME}, a 2D idle clicker game. {HERO} builds up a busy business in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,rpg. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: one big tap button, 5 helpers, 10 upgrades, helper price times 1.15 per buy, offline earnings at half rate for at most 8 hours, autosave every 10 seconds. No paid items, no adverts. Put the rules in game/rules.gd and test each without a screen. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Make figures with the sprites tool from a 3D body. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. The game stays 2D. Own names and looks.
```
**Read more:** 08 §9, 12 §1, 12 §3, 14 §4, 14 §6

## 36. Classic board and card games (chess, checkers, solitaire, memory)
Also called: chess, checkers, draughts, solitaire, patience card game, memory game, find the pairs, board game, card game against the computer, play on one phone with a friend, four in a row, noughts and crosses

**In one line:** Old rules everyone knows, on a table that feels your own.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs and shows a board from above. Pick one game first. Its rules and computer player are new.
**Already built:** Kit `sound`: piece and card sounds. Kit `sprite`: small pictures from text lines (`SprPaint`) and pixel letters (`SprFont`). `test` runs rules without a screen. No kit has chess or card rules.
**First version:** 1 game, legal moves shown, undo, restart; for checkers or chess: two players or a simple computer.
**Numbers:** starting values, not measured. Piece slides 0.2 s. Card deals 0.05 s apart. Memory: 6x4 cards, a wrong pair stays 1.0 s. Computer looks 2-4 moves ahead and answers within 1 s. Touch targets at least 9 mm.
**Pictures:** Body: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare` makes a frog; for your own figure change a copy of the script and run it with `PYTHONPATH=<studio>/tools/painted`. Then `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=side height=64`. Boards, pieces and card faces are drawn by code.
**Build order:**
1. State and legal moves. Test: known positions give the right move count, forced jumps included.
2. Winning, drawing, ending. Test: each ending from a set position; 1000 random games all end or hit a move limit.
3. Tap or drag, marked targets, undo. Test: undo gives back the exact state.
4. Computer player with a seed. Test: it takes a free piece and never makes an illegal move.
5. Save and resume. Test: load equals save, with the same side to move.
**Traps:**
- Rare rules forgotten: castling, en passant, forced jumps, repeats.
- A computer that freezes the screen while it thinks.
- Tiny cards on a phone.

**Ready prompt:**
```
Make {NAME}, a 2D game of checkers seen from above. {HERO} is the opponent across the table in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 8x8 board, forced and multiple jumps, kings, legal moves shown, undo, restart, a draw after 40 moves without a capture, against a computer that looks 3 moves ahead and answers within 1 second. Put the rules in game/rules.gd and test each without a screen. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Make figures with the sprites tool from a 3D body. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. The game stays 2D. Own names and looks.
```
**Read more:** 08 §9, 12 §4, 15 §3, 41 §3

## 37. Quiz and word games
Also called: quiz game, trivia, question game, word game, guess the word, hangman style, crossword, word search, spelling game, letter puzzle, learning game, quiz for my class, typing game, math game, maths, counting game

**In one line:** Read, think, pick, and learn something on the way.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. This game is text and buttons; questions, word lists and scoring are new.
**Already built:** Kit `sound`: `SndBox.play("coin")` for right, `"block"` for wrong. Kit `sprite`: pixel letters (`SprFont`; the node that draws them needs texture_filter nearest). `test` runs rules without a screen. No kit has questions or word lists.
**First version:** 1 mode, 30 checked questions in a data file, rounds of 10, an explanation after each answer, a score.
**Numbers:** starting values, not measured. Question up to 120 letters. 4 answers. No timer by default; 20 s if wanted. Feedback 1.5 s or until tapped. Points 100, plus up to 50 for speed. Word guess: 5 letters, 6 tries. Text at least 20 px on the 540 high base window.
**Pictures:** Body: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare` makes a frog; for your own figure change a copy of the script and run it with `PYTHONPATH=<studio>/tools/painted`. Then `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=side height=64`. Panels and letters are drawn by code.
**Build order:**
1. Questions as data. Test: each has one right answer and no double.
2. Round, shuffle, score. Test: a seed gives the same order; no question repeats in a round.
3. Buttons and feedback by colour and sign. Test: a second tap counts for nothing.
4. Word rules if wanted. Test: double letters are marked right.
5. Long texts and saved progress. Test: the longest entry fits its button.
**Traps:**
- Wrong facts: list sources and let the owner check them.
- Copied question sets or word lists without a licence.
- Right answer always in the same place.

**Ready prompt:**
```
Make {NAME}, a 2D quiz game. {HERO} hosts the show in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 30 questions of your own wording in a data file, rounds of 10, 4 shuffled answers, no timer, a short explanation after each, score and best score. Give me the answers as a list to check. Put the rules in game/rules.gd and test each without a screen. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Make figures with the sprites tool from a 3D body. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. The game stays 2D. Own names and looks.
```
**Read more:** 12 §3, 12 §8, 15 §5, 23 §2

## 38. Point-and-click adventure (hidden objects, escape room)
Also called: point and click, escape room, hidden object game, find the things, mystery game, detective game, puzzle adventure, escape the house, tap to explore, find the key, riddle rooms

**In one line:** Look closely, pocket a clue, and the locked door gives way.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. Scenes, hotspots, the bag and the puzzles are new.
**Already built:** Kit `sound`: clicks, doors, music. Kit `sprite`: pictures from text lines and pixel letters. `test` runs rules without a screen. No kit has a point-and-click scene. Kit `tale` has talk and a bag, but its rooms are side view walking rooms.
**First version:** 1 room with 3 walls to look at, 6 things, 4 puzzles, a bag, a hint button, a way out.
**Numbers:** starting values, not measured. Hotspots at least 9 mm on a phone. Bag holds 8. Hint after 60 s without progress. A first room takes 10-15 min. Scene change 0.3 s. Hidden objects: 10 per scene, 3 free hints.
**Pictures:** Body: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare` makes a frog; for your own figure change a copy of the script and run it with `PYTHONPATH=<studio>/tools/painted`. Then `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=side height=64`. Rooms and things are drawn by code as flat shapes.
**Build order:**
1. Scenes, things and hotspots as data. Test: each name points to something.
2. Look, take, use on. Test: the wrong thing changes nothing.
3. Puzzles as flags. Test: a solver finds a way out from the start and no state is stuck.
4. Screen, bag, notes, hints. Test: each hotspot can be tapped.
5. Save. Test: load equals save.
**Traps:**
- Pixel hunting: tiny or dim things.
- Puzzle logic only the maker understands.
- A needed thing that can be lost.

**Ready prompt:**
```
Make {NAME}, a 2D point-and-click escape room. {HERO} must get out of a locked room in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 3 walls to turn between, 6 things, 4 fair puzzles with clues in sight, a bag, a hint button, save. Draw the rooms by code. Put the rules in game/rules.gd and test them without a screen, with a solver that escapes. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Make figures with the sprites tool from a 3D body. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 25, 11 §1, 11 §5, 23 §3

## 39. Digging and building sandbox (side view world of blocks)
Also called: block game, digging game, mining game, building game, dig and build, sandbox game, block world from the side, craft and build, dig down deep, build a house, find gems underground

**In one line:** Dig down, haul it up, and build what you like.
**Start from:** `studio new` kind `platform`: side view, run and jump, rooms as text, on kit `action`. New: digging, placing, a bag, a made world.
**Already built:** Kit `action`: the hero's run and jump, and `ActMap`, tiles from text whose `change` swaps one cell at run time. Kit `sound`: digging and placing. Kit `touch`: thumb buttons. `ActMap` knows only solid, one-way, ladder, spikes and weak: the game keeps its own list of block types and draws them through `ActMap.painter`. No kit makes worlds, bags or recipes.
**First version:** 1 world of 120x60 blocks, 5 block kinds, dig, place, a bag, save. No foes.
**Numbers:** starting values, not measured. Block 16 px. Reach 3 blocks. Dig time: earth 0.3 s, stone 0.8 s, ore 1.2 s. Bag 8 slots of 99. Hero 12x26 px and jump 50 px, about 3 blocks (set `TILE` 16, `size` 12x26 and `jump_height` 50 in `game/data.gd`; the start has 24, 14x30 and 62). Ore in 3-6% of deep cells. Sky 15 rows. Autosave every 30 s.
**Pictures:** Body: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare` makes a frog; for your own figure change a copy of the script and run it with `PYTHONPATH=<studio>/tools/painted`. Then `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=side height=28`. That fits the 16 px blocks. Blocks are drawn by code.
**Build order:**
1. World from a seed. Test: the same seed gives the same world, with safe ground at the start.
2. Dig with a mark on the target. Test: only cells in reach and in sight break.
3. Bag and placing. Test: no block inside the hero; counts stay right.
4. Camera and touch aiming. Test: the view stops at the world's edges.
5. Save changes. Test: load equals save.
**Traps:**
- `ActMap.change` rebuilds all wall shapes: keep the world small or split it.
- Digging yourself into a pit with no way out: allow building up.
- Fingers hiding the block they pick.

**Ready prompt:**
```
Make {NAME}, a 2D side view digging and building game. {HERO} digs and builds in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=platform folder=. title="{NAME}" kits=sound,touch. It gives a small run and jump game; keep the running, and replace its rooms, goal and tests. First version: a world of 120 by 60 blocks from a seed, earth, stone, wood, ore and gem, dig and place within 3 blocks, a bag of 8 slots, autosave, no foes. Put the rules in game/rules.gd and test each without a screen. Run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip" after every step. Make figures with the sprites tool from a 3D body. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. The game stays 2D. Own names and looks.
```
**Read more:** 36 §6, 36 §7, 38 §7, 08 §9, 02 genre 32

## 40. Cooking / serving against the clock
Also called: cooking game, restaurant game, serve the customers, make burgers, pizza shop, cafe game, food truck, chef game, kitchen rush, waiter game, bakery game, ice cream stand

**In one line:** Orders pile up and your hands must find the right rhythm.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. Its board, walker and tap-to-walk can become a kitchen with stations. Orders, cooking and patience are new.
**Already built:** `sound`: effects and music. `sprite`: small pictures and tiles from lines of text, pixel fonts. `test`: tests without a screen. `touch` only if you add thumb buttons; the start already takes taps. No kit has kitchen rules.
**First version:** 1 kitchen, 4 stations (ingredients, cooker, counter, bin), 3 dishes, carry one thing, 5 days.
**Numbers:** starting values, not measured: a day 120 s; a new order every 12 s, down to 7 s; at most 4 open; patience 40 s; cooking 6 s, burnt 5 s after ready; dish pays 10, tip up to 5; day goal 60 rising by 15.
**Pictures:** make the body with `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare` (needs numpy and Pillow), then `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=above height=64`. The word bare leaves out his sword. Food and stations: `SprPaint`.
**Build order:**
1. Items and stations as data. Test: each dish comes out of its steps, a wrong order does not.
2. Walk, take, put; a tap on a station walks beside it. Test: hands never hold two things.
3. Cooking clocks and burning. Test: ready at 6 s, burnt at 11 s.
4. Orders, patience, money. Test: a late guest leaves and pays nothing.
5. Days as a list. Test: a bot reaches each goal.
**Traps:**
- Long walks that are the only difficulty.
- Timers nobody can see.
- Dishes told apart by color alone.
- Taps on a phone that miss small stations.
**Ready prompt:**
```
Make {NAME}, a 2D cooking game against the clock, seen from above. {HERO} runs a little kitchen in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 4 stations, 3 dishes, carry one thing, 5 days of 120 s. Cooking takes 6 s and burns 5 s later; guests wait 40 s with a visible bar. Keys and taps both work. Put the rules in game/rules.gd and test them without a screen. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". Figures are made with the tool sprites from a 3D body. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. The game stays 2D. Own names and looks.
```
**Read more:** 04 §5, 12 §1, 12 §3, 14 §6, 41 §3

## 41. Small real-time strategy
Also called: rts, real time strategy, build a base and army, command soldiers, war game, army battle, gather and fight, conquer the map, little kingdom battle, send your troops, strategy game with units, capture the flags

**In one line:** Gather, build and strike before the other camp does.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. It has a grid, path finding and taps. Units in real time, fighting and the computer side are new.
**Already built:** `sound`: effects and music. `sprite`: tiles, pixel fonts. `test`: tests without a screen. No kit has strategy rules; the start's `way_to` begins only at its one walker.
**First version:** 1 map, 1 resource, 2 buildings, 3 units (worker, fighter, shooter), 1 computer opponent, win by taking its hall.
**Numbers:** starting values, not measured: map 32x20 cells; 60 logic steps a second; 30 units a side; worker costs 50, fighter 80, shooter 100; a load of 10 every 8 s; building takes 20 s; computer thinks every 1 s, first attack after 3 min; a match 8-12 min.
**Pictures:** make the body with `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb` or a changed copy of it, then `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=pixel view=above height=32`. Team colors need a shape mark too. Buildings and ground: `SprPaint`.
**Build order:**
1. Units walk to a cell around walls. Test: all arrive, none share a spot.
2. Select one, a box, or all of a kind; order. Test: the order reaches only those.
3. Gather and build. Test: money adds up.
4. Range, damage, death. Test: 3 fighters beat 2.
5. Computer side by the same orders, no hidden money. Test: it beats an idle player.
6. Bot matches. Test: rushing is not the only win.
**Traps:**
- Units that block each other in doorways.
- Selecting by box only, impossible on a phone.
- A computer that cheats.
- Too many unit types.
**Ready prompt:**
```
Make {NAME}, a small 2D real-time strategy game seen from above. {HERO} leads a camp in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,sprite. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 1 map, 1 resource, worker, fighter and shooter, 2 buildings, 1 computer opponent using the same rules. At most 30 units a side, matches of about 10 minutes. Select by tap, box or an all-fighters button. Put the rules in game/rules.gd with tests without a screen. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". Figures are made with the tool sprites from a 3D body. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 20, 34 §1, 34 §3, 12 §1, 41 §3

## 42. Ball and aim games (mini golf, pool, pinball)
Also called: mini golf, crazy golf, pool, billiards, pinball, flipper game, ball game, aim and shoot the ball, putting game, marbles, bowling, bounce the ball into the hole, trick shots

**In one line:** Aim, let go and watch the ball do what you meant.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. Replace its cells with free movement. Ball physics, aiming and tables are all new. Pick one of the three first.
**Already built:** `sound`: hits, coins and music. `test`: tests without a screen. `sprite`: fonts and small pictures. No kit has ball physics.
**First version:** mini golf, 6 holes: walls, slopes, one moving block. For pool: 1 table, 6 balls. For pinball: 1 table, 2 flippers, 3 bumpers.
**Numbers:** starting values, not measured: fixed step 120 a second; ball radius 8 px; top speed 900 px/s; rolling loses 200 px/s each second; wall keeps 80% of speed; hole takes a ball under 250 px/s; pull 0-160 px for power; pinball gravity 900 px/s2.
**Pictures:** balls, felt and walls by code. A cheering figure: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare`, then `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=painted view=front height=200 moves=idle,win`.
**Build order:**
1. One ball, friction, walls, own code in small steps. Test: at top speed it never passes a wall.
2. Aim by drag and by keys, with a short guide line. Test: same shot, same path.
3. Holes, pockets or bumpers and score. Test: a known shot scores.
4. Ball against ball where needed. Test: speed never grows on a hit.
5. Levels as data. Test: a searching bot finishes each hole.
**Traps:**
- Fast balls tunneling through thin walls.
- A ball that never stops.
- A finger hiding the aim.
- Pinball flippers that act as still walls.
**Ready prompt:**
```
Make {NAME}, a 2D mini golf game seen from above (or pool or pinball, if asked). {HERO} plays in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 6 holes, pull back to aim, stroke count, top speed 900 px/s, walls keep 80 percent. Write own ball physics at 120 fixed steps in game/rules.gd, with tests without a screen; a bot must finish every hole. Keys aim too. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". Figures are made with the tool sprites from a 3D body. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 26, 04 §5, 05 §2, 11 §1, 41 §3

## 43. Virtual pet
Also called: pet game, raise a pet, take care of an animal, feed my pet, baby animal game, digital pet, pet sim, grow a creature, look after a dragon, puppy game, kitten game, monster pet, cat game, dog game, horse game

**In one line:** A small friend who is glad you came back.
**Start from:** `studio new` kind `blank`, an empty 2D game that already runs. Its board goes away; the pet, its needs and time are new.
**Already built:** `sound`: effects and music. `sprite`: fonts and small pictures. `rpg`: `MonSave` writes a save with a second copy. `test`: tests without a screen. No kit has pet needs.
**First version:** 1 pet, 1 room, 4 needs (food, sleep, clean, fun), 1 mini game, 3 growth stages.
**Numbers:** starting values, not measured: needs 0-100; food falls from full in 6 h, fun in 4 h, clean in 12 h; time away counts at most 12 h; no need falls below 10 while away; care action 2-4 s; new stage after day 2 and day 6; a visit 2-5 min.
**Pictures:** make the body with `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare` or a changed copy of it, then `node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero look=painted view=front height=200 moves=idle,jump,win,hurt`. Room, food and bars by code.
**Build order:**
1. Needs as numbers, stepped by given seconds. Test: after 6 h of play food is empty; after 6 h away it stays at 10.
2. Save and time away. Test: load equals save; a clock set backwards changes nothing.
3. Care actions with a visible answer. Test: each raises its need.
4. Moods and growth. Test: good care reaches stage 3.
5. Mini game and shop. Test: coins add up.
**Traps:**
- A pet that dies or shames a child for being away.
- Nothing to do after one minute.
- Needs shown only as numbers.
- Trusting the phone's clock.
**Ready prompt:**
```
Make {NAME}, a 2D virtual pet game. The pet is {HERO} and it lives in {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=blank folder=. title="{NAME}" kits=sound,sprite,rpg. It gives a small board game that runs; replace its rules, picture and tests with this game. First version: 1 room, 4 needs from 0 to 100, one mini game, 3 growth stages, autosave. Time away counts at most 12 hours and the pet never dies. Put the rules in game/rules.gd, take the time as an input, and test without a screen. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip". The pet is made with the tool sprites from a 3D body. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb bare makes a frog. The game stays 2D. Own names and looks.
```
**Read more:** 04 §5, 12 §1, 12 §2, 12 §3, 43 §9

## 44. Side-view hack-and-slash
Also called: hack and slash, sword fighting game, slash the monsters, ninja game, knight fights enemies, combo fighting, action game with swords, kill the monsters, blade game, warrior game, samurai game, beat lots of enemies

**In one line:** Cut through a crowd in one unbroken, flashing string of blows.
**Start from:** `studio new` kind `side-action`. It fits almost as it is: run, jump, dash, blade, guard, foes. Add crowds, waves and a score.
**Already built:** combos of light and heavy (`game/combos.gd`), arts, launcher and air cuts, weapons, hit freeze and shake, warning foes, touch buttons, films of each move. `add` puts in another foe or hero. Waves, attack turns and a rank are not there.
**First version:** 1 room, 3 foe kinds (walker, flyer, shooter), 3 locked waves, a hit counter and a rank at the end.
**Numbers:** starting values, not measured: waves of 3, 5 and 7; at most 2 foes attacking at once; small foe hp 6 (the start's foe has 18); warning 28 steps; chain ends after 2 s without a hit; heal 2 after each wave.
**Pictures:** hero and foes are drawn by code (`hero_body.gd`, `foe_body.gd`; bake after a change). For an extra figure: `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb`, then `node tools/pictures/sprites.mjs file=bodies/hero.glb name=friend look=pixel view=side height=64`.
**Build order:**
1. Own look for hero and foe, bake. Test: `studio check` is green; look at a combo film.
2. Weak foes in groups. Test: a row of blows clears three.
3. Attack turns, through `_ready_to_attack` in `game/foe.gd`. Test: never more than 2 strike together.
4. Waves and locked room. Test: the next comes only when all are down.
5. Chain and rank. Test: a hit taken lowers the rank.
**Traps:**
- All foes striking at once.
- Sponge foes.
- A foe from `add` stands in the room from the start; waves must place their own.
- A sprite named `hero` or `foe` overwrites the baked ones.
- Changing `kit/`, which turns the check red.
- A new room without new test-walk digits.
**Ready prompt:**
```
Make {NAME}, a 2D side-view hack-and-slash. {HERO} fights through {WORLD}. Start in this empty folder with: node <studio>/tools/godot/cli.mjs studio new kind=side-action folder=. title="{NAME}". Read its AGENTS.md and keep its blade, guard and combos. First version: one room, 3 foe kinds, locked waves of 3, 5 and 7, at most 2 attacking at once, small foes with 6 health, a chain counter and a rank. Put the new rules in a new file, game/rules.gd, with tests without a screen, and never change kit/. After every step run "node tools/godot/cli.mjs studio check" and "node tools/godot/cli.mjs game strip", and film changed moves with "look move". Extra figures are made with the tool sprites from a 3D body. No 3D body yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes a frog. The game stays 2D. Own names and looks.
```
**Read more:** 02 genre 5, 36 §2, 36 §3, 34 §4, 41 §9
