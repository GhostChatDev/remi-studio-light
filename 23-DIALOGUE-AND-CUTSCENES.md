# 23. Dialogue and cutscenes: lines, choices, the dialogue system, cameras, voice, translation

For 2D and 3D games. The system here runs in `proof/relay-yard/` (Godot 4.7.2) and is tested by `tests/test_story.gd`. Copy it into your game. It has no 3D in it: only `yard_story.gd` knows the yard.

## 1. Writing a line

- **One box, one thought, at most 100 characters.** The test fails on line 101. It caught a French line of 101 characters the first time it ran.
- **At most 5 boxes** before the player can play again. Also a test.
- **People don't answer the question.** "You look cold." / "Cold is for people with nothing to do."
- **Start late, leave early.** Cut the hello and the goodbye. Nearly always cut the first line you wrote.
- **Cover the names.** If you can't tell who is speaking, rewrite both.
- **Three voices are made of:** sentence length, what they notice first, what they avoid saying.
- **Read it out loud.** If you run out of breath, so will the player.

| Weak | Better | Why |
|---|---|---|
| "Welcome, traveller! I am Odrun, keeper of this ancient yard." | "Mind the sweeper. Eleven winters, and it still tries to tidy me away." | A person with a problem, and the rule of the level |
| "I am very sad because my daughter left." | "She has a good anchor. She has always had a better anchor than me." | He talks about the anchor |
| "Please collect the key so the lamp can be lit." | "One night of light left in there. Just one." | The price, not the order |

## 2. Choices on screen

- 2-3 choices, each under 40 characters, in the player's voice. The system refuses more than 3.
- Never a choice where both answers do the same. If it only changes the next line, let it also set a flag someone remembers later.
- Give one choice that is about **kindness or curiosity**, not the job. In the proof game "You look cold." sets `kind`, and the final choice gets one more line because of it.
- The first press finishes the typing, the second goes on. A choice never takes an accidental press: it only opens once the line is complete.

## 3. The dialogue system

| File | What it does |
|---|---|
| `story/lamp_key.json` | The whole conversation: lines, choices, flags, quest lines, endings |
| `story/strings.csv` | Every text once per language: `keys,en,fr` |
| `scripts/dialogue_runner.gd` | Plays the file. No screen, so tests can run it. Also finds writing mistakes |
| `scripts/dialogue_box.gd` | The box: name, typed text, choices, for keyboard, controller and touch |
| `scripts/yard_story.gd` | Joins it to this game: who stands where, what sets a flag, which ending |

One line in the JSON:
```json
"key_2": { "speaker": "odrun", "text": "key_2", "next": "key_ask",
           "branch": [ { "if": ["kind"], "next": "key_kind" } ] }
```
- `text` is a key in the CSV, never the words. That is what makes translation free.
- `if` is a list of flags that must all be set. `"!kind"` means not set. `set` adds flags.
- `next: ""` ends the talk. `entry` and `endings` are lists: the first one whose `if` is met is used, so put the most special first.
- `quest` is the line on the HUD: the last one whose `if` is met.

**Joining it to a game: 4 things people get wrong**, each a test here:
1. **The world waits.** While people talk, `game.talking` holds the clock and the hazard. Nobody dies reading.
2. **The closing press is not a jump.** A and Space both close the box and jump, so the controls come back two physics steps later.
3. **Retry closes everything:** the box, the flags, the ending.
4. **The story is never a lock.** You can win without talking to anyone, and there is an ending for that.

**The writer's check.** `problems()` walks the file and says in plain words: a line that doesn't exist, a line nobody can reach, a missing text in any language, a text that is too long, too many choices. The test plants 4 mistakes and expects 4 reports. Measured here: 20 lines, 2 languages, 11 different conversations, all 3 endings reached, longest talk 5 boxes.

**Import setting.** Godot turns a CSV into translation files by default. `strings.csv.import` says `importer="keep"`, so the game reads the CSV itself. Checked in an exported pack: the JSON and the CSV are both inside.

**A bigger game** needs one JSON per scene or character and the flags in the save file. Above about 5,000 words, look at a ready-made dialogue add-on before growing this one, and check its licence (10).

## 4. Cutscenes

The rules in 06 section 7 stay: short, skippable, the player always knows when they can move again. For the camera:

| Shot | 3D: distance / field of view | Says |
|---|---|---|
| Wide | 12-25 m / 50 degrees | where we are, how small they are |
| Full | 4-6 m / 40 degrees | what they are doing |
| Medium | 2-2.5 m / 35 degrees | two people talking |
| Close | 0.8-1.2 m / 30 degrees | what they feel |
| Detail | 0.3-0.6 m / 25 degrees | look at this object |

- **One idea per shot,** 2-5 seconds. Wide first, close last. Save the only close-up for the line that matters.
- **Stay on one side** of the line between two speakers, or they seem to swap places.
- **Cut or move, not both.** A move needs a reason: follow someone, or reveal something. Ease in and out, at most about 1 m/s near a face.
- **Eyes sit about a third from the top.** Leave space in the direction someone is looking.
- Low camera = strong, high camera = small, level = equal. Use it once or twice, or it stops working.
- **2D:** the same shots are zoom 1.0 (wide), 1.3 (medium), 1.6 (close). Whole numbers only for pixel art.
- **Reduced motion on:** replace every camera move by a cut, no shake.
- **Skipping sets the end state:** doors open, people moved, flags set. Test it by skipping on the first frame.
- Hand the camera back by blending from the last shot to the player camera over 0.5-0.8 s, then unlock the controls.

**Shot list** (write this before any code):
```
SCENE: {name}   Player learns: {one thing}   Player feels: {one thing}
# | shot | who/what | move | seconds | line or sound
1 | wide | yard, lamp dark | still | 3 | wind
2 | detail | key turns in the gate | still | 1.5 | click
3 | wide | light runs down the wall | rise 1 m | 4 | low hum grows
SKIP ENDS WITH: lamp on, state WON, controls off, retry works
```

## 5. Voice

Voice is optional and expensive. Cheaper steps, in order: silence with good sound, a short **text blip** per character (one pitch each), a few **grunts and breaths**, then full voice.
- Record only when the text is final. A changed line means a new session.
- About 1,000 words is 7-8 minutes of finished voice.
- File name = text key: `key_2.ogg`. Then the code needs no list.
- Real actors: a written agreement that says what the voice may be used for. AI voices: say so where the store asks (09), and never imitate a real person (10).
- Subtitles stay on by default, with the speaker's name (15).

## 6. Translation

- Give translators the **speaker, the mood and the length limit** next to each line, not only the text.
- Leave room: French and German run about 20-35% longer than English. The 100-character limit counts for every language.
- Never glue sentences from pieces ("You found " + item): word order changes between languages.
- Check the font has every letter you need, and test the longest language on the smallest phone.
- A machine translation is a draft. **The French in the proof game is a draft: a native speaker has not checked it.**

## Ready prompt (when people start to talk)

```
Build it: the dialogue for {SCENE} in {GAME}.
Read 22, 23 and WORLD.md. Copy dialogue_runner.gd, dialogue_box.gd and the test from proof/relay-yard in the studio repo; do not write a new system.
1. Show me the conversation as plain text first: every line, every choice, what each choice sets, every ending. Wait for my yes.
2. Then put it in the JSON and the CSV ({LANGUAGES}).
3. Tests: no writing mistakes, every path ends, every ending is reached, the world waits while people talk, the closing press is not a jump, retry clears everything. Plant one mistake and show the test catches it.
4. Report the number of lines, paths and endings, and what you could not check (how it reads, how it looks).
```
