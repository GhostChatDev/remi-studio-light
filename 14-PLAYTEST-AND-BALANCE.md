# Playtest and balance

Only people playing can tell if a game is fun. Numbers tell you where and why. This chapter covers both: how to watch players, what to write down, the log the game can print, and balancing with a spreadsheet.

Related: 07 step 6 is the build step for a playtest pass; 04 section 9 turns "floaty" into feel numbers; 11 section 7 turns death positions into a heatmap; 15 has the assist options.

---

## 1. How to run a playtest

**Five new players per round.** The first 3 find most big problems (07 step 6); players 4 and 5 show which problems are common and which belong to one person. Then fix, and test the fixes with **new** people. Someone who played before already knows the answers.

| When | What to do |
|---|---|
| Before | A build on the device they would really use (phone, Deck, PC with a pad). A fresh save. The playtest log on (section 3). One question you want answered ("Do they find the dash gate?"). 15-30 minutes per player. |
| During | Watch. Don't help, don't explain, don't defend the game. Write with times (section 2). If someone is stuck for 2+ minutes, give the smallest hint and write down that you did. |
| After | Three questions: "What was the best moment?", "What was the most annoying?", "What would make you stop playing?" Never "Did you like it?" (people are polite). |

**Two ways to watch. Pick one per session:**

| | Silent watching | Think-aloud |
|---|---|---|
| How | The player plays as at home. You say nothing. | The player says what they think and try ("I guess that box moves?"). You may only say "What are you thinking?" |
| Shows | Real behavior: where they get lost, bored, frustrated, where they quit | Why: what they believe a thing does, what they expected |
| Bad at | The reasons | Real speed and real feelings (talking slows people down) |
| Use for | Pacing, difficulty, the first 10 minutes | A confusing puzzle, menus, a new mechanic |

- **Record** the screen and the player's voice (a phone on a stand is enough), only if they agree.
- **Friends are kind.** Their faces tell more than their words: watch for leaning in, sighs, laughing, putting the pad down.
- **The first 10 minutes matter most.** Many players decide there. Test them every round.

---

## 2. What to write down

A sheet per player, one line per moment:

| Time | Where | What happened | Code |
|---|---|---|---|
| 02:10 | level 1, room 3 | jumped at the spring 4 times, didn't hold jump | C |
| 04:45 | level 1, saw corridor | died 6 times, laughed, then made it | D J |
| 07:30 | level 2 start | walked left into the empty area for 40 s | L |

Codes: **D** died, **L** lost, **B** bored (skipping, rushing, phone out), **C** confused, **F** frustrated, **J** joy (smile, "oh!", leaning in), **X** bug.

**After the round, merge the sheets into one problem list:**

| Problem | Players (of 5) | How bad | Fix idea (smallest first) |
|---|---|---|---|
| Don't hold jump on springs | 4 | blocks | a coin arc that only a held jump reaches (11 section 1) |
| Lost at level 2 start | 2 | hurts | a landmark to the right; close the left |
| Saw corridor too long | 1 | small | none yet: watch next round |

Fix the top 3-5 only (07 step 6). "Blocks" (can't go on) beats "hurts" (unhappy) beats "small". A problem seen by 1 of 5 waits for the next round unless it blocks.

---

## 3. Analytics you can print, with no servers

A small autoload writes what happened to a text file on the player's own device. Nothing is sent anywhere (10 section 7). It is on in debug builds and in a special playtest export (a custom feature tag `playtest` in that export preset), off in store builds.

```gdscript
# autoload/playtest_log.gd
extends Node
var enabled := OS.is_debug_build() or OS.has_feature("playtest")
var _lines := PackedStringArray()

func event(kind: String, parts: Array = []) -> void:
	if not enabled:
		return
	var line := kind
	for p in parts:
		line += " " + str(p)
	line += " t=%.1f" % (Time.get_ticks_msec() / 1000.0)
	print(line)                    # the headless playtest tool sees every line
	_lines.append(line)

func save() -> void:               # at level end and on quit
	if not enabled or _lines.is_empty():
		return
	var path := "user://playtest_%d.txt" % int(Time.get_unix_time_from_system())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string("\n".join(_lines))
```

| Event | Parts | Example line |
|---|---|---|
| LEVEL_START | level | `LEVEL_START w1_l2 t=95.0` |
| DEATH | level, x, y, cause | `DEATH w1_l2 412 96 spikes t=131.4` (the heatmap format of 11 section 7) |
| CHECKPOINT | level, checkpoint | `CHECKPOINT w1_l2 cp2 t=150.2` |
| LEVEL_END | level, seconds, deaths | `LEVEL_END w1_l2 88.3 7 t=183.3` |
| CHOICE | what was picked, the others offered (joined with commas) | `CHOICE dash_up hp_up,magnet t=190.0` |
| QUIT | level, x, y | `QUIT w1_l3 1200 64 t=402.7` |
| SETTING | name, value | `SETTING shake 40 t=12.0` |

- **Getting the file:** the debug overlay (07 step 6) shows the folder (`OS.get_user_data_dir()`), and on PC a button opens it (`OS.shell_open`). Players send the file to you by hand. On the Web, `user://` is hidden inside the browser: use the desktop build for logged playtests.
- **A summary tool** in `tools/` reads all the files and prints per level: players, average and slowest time, deaths, quits, and how often each upgrade was picked. The heatmap tool (11 section 7) reads the DEATH lines.
- **Read with the sheets:** the log says *where* and *how often*; your notes say *why*.

---

## 4. Balancing with spreadsheets

All numbers live in Resources (08 section 4). Plan them in a spreadsheet (LibreOffice, Google Sheets, Excel), export a CSV to `data/`, and let a test check that the `.tres` files match (08 section 4 tip).

**Damage, health and time-to-kill (TTK).** Hits to kill = `ROUNDUP(enemy hp / damage)`. TTK = hits x time between hits.

| Weapon | Damage | Time between hits | Damage per second |
|---|---|---|---|
| Sword, light | 3 | 0.33 s | 9.1 |
| Sword, heavy | 8 | 0.75 s | 10.7 |

| Enemy | HP | Light: hits / TTK | Heavy: hits / TTK | Target hits |
|---|---|---|---|---|
| Beetle (weak) | 6 | 2 / 0.66 s | 1 / 0.75 s | 1-2 |
| Knight (normal) | 15 | 5 / 1.65 s | 2 / 1.5 s | 3-6 |
| Guardian (elite) | 40 | 14 / 4.6 s | 5 / 3.75 s | 8-15 |
| Boss | 300 | 100 / 33 s of nonstop hitting | 38 / 28.5 s | about 1.5-3 min with real openings |

- Heavy should win on damage per second **only** if it is riskier (longer startup, 04 section 3). Here 10.7 vs 9.1: a small edge, paid for with risk. Good.
- **The other side:** how many mistakes can the player make? 5 hearts and 1 damage per hit = 5 mistakes per checkpoint. Aim for 3-5 early, 2-4 late.
- Upgrades: +15-25% per step feels like a real change; +5% is invisible.

**Economy: sources and sinks.** Money comes in from sources and goes out through sinks.

| Sources (per level) | Coins | Sinks | Price |
|---|---|---|---|
| Coins on the main path | 40 | Upgrade 1 / 2 / 3 (x1.5 each) | 100 / 150 / 225 |
| Coins in secrets | 20 | Healing item | 30 |
| Enemy drops (2 each, about 10 enemies) | 20 | Cosmetics (colors, hats) | 80-200 |
| Boss (every 5 levels) | 50 | | |

- With 60 coins per level on the main path, upgrade 1 comes after about 2 levels. Players who find secrets get it after about 1.3 levels. That is the reward for exploring.
- Everything buyable costs about **80-90% of all coins in the game**: a thorough player can buy it all, a fast player must choose.
- Coins piling up late in the game? Add a sink (cosmetics) or lower the drops. Money never buys power for real money (10 section 6).

---

## 5. Difficulty modes

Offer modes if the brief's audience is wide. Starting multipliers:

| Number | Relaxed | Normal | Hard |
|---|---|---|---|
| Damage to the player | x0.5 (round up) | x1 | x1.5 (round up) |
| Player max health | x1.5 | x1 | x1 |
| Enemy health | x0.75 | x1 | x1.25 |
| Enemy telegraph time | x1.3 | x1 | x0.85, never under 0.25 s (04 section 3) |
| Checkpoints | extra ones before hard parts | normal | normal |
| Coins and drops | x1.25 | x1 | x1 |

- **Names without shame** ("Relaxed", "Normal", "Hard"), no jokes about the player. Can be changed any time in the pause menu, no punishment.
- **Hard changes patterns, not only numbers:** an extra enemy, a faster combo, fewer heals. Pure bigger numbers feel like a grind.
- **Modes are not assists.** Assists (game speed, invincibility, skip) are separate switches, for anyone, in any mode (15 section 6).
- **In code:** one `Difficulty` resource with the multipliers. The game reads stats only through small functions (`effective_hp(stats)`), never `stats.max_hp` directly, so the tests can check all three modes.

---

## 6. Checking numbers with headless tests and the playtest tool

Code checks the numbers; you check the fun.
1. **Math tests (no scene, fast):** for every weapon and every enemy `.tres`, hits to kill are inside the target band of section 4, in all three modes. A failure prints the table row.
2. **Economy simulation:** walk the WorldInfo level list (11 section 8), add each level's coins (main path only, then with secrets), buy each upgrade when affordable, print the level where each one is bought. Fail if one comes more than a level later than planned.
3. **Real TTK with the playtest tool (if offered):** a key plan stands next to the training dummy and presses attack every 20 frames; the game prints `HIT damage hp_left` lines. The measured time to kill must match the sheet within 10% (animations and hit-stop add time: that is the point of measuring).
4. **The idle check:** a key plan that presses nothing at the start of every level. Nobody should die in the first 10 s of a level without moving.
5. **Report the numbers** in the step's report as a small table: planned vs measured.

---

## 7. Balance checklist
- [ ] Every stat lives in a Resource; the spreadsheet and the `.tres` files match (test).
- [ ] Weak enemies die in 1-2 hits, normal ones in 3-6, elites in 8-15 (or the brief's own bands).
- [ ] The player survives 3-5 mistakes per checkpoint early, 2-4 late.
- [ ] No weapon or upgrade is best in every case; the riskier choice pays a little more.
- [ ] Upgrades are +15-25% steps; the first one comes within the first 2 levels.
- [ ] Sinks cost 80-90% of all coins; no coin pile-up at the end (simulation).
- [ ] Difficulty modes and assists tested by the math tests; telegraphs never under 0.25 s.
- [ ] The CHOICE log shows no upgrade picked under 10% or over 60% of the time (if there are choices).
- [ ] 5 new players played the first 10 minutes; the top problems are fixed or written down.

---

## Ready prompt (step 6, tools part: one session before the step 6 prompt in 07)
```
Build it: step 6, tools part, for {GAME}. Read 14 sections 3, 4 and 6, and 11 section 7.
- autoload/playtest_log.gd from 14 section 3 (debug builds and a "playtest" export feature only); events LEVEL_START, DEATH, CHECKPOINT, LEVEL_END, CHOICE, QUIT, SETTING.
- tools/heatmap.gd (11 section 7) and tools/summary.gd (per level: players, time, deaths, quits, picks).
- data/balance.csv with every weapon and enemy number; a test that the .tres files match it.
- Math tests: hits to kill inside the bands of 14 section 4 for every weapon and enemy; the economy simulation over the WorldInfo levels.
- playtest (if offered): the dummy TTK run and the idle check on every level; report planned vs measured.
Then step 6 (07) uses these tools with my playtest notes: {NOTES}.
```
