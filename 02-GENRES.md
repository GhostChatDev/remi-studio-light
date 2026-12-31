# 2D genre cookbook

33 popular 2D genres. For each: the feeling, the core loop, the systems it must have, starting numbers, common mistakes, how to keep it small, how to build it in Godot, and games to look at **for vibe only**.

**Vibe only means:** play them to feel the pace and the fairness. Never copy their names, characters, levels, maps, music, art or logos. See 10-ORIGINALITY-AND-SAFETY.md.

Numbers assume 60 frames a second and a tile of 16 px (pixel art) or 64 px (HD art). "Tiles per second" works for both. More numbers in 04-FEEL-AND-MOTION.md.

How to pick: choose ONE main genre. You may add one flavor from a second genre (a "roguelite platformer", a "farming game with light combat"). Never three.

---

## 1. Precision platformer
![Precision platformer](design/genres/01-precision-platformer.webp)

- **Feeling:** "I died 40 times and every time it was my fault. Then I did it, and I felt great."
- **Core loop:** try a room (5-30 s), die, respawn at once, learn, try again, clear, next room.
- **Must have:** tight jump with coyote time and jump buffer, instant respawn (under 0.5 s), checkpoints every room, a death counter (as a badge, not a shame), clear hazard shapes, optional hard collectibles.
- **Numbers:** run 7-9 tiles/s, reach full speed in 0.05-0.1 s; jump 3-4 tiles high, apex 0.3-0.38 s; fall gravity 1.8-2.2x; coyote 0.1 s; buffer 0.1 s; respawn 0.3-0.5 s; spike hitboxes 2-4 px smaller than the art.
- **Mistakes:** slippery stopping, blind jumps (the camera does not show the landing), long walks back after death, hitboxes bigger than the art, one move that skips the whole level.
- **Scope tip:** one new idea per 8-12 rooms. 60-100 rooms is a full small game. Each room is one screen.
- **Godot:** CharacterBody2D player with a small state machine (idle, run, jump, fall, wall-slide); rooms as separate scenes with a `Room` script and a `RespawnPoint` Marker2D; TileMapLayer for solid tiles and a second one for hazards (Area2D or a physics layer named "hazard"); the camera snaps or slides between room bounds (Camera2D limits per room).
- **Vibe only:** Celeste, Super Meat Boy, N++, Dustforce.
- **Tested code:** 36-2D-ACTION-KIT.md (jump height that is exact, wall kick, dash).

## 2. Metroidvania
![Metroidvania](design/genres/02-metroidvania.webp)

- **Feeling:** "This big world slowly opens up. I remember that locked door from an hour ago, and now I can open it."
- **Core loop:** explore, find a blocked path, find a new ability, come back, open the path, find a secret.
- **Must have:** one connected map, a map screen that fills in as you explore, ability gates (double jump, dash, wall climb, swim), save rooms or benches, a few bosses, backtracking shortcuts that open from the far side.
- **Numbers:** a screen-sized room every 30-90 s of play; a new ability every 45-90 minutes; a save point at most 3-4 minutes apart; a shortcut back to the hub in each area; map coverage 60-70% on a first finish.
- **Mistakes:** a world too big for the team, backtracking with nothing new to see, unclear gates ("is this wall breakable?"), a map that does not show doors, too many currencies.
- **Scope tip:** small = 3 areas, 4 abilities, 3 bosses, about 120 rooms, 4-6 hours. Paper map first (a grid of squares), then build.
- **Godot:** each room a scene with its own TileMapLayer and `Door` Area2D nodes that name the target room and door; a `World` autoload that loads and frees rooms and stores which rooms were seen; abilities as flags in the save file; the map screen drawn from a room grid resource (`RoomInfo` with a grid cell and size).
- **Vibe only:** Hollow Knight, Ori and the Blind Forest, Axiom Verge, Super Metroid.
- **Full recipe:** 18-GAME-RECIPES.md, recipe 01 (a gothic castle with RPG levels and loot).
- **Tested code:** 38-CASTLES-AND-RUNS.md (rooms, gates, the proof that nobody gets stuck) and 36-2D-ACTION-KIT.md (the hero).

## 3. Action roguelite
![Action roguelite](design/genres/03-action-roguelite.webp)

- **Feeling:** "One more run. I got further this time, and I unlocked something."
- **Core loop:** start a run, fight through rooms, pick 1 of 3 upgrades, beat the boss or die, spend what you kept, start again stronger in choices (not only in numbers).
- **Must have:** random or shuffled rooms from hand-made pieces, a pick-1-of-3 upgrade screen, a hub between runs, something kept after death (unlocks, a currency), a seeded random so a run can be replayed for bugs.
- **Numbers:** run length 15-40 min; a room 30-90 s; an upgrade choice every 1-2 rooms; first boss at 8-12 min; a new player wins their first run around attempt 10-20; permanent power at most about 20-30% of the total (skill should matter more).
- **Mistakes:** pure random rooms (no hand-made shape), upgrades that are only "+5% damage", one build that always wins, long runs with no save on phones, meta grinding that hides that the game is too hard.
- **Scope tip:** small = 1 biome loop of 4 floors, 20 room pieces, 10 enemies, 30 upgrades, 2 bosses.
- **Godot:** `RunState` autoload (seed, floor, upgrades, hp); rooms as scenes picked from a list resource; `RandomNumberGenerator` with a saved `seed`; upgrades as custom Resources (`Upgrade.tres` with name, icon, effect id, numbers); a pool for bullets and hit effects.
- **Vibe only:** Dead Cells, Hades, The Binding of Isaac, Enter the Gungeon.
- **Full recipe:** 18-GAME-RECIPES.md, recipe 02 (a roguevania: random runs through metroidvania pieces).
- **Tested code:** 38-CASTLES-AND-RUNS.md (1,000 seeds that can all be finished, synergies with a roof) and 36-2D-ACTION-KIT.md.

## 4. Run-and-gun
![Run-and-gun](design/genres/04-run-and-gun.webp)
![Run-and-gun, arcade pixel](design/genres/04-run-and-gun-arcade-pixel.webp)

- **Feeling:** "Bullets everywhere, I'm running, jumping and shooting at once, and I just barely made it."
- **Core loop:** move right, shoot, dodge, pick up a weapon, beat the mini-boss, the big boss.
- **Must have:** 8-way aim (or 4-way + up), a few weapon types, clear enemy bullets (bright, round, slower than yours), boss fights with patterns, lives or a checkpoint system, optional 2-player co-op.
- **Numbers:** your bullets 900-1400 px/s at 1080p; enemy bullets 200-450 px/s; fire rate 6-10 shots/s; boss phases 3, each 20-40 s; boss telegraph 0.4-0.8 s; player hitbox much smaller than the sprite (40-60%).
- **Mistakes:** enemy bullets the same color as the background, off-screen shots, bosses with hp bars that do not move (no feedback), too much screen shake.
- **Scope tip:** small = 5 stages of 4-6 minutes, 5 bosses, 4 weapons.
- **Godot:** bullets as pooled Area2D (or draw thousands with one MultiMesh / a custom `_draw` and manual collisions if it gets heavy); weapons as Resources; boss as a state machine with an AnimationPlayer per attack; `VisibleOnScreenNotifier2D` to free or return off-screen bullets.
- **Vibe only:** Cuphead, Metal Slug, Contra.
- **Full recipe:** 18-GAME-RECIPES.md, recipe 05 (an arcade commando run-and-gun: vehicles you can ride, hostages, weapon letters, 2-player drop-in).
- **Tested code:** 37-RUN-AND-GUN-AND-BLADE-ACTION.md part A and 36-2D-ACTION-KIT.md.

## 5. Beat-'em-up
![Beat-'em-up](design/genres/05-beat-em-up.webp)

- **Feeling:** "I'm a one-person wrecking crew. Every punch lands with a crunch."
- **Core loop:** walk right, a wave of enemies comes, fight it, the screen unlocks, walk on, boss.
- **Must have:** a combo chain (3-4 hits), a launcher or knock-down, grabs and throws, a special move with a cost, enemy types that each need a different answer, depth lanes (move up/down on a floor), waves that lock the screen, 2-player co-op if you can.
- **Numbers:** hit-stop 4 frames per hit, 6-8 on the last hit of a combo (the crowd row of the table in 36 §3); combo window 0.25-0.4 s between presses; at most 2-3 enemies attack at once (others wait their turn); enemy wind-up 0.4-0.6 s; depth hit range ±12-20 px on the floor.
- **Mistakes:** all enemies attack together, hits that do not show (no hit-stop, no flash), depth lanes where you miss by 2 px, long fights with sponge enemies.
- **Scope tip:** small = 5 stages of 8-12 minutes, 8 enemy types, 5 bosses, 2 heroes.
- **Godot:** characters on a flat floor: keep x and a "depth" y, and a separate height for jumps (a child Node2D offset for the sprite, the shadow stays on the floor); sort draw order by y (`y_sort_enabled` on the parent); hitboxes and hurtboxes as Area2D children switched on by the AnimationPlayer; an "attack token" system in the `Arena` node so only 2-3 enemies may attack.
- **Vibe only:** Streets of Rage 4, Teenage Mutant Ninja Turtles: Shredder's Revenge, Castle Crashers.
- **Full recipe:** 18-GAME-RECIPES.md, recipe 03 (side-scrolling combo action RPG: air combos, juggles, a hub, crafting).
- **Tested code:** 36-2D-ACTION-KIT.md (blows, cancels, freeze, foes that warn) and 34-COMPUTER-OPPONENTS.md (only two attack at once). A lane you can walk up and down isn't built.

## 6. Shoot-'em-up (shmup)
![Shoot-'em-up (shmup)](design/genres/06-shmup.webp)

- **Feeling:** "I'm weaving through a storm of beautiful bullets, calm and focused."
- **Core loop:** fly, shoot, dodge patterns, collect power, beat the stage boss.
- **Must have:** a tiny player hitbox (shown in focus mode), a focus/slow-move button, bullet patterns (aimed, rings, spirals, walls), power-up levels, a bomb that clears bullets, score chaining.
- **Numbers:** player hitbox 2-6 px at 320x240 (a dot); normal speed 4-5 px/frame, focus 2 px/frame; enemy bullets 1.5-4 px/frame; up to 300-800 bullets on screen (pool them); stage 3-5 min.
- **Mistakes:** bullets you cannot see against the background, random patterns (players learn patterns, so make them fixed), a big hitbox, slowdown on phones.
- **Scope tip:** small = 5 stages, 3 ships, 1 difficulty curve plus an easy mode.
- **Godot:** bullets drawn in one `_draw` call or with MultiMeshInstance2D, moved in one script loop, with circle-distance checks against the player (faster than one Area2D each); patterns as small scripts or Resources (count, speed, angle step, delay); vertical screen 9:16 or 3:4 for phones.
- **Vibe only:** Touhou series, DoDonPachi, Ikaruga, Sky Force.

## 7. Endless runner / auto-runner
![Endless runner / auto-runner](design/genres/07-endless-runner.webp)

- **Feeling:** "One thumb, quick reflexes, one more try for a better score."
- **Core loop:** the hero runs on their own, you jump, slide or switch lanes, collect, die, see your score, try again.
- **Must have:** 1-3 actions only, speed that slowly rises, chunks of level glued at random (hand-made pieces), coins or a score, quick restart (under 2 s), daily or weekly missions for return.
- **Numbers:** start speed 6-8 tiles/s, rises 2-4% every 10 s, max about 1.8x start; a chunk 3-6 s long; first obstacle no sooner than 3 s in; reaction time given at max speed at least 0.35-0.5 s; touch: tap anywhere = jump, swipe = slide (or two big halves).
- **Mistakes:** unfair chunk joins (two hard pieces glued), too many buttons, ads after every death, speed so high that seeing is guessing.
- **Scope tip:** small = 40 chunks, 3 themes, 1 hero with cosmetics.
- **Godot:** the player stays still in x and the world moves, or the camera follows; chunks as scenes with an entry and exit Marker2D, spawned ahead and freed behind; difficulty tags on each chunk (easy/medium/hard) so the picker can ramp; `Parallax2D` layers for speed feel.
- **Vibe only:** Jetpack Joyride, Canabalt, Alto's Adventure.

## 8. Kart or combat racing (2D: top-down or side view)
![Kart or combat racing](design/genres/08-kart-racing.webp)

- **Feeling:** "A chaotic race with friends. I'm behind, then I grab a lucky item and pass everyone at the line."
- **Core loop:** pick a racer, race 3 laps, use items, drift, finish, unlock a cup or a racer.
- **Must have:** drift with a boost (hold to drift, release for a speed burst), item boxes with comeback luck (worse place = better items), boost pads, AI racers that follow a racing line, a lap counter and position, rubber-banding kept gentle, split-screen or online later.
- **Numbers:** top speed 10-16 tiles/s; drift boost tiers at 0.6 s, 1.2 s, 2.0 s of drifting (boost 1.2x, 1.35x, 1.5x for 0.5-1.0 s); item roll about 1 s; lap 30-60 s; AI speed within ±5-8% of the player; a race 2-4 min.
- **Mistakes:** an item that always wins (a guided bomb at 1st with no counter), rubber-banding so strong that skill does not matter, walls that stop you dead (scrape and slide instead), a camera that hides turns.
- **Scope tip:** small = 8 tracks, 6 racers, 6 items, 1 mode + time trial.
- **Godot (top-down):** RigidBody2D or CharacterBody2D car with your own grip model (split velocity into forward and side parts; kill most of the side part each frame, less while drifting); the track as a TileMapLayer or a Path2D racing line that AI follows with `PathFollow2D` look-ahead; checkpoints as Area2D in order to count laps and stop cutting. **Side view:** treat it like an auto-runner with lanes and ramps.
- **Vibe only:** Mario Kart (feel of items and drift), Micro Machines, Super Sprint, Hot Wheels Unleashed (energy).
- **Never:** a slot-machine look for items. Use a spinning box or wheel. Money never buys item rolls.

## 9. Puzzle-platformer
![Puzzle-platformer](design/genres/09-puzzle-platformer.webp)

- **Feeling:** "Aha! The answer was in front of me all the time."
- **Core loop:** enter a room, look, think, try, fail softly, find the trick, solve, a new twist on the same idea.
- **Must have:** one main idea (time rewind, a clone, switching worlds, carrying blocks, gravity flip), rooms that each teach one twist, quick reset (one button), little or no reflex pressure, hints that are optional.
- **Numbers:** a room 1-5 min to solve; teach each new twist in a safe room first; about 4-8 rooms per twist; a reset in 0.3 s; undo stack 100+ steps if moves are discrete.
- **Mistakes:** solutions that need perfect timing (players know the answer but cannot do it), puzzles with many "almost" answers, hidden rules, too many ideas at once.
- **Scope tip:** small = 1 core idea, 6 twists, 50 rooms. Design on paper or a grid editor before building.
- **Godot:** each room a scene; state as plain data (positions, switches) so reset and undo just reload the data; deterministic physics (avoid RigidBody2D for puzzle pieces: use grid moves or CharacterBody2D with fixed rules); a `RoomSolved` signal on the Events bus.
- **Vibe only:** Braid, Limbo (puzzles), Fez, Baba Is You.

## 10. Atmospheric horror platformer
![Atmospheric horror platformer](design/genres/10-horror-platformer.webp)

- **Feeling:** "I'm small and the world is big and wrong. I'm scared to walk forward, but I have to see what's next."
- **Core loop:** walk, notice a danger, hide or solve a small puzzle, escape, a moment of calm, deeper.
- **Must have:** slow, heavy movement (no double jump), light and dark as gameplay, sound doing half the work, chase scenes, deaths that are shocking but quick, almost no UI, no words or very few.
- **Numbers:** walk 2.5-4 tiles/s, run 5-6 tiles/s; jump low (1.5-2.5 tiles); respawn 1-2 s with a fade (the shock needs a beat); quiet moments of 30-90 s between scares; at most one big scare per 3-5 minutes (more is numbing).
- **Mistakes:** jump scares every minute, deaths that need trial-and-error with long reloads, dark that hides the floor (players should see the path, not the danger), loud music all the time (silence is scarier).
- **Scope tip:** small = 2-3 hours, 5 chapters, 3 chase set pieces. Mood beats content.
- **Godot:** `CanvasModulate` set dark, `PointLight2D` on the hero and lamps with soft shadows (`LightOccluder2D` on walls); ambience on its own bus with reverb; scripted chases with an AnimationPlayer driving the monster and the camera; a `Checkpoint` before every set piece.
- **Vibe only:** Limbo, Inside, Little Nightmares (mood), Darkwood (top-down dread).

## 11. Top-down action-adventure
![Top-down action-adventure](design/genres/11-top-down-adventure.webp)
![Top-down adventure, temple puzzle](design/genres/11-top-down-adventure-temple.webp)

- **Feeling:** "A world of secrets. Each new tool opens new places and new ways to fight."
- **Core loop:** explore the overworld, find a dungeon, solve rooms, get a tool, beat the boss, use the tool to reach new places.
- **Must have:** 8-way movement, a sword or main attack with a short arc, items as tools (bow, bombs, hookshot), dungeons with keys and a boss key, hearts as health, NPCs with hints, a map.
- **Numbers:** walk 5-6 tiles/s; attack arc 90-140 degrees, startup 3-5 frames; enemy contact knockback 3-5 tiles; i-frames 0.75-1 s; dungeon 30-60 min; a heart piece or upgrade every 15-25 min.
- **Mistakes:** diagonal movement faster than straight (normalize the vector), sword hitboxes that miss diagonal enemies, too much empty overworld, puzzles that need pixel-perfect pushes.
- **Scope tip:** small = 1 overworld, 3 dungeons, 4 tools, 4-6 hours.
- **Godot:** `Input.get_vector()` for normalized 8-way input; Y-sort for depth; TileMapLayer with several layers (ground, walls, decor above player); dungeon rooms as scenes or one big TileMapLayer with camera limits per room; tools as Resources with their own scene to spawn.
- **Vibe only:** The Legend of Zelda: A Link to the Past, Tunic, Hyper Light Drifter.

## 12. Tower defense
![Tower defense](design/genres/12-tower-defense.webp)

- **Feeling:** "My plan is working. Wave 30 crashes against my perfect maze."
- **Core loop:** see the path, place towers, start the wave, watch, earn money, upgrade, survive harder waves.
- **Must have:** a clear enemy path, 4-6 tower roles (single target, splash, slow, anti-air, support), upgrades per tower, a wave preview, fast-forward (2x, 3x), enemy types that counter one tower, a sell button.
- **Numbers:** first wave easy with 1-2 towers; waves 20-40 per map; a wave 20-60 s; wave hp grows about 8-15% per wave; boss every 10 waves; sell gives back 50-80%; build time zero (instant feedback).
- **Mistakes:** one tower that beats everything, no info on range or damage, invisible enemy armor rules, maps with only one good layout.
- **Scope tip:** small = 10 maps, 6 towers with 3 upgrades each, 12 enemy types.
- **Godot:** enemies on `Path2D` + `PathFollow2D` (or `NavigationAgent2D` for open mazes); towers find targets with an Area2D range and a priority (first, strongest, closest); tower and enemy stats as Resources in one folder (easy to balance in a table); waves as a Resource list (enemy, count, gap, delay).
- **Vibe only:** Kingdom Rush, Bloons TD 6, Plants vs. Zombies.

## 13. Farming / life sim
![Farming / life sim](design/genres/13-farming-life-sim.webp)

- **Feeling:** "A slow, warm life. Small daily goals. My farm grows and the town knows my name."
- **Core loop:** wake, water and harvest, sell, buy seeds, talk to people, a small adventure, sleep. Seasons change the plan.
- **Must have:** a day clock (one day 10-15 real minutes), energy or time as the limit, crops with growth days, seasons, an inventory and tools, townsfolk with schedules and friendship, gifts, a calendar, a safe place (home).
- **Numbers:** day 12-14 min real time; crops 3-12 days; a season 28 days (or shorter, 10-14, for a smaller game); energy enough for about 70-80% of what you want to do (makes choices); friendship 10 hearts, a short scene every 2 hearts.
- **Mistakes:** too many systems at once on day 1, inventory that fills too fast, NPCs with one line forever, a clock so fast that it stresses.
- **Scope tip:** small = 1 farm, 1 small town of 8-10 people, 2 seasons, 20 crops, 1 mine or fishing.
- **Godot:** `Clock` autoload emits `minute_passed`, `day_started`; crops as data (TileMapLayer custom data or a Dictionary of cell -> crop state) not one node each; NPC schedules as Resources (time -> place); dialogue in data files (JSON or a dialogue plugin); save every night.
- **Vibe only:** Stardew Valley, Harvest Moon (classic), Spiritfarer (warmth).

## 14. Deckbuilder roguelike
![Deckbuilder roguelike](design/genres/14-deckbuilder.webp)

- **Feeling:** "My deck is a machine I built. This combo just did 300 damage."
- **Core loop:** fight with a hand of cards, win, pick 1 of 3 new cards, walk a branching map, shop, rest, boss.
- **Must have:** energy per turn, a draw pile, hand and discard, intent display (enemy shows its next move), card rewards, relics/passives, a branching map, card removal (thinning matters), clear keywords with tooltips.
- **Numbers:** start deck 10 cards; hand 5; energy 3; a fight 3-6 turns; a run 30-60 min, 3 acts of about 15 rooms; card rarity about 60/30/10 common/uncommon/rare; elite every 4-6 rooms.
- **Mistakes:** text-heavy cards on phones (unreadable), too many keywords, a boss with no warning of its trick, no undo on misclicks for end-turn.
- **Scope tip:** small = 1 hero, 75 cards, 20 relics, 15 enemies, 3 bosses.
- **Godot:** cards as Resources (`Card.tres`: cost, type, target, effect list); effects as small scripts the battle runs in order; `Control` nodes for the hand with Tweens for card movement; battle logic as pure data and functions (easy to test headless: "this card does 6 damage").
- **Vibe only:** Slay the Spire, Monster Train, Balatro (card-game juice, without the casino look).

## 15. Fighting game (2D, 1 vs 1)
![Fighting game](design/genres/15-fighting-game.webp)
![Fighting game in the retro-modern arcade HD style](design/genres/15-fighting-game-hd.webp)
![Fighting game, classic arcade pixel](design/genres/15-fighting-game-pixel-classic.webp)
![Fighting game, mobile cartoon](design/genres/15-fighting-game-mobile-cartoon.webp)

- **Feeling:** "We read each other's minds. I blocked, punished and won by a pixel."
- **Core loop:** pick a fighter, best of 3 rounds, learn moves and matchups, rematch.
- **Must have:** walk, jump, crouch, block (back), light/medium/heavy or simple 2-3 attack buttons, specials, a throw, combos, a training mode with frame data, an AI opponent, local 2-player; online needs rollback netcode (big job, later).
- **Numbers (frames at 60 fps):** light 4-5 startup, 2-3 active, 8-10 recovery; heavy 10-15 / 3-4 / 18-25; throws 5-7 startup; hit-stop 8-16 frames by weight (the duel row in 36 §3); block stun shorter than hit stun; round 60-99 s; 2-4 frame input buffer.
- **Mistakes:** inputs that depend on frame rate, unclear hitboxes, an infinite combo, too many fighters before one feels right.
- **Scope tip:** small = 4 fighters, 4 stages, arcade + versus + training. Online later.
- **Godot:** fixed 60 Hz logic, integer frame counters (never float timers) so the game is deterministic; moves as Resources with frame data and hitbox rectangles per frame; draw hitboxes in a debug mode; input history buffer per player (last 30 frames) for special-move motions.
- **Mobile controls:** make touch buttons at least 10 mm wide (about 150 px on a 1080p phone) with a few millimetres of gap, and put them where thumbs rest: the d-pad or stick bottom-left, 3-4 round action buttons in an arc bottom-right; let players move and resize them. Replace motion inputs (a quarter circle plus punch) with a special button, or direction + special (forward + SP). Offer an auto-combo setting (tap punch for a 3-hit combo) next to a full "technical" mode. Keep health bars and the timer at the top, away from the thumbs, and make every button flash when pressed. In Godot, use TouchScreenButton nodes with `action` set to the same input actions as the keyboard and `visibility_mode` set to touchscreen only; read several fingers by the `index` of InputEventScreenTouch.
- **Vibe only:** Street Fighter II, Skullgirls, Them's Fightin' Herds.
- **Tested code:** 32-FIGHTING-GAME-RULES.md, 34-COMPUTER-OPPONENTS.md, 35-ONLINE-PLAY.md, 40-BAKED-SPRITES-AND-RETRO-SOUND.md; in 3D also 33-3D-FIGHTING-GAMES.md. Plans A1 and A2 in 42-ARCADE-RECIPES.md.

## 16. Physics puzzle
![Physics puzzle](design/genres/16-physics-puzzle.webp)

- **Feeling:** "I set it up, let it go, and watched it fall exactly right. Or hilariously wrong."
- **Core loop:** see the goal, place or aim things, release, watch the physics, retry with a better plan.
- **Must have:** stable physics, a quick retry, a "ghost" of the last try, 3-star scoring (optional), clear materials (wood breaks, stone does not, ice slides).
- **Numbers:** a level 30 s-3 min; physics at 60 Hz; objects between 0.5 and 4 tiles big (very small or very large objects jitter); at most about 100 active bodies on phones; retry under 0.5 s.
- **Mistakes:** chaotic results so players cannot learn, tiny objects tunneling through walls, levels solvable by luck, physics settings different per platform.
- **Scope tip:** small = 60 levels, 4 materials, 3 tools.
- **Godot:** RigidBody2D with `continuous_cd` on fast objects; physics materials (friction, bounce); freeze bodies until release (`freeze = true`); keep the same physics engine on all platforms; tests that simulate a level headless and check it can still be solved.
- **Vibe only:** Angry Birds, Cut the Rope, World of Goo.

## 17. Survivors-like (bullet heaven)
![Survivors-like (bullet heaven)](design/genres/17-survivors-like.webp)

- **Feeling:** "I'm weak, then 20 minutes later I'm a walking storm that melts the screen."
- **Core loop:** move only (attacks fire by themselves), collect XP gems, level up, pick 1 of 3 upgrades, survive the timer, unlock new heroes and weapons.
- **Must have:** auto-attacking weapons, XP gems with a pull radius, level-up choices, weapon evolutions (weapon + passive = big weapon), a run timer (15-30 min), a boss or swarm at set times, meta upgrades between runs.
- **Numbers:** level-up every 10-20 s early, every 40-90 s late; enemies on screen 100-400 (pool them, no physics bodies); move speed 4-6 tiles/s; first run 5-10 min until death; XP pull radius 1.5-2.5 tiles (grows with upgrades).
- **Mistakes:** frame rate crash at 300 enemies, upgrades with no visible change, no build variety, too many particles hiding enemy shapes.
- **Scope tip:** small = 1 map, 4 heroes, 15 weapons, 15 passives, 30-minute run.
- **Godot:** enemies as light Node2D (or one MultiMesh) moved in one manager script, with a spatial grid (cells of 2-4 tiles) for collision checks instead of thousands of Area2D; weapons as Resources plus a small scene; damage numbers pooled; performance test with 500 enemies in step 14.
- **Vibe only:** Vampire Survivors, Brotato, 20 Minutes Till Dawn.

## 18. Twin-stick shooter
![Twin-stick shooter](design/genres/18-twin-stick-shooter.webp)

- **Feeling:** "I'm dancing through a crowded arena, running one way and shooting the other, and nothing touches me."
- **Core loop:** enter an arena, a wave pours in, move with one stick, aim and fire with the other, grab pickups, clear the wave, next wave or next room.
- **Must have:** move and aim apart (left stick moves, right stick aims; the mouse aims on PC; two virtual sticks on phones), a dash with i-frames, a warning mark on the floor before an enemy appears, 4-6 clear enemy roles (chaser, shooter, tank, splitter, swarm), pickups that blink and fade, an aim line or reticle that shows where you aim even when not firing.
- **Numbers:** move 6-8 tiles/s, full speed in 0.05-0.1 s; fire rate 8-12 shots/s; your bullets 15-25 tiles/s, enemy bullets 4-8 tiles/s; stick dead zone 0.2 for moving, 0.25-0.3 for aiming; aim assist cone 5-10 degrees on a controller, none with a mouse; spawn warning 0.6-1.0 s; dash 3-4 tiles in 0.15 s, cooldown 0.6-1.0 s; player hitbox 50-60% of the sprite; a wave 30-60 s.
- **Mistakes:** enemies that appear on top of the player, aim locked to 8 directions on a stick (use the full angle), the aim snapping back to "right" when the stick is let go (keep the last direction), so many particles that bullets hide, mouse and stick tuned the same (they need different assist).
- **Scope tip:** small = 1 hero, 5 arenas, 8 enemy types, 6 weapons, 3 bosses. An endless mode reuses everything for free.
- **Godot:** CharacterBody2D player; `Input.get_vector()` once for moving and once more for aiming (aim actions on the right stick axes); with a mouse, aim = `get_global_mouse_position() - global_position`; store the last aim direction; bullets pooled (Area2D, or one manager script with `_draw` if there are hundreds); spawn points as Marker2D with a warning sprite that plays before the enemy is added; on phones two virtual sticks as your own small Control nodes (or an MIT-licensed plugin).
- **Vibe only:** Geometry Wars, Nuclear Throne, Assault Android Cactus, Robotron: 2084.

## 19. Stealth
![Stealth](design/genres/19-stealth.webp)
![Stealth, isometric museum heist](design/genres/19-stealth-isometric-diorama.webp)

- **Feeling:** "My heart races in the shadows. The guard walks past one step away and never sees me."
- **Core loop:** watch the guards, learn their routes, plan a path, sneak, hide or distract, reach the goal, slip out. If seen: run, hide, wait for the search to end.
- **Must have:** guards with vision cones you can see, clear alert states (calm, suspicious "?", alert "!", searching, back to calm), shadows or cover to hide in, noise (running is loud, walking is quiet), a distraction (throw a stone), a "how hidden am I" meter, a forgiving fail (guards search before you lose, checkpoints), a level score with no-kill and never-seen badges.
- **Numbers:** vision cone 60-90 degrees wide, 5-8 tiles long (about half that in darkness); time to be spotted 0.5-1.5 s (a meter that fills faster when you are closer); suspicious search 5-10 s; full alert 15-30 s, then back to patrol; sneak 2-3 tiles/s, run 5-6 tiles/s; noise radius: run 4-6 tiles, walk 1-2, sneak 0; a thrown stone is heard 5-7 tiles away; a checkpoint every 1-3 minutes; a level 5-10 minutes.
- **Mistakes:** hidden rules (players must see cones and hear noise), losing at the first glimpse, guards that see through walls or never turn around, random routes (players plan, so routes are fixed or clearly patterned), no feedback on whether you are hidden.
- **Scope tip:** small = 12-15 levels, 3 guard types, 3 tools (stone, smoke, something of your own), 1 hub.
- **Godot:** guard as CharacterBody2D with a state machine (patrol, suspicious, alert, search, return); sight = a distance check, an angle check (`facing.angle_to(to_player)`), then a ray (`RayCast2D` or `intersect_ray()`) so walls block it; the cone drawn as a `Polygon2D` built from 10-20 rays so it stops at walls; routes as `Path2D` or a list of Marker2D with wait times; noise as a signal on the Events bus (`noise_made(position, radius)`) that guards listen to; `NavigationAgent2D` for the search.
- **Vibe only:** Mark of the Ninja, Monaco, Invisible, Inc. (planning), Untitled Goose Game (playful sneaking).

## 20. Tactics RPG (grid, turn-based)
![Tactics RPG](design/genres/20-tactics-rpg.webp)

- **Feeling:** "Every turn is a little chess problem. I lost one unit, but my plan held and the win was mine."
- **Core loop:** look at the map, move each unit, attack or use a skill, end the turn, watch the enemy turn, win the battle, level up and pick skills, next battle.
- **Must have:** a square grid, move and attack range shown before you commit, a hit chance and damage preview, terrain that matters (high ground, cover, forest), unit roles (tank, archer, healer, mage, fast scout), enemy ranges you can check, undo a move before acting, a clear turn order.
- **Numbers:** map 10x10 to 16x16 tiles; 4-6 player units against 5-10 enemies; move range 3-6 tiles; bow range 2-5; most units die in 2-4 hits; hit chances shown as whole numbers, most attacks 70-95% (a 50% miss feels like theft); a battle 10-25 min; a level-up every 1-2 battles; enemy actions 0.3-0.6 s each, with a fast-forward button.
- **Mistakes:** hidden math (show the numbers before the click), long enemy turns you can't speed up, one class that is always best, permanent death with no warning and no "casual" option, maps where nothing happens for the first 4 turns.
- **Scope tip:** small = 15 battles, 6 classes, 1 story path, no base-building. Hand-made maps beat random ones in this genre.
- **Godot:** TileMapLayer for the ground with custom data per tile (move cost, defense bonus, height); `AStarGrid2D` for paths, and a flood fill with move costs for the blue "can move here" cells; units as Node2D with a `cell: Vector2i`, moved with a Tween; battle rules as plain data and functions (test headless: "an archer on high ground hits for 7"); the AI scores every possible move (damage it deals, danger it walks into) and picks the best.
- **Vibe only:** Into the Breach, Advance Wars, Fire Emblem (Game Boy Advance era), Final Fantasy Tactics.

## 21. Party RPG (turn-based party battles)
![Party RPG](design/genres/21-party-rpg.webp)

- **Feeling:** "My little band grows up together. Each fight is a puzzle of who acts when, and the story pulls me on."
- **Core loop:** explore a town or a dungeon, meet a fight, choose each member's action, win, get XP and items, level up, the story moves on.
- **Must have:** a party of 3-4 with different roles, a battle menu (attack, skill, item, defend, run), the turn order shown on screen, weaknesses and resistances (fire, ice ...), 3-5 status effects (poison, sleep, a buff), equipment and an inventory, save points or save anywhere, enemies visible on the map (better than random fights), a battle speed setting.
- **Numbers:** a normal fight 30-90 s, a boss 3-8 min; a level every 2-4 fights early on; weakness hit 1.5x damage, resist 0.5x; a healing item restores 30-50% hp; damage numbers that stay under 9,999; a dungeon 20-40 min with a save point in the middle; battle speed 1x / 2x / 4x; at most 4-6 menu choices on screen at once on phones.
- **Mistakes:** grinding needed to beat the story, too many fights in a row, menus 4 levels deep, healers that only heal (boring), long battle intros you can't skip, a cast so big that nobody gets a real story.
- **Scope tip:** small = 4-6 hours, 4 party members, 1 town hub, 3 dungeons, 25 enemy types, 5 bosses. Writing takes time: keep the cast small.
- **Godot:** the battle is its own scene; the world opens it with an encounter Resource and gets back a result (won, lost, ran); characters, enemies and skills as Resources (`Skill.tres`: cost, target, power, element, effects); turn order from a speed stat sorted each round (or a time gauge filled in `_process`); battle rules separate from the visuals (headless test: "fire on an ice slime does 1.5x"); a `PartyState` autoload saved with the game.
- **Vibe only:** Chrono Trigger, Sea of Stars, Final Fantasy VI, EarthBound (tone).

## 22. Rhythm action
![Rhythm action](design/genres/22-rhythm-action.webp)

- **Feeling:** "The music and my hands become one. I nailed the whole chorus and it felt like I was playing the song."
- **Core loop:** pick a song, notes arrive in time with the music, hit them on the beat, keep the combo, see the grade, try a harder chart.
- **Must have:** timing locked to the song's real position (never the game's own timer), a calibration screen (audio offset and visual offset), timing windows with clear feedback (Perfect, Good, Miss), a combo counter, hand-made charts (note maps), a practice mode at 75% speed, 2-4 difficulties per song, a lead-in before the first note.
- **Numbers:** timing windows: Perfect ±40-50 ms, Good ±80-100 ms, Miss beyond ±130-150 ms; note travel time on screen 1.0-2.0 s (players can change it); calibration offset from -300 to +300 ms in 5 ms steps; Bluetooth headphones often add 150-250 ms; a song 1.5-3 min; easy charts 1-2 notes/s, hard 5-8 notes/s; at least 2 s before the first note.
- **Mistakes:** timing from `_process` deltas added up (it drifts away from the music), no calibration (half the players think the game is broken), notes that look on time but are judged late, charts made by a tool and never played by a person, music you have no licence for.
- **Scope tip:** small = 10-15 songs, 3 difficulties each, 1 tap note + 1 hold note. Make or commission the music first: the music is the game. Every song needs a licence for commercial games (10).
- **Godot:** the song position each frame: `pos = player.get_playback_position() + AudioServer.get_time_since_last_mix() - latency - calibration_offset`, where `latency = AudioServer.get_output_latency()` is read once when the song starts (it is slow to call every frame). `get_playback_position()` alone only moves once per audio chunk, so it jumps; adding the time since the last mix smooths it. Never let `pos` go backwards (keep the larger of the old and new value). Charts store beats, not seconds: `seconds = first_beat_offset + beat * 60.0 / bpm`. Judge a press against `pos` at the moment of the input event. Calibration: play a click at 120 BPM (every 0.5 s), the player taps 16 times, the offset is the average of (tap time - click time); visual offset is set by eye on a flashing marker. The Web build has more latency: test it.
- **Vibe only:** Rhythm Heaven, Crypt of the NecroDancer, Melatonin, Muse Dash.

## 23. Tile-matching puzzle (match-3 / falling blocks)
![Tile-matching puzzle](design/genres/23-tile-matching-puzzle.webp)

- **Feeling:** "Swap, click, cascade! The board keeps tumbling into combos I didn't even plan."
- **Core loop:** look at the board, swap or drop a piece, match 3 or more, pieces clear and fall, chains go off, reach the level goal (or survive for a high score).
- **Must have:** a clear grid, matches of 3+ in a row, gravity and refill, a bonus for chains, special pieces for 4 and 5 in a row (or line clears for falling blocks), a hint after idle time, no dead boards (reshuffle when no move exists), level goals (clear 20 blue, break the ice) or an endless mode, pieces that differ by shape as well as color.
- **Numbers:** board 7x7 to 9x9 (match-3) or 10 wide x 20 tall (falling blocks); 5-6 piece types (4 is too easy, 7 feels random); swap 0.15-0.2 s; clear 0.2-0.3 s; fall 15-25 tiles/s with a small bounce; hint after 4-6 s idle; match-3 level 20-40 moves; falling blocks: start at 1 row per 0.8-1.0 s, faster each level down to about 0.05 s; lock delay 0.5 s; show the next 1-3 pieces.
- **Mistakes:** boards that start with matches already on them, boards with no possible move, long chains that take 10 seconds to finish (speed up animations as the chain grows), levels tuned so you "need" a paid booster (never, see 10), pieces that differ only by color.
- **Scope tip:** small = 1 core rule, 100 levels in 5 worlds of 20, 4 special pieces, 4 obstacle types. Levels are data, so they are cheap; test that each one can be won.
- **Godot:** the board as a 2D Array of ints (piece type, -1 = empty), never nodes for the rules; a `Board` script with pure functions (`find_matches()`, `apply_gravity()`, `refill()`, `has_move()`) tested headless; sprites only show the data and move with Tweens; a seeded `RandomNumberGenerator` so a level always starts the same; for falling blocks a "bag" picker (every piece once per bag, shuffled) so no piece is missing for long.
- **Never:** a copy of a famous falling-block game's look (its exact set of shapes with its colors, board size and name is a known legal risk). Make your own pieces or your own twist.
- **Vibe only:** Bejeweled, Puyo Puyo, Tetris Effect (flow), Lumines.

## 24. City builder / management
![City builder / management](design/genres/24-city-builder.webp)

- **Feeling:** "I started with three huts. Now a busy little town hums along, and I know why every street is where it is."
- **Core loop:** place roads and buildings, people move in, they need things (food, water, work, fun), fix what is missing, earn money, unlock new buildings, grow.
- **Must have:** a grid to build on, roads or another link rule, 3-6 resources with clear chains (wood -> planks -> houses), needs shown on hover and as map overlays (water, happiness), pause and speed buttons (1x, 2x, 3x), clear warnings ("no water in the north"), goals or milestones, undo for the last placement, autosave.
- **Numbers:** map 64x64 to 128x128 tiles; the first need shows up in 2-3 min; a new building unlocks every 5-10 min early on; 3-6 resources (not 30); one simulation tick every 1-2 s at 1x; population can be thousands as a number, but only 50-200 walkers drawn on screen; full refund if you demolish within 5 s of placing, 50% after; autosave every 5 min and on quit.
- **Mistakes:** problems you can't see (give every need an overlay), one shortage that spirals into collapse with no warning, too many resources at the start, every person as a heavy node (the frame rate falls at 500), no goals so players drift and leave.
- **Scope tip:** small = 1 map style, 20 buildings, 4 resources, 10 scenarios or 1 sandbox with milestones. No traffic simulation in a first game.
- **Godot:** TileMapLayer for the ground and another for buildings (or building scenes placed on cells); the simulation as plain data stepped by a Timer, not in `_process`, kept apart from drawing so it can run at 3x and be tested headless; overlays as an extra TileMapLayer with colored tiles; walkers as one MultiMeshInstance2D or a few pooled Node2D; `AStarGrid2D` on road cells for paths; for an isometric look see style 14 in 03.
- **Vibe only:** SimCity 2000, Pharaoh, Pocket City, Factorio (production chains).

## 25. Visual novel / narrative adventure
![Visual novel / narrative adventure](design/genres/25-visual-novel.webp)

- **Feeling:** "I care about these people. My choice in chapter 2 came back in chapter 5, and it hurt in a good way."
- **Core loop:** read, look, choose, see what happens, the story branches or remembers, reach one of several endings, play again for the others.
- **Must have:** a text box with the speaker's name, portraits with 3-6 expressions each, backgrounds, choices that set flags, branches that join back (so writing stays small), save anywhere (many slots, each with a thumbnail, chapter name and date), a text speed setting, auto mode, a log of past lines, skip that skips only lines already read (on any playthrough), a button to hide the text box, step back one line (nice to have).
- **Numbers:** text speed 20-60 characters/s, default about 35, plus "instant"; auto mode waits 1.5-3 s plus 0.03-0.05 s per character after a line ends; one line at most 2-3 rows of text (about 120-200 characters); a choice every 5-15 min of reading; 3-5 endings in a small game; 30-60 save slots in pages of 6-10; text at least 28 px tall at 1080p (32+ on phones).
- **Mistakes:** choices that change nothing (players notice), branches that never join back (the writing doubles with every choice), walls of text, no skip on a second playthrough, saving only at chapter ends, one click that both finishes the line and skips the next (first click shows the whole line, second click goes on).
- **Scope tip:** small = 30,000-60,000 words (2-4 hours of reading), 4-6 characters, 10-15 backgrounds, 3 endings. Draw the branch chart and write the whole script before making art.
- **Godot:** option A: the Dialogic 2 plugin (MIT licence; timelines, characters with portraits, variables, choices, save/load and history are built in; check that its version matches your Godot 4.x). Option B: your own small format: one text file per scene with lines like `mira happy: "Line"`, `choice "Stay" -> stay`, `set met_mira = true`, `if met_mira -> label`, read into a list of commands; a `Story` autoload keeps the file, the line number and a `flags` Dictionary, so "save anywhere" just writes those three; read lines kept as a set of ids (file + line) in a separate file that every save shares; `RichTextLabel` with `visible_characters` (or `visible_ratio`) raised over time for text speed. Keep all text out of code so it can be translated (`tr()` with CSV or PO files).
- **Vibe only:** Phoenix Wright: Ace Attorney, VA-11 Hall-A, Night in the Woods, Oxenfree.

## 26. Arcade sports
![Arcade sports](design/genres/26-arcade-sports.webp)

- **Feeling:** "Fast, loud and a bit silly. One match, three minutes, and we're both yelling."
- **Core loop:** pick a team, play a short match, score, win, rematch or move up a cup.
- **Must have:** 2-4 buttons (pass, shoot, tackle or special, sprint), a ball and goal anyone can read at a glance, a marker on the player you control (and auto-switch to the one nearest the ball), a charge or power meter for shots, AI teammates and opponents, local versus, short matches, a goal celebration.
- **Numbers:** a match 2-4 min; a field 1-3 screens wide; run 6-9 tiles/s, sprint 1.3x with 3-5 s of stamina; shot charge 0.3-1.0 s; ball friction so a pass rolls to a stop in 2-3 s; a goal every 30-60 s on average (final scores like 3-2 or 7-5 feel good); AI reaction 0.15-0.3 s; difficulty from AI reaction time and aim, never from secret extra speed.
- **Mistakes:** a licensed sport you have no rights to (real leagues, teams, players and logos need paid licences), real rules that slow things down (offside, long stoppages), a goalkeeper AI that saves everything, a camera that loses the ball, not knowing which player you control.
- **Scope tip:** small = 1 original sport with 3-4 simple rules, 8 made-up teams, 3 arenas, a cup mode + versus. An original sport (for example "disc ball in a bouncing-wall arena") is safer than a licensed one and easier to remember.
- **Godot:** the ball as RigidBody2D, or CharacterBody2D with your own simple physics for full control (top-down: a fake height `z` and a shadow, like beat-'em-ups); players as CharacterBody2D that all read from a `Brain` (human input or AI), so both use the same actions; AI roles (attack, defend, support) pick target spots from the ball position; a Camera2D that follows the ball with look-ahead and zooms out a little when players spread; a `Match` node for score, timer and kick-offs.
- **Vibe only:** Windjammers, Speedball 2, Lethal League, Nintendo World Cup.

## 27. Co-op party game
![Co-op party game](design/genres/27-co-op-party.webp)

- **Feeling:** "Four of us on one couch, laughing, shouting and saving each other at the last second."
- **Core loop:** friends join with their controllers, pick characters, play a short round (together or against each other), see the results, next round.
- **Must have:** local co-op for 2-4 players, drop-in/drop-out (press a button on any pad to join at any time, leave from the pause menu, the game goes on), a join screen that shows which pad is which player, a color and a shape marker per player (P1 red circle, P2 blue triangle ...), a shared screen with a camera that fits everyone (or one-screen levels), a rule for players who fall behind (teleport, bubble or respawn near the others), short rounds, two players on one keyboard as an option.
- **Numbers:** party round 1-3 min, co-op level 3-8 min; 4 players max; camera zoom from 1.0 out to about 0.6 to fit everyone, eased over 0.3-0.5 s, never so far that a character is under about 32 px tall; a player off screen gets an arrow at the edge, then is pulled back after 2-3 s; respawn 2-3 s near a living player; joining takes one button and under 1 s; a pad that disconnects pauses the game.
- **Mistakes:** a camera zoomed so far out that no one can see, joining only from the main menu, pad 2 steering player 1 after a reconnect, friendly fire that ends friendships (make it a setting), rules that take 5 minutes to explain, online only (couch first).
- **Scope tip:** small = 1 co-op mode with 10-15 levels, or 10 party mini-games of about 1 minute each; local only. Online play is a separate, much bigger project.
- **Godot:** every input event has a `device` number: keep a Dictionary `device -> player` and only let each player read its own device (check `event.device` in `_input`, or read `Input.get_joy_axis(device, ...)` directly); the keyboard is also device 0, so tell it apart from pad 0 by the event type (`InputEventKey` vs `InputEventJoypadButton`); the `Input.joy_connection_changed` signal for plug and unplug (pause and show "Player 2: press any button"); `Input.get_connected_joypads()` on the join screen; one Camera2D at the middle of all players, zoom from the box around them (`Rect2.expand()`); a `SubViewport` per player only if you really need split-screen (each one draws the whole world again).
- **Vibe only:** Overcooked, TowerFall, Moving Out, Ultimate Chicken Horse.
- **Tested code:** 35-ONLINE-PLAY.md: two to four people carry one thing, tested with several programs on one machine, not over the internet. Plan A8 in 42-ARCADE-RECIPES.md.

## 28. Side-view tactics shooter
![Side-view tactics shooter](design/recipes/04-side-view-tactics-shooter.webp)

- **Feeling:** "I aimed it myself. The shot bounced off the wall behind the crate, hit him in the head, and saved my crew. No dice, my own hands."
- **Core loop:** pick a crew for the mission, enter the rooms, each turn move each unit and then aim and fire by hand, grab loot, reach the exit or beat the target, level up the crew, buy gear, next mission.
- **Must have:** a side view of rooms with floors, ladders, doors and cover; turns with action points; aiming by hand with a laser sight that sways a little (skill, not a hidden hit chance); ricochets off clearly marked metal walls; cover that halves damage; headshots; enemies that aim too (with a small error); loot crates in every mission; a crew that levels up; missions assembled from hand-made room pieces; fast-forward for enemy turns.
- **Numbers:** 2 AP per unit per turn (a move of up to 5 tiles = 1 AP; shooting = 1 AP and ends that unit's turn); crew 8-14 hp, gun damage 3-8; headshot x1.5 (the top quarter of the body); cover x0.5; laser sway ±1.5-3 degrees over a 1.5-2.5 s cycle; 1 bounce for most guns, 2-3 for a ricochet gun; enemy action 0.5-1.0 s each; a mission 6-12 turns (8-15 min); reinforcements after turn 6-8; 3-4 units per mission from a crew of 4-8.
- **Mistakes:** sway so big that aiming is luck, metal walls you can't tell from other walls, a preview that shows every bounce (no skill) or none (guessing), long enemy turns with no fast-forward, enemies shooting from places you couldn't see, rooms too big for 2 AP (a unit should reach cover in one move).
- **Scope tip:** small = 1 sector of 12 missions, 4 crew, 8 guns, 8 enemy types, 30 room pieces, 1 boss mission. Hand-made rooms, assembled; never fully random walls.
- **Godot:** each standing spot is a point in an `AStar2D` graph (links for walking, ladders, short jumps), units walk the path with a Tween; the laser is a `Line2D` built from `PhysicsDirectSpaceState2D.intersect_ray()`, and on a body in the "metal" collision layer the direction turns with `direction.bounce(hit_normal)`; the real shot uses the same function as the preview; head and body `Area2D` per unit (rays with `collide_with_areas` on); a turn manager state machine; damage, cover and headshot rules as plain functions tested headless.
- **Vibe only:** SteamWorld Heist, Worms (aiming by hand), XCOM: Enemy Unknown (turns and cover).
- **Full recipe:** 18-GAME-RECIPES.md, recipe 04 (the full plan: numbers, art, sound, build order, ready prompt).

## 29. Creature-collecting RPG
![Creature-collecting RPG](design/genres/29-creature-collector-rpg.webp)

- **Feeling:** "Every patch of tall grass might hide a new friend. My team is mine: I picked them, named them and raised them, and we win together."
- **Core loop:** explore a route, meet a wild creature, battle it, weaken it and catch it, level up and evolve, build a team of the right types, beat the next town's boss, fill the creature log.
- **Must have:** a starter choice (3 creatures, each strong against one and weak to another), a party of up to 6 plus a storage box, turn-based battles with 4 moves per creature, types with clear strengths and weaknesses, a catch device and a catch chance you can raise (lower HP, sleep), levels, XP and evolution, healing in every town, a creature log (seen / caught), creatures visible on the map or in clear "grass zones", a run button that works.
- **Numbers:** starters at level 5; party 6, moves 4; a wild battle 30-60 s; a new species every 5-10 min early on; catch chance 25-50% at full HP, 70-90% at low HP with a status; strong hit 2x, weak 0.5x (or 1.5x / 0.66x for softer); a level every 2-3 fights early; evolutions near level 16 and 32; a town boss every 60-90 min; level cap about 50 in a small game; random encounters every 10-20 steps in grass (never on paths).
- **Mistakes:** a type chart nobody can remember (start with 6-8 types and show the arrows), grinding needed to beat a boss, starters that are clearly unequal, 150 creatures with no time to make them feel different, battle text you can't speed up, a full party with no box.
- **Scope tip:** small = 40 creatures (12 families of 3 stages + 4 rare), 8 types, 60 moves, 1 region with 5 towns and 4 bosses. Each creature needs a battle front, a battle back and a small map sprite: design the families first, on paper.
- **Godot:** species as Resources (`Species.tres`: name, types, base stats, moves by level, evolves_to, sprites) and each caught creature as a small `Creature` Resource (species, level, xp, hp, moves, nickname); a `Party` autoload with an Array (max 6) and a box, saved with `ResourceSaver.save()` or JSON; grass zones as Area2D (`body_entered`) that roll `RandomNumberGenerator.randf()` per step; the battle is its own scene that gets an encounter and returns a result; the type chart as a Dictionary (`chart[attack][defend] -> 2.0`) kept out of the visuals so a headless test can check "water on fire does 2x"; HP bars as TextureProgressBar moved with a Tween.
- **Vibe only:** Pokémon Gold and Silver, Cassette Beasts, Monster Sanctuary, Dragon Quest Monsters.
- **Tested code:** 39-MONSTER-RPG.md (rules, balance, story scripts and the legal part: read it first). Plan A6 in 42-ARCADE-RECIPES.md.

## 30. Studio / business management sim
![Studio / business management sim](design/genres/30-studio-management-sim.webp)

- **Feeling:** "From a garage to a busy little studio. Every launch is a bet I planned for, and my team cheers when the reviews come in."
- **Core loop:** pick a project (topic + genre), put staff on it, watch it grow, make a choice at each milestone (more polish, more features, ship now), fix bugs, release, read reviews and sales, earn money and fans, hire and train, upgrade the office, start a bigger project.
- **Must have:** a calendar clock with pause and speed buttons (1x, 2x, 4x), staff with 3-4 skills (design, code, art, sound), a salary and a mood, a project with a progress bar and quality points per skill, a few clear stats always on screen (money, fans, hype, bugs), a review screen that says WHY a game scored what it did, money warnings before you go broke, office upgrades you can see, staff that walk around and talk (speech bubbles), autosave.
- **Numbers:** one in-game week every 5-10 s at 1x; a small project 8-16 weeks, a big one 30-50; 1-3 staff at the start, 8-15 at most; salaries paid monthly; starting cash for about 6 months of costs; hype falls 2-5% a week without marketing; sales peak in week 1-2 and drop 20-30% a week; review score 1-10 from quality against what fans expect; every unfixed bug costs about 0.1-0.3 points; a new office size every 5-10 projects.
- **Mistakes:** hidden formulas (players must see why a game flopped), staff who are only numbers (give them names, faces, likes), so many sliders that choices stop mattering, going broke with no warning, late-game money with nothing to spend it on, a speed that makes waiting the main activity.
- **Scope tip:** small = 3 office sizes, 12 staff, 8 invented topics x 6 genres, 3 milestone choices per project, 1 market that changes over 10 in-game years. Use made-up platforms and companies, never real ones.
- **Godot:** the simulation as plain data stepped by a Timer (`wait_time` = one in-game day, `timeout` signal), so speed is just a shorter `wait_time` and the rules can be tested headless; staff and projects as Resources (`Staff.tres`: skills, salary, mood; `Project.tres`: topic, genre, points per skill, bugs, progress); an isometric TileMapLayer (see style 14 in 03) with `y_sort_enabled` on the room and the staff; staff walk with `AStarGrid2D` or a NavigationAgent2D; the stats bar as a CanvasLayer with an HBoxContainer of icons and Labels and a ProgressBar; a `stat_changed` signal updates a Label only when its number changes.
- **Vibe only:** Game Dev Story, Game Dev Tycoon, Two Point Hospital, Mad Games Tycoon.

## 31. 2D soulslike
![2D soulslike](design/genres/31-2d-soulslike.webp)

- **Feeling:** "That boss killed me ten times. Each time I learned one more of its moves. Now I wait, dodge, hit twice and back off, and I win with one sip of health left."
- **Core loop:** leave the checkpoint, fight slow and careful through a dangerous path, open a shortcut back, die, lose your carried currency where you fell, walk back and pick it up, spend it at the checkpoint to level up, face the boss, learn, try again.
- **Must have:** a stamina bar that every attack, block and roll spends; slow, committed attacks you can't cancel halfway; a dodge roll with short invincibility; enemy attacks with clear wind-ups; a healing flask with a few charges that refill only at a checkpoint; checkpoints (a fire, a shrine) that heal you and bring all normal enemies back; currency dropped on death and lost for good if you die again before you reach it; shortcuts that loop back to the checkpoint; bosses that each teach one lesson (block this, roll through that, punish after this).
- **Numbers:** stamina 100; light attack 12-18, heavy 25-35, roll 15-20, block 10-25 per hit; stamina refills at 30-45 per second after a 0.4-0.8 s pause; roll 0.5-0.7 s with 0.2-0.3 s of invincibility; enemy wind-up 0.5-1.0 s (bosses up to 1.5 s); 3-5 flask charges, each heals 35-50% and takes 0.8-1.2 s to drink (you can be hit while drinking); checkpoints 3-6 minutes of play apart; walk back from checkpoint to boss under 30 s; a boss has 4-8 attacks and a second phase at about 50% health; level cost grows about 8-12% per level.
- **Mistakes:** wind-ups too short to see, attacks delayed only to trick, long walks back to a boss, stamina so small that you can't fight back, enemies that are just big health bars, hitboxes larger than the swing, a camera that hides the enemy in front of you, "hard" that means unfair instead of learnable.
- **Scope tip:** small = 3 areas around 1 hub, 12 enemy types, 4 bosses, 6 weapons, 4 hours. Make one area and its boss feel great before you build the rest.
- **Godot:** CharacterBody2D with a state machine where an attack state can't be left until its recovery ends (only a roll may cancel it, after the active frames); AnimationPlayer method tracks turn the hitbox Area2D `monitoring` on and off on exact frames; a hurtbox Area2D on every fighter, hits read from `area_entered`; stamina and health in a small `Stats` node, shown with two TextureProgressBar nodes (the second follows late with a Tween to show damage taken); a `Checkpoint` Area2D that saves with ConfigFile and resets enemies with `get_tree().call_group("enemies", "reset")`; the dropped currency is a scene placed at the death position, stored in the save file; hit-stop by pausing the AnimationPlayer for 0.05-0.1 s.
- **Vibe only:** Salt and Sanctuary, Blasphemous, Ender Lilies, Dark Souls (for the loop; it is 3D).
- **Tested code:** 36-2D-ACTION-KIT.md for the hero and the bosses; for 3D plan A7 in 42-ARCADE-RECIPES.md.

## 32. Survival scavenger
![Survival scavenger](design/genres/32-survival-scavenger.webp)

- **Feeling:** "Three tins, half a bottle of water, and it's getting dark. One more building, or go home now?"
- **Core loop:** leave the shelter, pick a place to loot, search shelves and boxes (it takes time and makes noise), avoid or fight what lives there, carry home what fits, eat, drink, craft, fix the shelter, sleep, start a harder day.
- **Must have:** health, hunger and thirst that drop over time; a small inventory (slots or weight) so every pick is a choice; containers you search with a progress bar; loot tables per kind of place (a pharmacy has medicine, a garage has tools); a day and night cycle with more danger at night; a shelter to store, craft and rest; crafting from scrap; noise and stealth; a map or minimap that fills in as you explore; a long goal (repair a radio, build a boat).
- **Numbers:** a day 10-20 minutes real time; hunger from full to empty in 1.5-3 game days, thirst about twice as fast; starving or thirsty costs 1-2% health per game hour; search 1-4 s per container (locked ones longer); inventory 10-20 slots or 15-30 kg; a loot trip 3-8 minutes; about 60-70% of containers hold something small, 5-10% something good; 2-3 times more enemies at night.
- **Mistakes:** needs that drain so fast that the game becomes chores, so much loot that there is no tension, empty containers everywhere, inventory screens with too many clicks, nights with nothing to do, one bad day that you can never recover from.
- **Scope tip:** small = 1 town with 8-12 buildings to loot, 40 items, 15 recipes, 3 enemy types, a goal in 15-30 game days.
- **Godot:** 3/4 top-down world from TileMapLayer layers (floor, walls, props) under a parent with `y_sort_enabled` so the player walks behind shelves; items as custom Resources (`Item.tres`: name, icon, weight, stack size, food and water values) and an `Inventory` Resource holding an Array of stacks, drawn in a GridContainer; containers as Area2D with a `LootTable` Resource rolled once from a saved seed; searching with a Timer and a ProgressBar; needs in a `Survival` autoload that ticks with game time; CanvasModulate for the day and night tint, PointLight2D for windows and lamps, LightOccluder2D on walls; NavigationAgent2D for enemies; the minimap from a second Camera2D in a SubViewport shown in a TextureRect.
- **Vibe only:** Project Zomboid, This War of Mine, Don't Starve, Darkwood.

## 33. Arena bomber (grid maze bombs)
![Arena bomber, 2.5D](design/genres/33-arena-bomber-2-5d.webp)
![Arena bomber, retro 16-bit pixel: stage mode with enemies and an exit hatch](design/genres/33-arena-bomber-retro-pixel.webp)

- **Feeling:** "I boxed my friend in with two bombs, ran round the corner, and then my own blast chained into a third bomb and caught me too. Everybody screamed. One more round."
- **Core loop:** walk the grid, drop a bomb, step out of its lines, the blast breaks crates, grab the power-ups that pop out, trap the others, be the last one standing; next round in a few seconds. Stage mode: clear the enemies, find the exit door under a crate, walk out.
- **Must have:** movement on a grid with **corner assist** (pressing up just past a corner slides you into the gap, so you never snag on block edges); bombs that sit on one cell, block walking and blow after a fixed timer; a blast in a **+ shape** along the row and column that stops at the first solid block and breaks the first crate it meets; **chain reactions** (a blast that touches a bomb sets it off at once); power-ups hidden in crates (+1 bomb, +1 blast length, +speed, kick, throw) with caps; a shrinking arena for **sudden death**; 2-4 local players on one screen, each with a pad, a strong colour and a shape marker; a quick results screen with wins per player; CPU players for solo play.
- **Numbers:** arena 13x11 cells inside a rim wall, a solid pillar on every second cell, about 60-70% of the other cells filled with crates (the 3 cells around each start corner always empty); walk 3.5-4.5 cells/s, +0.5 per speed power-up, cap 6.5; corner assist when you are within 30-40% of a cell of the gap; bomb timer 2.5-3.0 s, blast shown for 0.5 s; start with 1 bomb and a blast length of 2, caps 8 bombs and 8 length; about 30-40% of crates hide a power-up; a kicked bomb slides 6-8 cells/s until it hits something; a thrown bomb flies 3-4 cells over walls and bounces on; a round 2-3 minutes; sudden death in the last 30-60 s fills one rim cell every 0.25-0.5 s, spiralling inward; first to 3 wins takes the match.
- **Mistakes:** grid snapping that makes you miss gaps (no corner assist), bombs that blow on a random timer, blasts drawn bigger or smaller than the cells they hit, power-ups with no cap (a 12-length blast ends every round in one move), rounds that drag because nobody can reach anybody (no sudden death), CPU players that walk into their own blast or freeze in a corner, too-similar player colours.
- **Scope tip:** small = 1 arena with 3 layouts, 4 characters with one colour each, 5 power-ups, versus for 2-4 players and CPUs, no online. Stage mode (10-20 small stages, 3 enemy types, an exit door) is the second step, never the first.
- **Godot:** keep the rules on a 2D grid: a `Board` with `Dictionary` or `Array` lookups by `Vector2i` (solid, crate, bomb, fire, power-up), and moves done in code, **no physics for movement**; a player's position is a float along one axis between two cell centres, and corner assist nudges the other axis toward the gap. A bomb is a node with a `Timer`; the blast walks out from the cell in the 4 directions one cell at a time and stops at the first solid or crate; chains go through one queue so they all happen in the same physics frame. Each player has its own device id (`InputEvent.device`) and its own set of actions (`p1_bomb`, `p2_bomb` ...) made with `InputMap.add_action()` when a pad joins. CPU players build a **danger map** every step: every cell a ticking bomb's blast would reach (with the time it blows), and they never step into a cell that will burn before they could leave it, then path with `AStarGrid2D`. **2.5D look:** a 3D scene (a `GridMap` with a `MeshLibrary` of block, crate and floor meshes, or `MeshInstance3D` blocks) under a fixed `Camera3D` looking down at about 55-65 degrees, with the game logic still on the 2D grid (cell to world: `Vector3(cell.x, 0, cell.y)`); or pre-render the 3D models to sprites and draw them in a `TileMapLayer` with Y-sort (style 11).
- **Vibe only:** Bomberman (classic multiplayer), Ultimate Chicken Horse (couch chaos). Copy nothing: no characters, helmets, logos or arena layouts.
- **Full recipe:** 18-GAME-RECIPES.md, recipe 06 (a 2.5D arena bomber party game: four toy-like critters, kick and throw, sudden death).

---

## Mixing genres safely
- Keep the **main loop** from one genre. The flavor adds one system, not a second game. Good mixes: platformer + roguelite (random rooms), farming + light dungeon, runner + racing items, tower defense + a hero you move.
- If a mix needs two full control schemes (driving and platforming), make each one simple.
- Write the mix in the brief in one sentence: "a precision platformer where the rooms shuffle each run". If you can't say it in one sentence, it is two games.

## Which genres are good first games
| Easier (small team, clear scope) | Medium | Hard (save for later) |
|---|---|---|
| Endless runner, precision platformer (one-screen rooms), puzzle-platformer, physics puzzle, survivors-like, shmup, twin-stick shooter (one arena), tile-matching puzzle, short visual novel | Tower defense, deckbuilder, top-down adventure, run-and-gun, horror platformer, beat-'em-up, stealth, rhythm action (calibration takes care), arcade sports, co-op party game (local only), tactics RPG (hand-made maps), side-view tactics shooter (hand-made rooms), arena bomber (local versus first, CPUs later) | Metroidvania, action roguelite, farming sim, kart racing with AI, fighting game (online rollback), party RPG, city builder |
