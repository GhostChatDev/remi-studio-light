# Accessibility

Accessibility options let more people play: players with a disability, and also anyone tired, on a bumpy bus, with a sore wrist or a baby in one arm. Most options are cheap if planned early and expensive if added at the end.

09 section 3 has the short list for launch. 12 covers text size, focus and button prompts; 08 section 5 covers remapping code. This chapter says how to build each option and how to check it.

**House rules:**
1. Options are **for everyone**, with no shame words ("Easy for babies") and no punishment.
2. Every option can be changed **any time** from the pause menu, not only at the start.
3. Ask on first start for the 3 that matter before playing: **text size, subtitles, flashes**. Everything else lives in Settings > Accessibility.

---

## 1. Remappable controls

08 section 5 has the remapping code. The rules on top of it:
- **Every action** can be remapped, on keyboard and on controller, including menu actions (but Escape/Start for pause can only be added to, never removed: 08).
- **Two keys per action** allowed (Space and W for jump).
- **Conflicts warn, they don't block:** "K is already Attack. Swap them?"
- **No chords** (two buttons at once) unless there is a one-button choice too.
- **The mouse is never required.** The keyboard alone plays everything, menus included.
- **Sticks:** swap left and right stick, invert up/down, deadzone slider 0.1-0.4 (default 0.2, 04 section 7).
- **Touch:** buttons can be moved and resized (100-150%), opacity 30-100%, and a "left-handed" layout that mirrors them.

---

## 2. Hold or toggle, mash or hold

Holding a button for a long time and mashing fast both hurt. Offer the other way:

| The game asks for | Offer | Default |
|---|---|---|
| Hold to run, aim, crouch, guard, charge | Toggle: press once to start, again to stop | hold |
| Mash to break free, to attack fast | Hold: the action repeats by itself (6-8 per second) | mash |
| A quick press inside a short window (a timed prompt) | A longer window (x2), or "auto-succeed" | normal |
| Hold to confirm (delete save) | Keep it: a slow confirm prevents mistakes; 1 s max | |

```gdscript
# player.gd: one place decides what "run" means
var _run_on := false

func wants_run() -> bool:
	if Settings.run_mode == "toggle":
		if Input.is_action_just_pressed("run"):
			_run_on = not _run_on
		return _run_on
	return Input.is_action_pressed("run")
```
Call it once per physics step. Reset `_run_on` on death and in menus.

---

## 3. Colour-blind safe palettes and shape cues

Some players can't tell red from green (the most common kind), a few can't tell blue from yellow, very few see no color at all. The fix is the same for all: **never color alone** (09 section 3, 03 part 1). Every color job also has a shape, an icon, a pattern, a sound or a motion.

| Job | Color | Plus |
|---|---|---|
| Danger | red-orange family (STYLE-LOCK) | sharp shapes, a warning sound, a shake or flicker before it hits |
| Pickup, healing | yellow or white | round shapes, a sparkle, a chime |
| Team 1 / team 2, player 1-4 | blue / orange (never red / green) | a circle, triangle, square or diamond over each player, and the number |
| Lock types | one color each | one symbol each (the key and the door show the same symbol) |
| Good / bad in UI | blue / orange | a check mark and a cross, never color alone |

- **Pairs that stay apart for most people:** blue with orange, blue with red, dark with light. **Pairs to avoid alone:** red with green, green with brown, blue with purple, light green with yellow.
- **A tested palette for markers and teams** (the Okabe-Ito set, made for colour-blind readers): `#E69F00` orange, `#56B4E9` sky blue, `#009E73` green, `#F0E442` yellow, `#0072B2` blue, `#D55E00` red-orange, `#CC79A7` pink, `#000000` black. Snap them to your STYLE-LOCK palette's nearest shades.
- **Check:** the grayscale test (03 part 1), then look at screenshots through a free colour-blind simulator. Ghost Code can also add a debug-only full-screen shader that fakes the three kinds, toggled with a key.
- **A "colour-blind mode"** is a plus, not the fix: if offered, it swaps only the few job colors above, never a filter over the whole picture.

---

## 4. Subtitles and captions

**Subtitles** show what people say. **Captions** also show sounds that matter ("[door creaks]", "[heavy steps, left]").

| Rule | Number or how |
|---|---|
| Default | asked on first start; on if the player skips the question |
| Size | 3 sizes; the smallest is the body text size (at least 24 px at 1080p, 12 section 3) |
| Length | at most 2 lines, about 40 characters per line |
| Time on screen | at least 1.5 s, and about 15 characters per second of reading |
| Speaker | the name first ("MARA: ..."), plus a color per speaker (the name stays: never color alone) |
| Background | a dark box behind the text, opacity slider 0-100% (default 75%) |
| Place | bottom center, inside the safe area (12 section 2), never over the HUD |
| Direction | an arrow at the screen edge for important sounds from off screen |
| Captions | only sounds the player must react to: an enemy behind, a door opening, an alarm. Not every footstep. |

- **In code:** a `Captions` autoload with `say(speaker_key, text_key, seconds)` and `sound(caption_key, direction)`. The Audio autoload (05) can carry an optional caption key per sound, so a captioned sound never forgets its caption.
- All subtitle and caption text comes from `text/strings.csv` (12 section 8).
- Games with no voices still need captions if a sound warns of danger (horror especially, 02 genre 10).

---

## 5. Text size, screen shake and flashes

**Text size:** 100% / 125% / 150% (12 sections 3 and 9). Test the biggest size on every menu: nothing cut off, nothing overlapping.

**Reduce motion** (one switch that sets several things, each also on its own):
- Screen shake to 0 (the shake slider of 04 section 4 and 12 section 7).
- No zoom punches, no camera rotation, no slow-mo tails (04 section 5).
- Screen transitions become quick fades or cuts.
- Parallax layers can be slowed or stopped (some players feel sick from fast layers).

**Flashes:** no more than **3 flashes in any one second** (09 section 3), and big flashes can be reduced or turned off. Every big or full-screen flash asks one guard first:
```gdscript
# autoload/flash_guard.gd
extends Node
const MAX_PER_SECOND := 3
var _recent: Array = []            # times of recent flashes, in seconds

func may_flash() -> bool:
	if Settings.flashes == "off":
		return false
	var now := Time.get_ticks_msec() / 1000.0
	_recent = _recent.filter(func(t): return now - t < 1.0)
	if _recent.size() >= MAX_PER_SECOND:
		return false
	_recent.append(now)
	return true

func strength() -> float:          # "reduced" keeps the flash but softer
	return 0.3 if Settings.flashes == "reduced" else 1.0
```
- Small hit flashes on one sprite (04 section 3) are fine; the guard is for flashes that cover a big part of the screen.
- Avoid big flashes of saturated red, and fast black-and-white flicker or stripes.
- If strong flashes remain in the game, show a short photosensitivity warning at the first start.
- **Test:** ask for 10 flashes in one second; exactly 3 pass. With flashes off, none pass.

---

## 6. Difficulty and assist options

Difficulty modes are in 14 section 5. Assists are separate switches, usable in any mode:

| Assist | Range | In Godot |
|---|---|---|
| Game speed | 50-100%, steps of 10% | `Engine.time_scale = 0.8`: physics, timers and animations slow together; music keeps its speed. Hit-stop (04) multiplies with it, never overwrites it. |
| Invincibility | on/off | the hurt function checks one flag; falling into a pit respawns at the last safe ground |
| Extra health | x2 | the same multiplier as the Relaxed mode (14) |
| Skip | this room / this level / this boss | shown in pause after 3 deaths in a row, or any time; the save just marks it done |
| Aim help | off / light / strong | bullets bend toward the nearest target within 10 / 20 degrees |
| Auto-attack | on/off | section 2 (hold repeats) |
| Platforming help | on/off | coyote time x2, a slower fall, a ghost platform once per jump over pits |
| Puzzle hints | 3 steps | a nudge ("look up"), a direction, then the answer |

- **No shame, no nagging:** no "Are you sure?" and no message that the player "used help". Optional: a small icon on the results screen, chosen in the brief.
- Achievements and assists: decide in GAME-BRIEF.md. Our default: assists don't block achievements, except ones that are about the assist itself (a no-death run).

---

## 7. One-handed play

- **Everything on one side:** with remapping (section 1), every game action fits on one half of the keyboard, or on one side of a pad (left stick, d-pad and left shoulders; or face buttons, right stick and right shoulders). No chords.
- **Fewer buttons at once:** toggles (section 2), auto-attack, auto-run for side-scrollers (move right by itself; the player only jumps and acts).
- **Menus:** arrow keys (or d-pad) plus one confirm button reach everything; or the mouse alone.
- **Touch:** a one-thumb layout preset that moves all buttons to one side.
- **Test it yourself:** play the first level with one hand on the keyboard, then with one hand on the pad. Write in BUILD-LOG.md where it was impossible.

---

## 8. Small things that help many players

- **Pause anywhere**, including cutscenes and dialogue (12 section 6). Dialogue moves on with a press, never on a timer, unless the player turns auto-advance on.
- **Remind the goal:** the pause menu shows the current goal in one line. Tutorials can be read again from the pause menu.
- **Sound:** separate sliders (12 section 7), and a **mono** switch for players who hear on one side only (ask Ghost Code to mix left and right together on the Master bus). Every important sound also has something to see (a caption, a flash on the HUD, an edge arrow).
- **Vibration** on/off and strength (04 section 7).
- **Time limits:** none in menus, none to read text. A timer in the game can be slowed by the game speed assist.
- **Screen readers:** newer Godot 4 versions have begun to add screen reader support for UI. Check the docs of the Godot version you use before promising it on a store page.

---

## 9. Checklist, matched to common guideline topics

Several free guideline sets exist: the **Xbox Accessibility Guidelines**, the community **Game Accessibility Guidelines** (sorted into basic, intermediate and advanced), and Apple's and Google's accessibility pages for apps. They use topics like the ones below. Following them makes the game better for more players; **it does not mean any store or platform has checked or approved anything.** Some stores now let you list accessibility features on the store page: check each store's current page (16).

| Topic | Our check | Where |
|---|---|---|
| Input and remapping | [ ] every action remappable on keyboard and pad; two keys per action; no chords; mouse never needed | section 1, 08 |
| Input and remapping | [ ] hold or toggle for every long hold; hold instead of mash | section 2 |
| Text display | [ ] body text 24 px+ at 1080p; 3 text sizes; nothing cut off at 150% | 12 sections 3, 9 |
| Contrast and color | [ ] no color-only information; grayscale test passed; colour-blind simulation looked at | section 3 |
| Subtitles and captions | [ ] subtitles with speaker names, size and background options; captions for warning sounds | section 4 |
| Audio | [ ] separate volume sliders; mono switch; every important sound also seen | section 8 |
| Photosensitivity | [ ] at most 3 big flashes per second (test); flashes reduced/off; warning if strong flashes remain | section 5 |
| Motion | [ ] shake slider; reduce motion switch; no forced camera rotation | section 5 |
| Difficulty | [ ] modes or assists: game speed, invincibility or extra health, skip | section 6, 14 |
| Navigation | [ ] every menu with only a controller, only a keyboard, only touch; visible focus | 12 section 4 |
| One hand | [ ] the first level played one-handed on keyboard and pad | section 7 |
| Time | [ ] pause anywhere; no timers in menus or text | section 8 |

---

## Ready prompt (step 10, accessibility part: after the step 10 prompt in 07)
```
Build it: step 10, accessibility part, for {GAME}. Read 15 and GAME-BRIEF.md.
- Settings > Accessibility: text size (if not done), subtitles and captions (size, background), hold/toggle per long action, reduce motion, flashes on/reduced/off, mono, {ASSISTS that fit the brief, e.g. game speed 50-100%, invincibility, skip level}.
- First-start questions: text size, subtitles, flashes.
- autoload/flash_guard.gd (15 section 5) used by every big flash; a Captions autoload (15 section 4).
- Danger, pickups and teams get a shape or icon besides color (15 section 3).
- Tests: the flash guard lets 3 of 10 flashes through in one second and none when off; toggle mode keeps the action on until pressed again; game speed 70% makes a 1 s timer take about 1.43 s; every setting saves and loads.
- Fill the checklist in 15 section 9 in BUILD-LOG.md: done / not done / not checked.
```
