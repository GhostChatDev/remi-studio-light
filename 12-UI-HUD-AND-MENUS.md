# UI, HUD and menus

Everything on screen that is not the game world: the HUD, the menus, the settings, the button prompts. 07 step 10 builds the menus; this chapter says how they should look and work. Input, remapping and device detection are in 08 section 5; the settings players expect are listed in 09 section 2; accessibility options are in 15.

**Three rules:**
1. Every screen works with **only a controller, only a keyboard, only touch** (and the mouse on PC).
2. **No text in pictures.** Every word is a Label with a font and a text key, so it can be translated and resized (section 8).
3. **One Theme** for the whole game (section 9). No colors or fonts set by hand on single nodes.

---

## 1. HUD per genre

| Genre (02) | Must show | Where | Can hide |
|---|---|---|---|
| Platformers (1, 9, 10) | health (hearts), collectibles | top-left | collectibles until one is picked up; horror: almost nothing |
| Metroidvania (2) | health, energy, mini-map | top-left, mini-map top-right | mini-map in menus only, if the brief wants |
| Action games (3, 4, 5, 11, 18) | health, weapon or ammo, score or coins | health top-left, weapon bottom-left | boss bar only in boss fights (bottom center) |
| Shmup (6) | score, lives, bombs | a side strip (vertical shmup on a wide screen) | nothing in the play area |
| Survivors-like (17) | XP bar, timer, level, health under the player | XP top full width, timer top center | upgrade list in pause |
| Racing (8) | position, lap, item | position top-left, lap top-right, item top center | mini-map, optional |
| Tower defense (12), city builder (24) | money, lives or happiness, wave, build bar | top bar and bottom bar | |
| Tactics (20), party RPG (21), deckbuilder (14) | turn order, hp of all, energy | side panels; cards bottom | |
| Fighting (15) | both health bars, timer, round dots | top, mirrored | |
| Rhythm (22), tile-matching (23) | score, combo, goal or moves left | top or side | |

- **Corners and edges only.** The middle third of the screen is for play. Nothing important under the player's thumbs on phones (touch buttons own the bottom corners).
- **Health a player can read without looking:** hearts or a bar that also shakes and flashes when hit (04 section 3), plus a sound (05).
- **Change, then calm:** numbers count up (04 section 5), then sit still. Things that don't change can fade to 50% after 3 s.
- **Danger warnings at the edge** (an arrow for an enemy off screen) use the danger color from STYLE-LOCK.

---

## 2. Safe areas: phones and TVs

- **Phones:** notches, camera holes and rounded corners. `DisplayServer.get_display_safe_area()` (08 section 12) gives the safe rectangle in screen pixels. Turn it into UI pixels and set it as the HUD's margins:
```gdscript
# ui/safe_margins.gd, on a full-screen MarginContainer that holds the HUD and touch buttons
extends MarginContainer

func _ready() -> void:
	get_viewport().size_changed.connect(_apply)
	_apply()

func _apply() -> void:
	var safe := DisplayServer.get_display_safe_area()          # screen pixels
	var screen := Vector2(DisplayServer.window_get_size())
	var k := get_viewport_rect().size / screen                  # screen px -> UI px
	add_theme_constant_override("margin_left", int(safe.position.x * k.x))
	add_theme_constant_override("margin_top", int(safe.position.y * k.y))
	add_theme_constant_override("margin_right", int((screen.x - safe.end.x) * k.x))
	add_theme_constant_override("margin_bottom", int((screen.y - safe.end.y) * k.y))
```
- **TVs and the Steam Deck on a TV:** some TVs cut the edges. Keep the HUD inside the **inner 90%** of the screen (5% margin on each side) and add a **HUD margin** slider (0-10%) in settings.
- **PC monitors:** a 2-3% margin is enough, but the slider still helps ultra-wide screens.
- Test on the shapes from 08 (pitfall 19): 16:9, 16:10 (Deck 1280x800), 19.5:9 (phones), 4:3 (iPad).

---

## 3. Sizes

| Thing | Minimum at 1080p | Better | Notes |
|---|---|---|---|
| Body text | 24 px | 28-32 px | 09 section 3. TV and Deck players sit far away. |
| Headings | 36 px | 48 px | |
| HUD numbers | 28 px | 32-40 px | read in a glance during action |
| Touch buttons | 48 px | 72-96 px | real device pixels; 8-16 px gap between them (04 section 7) |
| Menu buttons | 64 px tall | 80 px | room for a focus outline |
| Focus outline | 3 px | 4-6 px | high contrast against every background |

Pixel games at a low base size: the font is pixels too. At 320x180 (x6), an 8 px tall pixel font shows as 48 px at 1080p, which is plenty. A 5 px font (30 px) is the smallest readable choice. Use whole-number sizes of the pixel font (8, 16) so letters stay sharp.

**Steam Deck:** at 1280x800 everything is about 74% of its 1080p size. 24 px becomes about 18 px: still fine. Check 08 section 11 for the Deck numbers.

---

## 4. Controller focus navigation

With a controller there is no pointer: one button has **focus**, and the d-pad or stick moves it. Godot does this for every Control with `focus_mode = FOCUS_ALL` (Buttons have it by default).

- **When a menu opens, give a button focus**, or the controller does nothing. Call `grab_focus()` after `show()`, deferred so the button is ready: `first_button.grab_focus.call_deferred()`.
- **When a menu comes back** (closing settings returns to pause), focus the button that opened it, not the first one.
- **Godot finds neighbors by position.** Set them by hand only where it guesses wrong or for wrap-around: `focus_neighbor_top`, `focus_neighbor_bottom`, `focus_neighbor_left`, `focus_neighbor_right` (node paths), and `focus_next` / `focus_previous` for Tab.
- **Lists that scroll:** put them in a ScrollContainer with `follow_focus = true` so the focused row is always visible.
- **Tabs:** LB/RB (L1/R1) switch tabs in settings; give them their own actions (`tab_prev`, `tab_next`) and set the TabContainer's `current_tab`.
- **Sliders:** left/right change the value when focused; step 5% (or 10%).
- **Back always goes back:** `ui_cancel` (B / Circle / Escape) closes the current menu, never quits the game.
- **Mouse and focus agree:** when the mouse enters a button, that button grabs focus, so only one thing is ever highlighted (`button.mouse_entered.connect(button.grab_focus)`).
- **Touch:** no focus outline when the last input was touch (an empty focus style while touch is active).

```gdscript
# ui/menu.gd: base for every menu (title, pause, settings...)
class_name Menu
extends Control
@export var first_button: Control
var _last_focus: Control

func _ready() -> void:
	get_viewport().gui_focus_changed.connect(_on_focus_changed)

func open() -> void:
	show()
	var target := _last_focus if is_instance_valid(_last_focus) else first_button
	target.grab_focus.call_deferred()

func _on_focus_changed(c: Control) -> void:
	if is_ancestor_of(c):
		_last_focus = c
```
**Test** (07 step 10): open every menu headless, press `ui_down` until it wraps, and check every button is reached and focus never lands on nothing.

---

## 5. Button prompts that follow the device

08 section 5 shows how to know the device in use (`Events.input_device_changed`). Prompts ("Press [A] to jump") then show the right picture:

| Godot button | Xbox | PlayStation | Nintendo-layout pad |
|---|---|---|---|
| `JOY_BUTTON_A` (bottom) | A | Cross | B |
| `JOY_BUTTON_B` (right) | B | Circle | A |
| `JOY_BUTTON_X` (left) | X | Square | Y |
| `JOY_BUTTON_Y` (top) | Y | Triangle | X |
| `JOY_BUTTON_LEFT_SHOULDER` / `JOY_BUTTON_RIGHT_SHOULDER` | LB / RB | L1 / R1 | L / R |
| `JOY_BUTTON_START` | Menu | Options | + |

- A prompt never has the button written into it. It asks the Input Map for the action's current event of that device (`InputMap.action_get_events(action)`), so a **remapped** button shows the new glyph.
- **Keyboard keys:** show the key the player sees on their own keyboard: `OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(event.physical_keycode))` (so WASD shows ZQSD on a French keyboard). That call prints an error when there is no screen, which fails the smoke test: only use it when `DisplayServer.get_name() != "headless"`, else fall back to `OS.get_keycode_string(event.physical_keycode)`.
- **Touch:** show the touch button's own icon, or the word "Tap". Never a keyboard key on a phone.
- **One `ActionPrompt` scene** (a TextureRect or a Label with an icon) with `@export var action: StringName`. It refreshes when the device changes and after a remap.
- **Glyph pictures:** a free pack whose licence allows commercial use, credited in CREDITS.md (08 section 5, 13 section 8). Never a console maker's logo.

---

## 6. Menus every game needs

| Menu | Must have | Notes |
|---|---|---|
| Title | "Press any button" (starts sound on Web), Continue (if a save exists), New game, Settings, Credits, Quit (not on Web, iOS or Android) | Version number in a corner (09 section 1). |
| Pause | Resume (first, focused), Settings, Restart level or checkpoint, Quit to title (with a confirm) | `get_tree().paused = true`; the pause menu has `process_mode = PROCESS_MODE_ALWAYS`. Opens itself when the window loses focus or a controller is unplugged. |
| Settings | tabs: Controls, Audio, Video, Accessibility, Language | Section 7. Changes apply at once; "Reset to default" per tab. |
| Credits | everyone and everything from CREDITS.md, scrolling, skippable | 10 section 4: Godot's licence text too. |
| Confirm | "Quit to title? Unsaved progress is lost." No / Yes, **No focused first** | Any action that loses progress or deletes a save. |
| Results / game over | what happened, one button to retry (focused), one to leave | Retry within 1 s; no shop or ad here (10 section 6). |

---

## 7. The settings list, and how each one works in Godot

What to offer is in 09 section 2 and 15. How to build each one:

| Setting | Control | In Godot | Saved in user://settings.cfg |
|---|---|---|---|
| Master, Music, SFX, UI volume | HSlider 0-100, step 5 | `AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(v / 100.0))`; at 0, `AudioServer.set_bus_mute(...)` (05 section 5) | `audio/music = 80` |
| Controls | one row per action, keyboard and pad columns, "Reset" | 08 section 5 (remapping) | `controls/jump = [...]` |
| Screen shake | slider 0-100% | multiplies the trauma added (04 section 4) | `video/shake = 100` |
| Flashes | on / reduced / off | 15 section 5 | `video/flashes = "on"` |
| Fullscreen | check button | `DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)` (or `WINDOW_MODE_WINDOWED`) | `video/fullscreen = true` |
| V-Sync (PC) | check button | `DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)` (or `VSYNC_DISABLED`) | `video/vsync = true` |
| Text size | 100% / 125% / 150% | section 9 | `ui/text_scale = 1.25` |
| HUD margin | slider 0-10% | section 2 | `ui/hud_margin = 5` |
| Language | option button with each language written in itself ("Français") | `TranslationServer.set_locale("fr")` (section 8) | `ui/locale = "fr"` |
| Vibration | check button | skip `Input.start_joy_vibration` when off | `input/vibration = true` |
| Hold or toggle, game speed, assists | | 15 | `access/...` |

- Every change applies **at once** and is saved when the menu closes. No "Apply" button except for screen mode, which asks "Keep this? (10 s)".
- Defaults: volumes 80%, shake 100%, flashes on, text 100%, the system language if we have it, else English.

---

## 8. Localization: text keys, CSV or PO, and `tr()`

All player-facing text lives in `text/strings.csv` (08 section 1), from the first menu on, even if the game ships in English only.
```
keys,en,fr,de
MENU_START,Start,Jouer,Start
HUD_COINS,{n} coins,{n} pièces,{n} Münzen
```
- Godot imports the CSV into one translation file per language. Add them once in Project Settings > Localization > Translations.
- **In code:** `tr("HUD_COINS").format({"n": coins})`. Named placeholders let each language move the number.
- **In scenes:** a Label or Button whose text is a key (`MENU_START`) is translated automatically.
- **Switch language:** `TranslationServer.set_locale("fr")`; translated nodes update by themselves.
- **CSV or PO?** CSV is simplest: one file, opens in a spreadsheet. Move to **PO** files (gettext) when a translator wants their own tools or a language needs real plurals (`tr_n()`).
- **Room to grow:** many languages need about 30-40% more space than English. Use containers that grow, never fixed widths. Godot's **pseudolocalization** setting (Project Settings > Internationalization, advanced settings on) makes every text longer and accented, to find cut-off text before a translator does.
- **Fonts** must have every letter of every planned language (10 section 3). Never build sentences from pieces ("You got" + item + "!"): word order changes.
- **Test:** every key in the CSV has an English text; every `tr("...")` key in the code exists in the CSV; no Label in a scene has plain English text that is not a key.

---

## 9. Theme and UI scaling

**One Theme resource** (`ui/theme.tres`), set for the whole project in Project Settings > GUI > Theme > Custom. It holds:
- the default font and font size;
- the looks (StyleBoxes) of Button for normal, hover, pressed, disabled and **focus**; Panel, slider, check button, tabs;
- **type variations** for the few special cases (`HeaderLabel`, `BigButton`, `HudNumber`): a node picks one with its `theme_type_variation`, instead of overriding colors by hand.

Pixel UI: use a StyleBoxTexture with its texture margins set (9-slice), so a small framed picture stretches into any button size without blurring the corners. HD UI: StyleBoxFlat (rounded corners, border, shadow) needs no pictures at all.

**Scaling:**
- **HD games:** stretch mode `canvas_items`, aspect `expand` (03 part 1). The UI is laid out for 1920x1080 and scales cleanly to any screen.
- **Pixel games:** stretch mode `viewport` makes the UI pixel-sharp at the base size, with a pixel font. Simplest and consistent; keep it unless text does not fit.
- **Layout with containers** (VBoxContainer, HBoxContainer, MarginContainer, GridContainer) and anchors, never fixed positions. Then other screen shapes and longer languages just work.
- **Text size setting:** keep the base sizes in one place and multiply them: `theme.default_font_size = int(BASE_FONT_SIZE * text_scale)`, plus the type variations' sizes. Pixel fonts: offer only whole multiples (100% and 200%) or a second, larger pixel font.

---

## Ready prompt (step 10, UI base part: one session before the step 10 prompt in 07)
```
Build it: step 10, UI base part, for {GAME}. Read 12 sections 2, 3, 4, 8 and 9, and 08 section 5.
- ui/theme.tres as the project theme: font {FONT} at {SIZE} px, Button styles incl. a 4 px focus outline, type variations HeaderLabel and HudNumber.
- The HUD inside a safe-margin container (12 section 2) with a HUD margin setting.
- A Menu base class (12 section 4): focus on open, focus restored on return, mouse hover grabs focus.
- An ActionPrompt scene that shows the right glyph for keyboard, Xbox, PlayStation or touch, and updates after a remap.
- Move every player-facing text to text/strings.csv with keys; English column filled.
- Tests: every menu button is reachable with ui_down/ui_up and never loses focus; every tr() key exists in the CSV; no scene Label holds plain text that is not a key.
Then step 10 (07) builds the settings tabs on top of this.
{FEEDBACK}
```
