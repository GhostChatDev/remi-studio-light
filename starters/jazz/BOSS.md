# From a sentence to a finished boss

This game is one finished boss on the beat. A new one is this one, changed. Go step by step; after each, `godot --headless -s tools/studio.gd -- check`.

## 0. The sentence, as a card
Turn the person's sentence into this card, in their words where they gave them. Fill the gaps yourself and show the card; ask only what you cannot guess.

| | |
|---|---|
| Name, and what it is | original: no name, look or music of a known game |
| Feeling | one line |
| Speed of the music | beats a minute: 100, 120 or 144 (3600 divided by it must be whole) |
| Three attacks | what warns (a shape that reads in black alone), what answers it (guard or jump) |
| Three parts | how each is harder: shorter warning, more blows in a bar, new mixes |
| Two scenes | 2 to 4 short lines before, 1 to 2 after |

## 1. Rules of play (before any new art)
- `game/chart.json`: `bpm`; per part `from` (health left), `warn` (beats of warning) and four `bars`, each a list of `[beat, attack]`. 1 is the first beat, 2.5 the half after the second. Never warn under 1 beat.
- `game/boss.gd`: `MOVES` (box, damage, how long, `guard`, `runs` for a wave), `HP`, `OPEN`, the walk. Heard names are `blow`, `stomp`, `sweep`; if you rename one, change `tests/bot.gd` and `tests/test_cheats.gd` with it.
- One shape per warning, in `game/boss_moves.gd`: tall, wide, leaning. Two that look alike in black are one too many. What a blow looks like where it hurts: `_effects`, at the bottom of `boss.gd`.
- Its name: `tells()` and `says_end()` in `game/arena.gd`. The game's title: `config/name` in `project.godot`, `export_presets.cfg`, `AGENTS.md`.
- The place behind: `game/place.gd` (its first lines say how to bake). Weather or light it needs is drawn there or in `arena.gd`, gray and simple until art.
- The look: `game/boss_body.gd` (colours and parts). After a change bake: `godot --headless -s kit/draw/tools/draw.gd -- body=game/boss_body.gd out=art/boss clips=idle,walk_f,blow,stomp,sweep,recoil,dizzy,ko`.
- Warnings and swings have the kit's own sounds; what is special about it is heard in the music.
- To look at the three shapes, take a screenshot of each in the running game and compare them filled black.

## 2. Music
`game/tune.txt` at the chart's `bpm`: three strengths that come in with the parts (`layer ... from=`), a clap on 2 and 4 that the player counts by, the same number of bars
as `beats.json`, and keep `sting won`. How notes are written: `kit/sound/snd_song.gd`, the `layer` lines: `kit/sound/tools/snd_score.gd`. Build it (AGENTS.md, Tune).
A new speed also goes into `beats.json`: `bpm`, and per beat `ms = i * 60000 / bpm`, counting from 0. `check rules` says when a blow misses the heard beat.

## 3. Scenes
`game/story/talks.txt` (`== before`, `== after`), names in `words.json`, the faces in `people.json`.

## 4. Is it fair? Numbers, not opinion
`node tools/godot/cli.mjs test playtest times=100 skill=all` (about 10 minutes: let it run in the background): a usual test player wins 30 to 70 of 100, a good one nearly all.
The boss as it comes gives a new one 0: EASY in the menu halves the harm. To make it gentler for all, lower `damage` in `MOVES`, only if the person wants that.
The report's own line about "a road" is not for a boss. `check` proves that standing still, mashing, ducking and circling never win. Show the numbers before and after every
change of difficulty.

## 5. The person plays it, before any art
On their device, sound on. Ask one thing: does the parry feel on the beat, early or late? Change, ask again. A person's hands decide, the test player only helps.

## 6. Art, only after their yes
One sheet first (front, side, back, listed colours, one canvas, feet on one baseline), then per attack its start, active and rest frames at 60 a second, from the same numbers as
`MOVES`. Draw and film each move (`node tools/godot/cli.mjs look move <name>`), LOOK, mend, film again. 36 §4-5, 40 §1-4.

## 7. Done
`check` green, the playtest numbers in their range, one full fight watched as a film, the scenes read once on a phone-sized screen, and a short list of what you did not check.
