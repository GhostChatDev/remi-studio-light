# Studio Arcade: the contract between its parts

One Godot 4.7 project. Shared kits in `kit/`, one folder per game in `games/`. Everything here must stay true; change it only on purpose, with the code.

## Rules for all code
- Typed GDScript, tabs, short `##` comment at the top of each file that says what it is. Plain words. Compatibility renderer. No addons, no downloads, no pictures or sounds from outside in the kits and examples: art and sound are made by code (a game may take those of `../../shelf`).
- Original names, characters, moves and looks. Never the name, look or special move name of an existing game or character.
- A kit never uses a file of a game. Games never use each other. Class names start with the prefix of their part: `Act` action, `Cmb` painted combos, `Tal` village and tale, `Fight` fighting rules, `Rig` 3D bodies, `Mon` monster RPG, `Spr` sprites, `Drw` drawn heroes, `Pnt` painted figures, `Wld` painted places, `Mtr` hands of ice, water, fire, earth, wind and light, `Pic` heroes from pictures, `Stg` lit rooms, `Fx` feel, `Snd` sound, `Net` online, `Tch` touch, `Look` the motion viewer, `Hom` houses from a plan, `Front` the front page (`front/`). A game uses its own prefix.
- **To take a kit into a new game:** copy `kit/<name>` and every kit that its `kit.json` names under `needs` (and what these need) to the same places, then `godot --headless --import` once. `kit.json` = `{"version", "godot", "needs": [...], "says": "one line", "slow": [tests of minutes]}`. `tests/test_kits_alone*.gd` does just that for every kit in an empty project: it imports, loads every script and passes its fast tests there. No file of a kit names `games/`, `front/` or `Launcher`; version goes up when a caller must change something.
- Rules and picture are apart: rules run without a screen, the picture only reads them.
- 60 steps a second. Frames, not seconds, for anything that is timing in a fight or an attack. Numbers have a name and a unit.
- Randomness in rules comes from a seeded generator that belongs to the rules.
- Tests: `extends TestKit` (`kit/test/test_kit.gd`), files `tests/test_*.gd` inside the kit or game folder. Run with `proof/run-tests.sh <words>`. A test must fail when the thing it guards is removed. One file runs under 60 s.
- Input actions are added by code if missing (`InputMap.has_action`), keyboard and controller both. No edit of `project.godot`.
- Every game: `games/<name>/game.json` (title, line, scene, order, kind, players, keys, tip, touch), a picture `front/<name>.jpg` (made by `tools/make_front.gd` from a shot of the game; run it again when the shot changes, `tests/test_front.gd` tells), `main.tscn`, a title, a pause or way back to `Launcher.MAIN` (Escape / Start), a way to win and lose.

## Fight rules (`kit/fight/`, prefix Fight): whole numbers only
Lengths in mm, speeds in mm per step, no float anywhere in the rules, no engine physics, no nodes. Used by the 3D and the 2D fighter and by online play.
```
FightInput   bits: UP 1, DOWN 2, LEFT 4, RIGHT 8, LP 16, RP 32, LK 64, RK 128, AUX1 256, AUX2 512   (LEFT/RIGHT as seen on the screen)
FightSim.new(rules: FightRules, a: FightData, b: FightData, seed: int)
  step(in_a: int, in_b: int) -> void
  save() -> PackedInt64Array        load_state(s: PackedInt64Array) -> void        checksum() -> int
  events: Array[Dictionary]         things of the last step only: {"id": "hit"|"block"|"counter"|"throw"|"tech"|"whiff"|"land"|"launch"|"wall"|"ko"|"round"|"super"..., "who": 0|1, "x","y","z", "level": 1..4}
  fighters: Array[FightBody] (2)    round, timer, wins, phase ("intro","fight","ko","over")
FightBody    x, y, z, face_x, face_z (a direction, length 1000), hp, meter, state, move_id, combo, pause (hit pause steps left)
  view() -> Dictionary {"clip": String, "phase": "loop"|"startup"|"active"|"recovery"|"stun", "t": int 0..1000}   what the picture shows
FightData    a character: stats and moves as data (Dictionary / JSON), with problems() -> Array[String] in plain words
FightRules   what differs between kinds: FightRules.arena_3d() (side steps, limb buttons, strings, wall) and FightRules.classic_2d() (motions, jumps, cancels, supers)
FightCpu.new(level: int, seed: int)   think(sim, who) -> int input bits; only sees the state of REACTION steps ago
```

More events: shot, clash, mark, glow, glow_end, armor, bound, quick, combo {hits, damage}, time, over. `who` did it; for land, wall, bound and ko it is the one it happened to. `sim.flash` = steps the world stands still in a super. AUX1 lights the lantern (10 s, once a round, hits set up to 3 marks) or snuffs it out, AUX2 is the super. Call `think()` once per step before `step()`. FightCpu is not in `save()`: online and replays record its bits.

## Bodies (`kit/rig/`, prefix Rig)
One human body with real bones (`Skeleton3D`), skin made by code, posed by code. The picture asks for a clip, a phase and a place in the phase, so one clip fits any frame data.
```
RigBody3.build(look: Dictionary) -> RigBody3 (Node3D)     metres, feet at y 0, faces -Z, 1.6 to 2.0 m
  pose(clip: String, phase: String, t: float) -> void     t 0..1 in that phase; blends from the last pose in about 4 steps
  snap(clip, phase, t) -> void                            the same without blending
  joint(name: String) -> Vector3                          world place of "hand_l", "hand_r", "foot_l", "foot_r", "head", "chest", "hips", for sparks and trails
hold(kind) "sword" | "blaster" | ""     flash(amount, color)     mirrored: bool
RigTrail.make(body, joint, color, width) -> RigTrail      .lit, .step(); put it beside the body
RigClips.stride(clip) metres per loop: advance t by distance / stride, so feet do not slide. RigClips.warm() while loading
RigPlaces.of(clip, phase, n) -> places 0..1             where n pictures show the poses: wind-up, contact first in active, the way back
RigClips.names() -> Array[String]                         RigClips.has(clip)
RigLooks.ALL: Dictionary                                  id -> look; at least 8 original people who look different as black shapes too
```
**Clip names.** Loops (phase "loop"): `idle` (a neutral stand), `guard_idle` (fighting stance), `walk_f`, `walk_b`, `run`, `crouch`, `block_high`, `block_low`, `fall`, `wall_slide`, `climb`, `win`, `lie`, `dizzy`, `talk`, `aim_f`, `aim_up`, `aim_down`, `crouch_aim`.
Moves with phases startup, active, recovery: `jab_l`, `jab_r`, `hook`, `body_blow`, `uppercut`, `overhead`, `elbow`, `backfist`, `palm`, `low_kick`, `front_kick`, `mid_kick`, `high_kick`, `spin_kick`, `sweep`, `knee`, `axe_kick`, `flying_kick`, `air_punch`, `air_kick`, `throw`, `projectile`, `super_pose`, `shoulder`, `slide`, `dash`, `backdash`, `side_step_l`, `side_step_r`, `roll`, `jump`, `land`, `get_up`, `sword_1`, `sword_2`, `sword_3`, `sword_air`, `sword_up`, `shoot`, `shoot_up`, `throw_item`, `use`, `crouch_punch`, `crouch_kick`, `crouch_upper`. Loop extra: `walk`.
Being hit (phase "stun"): `hit_high`, `hit_mid`, `hit_low`, `hit_air`, `launched`, `knockdown`, `wall_splat`, `thrown`, `ko`, `hit_crouch`.

## 2D action kit (`kit/action/`, prefix Act)
Sizes in px of a small picture: 320 x 180, whole-number scaling, unless the game names another: ActPixelView.new(Vector2i(480, 270)) in a window of 960 x 540 (1280 x 720 would frame it in black), or 1920 x 1080 for a painted one.
```
ActPixelView.new(size)    the picture inside the window; `world` is where the game puts its nodes. Up to 539 lines sharp pixels, whole numbers; from 540 lines smooth: camera and actors
                          also stand between two pixels (ActBody.drawn_at()), the rules never do. ActCamera in `world` takes size and smoothness from it; look-ahead, feet line, shake and sparks are the same part of any picture.
                          view.upright = 300: a phone held upright shows 300 px of the width, larger, above the thumbs; turned sideways all of it again
ActStep                   whole-step freeze for everyone: ActStep.freeze(steps), ActStep.running() -> bool. Actors skip their step while frozen.
                          ActStep.slow(steps, speed 0..1): slow motion in whole steps with ease
ActHero (CharacterBody2D) movement from an ActFeel resource: run, variable jump, coyote, buffer, corner help, dash, dash jump, air dash, wall slide, wall kick, double jump, ledge, ladder; each can be switched off. States with a cancel table. signals for sound
ActFeel                   the numbers of a hero: preset(name) (blade, gunner, hunter, runner; "painted" is 240 px tall), in_bodies() = run, jump, reach and dash in body heights, scaled(k) = the same hero k times as tall
ActWeight                 how heavy a blow is: "light", "mid", "heavy", "finisher". The one table for freeze (crowd, duel, shot), shake, knock, stun, spark and sound
ActAttack / ActBox        attacks as data (startup, active, recovery, box, weight, damage, launch, cancel; damage only takes health); hit boxes and hurt boxes; one hit per attack and target; steps without being hurt again.
                          phase_at(step) -> phase and t for the picture: the first active step is t 0, the contact pose, held while a hit stops the time
ActJuice                  a push of the picture along the blow and a smooth shake, white flash, sparks, damage numbers; `calm`: a setting for less motion
ActShots                  pool of bullets with a limit on the screen, patterns (aimed, fan, ring, arc)
ActFoe                    foe as warn -> attack -> recover from data; never attacks from outside the picture. scaled(k): the same foe or boss for a bigger picture, as ActFeel.scaled(k) does it for the hero
ActBoss                   phases by health, pattern lists by data, warn before each attack
ActHero.moved(what, how)  what a hero, foe or boss does, once, in its very step: step, start, turn, skid, jump, apex, land, dash, wind, swing, hit, hurt, die ... All words: chapter 36, section 9.
                          `wind` and `warn` carry `startup`; all carry `ground` (stone, wood, metal, wet, earth, grass, sand, snow, water). A foe's material: stone, wood, metal, cloth, glass, magic
ActClips                  the names of all clips, and what is shown when a sheet lacks one. `actor.wears(sheet)`: he takes clips, stride and breath from his sheet
ActBody.look_points()     hand, base, tip, neck, hip, head, feet in world px, also when he looks left; optional tail, coat_n, coat_f. look_body(), look_over(): his picture, and arm and weapon before it
ActCamera                 camera with look ahead, limits, rooms, on whole pixels or smooth
ActMap                    a level from lines of text (solid, one-way, ladder, spikes, spawn letters) to collision and tiles
```

## Painted combos (`kit/combo/`, prefix Cmb)
On top of `kit/action` and `kit/feel`; no other kit is named. Lengths in body heights of the hero, times in steps, so a list fits every size.
- Data: `data/hero.json` is the combo list (rows, moves, timing, sparks, spin, counter), `data/foes.json` the foes. A game copies both and names its own: `CmbList.open(file)`, and in that list `"foes": "foes.json"` (beside it) for waves, lab and check. What each word means stands at the end of both files and in `CmbWords`, the one table (usual, least, most, meaning) that reader, lab and check use.
- Slips of the pen never stop a game: `CmbReader` puts the usual number there and tells it in a plain sentence, `list.problems()` (list and its foes), `CmbFoe.told(file)`. Show them while a game is made, as Reed Yard does on its title.
- `CmbScene.make(world, map, {list, tall, seed})` puts everything in: `hero`, `mote`, `sparks`, `crowd`, `counter`, `shots`, `juice`, `show`, `camera`; `foe(kind, at)`, `play(way)` (a bot has the buttons), `clear()`.
- `CmbHero` is an ActHero with a list. Buttons: attack the row, shoot a spark, special held the spin, aim the next kind of spark, dash the roll. `CmbHero.easy`: holding makes the row. Signals `glint` (a pause would now bring another blow), `slipped`, `spark_changed`.
- `CmbFoe` is an ActFoe that is thrown, juggled, slammed, bounced and bowled. `juggle` and `patience` end every row; 0 means never, and the check calls that an error. Signals `struck`, `guard_broke`, `spent`, `pushed_free`, `slammed`. `take(hit)` reads `lifts pop down cost cracks quake bowls` beside the words of the action kit.
- `CmbCrowd` gives turns (`turns`, signals `took_turn`, `beaten`). `CmbCounter`: `grew`, `reached(reward)`, `ranked`, `ended(count, xp, by_hurt)`. `CmbMote.said(id, how)`: ids in `CmbMote.SAYS`, the words belong to the game. `CmbSpin`: `meter`, `ready()`. `CmbSparks`: `stuck`, `burst`.
- Picture: gray people (`CmbDoll`) until a skin is worn (`ActHero.skin`, `painter`). A clip `spin` is used when the picture has it, else `sword_2` to both sides in turn.
- Tools: the lab `kit/combo/lab.tscn`; the check `godot --headless --fixed-fps 60 -s kit/combo/tools/check.gd -- list=... foe=... bots=1 words=1` (exit 1 when something is wrong); films `kit/look/film.sh row rise_row spin crowd stage=kit/combo` (`paper=1` with a painted figure).

## An adventure without its fights (`kit/tale/`, prefix Tal)
Talk, people, jobs (quests), bag, gear, workbench, shop, levels, chests, map, saves and all screens, on top of `action`, `rpg` (MonSave), `sound`, `touch`. It knows no fighting kit: `tale.fight()` gives plain numbers, a game puts them into its combo list (`TalLevels.arm`).
- Data: one folder with `book items people quests foes shops levels world remarks words .json` and `talks.txt` (how it is written stands on top of `tal_script.gd`). All words that are seen are in `words.json`, another language is one more file like it. What each word of the data means: `godot --headless -s kit/tale/tools/tale.gd -- words=1`, out of `TalForm`, the one table that reader and check use. Conditions (`TalAsk`: "quest nets on and not has rope") and orders (`TalDo`: "give bread 2") are the same in talks, people, doors, chests and quests.
- Slips never stop a game: `book.told` (form) and `book.wrong_names` (names that are nowhere, taken out by `TalMend`) have them in plain sentences, with the line for a talk. The check `... tale.gd -- data=res://game/data` also plays the world through on paper: can every quest be finished, every room reached, every material found, and what is left of the money in each area (exit 1 when something is wrong). `talk=all`, `quest=nets`: as text. `pull=1` moves words out of `talks.txt` into `words.json`.
- `TalGame.new(TalBook.open(folder))` is one adventure: `now` (all that has happened, plain words and whole numbers, that is what is saved), `bag quests levels trade map slots`, `begin enter beat open talk_to rest learn heal fight`. Signals `told(what, how)`, `asks(what, id)` (the game answers "go"), `healed`, `changed`, `entered`.
- `TalScreens.make(tale, is_fighting)` is every screen, the words that pop up and the companion's remarks. A game gives the hero its buttons through it: `hero.control = screens.buttons`, so no press for a screen is a jump. `open(what, id)`, `talk`, `ask`, `pick_lock(pins, then)`, `close`, signals `opened chosen ate`; `talk_above`: the box for talk stands at the top. In a fight no talk opens and no remark is said; both come after it, and what still waits (`now.waits`) is saved. Escape in a talk skips on, it never cuts off what the talk gives. While a menu is open the tree is paused, so the world of the game needs `PROCESS_MODE_PAUSABLE`; in a talk the picture lives on, the clock stands still and the hero gets no buttons (`talk_stops_world`: paused there too).
- `TalRoom.make(tale, screens, map, tall)` puts the things of `world.json` at their letters (people by time and story, chests, finds, doors, stones, groups of foes); set `hero` and `may`, connect `meets(letter, group, at)`, call `beaten(letter)`, and connect `goes` with `CONNECT_DEFERRED`, for the room goes away by it. `painter` draws a thing in another way.
- Look: `data/theme.json` (colours, font, edge) is copied into the game's data folder and changed there; a picture named there (`panel_picture`, `card_picture`, `button_picture`, `focus_picture`) takes the place of a drawn box, `faces` of a person in `people.json` that of the drawn portrait. `TalSettings`: letters 1 to 3, speed, calm, sound, music, blips.
- Saves: three slots in `user://`, each with a second copy; `version` and `moved` in `book.json` carry old ones over; a damaged file is told and never written over without asking. The hero's health, the clock and the luck belong to the save: a loaded game goes on just as the other would have.
- Joined to the kit combo in `games/reed_village` (`scripts/village_game.gd` is the only glue). Its bot does three jobs through the real buttons, saves, loads and compares.

## Monster RPG kit (`kit/rpg/`, prefix Mon)
Pure rules without nodes.
```
MonData     creatures, moves, types, items from JSON, with problems()
MonBeast    one creature: kind, level, exp, stats, 4 moves, status, to_dict()/from_dict()
MonBattle.new(party_a, party_b, seed, wild: bool)   turn(choice_a, choice_b) -> Array[Dictionary] of events to show; capture by menu, never by throwing at something in the field
MonAi       choose(battle, side, level) -> choice
MonStory    event scripts as data (say, choose, set flag, give, battle, warp, heal, move) run one step at a time
MonSave     whole game to a dictionary with a check number and a second copy
```

## Sprites (`kit/sprite/`, prefix Spr)
```
SprBake     any Node3D plus a pose call -> a sheet in a few colours: SprBake.sheet(...) (needs a screen; run by a tool script, sheets are saved as PNG + JSON in the game folder).
            {"startup": 2, "active": 2, "recovery": 2}: numbers are enough, a body with key_places(clip, phase, n) says where its poses are (RigBody3 does)
SprSheet    loads PNG + JSON; frame(clip, phase, t) -> AtlasTexture / region; pivot at the feet; "times" in the JSON says where in a phase each frame lies, if not evenly
SprSmear    the streak of a blade: SprSmear.draw(self, art, clip, step from the contact, active steps, facing < 0). It follows "ways" in the JSON (SprBake.ways, written by tools/bake.gd): it ends at the blade that is shown and is not there before the blow counts
SprPalette  palettes of 16, recolour a sheet by palette swap
SprPaint    small sprites and tiles from lines of text (one letter per pixel)
```

## Drawn pixel heroes (`kit/draw/`, prefix Drw)
```
DrwBody     a hero or foe as data: bones, colour ramps, parts, cloth. Copy a file of kit/draw/bodies into your game and change it
DrwMoves    25 moves that fit every such body, as key poses; the guide for a move of your own stands at the top
DrwBake     body + moves -> SprSheet:  godot --headless -s kit/draw/tools/draw.gd -- body=res://game/hero_body.gd out=res://art/hero   (about a minute; do it when you build)
SprSkin     SprSkin.wear(actor, SprSheet.open("res://art/hero")): dresses hero, foe or boss. `SprSheet.missing` must be empty in a finished game
```
See a move: `kit/draw/tools/see.sh sword_1 res://game/hero_body.gd`. Chapter 40, section 7.

## Heroes from pictures (`kit/pic/`, prefix Pic)
A pack is a folder: `pack.json` and one picture for each piece, made by `tools/pictures/hero.py` (chapter 43). All moves of kit draw fit every pack.
```
PicSkin.wear(hero, "res://art/hero")                    -> PicSkin   painted and live; .light(room colour, rim colour, where the rim comes from)
SprSkin.wear(hero, SprSheet.open("res://art/hero_px"))                the pixel hero, baked before: kit/pic/tools/hero.gd -- pack=res://art/hero out=art/hero_px pixel=72
```
Words by hand in `pack.json`: a piece may have `"over"` (the name of a piece, or `"behind"`), `head` may have `"eye": [x, y]`, the top may have `"lines": true` or `false`. `PicShape.ORDER` and `STAND` of `tools/pictures/pic_pack.py` are the same order: change both.

## Painted figures (`kit/paint/`, prefix Pnt)
A figure is a folder: `figure.txt` (what a person writes), `figure.json` and `paint.webp` (made). It is a body with depth whose paint, brush strokes, light, line and rim are laid on anew in every picture, so it turns, bends and reaches toward the viewer. On top of `kit/action`; a hero, foe or companion of `kit/combo` wears it too.
```
python3 tools/pictures/pnt_make.py art/kesra/figure.txt [--sheet sheet.png]     makes a figure; "words" in place of the file lists every word of the text
PntSkin.wear(hero, "res://art/kesra")  -> PntSkin or null      hero, foe, companion, villager (any Node2D: skin.clip "idle walk run talk", skin.facing)
  light(room colour, rim colour, where the rim comes from, shade)      mood = "calm effort hurt glad worried sad angry surprised"      talk(true)
  gone()  to ash and leaves      calm = true      PntSkin.air(wind)      play("sit"): something besides fighting, once
  PntSkin.weak(true or false): small pictures for slow machines, at any time. They come unasked when the game shows fewer than 42 pictures a second for about 240 pictures; PntSkin.by_itself = false forbids it
```
- Look before a game wears it: `kit/paint/tools/sheet.gd` (figures and poses side by side), `kit/paint/tools/check.gd -- figure=res://art/kesra list=res://kit/combo/data/hero.json back=res://art/yard.png` (whole paths; joints, size, every move and blow step by step against the floor, contacts of a row that look alike in black, outline before a colour or a picture; plain sentences, exit 1, also when a file can't be opened). Films: `kit/look/film.sh row run spin stage=kit/paint wear=...` as for kit combo, the words stand on top of `tools/look_stage.gd`.
- Poses are text: `poses/hero.txt` (`reed_1.wind`, `.hit`, `.end`: words in degrees and body heights, `PntPose.WORDS`). A figure's folder may have its own `poses.txt` with only what differs, as `cast/odo/poses.txt`: `stand`, `stand_b` (the other leg), `habit` (once in ten seconds), `talk_a`, `talk_b`; `carry` and `behind` say where the weapon hangs, `spring` is the leap off the ground. The body goes smoothly between them. The brush smear stands for two steps and dries in real steps, also while a hit stops the time.
- **Every move at a glance:** `kit/paint/tools/table.gd -- figure=res://art/kesra out=moves.png` (one row a move: name, wind-up, contact, end, eight drawings; `only=ferry,run`, `cols=1`, `list=` your own combo list).
- **Your own movement:** `godot res://kit/paint/tools/pose_lab.tscn -- figure=res://art/kesra move=ferry`. Scrub, see the pose before (blue) and after (orange), pull at a white point (its name stands beside it; the number stops where the arm or leg stops) or set a word, S writes it into the `poses.txt` of the figure (`PntPen`); the poses of the kit stay. In the repository the folder must be yours: a figure inside `kit/` is changed there too.
- A row of poses `name.1`, `name.2` ... is an act: `play("name")`; `steps` until it is there, `hold` how long it stays (-1: until something else happens), `with flask` puts something of `PntBody.THINGS` in the hand (basket, flask, find). Kesra: sit, pick, drink, win, stretch, mote, oar, breath; the middle three come by themselves after ten quiet seconds, `breath` after ten blows without a pause. Villagers: wave, point, laugh, basket; `afraid` and `duck` by themselves: a foe nearer than 2.5 body heights, a blow nearer than 1.5 (`skin.fears = false`: a brave one, `PntSkin.lands(at)`: a bang of your own). Set them behind the fight, not between the foes. `arms_a` and `arms_b` in a `poses.txt` say how far the arms swing in a walk. Foes: enter (by itself), doubt (a friend fell near him). `weary`: the last third of his health.
- A blow may have `ferry.mid`, a drawing between wind-up and contact: use it when the outline changes by more than two thirds in one step (`tools/pictures` have no word for that, count the pixels of the mask). The one before is left behind for two steps as strokes of coat, sleeves and legs. A second jump, `wall_slide` and `climb` (the clips of kit action) need nothing from the game: `PntTouch` holds hand and feet on the true edge and the true wall, the poses `gather pull knee over` say what the body does meanwhile; with `ledge_steps` of 24 or more one sees it. `press 1 180` lays the far palm on something. Hit in the air he shows `hurt_air`, and `caught` when the floor comes.
- The spin hits from its first step, as kit combo has always done. `"windup": 7` in `"spin"` of your combo list lets her gather herself first: that is what the drawing is made for. A skin with `paints_spin = true` (this one) takes the place of the rings of the combo kit; its wind (`PntStorm`) grows for half a second and never lies before her face. In the blow `wheel` she keeps her face to the foe and the oar goes round her head, before her at each of its `hits`.
- A blow against him bends the body round the point that was struck (`PntTake`: weight, height, side), the head follows late; the painted flash lasts three steps and then rests nine, however often he is hit.
- Weight is not in the poses but in `PntBeats`: a landing goes on under the next clip, and outside a blow the weapon turns at most 8 degrees in a step and stays behind him for a while after a run. `rest 1` in a pose lays the body on the floor, `drop 1` lets the weapon fall beside him.
- Smaller than about 300 px the eyes, brows and mouth are drawn over the paint, so a mood can be read (`PntBody.LINES`; `drawn` 0 to 1 sets it by hand).
- How a coat hangs is in the text of the figure: `strands 12, links 4, waves 9, deep 1.15` (usual 8, 3, 7, 1). Braid and ribbon stay off eyes and mouth by themselves. More chains fold finer and cost time: with twelve times four a step of the hero takes 0.7 to 1.0 ms, with eight times three about a quarter less (a server computer without a screen, not a browser or a phone).
- Own drawings for a blow: `python3 tools/pictures/pnt_blow.py my_drawings/ --figure art/kesra --blow reed_1`, a folder of numbered pictures and `timing.txt`; while they last they take the place of the body.
- Talk box of kit tale: `kit/paint/tools/portrait.gd -- figure=res://art/kesra` writes `faces/<mood>.webp` and prints the words for `faces` in `people.json`. New paint or a new body needs new portraits: `faces/made_of.txt` knows of which they were made, and `check.gd` says when they are older.
- Numbers: figure space is one body height from sole to crown, x to its own left, y up, z ahead. Pose space: x ahead, y up, z to the viewer. The picture of a figure is a SubViewport, so each one in sight costs 1 to 24 MB (a foe 1 to 9, the hero 24, Kesra, Mote and four foes 60 with their paint): more than eight people at once want `PntSkin.weak(true)`: then all six take 15 MB.
- The cast in `cast/` (Kesra, Mote, four foes, three villagers) belongs to the example world Reedwake: write your own `figure.txt`.

## Painted places (`kit/world/`, prefix Wld)
A place is a folder: `place.txt` (what is painted: hour, light, sky, layers, grounds, things) and `level.txt` (where the ground goes, what stands where) are written by a person; `place.json` and the pictures are made. Pictures are painted without light and lit by the game, so one painting serves noon, dusk and night. On top of `kit/action`; `kit/combo` and `kit/paint` fit without a word.
```
python3 tools/pictures/place.py new art/meadow --like meadow|village|tower     then: paint, sheet, check; words: all that the text knows. Own pictures: order, check, cut, set. Same folder in the end
WldPlace.open(world, "res://art/meadow", {hour, weather, wind, calm, smaller, seed, level}) -> WldPlace        told: what is wrong, in plain sentences
  .ground   WldGround (an ActMap): add it with ActWorld as any map, top(x), stands(x, y), slope(x), wears(x), spawn("P"), spawns: the "at:" of level.txt
  .hour = 20.5        .pass_time(seconds for a day)        .weather = clear haze fog pollen leaves fireflies rain storm snow        .wind 0..1        .calm        .veil: haze behind the figures        .snow 0..1: how much lies, grows in 45 s of snow
  .light_at(at) -> {key, rim, way, shade, wind}     who wears a skin with light(key, rim, way, shade) is lit without a word        .lamps: Vector3(x, y, reach)
  .lift = 80: on high ground the feet stand so many px lower on the picture, so there is less earth and more sky; 0 or your own camera `limits` switch it off        .fronts: what stands before the play
  .lamps_on(false, 6.0): all lanterns, windows, ovens and lampions go out, one after the other along the way, in six seconds; true: they come on; a third number: the x where it begins        .lamps_near(at, 300, true)        signal lamp_changed(at, on)        .lights.burning()
  .strings.swing(rect, 1.0)  signal strings.struck(at, what)        .small.lives: cats, ducks, frogs and others, {kind, at, state}
  .life.cut(rect)  .push(x, way)  .ring(at, how strong)  .splash(at)      steps, blows and falls of actors do it by themselves
WldSee.check(ground, book) -> sentences        WldSee.stands_out(picture with, picture without, rect) -> {by, words}        .seen(with, without, both again without the front things, rect) -> 0..1        .gone(who, ground, x) -> "fell into the hole at 2100"
godot --headless -s res://kit/world/tools/check.gd -- place=res://art/meadow        exit 1 when something is wrong
godot -s res://kit/world/tools/walk.gd -- place=meadow at=700,2700 | walk | look at=700,1900 | dark=8 | fight=20 | day=12   hour= weather= contrast nobody alone sound lamps=out pace=0.3 wear=<painted figure> smaller=2 calm out=<folder>        contrast six hours=19.5,20.4,21: six foes at each spot at each hour, how well does each stand out        signs: with the painted signs
python3 tools/pictures/place.py paint art/meadow --only sky|ground|things|hangs|<a layer>        only this part anew
```
- Painted signs over a fight, one line: `WldSigns.over(place)` (or any node of the world, `{"light": func(at)}`). The mark before a blow, numbers, the counter on paper, sparks, dust, splashes and health in the paint of the place take the seat of those of kit action, combo and feel; no rule changes, and `signs.free()` gives all back. Options `numbers`, `counter`, `health`, `counter_at`; own signs: `signs.numbers.say("+20", at, 2, Vector2.ZERO, "gift")`, `signs.bits.splash(at, 0.8)`. Blows that follow each other on one foe are one number, at most two over a foe. All signs large: `kit/world/tools/signs.gd -- sheet hour=22`. Numbers keep off faces, health strokes and each other and glide to a free place; in a crowd that jumps about one may touch a stroke for a few steps. The tally on paper never lies over a number of its own (`signs.tally.tally_box()`, `number_box()`).
- `level.txt`, x to the right and heights up from the base line, in px of 1920 x 1080 (the hero is 240): `wide`, `start`, `base`, `ground: 0 0 grass, 900 0, 1240 90 path, ...` (a line of points; two points with one x are a wall; a new `ground:` that begins elsewhere leaves a gap; the word is what it wears from there on: grass lush dry blue path wood stone, wood is a deck one can drop through), `ledge: from height to wood`, `water: from to height`, `thing: willow 640 back|front|far flip size= up= down=`, `lamp`, `smoke`, `birds`, `at: name x height`.
- More in `level.txt`: `string: 900 620 1700 560 lampions sag=90` (x and height twice; lampions flags flowers feast washing nets; they swing in the wind, when somebody runs by, and at a stroke), `life: dragonfly 2700 180 3` (cat cat_lies duck frog dragonfly butterfly moth kite heron fish hen mouse snail; without a height on the ground or the water), `lamps: out`, `hour:`, `weather:`, `layers: hills shore`, `along: 5000`, `at: carrier 2300 260` (something of the game carries her over this hole, `check` lets it be wide).
- Still more in `level.txt`: `ledge: 1180 0 1567 unseen to=230` (nothing is drawn, for a painted bough, balcony, roof or bridge that carries her; `to=` is the height of its other end, so stairs work), `string: ... far` (in the plane behind, small and pale, nobody strikes it), `shade: 2880 760 0.3` (x, px to each side: darker behind the play there, mostly by night; -0.2: a lighter mist), `dark: 3640 200` (nobody at home: things there have no light). What is written later stands before what is written earlier.
- Strings are tied to something: `check` names an end with nothing painted within 20 px of it, and an unseen ledge that lies on nothing (`WldTies.loose(ground, book)`). Frogs, ducks and herons live on the ground or at the water, dragonflies 60 to 90 px over it; in rain and snow what has wings and the kite are gone and cats sit under the eaves.
- Rooms: a folder in a place with only a `level.txt` in it is a room of that place. `WldPlace.open(world, "res://art/meadow/ditch")` takes the pictures of the place and the ground, hour, lamps and layers of the room. The painter reads the rooms too, so what they set down is painted.
- By itself: a front thing higher than 110 px fades to 35 % while somebody is behind it; what stands before the eye (`layer near`) is whole only at the sides of the picture and never over water; a gap without `water:` gets water and a sentence that says so; a kind of ground that only `level.txt` names is painted too, with a sentence; a large plant that is set down more than once gets a second shape; a step steeper than 2.5 to 1 is a wall with a painted face, a flatter one is painted as a slope, although above 0.8 to 1 nobody climbs it. By night the mist behind the play is dark and what stands there keeps only its moonlit side, so that people are lighter than what is behind them. In the last light, before the moon is up, a pale haze lies between them instead. Straw, carts and pale walls right behind somebody remain the hardest: try them with `walk.gd -- contrast six`. `check.gd` also tells of a gate, rock or tower whose side hangs over an edge, and by how much to move it.
- `place.txt`, words that are easy to miss: `stone: gray warm blue dark` for the blocks of the ground (usual: blue by night), `leaf=blue` for the moss on rock, tower, pillar and arch: green moss glows in a blue night, `check` says when a stone is too colourful.
- More in `place.txt`: trees `poplar pine oak pollard alder apple thorn birch willow`, houses with a trade `cottage bakery smithy inn maphouse beacon`, `stall steps bridge tub sheaf scythe cart bough broken_lamp reed_hut bird_box mushrooms`; layers in between `isles fields roofs grove`; `evening_sky:` other clouds from evening to morning, `evening_sky ditch: sheep bank` for one room; `towers@0.7`: one great cloud, 0.7 of the way across the sky; `hangs: yes` paints what strings and small lives need; `mist: moonlit`: by night the moon stands in the mist, people are dark before it with a rim of silver, and the way is lit (`tower`). Without it they are lighter than a dark mist.
- Under a deck of 500 px or more over water the houses stand upside down in the water behind it, and each light over water has a warm streak that goes out with it (`WldShores`). A light of kind `ember` creeps and is never still (`broken_lamp`).
- Lamps, fires and lantern glass are painted cold, the light comes from the game, so a place with its lamps out is truly dark. At most 255 lights a place; the eight nearest light the ground.
- Weather is light too: rain takes half of the sun, darkens the paint and lets what looks up shine, snow lies on what looks up. Lines across the picture are looked for by `kit/world/tests/test_wld_lines.gd`, that needs a screen or `xvfb-run -a godot --rendering-driver opengl3`.
- `place.json`, format 1: `light {from, side, sun}`, `sky {file}`, `layers [{id, files, depth, y, scale, haze, loop, wind, glows, clumps [[middle, half wide, high]]}]` from far to near, `water {top, after}`, `ground {file, strips, wide, high, line, fill, deep: the earth is painted by its depth, ends {file, out, parts {cap_<kind>_left, face_earth_right, find_0: [x, y, wide, high]}}}` (without `deep` and `ends` the earth is a tile and the turf bends round its ends, as own pictures have it), `grass`, `props [{id, kind, file, box, foot, sway, glows, lamps, smoke, low, posts [[x, px under the foot]]}]`, `id~2` is the second shape of `id`. `x.webp` has its gray light picture `x_light.webp` beside it; without one it is lit evenly. A place of own pictures has `world.json` as well, the kit reads that first.
- The sky is one gray picture with three bands; its colours come from `data/hours.json`, twelve colours for each of eight hours. All pictures are imported as `Image` (the painter writes the `.import` files), so run `godot --headless --import` after each painting.
- Memory: 54 to 65 MB a place or room, a quarter with `smaller: 2`. Slopes up to 38 degrees are walked, steeper ones are walls. The three places in `places/` belong to the example world Reedwake.
- Not proven: phones, browsers other than by the same renderer on a computer, more than one place at once.

## Arts (`kit/art/`, prefix Art)
The same painted game in another craft, chosen by one word: `ink` storybook ink, `paper` cut paper, `lantern` dark shapes before glowing air, `block` woodblock print, `water` watercolour, `gouache` thick paint by night, `chalk` chalk on dark paper. No word: the usual look, to the pixel. No rule of a game changes.
```
ArtLook.put(view.world, "ink") -> ArtLook        also while playing; "" is the usual look. world: the node in which place and people are
ArtLook.wear(view.world)                         the word in place.txt (art: ink), else in the project setting remi/art; WldPlace.open calls it by itself
ArtLook.names()   ArtLook.now(world) -> .word  .colour("letters")  .colour("letters_edge")  .number("line_wide")  signal changed(word)
```
**An eighth art:** copy `kit/art/arts/ink.txt` to `res://arts/mine.txt`, change colours and numbers, `put(world, "mine")`. All words with their meaning, least and most: `ArtBook.COLOURS`, `NUMBERS`; `hour night: sky=1b2350 key=a6bdea ...` colours an hour of the day (names of `kit/world/data/hours.json`), what is not said stays. A slip is told with its line and never stops the game. `craft:` is one of the seven, or the path of a `.gdshaderinc` of your own: `art_base.gdshaderinc` lists the functions it needs.
How it works: `ArtBrush` puts the craft into the text of the usual shaders of kit world and kit paint, at the places in `ArtBrush.PLACES`. Who changes one of those lines gets a sentence in `told` and a red `test_art_brush.gd`; until it is mended that one thing keeps its usual look. Birds, butterflies and ropes, which have no material, are lent one (`art_small.gdshader`) and lose it again. `ArtSoft` makes small soft copies of the pictures of the place for calm colours and clean outlines. One pass over the whole picture (`art_sheet.gdshader`, z 44); menus and `ActJuice` numbers lie over it. The bare margin of the page (`frame:`) lies at z -5, under all people: nobody is hidden by it (`ArtSheets`).
What is built by hands (stone, planks, houses, in a layer that does not sway) keeps finer light and drawn joints and windows, `built:` says how clearly; reeds and herbs get a simpler line. Nothing to write in a place: `ArtSoft` sees it from the words the place already has.
Round every figure `art_show` gets two rings, `near` (thin) and `most` (`halo:` px), and may ask for more in its section: `ART_INNER ART_REACH ART_LEAN ART_SIDE ART_AURA`. `ART_FLAT 1.0` in the section of the place: tones are whole plates, rain and lamps do not speckle them; `ART_CLOUDS 9.0` in the sky: clouds without crumbs. `art_water` gets `bank`, px from the edge of a pool, for its own line there (`ArtBrush.insets` knows where the painted earth stands). `art_bright()`, 0 to 1, tells `art_show` how bright the air behind him is: before a low sun the outermost ring has to be dark, or light alone, never both thin.
Warnings, numbers and health bars: an art puts `WldSigns` over the world if there are none, painted in the craft, and takes them away again. A game that has its own keeps them.
Patterns hang on the thing or on the land; only the tooth of the paper, the margin and the vignette stand still on the glass. Only the line of people and blows is drawn anew (`boil:`), the land stands; `ActJuice.calm`: neither boils. People are drawn as often as `drawings:` says (12 for card), a new phase of a blow always at once.
Pictures: `tools/arts.gd`, words at its top (`place= at= hour= arts= hero= full face film contrast speed`). With a screen: `xvfb-run -a godot --rendering-driver opengl3 --fixed-fps 60 -s kit/art/tests/test_art_screen.gd`, and `test_art_fights.gd` for six foes at dusk (19.6 h, 20 h: there people are lost first), at night, against the sun and in the rain. The grain: `tools/pictures/art_grain.py`.

## Lit rooms (`kit/stage/`, prefix Stg)
A room is data and strokes, painted once by code (chapter 24 section 9): `kit/stage/tools/stage.gd place=... out=...` bakes it, start from `kit/stage/places/wood.gd`.
```
StgRoom.open("res://game/art/hall")  -> StgRoom (add it once; it follows the camera; actors stand between .back and .front)
  light.swing  -1..1      light.power  0 dark, 1 as painted, 2 burning      light.push(0.8)      light_on(actor): after he has his skin
  answer(at, strength)    below 0.5 only water, dust and hanging things; 0.5 and more: light runs over the stones; 1.5: the greatest
  place_of(layer, px)     where a pixel of a layer stands in the world now
```

## Feel in one line (`kit/feel/`, prefix Fx)
```
FxFeel.wear(hero, FxStyle.from({"loose": [{"kind": "tail"}, {"kind": "coat"}], "signature": ["great"]}))
```
Blade light, after-images, sparks, pieces, dust, squash, cloth, camera, light on the wall, slow last foe, rumble. It hears `moved` and changes no rule. `FxFeel.off("ghost")` switches a layer off; ActJuice.calm is obeyed. Chapter 36, section 8. Don't draw a trail, dust or after-images of your own beside it.

## Sound (`kit/sound/`, prefix Snd)
```
SndChip     old-console sound by maths: 2 pulse, 1 wave, 1 noise, small samples -> AudioStreamWAV
SndFx       ready effects by name: jump, dash, shot, blast, hit_light, hit_mid, hit_heavy, block, throw, coin, menu, select, step, hurt, ko, whoosh, slash, heal, level_up, catch, warn, door
SndSong     tunes as lines of notes in a text form -> loop
SndBox      also music(id, fade), stop_music(fade), duck(db, seconds), set_volume(bus, 0..1), add(id, stream, db)
            SndBox.play(id, at := null, pitch := 0.06): one place that plays and counts; silent without a screen; volumes by bus
SndLayers   SndLayers.listen(hero): every happening of `moved` as layers of sound, by weight, ground and material. A game with a SubViewport of its own puts it into the group `game_picture`
SndBand     music in layers: SndBand.start("held_moon"), SndBand.listen(hero): blows play its phrase and heat it up; finale(). Chapter 40, sections 8 and 9
```

## Touch (`kit/touch/`, prefix Tch)
A touch screen becomes controller 1: a game that plays with a controller plays with thumbs, without code of its own.
```
"touch": {"play": {"move": "cross"|"cross4"|"stick"|"", "shape": "diamond"|"square", "buttons": [["A", "JUMP"], ["LB", "PARRY"], ...], "look": bool, "tap": bool, "beside": points, "top": points}, "menu": {...}}   in game.json
                       "beside": cross and buttons stand in the black edge beside the picture (96 for a 320 x 180 game, 75 for 480 x 270); "top": pause lower, under a portrait
TchPad.use("menu")     another layout of the same game.json; a name that is not there shows nothing (menus with buttons of their own)
TchPad.word_of(JOY_BUTTON_X) -> String     the word on that thumb button, for hints
TchPad.on() -> bool    fingers are playing: do not catch the mouse. A finger beside the buttons (look) comes as InputEventMouseMotion, device TchPad.SWIPE
```

## Motion viewer (`kit/look/`, prefix Look)
`kit/look/film.sh <move> stage=games/<name>` films a move of an actor in group `look`; the words are at the top of the file. It needs only kit `test`; other kits are used when they are there. Not in builds.
```
look_moves() -> Array[String]           what it can play
look_play(move: String) -> void         starts it, best with the buttons a player would press (LookPlayer does that from a list)
look_points() -> Dictionary             world px: "tip" (end of the weapon, or of the limb that strikes), "hand", "feet"; better also "foot_l" and "foot_r" (the soles); any "loose_..." (hair, cloth) is watched too
look_body() -> CanvasItem               draws the body and nothing else; left out = the actor itself
```
Only if it has them: `look_smear() -> CanvasItem` (draws the smear or the effects alone, may be a child of the body; without it what is new in the picture counts, and what hangs on the body and draws nothing at rest), `look_phase() -> String` (else `state().phase`), `look_frozen() -> bool` (else ActStep), `look_frame() -> String` (name of the baked picture that is shown), `look_busy() -> bool` (the move goes on), `look_camera() -> Vector2` (when the world is slid by hand), `look_held() -> Array` (nodes beside look_body() that draw the weapon in the hand). Foes: group `look_foe`, else team 1 of ActBox. A stage is a node (`tools/look_stage.gd`, or the main scene) with the actor in it; `look_for(move: String)` is called before it enters the tree.

`facts.json` has the numbers, `faults` (the three gravest) and `hints` (the rest): [{id, step, says, grave, also}], and `not_measured`: what nobody could know. The limits (`LookMeasure.LIMITS`) are an opinion: they say where to look, a person decides.

`facts.json` also has `feel_score` (`LookScore.of`: the hit from 0 to 100 by its weight, crowd or duel, the parts and the weakest; {} without a hit of kit action) and `controls` (`LookScore.forgiving`: how early, how late, in ms). The aims and where each comes from stand at the top of `look/look_score.gd`.

## Houses from a plan (`kit/home/`, prefix Hom)
```
HomPlan.read(text) -> HomPlan      signs seen from above: # wall, D door, W window, space floor, b t s f l things; lines name cell high thick roof wall tiles
  .problems() -> Array[String]     in plain sentences: a gap, a room without a door, a door in a corner      .rooms()  .doors()  .room(place in signs)  .wings(): the roof as rectangles  .text()
HomSketch.new().read(image, metres wide) -> String      a drawing as those signs, to be mended by hand; .told: what it guessed. Red is a door, blue a window, a gap of a door's width a door
HomHouse.new(plan) -> Node3D       .watch = hero: doors open for him, roof and upper walls go when he is inside      .paint = func(colour) -> Material: the look of the game      .holds(place)
HomBrick   box, gable, roof, quad gathered by colour, then mesh(tools, paint)
```
Tool: `godot --headless -s kit/home/tools/house.gd -- sketch=plan.png wide=9 out=homes/mill` (or `plan=mill.txt`) writes `homes/mill.txt` and a scene `homes/mill.tscn` (`HomHome`; the hero belongs into the group `guest`). One storey; walls straight and at right angles; a photograph must be taken from straight above.

## Shapes that several parts share
Fixed before the parts were built; change one only with all that read it.

**`place.json`**, a painted place in a folder of its own: `tools/pictures/place.py` writes it, `kit/paint` opens it.
```json
{"format": 1, "name": "ford", "view": [1920, 1080], "size": [5760, 1080], "horizon": 610,
 "light": {"from": [-0.5, -0.8], "colour": "ffe2b0", "shade": "5a5f8f"}, "haze": "cfd8d2",
 "layers": [{"id": "sky", "files": ["sky_0.png"], "depth": 0.0, "y": 0, "loop": true},
            {"id": "trees", "files": ["trees_0.png", "trees_1.png"], "depth": 0.6, "y": 220, "loop": true, "haze": 0.25},
            {"id": "near", "files": ["near_0.png"], "depth": 1.35, "y": 760, "loop": true, "blur": 3}],
 "ground": {"top": "top.png", "side": "side.png", "fill": "fill.png", "steep": "steep.png", "lip_px": 22},
 "props": [{"id": "willow", "file": "props_0.png", "box": [0, 0, 610, 780], "foot": [240, 690], "sway": 0.6}],
 "told": ["trees: lit from the right, the sky from the left"]}
```
`depth`: 0 stands still with the camera, 1 is the layer of the actors, above 1 is in front. `light.from` points from the picture to the light, y down. Files of a layer stand side by side, left to right.

**`ActMap.outline()`** `-> Array[PackedVector2Array]`: the edges of the solid ground as closed lines in world px, clockwise as seen on the screen, the ground on the right-hand side of the way, corner points only, first point not repeated.

**Face shapes** (blend shapes of a person, moved by `RigFace`), 0 to 1: `blink_l`, `blink_r`, `brow_down`, `brow_up`, `squint`, `jaw_open`, `grit`, `pain`, `shout`, `smile`. `_l` and `_r` are the person's own left and right.

**Blasts** (kinds of `kit/bang`, sound ids `blast_<kind>`): `ground`, `air`, `fuel`, `metal`, `water`, `small`.

## Hands of matter (`kit/matter/`, prefix Mtr)
A hand and forearm that turn into ice, water, fire, earth, wind or light, the blade that grows out of the fist, and how the matter breaks on a foe. On top of `kit/action` (ActStep, ActJuice.calm). Chapter 49. See it: `kit/matter/demo/show.tscn`.
```
MtrHand.wear(who, "ice", how) -> MtrHand      who: one in a painted figure (kit paint) or a baked sheet (SprSkin), both found at run time, this kit needs neither; any other sprite: how = {"points": Callable, "tall": px};
                                              more words on top of mtr_hand.gd. turns(share)  becomes(name)  strikes(steps)  breaks_on(foe)  tip()  blade  lit(room colour)
                                              how: stays (steps the blade is there after a blow), breaks (from this weight on it breaks by itself), with (which blows): heard from ActBody.moved
MtrArm                                        where elbow, wrist and fist are: of_figure(body, side, tall), of_sheet(skin). A sheet without "elbow" among its points: found from neck, hip and hand
MtrBreak.strike(foe, at, way, "ice", how)     the breaking alone, for any blow. foe.box() -> Rect2 says how large he is. Takes no health
MtrRules                                      the sums without a screen: blade, border, face, lag, and BLOW, CRACKS, HOLDS, LASTS: one row for all six. harm(plain, others)
MtrMatter.open(name) / names()                sheets and numbers. FEEL: one row for each of the six. A game's own in res://art/matter win over those of the kit
```
- One list of triangles for a hand, its blade and what falls (a second one behind the hero), one for each breaking (MtrBurst). All of it stands still while ActStep holds the world; only the crack opens then.
- The hero's picture keeps its own material; the arm is a second picture over it. A hero with the signal `moved` stops the world by himself, so `breaks_on` does not.
- Sheets: `tools/pictures/mtr_make.py` (`all`, a name, `--tones --seed --size --like --brush`). `<name>.webp` pictures, `<name>.json` where each is, `<name>_skin.webp` the arm: its fourth number is how high it stands, and it closes up both ways.
- `tools/bake.gd` makes a sheet, a mask of the arm and a table of points from a painted figure, for a sprite hero; `demo/plain` and `demo/other` are made so. `demo/blows.txt`: three blows for a hand alone, for the `poses.txt` of a figure.

## The shelf (`../../shelf`, prefix Shf)
Art and add-ons of other people, checked, with licence and credit: `tools/studio.gd -- shelf [words]`, `-- add <item> [game]`. Moves of an animator on RigBody3: `RigClips.add(ShfCarry.rig_clips([...]))`. `shelf/kit/test` is a copy of `kit/test`; a test compares them. `proof/run-tests.sh` runs the tests of the shelf too.

## Builds
`proof/build.sh <folder outside the repository>` makes web (no threads), Windows, macOS and Linux. Files that are not Godot resources get into the pack only by their ending: `*.json` and `*.txt`; `tests/`, `tools/` and `shots/` stay out (`tests/test_export.gd` watches this). In a web page there is no UDP, no second thread, and sound starts with the first key.
