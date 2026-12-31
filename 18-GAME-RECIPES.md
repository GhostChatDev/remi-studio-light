# Game recipes

Six complete plans for making **our own** game with a much-loved kind of look, feel and mechanics. A recipe is a genre (02) + an art style (03) + feel numbers (04) + a build order (07), already picked to fit together. Start from one, change it, make it yours.

**Vibe only, again:** each recipe names real games to play for the pace and the feeling. Nothing from them goes into our game: no names, characters, maps, enemies, weapons, story, music, sounds, menus or art. Every name in this file (heroes, places, items) was made up for this handbook and has **not** been searched: run the search test before you use one (10 section 1, 06 section 9).

**All numbers are starting targets**, not rules, at 60 frames a second, in tiles (T) and seconds (s), like 02 and 04. Write them in FEEL.json, play, change one at a time (04 section 9).

**Your idea leads.** A recipe is a toolbox, not a replacement for your idea. Start from your own idea and reference pictures, take the parts of a recipe that fit, and let Ghost Code fill the rest into a complete game. If a recipe and your idea disagree, your idea wins.

**How to use a recipe:**
1. Read the feeling, the special mechanics and the **small first version**. Your first game with a recipe is the small version, never the full game.
2. Copy the recipe's **Ready prompt** into a new session. It is step 0 of 07 with the recipe filled in.
3. Follow 07 step by step as usual. The recipe's **build order** says what each step adds for this kind of game.
4. **Start from tested code.** 01 and 02: 38 and 36. 03 and 05: 36 and 37. 06 for more people: 34 and 35. Pixel sheets made in Godot: 40. Eight shorter plans that start straight from the kits are in 42-ARCADE-RECIPES.md. Where a number there was measured and differs from one here, trust the measured one.
5. All six are "medium" or "hard" genres in 02. If this is your very first game, make an easier genre first, or cut the small version even more.

| Recipe | Genre (02) | Art style (03) | Hardness | Small first version |
|---|---|---|---|---|
| 01 Gothic castle metroidvania | 2 Metroidvania + RPG flavor | 2 or 21 | hard | 1 castle wing, 40-50 rooms, 2 bosses, 1.5-2 h |
| 02 Roguevania action | 3 Action roguelite + 2 | 22 or 11 | hard | 4 biomes, 25 room pieces, 1 boss, a 20-min run |
| 03 Painted combo action RPG | 5 Beat-'em-up combat + 2 | 23 or 9 | hard | a hub + 2 areas, 6 side quests, 2-3 h |
| 04 Side-view tactics shooter | 28 Side-view tactics shooter | 24 or 4 | medium | 12 missions, 4 crew, 30 room pieces, 3-4 h |
| 05 Arcade commando run-and-gun | 4 Run-and-gun + 2-player co-op | 2 or 5 | medium | 1 stage + boss, 1 vehicle, 3 weapon letters, 6-8 min |
| 06 2.5D arena bomber party game | 33 Arena bomber + 27 party rules | 27 or 11 | medium | 1 arena, 3 layouts, 4 characters, 5 power-ups, 2-4 players + CPUs |

---

## Recipe 01. Gothic castle metroidvania
![Gothic castle metroidvania](design/recipes/01-gothic-castle-metroidvania.webp)

- **Vibe only:** Castlevania: Symphony of the Night, Bloodstained: Ritual of the Night. Play them for the pace of exploring and the joy of a good drop. Copy nothing.
- **Genre:** 2 Metroidvania in 02, with an RPG flavor (levels, stats, loot). **Art style:** 2 32-bit pixel, or 21 Retro-modern arcade HD.
- **Our example (rename freely):** *Vigil of Ashmoor*. Odile, the last lamplighter of a burned abbey, climbs a castle that wakes up at night, with a chain-lash and a lantern.
- **The feeling:** "A haunted castle I slowly make mine. Every room hides something, every boss drops something, and I grow stronger in ways I choose."

### What makes it special
1. **One big castle, one map that fills in.** Every room is a box on a grid. The map screen draws a room the moment you enter it and shows a percent ("Map 62%"). Chasing 100% is half the fun.
2. **Ability gates.** Paths you can see but not reach yet: a high ledge (needs a double jump), a low gap (slide), a cracked wall (heavy strike), deep water (swim). Our own extra: the lantern makes ghost-bridges solid while it glows.
3. **RPG stats on top of skill.** Killing enemies gives XP; a level-up raises health and stats. A player stuck on a boss can explore and level a little: a soft difficulty setting that nobody has to choose in a menu.
4. **Loot and equipment.** Enemies drop weapons, armour, rings and food. Slots: weapon, off-hand, body, head, 2 trinkets. The equip menu shows the numbers before and after (green up, red down).
5. **A weapon set:** a **chain-lash** (long reach, slow, our "whip"), **blades** (short, fast, 3-hit combo) and **heavy arms** (slow, huge damage, breaks cracked walls), plus **sub-weapons** thrown with Up + attack: a bell shard that flies in an arc, lantern oil that leaves a pool of fire, a salt cone that stuns. Sub-weapons use **embers**, dropped by breaking candles.
6. **Save rooms and warp rooms.** A save room saves and heals fully. Warp rooms link the areas so backtracking stays short.
7. **Bosses** guard the abilities. Each boss drops an ability or a key item, and the map shows its door before you fight.
8. **The late twist (ours): the castle drowns.** At about 60% of the game the great bell cracks and the moat floods the castle. The same map, now half under water: new swim routes up to doors you could never reach, new enemies, new items in old rooms, every room colour shifted to deep teal. It doubles the world for about 40% of the cost, because the rooms are reused.

### The numbers (starting targets)
- **Movement:** walk 6 T/s (weightier than a precision platformer), full speed in 0.1 s; jump 3.5 T, apex 0.38 s, fall gravity 1.8x; double jump 80% of the first; **backstep** (quick hop back) 3 T in 0.2 s with i-frames on frames 1-8 and a 0.3 s cooldown.
- **Frame data:** chain-lash 9 startup / 5 active / 16 recovery, reach 3-3.5 T; blades 4 / 3 / 10, reach 1.5 T, combo window 0.3 s; heavy 14 / 5 / 22, reach 2 T; sub-weapon 6 startup, cost 1-3 embers, at most 3 of one kind on screen.
- **Damage:** `damage = max(1, weapon_attack + STR / 2 - enemy_defense)`; critical hit 5% + 0.1% per LCK point, x1.5. A basic enemy in area 1 has 20-30 hp (3-5 hits); a boss takes 15-25 hits (60-120 s).
- **Levels:** XP to the next level about `20 x level^1.5` (level 5: 224, level 20: 1,789); cap 50; a normal finish is around level 30-40 without grinding. Each level: +6 hp, +2 mp, +1 STR, VIT and MND, +1 LCK every 2 levels.
- **Loot:** each enemy has 1 common drop (5-10%) and 1 rare drop (1-2%); luck raises the chance by up to +50% of the base. Gold 2-10 per enemy in area 1; a potion 50 gold, a weapon 400-2,000; potions carried at most 9.
- **Map and pacing:** one map cell = one screen; rooms 1x1 to 6x1 cells (long halls) or 1x4 (towers); full game 6 areas of about 25 rooms (150 rooms); a save room at most 3-4 minutes apart; first boss at 15-20 min; a boss every 30-45 min; a new ability every 45-60 min; 4-5 h to the twist, 2-3 h after it.

### Art recipe
- **Size:** style 2 at 480x270 (4x), tiles 16 px, hero 48 px tall (3 tiles). Pixel settings from 03 Part 1 (Nearest filter, integer scale, pixel snap).
- **Palette:** 48-64 colours; each area takes 8-12 of them. Cold stone blue-violet (`#2b2840 #4a4766 #77739a`), warm candle accents (`#f0a040 #ffd27a`), one danger red for enemy attacks (`#c02848`). The drowned castle swaps the stone ramps to teal.
- **Outline:** 1 px selective outline on characters, enemies and pickups; none on backgrounds.
- **Light in Godot:** a `CanvasModulate` per area sets the mood (dark blue-grey in the crypts, almost white in the chapel). Candles and the hero's lantern are `PointLight2D` nodes with a soft round texture (a `GradientTexture2D` with radial fill); make them flicker by changing `energy` between 0.9 and 1.1 with smooth noise. Shadows (`LightOccluder2D`, or an occlusion layer in the TileSet) only in a few dramatic rooms. Keep about 4-8 lights on screen at once.
- **Background:** `Parallax2D` layers: sky with a moon (0.02), far towers (0.15), mid arches (0.4), near pillars (0.7), a rare dark foreground of chains (1.2). Stained-glass light shafts are sprites with a `CanvasItemMaterial` in Add blend mode at 20-40% opacity.
- **Animation:** idle 6, run 8-10, jump 2+1+2, lash attack 7 (2 wind-up frames held, 1 smear, 4 recovery), hurt 2, death 8, at 12-15 fps; the cape and hair follow through (04 section 6). Enemies 4-6 frames per action.
- **Shaders:** a hit flash (the sprite mixes toward white for 2 frames), a dissolve on death (pixels vanish by a noise texture over 0.4 s, with an ember-orange edge) and a **palette swap** (the same enemy frames in new colours make a stronger variant: cheap content).

### Sound recipe
- Music: gothic instruments (pipe organ, harpsichord, strings, choir pads) over a driving rock or electronic beat. One theme per area, 1.5-3 minute loops; the save room has a quiet music-box tune; each boss has its own track.
- Effects: the chain-lash is a whoosh plus a metal crack; candles break with glass and a soft chime; a level-up gets a rising fanfare of 1-2 s.
- Space: a reverb per area on the Ambience and SFX buses (big halls 2.5-3.5 s tail, crypts 1-1.5 s). Under water: a low-pass filter on Music and SFX.

### Small first version
One castle wing: 40-50 rooms, 2 abilities (double jump, slide), 2 bosses, 12 enemy types, 15 equipment items, 3 sub-weapons, 2 save rooms and 1 warp room, level cap 15, 1.5-2 hours. No twist yet: the drowned castle comes after the first version is out as a demo.

### Build order (steps in 07)
- **0:** the brief, plus a paper map of the wing (a grid of cells: rooms, doors, gates, save rooms, bosses).
- **1:** the skeleton at 480x270 with pixel settings; autoloads `World` (loads rooms, remembers seen rooms) and `PlayerStats`.
- **2:** walk, jump, backstep; double jump and slide behind ability flags.
- **3:** the chain-lash and one blade with frame data, hit flash, sub-weapon throw (Up + attack).
- **4:** one enemy and spikes; the damage formula, XP and drop tables as Resources, with headless tests ("STR 8 with a weapon of attack 5 hits a DEF 3 enemy for 6").
- **5:** 8-10 graybox rooms joined by doors, 1 save room, the map screen that fills in. **6:** playtest.
- **7:** style lock: palette, a `CanvasModulate` per area, candle lights, `Parallax2D`. **8:** animation. **9:** sound with a reverb per area.
- **10:** menus, plus the equipment and inventory screens. **11:** saves (stats, inventory, abilities, seen rooms, last save room).
- **12:** content batches: one area every 2-3 batches; each boss its own batch; drop tables in a spreadsheet (14). **13-16** as usual (lights tested on phones in 14).

### Common mistakes
- Stats you can't feel (+1 STR changes nothing you can see). Show the numbers in the menu, and make each level-up a clear jump.
- A game that needs grinding: a first-time player should reach each boss at about its level just by exploring.
- An inventory full of junk: stack identical items (up to 99) and sell junk in one press.
- Areas that look alike: each area gets its own palette, music and 1-2 landmark rooms players remember.
- One early drop that breaks the game: limit the best drop per area to that area's tier.
- A twist that is only "the same rooms with harder enemies": the water must change the routes.
- A map that doesn't show doors, save rooms and warp rooms.

### Ready prompt (step 0)
```
Build it: step 0 for a new game, {GAME}, in {REPO}.
Start from recipe 01 (Gothic castle metroidvania) in 18-GAME-RECIPES. My changes: {e.g. "a frozen monastery instead of a castle", "the hero is a retired gargoyle"}.
1. Turn it into a full brief with 01-GAME-BRIEF-TEMPLATE: genre 2 in 02 with an RPG flavor, art style {2 / 21} from 03. Scope = the recipe's small first version (one wing, 40-50 rooms, 2 abilities, 2 bosses, 1.5-2 hours). Verbs at the start: move and jump, attack, sub-weapon.
2. Write our own names for the hero, the castle, its areas, the weapons and the 3 sub-weapons. Search test every name (10). Nothing from the vibe-only games.
3. Draw the wing as a paper map in GAME-BRIEF.md (a grid, one cell = one screen): rooms, doors, the 2 ability gates, save rooms, the warp room, the bosses.
4. In BUILD-LOG.md, write the recipe's starting numbers (movement, frame data, damage formula, XP curve, drop rates) and the riskiest part (RPG numbers making fights too easy or too hard) with how step 4 tests it headless.
5. Then do the rest of step 0 from 07 (GAME-BRIEF.md, WORLD.md, BUILD-LOG.md). No code in this step.
```

---

## Recipe 02. Roguevania action
![Roguevania action](design/recipes/02-roguevania-action.webp)

- **Vibe only:** Dead Cells. Play it for the speed of the fights and the "one more run" pull. Copy nothing.
- **Genre:** 3 Action roguelite in 02, with metroidvania pieces from 2. **Art style:** 22 3D-to-pixel, or 11 Pre-rendered 3D sprites.
- **Our example (rename freely):** *The Redrawn Isle*. A mapmaker who cannot die for good wakes in a lighthouse each time he falls. The island redraws itself on every run.
- **The feeling:** "Fast, sharp fights where every death is my fault. I lost the run, but I unlocked a new weapon, and the next run is already in my hands."

### What makes it special
1. **Hand-made pieces, stitched at random.** Each biome (area) is built from 15-30 hand-made room pieces plus fixed rooms (entry, exit, shop, treasure). A generator follows a plan for the biome (entry, 3-5 fight rooms, shop, 2-4 more, exit, with 1-2 side branches) and joins the pieces at their doors. Every run is new, but every room was designed by a person.
2. **Permadeath with a meta currency.** When you die, the run's weapons and upgrades are gone. Enemies drop **ink**, which you carry. Between biomes you spend it at the **chart table**. Ink you are still carrying when you die is lost, so "spend now or risk it" is a real choice.
3. **Two weapons and two skills.** You carry 2 weapons (sword + bow, or two blades) and 2 skills on cooldowns (a trap, a bomb, a turret). You find new ones on the floor and swap. Every run you build a different kit.
4. **A roll with i-frames.** A fast roll through enemies and attacks. Timing it is the main defence skill.
5. **Charms (our perks).** At each biome exit you pick 1 of 3 charms, passive perks with a twist ("after a roll, your next hit does x1.5", "kills heal 2%"). 3 slots: the 4th replaces one.
6. **Sketches unlock new weapons for ever.** Rare drops from elite enemies and secret rooms. Bring a sketch to the chart table and pay ink: that weapon now appears in future runs. The game grows with every few runs.
7. **Biome choice.** Each biome has 2 exits to different next biomes: a safer one, or a harder one with better loot. Some exits need a **rune** (a permanent ability found once: wall climb, ground slam) so the island opens up across runs, like a metroidvania.
8. **Stat shrines.** 2-3 per biome: pick +15% damage on one of your 4 slots, or +15% max health. Simple choices that change how you play the rest of the run.

### The numbers (starting targets)
- **Movement:** run 9-10 T/s, full speed in 0.05 s; jump 3.5 T, apex 0.33 s, fall gravity 2.0x; double jump from the start; ledges grabbed by themselves; drop through thin platforms with Down + jump; ground slam from the air.
- **Roll:** 0.35 s (21 frames), 3.5-4 T, i-frames on frames 2-14, then 6-8 frames of recovery; it cancels attack recovery after half of it.
- **Frame data:** fast blade 3 / 2 / 8 (3-hit combo, the 3rd hit always crits); sword 5 / 3 / 12; heavy 12 / 5 / 20; bow 8 startup per arrow. Skills: cooldown 8-20 s. Enemy telegraph 0.6 s in biome 1, down to 0.35 s late; bosses 0.6-1.0 s.
- **Damage:** player 100 hp at the start of a run; a healing flask with 3 charges, each heals 40-50% over 1 s, refilled at each biome exit. A basic enemy hits for 8-15% of your health and dies in 1-2 s of attacks. Each biome: enemy hp and damage x1.4-1.6, and found weapons go up one tier (x1.4 damage).
- **Run:** full game 5-6 biomes of 4-8 minutes each, a boss every 2-3 biomes; a full run 30-45 min; the first boss at 12-16 min; a new player's first win around run 15-30.
- **Biome size:** 8-14 rooms per biome, each room 2-6 screens wide; 2 exits per biome.
- **Economy:** ink 1 per 4-8 kills, plus 5-10 from an elite; a new player keeps 15-40 ink per run; a sketch costs 20-150 ink; permanent upgrades (an extra flask charge: 30, 60, 120 ink). Gold for the run's 2-3 shops: items 300-2,000 gold. Never sell ink or rerolls for real money (10).

### Art recipe (3D models rendered to pixel frames)
- **Size:** 640x360 (3x), tiles 24 px, hero 56-64 px tall. Pixel settings from 03 Part 1.
- **The bake:** each character is a 3D model (made or bought with a licence that allows games; check it, 10), rigged and animated in Blender. The bake-kit (when offered) renders every frame from one fixed side camera (orthographic) with the same 3 lights for every model. Render **at the final small size** (frames of about 96x96 px) with **anti-aliasing off** (in Blender: the render's pixel filter size at its smallest), so each pixel is one hard colour. Then snap to the palette and clean stray pixels. Shading: 3 flat bands, like style 11.
- **Many smooth frames for free:** run 12-16 frames, attacks 10-16, idle 12, at 24 fps. Cut a frame or two from each attack's startup if it feels slow: snap beats smoothness.
- **Normal maps for light:** render each frame a second time with a material that colours every surface by the way it faces (a normal pass), into a matching sheet. In Godot, a `CanvasTexture` holds both sheets (diffuse + normal); use it on a `Sprite2D` with `hframes`/`vframes`, and an `AnimationPlayer` changes `frame`. Now `PointLight2D` torches, fire and explosions light the hero's sides for real. If the light looks like it comes from the wrong side, flip the green channel (the texture import option "Normal Map Invert Y"). Test the hero facing left too.
- **Mood:** a dim `CanvasModulate` per biome plus 2-6 `PointLight2D` lights; saturated accents (enemies, loot) on muted backgrounds; `Parallax2D` with 4-5 layers that fade into one fog hue per biome.
- **Shaders:** hit flash (white, 2 frames), a dissolve into ink when enemies die (noise threshold over 0.3 s), a coloured outline on loot so it reads on any background.

### Sound recipe
- Short, punchy hits with a different sound per weapon family; rolls get a cloth swish.
- Music per biome in two layers: an exploring layer, and drums that fade in within 0.5 s when enemies notice you.
- Ink pickups chime with a rising pitch for chains; a boss door has a low, held note before the fight.

### Small first version
4 biomes (a start biome, a choice of 2 middle biomes, a boss biome), 25 room pieces, 10 enemy types, 1 boss, 12 weapons, 6 skills, 10 charms, 8 sketches, 1 rune; a 20-minute run.

### Build order (steps in 07)
- **0:** the brief, the biome plan on paper, the list of weapons and skills.
- **1:** the skeleton at 640x360; a `RunState` autoload (seed, biome, weapons, charms, hp) and a `Meta` save (ink, sketches unlocked, runes).
- **2:** run, jump, double jump, roll (headless test: hit during i-frames does no damage).
- **3:** two weapon slots and one skill, with frame data; swap from the floor.
- **4:** one enemy and one trap; enemy stats as Resources with a tier multiplier.
- **5:** the generator: stitch 8 hand-made room pieces with a seeded `RandomNumberGenerator`. Headless test: 1,000 seeds, every door connects, no rooms overlap, the exit can always be reached. Split it: 5a generator, 5b HUD and death screen. **6:** playtest.
- **7:** style lock and the first bake (hero idle, with its normal map), lights. **8:** bake the hero and enemy animations.
- **9:** sound with the two-layer music. **10:** menus (with a "loadout" pause screen). **11:** saves: meta progress, plus a mid-run save when the game is paused or sent to the background on phones.
- **12:** batches: a biome per 2-3 batches, weapons and sketches in tables, the boss alone. **13-16** as usual.

### Common mistakes
- Pure random rooms: keep hand-made pieces and fixed anchor rooms.
- Meta upgrades so strong that skill stops mattering (permanent power at most about 20-30% of the total, 02 section 3).
- A roll with no recovery: players spam it and the fights die. Add enemies with a delayed second hit.
- A bake with a camera or light that moves between models: sizes drift. Lock them in STYLE-LOCK.md.
- Anti-aliasing left on in the render: blurry edges and coloured halos.
- 30 weapons before one weapon feels great.
- A 40-minute run lost to a phone call on a phone: save the run whenever the game pauses.

### Ready prompt (step 0)
```
Build it: step 0 for a new game, {GAME}, in {REPO}.
Start from recipe 02 (Roguevania action) in 18-GAME-RECIPES. My changes: {e.g. "a sunken library instead of an island", "the hero is a clockwork fox"}.
1. Turn it into a full brief with 01-GAME-BRIEF-TEMPLATE: genre 3 in 02 with metroidvania runes from genre 2, art style {22 / 11} from 03. Scope = the recipe's small first version (4 biomes, 25 room pieces, 10 enemies, 1 boss, a 20-minute run). Verbs at the start: move and jump, roll, attack (2 weapon slots).
2. Write our own names for the hero, the hub, the biomes, the meta currency, the charms and the sketches. Search test every name (10). Nothing from the vibe-only game.
3. Write the biome plan in GAME-BRIEF.md (fixed rooms, how many fight rooms, branches, the 2 exits) and the first 12 weapons and 6 skills in a table (damage, frame data, cooldown).
4. Check that a 3D-to-pixel bake is possible (the bake-kit or Blender in the sandbox). If not, pick style 2 instead and say why. In BUILD-LOG.md, write the starting numbers and the riskiest part (the generator) with how step 5 tests it with 1,000 seeds.
5. Then do the rest of step 0 from 07 (GAME-BRIEF.md, WORLD.md, BUILD-LOG.md). No code in this step.
```

---

## Recipe 03. Painted combo action RPG
![Painted combo action RPG](design/recipes/03-painted-combo-action-rpg.webp)

- **Vibe only:** Dust: An Elysian Tail. Play it for the flow of long combos and the warm, painted world. Copy nothing.
- **Genre:** 5 Beat-'em-up combat (combos, launchers, crowds) in a side-scrolling world with light metroidvania gates from 2 and RPG levels. **Art style:** 23 Painted HD action, or 9 Painterly.
- **Our example (rename freely):** *Reedwake*. Kesra, a ferrywoman with a long oar-blade, and Mote, a small lantern moth who throws sparks, cross a marsh kingdom to find out who sank the ferries.
- **The feeling:** "I launch one enemy, juggle three in the air, spin, and the counter says 87 hits. I'm a storm, and the world is beautiful while I do it."

### What makes it special
1. **Long ground combos.** A 4-hit string on one button, with different endings for Up, Down and a pause between presses. Easy to start, deep to master.
2. **Launchers and air combos.** Up + attack throws an enemy into the air; you jump after it and keep hitting. While you hit in the air, you hang there ("air stall"), so an air combo can last 1-2 seconds.
3. **Juggles.** Enemies hit in the air pop up a little each hit. Each pop is a bit smaller than the last, so every juggle ends by itself (no endless loops).
4. **The special spin and the companion (our own version).** Mote's sparks **stick to enemies as marks** (up to 5 each). Hold the special button: Kesra spins her oar-blade, **pulls every marked enemy within 2.5 body heights inward**, and each mark bursts. Tag a crowd with sparks, then spin to gather and pop them all. The spin costs a meter, so it is a finisher, not a way to walk.
5. **A combo counter with rewards.** Hits within 2 s keep the chain alive. Bigger chains give more XP (and a small heal at 100), so style pays.
6. **A hub with side quests.** A village of 8-12 people with small stories and jobs: hunt a beast, find a lost thing, clear a cave. A quest log and map markers.
7. **Crafting from loot.** Enemies drop materials (scales, reeds, copper). Find a **pattern** in a chest, bring it to the smith with the materials and some gold, and get new gear.
8. **Light RPG levels.** Level-ups give 1 point to spend on Health, Attack, Defence or Companion (Mote's spark damage). Small numbers, clear choices.

### The numbers (starting targets)
- **With duels, two heroes and a first minute that grips:** 45, measured in a finished game.
- **The fighting is ready:** `kit/combo` holds points 1 to 5 as data (`data/hero.json`, `data/foes.json`), played in `proof/arcade/games/reed_yard`. Try moves in the lab (`kit/combo/lab.tscn`); `kit/combo/tools/check.gd` reads a combo list and says in plain words what is wrong with it. Points 6 to 8 are `kit/tale`: people, talk, jobs, bag, gear, patterns, shop, levels, map and saves as data files, played in `games/reed_village`; `kit/tale/tools/tale.gd` finds jobs nobody can finish and patterns nobody can make. The figures are gray stand-ins. What comes next: `proof/arcade/PAINTED.md`.
- **All of it is a preset you can play:** `ActFeel.preset("painted")` (36 §1). Body heights come first: with a hero of 240 px, "8 tiles a second" is a slow giant.
- **Movement:** run 4 body heights a second (15 T/s of 64 px), full speed in 0.08 s; jump 1.7 body heights (6.4 T), apex 0.33 s, fall gravity 1.8x; double jump; a dodge roll of 0.3 s over 1.6 body heights with i-frames on frames 2-12.
- **Ground combo:** hits 1-4 at 4/3/8, 4/3/8, 5/3/10 and 8/4/18 frames (startup / active / recovery); damage 8, 8, 10, 18; reach 1.3 body heights; combo window 0.3 s; the 4th hit throws the enemy back at 7 body heights a second.
- **Launcher and air:** launcher 8 frames startup, lifts the enemy 1.5 body heights, a little less than your jump; you can jump-cancel at once. Each air hit sets your fall speed to 0 and gravity to x0.15 for 0.25 s; at most 2.0 s of air stall per jump. The enemy pops 0.4 body heights per hit, 8% less each hit in the same juggle (after about 8 hits it falls); the air finisher slams it down.
- **Hit-stop:** by the weight of the blow, from the one table in 36 §3 (row "Crowds"): hits 1 and 2 are mid, 3 is heavy, 4 is the finisher. After hit 10 of a chain drop to 2 steps, or long combos feel sticky.
- **Spin and sparks:** sparks 3 per second while tapping, 4 damage each, marks last 5 s; spin held up to 2.5 s, the meter drains 40% per second and refills 20% per second when not spinning; the spin hits every 0.1 s for 2 damage; pull speed 3.5 body heights a second; each mark bursts for 6 damage (+10% per Companion point).
- **Combo counter:** resets after 2.0 s with no hit, or when you are hit; rewards at 25 hits (+10% XP from kills in that chain), 50 (+25%), 100 (+50% and a 5% heal).
- **Enemies:** groups of 4-8 (crowds are the fun), at most 2-3 attacking at once (the attack-token rule from 02 section 5); a basic enemy has 60-100 hp, about one full ground + air combo; armoured enemies can't be launched until their guard breaks (6 hits).
- **RPG and economy:** a level every 8-15 minutes early on, cap 30; a material drops 10-20% of the time; a crafted item needs 1 pattern + 2-4 materials + 200-800 gold; side quests 5-15 minutes each; areas 45-75 minutes; a full game 8-10 hours.

### Art recipe
- **Size:** 1920x1080 HD settings from 03 Part 1 (`canvas_items` stretch, Linear filter). Tiles 64 px for collision only; hero 240 px tall (220-260). Bigger looks grand in one picture and leaves no room to fight.
- **Backgrounds:** painted as big pieces, not small tiles: large painted `Sprite2D` chunks placed over simple collision shapes. 4-6 `Parallax2D` layers: sky, a far painting softened by haze, mid, the play layer, and a foreground of leaves (1.2-1.4) used rarely. Paint the blur into far layers; don't blur them while the game runs (too slow on phones).
- **Characters:** painted with soft shading, but with a clear darker line and a rim light so they never sink into the painted background. Value check: grayscale a screenshot; the hero and enemies must pop (03 palette rules).
- **Palette:** warm marsh greens and golds by day (`#2f4a3a #6b8f5a #d9b45a`), cool blues at night (`#1e2a44 #3f5a8a`), and one hot accent for danger (`#e0502a`). Each area: 6-10 main colours.
- **Animation:** the hero gets **drawn key poses** (wind-up, contact and end of each blow, the top of the jump, the turn) and drawn **smear frames**: that is where a painted game is loved or not. A cut-out rig (`Skeleton2D` with `Bone2D` nodes and painted parts as `Polygon2D`, style 6) does the foes and the hero's quieter moves: idle, run, fall. A hero who is only a cut-out looks like a paper puppet in the big swings, because no part changes its shape. Frame counts if drawn: idle 8-12, run 10-12, each combo hit 4-6, launcher 6, spin a 6-frame loop, hurt 3, death 10, at 12-15 fps.
- **Light and mood:** `CanvasModulate` changes with the time of day (morning `#ffe9cc`, night `#4a5a8c`); Mote carries a small warm `PointLight2D`, so she lights the hero in dark caves; sun rays are sprites with Add blend.
- **Effects:** slash arcs as Add-blend sprites, sparks with `GPUParticles2D` (`CPUParticles2D` on the Web build if needed), hit flash shader, enemies dissolving into ash and leaves, damage numbers popped with a `Tween`.
- **Size budget:** HD painted art is big. Import backgrounds as "VRAM Compressed", keep textures at most 2048 px on a side for phones, and check memory in step 14.

### Sound recipe
- Music: folk and orchestra (strings, flute, hand drums), one theme per area, a gentle hub theme; drums join during fights.
- Hits: layered cloth swish + impact + a crunch on finishers; each combo milestone (25/50/100) plays a rising chime.
- The spin is a looping whoosh whose pitch rises the longer you hold it; sparks are small, bright plinks; marks bursting are a quick pop chain.

### Small first version
A hub village + 2 areas, 6 side quests, 10 enemy types, 2 bosses, Mote with sparks and the spin, 12 craftable items, level cap 12, 2-3 hours.

### Build order (steps in 07)
- **0:** the brief, the combo list (every move with its input), the hub's people and 6 quests on one page.
- **1:** the skeleton at 1920x1080 HD; autoloads `PlayerStats`, `Quests`, `Inventory`.
- **2:** run, jump, double jump, roll; the air-stall rule (headless test: 4 air hits keep you up for about 1 s).
- **3:** the combat, split in parts: 3a the ground combo and launcher; 3b air combo and juggle decay (test: the juggle always ends by hit 10); 3c Mote's sparks, marks and the spin (test: a marked enemy inside 2.5 body heights is pulled in and takes the burst).
- **4:** an enemy group with attack tokens, and one hazard; the combo counter and its rewards.
- **5:** area 1 in graybox, linked to a tiny hub. **6:** playtest: does a crowd fight feel great?
- **7:** style lock: one painted background (4 layers), the hero sheet with the key poses, then the cut-out rig for foes and quiet moves. **8:** the drawn poses of each blow and the smear frames. **9:** sound.
- **10:** menus, plus the quest log and the crafting screen. **11:** saves (level, stats, inventory, quests, patterns).
- **12:** batches: quests, area 2, crafting recipes, each boss alone. **13-16** as usual (step 14: texture memory on phones).

### Common mistakes
- Combos you can finish by mashing one button: launcher, air, spin and roll must each have a job.
- Juggles with no decay: one player finds an endless loop and every fight is solved.
- Enemies that stand and wait to be hit: they must attack (2-3 at a time) or the combo means nothing.
- A painted hero lost in a painted world: harder edges, rim light and higher contrast on everything you play with.
- The spin so strong that nothing else is used: keep the meter tight.
- Ten fetch quests: each quest should have one small surprise or story beat.
- Painted textures that crash a phone: budget the memory from step 7, not at the end.

### Ready prompt (step 0)
```
Build it: step 0 for a new game, {GAME}, in {REPO}.
Start from recipe 03 (Painted combo action RPG) in 18-GAME-RECIPES. My changes: {e.g. "a mountain kingdom instead of a marsh", "the companion is a tiny storm cloud"}.
1. Turn it into a full brief with 01-GAME-BRIEF-TEMPLATE: combat from genre 5 in 02, light gates from genre 2, art style {23 / 9} from 03. Scope = the recipe's small first version (a hub + 2 areas, 6 side quests, 10 enemies, 2 bosses, 2-3 hours). Verbs at the start: move and jump, attack (combo + launcher), the companion's sparks; the spin is unlocked in area 1.
2. Write our own names for the hero, the companion, the world, the hub and its people, the special spin. Search test every name (10). Nothing from the vibe-only game.
3. Write the combo list as a table in GAME-BRIEF.md: each move, its input, frame data and damage from the recipe.
4. In BUILD-LOG.md, write the starting numbers and the riskiest parts (endless juggles, a spin that is too strong) with how step 3 tests them headless.
5. Then do the rest of step 0 from 07 (GAME-BRIEF.md, WORLD.md, BUILD-LOG.md). No code in this step.
```

---

## Recipe 04. Side-view tactics shooter
![Side-view tactics shooter](design/recipes/04-side-view-tactics-shooter.webp)

- **Vibe only:** SteamWorld Heist. Play it for the pleasure of aiming by hand and the trick shots. Copy nothing.
- **Genre:** 28 Side-view tactics shooter in 02. **Art style:** 24 Steampunk cartoon HD, or 4 Hand-drawn cartoon HD.
- **Our example (rename freely):** *Undertow Salvage*. Captain Ida Kettle, a retired harbour pilot, leads a crew of divers in brass suits who board sunken wrecks to salvage cargo before rival crews do.
- **The feeling:** "I aimed it myself. I bounced the shot off the pipe behind the crate, hit him in the head, and saved my diver. No dice roll, my own hands."

### What makes it special
1. **Turn-based, seen from the side.** In your turn every crew member acts; then the enemies act. The rooms have floors, ladders, doors and cover, like a doll's house cut open.
2. **Move, then aim by hand.** After moving, you aim with the stick or mouse. A laser sight shows the line. It **sways a little** in a slow, steady pattern, so you press fire at the right moment. Skill, not a hidden hit chance.
3. **Ricochets.** Metal walls and pipes (always drawn with a riveted stripe) bounce bullets. The laser shows the first bounce; after that you trust your eye. Trick shots around corners are the stars of the game.
4. **Cover halves damage.** A unit crouched behind a crate or a bulkhead takes half damage from shots coming from that side. Some cover breaks after a few hits.
5. **Headshots.** The top quarter of a body is the head: x1.5 damage, with a loud "ping". Small target, big reward.
6. **Action points.** 2 AP per unit per turn: move twice, or move and shoot. Shooting ends that unit's turn, so you decide the order.
7. **Loot from every mission.** Crates in the wreck hold guns, gear and money; one "big prize" crate per mission. Pick up what you can reach and get out.
8. **A crew to grow, a ship assembled for you.** Each crew member levels up and gets new perks; you pick 3-4 for each mission. Each wreck is assembled from hand-made room pieces, so missions stay fresh. Our own twist (optional): some wrecks **flood one deck every 3 turns**, and flooded tiles cost double to walk through.

### The numbers (starting targets)
- **AP and moves:** 2 AP per unit; one move = up to 5 T of walking (a ladder counts tile for tile; jumping a gap up to 2 T) = 1 AP; shooting = 1 AP and ends the turn; reloading or using an item = 1 AP.
- **Health and damage:** crew 8-14 hp; enemies 4-20 hp; pistol 3 damage, rifle 4-5, shotgun 4 pellets of 3 in a 15-degree spread, sniper 6-8; headshot x1.5; cover x0.5 (round halves up); destructible cover 10-20 hp.
- **Aim:** sway ±1.5 degrees for a sniper with a laser, ±3 degrees for a pistol; one sway cycle takes 1.5-2.5 s (slow and readable); laser length 12-20 T; most guns bounce 1 time, a special ricochet gun 2-3 times; no damage lost per bounce (trick shots should feel great).
- **Enemy aim:** enemies "aim" too, with an error of ±2-6 degrees by difficulty; on easy, show their sight lines at the start of your turn.
- **Pace:** enemy actions 0.5-1.0 s each, fast-forward 2x; a mission 6-12 turns (8-15 min); enemy reinforcements after turn 6-8 or after a loud event.
- **Map sizes:** tiles 64 px; a unit is 2 T tall; a room piece is 12-20 T wide and 4-8 T tall; a wreck is 4-8 room pieces on 2-3 decks.
- **Crew and economy:** 4 crew at the start, 8 at most, 3-4 per mission; level cap 10; 40-100 XP per mission, level-ups at 100, 250, 450, 700 ... XP; each level a fixed perk or a choice of 2. A mission pays 100-300 coins plus 3-6 crates; guns cost 150-800 coins in the home port's shop. No paid loot boxes, ever (10).
- **Campaign:** 3 sectors of 8-10 missions; a sea map with 2-3 missions to pick from; a boss mission at the end of each sector.

### How it is built in Godot
- **Moving:** every spot a unit can stand on is a point in an `AStar2D` graph, with links for walking, ladders and short jumps. The blue "can move here" spots come from a search with a cost limit of 5 T. The unit walks the path with a `Tween`.
- **Aiming:** the laser is a `Line2D`. Each frame, cast a ray from the gun (`PhysicsDirectSpaceState2D.intersect_ray()` with `PhysicsRayQueryParameters2D`). If it hits a body on the "metal" collision layer and bounces are left, turn the direction with `direction.bounce(hit_normal)` and cast again from 1 px off the wall. The real shot uses **the same function**, so the preview never lies.
- **Hits:** each unit has a head `Area2D` and a body `Area2D` (cast the ray with `collide_with_areas` on). Cover: a unit standing in a cover zone, with the cover between it and the shooter, takes x0.5.
- **Turns:** a turn manager state machine: player turn, unit selected, moving, aiming, firing, enemy turn, mission end.
- **Rules as data:** damage, cover and headshots are plain functions with headless tests ("a headshot on a unit in cover does 3 with a pistol"; "a shot at 45 degrees off this metal wall hits the target behind the crate").

### Art recipe
- **Size:** 1920x1080 HD settings from 03 Part 1. Units about 128-140 px tall, chunky, 2.5-3 heads tall so they read when the camera zooms out.
- **Outline:** thick dark-brown lines, 5-7 px, on every unit and every piece of cover; thinner and lighter on the backgrounds.
- **Palette:** brass and copper for the crew (`#b8862b #e0b860`), cold teal sea water (`#1f4a55 #3d7d84`), warm lamp light (`#ffcf7a`), rivals in one clear enemy colour (`#b8442f`). **Metal surfaces always have the same steel-blue colour and rivet stripe** (`#6f8796`), because they bounce: players must see it at a glance. Wood and cloth are warm and never bounce.
- **Light:** a teal `CanvasModulate` for the sea outside; `PointLight2D` lamps inside the wreck; a moving caustics shader (a scrolling noise texture added at 10-20%) on walls near water.
- **Animation:** a cut-out rig for every unit (style 6: `Skeleton2D` and `Bone2D`). Its big gift here: the arm bone **rotates to the aim angle** every frame, so one rig aims in every direction. Idle breathing loop 2 s, walk, crouch, aim pose, shoot recoil, hurt, death.
- **Effects:** muzzle flash, a tracer `Line2D` that fades in 0.15 s, sparks on every ricochet, a big "ping" pop on headshots, damage numbers large enough to read on a phone.
- **Rooms:** a `TileMapLayer` with 64 px tiles and named physics layers: "solid" (stops bullets), "metal" (bounces bullets), "cover"; portholes show a `Parallax2D` of the sea outside.

### Sound recipe
- Music: accordion, tuba, banjo and hand percussion, a sea-shanty feel of our own; a calm layer in your turn and a tense layer in the enemy turn.
- The ricochet "ping" is the signature sound: its pitch rises with each bounce. Headshots get a metal clang, cover hits a dull thud.
- The laser sight has a soft hum that rises a little when it points at an enemy; footsteps on metal decks echo.

### Small first version
1 sector of 12 missions, 4 crew (gunner, sniper, medic, demolition), 8 guns, 8 enemy types, 30 room pieces, 1 boss mission, 3-4 hours.

### Build order (steps in 07)
- **0:** the brief, the crew roles, the mission types (salvage, rescue, defeat the captain).
- **1:** the skeleton at 1920x1080 HD; autoloads `Crew`, `Campaign`.
- **2 (movement):** select a unit, show where it can move, walk the path, spend AP, end the turn (test: 5 T costs 1 AP, 6 T costs 2).
- **3 (main action):** aim with sway, the laser with one bounce, shoot, damage, headshots (tests: bounce angle, headshot and cover damage).
- **4:** one enemy with a simple AI (it scores every move and shot and picks the best) and one cover object.
- **5:** one graybox mission from 4 hand-made rooms: win, lose, loot crates, the exit. **6:** playtest: is aiming fun, not frustrating?
- **7:** style lock; metal and wood clearly apart. **8:** cut-out rigs with the aiming arm. **9:** sound.
- **10:** menus, the crew screen and loadout. **11:** saves (crew, loot, campaign; a mid-mission save at each turn start on phones).
- **12:** batches: the room-piece assembler (test with 1,000 seeds: every room reachable), enemies, guns, perks, the boss mission alone. **13-16** as usual.

### Common mistakes
- Sway so wild that aiming becomes luck: players must be able to time it.
- Metal you can't tell from other walls: one colour and one stripe, always.
- A preview that shows every bounce (no skill left) or none (pure guessing). Show the first.
- Long enemy turns with no fast-forward.
- Enemies that shoot you from places you could not see: the camera shows every enemy that can act.
- Rooms too big for 2 AP: a unit should reach cover in one move.
- Units hidden behind the foreground or each other: draw the outline of a hidden unit through walls.

### Ready prompt (step 0)
```
Build it: step 0 for a new game, {GAME}, in {REPO}.
Start from recipe 04 (Side-view tactics shooter) in 18-GAME-RECIPES. My changes: {e.g. "a crew of mail carriers on airships", "space stations instead of wrecks"}.
1. Turn it into a full brief with 01-GAME-BRIEF-TEMPLATE: genre 28 in 02, art style {24 / 4} from 03. Scope = the recipe's small first version (1 sector, 12 missions, 4 crew, 8 guns, 8 enemies, 30 room pieces, 3-4 hours). Verbs at the start: move, aim and shoot, end turn.
2. Write our own names for the crew, the ship, the rivals, the guns and the sea. Search test every name (10). Nothing from the vibe-only game.
3. Write in GAME-BRIEF.md the AP rules, the damage table (guns, headshot, cover), the sway numbers and the 4 crew roles with their first perks.
4. In BUILD-LOG.md, write the starting numbers and the riskiest part (aiming that feels like luck) with how steps 2-3 test it: headless tests for the bounce and the damage, and a playtest of 10 shots.
5. Then do the rest of step 0 from 07 (GAME-BRIEF.md, WORLD.md, BUILD-LOG.md). No code in this step.
```

---

## Recipe 05. Arcade commando run-and-gun
![Arcade commando run-and-gun](design/genres/04-run-and-gun-arcade-pixel.webp)

- **Vibe only:** Metal Slug, Contra. Play them for the busy, funny chaos and the "just made it" feeling. Copy nothing: no heroes, enemy designs, vehicles, weapon letters, HUD words or stage layouts.
- **Genre:** 4 Run-and-gun in 02, with 2-player co-op. **Art style:** 2 32-bit pixel (here at the chunky 384x216 size), or 5 90s cartoon, thick outlines.
- **Our example (rename freely):** *Mossjaw Rumble*. Two retired jungle surveyors, Rook (a stocky man with a heavy gun and a lucky orange bandana) and Sunny (a quick-grinning mechanic with goggles), take back a ruined valley from the Mudcap Legion, a cartoon army in purple fatigues and pot helmets. Their ride: Hopper-07, a squat walker on two chicken legs.
- **The feeling:** "Everything explodes, the grunts panic, my friend jumped into the walker, and I'm laughing while I dodge. One hit and I'm down, but I'm back in two seconds."

### What makes it special
1. **One hit, short blink.** Any enemy bullet or touch costs a life. You drop back in on the spot (no checkpoint walk) and blink for 2 s, untouchable. Deaths are quick, funny and never a long wait.
2. **Weapon letters with limited ammo.** Crates and hostages drop a capsule with a letter. Ours: **R** Rail (a piercing beam), **B** Bouncer (balls that bounce 3 times), **T** Twin (two streams, up-forward and down-forward), **G** Gale (a short wind cone that pushes enemies back). The HUD shows the ammo; at 0 you are back to the pistol, which has infinite ammo (the ∞ sign).
3. **Grenades in an arc.** A separate button throws a grenade in a fixed, readable arc. It's the answer to enemies behind sandbags and on higher ledges. The count is shown by "NADE" in the HUD.
4. **The knife up close.** Press fire with an enemy within reach and the hero swings a knife instead of shooting: a fast, safe kill that rewards being brave.
5. **Vehicles you can ride, with their own health.** Jump into the parked walker: a cannon, more health and a big body. It has its own HP bar ("RIDE" in the HUD). When it is about to break it blinks, you jump out (eject), and it explodes and hits the enemies around it. You walk on, still alive.
6. **Hostages who give you things.** Tied-up captives wait along the stage. Shoot the rope or walk up to them: they cheer, wave and drop a weapon letter, grenades or a bonus. A count at the stage end pays points for each one saved.
7. **Bosses that break in parts.** A boss is a machine made of parts, each with its own health: the cannon, the legs, the core. Break the cannon and its attack is gone; break the legs and it drops lower. Players can see their progress without a single health bar.
8. **2-player drop-in co-op.** Player 2 presses a button at any time and falls in from the top with 3 lives. The camera follows both; nobody is pushed off the screen. "COINS" counts the continues the two players share.

### The numbers (starting targets)
- **Movement:** run 4.5-5 T/s (slower than a platformer hero: you shoot while you move), full speed in 0.05 s; jump 2.5-3 T, apex 0.35 s, fall gravity 1.6x; no double jump; crouch (shoots lower, hitbox 60% height). Aim: forward and up on the ground, down too in the air (diagonals as an option).
- **Hitboxes:** the player's hurtbox is 40-50% of the sprite (02 section 4), centered on the chest; enemies' hurtboxes are the full body.
- **Bullets:** yours 12-15 T/s, pistol 6-8 shots/s on tap; enemy bullets 3-5 T/s, round, bright, with a dark outline; at most 6-10 enemy bullets on screen. An enemy shows its muzzle flash 0.3 s before it shoots.
- **Weapon letters:** R Rail 30-40 shots, pierces everything in a line, 3 shots/s; B Bouncer 60 shots, 6 shots/s; T Twin 150 shots, 10 shots/s; G Gale 80 shots, range 3 T, pushes enemies back 2 T. A new letter refills the same weapon. Losing a life drops you back to the pistol.
- **Grenades:** 10 at the start, at most 2 in the air per player; thrown at 6 T/s forward and 7 T/s up, so on flat ground they land 4-5 T ahead; they burst on contact, blast radius 1.5 T, 5x pistol damage.
- **Knife:** works when an enemy is within 1.2 T; 3 frames startup, 4 active; kills a basic grunt in one hit, 3x pistol damage on bosses.
- **Lives and respawn:** 3 lives per coin; blink 2.0 s at 8 blinks/s; continue countdown 9 s; a section timer of 60 s that only matters if it reaches 0 (you lose a life; turned off on easy). Extra life at 50,000 and 150,000 points.
- **Vehicle:** walker 100 HP; an enemy bullet does 5, a shell 20; cannon 1 shot per 0.6 s at 8 T/s; eject = jump + grenade; at 25% HP it blinks for a 2 s warning; its wreck explodes with a 2 T radius; the rider gets 1 s of i-frames after ejecting. No vehicle in boss rooms (or the boss gets easy).
- **Enemies:** basic grunts 1 hp (one pistol shot), shield grunts 6, turrets 30, light tanks 60-80; at most 8-12 enemies on screen. Every grunt has a 0.4-0.6 s reaction (notice, panic, leap) before it acts: it is the joke and the player's warning at the same time.
- **Hostages and score:** 2-4 hostages per stage; drops: a weapon letter 40%, +5 grenades 25%, a bonus item 35%. Score: grunt 100, grunt hit by a grenade 500, hostage 1,000, a boss part 2,000, a stage clear 10,000.
- **Bosses:** 3-4 parts (for example cannon 60 hp, legs 80, core 150; the core can only be hit when one other part is broken); telegraph 0.5-0.8 s; a fight of 60-120 s; 3 phases as parts break (02 section 4).
- **Stages:** 5-7 minutes each, 3-4 sections and a boss; a full game 5-6 stages (30-45 minutes, short and replayable, like an arcade game).

### Art recipe
- **Size:** 384x216 (5x) like the picture, chunky and readable; or 480x270 (4x) for more room. Tiles 16 px. Heroes 38-44 px tall with big heads and hands (about 2.5-3 heads tall), grunts 30-36 px, the walker about 48x48, bosses 120-200 px.
- **Palette:** 64-96 colours in total, ramps of 4-6 that shift toward blue-green in the shadows and yellow in the light. Jungle stage: mist greens (`#dfe9cf #9dbb9c`), sandy stone (`#64553c #a8935f #e6d8a4`), leaves (`#28503a #558a44`). Heroes in saturated colours the background never uses (`#3a68c4 #e04a2a #ffb428`); every enemy in one purple family (`#3e2660 #5e3a8a #8660b0`); fire and flashes (`#e0561a #ff9a24 #ffd84a #fff8d0`).
- **Outline:** 1 px dark outline (`#1b1220`) on everything you play with: heroes, enemies, vehicles, pickups, bullets. None on far layers.
- **Depth:** far layers lighter, cooler and lower in contrast (mist); the play floor warmer and darker; dark leaves in the front corners. Busy art is fine, as long as the play line stays readable.
- **Animation:** draw the body in two halves: the upper body (3 aim angles: forward, up, down) on top of the legs (idle, run, jump, crouch). That gives every aim on every move with far fewer frames. Run 8-10, idle 4-6 (breathing), shoot 2-3 (flash on frame 1), grenade throw 4, knife 4-5, death 8-12 (comic: a spin and a flop), at 12-15 fps. Enemy reactions: panic 4, leap 3, blown away 6 (a tumbling spin). Effects at 20-24 fps: muzzle flash 2-3, explosion 10-14, smoke puffs 6-8, shell casings a 4-frame spin.
- **Effects:** chunky smoke, fire and dust are drawn sprite animations, not smooth particles (particles look too soft next to pixel art). Bullets are 6x1 px bright streaks. Hit flash: white for 2 frames. Screen shake 2-3 px (base pixels) only for big blasts. Enemies never bleed: they yelp, spin and fly off the screen.
- **Light in Godot:** paint most light into the art (that is the arcade look). Add a `PointLight2D` (Add blend) on the muzzle for 2 frames and a big orange one on explosions that fades in 0.3 s. `Parallax2D` layers: mist sky (0.05), far towers (0.15), trees (0.4), ruin wall (0.7), the play layer (1.0), front leaves (1.3).
- **Shaders:** hit flash, and a **palette swap**: the same grunt frames in new colours for officers and elite grunts (cheap content).

### Sound recipe
- Music: loud, brassy, funky band rock of our own: snare rolls, slap bass, brass stabs, one 1.5-2.5 minute loop per stage, a boss track, short jingles (stage clear 4 s, hostage saved 1 s).
- Effects: short, chunky and bass-heavy: pistol pop, a rattling heavy gun, a rail zap, a grenade "thunk" plus a boom with falling debris, shell casings tinkling on stone, the walker's hiss-clunk steps. Grunts yelp in invented gibberish (record your own). A voice calls each weapon letter as you pick it up ("RAIL!"), recorded by you.
- Mix: at most 3 explosions playing at once; the music ducks 2-3 dB during heavy fire; your own gun is louder than enemy guns so you always hear yourself.

### Small first version
1 jungle stage of 6-8 minutes in 3 sections, 1 boss with 3 parts, 2 heroes (2-player drop-in on one keyboard or two pads), the pistol + 3 weapon letters, grenades and the knife, 1 vehicle (the walker), 4 enemy types, 3 hostages, score, lives, coins and the section timer.

### Build order (steps in 07)
- **0:** the brief, stage 1 drawn as a strip on paper (sections, hostages and what each drops, where the walker is parked, the boss and its parts), the weapon table.
- **1:** the skeleton at 384x216 with pixel settings; autoloads `Game` (score, lives, coins, which players have joined) and a bullet `Pool`.
- **2:** run, jump, crouch, aim up and down; one-hit death and the respawn blink (headless test: a hit during the blink does nothing; the blink lasts 2 s).
- **3:** the weapons, split in parts: 3a the pistol with pooled bullets and the weapon letters with ammo (test: at 0 ammo you are back on the pistol); 3b the grenade arc and the knife (tests: a grenade lands 4-5 T ahead on flat ground; the knife only swings within 1.2 T).
- **4:** one grunt (notice, panic, shoot with a 0.3 s flash) and one turret; points as a Resource table.
- **5:** 5a section 1 in graybox with camera locks and one hostage that drops a capsule; 5b 2-player drop-in (a second input device, a camera that follows both and never pushes a player off; test: player 2 joins mid-section with 3 lives). **6:** playtest: does dying feel fair and fast?
- **7:** style lock: palette, the hero sheet, the jungle `Parallax2D`. **8:** animation with the upper/lower body split. **9:** sound.
- **10:** menus, the coin and continue screen, the HUD (score, lives, GUN with ammo or ∞, NADE, the big timer, P2). **11:** saves (high scores and settings; arcade runs restart from the stage).
- **12:** content batches: the walker alone (HP, eject, explosion; test: ejecting gives 1 s of i-frames), each enemy type, the boss alone (parts as child nodes with their own HP; test: breaking the cannon removes its attack), then stages 2+. **13-16** as usual (step 14: the bullet pool on phones; phone controls: a stick, 3 buttons and an auto-fire option).

### Common mistakes
- Enemy bullets lost in busy art: one bright colour, a dark outline, slower than yours.
- One-hit deaths from shots you never saw: enemies only shoot while on screen, always after a 0.3 s flash.
- No blink after respawn: players die twice in a row and quit.
- A vehicle so strong that the stage plays itself: its HP drains, and it stays out of boss rooms.
- Weapon letters with endless ammo: the pistol becomes useless and pickups stop mattering.
- A co-op camera that drags player 2 off the screen, or scrolls while one player is stuck at the left edge.
- So much smoke, shake and flashing that nobody can see the bullets.
- A look too close to the classics: the same HUD words, the same weapon letters with the same meaning, the same tank shape. Make the words, the letters and the vehicles your own.

### Ready prompt (step 0)
```
Build it: step 0 for a new game, {GAME}, in {REPO}.
Start from recipe 05 (Arcade commando run-and-gun) in 18-GAME-RECIPES. My changes: {e.g. "a frozen harbour instead of a jungle", "the heroes are two retired postal pilots"}.
1. Turn it into a full brief with 01-GAME-BRIEF-TEMPLATE: genre 4 in 02 with 2-player drop-in co-op, art style {2 / 5} from 03. Scope = the recipe's small first version (1 stage of 6-8 minutes, 1 boss with 3 parts, 1 vehicle, 3 weapon letters, 4 enemy types, 3 hostages). Verbs at the start: run and jump, shoot (aim up and down), grenade, knife.
2. Write our own names for the two heroes, the enemy army, the vehicle, the weapon letters and the HUD words. Search test every name (10). Nothing from the vibe-only games: no HUD words, weapon letters or vehicle shapes from them.
3. Draw stage 1 as a strip in GAME-BRIEF.md: the sections, where each hostage waits and what it drops, where the vehicle is parked, the boss and its parts.
4. In BUILD-LOG.md, write the recipe's starting numbers (movement, bullets, ammo, grenade arc, vehicle HP, respawn blink) and the riskiest part (2-player drop-in with one camera) with how step 5b tests it.
5. Then do the rest of step 0 from 07 (GAME-BRIEF.md, WORLD.md, BUILD-LOG.md). No code in this step.
```

---

## Recipe 06. 2.5D arena bomber party game
![2.5D arena bomber party game](design/genres/33-arena-bomber-2-5d.webp)

- **Vibe only:** Bomberman (the classic 4-player battle mode). Play it for the shouting, the near misses and the chain reactions. Copy nothing: no characters, helmets, bomb look, logos, title words, HUD layout or arena layouts.
- **Genre:** 33 Arena bomber in 02, with the co-op party game rules from 27 (joining, colours, markers). **Art style:** 27 Stylized 3D top-down, or 11 Pre-rendered 3D sprites.
- **Our example (rename freely):** *Fusebox Pier*. Once a year the tinkers of Lantern Wharf settle their quarrels on the festival pier with spark-bulbs: glass bulbs with a copper cap and a core that glows in the owner's colour. Four regulars: Rusk (a fox kid in a hard hat, red), Pebble (a frog mechanic with goggles, blue), Dugg (a round mole with a drill nose, yellow) and Mimi (a cat courier with a long scarf, purple).
- **The feeling:** "I kicked my bulb down the lane, it slid into Pebble's, and the whole row went off. Three of us screamed. Mimi was hiding in the one safe corner and won. Again!"

### What makes it special
1. **Flat rules, toy-box look.** Everything happens on a 2D grid, so it plays crisp and fair, but the world is drawn as chunky 3D toys under a fixed, tilted camera: lit tops, dark fronts, soft shadows. Easy to read, nice to look at on a TV.
2. **The + blast.** A bulb blows after a fixed fuse; its blast runs along the row and the column, stops at the first solid block and breaks the first crate. Players learn to read lines, not circles.
3. **Chains.** A blast that touches another bulb sets it off at once. One clever bulb can clear half the arena (or end your own round).
4. **Crates hide power-ups.** Broken crates pop icons: +1 bulb, +1 blast length, speed, **kick** (walk into a bulb to slide it) and **throw** (pick it up and lob it over walls). Every power-up has a cap, so a round never becomes one-sided.
5. **Four players, one screen.** 2-4 players on pads (or two on one keyboard), each with a strong colour and a shape marker; CPU players fill the empty seats.
6. **Sudden death.** In the last part of a round the pier's edge fills in with falling cargo crates, spiralling inward, so every round ends on time.
7. **Caught, not hurt.** A player in a blast is dazed (stars spin, the character flops), then pops out of the round. No gore, no blood: a party game for everyone.
8. **Our own twist (optional): the tide.** On the pier stage the tide comes in once per round and floods 2-3 lanes for 10 s; a bulb in water fizzles out. It changes the safe lines mid-round.

### The numbers (starting targets)
- **Arena:** 13x11 cells inside a rim wall; a solid post on every second cell; 60-70% of the free cells are crates; the 3 cells around each start corner always empty.
- **Movement:** walk 4 cells/s, +0.5 per speed power-up, cap 6.5; corner assist within 35% of a cell; turning is instant (no acceleration on a grid game).
- **Bulbs:** fuse 2.75 s; blast shown 0.5 s; start with 1 bulb and length 2; caps 8 bulbs, length 8; a chain sets the next bulb off in 0.05 s (just enough to see the chain run).
- **Power-ups:** 35% of crates hide one: +1 bulb 35%, +1 length 30%, speed 20%, kick 10%, throw 5%; a power-up in a blast is destroyed; a caught player drops half their power-ups back on the board.
- **Kick and throw:** a kicked bulb slides 7 cells/s until it hits something; a thrown bulb flies 3 cells in 0.4 s, over walls and players, and bounces on if it lands on a solid cell.
- **Rounds:** 2 minutes; sudden death at 0:45 left, one rim cell filled every 0.35 s; first to 3 wins; the next round starts 3 s after the results.
- **CPU players:** 3 levels; they rebuild their danger map every step and never stay in a cell that burns within their escape time + 0.3 s; the easy CPU reacts 0.4 s late and drops fewer bulbs.

### How it is built in Godot
- **The rules are 2D:** a `Board` script holds the grid (`Dictionary` keyed by `Vector2i`: post, crate, bulb, fire, power-up). Players move in code along the grid lines, with corner assist; **no physics bodies for movement**. The same code runs headless for tests ("a length-2 blast stops at the first crate"; "a chain of 3 bulbs all blow in the same step"; "a kicked bulb stops in front of a post").
- **The look is 3D:** a `Node3D` scene with a `GridMap` (a `MeshLibrary` with floor, post, crate and rim meshes) and a fixed `Camera3D` at about 60 degrees. Cell to world is `Vector3(cell.x, 0, cell.y)`. Players, bulbs and power-ups are small scenes of `MeshInstance3D` parts (a toon look with a few lit bands from a `ShaderMaterial`, or plain `StandardMaterial3D`) with an `AnimationPlayer` for walk, drop, kick, caught and win. A `DirectionalLight3D` with shadows gives the toy feel.
- **Bulbs:** each bulb is a node with a `Timer`; when it blows, the board walks the 4 directions cell by cell, queues every bulb it touches and sets them off in one pass. Fire cells are a short-lived set the board checks every physics step.
- **Players and pads:** a join screen; when a pad presses Start, add actions with `InputMap.add_action()` and `InputMap.action_add_event()` for that device id, so `p2_bulb` only answers pad 2.
- **CPU:** the danger map is a grid of "time until this cell burns" from every ticking bulb (chains included); `AStarGrid2D` finds the path to the nearest safe cell or to a crate worth breaking.
- **Cheaper path:** pre-render the 3D models to sprite frames (style 11 or 22) and draw them in a `TileMapLayer` with Y-sort: the same rules, a 2D scene.

### Art recipe
- **Camera and size:** 1920x1080; the whole arena on screen at once, never scrolling; a fixed camera tilted 55-65 degrees so the fronts of blocks and characters show. Cells about 72-80 px wide on screen.
- **Characters:** chunky toys, about 1.2 cells tall, big heads (2 heads tall), each in **one strong player colour** on the body and a shape marker over the head (red star, blue star, yellow star, purple star, plus P1-P4 under them). Silhouettes differ: a hard hat and pointy ears, goggles and a wide mouth, a drill nose and a round body, a long scarf and a tail.
- **Palette:** a warm wooden pier (`#c9935a #8a5a34`), sea-green posts (`#3f8f84`), cream crates with copper bands (`#f0dcae #b4672e`), an ink outline colour (`#2a2236`). Player colours (`#ff4a3d #2f8cff #ffc928 #b45cff`) never appear in the arena itself, so players always stand out.
- **Blasts:** a bright yellow-white core with an orange edge, exactly one cell wide; the fire lies flat on the floor along the cells it hits so its shape matches the rule.
- **Light:** one warm key light from the top-left, a cool fill, soft contact shadows under everything; lantern strings around the rim for the festival mood.
- **HUD:** a top bar with four portraits in their colours, wins per player as pips, a round timer in the middle and a "SUDDEN DEATH" warning that blinks 10 s before the edge starts to fill. Our own words and layout.

### Sound recipe
- Music: a bouncy brass-band festival tune of our own (tuba, clarinet, snare), 1.5-2 minutes per loop, faster for sudden death.
- Effects: the fuse is a rising glassy hum (the last 0.5 s gets louder), the blast a pop-boom with tinkling glass, a crate crack, a bright pickup chime per power-up type, a kick "thock", a dazed boing with tweeting stars. Each character has a short gibberish shout of our own.
- Mix: blasts that happen in the same step play as one bigger sound (chains don't get deafening); the fuse hum of the bulb closest to the end is loudest.

### Small first version
1 pier arena with 3 crate layouts, 4 characters, 5 power-ups (bulb, length, speed, kick, throw), versus for 2-4 players plus CPUs (one level), rounds to 3 wins, sudden death, a join screen and results. No stage mode and no online.

### Build order (steps in 07)
- **0:** the brief, the arena drawn on grid paper, the power-up table and caps.
- **1:** the skeleton; a 3D main scene with a fixed `Camera3D` and a 2D `Board` script; autoloads `Match` (players, wins) and `Settings`.
- **2 (movement):** grid movement with corner assist (test: pressing up 0.3 cells past a gap slides the player in).
- **3 (main action):** drop a bulb, fuse, + blast, crates break, chains (tests: a blast stops at the first crate; 3 chained bulbs blow in one step).
- **4:** power-ups with caps, kick and throw (tests: length never passes 8; a kicked bulb stops in front of a post).
- **5:** a whole round with 2 players on one keyboard: caught, last one standing, sudden death, results. **6:** playtest with 4 people: is it loud and fun?
- **7:** style lock: the 4 characters, colours and markers, the pier. **8:** character animations (walk, drop, kick, caught, win). **9:** sound.
- **10:** menus, the join screen, the HUD. **11:** saves (settings and controls only).
- **12:** batches: CPU players with the danger map (test with 1,000 rounds of CPUs alone: no CPU ever walks into a cell that burns), then the other layouts. **13-16** as usual (step 14: phones get a stick, a bulb button and an action button for kick/throw; one player against 3 CPUs).

### Common mistakes
- Players snagging on block corners: corner assist from day one.
- A blast drawn wider or longer than the cells it really hits.
- A fuse that changes length: players must be able to count it.
- No caps: one player with length 12 and 9 bulbs ends every round.
- CPUs that walk into their own blast or wait forever in a corner.
- Player colours that also appear in the arena, or two players in similar colours (also check colour-blind modes, 15).
- A look too close to the classic: a round white helmet, a ball antenna, a bomb with a lit fuse as a logo. Our bulbs, our critters, our words.

### Ready prompt (step 0)
```
Build it: step 0 for a new game, {GAME}, in {REPO}.
Start from recipe 06 (2.5D arena bomber party game) in 18-GAME-RECIPES. My changes: {e.g. "a snowy market square instead of a pier", "the players are four rival bakers"}.
1. Turn it into a full brief with 01-GAME-BRIEF-TEMPLATE: genre 33 in 02, art style {27 / 11} from 03. Scope = the recipe's small first version (1 arena with 3 layouts, 4 characters, 5 power-ups, 2-4 players plus CPUs, rounds to 3 wins, sudden death). Verbs at the start: walk, drop a bomb, kick, throw.
2. Write our own names for the four characters, the bomb, the arena and the power-ups. Search test every name (10). Nothing from the vibe-only game: no helmets, antennae, bomb logo, title words or HUD layout.
3. Draw the arena on a grid in GAME-BRIEF.md: posts, crates, the 4 start corners, and the sudden-death fill order.
4. In BUILD-LOG.md, write the recipe's starting numbers (walk speed, fuse, blast length, caps, round time) and the riskiest part (grid movement that snags, and CPUs that walk into blasts) with how steps 2 and 12 test it.
5. Then do the rest of step 0 from 07 (GAME-BRIEF.md, WORLD.md, BUILD-LOG.md). No code in this step.
```

---

## Mix and match
- **One main loop, one flavor** (the rule from 02). A recipe is already a main genre + one flavor. Add at most one idea from another recipe, never a whole second recipe.
- **Good swaps:** recipe 01's castle with recipe 03's combos and companion (a painted castle with juggles); recipe 02's generator with recipe 04's rooms (already in 04); recipe 01's loot and drop tables in recipe 02 runs; recipe 03's combo counter in recipe 01's fights.
- **Art is free to swap:** every recipe works in another style from the table below. Change the style in step 7, never later.
- **Risky mixes:** recipe 04's manual aim inside real-time combat (a second control scheme); recipe 02's permadeath inside recipe 01's story castle (players lose hours). If you want them, make them a mode.
- **Write the mix in one sentence** in the brief: "recipe 01, but the castle reshuffles its wings each night". If it takes two sentences, it is two games.

## Which art style from 03 for each recipe

| Recipe | Best fit | Also good | Cheaper start |
|---|---|---|---|
| 01 Gothic castle metroidvania | 2 32-bit pixel | 21 Retro-modern arcade HD, 7 Silhouette (for a dark wing) | 1 16-bit pixel (fewer colours and frames) |
| 02 Roguevania action | 22 3D-to-pixel | 11 Pre-rendered 3D sprites | 2 32-bit pixel, drawn by hand with fewer frames |
| 03 Painted combo action RPG | 23 Painted HD action | 9 Painterly, 4 Hand-drawn cartoon HD | 6 Cut-out puppet with painted parts |
| 04 Side-view tactics shooter | 24 Steampunk cartoon HD | 4 Hand-drawn cartoon HD, 6 Cut-out puppet | 16 Flat geometric (units as clear shapes) |
| 05 Arcade commando run-and-gun | 2 32-bit pixel | 5 90s cartoon thick outlines, 21 Retro-modern arcade HD | 1 16-bit pixel (smaller sprites, fewer frames) |
| 06 2.5D arena bomber party game | 27 Stylized 3D top-down | 11 Pre-rendered 3D sprites, 22 3D-to-pixel | 26 Cozy chunky pixel (flat top-down, same grid rules) |
