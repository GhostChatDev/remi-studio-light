# 31. 3D game recipes: four complete plans

The 3D partner of 18. Each recipe is an original idea to rename and change freely. All of them start from code that is already tested in `proof/relay-yard/`: movement and camera (21), dialogue and quests (23), the art kit (25, 26, 28), title, settings, saves and sounds. That is why their first version is small enough to finish. A 3D fighter, a sword adventure and online co-op are in 42: they start from `proof/arcade`.

How to read "Small first version": build this, let people play it, and only then make more.

---

## Recipe 3D-1. Lamps along the coast (small 3D adventure)
![Relay Yard, the light was sent on](design/proof/relay-yard-03-ending-sent.webp)

- **Genre:** 1 in 29. **Style:** 11 in 25, or 1 for old phones. **Story level:** 2 (22).
- **The feeling:** "I carry one small light through a big evening, and someone is waiting for it."
- **Our example:** *The Last Relay*. The walker from the proof game brings light from the hills to the sea, one yard and one keeper at a time.

**What makes it special**
1. **Light is the only thing you carry.** It opens gates, warms people, scares nothing and runs low.
2. **Each keeper asks the same question differently:** keep it or pass it on? Twins who disagree. A child who doesn't know it's ending. A keeper who lies.
3. **The map remembers.** From the last hill you look back and see which yards are lit. That is the score, and there is no number.
4. **The fox** finds what the walker misses. It never talks.

**Numbers:** run 5 m/s, jump 1.2 m; a yard is 12-30 m wide and takes 5-8 minutes; 1 keeper, 1 machine and 1 choice per yard; light for 3 uses between two yards; no fighting, no death: a hit puts you back at the gate.

**Art and sound:** one colour script line per yard (24), evening gets later in each one. One new instrument joins the music in each yard you light.

**Small first version:** 3 yards, 3 keepers, 1 ending scene with 8 versions (2 x 2 x 2 lamps). 25-35 minutes.

**Build order:** 0 brief and bible (22) · 1 copy the proof game · 2-3 carrying light: 3 uses, refill · 4 second machine: a crane that lifts whatever stands under it · 5 yard 2 as gray boxes · 6 playtest · 7-9 dress, animate, sounds · 11 save the lamps · 12 yard 3, the last hill.

**Mistakes:** more yards instead of better keepers; a "right" choice; making the player manage the light instead of feel it.

---

## Recipe 3D-2. Clockwork roofs (3D platformer)

- **Genre:** 2 in 29. **Style:** 2 or 10 in 25. **Story level:** 1.
- **The feeling:** "The whole town is one machine, and I know its rhythm."
- **Our example:** *Tick Alley*. Bodkin, a small key-winder, climbs a town whose roofs move every 4 seconds.

**What makes it special**
1. **One beat for everything.** Platforms, bridges and enemies move on the same 4 second beat, and the music plays it.
2. **Winding:** hold the button on a keyhole and its machine runs **backwards** for 8 seconds.
3. **No killing.** Wind an enemy and it walks home.

**Numbers:** run 6 m/s, jump 1.8 m in 0.42 s, second jump 1.2 m; jump forgiveness 0.12 s, early press 0.12 s; round shadow under the hero always; safe gap 3.5 m; falling costs 1 s; 20 cogs per level, 12 open the next.

**Small first version:** 1 street, 6 levels of 2-3 minutes, 3 machines, 1 chase over the roofs.

**Build order:** 1-2 copy movement, add the second jump and forgiveness, with tests · 3 winding · 4 one enemy, one moving bridge, all on one clock · 5-6 two gray levels, playtest · 7 style lock · 12 four more levels.

**Mistakes:** platforms on different beats; a camera that turns during a jump; coins that are only there to be many.

---

## Recipe 3D-3. The quiet floor (3D horror in rooms)

- **Genre:** 5 with 4 in 29. **Style:** 4 or 12 in 25. **Story level:** 1-2.
- **The feeling:** "It can't see me. It can hear me."
- **Our example:** *Low Tide House*. A night porter closes 9 doors in a hotel that fills with water. Something walks upstairs.

**What makes it special**
1. **Sound is the danger.** Running reaches 10 m, walking 4 m, crouching 1 m. The floor tells you: carpet halves it, water doubles it.
2. **You hear it first.** Its steps have a place (30). The player learns the house with their ears.
3. **The water rises** after each door: a new way opens, a quiet way is lost.

**Numbers:** walk 2.2, run 4.5, it walks 2.0 and hunts at 4.2 m/s; it searches a noise for 12 s; torch 8 m; night 25 minutes; caught = back to the last closed door, with the house as it was.

**Small first version:** 1 floor, 9 rooms, 1 creature, 2 endings, 25 minutes.

**Build order:** 1-2 first person or 2 m camera arm · 3 noise as a circle, tested with numbers · 4 the creature: listen, walk, search, hunt (`NavigationAgent3D`: start from `war_foe.gd` in `proof/arcade/games/warden`, see 34 section 6; hearing is new, so prove that in a test room) · 5-6 four rooms, playtest with sound on · 9 sound is half the game: do it early.

**Mistakes:** showing it in the first 5 minutes; loud surprises instead of fear; no option to switch off dots, shaking and flashes. Say in the store what kind of fear it is (09).

---

## Recipe 3D-4. Harbour on a tray (toy builder)

- **Genre:** 9 in 29. **Rules:** `Grid board`, cells of 1 m. **Style:** 5 in 25. **Story level:** 0-1.
- **The feeling:** "A tiny place that lives because I put it there."
- **Our example:** *Saltbox*. You lay houses, piers and lamps on a tray. Small people move in and complain nicely.

**What makes it special**
1. **Neighbours change things.** A smokehouse next to a pier makes a market. 12 pieces, 30 pairs to find.
2. **No money.** Each evening the people ask for one thing. Fulfil 5 and the tray grows by a row.
3. **Look closer:** zoom in and follow one person home.

**Numbers:** tray 8 x 8 cells, grows to 14 x 14; day 90 s; undo without limit; camera 45 degrees, turns in steps of 90; at most 60 people on phones.

**Small first version:** 12 pieces, 30 pairs, 15 wishes, 40 minutes until everything is found, then free building.

**Build order:** 1 the board in code, tested without a picture · 3 lay, turn, undo · 4 pairs as a table · 5 wishes · 7 pieces from code (26) · 8 people on rails between doors · 11 save the board · 14 joined meshes for speed.

**Mistakes:** a tutorial with windows; pieces that differ only in colour; growing the tray before the small one is fun.

---

## Ready prompt (step 0, any 3D recipe)

```
Build it: step 0 for a new game, {GAME}, in {REPO}.
Start from recipe 3D-{NUMBER} in 31. My changes: {2-3 LINES}.
1. Turn it into a full brief (01). Rules: {3D space / Grid board}. Scope = the recipe's small first version, nothing more.
2. Write the story bible at the recipe's story level (22). Our own names, each one searched (10).
3. List what we copy from proof/relay-yard, and what is new and unproven. The riskiest new part gets its own test room first.
4. Write GAME-BRIEF.md, WORLD.md, BUILD-LOG.md. No code in this step.
```
