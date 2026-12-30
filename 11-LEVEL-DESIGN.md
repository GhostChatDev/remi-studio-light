# Level design

How to build levels that teach, surprise and feel fair. 06 section 8 gives the shape of one level (intro, develop, twist, climax, rest). This chapter adds the rest: teaching, sizes, paths, numbers, heatmaps and how to build levels in Godot.

Numbers assume 60 fps and 16 px tiles (pixel) or 64 px tiles (HD), like 02 and 04. They are **starting points**: playtests (14) decide.

---


> **Try it:** `proof/ember-post` holds a whole level as six lines of text (`scripts/level.gd`), a checker for mistakes in it, and a bot that plays it. The bot found three unfair thorns: on a step, on a narrow ledge before a hole, and at a landing spot. **Never put a danger where the player must land.**

## 1. Teaching without words: introduce, test, twist, master

Every new idea (a hazard, an enemy, a verb) gets 4 beats. Players learn by doing, not by reading.

| Beat | What happens | Cost of failing | Example: a spring pad |
|---|---|---|---|
| Introduce | The idea alone. The player can't miss it and can't die. | none | A spring at the bottom of a pit: the only way out. |
| Test | Use it once with a small cost. | low | A spring under a gap: miss and you fall back one screen. |
| Twist | Mix it with something known, or flip it. | medium | A spring under a spike ceiling: let go of jump early to stop short. |
| Master | A short chain that asks for everything. | high | 3 springs in a row over a pit, with a moving saw. |

- **One new idea per level** (or per 8-12 rooms in a precision platformer, see 02). Two new ideas at once and players can't tell which one killed them.
- **Show before you use.** The player sees a new enemy act once from a safe spot (behind a fence, below a ledge) before it can reach them.
- **The first time is safe.** The first spike pit has a floor 1 tile under the spikes' reach; the first enemy of a kind has 1 hp.
- **Point the eye.** Light, an open space or a line of coins shows what to try. A curve of coins is the cheapest teacher: it draws the jump arc.
- **Text is the last resort.** If a hint is needed: one icon with the button glyph (12 section 5) at the spot, hidden once the player has done it.
- **Check it:** in a playtest (14), a new player does the right thing in the "introduce" room within about 10 seconds, with no help.

---

## 2. Pacing curves

Inside one level: 06 section 8. Across a world: a **sawtooth**. Difficulty climbs through the world, drops a little at the start of the next one, then climbs higher.

| Level in a world | Job | Difficulty (0-10), world 1 | World 2 | World 3 |
|---|---|---|---|---|
| 1 | Introduce the world's new idea | 1 | 3 | 5 |
| 2 | Test it | 2 | 4 | 6 |
| 3 | Rest: shorter, a secret or two | 2 | 3 | 5 |
| 4 | Twist: mix with an old idea | 4 | 5 | 7 |
| 5 | Master: the hardest normal level | 5 | 6 | 8 |
| 6 | Boss (07 step 12 boss batch) | 5 | 7 | 9 |

- **Breath:** no more than about 60-90 s of high tension without a safe ledge, a checkpoint, a pickup or a view.
- **Length:** early levels 1-2 min, later ones 3-5 min; a rest level about half its neighbours. The world's one "wow" moment (06) goes in level 4 or 5.

---

## 3. Room and screen sizes per genre

One screen is **20 x 11.25 tiles** at 320x180 with 16 px tiles (or 640x360 with 32 px), and **30 x 16.9 tiles** at 480x270 with 16 px (or 1920x1080 with 64 px). With aspect `expand` (03 part 1), wide phones see more on the sides: every room must work inside the 16:9 box; the extra edge is a bonus view, never needed.

| Genre (02 number) | Room unit | Typical size | Time per room |
|---|---|---|---|
| Precision platformer (1), puzzle-platformer (9) | 1 screen | 20x11 tiles at 320x180 | 5-30 s (puzzle: 1-3 min) |
| Metroidvania (2) | map cell = 1 screen | rooms of 1x1 to 4x1 or 1x3 cells | 30-90 s |
| Horror platformer (10), stealth (19) | 1-3 screens, scrolling | dark edges hide the rest | 1-2 min |
| Run-and-gun (4), beat-'em-up (5) | a stage of "arenas" | the camera locks 1 screen wide per fight | 20-40 s per arena |
| Shmup (6) | a scroll at fixed speed | length = scroll speed x 2-4 min | a new wave every 3-6 s |
| Endless runner (7) | chunks | 1-2 screens each, entry and exit heights matched | 3-8 s per chunk |
| Top-down adventure (11) | 1 screen rooms | 8-15 rooms per dungeon | 20-60 s |
| Tower defense (12) | the whole map on one screen | path 40-80 tiles long | a wave every 20-40 s |
| Tactics RPG (20) | a grid map | 10x10 to 16x12 cells | 5-15 min per battle |
| Kart racing (8) | a track | one lap 30-60 s, 3 laps | |
| Survivors-like (17) | an open arena | about 6x6 screens, or endless with wrap-around | 10-20 min per run |

Games with no space to walk (deckbuilder, fighting, rhythm, tile-matching, visual novel) still have "levels": encounters, songs, boards, chapters. Sections 1, 2 and 6 work for them too.

---

## 4. Critical path, optional paths and gating

- **Critical path:** the shortest way from start to exit. Every new player must be able to find it. Build it first, in gray, and time it.
- **Optional paths:** side rooms with a reward. Start with 20-40% of the rooms optional. Optional rooms are harder than the main path, and the reward fits the risk.
- **Loops beat dead ends.** A side path that comes back to the main path (or opens a shortcut) feels good. A dead end is fine only if it holds a reward.
- **Show the reward from the main path:** a glint behind a cracked wall, a coin line going up out of view.

| Gate | How it works | Rules |
|---|---|---|
| Lock and key | A door, a key somewhere else | Show the door first, the key within 2-5 minutes. One color and shape per lock type. |
| Ability gate | A ledge too high, a gap too wide, a wall that breaks | The same look every time ("cracked blue stone = dash breaks it"). Seen at least once before the ability. |
| Skill gate | A hard section blocks the way | Only on optional paths, or with a checkpoint right before. |
| One-way | A drop, a door that opens from one side | Opens into a shortcut back to a checkpoint or hub. |
| Soft gate | Strong enemies, a dark area | Fair warning: the player sees the danger before committing. |
| Story gate | Talk to someone, finish an event | At most one per world. Never in the middle of action. |

Metroidvanias: paper map first (02 section 2), mark every gate with the ability that opens it, check each ability opens at least 3 gates.

---

## 5. Landmarks and readable hazards

**Landmarks** are how players find their way without a map.
- One big landmark per area, seen from far away: a unique shape and color (a bent tower, a giant red tree, a wrecked airship), never reused in another area. The map screen uses its shape as the icon.
- Small landmarks at every choice point (a statue at a fork, a lamp at a door).
- Test: a player can describe a level in 3 landmarks ("the bell, the broken bridge, the red tree").

**Readable hazards** (players forgive hard; they never forgive unclear):

| Rule | Number or how |
|---|---|
| One color family for danger | from STYLE-LOCK (03 part 1: color jobs) |
| Sharp shapes = danger, round = safe | spikes, saws, thorns; never a round, friendly-looking hazard |
| Hitbox smaller than the art | 2-4 px (pixel), 8-16 px (HD), see 02 |
| Warning before it hits | at least 0.3 s for enemies, 0.5 s for bosses (04 section 3) |
| Falling things | a shadow or dust 0.5 s before |
| Moving hazards show their path | a rail, a track line, a chain |
| A sound for every hazard that moves | 05 section 1 |
| No hazard right after a screen change | the first 2 tiles after a door or camera move are safe |
| Nothing deadly off screen | camera look-ahead (04 section 4) shows it, or an edge arrow |

---

## 6. Difficulty ramps with numbers

Work out the limits from FEEL.json, then design inside them. With 04's starting numbers (run 8 T/s, jump 3.5 T, apex 0.36 s, fall gravity x1.8):
- Time in the air (back to the same height): 0.36 s up + 0.36 / sqrt(1.8) = 0.27 s down = **0.63 s**.
- Longest gap at full run: 8 x 0.63 = **about 5 tiles**. Highest step: **3 tiles** (leave half a tile spare).

Ask Ghost Code to compute these for your own FEEL.json, and to add a test that fails if a level asks for more.

| Number (platformer) | World 1 | World 2 | World 3 | Never more than |
|---|---|---|---|---|
| Gap width (share of the longest jump) | 40-60% | 60-75% | 75-90% | 90% |
| Landing platform width | 4+ T | 2-3 T | 1-2 T | 1 T |
| Timing window (a moving platform, a gap in a saw cycle) | 0.6 s+ | 0.35-0.5 s | 0.2-0.3 s | 0.15 s |
| Enemies at once on screen (action) | 1-2 | 2-4 | 3-6 | what the player can track: 6-8 |
| Time between checkpoints | 20-30 s | 30-45 s | 45-60 s | 60 s (07 step 5) |
| Target deaths per room (precision games only) | 0-1 | 1-3 | 3-10 | |

- **Raise one number at a time** from level to level, like feel tuning (04 section 9). Hard means precise, never unfair: tighter windows, never hidden or random dangers.
- The death targets are aims; the heatmap (section 7) shows what really happens.

---

## 7. Playtest heatmaps from printed positions

The Godot checks have no screen, so the map is made of text. The game prints one line per event (14 section 3 has the full log):
```
DEATH level_01 412 96 spikes
```
A small tool counts deaths per map cell of one level (one file per level) and prints a text heatmap (denser character = more deaths):
```gdscript
# tools/heatmap.gd   run: godot --headless --path . -s res://tools/heatmap.gd -- deaths_level_01.txt
extends SceneTree
const CELL := 64.0                  # px per cell: 4 tiles of 16 px
const SHADES := " .:-=+*#%@"

func _init() -> void:
	var counts := {}                # Vector2i -> deaths
	var top := 1
	var size := Vector2i.ONE
	for line in FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]).split("\n"):
		var p := line.split(" ")
		if p.size() < 4 or p[0] != "DEATH":
			continue
		var c := Vector2i(int(p[2].to_float() / CELL), int(p[3].to_float() / CELL))
		counts[c] = counts.get(c, 0) + 1
		top = maxi(top, counts[c])
		size = Vector2i(maxi(size.x, c.x + 1), maxi(size.y, c.y + 1))
	for y in size.y:
		var row := ""
		for x in size.x:
			row += SHADES[int(float(counts.get(Vector2i(x, y), 0)) / top * (SHADES.length() - 1))]
		print(row)
	quit()
```
**How to read it:** one hot cell = a single unfair spot (fix the hitbox, the camera, the warning). A hot row along a gap = the jump is too long for this world (section 6). A cold room where players spend a long time = they are lost (add a landmark or point the eye). Keep the heatmaps in the game's `playtest/` folder to compare before and after a change.

---

## 8. Building levels in Godot

- **One scene per level** (`scenes/levels/level_01.tscn`), or **one scene per room** for metroidvanias and room-based games (`scenes/levels/w1/room_03.tscn`), loaded and freed as the player moves (02 section 2).
- **TileMapLayer** nodes sharing one TileSet: ground, hazards, decor (08 section 7 has the layers, collision and terrains). Custom data on tiles (`hazard`, `surface`) lets code and tests read the level.
- **A `Room` script** on each room's root: `@export var size_screens := Vector2i(1, 1)`; it sets the Camera2D limits on enter (08 section 6), lists its checkpoints (Marker2D) and doors (Area2D with a target room and door name).
- **Patterns as reusable scenes:** a good challenge (a spring gap, a saw corridor, an ambush) becomes a small scene in `scenes/patterns/` with Marker2D `entry` and `exit` points. Levels place patterns, then add tiles between them. Endless runners and roguelites pick patterns at random by difficulty.
- **A level data Resource** holds what menus, saves and tests need, so no code has to open the level scene to know it:
```gdscript
# scripts/level_info.gd
class_name LevelInfo
extends Resource
@export var id: StringName = &"w1_l1"
@export var display_key := "LEVEL_W1_L1"           # text key for tr() (12 section 8)
@export_file("*.tscn") var scene_path := ""
@export var new_idea := "spring pad"
@export_range(0, 10) var difficulty := 1
@export var par_time_s := 90.0
@export var music: AudioStream
@export var secrets := 2
```
A `WorldInfo` resource holds `@export var levels: Array[LevelInfo]`. The level select, the save file and the tests all read these.
- **Tests:** for every LevelInfo: the scene loads, has exactly one start, at least one exit and one checkpoint; no gap in the ground layer (empty cells between solid tiles on a row) is wider than the longest jump from section 6.

---

## 9. Level checklist (every level)
- [ ] One new idea, taught with introduce, test, twist, master.
- [ ] The critical path is clear; a new player finds it without text.
- [ ] Optional paths have rewards that fit their risk; no empty dead ends.
- [ ] A landmark at every choice point; one big landmark per area.
- [ ] Every hazard: danger color, sharp shape, small hitbox, warning, sound.
- [ ] Gaps, heights and timing windows inside the limits of section 6 for this world.
- [ ] Checkpoints so no death costs more than 30-60 s.
- [ ] A breath at least every 60-90 s of tension.
- [ ] Nothing needed lies outside the 16:9 box; nothing deadly comes from off screen.
- [ ] LevelInfo filled; the level tests pass; smoke passes.
- [ ] Played by a new player (14); heatmap made; the top hot spot checked.

---

## Ready prompt (a level batch, step 12)
```
Build it: step 12, batch {N} (levels) for {GAME}. Read GAME-BRIEF.md, FEEL.json, 06 section 8 and 11 sections 1, 5, 6, 8 and 9.
This batch: {e.g. "levels 4 and 5 of world 1; new idea: the crumbling bridge"}.
- Compute the jump limits from FEEL.json (longest gap, highest step) and write them in BUILD-LOG.md.
- Each level teaches its idea with introduce, test, twist, master; difficulty {N}/10 from the sawtooth in 11 section 2.
- Reuse patterns from scenes/patterns/; save any new good challenge as a pattern scene.
- A LevelInfo .tres per level, added to its WorldInfo.
- Tests: each level loads, has one start, an exit and checkpoints; no gap or step is beyond the jump limits.
- playtest (if offered): run the first 20 s of each level and print DEATH and position lines; print the heatmap.
{FEEDBACK}
```
