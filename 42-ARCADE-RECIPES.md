# 42. Arcade recipes: eight games that start from the kits

The partner of 18 (2D plans) and 31 (3D plans). The difference: here the hard part already runs. Each recipe starts from a kit and a game in `proof/arcade`, so step 2 isn't "make a jump", it's "make it **your** jump".

**Your idea leads.** Take the rules, never the people, places, names, jokes or pictures of our games. Every name below is an example, not searched (10).

| Recipe | Chapters | Kits to copy (`proof/arcade/kit/`) | Look at | Hardness |
|---|---|---|---|---|
| A1 3D fighter | 32, 33, 34; online 35 | fight, rig, sound, test; online net | `games/arena` | hard |
| A2 2D fighter | 32, 34, 40; online 35 | fight, rig, sprite, sound, test; online net | `games/street` | hard |
| A3 Run-and-gun | 36, 37, 40 | action, sprite, rig, sound, test | `games/rungun` | medium |
| A4 Blade action | 36, 37, 40 | action, sprite, rig, sound, test | `games/blade` | medium |
| A5 Castle or run | 36, 38, 40 | action, sprite, rig, sound, test | `games/castle` | hard |
| A6 Monster RPG | 39 | rpg, sound, test | `games/monsters` | medium |
| A7 3D sword adventure | 33, 34, 21 | rig, action (for `act_step.gd`), sound, test | `games/warden` | hard |
| A8 Online co-op | 35 | net, fight, rig, sound, test | `games/net_duel/haul` | hard |

**A3, A4 and A5: one command.** `godot --headless -s tools/studio.gd -- new side-action ../my-game "My Game"` makes the project: kits, a lit room, a drawn hero and foe, a tune, tests. First give both your own look (its AGENTS.md: how).

**How to copy (all others).** Copy the kit folders whole into `kit/` of your game and don't change them; your numbers and data go beside them. Copy `proof/run-tests.sh` too. *Checked:* each of these lists was copied into an empty project, and every script in it loads. The net kit needs the fight kit beside it; `rig` is there for baking sprites (40). `project.godot` must have 60 physics steps, and Jolt for A7 and A8. Then try the game itself: open `proof/arcade`, choose it, play ten minutes. That says more than this page.

"Small first version" has the same meaning as in 18: this, finished and played by others, before anything more. Times to play are estimates.

---

## A1. 3D fighter
![Last Lantern in the rain garden, a juggle](design/arcade/arena-rain-garden.png)

- **Feeling:** "I saw it coming, stepped aside, and it cost him half his bar."
- **Our example:** *Ferry Nights*. Rowers settle who carries the last passenger, on a wet landing stage.
- **Small first version:** 2 fighters, 1 stage, the first to 3 rounds, 3 levels of computer, training room with the step bar.
- **Numbers:** 60 s rounds, jab 10 steps, launcher 15 and -13 on guard, worst combo 50 % of a bar, 18-25 moves each to begin with, side step 22 steps.
- **Build order:** 1 kits in, tests green · 2 two people as data, boxes only · 3 four moves each, then all · 4 the computer rival · 5 camera · 6 **play it with a friend** · 7-8 looks, clips, film strips · 9 sound · 10 menus · 12 third fighter · 13 contact, shots of the last blow.
- **Mistakes:** four fighters before two are fun; long combos because they look good; beauty before the side step works; sparks that hide the blow.
- **Online later:** both fighters have it, by address. Copy the pages from `arn_online.gd` and `arn_meet.gd`. Not in a browser (35 section 7).

## A2. 2D fighter
- **Feeling:** "One jump too many, and he had me."
- **Our example:** *Bakers' Row*. Four bakers, one oven, a night before the feast.
- **Small first version:** 2 fighters of about 110 px, 1 street, 2 rounds, 3 special moves each, 1 super.
- **Numbers:** light punch 4 steps, fireball 14, buffer 5 steps, quarter circle in 14 steps, freeze 7-16, picture 480 x 270.
- **Build order:** 1-3 rules in boxes, one motion at a time · 4 rival · 6 playtest: can people make the fireball? · 7 bake one fighter, look, bake again · 8 the second · 9-10 · 12 stage with layers.
- **Mistakes:** too many colours at the back; baking 400 frames before the timing is final; only testing with people who know such games.
- **Online later:** `str_session.gd`, `str_lobby.gd` and `str_online.gd` show the whole way from address to rematch (35 section 7).

## A3. Run-and-gun
- **Feeling:** "Everything explodes and I'm laughing."
- **Our example:** *The Loud Post*. Two letter carriers bring music to a town where noise is forbidden.
- **Small first version:** 1 level of 4 minutes, 4 guns, 3 soldiers, 1 machine of 3 parts, for two on one screen.
- **Numbers:** run 1.75 px per step, jump 52 px, 3 lives, 10 bombs, guns 10 to 70 damage in 2 s, at most 9 foes.
- **Build order:** 2 hero with aiming in 8 ways · 3 guns as a table, measured · 4 foes with fear and laughter · 5 level as text · 6 playtest · 7-8 legs and arms as two sheets · 11 machine · 13 pieces, more pieces.
- **Mistakes:** the last gun is always the best; bullets the colour of the sky; jokes only in the text.

## A4. Blade action
![Emberline, the garden at night](design/arcade/blade-garden.png)

- **Feeling:** "I never stopped moving."
- **Our example:** *Kite Season*. A kite maker cuts the ropes that hold the wind down.
- **Small first version:** 1 stage of 2 minutes, 3 blows, dash, wall kick, 4 trials, 1 boss.
- **Numbers:** first cut after 3 steps, dash 4.0 x 20 steps, 180 px jump out of the dash, ranks at 90 / 75 / 58 / 40.
- **Build order:** 2 legs only, three days · 3 blows and the table of what breaks off what · 4 foes that warn · 5 trials before the level: they show whether the moves are fun · 6 playtest · 11 boss · 13 ranks.
- **Mistakes:** a dash with a rest you feel; ranks that only count time; a hero as dark as the wall.

## A5. Castle or run
- **Feeling:** "Oh. That's where that door leads."
- **Our example:** *The Upside Library*. A night guard in a house that sorts itself.
- **Small first version:** castle: 10 rooms, 2 skills, 1 boss, 30 minutes. Run: 1 floor, 20 hand-made rooms, 6 weapons, 6 second natures, 10 minutes. **Not both.**
- **Numbers:** jump 46 px (castle) or 54 px (run), cells of 20 x 12 tiles, 13-16 rooms per floor, extras added, roof 4 times.
- **Build order:** 2-3 hero · 5 rooms as text, curves from the hero, the check for "possible" **before** the tenth room · 6 playtest · 11 boss · 12 more rooms.
- **Mistakes:** random rooms instead of a random order; multiplied extras; a skill that opens only one door.

## A6. Monster RPG
- **Feeling:** "He was small when I found him."
- **Our example:** *Low Tide Choir*. Small creatures of the shore have lost their voices.
- **Small first version:** 3 families, 6 types, 2 ways, 1 town, 4 trainers, 1 ending, about an hour.
- **Numbers:** families win 35-65 %, party 6, 4 moves, wild 11 % per grass tile, at most 65 battles in the whole story.
- **Build order:** 0 names searched, legal page of 39 read · 3 battles without a picture, 1,000 of them · 5 maps as text · 8 creatures from shapes · 10 menus · 12 story scripts · 15 **a lawyer looks** before you sell.
- **Mistakes:** catching by throwing (39 section 1); 40 creatures before 6 are loved; text that can't be hurried.

## A7. 3D sword adventure
![Hollow Tor, a parry at the right moment](design/arcade/warden-parry.png)

- **Feeling:** "I waited half a second longer, and that was it."
- **Our example:** *The Bell Diver*. A diver walks through a town the sea gave back for one night.
- **Small first version:** 1 yard with a shortcut, 2 kinds of foes, 1 boss with 2 phases, 20 minutes.
- **Numbers:** run 6.2 m/s, roll 28 steps with 14 safe, parry 11 steps, warnings 22-54, 2 attackers at once, 34 steps between them, camera arm 4.6 m, 3 draughts.
- **Build order:** 2 legs and camera (21, then `war_mover.gd` and `war_camera.gd`) · 3 light, heavy, roll, parry in an empty ring · 4 one foe, then three with tokens, walking on a baked map · 5 yard in gray · 6 playtest: **do people see the warnings?** · 7-8 looks · 11 boss · 14 quality levels.
- **Mistakes:** a foe who turns while he strikes; a roof that swallows the camera; stamina so low that nobody dares to move.

## A8. Online co-op
![Haul: lightning finds the coil](design/arcade/net-haul.png)

- **Feeling:** "LEFT! YOUR left!"
- **Our example:** *Piano Movers*. Up to four people, one piano, a crooked house.
- **Small first version:** 1 way of 3 minutes, 1 thing to carry, 2 dangers, 2 people, a helper by computer for who is alone.
- **Numbers:** one lifts 620 N and the thing weighs 880 N, clock 130 s, warning 84 steps, hand lets go at 1.25 m, at most 4 people.
- **Build order:** 2 carrying alone on one machine · 3 two programs on one machine, host decides · 4 dangers · 5 way · 6 **playtest with real friends in one house** · 9 voice · then the choice from 35 section 8, with its price.
- **Mistakes:** promising internet play before the choice is made; a helper who does everything; punishing the one who lets go.

---

## Not proven

None of these eight examples was built; the games they start from were. Nobody has checked the times to play. What isn't proven in a kit stands at the end of its chapter, and that is inherited by your game.

## Ready prompt (step 0, any arcade recipe)

```
Build it: step 0 for a new game, {GAME}, in {REPO}.
Start from recipe A{NUMBER} in 42 and read its chapters. My changes: {2-3 LINES}.
1. Turn it into a full brief (01). Rules: {2D tiles / 3D space}. Scope = the small first version, nothing more.
2. Write down which kits we copy, which numbers we start with, and the three things that are new and unproven.
3. Our own names, people, places and look. List every name for the search test (10).
4. Write GAME-BRIEF.md and BUILD-LOG.md. No code in this step.
```
