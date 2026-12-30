# Build plan: from idea to store

Each step is **one Ghost Code session and one pull request**. Merge it, play it, then start the next step in a **new session**.

**How to use a prompt:** copy it, replace every `{placeholder}`, paste it. Start with "Build it:" (a message that starts with "Do ..." may be read as a question and the session only reads). Add 3 lines of your own feedback from playing the last build: what felt good, what felt bad, one change.

**Placeholders used everywhere:**
- `{GAME}`: the title. `{REPO}`: the game's repo.
- `{FEEDBACK}`: your notes from playing the last build (or "none yet").
- `{STEP}`: the step number.

**Which version (steps 0 to 5):** the brief's 1b Rules line picks it: `2D tiles` (the default), `Grid board` or `3D space`. Each step below starts with **Version:** and says "shared" (same for all three) or gives the 2D, grid board and 3D version. Use only your line. A grid board gets no gravity, jump or fall tasks. A 3D space game gets no tile, tilemap or pixel tasks: it uses metres (20, 21). Steps 6 and up are not adapted yet.

**Size rule:** a step's pull request stays under about 400 lines of code (tests, docs and art files don't count). If a step is bigger, Ghost Code splits it into parts (5a, 5b...) and says so first. Each part is complete, green and playable on its own.

**Every step ends the same way** (it is in the project instructions, but the prompts repeat the key part):
1. Headless tests for the rules this step added, written first.
2. The godot-smoke kit commands: import, smoke (`SMOKE: PASS`), Web and Linux export.
3. A playtest run when the tool is offered (keys pressed at set frames, printed facts).
4. BUILD-LOG.md gets one line. FEEL.json updated if feel numbers changed.
5. A report: what changed, how to play, real test numbers, what was NOT checked.

---

## Step 0. The brief
**Goal:** a clear, small, original game on paper. No code.
**Version: shared.** Same for 2D tiles, grid board and 3D space. Only check that 1b Rules is filled in (or asked once) and that Units match it: px for 2D, cells for a grid board, metres for 3D space.

```
Build it: step 0 for a new game, {GAME}, in {REPO}.
Here is my brief (from 01-GAME-BRIEF-TEMPLATE): {PASTE THE BRIEF}
1. Check it against 02-GENRES (the genre's must-haves and common mistakes) and 10-ORIGINALITY (no copied names, characters or ideas that are too close to one game). Fill the "help me pick" lines with 2-3 choices and pick the best one, saying why.
2. Cut the scope if it is too big for a {small/medium} game. Keep at most 3 verbs at the start.
3. Save it as GAME-BRIEF.md. Add WORLD.md (06's world bible, short) and BUILD-LOG.md (empty table: step, date, what, next).
4. Write a one-page plan in BUILD-LOG.md: which genre numbers from 02 and 04 we start with, and anything in the brief that is risky.
No code in this step.
```
**Done means:** GAME-BRIEF.md, WORLD.md, BUILD-LOG.md are in the repo; the core loop fits in one sentence; the scope is small or medium; every name passed the originality check.

---

## Step 1. Project skeleton, input map, smoke test, export presets
**Goal:** an empty game that starts on every platform and is checked on every push.
**2D from the side with a blade?** Skip the prompt below. In the studio repo `godot --headless -s tools/studio.gd -- new side-action ../my-game "My Game"` makes this step and a gray version of steps 2 to 4 in about 15 seconds, tested. Then change it to fit the brief. It has no touch buttons yet (the kit for them: `proof/arcade/kit/touch`).
**Version: shared** for the project, export, smoke test, autoloads, pause and the input test. Only the base and the placeholder differ:
- **2D tiles:** base resolution and stretch from 03; the placeholder is a box that moves left and right; actions as in the prompt.
- **Grid board:** base resolution from 03; the placeholder is a gray board of cells and a marker that moves one cell per press; actions `move_left/right/up/down`, the verbs and `pause`. No jump action, no gravity.
- **3D space:** no pixel base (a window of 1280 x 720 is fine); the placeholder is a gray room, a 1 m reference cube and a capsule you move with `Node3D` axes (20); actions as in 21 section 1 (move, look, jump, pause), keyboard with mouse look, controller sticks, touch stick and look drag.

```
Build it: step 1 for {GAME}. Read GAME-BRIEF.md and 08-GODOT-TECH.
Make the Godot 4 project skeleton:
- project.godot with the Compatibility renderer, main scene main.tscn, base resolution {320x180 / 1920x1080} and stretch settings from 03 for the style {STYLE}.
- The folder layout from 08. Autoloads: Events (signal bus), Game (state), Settings, Audio (with the buses from 05), Save (empty for now).
- The Input Map for every verb in the brief: keyboard, controller (Xbox/PlayStation through the joypad events; stick deadzone 0.2) and touch (TouchScreenButton nodes on a CanvasLayer, shown only on touch screens). Actions: move_left, move_right, move_up, move_down, {VERBS}, pause, ui_*.
- A placeholder main scene: a gray room, a box player that moves left and right, a pause menu with Resume and Quit.
- Get game_kit "godot-smoke" and run its commands. Add export presets for Windows, macOS, Linux, Android, iOS and Web (keep the kit's Web and Linux presets).
- A headless test that checks every action in the brief exists in the Input Map with a key, a joypad event and a touch button.
- .gitignore: .godot/ and build/ as 08 says. Commit the .import files next to assets and the .uid files next to scripts and shaders (Godot 4.4 and newer).
```
**Done means:** SMOKE: PASS; the Web and Linux exports build; the input test passes; the box moves with keyboard, controller and touch (touch and controller: not checked on real devices unless you test them); the pause menu works.

---

## Step 2. Core movement feel (graybox)
**Goal:** moving around is fun with no art, no enemies, no goal.
**Version: not shared. Use only your line; the prompt below is the 2D tiles version.**
- **2D tiles:** the prompt below as written (px, px/s, tiles; gravity, jump, coyote, buffer).
- **Grid board:** replace the prompt's list with: one cell per move, move time 0.08-0.15 s, a held key repeats, a blocked cell refuses the move, the cursor or piece snaps to cell centres, a move that is pressed early is queued. Test room: an open board, a wall of blocked cells, an edge. Headless test: every move lands on one cell centre; a blocked move changes nothing. No gravity, jump, coyote or fall tasks.
- **3D space:** replace the prompt's list with chapter 21: forward follows the view, run speed in m/s, gravity from the jump height and rise time (1.2 m, 0.4 s as the start), slopes, camera pitch limits, sensitivity and reduced motion. FEEL.json in metres. Headless test (`--fixed-fps 60`): jump height and rise time within 5%, forward after a 90 degree turn, a ramp climb. No tile, tilemap or pixel tasks.

```
Build it: step 2 for {GAME}. Read GAME-BRIEF.md, the {GENRE} part of 02, and 04 sections 1, 2, 4 and 8.
Build the player's movement in a gray test room: {run, jump, ... the movement verbs}.
- Start from the numbers in 04 for a {GENRE}; write them first in FEEL.json, then as named constants in the player script.
- A small state machine (idle, run, jump, fall, {others}) as 08 describes.
- Coyote time, jump buffer, variable jump, fall gravity, apex hang, corner correction (platformers).
- Camera: smoothing, look-ahead, deadzone; screen shake function ready (trauma method) but used only on hard landings for now.
- Test room: flat floor, steps 1-4 tiles high, gaps 2-6 tiles wide, a ledge, a ceiling for corner correction, a wall.
- Headless feel test: measure jump height and apex time, coyote at 0.09 s (jumps) and 0.12 s (doesn't), buffer at 0.09 s; compare with FEEL.json within 5%.
- Simple squash and stretch on the box player (04 section 5).
{FEEDBACK}
```
**Done means:** the feel test passes against FEEL.json; smoke passes; you played it for 5 minutes and it feels good (your call). If it doesn't, repeat step 2 with feedback before going on.

---

## Step 3. The core action (the main verb)
**Goal:** the thing you do most (attack, shoot, place, grab, drift) feels great.
**Version: shared** (frame data, hit feedback, dummy, tests, every input device). Only the space differs:
- **2D tiles:** hitboxes in px, aimed left or right (or 8 ways).
- **Grid board:** the action targets cells (a range of cells, a pattern); a hit is "the cell is in the pattern" in code, no physics hitbox; no knockback through space, a pushed piece moves whole cells.
- **3D space:** the hitbox is a shape in metres in front of the player, turned with the view; the hit test uses collision layers (20 section 4); the camera shake is small and goes off with reduced motion (21 section 7).

```
Build it: step 3 for {GAME}. Read GAME-BRIEF.md, 02 ({GENRE}) and 04 section 3.
Add the main action: {VERB, e.g. "a 3-hit sword combo with a dash cancel"}.
- Frame data (startup, active, recovery) as named constants and in FEEL.json; the hitbox is only on in the active frames, driven by an AnimationPlayer track.
- Hit feedback: hit-stop, hit flash (shader), knockback, screen shake (trauma), particles, controller rumble (with a setting flag).
- A training dummy in the gray room that shows damage and resets.
- Headless tests: the hitbox is on only in the active frames; the combo window works; hit-stop pauses for the right number of frames; the dummy takes the right damage.
- Works with keyboard, controller and touch (the touch button for {VERB}).
{FEEDBACK}
```
**Done means:** the tests and smoke pass; hitting the dummy feels punchy (your call); every input device triggers the action.

---

## Step 4. One enemy and one hazard
**Goal:** something that fights back, and something that hurts.
**Version: shared** (state machine, stats in a .tres, hearts, i-frames, respawn, tests). Only the movement and the hazard differ:
- **2D tiles:** the enemy walks and charges along tiles; the hazard hitbox is a few px smaller than its art.
- **Grid board:** the enemy moves by cells on its own turn or timer (one cell per step); the telegraph shows the cells it will hit; the hazard is a set of cells that hurt. No gravity, no falling rock that drops through space: a hazard that "falls" is a cell that turns dangerous after a warning.
- **3D space:** the enemy chases in metres with a speed limit under the player's 5 m/s; the telegraph is at least 0.3 s and visible from any camera angle; the hazard is a shape that can be jumped (the proof game's 0.6 m box is cleared by a 1.2 m jump). Hit shapes are a little smaller than their art.

```
Build it: step 4 for {GAME}. Read 02 ({GENRE}) and 04 section 3.
Add one enemy: {ENEMY IDEA, e.g. "a slow patrolling beetle that charges when it sees you"}, and one hazard: {HAZARD, e.g. "spikes" / "a falling rock"}.
- Enemy as a state machine (patrol, notice, telegraph, attack, recover, hurt, dead) with a telegraph of at least 0.3 s.
- Stats in a Resource (.tres): hp, damage, speed, telegraph time, so content steps can make variants without code.
- The player: health ({N hearts}), hurt, i-frames with blinking, death, quick respawn at a checkpoint.
- Hazard hitbox a few pixels smaller than its art.
- Headless tests: enemy dies after {N} hits; player loses one heart per contact and is invincible for the i-frame time; respawn resets the player.
- playtest (if offered): run into the enemy and print hp, state and position each 10 frames.
{FEEDBACK}
```
**Done means:** the tests and smoke pass; you can beat the enemy and die to the hazard; deaths feel fair.

---

## Step 5. First level, graybox (the vertical slice)
**Goal:** one complete level from start to finish, still gray. This is the game in miniature.
**Version: shared** for the pacing, HUD, win and retry, title screen, checkpoints and the load-and-exit test. Only the level itself differs:
- **2D tiles:** rooms built from tiles; a pickup and an exit on the tilemap.
- **Grid board:** one board or a few boards of cells; the pickup and exit are cells; win and retry reset the board. No fall-into-a-pit tasks.
- **3D space:** a graybox room set in metres (no tilemap); the exit refuses until the pickup is taken, a moving hazard, retry resets everything (the proof game `proof/relay-yard/` is this level in miniature, tested); the level is checked with the 300-frame smoke run.

```
Build it: step 5 for {GAME}. Read GAME-BRIEF.md, 02 ({GENRE}) and 06 section 8 (pacing).
Build level 1 in graybox: {LENGTH, e.g. "2-3 minutes, 10 rooms"}.
- Pacing: intro (safe teaching of each verb), develop, twist, climax, rest + exit.
- Use only the player, the enemy and the hazard we have, plus {PICKUP} and a goal/exit.
- A HUD: health, {score/coins}, and a simple win screen and lose/retry flow (one button to retry).
- Checkpoints so no death costs more than 30-60 seconds.
- A title screen: "press any button" (also starts sound on Web), Start, Settings (empty for now), Quit (not on Web/phones).
- Headless test: load the level, the exit triggers the win screen, the checkpoints set the respawn point.
- playtest (if offered): run the first 20 seconds with a simple key plan and print position and state.
If this is more than about 400 lines of code, split it: 5a level + HUD, 5b title + flow.
{FEEDBACK}
```
**Done means:** level 1 can be played start to finish with all three input types; tests and smoke pass. **Stop point:** play it 3 times. Is it fun? If not, repeat steps 2-5 with changes before any art.

---

## Step 6. Playtest pass
**Goal:** find and fix what real players stumble on.

```
Build it: step 6 for {GAME}. Playtest pass on level 1.
Here are my playtest notes (me and {N} friends): {NOTES: where they died, got lost, got bored, what they loved}.
1. Use the playtest tool (if offered) to replay the problem spots with key plans and print facts (position, state, time, deaths). Write what the numbers show next to each note.
2. Fix the top 3-5 problems only, smallest change first (a feel number, a hitbox, a camera setting, a checkpoint, a level tweak).
3. Add a headless test for each fixed bug so it never comes back.
4. Add a simple debug overlay (toggle with F3 or a hidden touch corner): FPS, player state, velocity.
List the notes you did NOT fix and why.
```
**Done means:** the top problems are fixed with tests; a second play feels better; the not-fixed list is in BUILD-LOG.md.

**How to playtest (for you):** watch someone play without helping or talking. Write down: where they died 3+ times, where they stopped moving (lost), where they smiled, how long the level took. 3 players find most big problems.

---

## Step 7. Art style lock and first real art

**Any game:** start with 24 (art direction). **3D models:** styles in 25, models in 26, light in 27.
**Goal:** the look of the game, decided once, used everywhere.

```
Build it: step 7 for {GAME}. Read 03 (the {STYLE} part and parts 1, 2, 4).
1. Write STYLE-LOCK.md from 03 part 2: base resolution, palette (hex), outline, light direction, proportions, frame counts, the exact prompt prefix.
2. Make the hero sheet with make_image ({HERO DESCRIPTION}), on a flat #ff00ff background (or transparent). Cut it out cleanly.
3. Make the first tile set for level 1's area ({AREA}) and 3 parallax background layers.
4. Put them in level 1: hero sprite (idle pose only for now), tiles on the TileMapLayer (with collision), Parallax2D layers.
5. Check: same palette, clean edges (no halo), the hero reads against the background (describe what you checked).
Keep the gray-box collision shapes exactly as they are: art never changes the feel.
```
**Done means:** STYLE-LOCK.md exists; level 1 shows the real hero, tiles and background; smoke passes; nothing about movement changed (the feel test still passes). How it looks: **you** judge it on a real screen.

---

## Step 8. Animation pass

**3D characters:** use 28.
**Goal:** the hero and the enemy move like living things.

```
Build it: step 8 for {GAME}. Read 03 (frame counts, pose prompts) and 04 section 6.
Animate the hero: idle, run, jump rise/apex/fall, land, {attack frames}, hurt, death. Then the enemy: idle/move, telegraph, attack, hurt, death.
- Method: {pose frames from make_image cleaned with the sprite tools / cut-out rig / Blender bake}. Use the hero sheet as the reference for every pose; check drift (size, colors) on every frame.
- AnimatedSprite2D or AnimationPlayer; the attack's active frames match the hitbox frames exactly (the same AnimationPlayer track).
- Run animation speed follows run speed (no foot sliding). Squash and stretch kept small for pixel art (whole pixels).
- Headless test: every state has an animation; the attack animation's hitbox frames match FEEL.json.
If the art is more than this session can make, split it: 8a hero, 8b enemy.
```
**Done means:** every state has its animation; frame data is unchanged; smoke passes. You check the look.

---

## Step 9. Sound pass

**3D:** sounds with a place are in 30.
**Goal:** every action, hit and place sounds right.

```
Build it: step 9 for {GAME}. Read 05.
1. Write the sound list for the current game (05 section 1), each sound marked must or nice.
2. Make the must sounds {with the sound tool if offered / from these files I added: ...}. Music: {title track, level 1 loop}.
3. Hook them up: buses (Master with limiter, Music, SFX, UI, Ambience), AudioStreamRandomizer for variation, max 3-4 copies, impacts on the hit frame, pickup chain pitch, music that changes in combat, pause muffles music.
4. CREDITS.md: every sound with its source and licence.
5. Headless test: every sound player uses a bus other than Master; the settings volume functions change the bus dB.
Say clearly that you could not hear the sounds.
```
**Done means:** the sound checklist in 05 passes (the parts code can check); you listened on earbuds and a phone speaker.

---

## Step 10. UI, menus, settings
**Goal:** everything a player expects in the menus.

```
Build it: step 10 for {GAME}. Read 08 (input remapping) and 09 (settings players expect).
- Main menu, pause menu, settings with tabs: Controls (remap keyboard and controller, per action, with reset to default), Audio (Master/Music/SFX sliders), Video (fullscreen/windowed, V-Sync on PC, screen shake 0-100%, flashes on/off), Accessibility (text size, hold-to-press toggles, a game speed or assist option if the brief allows), Language (English only for now, but text from the translation file).
- Every menu works with keyboard, controller (focus moves with d-pad and stick, a visible focus outline) and touch (buttons at least 48 px).
- Button prompts show the right glyphs: keyboard keys, Xbox, PlayStation or touch, switching when the player uses another device.
- Settings saved with ConfigFile in user://settings.cfg and loaded at start.
- Headless tests: remapping changes the Input Map and is saved and loaded; every menu button has a focus neighbor (no dead ends).
Split into 10a (menus + settings saving) and 10b (remapping + glyphs) if it is too big.
```
**Done means:** tests and smoke pass; you can play the whole game and change every setting with only a controller, only a keyboard and only touch.

---

## Step 11. Save system
**Goal:** progress is kept, and a broken save never crashes the game.

```
Build it: step 11 for {GAME}. Read 08 (save files).
- Save {WHAT: unlocked levels, collectibles, best times, upgrades} to user://save_{slot}.json, with a version number.
- Save at safe moments: level end, checkpoints, quitting, and when the app goes to the background on phones.
- Write to a temp file then rename (no half-written saves). Keep one backup.
- A broken, empty or old-version save starts fresh or upgrades, never crashes; tell the player once if a save could not be read.
- {Slots: 1 or 3.} Delete save in settings (with a confirm).
- Ready for Steam Cloud later: everything in user://, nothing else.
- Headless tests: save then load gives the same data; a broken file loads as fresh; an old version upgrades.
```
**Done means:** tests and smoke pass; quitting and coming back keeps progress.

**Stop point:** the game is small but complete. Send a Web build to friends. Their notes feed step 12.

---

## Step 12. Content in small batches (repeat many times)
**Goal:** more levels, enemies, bosses, items, in batches small enough to review.

```
Build it: step 12, batch {N} for {GAME}. Read GAME-BRIEF.md, WORLD.md, STYLE-LOCK.md, FEEL.json.
This batch: {e.g. "2 new levels for world 1 that introduce the wind fan, and 1 new enemy (a gull that dives)"}.
- New enemies and items as new Resource files and small scenes, reusing the existing state machines.
- Levels follow 06 section 8 (teach, develop, twist, climax, rest). One new idea per level.
- Art made with the STYLE-LOCK prompt prefix and the hero sheet as reference; checked for drift.
- Headless tests: each new level loads and its exit works; each new enemy's stats load; a playtest run (if offered) through the start of each level.
{FEEDBACK}
```
**Done means:** tests and smoke pass; the new content is playable; the batch is under the review limit. **Boss batch:** a boss gets its own batch (state machine with 2-3 phases, telegraphs of 0.5 s+, a checkpoint right before it, its own music).

---

## Step 13. Juice and polish pass (repeat when needed)
**Goal:** the game feels expensive.

```
Build it: step 13 for {GAME}. Read 04 section 5 and 05.
Polish {AREA: combat / movement / pickups / UI / transitions}:
- {Pick from 04: dust on landing, trails on dash, slow-mo on the last kill, zoom punch on boss hits, pickup magnet and chime chain, UI count-ups, screen transitions (fade 0.2-0.3 s)}.
- Every new effect has a number in one place and respects the screen shake and flashes settings.
- Particles capped (about 200 on phones). No effect hides the player or a danger.
- Test: smoke passes; the frame time (from playtest, if offered) did not get worse by more than 10%.
{FEEDBACK}
```
**Done means:** smoke passes; the settings still turn effects down; you feel the difference.

---

## Step 14. Performance and phone pass

**3D:** quality settings and the order to look in are in 30.
**Goal:** 60 fps on a mid-range phone, and the game fits phones well.

```
Build it: step 14 for {GAME}. Read 08 (mobile, performance).
- Measure: playtest (if offered) frame times on the heaviest level; count nodes; find spikes.
- Fix: pool bullets/particles/enemies, free off-screen things, texture atlases, no loading during play, CPUParticles2D on Web if needed.
- Phones: safe areas (notch, rounded corners), orientation {landscape}, touch controls placed and sized (at least 48 px, better 72-96 px), pause when the app goes to the background, battery: cap at 60 fps.
- Android export preset: arm64-v8a, Gradle build, .aab for Play; iOS preset ready for Xcode.
- A stress test scene (e.g. 300 enemies or 500 bullets) that prints average and worst frame time.
Real phones cannot be tested here: list exactly what I should check on my phone.
```
**Done means:** the stress test meets the budget headless; smoke passes; you checked on a real Android phone and iPhone (or wrote "not checked").

---

## Step 15. Store builds
**Goal:** builds the stores accept.

```
Build it: step 15 for {GAME}. Read 08 (exports, Steam) and 09.
Prepare store builds for: {Steam Windows/macOS/Linux, Android, iOS, Web}.
- Steam: add GodotSteam (check its licence) behind a check so the game still runs without Steam; achievements {LIST}; Steam Cloud for user://; Steam Input default config notes; Steam Deck: 1280x800 readable text, controller only.
- Android: .aab with a release keystore (the owner creates and keeps the keystore; never commit it), target SDK as Google Play requires now, app icon, adaptive icon.
- iOS: the Xcode project export settings and icons; the owner builds and signs on a Mac with Xcode.
- Web: a build that works on itch.io or similar (no threads needed), with a "click to start" screen.
- Version number in one place (project settings) and shown in the main menu.
- Write STORE-BUILD.md: the exact steps the owner does by hand (signing, uploading), in order.
Never commit keys, keystores, passwords or Steam credentials.
```
**Done means:** every export preset builds (the ones the sandbox can build); STORE-BUILD.md lists the manual steps; no secrets in the repo.

---

## Step 16. Launch checklist
**Goal:** nothing forgotten on launch day.

```
Build it: step 16 for {GAME}. Read 09 and 10.
Go through 09-SHIP-CHECKLIST and 10-ORIGINALITY-AND-SAFETY for this game.
- Fix what code can fix (version shown, credits screen, licences file, a crash-free check of every level with the smoke test and playtest).
- Write LAUNCH.md: each checklist line marked done / not done / owner must do (store pages, age ratings, privacy policy, prices, trailer).
- Write the store descriptions: short (80 characters) and long, in plain words, with the key features. No claims we cannot prove.
```
**Done means:** LAUNCH.md has every line marked; the credits and licences are complete; the owner has a clear list for the store pages.

---

## After launch
- Patch bugs players report: one bug = one small pull request with a test.
- Updates (new levels, modes): back to step 12 batches.
- Keep FEEL.json, STYLE-LOCK.md and WORLD.md current. They are the memory of the game.
