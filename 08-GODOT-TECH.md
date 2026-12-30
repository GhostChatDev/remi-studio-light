# Godot 4 tech handbook

How a game in this studio is built inside Godot 4. Use Godot 4 only: many tutorials online are Godot 3 and will not work (see "Common pitfalls"). Language: GDScript with static types.

**3D space games:** scale, axes, units, the proof game's scene list and its collision layers are in [20-3D-FOUNDATIONS.md](20-3D-FOUNDATIONS.md).

---

## 1. Project structure

All file and folder names in `lower_snake_case`. Windows ignores upper/lower case, but Linux, Android and the Web do not: `res://Art/Hero.png` vs `res://art/hero.png` works in the editor on Windows and breaks in the export.

```
project.godot
export_presets.cfg          (from the godot-smoke kit, then more presets)
icon.svg
main.tscn                   (the main scene: boots the title screen)
GAME-BRIEF.md  WORLD.md  STYLE-LOCK.md  FEEL.json  BUILD-LOG.md  CREDITS.md
autoload/
  events.gd                 (signal bus)
  game.gd                   (current level, run state, pause)
  settings.gd               (ConfigFile in user://settings.cfg)
  input_setup.gd            (default controls + saved remaps)
  audio.gd                  (play sfx/music, bus volumes)
  save.gd                   (save slots in user://)
scenes/
  player/      player.tscn  player.gd
  enemies/     beetle/beetle.tscn  beetle/beetle.gd
  levels/      level_01.tscn  level_02.tscn
  ui/          title.tscn  hud.tscn  pause_menu.tscn  settings_menu.tscn  touch_controls.tscn
  fx/          hit_spark.tscn  dust.tscn
  common/      hitbox.tscn  hurtbox.tscn  checkpoint.tscn
scripts/       (shared classes: state_machine.gd, enemy_stats.gd, camera_rig.gd)
data/          enemies/beetle.tres  items/  upgrades/  waves/
art/           hero/  enemies/  tiles/  bg/  ui/  fx/  ref/
audio/         sfx/  music/  amb/
fonts/
text/          strings.csv  (all player-facing text, for translation)
shaders/       hit_flash.gdshader
tests/         smoke.gd  test_*.gd  run_all.gd
tools/         (helper scripts, never exported)
build/         (exports; in .gitignore, with an empty .gdignore inside)
```

**.gitignore:** `.godot/`, `build/`, `*.tmp`, `export_credentials.cfg`, any keystore (`*.keystore`, `*.jks`). **Commit** the `.import` files next to assets and, in Godot 4.4 and newer, the `.uid` files next to scripts and shaders (they keep references stable).

---

## 2. Scenes and autoloads

**Scenes** are building blocks: a player, an enemy, a level, a menu. Each scene has one root node and one main script. A scene works alone: you can run it by itself to test.

**Autoloads** (Project Settings > Globals) are always there, for things the whole game shares. Keep them few and small:
| Autoload | Job |
|---|---|
| Events | Only signals. Anyone can emit, anyone can listen. No logic. |
| Game | Which level is loaded, pause, restart, change scene with a fade. |
| Settings | Load/save settings, apply them (volume, fullscreen, shake). |
| InputSetup | Default controls and saved remaps. |
| Audio | `Audio.sfx("hit")`, music switching, bus volumes. |
| Save | Save slots, versions, backups. |

Order matters: InputSetup before Settings (settings load remaps on top of defaults).

**Rule: call down, signal up.** A parent may call its children's functions. A child never reaches up to its parent; it emits a signal. Far-apart things (the player dies, the HUD updates) talk through `Events`.

```gdscript
# autoload/events.gd
extends Node
signal player_hurt(hp: int, max_hp: int)
signal player_died
signal coin_collected(total: int)
signal level_finished(level_id: StringName)
```
```gdscript
# in the HUD
func _ready() -> void:
	Events.player_hurt.connect(_on_player_hurt)
```

---

## 3. State machines (player and enemies)

Every character with behavior uses a state machine: it is in exactly one state at a time, and each state decides what happens and when to switch. This kills most "the player can attack while dead" bugs.

**Simple and good for most games: an enum and `match`.**
```gdscript
extends CharacterBody2D

enum State { IDLE, RUN, JUMP, FALL, ATTACK, HURT, DEAD }
var state: State = State.IDLE
var state_time := 0.0

func _physics_process(delta: float) -> void:
	state_time += delta
	match state:
		State.IDLE, State.RUN:
			_ground_move(delta)
		State.JUMP, State.FALL:
			_air_move(delta)
		State.ATTACK:
			_attack_update(delta)
		State.HURT:
			_hurt_update(delta)
		State.DEAD:
			return
	move_and_slide()

func change_state(next: State) -> void:
	if next == state:
		return
	_exit_state(state)
	state = next
	state_time = 0.0
	_enter_state(next)   # play the animation, turn hitboxes on/off, start timers
```

**Bigger enemies and bosses:** a node-based machine (a `StateMachine` node with one child node per state, each with `enter()`, `exit()`, `physics_update(delta)`). Easier to read when there are 10+ states.

**Enemy states to start with:** patrol, notice (a short "!" pause, 0.2-0.4 s), chase, telegraph (wind-up, at least 0.3 s), attack (active frames), recover (the window to punish), hurt, dead.

---

## 4. Data in Resources (stats tables)

All tunable stats live in Resource files (`.tres`), not in code. A new enemy variant is a new `.tres`, no new code.

```gdscript
# scripts/enemy_stats.gd
class_name EnemyStats
extends Resource

@export var display_name := "Beetle"
@export var max_hp := 3
@export var contact_damage := 1
@export var speed_tps := 2.0          # tiles per second
@export var telegraph_s := 0.4
@export var drops_coins := 2
```
The enemy scene has `@export var stats: EnemyStats` and reads numbers from it. Same for weapons, upgrades, waves, cards, crops.

Tip: if balancing in a spreadsheet is easier, keep a CSV in `data/` and a small tool or test that checks every `.tres` matches it.

---

## 5. Input: keyboard, controller and touch

### Default controls in code (one table, easy to test)
Defining controls in a script is easier to read, review and test than the long Input Map text in project.godot.

```gdscript
# autoload/input_setup.gd
extends Node

const DEADZONE := 0.2   # Godot's default is 0.5: too big for sticks

func _ready() -> void:
	_add("move_left",  [_key(KEY_A), _key(KEY_LEFT),  _axis(JOY_AXIS_LEFT_X, -1.0), _button(JOY_BUTTON_DPAD_LEFT)])
	_add("move_right", [_key(KEY_D), _key(KEY_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0),  _button(JOY_BUTTON_DPAD_RIGHT)])
	_add("move_up",    [_key(KEY_W), _key(KEY_UP),    _axis(JOY_AXIS_LEFT_Y, -1.0), _button(JOY_BUTTON_DPAD_UP)])
	_add("move_down",  [_key(KEY_S), _key(KEY_DOWN),  _axis(JOY_AXIS_LEFT_Y, 1.0),  _button(JOY_BUTTON_DPAD_DOWN)])
	_add("jump",       [_key(KEY_SPACE), _button(JOY_BUTTON_A)])
	_add("attack",     [_key(KEY_J), _button(JOY_BUTTON_X)])
	_add("pause",      [_key(KEY_ESCAPE), _button(JOY_BUTTON_START)])

func _add(action: StringName, events: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, DEADZONE)
	for e in events:
		InputMap.action_add_event(action, e)

func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code   # physical: WASD stays in place on AZERTY keyboards
	return e

func _button(b: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	return e

func _axis(a: JoyAxis, dir: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = a
	e.axis_value = dir
	return e
```
- `JOY_BUTTON_A` is the bottom face button: A on Xbox, Cross on PlayStation. On Nintendo pads it is the button labeled B (position matters, not the letter). Glyphs must show the right label.
- Reading movement: `Input.get_vector("move_left", "move_right", "move_up", "move_down")` (round deadzone, diagonals not faster) or `Input.get_axis("move_left", "move_right")` for side view.
- Menus use the built-in `ui_accept`, `ui_cancel`, `ui_up`... Add the controller buttons and keys to them too.

### Remapping
- Settings > Controls lists each action with its current key and button. "Press a key" waits for the next `InputEventKey` (or `InputEventJoypadButton` for the controller column) and replaces that one event with `InputMap.action_erase_event` + `action_add_event`.
- Save remaps as plain data in `user://settings.cfg` (for example `jump = [{"type": "key", "code": 32}, {"type": "joy_button", "index": 0}]`), load them after the defaults.
- Never allow a state with no way to open the menu: Escape/Start for pause can be added to, not removed.

### Touch controls
- Use **`TouchScreenButton`** for game buttons, not `Button` controls. TouchScreenButton supports several fingers at once and can press an action directly (its `action` property), and `visibility_mode = VISIBILITY_TOUCHSCREEN_ONLY` hides it on PC.
- Put them on a `CanvasLayer` (so the camera does not move them), anchored to the screen corners inside the safe area.
- **Virtual stick:** a small script on a Control that listens to `InputEventScreenTouch` and `InputEventScreenDrag` for one finger index in the left 40% of the screen; it computes the direction from the touch-down point and calls `Input.action_press("move_right", strength)` / `Input.action_release(...)`. The rest of the game sees normal actions.
- Sizes: at least 48 px, better 72-96 px, in real device pixels. A jump button's touch shape a bit bigger than its picture.
- Show touch controls only when the last input was touch; hide them when a controller or keyboard is used.

### Which device is being used (for glyphs)
- Listen in `_input`: an `InputEventKey` = keyboard, `InputEventJoypadButton`/`Motion` = controller (`Input.get_joy_name(event.device)` contains "Xbox", "PS", "DualSense", "Nintendo"...), `InputEventScreenTouch` = touch. Emit `Events.input_device_changed(kind)`; prompts swap their icons.
- Use a free glyph icon pack with a licence that allows commercial use (credit it). Never use a console maker's logo as your game's art.

---

## 6. Camera

- A `CameraRig` node (not a child of the player) that follows a target. Its child `Camera2D` does smoothing; the rig adds look-ahead and shake. This keeps shake and follow from fighting.
- `Camera2D` settings: `position_smoothing_enabled = true`, speed 5-8; `drag_horizontal_enabled` with margins about 0.1-0.15 for a deadzone; `limit_left/right/top/bottom` per level or room.
- Shake: change the camera's `offset` (trauma method, numbers in 04).
- Room-based games: on room change, tween the limits or the camera position over 0.3-0.5 s and freeze the player for that time.
- Pixel art: round the final position to whole pixels; turn on physics interpolation if movement jitters.

---

## 7. Tilemaps

- Godot 4.3+ uses **`TileMapLayer`** nodes (the old `TileMap` node is deprecated). One TileMapLayer per layer: `ground`, `hazards`, `decor_back`, `decor_front`. They share one `TileSet` resource (`.tres`).
- In the TileSet: a **physics layer** for collision (draw shapes on solid tiles), **one-way** collision for platforms you can jump through, **terrain sets** for auto-tiling edges and corners, **custom data layers** for game info (`surface = "grass"` for footstep sounds, `hazard = true`).
- Collision layers (Project Settings > Layer Names > 2D Physics): name them once: 1 world, 2 player, 3 enemies, 4 player_hitbox, 5 enemy_hitbox, 6 pickups, 7 hazards. Each body says what it is (layer) and what it hits (mask).
- Large levels: keep tile collision simple (rectangles) and avoid thousands of tiny separate shapes.

---

## 8. Parallax backgrounds

- Godot 4.3+ uses **`Parallax2D`** (replaces ParallaxBackground/ParallaxLayer). One Parallax2D per layer with a `Sprite2D` child.
- `scroll_scale`: 0.1 far, 0.3-0.5 mid, 0.7 near (table in 03). `repeat_size` = the picture's width so it loops; `repeat_times` 2-3 if the camera zooms out.
- `autoscroll` for clouds or runner games.
- Pixel art: the sprite's position rounds to whole pixels (snap setting), or layers shimmer.

---

## 9. Save files

- Everything goes in `user://` (each platform puts it in the right place; Steam Cloud can sync that folder).
- **Settings:** `ConfigFile` in `user://settings.cfg` (simple sections and keys).
- **Progress:** a JSON file per slot, with a `version` number.

```gdscript
# autoload/save.gd (core idea)
extends Node
const SAVE_VERSION := 1

func save_slot(slot: int, data: Dictionary) -> bool:
	data["version"] = SAVE_VERSION
	var path := "user://save_%d.json" % slot
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("Could not write the save: %s" % FileAccess.get_open_error())
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	var bak := path + ".bak"
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(bak):
			DirAccess.remove_absolute(bak)
		DirAccess.rename_absolute(path, bak)
	return DirAccess.rename_absolute(tmp, path) == OK

func load_slot(slot: int) -> Dictionary:
	var path := "user://save_%d.json" % slot
	for p in [path, path + ".bak"]:
		if FileAccess.file_exists(p):
			var data = JSON.parse_string(FileAccess.get_file_as_string(p))
			if data is Dictionary:
				return _upgrade(data)
	return {}   # nothing or broken: start fresh, never crash

func _upgrade(data: Dictionary) -> Dictionary:
	var v := int(data.get("version", 0))
	# if v < 1: add missing keys with defaults ...
	data["version"] = SAVE_VERSION
	return data
```
- JSON turns every number into a float: use `int(data["coins"])` when reading whole numbers.
- Expected problems (no save yet, a broken file) use `push_warning`, not `push_error`: the smoke test fails on errors.
- Save at level end, checkpoints, on quit (`NOTIFICATION_WM_CLOSE_REQUEST`) and when a phone app goes to the background (`NOTIFICATION_APPLICATION_PAUSED`).
- Never store anything secret in saves. Players can edit them; that's fine for a single-player game.

---

## 10. Export presets

**One command per kind of app**, in a game made by `studio.gd new` (its `tools/apps/`), on Linux, Mac or Windows: `node tools/apps/games.mjs android`, or `mac`, `windows`, `linux`, `web`, `ios`, or `all`. Needs only node, curl and Godot. It fetches the one template it needs (checked by its sum), takes name, version and icon from the game, works on a copy, and lays the result into `build/apps`.

| Platform | What comes out | Notes |
|---|---|---|
| **Android** | an `.apk` for ARM phones (64 and 32 bits), Android 7 and newer, signed | No Android Studio, no SDK. It can be put on a phone at once. Google Play wants another file (`.aab`) and that needs Godot's Gradle build with the Android SDK: 09 section 7. |
| **macOS** | a zip with an app for Intel and Apple chips | Signed only as "from nobody": a Mac asks before the first start (System Settings, Privacy & Security, Open Anyway). Without that question it needs an Apple Developer account, a Mac to sign and Apple's notary check. |
| **Windows** | a zip with one `.exe` | Unsigned: Windows may say "protected your PC"; More info, Run anyway. |
| **Linux** | a zip with one program, x86_64 | The Steam Deck runs it, and Windows builds through Proton. |
| **Web** | a zip with `index.html` on top | Thread support off = works on any host and on itch.io. Sound starts after the first tap. Keep it under about 30-50 MB. |
| **iOS** | a folder for Xcode | The owner opens it on a Mac, chooses a team and presses Run. A free Apple account is enough for one's own device, for 7 days at a time. |

- **Signing on Android.** Without a key of your own the test key signs, and everybody knows that one: fine for your own phone, never for a store or for strangers. `node tools/apps/games.mjs key my-key.pem` makes an own key, then add `--key my-key.pem`. Keep it and its password outside the repo, twice. A phone takes an update only with the same key; with another one the old app has to go first, and its saves go with it.
- **Own name:** `application/config/name`, `config/version` in `project.godot`; the id (`com.yourstudio.gamename`) in the Android, macOS and iOS presets. `com.example...` is for trying. After the first release the id never changes.
- **Played by thumbs:** the kit `touch` lays the buttons over the game on every touch screen, and `tests/test_thumbs.gd` plays with them. The starters turn sideways, pause on Back and when the app goes away.
- **Export templates must match the Godot version exactly** (4.x.y templates for 4.x.y editor).
- Made is not played. Say which devices nobody has tried.
- Exclude `tests/*`, `tools/*`, `build/*` from exports (the kit's presets already do).
- Version: `application/config/version` in project.godot, shown in the main menu, and set in each preset.

---

## 11. Steam (GodotSteam)

- **GodotSteam** is a free, open-source (MIT) add-on that connects Godot to Steamworks. Install the GDExtension/plugin version that matches your Godot version. Check its docs for the exact start call: it changes between versions.
- Make Steam **optional in code**: if Steam is not running or the add-on is missing, the game still runs (Web, phones, a DRM-free build). One `SteamService` autoload wraps every call.
- **During development:** a `steam_appid.txt` with your app id next to the game (480 is Valve's public test app). Do not commit your real partner credentials anywhere.
- **Achievements:** made in the Steamworks site; in game: set the achievement and store stats. Keep 10-30 achievements for a small game; mix progress ones and skill ones; none for paying.
- **Steam Cloud:** the easiest is "Auto-Cloud" in Steamworks: point it at the save folder (the `user://` folder for your game). No code needed.
- **Controller:** turn on Steam Input support in Steamworks and set a default controller layout. With Steam Input, the game may see every pad as an Xbox pad: GodotSteam can ask Steam for the real controller type for correct glyphs.
- **Steam Deck:** 1280x800, controller only, text readable (Valve's minimum is about 9 px tall at 1280x800; aim for 12+), no launcher window, the on-screen keyboard for text entry, suspend/resume works. Aim for "Deck Verified".

---

## 12. Mobile (Android and iOS)

- **Orientation:** Project Settings > Display > Window > Handheld > Orientation: `landscape` or `portrait` (sensor variants allow flipping).
- **Safe areas:** `DisplayServer.get_display_safe_area()` gives the area without notches and rounded corners. Keep HUD and touch buttons inside it.
- **Background:** pause the game on `NOTIFICATION_APPLICATION_PAUSED` / focus out; show the pause menu on return; save.
- **Android back button:** turn off `application/config/quit_on_go_back` and handle `NOTIFICATION_WM_GO_BACK_REQUEST` as "back" (close menu, or open pause).
- **Performance:** 60 fps on a 3-4 year old mid-range phone. Cap at 60 (`application/run/max_fps` or V-Sync). Texture compression ETC2/ASTC on for mobile presets. Fewer particles, pools, no shaders that read the screen.
- **Size:** keep the download under about 150-200 MB; compress audio as `.ogg`.
- **Haptics:** `Input.vibrate_handheld(duration_ms)` for big moments only, with a setting.

---

## 13. Tests and the headless smoke test

Godot runs with no screen: `godot --headless`. Ghost Code uses this to check the game on every step.

- **The smoke test** (game_kit "godot-smoke"): imports the project, loads the main scene, runs 300 frames at a fixed 60 fps, and fails on any error Godot reports. It prints one line: `SMOKE: PASS (300 frames, 0 errors, res://main.tscn)` or `SMOKE: FAIL (why)`. It needs the Compatibility renderer and a main scene. A FAIL means the game is broken: fix the game, never the test.
- **Unit tests for rules:** small `SceneTree` scripts in `tests/` (`test_*.gd`) run with `godot --headless --path . -s res://tests/test_jump.gd`, print PASS/FAIL lines and `quit(1)` on any failure. A `run_all.gd` runs them all.
  - **Logic tests** call functions directly: damage math, save upgrade, wave lists, a card's effect. Fast and exact.
  - **Scene tests** add a scene to the tree and step physics frames (`await physics_frame`) with `--fixed-fps 60`, then read positions: jump height, coyote time, a hitbox's active frames.
  - Keep game math in small functions that need no scene: they are easy to test.
- **playtest tool** (when offered): plays the real game headless, presses keys at chosen frames (up to 20 s), and returns Godot's errors, frame times, node count and what the game printed. Print what you want to know: `print("POS ", global_position, " STATE ", state)`. There are no pictures.
- **What headless cannot check:** how it looks, sounds and feels. That is the owner's job on every merge.

---

## 14. Common pitfalls

1. **Godot 3 code.** `KinematicBody2D`, `yield`, `export var`, `onready var`, `move_and_slide(velocity)` are Godot 3. Godot 4: `CharacterBody2D`, `await`, `@export`, `@onready`, `velocity` property + `move_and_slide()`.
2. **Old nodes.** Use `TileMapLayer` (not `TileMap`) and `Parallax2D` (not `ParallaxBackground`) in Godot 4.3+.
3. **Movement in `_process`.** Movement and physics go in `_physics_process`, so speed does not change with frame rate.
4. **Stick deadzone 0.5.** The default per action is too big. Set 0.2-0.25.
5. **Upper-case paths.** Work on Windows, break on Linux, Android and Web. Use lower_snake_case.
6. **Changing physics inside a physics signal.** "Can't change this state while flushing queries": use `set_deferred("disabled", true)` or `call_deferred(...)` when you turn off shapes or add bodies inside `body_entered`.
7. **Freed nodes.** After `queue_free()`, a stored reference is dead: check `is_instance_valid(node)`.
8. **Signals connected twice** (in the editor and in code): one place only.
9. **Pixel jitter.** Camera smoothing with non-whole pixels: round the camera, enable pixel snapping.
10. **Hit-stop that freezes everything.** `Engine.time_scale = 0` also freezes timers and tweens; use timers that ignore time scale, and never 0 for long.
11. **JSON numbers become floats.** Convert with `int()`.
12. **`push_error` for normal cases** fails the smoke test. Use `push_warning` for expected issues.
13. **Export templates of another version.** Must match the editor version exactly.
14. **`.godot/` committed.** It is a cache: ignore it. But commit `.import` and `.uid` files.
15. **Forward+ only effects.** The Web export and the smoke test need the Compatibility renderer: test glow, lights and shaders there.
16. **C#.** Web export of C# projects is not supported in many Godot 4 versions. Use GDScript.
17. **Too many nodes.** Thousands of bullets as separate Area2D nodes kill phones: pool them, or move them in one script and draw them with one MultiMesh.
18. **Text in pictures.** Cannot be translated and blurs. Use Label nodes with a font file.
19. **Window size on phones.** Test with `aspect = expand` at 19.5:9 and 4:3 (iPad): nothing important outside the center 16:9 box.
20. **Web audio silent.** Sound needs a first click or tap on the page.
