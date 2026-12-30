# Game brief (template)

Copy this file, fill it in, and paste it with the step 0 prompt. Ghost Code saves the final version as `GAME-BRIEF.md` in the game's repo and reads it at the start of every step.

Short answers are fine. If you don't know, write "help me pick" and Ghost Code will give you 2 or 3 choices.

---

## 1. Basics
- **Title (working):**
- **One-line pitch** (one sentence, a 12-year-old gets it):
  _Example: "A paper-kite mail carrier rides the wind to deliver letters across a storm-swept cliff town."_
- **Genre** (pick 1, maybe a second flavor, from 02-GENRES.md):
- **Art style** (pick 1 from 03-ART-STYLES.md):
- **Camera:** side view / top-down / fixed screen (a behind-the-player camera: write it in 1b)
- **Mood in 3 words** (for example "cozy, windy, brave"):

## 1b. Rules, look and units (optional)
Skip this whole section for a normal 2D game: if the Art style or Camera in section 1 does not ask for live 3D models, no 1b answers means 2D, tiles, flat art. Nothing else in the brief changes. A word like "3D" in the pitch, the story or the references (a feeling, like "the jump of a 3D platformer") does not count and never changes the rules. Sprites baked from 3D models are flat pictures in the game, so they count as 2D art. Only when the Art style or Camera asks for live 3D models (a 3D style, a 3D or orbit camera) and Rules is empty, rule 2 below applies: ask first. The same goes when 1b itself asks for live 3D (Look `3D models seen by a fixed camera` or `3D models with a free camera`, or Camera `behind the player (orbit)`) and Rules is empty.

The **rules** are how the player moves and what counts as a hit. The **look** is only how it is drawn. They are separate answers. Art never changes the rules: a game drawn with 3D models can still play on a flat grid.

- **Rules** (pick 1):
  - `2D tiles`: flat movement in pixels or tiles, the usual 2D physics.
  - `Grid board`: the game lives on grid cells and moves in code. A 3D view only shows the result (like the arena bomber, recipe 06 in 18).
  - `3D space`: real height and depth change play (ramps, jumping on things at different heights, a camera that can be blocked by walls).
- **Look** (pick 1): `flat 2D art` / `sprites baked from 3D models` / `3D models seen by a fixed camera` / `3D models with a free camera`.
- **Camera:** side / top-down / fixed 3D angle / behind the player (orbit).
- **Units:** `tiles` (2D tiles), `cells` (grid board) or `metres` (3D space). Say the one number you know, for example "player is 1.8 m tall" or "cell is 1 tile".
- **Do height and depth change how you play?** yes / no. Jumping onto things at different heights, or a wall hiding the hero, means yes. Only the camera angle looking 3D means no.
- **If I leave a line empty:** Ghost Code fills it one line at a time and says so in one line. Writing "help me pick" counts as empty for that line and is never read as live 3D by itself: Ghost Code gives you 2 or 3 choices for it. Live 3D written on another line still asks the question: "help me pick" in Rules, with live 3D asked for anywhere else in the brief, asks the one question instead of giving choices. Ghost Code states each default it chose in one line per field. Rules empty and the Art style and Camera do not ask for live 3D models: `2D tiles` (if they do, or the 1b Look or Camera does, ask the rule 2 question instead). Units empty: the unit that matches Rules (`tiles`, `cells` or `metres`). Look empty: use the art style from section 1. Camera empty: use the camera from section 1. Camera empty in 1b and in section 1: `2D tiles` uses the camera the genre in 02 names; `Grid board` uses `fixed 3D angle` (a tilted fixed view of the board, as the arena example in 01 does; for a flat view write `top-down` in section 1 or here); `3D space` uses `behind the player (orbit)`. The Rules pick it, never the Look. Say it in one line.

How Ghost Code reads this section:
1. Rules decide the movement, hits and units. Look decides only the art steps. Camera follows the rules.
2. The Art style or Camera in section 1 asks for live 3D models (for example "3D style") and "Rules" is empty: ask ONE question, "Do height and depth change how you play?" The same question when Look or Camera written in 1b asks for live 3D and Rules is empty. Never guess the rules from the art. What the answer gives: **yes** = `3D space` (metres). **No** = `Grid board` (cells) if the brief says the game is played on a grid of cells (like the arena bomber), otherwise `2D tiles` (tiles). Say the result in one line so the person can correct it.
3. The brief contradicts itself (for example `2D tiles` with `metres`, or `Grid board` with an orbit camera that moves freely): point out the two lines and ask which one is right. Do not pick silently.
   - `Grid board` with "Do height and depth change how you play?" answered yes is also a contradiction: a board has no real height. Point out both lines and ask which is right. Until the person answers, the board keeps its grid rules: no gravity, no free 3D movement. Each time the brief still has both lines, ask again; never reuse an old guess.
   - The Camera in section 1 and the Camera in 1b are opposites: point out both and ask. The opposites are `side view` against `top-down`, `fixed 3D angle` or `behind the player (orbit)`; `top-down` against `behind the player (orbit)`; and `fixed screen` against `behind the player (orbit)`. The written 1b Camera is never dropped silently. If Rules is empty too, ask the camera mismatch and the height-and-depth question together in one message.
   - Not a contradiction: section 1 is the rough word and 1b is the exact one. `top-down` or `fixed screen` in section 1 with `fixed 3D angle` in 1b is fine (a fixed 3D view is a tilted top-down or fixed screen). `fixed screen` with `side` or `top-down` is fine. Section 1 empty or "help me pick" never conflicts. For a behind-the-player camera, write it in 1b and leave section 1 Camera empty.

Four examples (use them to check you filled it in right). The first two leave Rules empty and still get a clear answer, with no question. The last two fill in Rules.

| Brief says | Rules | Look | Camera | Units |
|---|---|---|---|---|
| Side-scrolling platformer, nothing in 1b (an old brief). Its references may say "like a 3D platformer": that is a feeling, so no question | 2D tiles (default) | flat 2D art | side | tiles |
| Top-down game, Rules empty, Art style "characters baked from 3D models into sprites": flat pictures, so no question | 2D tiles (default) | sprites baked from 3D models | top-down | tiles |
| Arena bomber on a grid, toy 3D models, fixed camera. Rules: Grid board | Grid board | 3D models seen by a fixed camera | fixed 3D angle | cells |
| Explorer who climbs a ramp, a wall can hide the hero. Rules: 3D space | 3D space | 3D models with a free camera | behind the player (orbit) | metres |

Not in the table: Art style "3D style" and Rules empty. Ghost Code asks the one question from rule 2 and waits.

## 2. Story seed (06-STORY-AND-WORLD.md)
- **Who is the hero?** (name, what they want, one flaw):
- **What is wrong in the world?**
- **Who or what stands in the way?**
- **How does it end, in one line?**
- **How much story?** none / a little (intro + ending) / a lot (dialogue, cutscenes)

## 3. Core loop
- **30-second loop** (what you do again and again, as verbs): _"run, jump, dodge, grab"_
- **5-minute loop** (one level, one run, one day): _"finish a level, find the hidden stamp"_
- **1-hour loop** (what keeps you coming back): _"unlock a new district and a new kite part"_
- **The loop in one sentence:**

## 4. Player verbs (at most 3 at the start, at most 6 by the end)
| Verb | What it does | Button (keyboard / controller / touch) |
|---|---|---|
| Move | | A/D or arrows / left stick or d-pad / left half of screen |
| Jump | | Space / A (Cross) / right button |
| | | |

## 5. Controls per device
- **Keyboard + mouse:**
- **Controller** (Xbox / PlayStation / Switch Pro / Steam Deck):
- **Touch** (phone, which way you hold it: landscape or portrait):
- **Can it be played with one hand on a phone?** yes / no

## 6. Win, lose, progress
- **How do you win a level?**
- **How do you lose?** (and what you lose: never more than 30-60 seconds of play)
- **What do you unlock or collect?**
- **How does it get harder?** (one new thing at a time)

## 7. Size and platforms
- **Scope:** small (1 world, 30-90 min, 3-6 months) / medium (3 worlds, 3-8 hours, 9-18 months)
- **Target length of one session:** (phones: 3-10 min; PC: 20-60 min)
- **Platforms:** Steam (Win/Mac/Linux, Steam Deck) / Android / iOS / Web
- **Languages at launch:** (English first; add others later)

## 8. Money (fair only, see 10-ORIGINALITY-AND-SAFETY.md)
- **Model:** paid once (premium) / free demo + full unlock / free with cosmetics / free with ads (phones only)
- **Price idea:**
- **What can never be bought:** power, wins, random paid boxes. Write it here so it stays true.

## 9. References as feelings, not copies
Describe what you love about games you know, as a feeling. Never "make it like X".
- _"The jump feels tight and fair, like the best precision platformers: I always know it was my fault."_
- _"The town feels quiet and safe between dangerous levels."_
- Feeling 1:
- Feeling 2:
- Feeling 3:
- Reference pictures (screenshots you love, for look and mechanics only): list each one with one line: what you like in it (the light, the camera, the chunky sprites, the combo counter...). Ghost Code reads them for the feeling and builds our own art from the style lock sheet (03), never a copy.

## 10. Must not
- Things you do NOT want (gore, timers, grinding, ads in the middle of play, text walls...):

## 11. Later (not now)
- Good ideas parked for after launch:

---

# Filled example: "Updraft Post" (an original game)

## 1. Basics
- **Title:** Updraft Post
- **One-line pitch:** A paper-kite mail carrier rides the wind to deliver letters across a storm-swept cliff town.
- **Genre:** precision platformer, with a light puzzle-platformer flavor (wind currents you can turn on and off).
- **Art style:** 16-bit pixel art, 320x180 base, warm sunset palette of 24 colors.
- **Camera:** side view, one screen per room (like rooms in a building), smooth slide between rooms.
- **Mood:** cozy, windy, brave.

## 1b. Rules, look and units
- Not filled in: this is a normal 2D game, so it is 2D tiles, flat 2D art, side camera, tiles.

## 2. Story seed
- **Hero:** Pell, a young paper-kite courier. Wants to prove the old post office still matters. Flaw: refuses help, tries to carry every letter alone.
- **Wrong in the world:** a storm called the Long Gust has blown the town's letters into the cliffs. People stopped talking to each other.
- **In the way:** the wind itself, broken bridges, angry gulls, and the Weathervane, a rusty machine that keeps the storm going.
- **Ending:** Pell lets the townsfolk help, and together they turn the Weathervane around. The town writes back.
- **How much story:** a little. Each letter delivered shows a 2-line note from the person. No cutscene longer than 20 seconds.

## 3. Core loop
- **30 seconds:** run, jump, glide on wind, grab a letter, dodge a gust.
- **5 minutes:** clear one street (8-12 rooms), deliver its letters, find the hidden stamp.
- **1 hour:** finish a district (5 streets), unlock a new kite part (longer glide, a dash), see the town come back to life.
- **One sentence:** Ride the wind through tricky rooms to deliver every letter.

## 4. Player verbs
| Verb | What it does | Keyboard / controller / touch |
|---|---|---|
| Move | Run left and right | A/D, arrows / left stick, d-pad / left thumb zone |
| Jump | Variable-height jump | Space / A (Cross) / right button 1 |
| Glide | Hold in the air: fall slow, ride wind | Hold Space / hold A / hold right button 1 |
| Dash (unlocked in district 2) | Short burst in 8 directions | Shift / X (Square) / right button 2 |

## 5. Controls per device
- **Keyboard:** as above, Esc to pause. Keys can be remapped.
- **Controller:** Xbox, PlayStation, Switch Pro and Steam Deck. Button pictures match the pad.
- **Touch:** landscape. Left thumb: a floating stick on the left 40% of the screen. Right thumb: two big buttons (jump/glide, dash), 96 px, at the bottom right.
- **One hand on a phone:** no.

## 6. Win, lose, progress
- **Win a room:** reach the exit. **Win a street:** deliver all its letters.
- **Lose:** touching spikes, storm clouds or falling off. Back to the start of the room at once (0.4 s). Never lose more than one room.
- **Collect:** letters (needed), stamps (hidden, optional, unlock postcards of the town).
- **Harder:** each street adds one new idea (wind fans, then moving clouds, then gulls, then fans you switch).

## 7. Size and platforms
- **Scope:** small. 1 town, 4 districts, about 2 hours.
- **Session:** phone 5 min (one street), PC 30 min.
- **Platforms:** Steam (Win/Mac/Linux, Steam Deck Verified as the goal), Android, iOS, Web demo (first district).
- **Languages:** English at launch, text kept in one file so others can be added.

## 8. Money
- **Model:** paid once. Steam USD 9.99, phones USD 4.99 with the first district free and one in-app purchase to unlock the rest.
- **Never bought:** no power, no skipping rooms for money, no random boxes. An "assist mode" (slower game, extra glide) is free for everyone.

## 9. References as feelings
- The jump is tight and fair: every death is my fault, and I am back in less than a second.
- Wind feels alive: you see it (leaves, lines) before you feel it.
- The town is quiet and warm between hard streets, like coming home.

## 10. Must not
- No timers in normal play. No gore. No ads. No long text.

## 11. Later
- Speedrun mode with a timer, a level editor, a co-op second kite.
