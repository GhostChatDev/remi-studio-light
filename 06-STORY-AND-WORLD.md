# Story and world

In games, story serves play. Players came to play: the story gives them a reason, a place to care about, and a feeling at the end. Keep it short, show more than you tell, and let the player do the important parts.

This chapter is the short version, enough for a small game. For a game where story matters, go on to [22-STORY-BIBLE-AND-QUESTS.md](22-STORY-BIBLE-AND-QUESTS.md) (theme, arcs, quests, a filled-in example) and [23-DIALOGUE-AND-CUTSCENES.md](23-DIALOGUE-AND-CUTSCENES.md) (lines, choices, code, cameras).

---

## 1. Story shapes that fit games

### Three acts (most games)
| Act | Share of the game | What happens | In a game |
|---|---|---|---|
| 1. Setup | 20-25% | Who, where, what is wrong. A call to act. | Tutorial area, first boss, the hero leaves home |
| 2. Struggle | 50% | Things get harder. A midpoint twist (the goal changes or the truth comes out). A low point. | Middle worlds, new abilities, a betrayal or a loss |
| 3. Resolution | 25% | The final push, the climax, the new normal. | Last world, final boss, ending scene |

### Hero's journey, light (adventures, metroidvanias)
Pick only the beats you need:
1. **Normal world** (a calm start, 1-3 minutes of play).
2. **Call** (something breaks: the storm, the theft, the monster).
3. **Crossing** (leaving the safe place: the first real level).
4. **Tests, friends, enemies** (most of the game).
5. **The big ordeal** (midpoint or late boss: the hero almost loses).
6. **Reward** (a new power, a truth).
7. **Return changed** (the hero fixes the flaw; the home is different).

### Kishotenketsu (cozy, puzzle and quiet games)
Four parts, no big conflict needed:
1. **Ki:** introduce (a girl and her garden).
2. **Sho:** develop (the garden grows, she meets the neighbors).
3. **Ten:** twist (a surprising turn: the garden is on a giant's back).
4. **Ketsu:** bring together (everything makes new sense).

It also works for **level design**: introduce a mechanic, develop it, twist it, combine it. Great for puzzle games.

### Environmental storytelling (any game, best for mood)
The world tells the story: a broken bridge with a lost shoe, a child's drawing on a bunker wall, a throne room full of dust. Players connect the dots and remember it more than any text.
- Every area answers: **what happened here?** Put 3-5 clues per area.
- Show change over time: the town gets brighter as you fix things.
- Let optional notes or objects add depth for players who look. The main path never needs them.

---

## 2. Characters

Every important character has:
- **A want** (outside goal): "deliver every letter", "find my brother", "win the race".
- **A need** (inside lesson): "learn to accept help".
- **A flaw** that blocks the need: "too proud to ask".
- **A look you can draw in one shape**: round = friendly, square = sturdy, triangle = dangerous or sharp.
- **A verb**: what they do in gameplay. The hero's verbs ARE their personality (a glider is free-spirited; a heavy brawler is stubborn).

**The villain or obstacle** wants something understandable. The best ones are a mirror of the hero (what the hero could become).

**Side characters:** 1 trait + 1 quirk each, and a small arc if they appear more than twice. Keep the cast small: 3-6 named characters in a small game.

**Character sheet (one per character, in the world bible):**
```
Name:            (original, see section 9)
Role:            hero / helper / rival / villain / shopkeeper
Want / Need:
Flaw:
Shape and colors: (from the style lock)
Voice in 3 words: (e.g. "dry, kind, tired")
Sample line:
Gameplay role:   (what they give or block)
Arc in 1 line:
```

## 3. Tone
Pick one tone and keep it. Write it in the brief as 3 words ("cozy, windy, brave"; "grim, lonely, beautiful"; "loud, silly, heroic").
- **Light games** can have one sad moment. It hits harder because it is rare.
- **Dark games** need small moments of warmth, or players go numb.
- Jokes fit the world: no modern internet slang in a fantasy world (unless that is the joke).

---

## 4. World bible (template)

Saved as `WORLD.md` in the game's repo (step 0 or when story starts). Ghost Code reads it before writing names, dialogue or level themes.

```
# WORLD: {game title}

## The world in 3 sentences
## Tone (3 words) and rating target (everyone / teen)
## Rules of this world
- What is possible (magic? technology? talking animals?)
- What is never possible (so the story does not cheat)
## Places (one line each, with a color and a feeling)
- {Area 1}: {what it is}, {main color}, {feeling}, {what happened here}
## Factions / groups (if any): who, what they want
## History: 3-5 events in order that shaped the present
## Characters: (character sheets, section 2)
## Words of this world: made-up words and what they mean (keep the list short)
## Story beats: (the shape from section 1, one line per beat, with the level it happens in)
## Things we never do: (gore, real-world politics, mocking real groups...)
```

---

## 5. Dialogue rules
- **Short.** At most 2 lines per text box, about 80-100 characters per box, at most 3-4 boxes in a row before the player can play again.
- **Skippable.** Hold a button to skip a scene; press to finish a line instantly.
- **Character in every line.** A shopkeeper who is grumpy says "Buying or leaving?" not "Welcome to my shop."
- **No "As you know, Bob."** Characters never tell each other what both already know.
- **Show it in play** instead: the player learns the bridge is out by reaching it, not by reading about it.
- **Choices**, if any: 2-3 options, each short, and the difference is about **who you are** (kind, funny, cold), not a trap. If a choice changes the story, show the result soon (within 5 minutes) so players feel it.
- **Text speed:** about 40-60 characters per second, with a setting (slow, normal, instant).
- **All text in one file** (a CSV or JSON table with ids). Easy to fix, easy to translate later. Godot's `TranslationServer` and `tr()` work from CSV files.
- **Readability:** font at least about 24 px at 1080p (bigger on phones), high contrast, a solid box behind text.

## 6. Story with no words (horror, mood, short games)
- **Show the goal with the world:** a light in the distance, a tower on the horizon, a path that pulls the eye.
- **Characters act, not talk:** a hand reaching out, a door slammed, a monster eating the hero's lantern.
- **Sound tells the danger:** you hear the monster before you see it.
- **Light guides:** warm light = safe, cold or flickering = danger, darkness = unknown.
- **Repetition with change:** the same place visited three times, each time worse (or better).
- **Endings that show change:** the first and last screen mirror each other.
- Test: play with the sound off and without any text. Can a friend explain what happened?

---

## 7. Cutscenes inside Godot

Short, in-engine scenes (no video files). They match the game's art and cost little space.

**Rules:** under 20-30 seconds each in action games (1-2 minutes at most for key story moments); always skippable; the player is never left unsure if they can move again.

**How (in Godot):**
- One `Cutscene` scene per scene, with an **AnimationPlayer** that drives everything on one timeline: character positions, animation names, camera moves, dialogue lines (a "call method" track that shows a line), sound cues and a letterbox.
- **Lock input** at the start (a `cutscene_running` flag the player script checks) and give control back on the animation's end signal. Skip button: jump the AnimationPlayer to the end (`seek(length, true)`) so the end state is still set.
- **Camera moves:** a separate `Camera2D` for the cutscene (make it current), or animate the main camera's `offset` and `zoom`. Slow pans (2-4 s), eased (`EASE_IN_OUT`). A zoom of 1.1-1.3x for close-ups (whole numbers only for pixel art).
- **Letterbox:** two black `ColorRect` bars on a `CanvasLayer`, sliding in from top and bottom to about 10-12% of screen height each over 0.4 s. They tell the player "watch now".
- **Timing:** hold important poses 0.5-1.0 s; a line of dialogue on screen at least 1.5 s + 0.05 s per character.
- **Save before a cutscene** before a boss, so a retry never forces the scene again (or it auto-skips on retry).

---

## 8. Pacing per level

Think of each level like a song: verse, chorus, bridge.
1. **Intro (safe):** show the new idea with no danger (10-20% of the level).
2. **Develop:** use it with a small danger.
3. **Twist:** combine it with something known, or flip it.
4. **Climax:** the hardest part (a gauntlet, a chase, a mini-boss).
5. **Rest and reward:** a calm moment, a pickup, a view. Then the exit.

Across the whole game, alternate tension and rest: hard level, then a calmer or shorter one. A boss after every 3-5 levels. One "wow" set piece per world.

---

## 9. Naming things originally

Names must be **ours**. Never a name from another game, show, book or brand. Never a real person.

**How to make good names:**
- **Compound words:** a clear meaning in two parts: "Updraft Post", "Gloomwharf", "Cinderreach".
- **Describe the job:** "the Weathervane" (a machine that controls the storm).
- **Sound fits the shape:** soft sounds (m, l, o) for friendly characters ("Momo", "Lull"); hard sounds (k, z, x, g) for dangerous ones ("Krag", "Zixa").
- **Short:** heroes 1-2 syllables are easy to remember (Pell, Juno, Rook).
- **Made-up languages:** pick 6-10 sound pieces and combine them ("vel", "tor", "ash", "in": Veltor, Ashin). Keep the set the same for one culture.

**Check every name before using it:**
1. Search the name with "game" and with "trademark" on the web. If a known game, character or brand uses it, pick another.
2. Check the game's title in the Steam store, Google Play and the App Store search. A title close to a famous one gets flagged or confuses buyers.
3. No real place names used in a mocking way, no real company names on in-game shops or products.
4. Write the final names in WORLD.md under "Words of this world".
