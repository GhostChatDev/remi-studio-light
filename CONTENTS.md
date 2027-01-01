# Contents: every section, its lines and its size

**Do not read this whole file.** Start at AGENTS.md, then ask only for the chapter you need: `grep "^36" CONTENTS.md`. Open those lines and nothing else.
The whole handbook is about 205,000 tokens; one job needs a small part of it. Sizes are estimates (4 characters = 1 token).
Made by `node design/source/make-contents.js`. Do not edit by hand.

```
00 = 00-START-HERE.md | whole file 3587 tokens | Start here: how to use the 2D and 3D Game Studio
00 - | lines 11-64 | 1839 tokens | What is in the box
00 - | lines 65-70 | 106 tokens | Setup, once (about 10 minutes)
00 - | lines 71-84 | 569 tokens | Make a game (every game)
00 - | lines 85-93 | 327 tokens | Golden rules for you
00 - | lines 94-107 | 174 tokens | The order (short)
00 - | lines 108-113 | 124 tokens | Reuse it for the next game
00 - | lines 114-118 | 130 tokens | What Ghost Code cannot check for you

01 = 01-GAME-BRIEF-TEMPLATE.md | whole file 3446 tokens | Game brief (template)
01 §1 | lines 9-17 | 117 tokens | 1. Basics
01 §1b | lines 18-51 | 1553 tokens | 1b. Rules, look and units (optional)
01 §2 | lines 52-58 | 73 tokens | 2. Story seed (06-STORY-AND-WORLD.md)
01 §3 | lines 59-64 | 81 tokens | 3. Core loop
01 §4 | lines 65-71 | 68 tokens | 4. Player verbs (at most 3 at the start, at most 6 by the end)
01 §5 | lines 72-77 | 60 tokens | 5. Controls per device
01 §6 | lines 78-83 | 58 tokens | 6. Win, lose, progress
01 §7 | lines 84-89 | 81 tokens | 7. Size and platforms
01 §8 | lines 90-94 | 71 tokens | 8. Money (fair only, see 10-ORIGINALITY-AND-SAFETY.md)
01 §9 | lines 95-103 | 157 tokens | 9. References as feelings, not copies
01 §10 | lines 104-106 | 27 tokens | 10. Must not
01 §11 | lines 107-113 | 30 tokens | 11. Later (not now)
01 §1 | lines 114-121 | 121 tokens | 1. Basics
01 §1b | lines 122-124 | 31 tokens | 1b. Rules, look and units
01 §2 | lines 125-131 | 169 tokens | 2. Story seed
01 §3 | lines 132-137 | 96 tokens | 3. Core loop
01 §4 | lines 138-145 | 109 tokens | 4. Player verbs
01 §5 | lines 146-151 | 94 tokens | 5. Controls per device
01 §6 | lines 152-157 | 110 tokens | 6. Win, lose, progress
01 §7 | lines 158-163 | 82 tokens | 7. Size and platforms
01 §8 | lines 164-167 | 71 tokens | 8. Money
01 §9 | lines 168-172 | 64 tokens | 9. References as feelings
01 §10 | lines 173-175 | 19 tokens | 10. Must not
01 §11 | lines 176-177 | 20 tokens | 11. Later

02 = 02-GENRES.md | whole file 16881 tokens | 2D genre cookbook
02 genre 1 | lines 13-25 | 375 tokens | 1. Precision platformer
02 genre 2 | lines 26-39 | 418 tokens | 2. Metroidvania
02 genre 3 | lines 40-53 | 423 tokens | 3. Action roguelite
02 genre 4 | lines 54-68 | 389 tokens | 4. Run-and-gun
02 genre 5 | lines 69-82 | 454 tokens | 5. Beat-'em-up
02 genre 6 | lines 83-94 | 308 tokens | 6. Shoot-'em-up (shmup)
02 genre 7 | lines 95-106 | 326 tokens | 7. Endless runner / auto-runner
02 genre 8 | lines 107-119 | 437 tokens | 8. Kart or combat racing (2D: top-down or side view)
02 genre 9 | lines 120-131 | 316 tokens | 9. Puzzle-platformer
02 genre 10 | lines 132-143 | 356 tokens | 10. Atmospheric horror platformer
02 genre 11 | lines 144-156 | 355 tokens | 11. Top-down action-adventure
02 genre 12 | lines 157-168 | 318 tokens | 12. Tower defense
02 genre 13 | lines 169-180 | 345 tokens | 13. Farming / life sim
02 genre 14 | lines 181-192 | 324 tokens | 14. Deckbuilder roguelike
02 genre 15 | lines 193-209 | 647 tokens | 15. Fighting game (2D, 1 vs 1)
02 genre 16 | lines 210-221 | 295 tokens | 16. Physics puzzle
02 genre 17 | lines 222-233 | 347 tokens | 17. Survivors-like (bullet heaven)
02 genre 18 | lines 234-245 | 528 tokens | 18. Twin-stick shooter
02 genre 19 | lines 246-258 | 548 tokens | 19. Stealth
02 genre 20 | lines 259-270 | 479 tokens | 20. Tactics RPG (grid, turn-based)
02 genre 21 | lines 271-282 | 485 tokens | 21. Party RPG (turn-based party battles)
02 genre 22 | lines 283-294 | 604 tokens | 22. Rhythm action
02 genre 23 | lines 295-307 | 563 tokens | 23. Tile-matching puzzle (match-3 / falling blocks)
02 genre 24 | lines 308-319 | 500 tokens | 24. City builder / management
02 genre 25 | lines 320-331 | 641 tokens | 25. Visual novel / narrative adventure
02 genre 26 | lines 332-343 | 502 tokens | 26. Arcade sports
02 genre 27 | lines 344-356 | 655 tokens | 27. Co-op party game
02 genre 28 | lines 357-369 | 645 tokens | 28. Side-view tactics shooter
02 genre 29 | lines 370-382 | 686 tokens | 29. Creature-collecting RPG
02 genre 30 | lines 383-394 | 663 tokens | 30. Studio / business management sim
02 genre 31 | lines 395-407 | 751 tokens | 31. 2D soulslike
02 genre 32 | lines 408-419 | 615 tokens | 32. Survival scavenger
02 genre 33 | lines 420-435 | 1084 tokens | 33. Arena bomber (grid maze bombs)
02 - | lines 436-440 | 124 tokens | Mixing genres safely
02 - | lines 441-444 | 187 tokens | Which genres are good first games

03 = 03-ART-STYLES.md | whole file 18037 tokens | Art styles
03 part 1 | lines 9-83 | 1311 tokens | Part 1. Rules for every style
03   - | lines 11-27 | 319 tokens | Screen size and scale
03   - | lines 28-33 | 171 tokens | Pixel art rules (all pixel styles)
03   - | lines 34-40 | 186 tokens | Palette rules (all styles)
03   - | lines 41-46 | 114 tokens | Outlines
03   - | lines 47-49 | 43 tokens | Light
03   - | lines 50-60 | 113 tokens | Animation frame counts (starting points, more in 04)
03   - | lines 61-74 | 177 tokens | Background layers (parallax)
03   - | lines 75-83 | 178 tokens | Backgrounds for cutting out
03 part 2 | lines 84-114 | 417 tokens | Part 2. The style lock sheet
03 part 3 | lines 115-519 | 15164 tokens | Part 3. The 28 styles
03   style 1 | lines 121-132 | 292 tokens | 1. 16-bit pixel art
03   style 2 | lines 133-144 | 276 tokens | 2. 32-bit pixel art (detailed pixel)
03   style 3 | lines 145-157 | 323 tokens | 3. Low-res pixel horror
03   style 4 | lines 158-173 | 390 tokens | 4. Hand-drawn cartoon (HD)
03   style 5 | lines 174-184 | 256 tokens | 5. 90s cartoon, thick outlines
03   style 6 | lines 185-197 | 397 tokens | 6. Cut-out / vector puppet
03   style 7 | lines 198-209 | 296 tokens | 7. Silhouette
03   style 8 | lines 210-220 | 303 tokens | 8. Neon / synthwave
03   style 9 | lines 221-232 | 287 tokens | 9. Painterly / watercolor
03   style 10 | lines 233-244 | 243 tokens | 10. Chibi / cute
03   style 11 | lines 245-254 | 320 tokens | 11. Pre-rendered 3D sprites (Blender bake)
03   style 12 | lines 255-266 | 273 tokens | 12. Ink (brush and paper)
03   style 13 | lines 267-279 | 523 tokens | 13. 4-colour handheld pixel
03   style 14 | lines 280-292 | 633 tokens | 14. Isometric pixel art
03   style 15 | lines 293-305 | 465 tokens | 15. Papercraft
03   style 16 | lines 306-319 | 503 tokens | 16. Flat geometric
03   style 17 | lines 320-332 | 501 tokens | 17. Comic book / halftone
03   style 18 | lines 333-346 | 531 tokens | 18. Rubber-hose 1930s cartoon
03   style 19 | lines 347-359 | 453 tokens | 19. Woodblock print
03   style 20 | lines 360-372 | 427 tokens | 20. Low-poly flat
03   style 21 | lines 373-385 | 768 tokens | 21. Retro-modern arcade HD
03   style 22 | lines 386-399 | 701 tokens | 22. 3D-to-pixel
03   style 23 | lines 400-412 | 662 tokens | 23. Painted HD action
03   style 24 | lines 413-425 | 514 tokens | 24. Steampunk cartoon HD
03   style 25 | lines 426-438 | 811 tokens | 25. Hi-bit top-down pixel
03   style 26 | lines 439-451 | 709 tokens | 26. Cozy chunky pixel
03   style 27 | lines 452-465 | 1051 tokens | 27. Stylized 3D, top-down
03   style 28 | lines 466-478 | 845 tokens | 28. Isometric pixel diorama
03   - | lines 479-519 | 1281 tokens | Which style for which genre
03 part 4 | lines 520-587 | 897 tokens | Part 4. Prompt templates (all styles)
03 part 5 | lines 588-595 | 167 tokens | Part 5. Quick checks after each art batch

04 = 04-FEEL-AND-MOTION.md | whole file 4600 tokens | Game feel and motion
04 §1 | lines 18-54 | 478 tokens | 1. Movement (running)
04 §2 | lines 55-95 | 607 tokens | 2. Jumping
04 §3 | lines 96-140 | 750 tokens | 3. Combat
04 §4 | lines 141-167 | 525 tokens | 4. Camera
04 §5 | lines 168-188 | 294 tokens | 5. Juice
04 §6 | lines 189-225 | 680 tokens | 6. The 12 animation principles, for sprites
04 §7 | lines 226-238 | 373 tokens | 7. Input feel
04 §8 | lines 239-255 | 234 tokens | 8. FEEL.json (the budget file)
04 §9 | lines 256-274 | 310 tokens | 9. Tuning: from feelings to numbers

05 = 05-SOUND.md | whole file 2892 tokens | Sound
05 §1 | lines 9-25 | 377 tokens | 1. The sound list (SFX per category)
05 §2 | lines 26-38 | 146 tokens | 2. Layering: one action, several parts
05 §3 | lines 39-47 | 200 tokens | 3. Variation: never the same sound twice in a row
05 §4 | lines 48-76 | 388 tokens | 4. Volume levels and mixing targets
05 §5 | lines 77-92 | 219 tokens | 5. Godot audio buses
05 §6 | lines 93-99 | 96 tokens | 6. Ducking (making room)
05 §7 | lines 100-109 | 302 tokens | 7. Music
05 §8 | lines 110-120 | 120 tokens | 8. Adaptive music, simple rules
05 §9 | lines 121-125 | 85 tokens | 9. UI sounds
05 §10 | lines 126-162 | 618 tokens | 10. Sound prompts (for an AI sound tool)
05 §11 | lines 163-175 | 252 tokens | 11. The sound pass checklist (step 9)

06 = 06-STORY-AND-WORLD.md | whole file 2494 tokens | Story and world
06 §1 | lines 9-44 | 490 tokens | 1. Story shapes that fit games
06 §2 | lines 45-70 | 280 tokens | 2. Characters
06 §3 | lines 71-78 | 97 tokens | 3. Tone
06 §4 | lines 79-102 | 237 tokens | 4. World bible (template)
06 §5 | lines 103-113 | 281 tokens | 5. Dialogue rules
06 §6 | lines 114-124 | 174 tokens | 6. Story with no words (horror, mood, short games)
06 §7 | lines 125-140 | 361 tokens | 7. Cutscenes inside Godot
06 §8 | lines 141-153 | 140 tokens | 8. Pacing per level
06 §9 | lines 154-169 | 296 tokens | 9. Naming things originally

07 = 07-BUILD-PLAN.md | whole file 6334 tokens | Build plan: from idea to store
07 step 0 | lines 25-41 | 303 tokens | Step 0. The brief
07 step 1 | lines 42-64 | 689 tokens | Step 1. Project skeleton, input map, smoke test, export presets
07 step 2 | lines 65-87 | 568 tokens | Step 2. Core movement feel (graybox)
07 step 3 | lines 88-108 | 406 tokens | Step 3. The core action (the main verb)
07 step 4 | lines 109-130 | 478 tokens | Step 4. One enemy and one hazard
07 step 5 | lines 131-154 | 477 tokens | Step 5. First level, graybox (the vertical slice)
07 step 6 | lines 155-172 | 282 tokens | Step 6. Playtest pass
07 step 7 | lines 173-190 | 300 tokens | Step 7. Art style lock and first real art
07 step 8 | lines 191-208 | 271 tokens | Step 8. Animation pass
07 step 9 | lines 209-226 | 237 tokens | Step 9. Sound pass
07 step 10 | lines 227-242 | 327 tokens | Step 10. UI, menus, settings
07 step 11 | lines 243-261 | 254 tokens | Step 11. Save system
07 step 12 | lines 262-277 | 265 tokens | Step 12. Content in small batches (repeat many times)
07 step 13 | lines 278-293 | 198 tokens | Step 13. Juice and polish pass (repeat when needed)
07 step 14 | lines 294-311 | 275 tokens | Step 14. Performance and phone pass
07 step 15 | lines 312-329 | 296 tokens | Step 15. Store builds
07 step 16 | lines 330-343 | 188 tokens | Step 16. Launch checklist
07 - | lines 344-347 | 58 tokens | After launch

08 = 08-GODOT-TECH.md | whole file 5700 tokens | Godot 4 tech handbook
08 §1 | lines 9-48 | 492 tokens | 1. Project structure
08 §2 | lines 49-82 | 330 tokens | 2. Scenes and autoloads
08 §3 | lines 83-124 | 338 tokens | 3. State machines (player and enemies)
08 §4 | lines 125-146 | 178 tokens | 4. Data in Resources (stats tables)
08 §5 | lines 147-210 | 1027 tokens | 5. Input: keyboard, controller and touch
08 §6 | lines 211-220 | 175 tokens | 6. Camera
08 §7 | lines 221-229 | 211 tokens | 7. Tilemaps
08 §8 | lines 230-238 | 114 tokens | 8. Parallax backgrounds
08 §9 | lines 239-288 | 479 tokens | 9. Save files
08 §10 | lines 289-311 | 697 tokens | 10. Export presets
08 §11 | lines 312-323 | 352 tokens | 11. Steam (GodotSteam)
08 §12 | lines 324-335 | 249 tokens | 12. Mobile (Android and iOS)
08 §13 | lines 336-349 | 385 tokens | 13. Tests and the headless smoke test
08 §14 | lines 350-371 | 581 tokens | 14. Common pitfalls

09 = 09-SHIP-CHECKLIST.md | whole file 2196 tokens | Ship checklist
09 §1 | lines 9-19 | 197 tokens | 1. Every platform: the game itself
09 §2 | lines 20-28 | 111 tokens | 2. Settings players expect
09 §3 | lines 29-38 | 179 tokens | 3. Accessibility (cheap, players love it)
09 §4 | lines 39-45 | 124 tokens | 4. Controllers and glyphs
09 §5 | lines 46-56 | 147 tokens | 5. Crash-free test (before every store build)
09 §6 | lines 57-71 | 392 tokens | 6. Steam
09 §7 | lines 72-83 | 369 tokens | 7. Google Play (Android)
09 §8 | lines 84-94 | 268 tokens | 8. App Store (iPhone and iPad)
09 §9 | lines 95-103 | 158 tokens | 9. Trailer tips
09 §10 | lines 104-110 | 130 tokens | 10. Launch week

10 = 10-ORIGINALITY-AND-SAFETY.md | whole file 2130 tokens | Originality and safety
10 §1 | lines 9-30 | 449 tokens | 1. Style vs copy
10 §2 | lines 31-39 | 293 tokens | 2. AI art, sound and text: using them safely
10 §3 | lines 40-46 | 139 tokens | 3. Fonts
10 §4 | lines 47-63 | 314 tokens | 4. Open-source licences for plugins and code
10 §5 | lines 64-71 | 191 tokens | 5. Age ratings
10 §6 | lines 72-82 | 360 tokens | 6. Fair money (house rules, always)
10 §7 | lines 83-88 | 113 tokens | 7. Privacy and data
10 §8 | lines 89-98 | 170 tokens | 8. Safety checklist (before launch)

11 = 11-LEVEL-DESIGN.md | whole file 3527 tokens | Level design
11 §1 | lines 12-31 | 395 tokens | 1. Teaching without words: introduce, test, twist, master
11 §2 | lines 32-49 | 209 tokens | 2. Pacing curves
11 §3 | lines 50-71 | 422 tokens | 3. Room and screen sizes per genre
11 §4 | lines 72-91 | 386 tokens | 4. Critical path, optional paths and gating
11 §5 | lines 92-114 | 324 tokens | 5. Landmarks and readable hazards
11 §6 | lines 115-136 | 333 tokens | 6. Difficulty ramps with numbers
11 §7 | lines 137-172 | 398 tokens | 7. Playtest heatmaps from printed positions
11 §8 | lines 173-197 | 468 tokens | 8. Building levels in Godot
11 §9 | lines 198-212 | 202 tokens | 9. Level checklist (every level)
11 - | lines 213-224 | 213 tokens | Ready prompt (a level batch, step 12)

12 = 12-UI-HUD-AND-MENUS.md | whole file 3851 tokens | UI, HUD and menus
12 §1 | lines 12-33 | 448 tokens | 1. HUD per genre
12 §2 | lines 34-59 | 348 tokens | 2. Safe areas: phones and TVs
12 §3 | lines 60-76 | 230 tokens | 3. Sizes
12 §4 | lines 77-113 | 542 tokens | 4. Controller focus navigation
12 §5 | lines 114-134 | 405 tokens | 5. Button prompts that follow the device
12 §6 | lines 135-147 | 266 tokens | 6. Menus every game needs
12 §7 | lines 148-170 | 435 tokens | 7. The settings list, and how each one works in Godot
12 §8 | lines 171-189 | 386 tokens | 8. Localization: text keys, CSV or PO, and tr()
12 §9 | lines 190-206 | 374 tokens | 9. Theme and UI scaling
12 - | lines 207-218 | 242 tokens | Ready prompt (step 10, UI base part: one session before the step 10 prompt in 07)

13 = 13-ASSET-PIPELINE.md | whole file 3299 tokens | Asset pipeline
13 §1 | lines 12-40 | 292 tokens | 1. Folder layout
13 §2 | lines 41-61 | 252 tokens | 2. File naming rules
13 §3 | lines 62-75 | 233 tokens | 3. Sprite sheets and atlases
13 §4 | lines 76-94 | 361 tokens | 4. Import settings: pixel art vs HD
13 §5 | lines 95-107 | 226 tokens | 5. AnimatedSprite2D or AnimationPlayer?
13 §6 | lines 108-132 | 354 tokens | 6. Cutting out #ff00ff keys
13 §7 | lines 133-159 | 460 tokens | 7. STYLE-LOCK, the palette file and art batches
13 §8 | lines 160-175 | 238 tokens | 8. Licence notes per asset (CREDITS.md)
13 §9 | lines 176-196 | 293 tokens | 9. PNG size budgets
13 §10 | lines 197-208 | 146 tokens | 10. Asset checklist (every batch)
13 - | lines 209-219 | 263 tokens | Ready prompt (step 7, pipeline part: one session before the step 7 prompt in 07)

14 = 14-PLAYTEST-AND-BALANCE.md | whole file 2875 tokens | Playtest and balance
14 §1 | lines 9-33 | 454 tokens | 1. How to run a playtest
14 §2 | lines 34-57 | 271 tokens | 2. What to write down
14 §3 | lines 58-102 | 548 tokens | 3. Analytics you can print, with no servers
14 §4 | lines 103-139 | 524 tokens | 4. Balancing with spreadsheets
14 §5 | lines 140-159 | 274 tokens | 5. Difficulty modes
14 §6 | lines 160-170 | 275 tokens | 6. Checking numbers with headless tests and the playtest tool
14 §7 | lines 171-183 | 207 tokens | 7. Balance checklist
14 - | lines 184-193 | 214 tokens | Ready prompt (step 6, tools part: one session before the step 6 prompt in 07)

15 = 15-ACCESSIBILITY.md | whole file 3282 tokens | Accessibility
15 §1 | lines 14-26 | 196 tokens | 1. Remappable controls
15 §2 | lines 27-52 | 228 tokens | 2. Hold or toggle, mash or hold
15 §3 | lines 53-71 | 432 tokens | 3. Colour-blind safe palettes and shape cues
15 §4 | lines 72-93 | 346 tokens | 4. Subtitles and captions
15 §5 | lines 94-130 | 413 tokens | 5. Text size, screen shake and flashes
15 §6 | lines 131-150 | 335 tokens | 6. Difficulty and assist options
15 §7 | lines 151-160 | 184 tokens | 7. One-handed play
15 §8 | lines 161-171 | 235 tokens | 8. Small things that help many players
15 §9 | lines 172-192 | 477 tokens | 9. Checklist, matched to common guideline topics
15 - | lines 193-202 | 240 tokens | Ready prompt (step 10, accessibility part: after the step 10 prompt in 07)

16 = 16-STORE-PAGE-AND-TRAILER.md | whole file 3485 tokens | Store page and trailer
16 §1 | lines 14-38 | 420 tokens | 1. Capsules, icons and screenshots
16 §2 | lines 39-48 | 156 tokens | 2. The first 5 seconds of a trailer
16 §3 | lines 49-69 | 417 tokens | 3. A 30-60 second trailer: the shot list
16 §4 | lines 70-89 | 292 tokens | 4. Writing the store description
16 §5 | lines 90-99 | 146 tokens | 5. Tags
16 §6 | lines 100-112 | 192 tokens | 6. A press kit
16 §7 | lines 113-133 | 392 tokens | 7. A demo and a festival plan
16 §8 | lines 134-142 | 163 tokens | 8. Wishlist basics
16 §9 | lines 143-154 | 189 tokens | 9. Price thinking
16 §10 | lines 155-169 | 251 tokens | 10. Community: a devlog and a small Discord
16 §11 | lines 170-196 | 346 tokens | 11. Launch-week checklist
16 - | lines 197-206 | 252 tokens | Ready prompt (step 16, store kit part: before the step 16 prompt in 07)

17 = 17-GAME-IDEAS.md | whole file 3459 tokens | Game ideas
17   idea 1 | lines 17-21 | 98 tokens | 1. Wickrun
17   idea 2 | lines 22-26 | 95 tokens | 2. Bellwether Deep
17   idea 3 | lines 27-31 | 92 tokens | 3. Tidecutter
17   idea 4 | lines 32-36 | 94 tokens | 4. Kickback Courier
17   idea 5 | lines 37-41 | 95 tokens | 5. Lantern Row Brawl
17   idea 6 | lines 42-46 | 80 tokens | 6. Kite Line
17   idea 7 | lines 47-51 | 91 tokens | 7. Rooftop Relay
17   idea 8 | lines 52-56 | 84 tokens | 8. Snowplough Derby
17   idea 9 | lines 57-61 | 87 tokens | 9. Shadowmate
17   idea 10 | lines 62-66 | 95 tokens | 10. Hush Cellar
17   idea 11 | lines 67-71 | 93 tokens | 11. Grove Warden
17   idea 12 | lines 72-76 | 89 tokens | 12. Beam Keepers
17   idea 13 | lines 77-81 | 93 tokens | 13. Mossback Farm
17   idea 14 | lines 82-86 | 92 tokens | 14. Pickpocket Parade
17   idea 15 | lines 87-91 | 89 tokens | 15. Stringpull Showdown
17   idea 16 | lines 92-96 | 92 tokens | 16. Pulley & Pip
17   idea 17 | lines 97-101 | 89 tokens | 17. Wavelength Riot
17   idea 18 | lines 102-106 | 87 tokens | 18. Hull Sweepers
17   idea 19 | lines 107-111 | 98 tokens | 19. Lamplighter's Debt
17   idea 20 | lines 112-116 | 91 tokens | 20. Rootline Tactics
17   idea 21 | lines 117-121 | 90 tokens | 21. Clockwork Caravan
17   idea 22 | lines 122-126 | 78 tokens | 22. Pulse Garden
17   idea 23 | lines 127-131 | 85 tokens | 23. Kilnworks
17   idea 24 | lines 132-136 | 80 tokens | 24. Floatstead
17   idea 25 | lines 137-141 | 90 tokens | 25. The Last Ferry of Autumn
17   idea 26 | lines 142-146 | 84 tokens | 26. Bumper Volley
17   idea 27 | lines 147-151 | 88 tokens | 27. Woolgather
17   idea 28 | lines 152-156 | 85 tokens | 28. Gustwright
17   idea 29 | lines 157-161 | 81 tokens | 29. Moth Beacon
17   idea 30 | lines 162-166 | 88 tokens | 30. Rockpool Shuffle
17   idea 31 | lines 167-176 | 306 tokens | 31. The Long Way Dark
17 - | lines 177-185 | 193 tokens | Ready prompt (step 0, from an idea)

18 = 18-GAME-RECIPES.md | whole file 17175 tokens | Game recipes
18 recipe 1 | lines 29-104 | 2414 tokens | Recipe 01. Gothic castle metroidvania
18   - | lines 37-46 | 462 tokens | What makes it special
18   - | lines 47-54 | 370 tokens | The numbers (starting targets)
18   - | lines 55-63 | 431 tokens | Art recipe
18   - | lines 64-68 | 134 tokens | Sound recipe
18   - | lines 69-71 | 72 tokens | Small first version
18   - | lines 72-82 | 288 tokens | Build order (steps in 07)
18   - | lines 83-91 | 174 tokens | Common mistakes
18   - | lines 92-104 | 293 tokens | Ready prompt (step 0)
18 recipe 2 | lines 105-180 | 2340 tokens | Recipe 02. Roguevania action
18   - | lines 113-122 | 453 tokens | What makes it special
18   - | lines 123-131 | 373 tokens | The numbers (starting targets)
18   - | lines 132-139 | 448 tokens | Art recipe (3D models rendered to pixel frames)
18   - | lines 140-144 | 81 tokens | Sound recipe
18   - | lines 145-147 | 51 tokens | Small first version
18   - | lines 148-158 | 299 tokens | Build order (steps in 07)
18   - | lines 159-167 | 154 tokens | Common mistakes
18   - | lines 168-180 | 315 tokens | Ready prompt (step 0)
18 recipe 3 | lines 181-262 | 2778 tokens | Recipe 03. Painted combo action RPG
18   - | lines 189-198 | 390 tokens | What makes it special
18   - | lines 199-211 | 736 tokens | The numbers (starting targets)
18   - | lines 212-221 | 548 tokens | Art recipe
18   - | lines 222-226 | 101 tokens | Sound recipe
18   - | lines 227-229 | 42 tokens | Small first version
18   - | lines 230-240 | 312 tokens | Build order (steps in 07)
18   - | lines 241-249 | 163 tokens | Common mistakes
18   - | lines 250-262 | 289 tokens | Ready prompt (step 0)
18 recipe 4 | lines 263-347 | 2471 tokens | Recipe 04. Side-view tactics shooter
18   - | lines 271-280 | 383 tokens | What makes it special
18   - | lines 281-290 | 400 tokens | The numbers (starting targets)
18   - | lines 291-297 | 302 tokens | How it is built in Godot
18   - | lines 298-306 | 367 tokens | Art recipe
18   - | lines 307-311 | 102 tokens | Sound recipe
18   - | lines 312-314 | 40 tokens | Small first version
18   - | lines 315-325 | 277 tokens | Build order (steps in 07)
18   - | lines 326-334 | 142 tokens | Common mistakes
18   - | lines 335-347 | 279 tokens | Ready prompt (step 0)
18 recipe 5 | lines 348-431 | 3232 tokens | Recipe 05. Arcade commando run-and-gun
18   - | lines 356-365 | 491 tokens | What makes it special
18   - | lines 366-379 | 666 tokens | The numbers (starting targets)
18   - | lines 380-389 | 579 tokens | Art recipe
18   - | lines 390-394 | 174 tokens | Sound recipe
18   - | lines 395-397 | 74 tokens | Small first version
18   - | lines 398-408 | 462 tokens | Build order (steps in 07)
18   - | lines 409-418 | 206 tokens | Common mistakes
18   - | lines 419-431 | 327 tokens | Ready prompt (step 0)
18 recipe 6 | lines 432-515 | 2741 tokens | Recipe 06. 2.5D arena bomber party game
18   - | lines 440-449 | 376 tokens | What makes it special
18   - | lines 450-458 | 315 tokens | The numbers (starting targets)
18   - | lines 459-466 | 425 tokens | How it is built in Godot
18   - | lines 467-474 | 353 tokens | Art recipe
18   - | lines 475-479 | 144 tokens | Sound recipe
18   - | lines 480-482 | 64 tokens | Small first version
18   - | lines 483-493 | 326 tokens | Build order (steps in 07)
18   - | lines 494-502 | 152 tokens | Common mistakes
18   - | lines 503-515 | 303 tokens | Ready prompt (step 0)
18 - | lines 516-522 | 236 tokens | Mix and match
18 - | lines 523-532 | 247 tokens | Which art style from 03 for each recipe

19 = 19-CHARACTER-AND-ANIMATION-SHEETS.md | whole file 5405 tokens | 19. Character and animation sheets
19 §1 | lines 14-40 | 519 tokens | 1. Plan the cast
19 §2 | lines 41-64 | 348 tokens | 2. The cast sheet layout
19 §3 | lines 65-90 | 515 tokens | 3. Sizes per style
19 §4 | lines 91-110 | 381 tokens | 4. How many frames
19 §5 | lines 111-134 | 574 tokens | 5. Attacks: anticipation and smears
19 §6 | lines 135-175 | 376 tokens | 6. Frame timing tables
19 §7 | lines 176-201 | 301 tokens | 7. Naming files and folders
19 §8 | lines 202-214 | 316 tokens | 8. Exporting a sprite sheet
19 §9 | lines 215-306 | 1323 tokens | 9. Godot 4.4 setup
19 §10 | lines 307-318 | 198 tokens | 10. Checklist (every character)
19 - | lines 319-329 | 275 tokens | Ready prompt (cast and animation part of step 7)

20 = 20-3D-FOUNDATIONS.md | whole file 1665 tokens | 20. 3D foundations: scale, axes, units, scenes, collision layers
20 §1 | lines 7-25 | 332 tokens | 1. One unit is one metre
20 §2 | lines 26-42 | 331 tokens | 2. Axes
20 §3 | lines 43-63 | 314 tokens | 3. Scenes
20 §4 | lines 64-85 | 274 tokens | 4. Collision layers
20 §5 | lines 86-100 | 290 tokens | 5. Tests that prove the foundations

21 = 21-3D-MOVEMENT-AND-CAMERA.md | whole file 1593 tokens | 21. 3D movement and camera: input, slopes, gravity, jump, camera limits, sensitivity, reduced motion
21 §1 | lines 7-21 | 295 tokens | 1. Input
21 §2 | lines 22-28 | 105 tokens | 2. Forward follows the view
21 §3 | lines 29-45 | 342 tokens | 3. Gravity and the jump (1.2 m high, 0.4 s to the top)
21 §4 | lines 46-54 | 160 tokens | 4. Slopes
21 §5 | lines 55-61 | 132 tokens | 5. Camera limits
21 §6 | lines 62-67 | 118 tokens | 6. Sensitivity
21 §7 | lines 68-74 | 134 tokens | 7. Reduced motion
21 §8 | lines 75-79 | 161 tokens | 8. The tests

22 = 22-STORY-BIBLE-AND-QUESTS.md | whole file 2519 tokens | 22. Story bible and quests: theme, arcs, villains, quests, side stories, and one full example
22 §1 | lines 5-15 | 153 tokens | 1. How much story does this game need?
22 §2 | lines 16-26 | 178 tokens | 2. Theme: one question the whole game asks
22 §3 | lines 27-46 | 321 tokens | 3. Characters who change
22 §4 | lines 47-67 | 255 tokens | 4. The plot as a chain
22 §5 | lines 68-92 | 366 tokens | 5. Quests
22 §6 | lines 93-104 | 136 tokens | 6. Telling it without talking
22 §7 | lines 105-160 | 682 tokens | 7. Worked example: the bible of Relay Yard
22 §8 | lines 161-172 | 166 tokens | 8. Story checklist
22 - | lines 173-181 | 154 tokens | Ready prompt (step 0, story part)

23 = 23-DIALOGUE-AND-CUTSCENES.md | whole file 2042 tokens | 23. Dialogue and cutscenes: lines, choices, the dialogue system, cameras, voice, translation
23 §1 | lines 5-20 | 297 tokens | 1. Writing a line
23 §2 | lines 21-27 | 142 tokens | 2. Choices on screen
23 §3 | lines 28-59 | 590 tokens | 3. The dialogue system
23 §4 | lines 60-91 | 457 tokens | 4. Cutscenes
23 §5 | lines 92-100 | 153 tokens | 5. Voice
23 §6 | lines 101-108 | 139 tokens | 6. Translation
23 - | lines 109-118 | 188 tokens | Ready prompt (when people start to talk)

24 = 24-ART-DIRECTION.md | whole file 2221 tokens | 24. Art direction: make every picture look like one game
24 §1 | lines 7-20 | 202 tokens | 1. The five decisions
24 §2 | lines 21-30 | 149 tokens | 2. The squint tests
24 §3 | lines 31-44 | 183 tokens | 3. Building a picture in depth
24 §4 | lines 45-60 | 209 tokens | 4. The colour script
24 §5 | lines 61-69 | 139 tokens | 5. Characters, before any model or sprite
24 §6 | lines 70-81 | 182 tokens | 6. From idea to final art
24 §7 | lines 82-99 | 181 tokens | 7. The style lock for 3D
24 §8 | lines 100-109 | 124 tokens | 8. Checklist for every art batch
24 §9 | lines 110-136 | 619 tokens | 9. A lit room by code
24 - | lines 137-146 | 143 tokens | Ready prompt (step 7, before the first real art)

25 = 25-3D-ART-STYLES.md | whole file 1938 tokens | 25. 3D art styles: twelve looks from the same models
25 §1 | lines 9-24 | 199 tokens | 1. How a style is written down
25 §2 | lines 25-124 | 1046 tokens | 2. The twelve styles
25 §3 | lines 125-138 | 134 tokens | 3. Which one?
25 §4 | lines 139-151 | 211 tokens | 4. Mistakes seen while making these pictures
25 - | lines 152-162 | 156 tokens | Ready prompt (step 7, 3D)

26 = 26-3D-MODELS-AND-MATERIALS.md | whole file 1499 tokens | 26. 3D models and materials: where models come from, sizes, budgets, textures, import
26 §1 | lines 5-17 | 251 tokens | 1. Four ways to get a model
26 §2 | lines 18-27 | 193 tokens | 2. Rules for every model
26 §3 | lines 28-46 | 267 tokens | 3. Budgets
26 §4 | lines 47-64 | 253 tokens | 4. Colour and textures
26 §5 | lines 65-77 | 214 tokens | 5. Import
26 §6 | lines 78-81 | 80 tokens | 6. A test for every model
26 - | lines 82-91 | 161 tokens | Ready prompt (step 7, a batch of models)

27 = 27-3D-LIGHT-AND-EFFECTS.md | whole file 1268 tokens | 27. 3D light and effects: sun, night, fog, lamps, particles, screen effects
27 §1 | lines 8-28 | 350 tokens | 1. Build the light in this order
27 §2 | lines 29-35 | 103 tokens | 2. Light that helps the player
27 §3 | lines 36-42 | 156 tokens | 3. What light costs
27 §4 | lines 43-60 | 246 tokens | 4. Effects (particles)
27 §5 | lines 61-68 | 109 tokens | 5. Screen effects
27 §6 | lines 69-77 | 85 tokens | 6. Checklist
27 - | lines 78-85 | 107 tokens | Ready prompt (step 7 or 13)

28 = 28-3D-CHARACTERS-AND-ANIMATION.md | whole file 1379 tokens | 28. 3D characters and animation: parts or bones, walk without sliding, blending, faces
28 §1 | lines 5-24 | 228 tokens | 1. Parts or bones?
28 §2 | lines 25-39 | 158 tokens | 2. The moves a hero needs
28 §3 | lines 40-47 | 94 tokens | 3. No sliding feet
28 §4 | lines 48-55 | 204 tokens | 4. Changing from one move to another
28 §5 | lines 56-64 | 156 tokens | 5. Life for free
28 §6 | lines 65-68 | 70 tokens | 6. Faces and talking
28 §7 | lines 69-75 | 108 tokens | 7. Characters from Blender or a pack
28 §8 | lines 76-79 | 87 tokens | 8. Falling bodies
28 §9 | lines 80-83 | 71 tokens | 9. Tests (tests/test_art.gd, tests/test_show.gd)
28 - | lines 84-93 | 120 tokens | Ready prompt (step 8)

29 = 29-3D-GENRES-AND-LEVELS.md | whole file 1668 tokens | 29. 3D genres and levels: twelve kinds of 3D game, and how big things are
29 §1 | lines 5-25 | 469 tokens | 1. Twelve 3D genres
29 §2 | lines 26-43 | 209 tokens | 2. How big is everything?
29 §3 | lines 44-55 | 243 tokens | 3. Leading people through depth
29 §4 | lines 56-67 | 407 tokens | 4. Build a level in five passes
29 §5 | lines 68-74 | 127 tokens | 5. Tools in Godot
29 - | lines 75-84 | 145 tokens | Ready prompt (step 5, 3D)

30 = 30-3D-INTERFACE-SOUND-AND-SPEED.md | whole file 1132 tokens | 30. 3D interface, sound and speed: what to add to 12, 05 and 08 when the game has depth
30 §1 | lines 5-15 | 264 tokens | 1. Interface
30 §2 | lines 16-35 | 290 tokens | 2. Sound with a place
30 §3 | lines 36-61 | 333 tokens | 3. Speed
30 §4 | lines 62-68 | 81 tokens | 4. Checklist
30 - | lines 69-76 | 102 tokens | Ready prompt (step 14, 3D)

31 = 31-3D-GAME-RECIPES.md | whole file 1738 tokens | 31. 3D game recipes: four complete plans
31 - | lines 9-33 | 460 tokens | Recipe 3D-1. Lamps along the coast (small 3D adventure)
31 - | lines 34-54 | 313 tokens | Recipe 3D-2. Clockwork roofs (3D platformer)
31 - | lines 55-75 | 368 tokens | Recipe 3D-3. The quiet floor (3D horror in rooms)
31 - | lines 76-96 | 310 tokens | Recipe 3D-4. Harbour on a tray (toy builder)
31 - | lines 97-106 | 145 tokens | Ready prompt (step 0, any 3D recipe)

32 = 32-FIGHTING-GAME-RULES.md | whole file 2069 tokens | 32. Fighting game rules: steps, guard, throws, juggles, buttons, balance
32 §1 | lines 7-24 | 279 tokens | 1. Rules without a picture
32 §2 | lines 25-48 | 293 tokens | 2. What a move is
32 §3 | lines 49-56 | 143 tokens | 3. Guard and throw: the triangle
32 §4 | lines 57-72 | 198 tokens | 4. Combos, and how they end
32 §5 | lines 73-81 | 140 tokens | 5. Reading buttons
32 §6 | lines 82-104 | 377 tokens | 6. Balance by machines
32 §7 | lines 105-113 | 202 tokens | 7. Teach it, and let a program take the lesson
32 §8 | lines 114-119 | 98 tokens | 8. Mistakes we made
32 - | lines 120-123 | 48 tokens | Not proven
32 - | lines 124-133 | 168 tokens | Ready prompt (step 3 of a fighting game)

33 = 33-3D-FIGHTING-GAMES.md | whole file 1965 tokens | 33. 3D fighting games: camera, side steps, bodies, blows you believe
33 §1 | lines 7-20 | 157 tokens | 1. One line between two people
33 §2 | lines 21-37 | 205 tokens | 2. The camera
33 §3 | lines 38-52 | 220 tokens | 3. The bodies
33 §4 | lines 53-78 | 546 tokens | 4. Contact
33 §5 | lines 79-82 | 78 tokens | 5. How to look at motion
33 §6 | lines 83-97 | 168 tokens | 6. Speed
33 §7 | lines 98-113 | 229 tokens | 7. What a big studio has and we don't
33 - | lines 114-117 | 71 tokens | Not proven
33 - | lines 118-128 | 187 tokens | Ready prompt (step 8 of a 3D fighter)

34 = 34-COMPUTER-OPPONENTS.md | whole file 1392 tokens | 34. Computer opponents: slow eyes, habits, levels, taking turns
34 §1 | lines 5-24 | 280 tokens | 1. The rule of slow eyes
34 §2 | lines 25-38 | 111 tokens | 2. Habits: he learns you
34 §3 | lines 39-55 | 170 tokens | 3. Levels that differ
34 §4 | lines 56-70 | 182 tokens | 4. Groups: attack tokens
34 §5 | lines 71-83 | 155 tokens | 5. Warning: fairness in steps
34 §6 | lines 84-92 | 137 tokens | 6. Walking in 3D
34 §7 | lines 93-99 | 83 tokens | 7. Mistakes
34 - | lines 100-103 | 38 tokens | Not proven
34 - | lines 104-113 | 137 tokens | Ready prompt (step 4)

35 = 35-ONLINE-PLAY.md | whole file 2115 tokens | 35. Online play: rollback, replays, and what is missing for the real internet
35 §1 | lines 7-15 | 92 tokens | 1. Which way for which game
35 §2 | lines 16-42 | 314 tokens | 2. Rollback in plain words
35 §3 | lines 43-52 | 222 tokens | 3. What the rules must be
35 §4 | lines 53-56 | 77 tokens | 4. When the two games differ (desync)
35 §5 | lines 57-62 | 91 tokens | 5. Replays
35 §6 | lines 63-78 | 212 tokens | 6. Together, one host decides (Haul)
35 §7 | lines 79-98 | 477 tokens | 7. From rollback to a game: everything around the match
35 §8 | lines 99-110 | 199 tokens | 8. What is needed for real internet play
35 - | lines 111-114 | 55 tokens | Not proven
35 - | lines 115-126 | 198 tokens | Ready prompt (after step 6, never at the end)

36 = 36-2D-ACTION-KIT.md | whole file 4470 tokens | 36. 2D action kit: heroes, hits, foes that warn, bosses as data
36 §1 | lines 7-45 | 930 tokens | 1. Four heroes to start from
36 §2 | lines 46-53 | 165 tokens | 2. Blows
36 §3 | lines 54-71 | 349 tokens | 3. The world stops
36 §4 | lines 72-84 | 96 tokens | 4. Foes that warn
36 §5 | lines 85-100 | 225 tokens | 5. Bosses as data
36 §6 | lines 101-118 | 435 tokens | 6. Camera
36 §7 | lines 119-122 | 64 tokens | 7. A level is text
36 §8 | lines 123-156 | 943 tokens | 8. All of it with one line
36 §9 | lines 157-207 | 897 tokens | 9. What he does: words to hear, clips to see
36 - | lines 208-211 | 99 tokens | Not proven
36 - | lines 212-221 | 148 tokens | Ready prompt (steps 2 to 4)

37 = 37-RUN-AND-GUN-AND-BLADE-ACTION.md | whole file 1505 tokens | 37. Run-and-gun and blade action: weapons, too much animation, breaking bosses, ranks
37 part A | lines 9-51 | 576 tokens | Part A. Run-and-gun
37 part B | lines 52-92 | 494 tokens | Part B. Blade action
37 §10 | lines 93-99 | 92 tokens | 10. Mistakes we made
37 - | lines 100-103 | 35 tokens | Not proven
37 - | lines 104-113 | 154 tokens | Ready prompt (steps 3 and 4)

38 = 38-CASTLES-AND-RUNS.md | whole file 1459 tokens | 38. Connected castles and runs: rooms, gates, seeds, and proof that it can be done
38 §1 | lines 9-12 | 59 tokens | 1. The one question
38 §2 | lines 13-25 | 126 tokens | 2. Rooms are text, the map is a graph
38 §3 | lines 26-37 | 189 tokens | 3. Ask the real hero, not your head
38 §4 | lines 38-45 | 158 tokens | 4. The castle: gates and order
38 §5 | lines 46-60 | 216 tokens | 5. The run: a plan first, then rooms
38 §6 | lines 61-75 | 257 tokens | 6. Growing stronger without breaking it
38 §7 | lines 76-79 | 59 tokens | 7. Same seed, same castle
38 - | lines 80-83 | 66 tokens | Not proven
38 - | lines 84-94 | 169 tokens | Ready prompt (step 5)

39 = 39-MONSTER-RPG.md | whole file 1629 tokens | 39. Monster RPG: rules, balance, maps, stories as data, and legal care
39 §1 | lines 7-18 | 247 tokens | 1. Legal care first
39 §2 | lines 19-34 | 193 tokens | 2. A battle without a picture
39 §3 | lines 35-47 | 160 tokens | 3. Catching with songs
39 §4 | lines 48-65 | 217 tokens | 4. Balance by thousands of battles
39 §5 | lines 66-79 | 153 tokens | 5. Maps are text
39 §6 | lines 80-89 | 118 tokens | 6. Stories are data too
39 §7 | lines 90-95 | 112 tokens | 7. Drawing 18 creatures without an artist
39 §8 | lines 96-101 | 111 tokens | 8. A story of the right length
39 - | lines 102-105 | 44 tokens | Not proven
39 - | lines 106-115 | 149 tokens | Ready prompt (step 3)

40 = 40-BAKED-SPRITES-AND-RETRO-SOUND.md | whole file 3711 tokens | 40. Baked sprites and retro sound: a pixel art game without files from others
40 §1 | lines 7-12 | 93 tokens | 1. Why bake
40 §2 | lines 13-32 | 252 tokens | 2. What the tool does, in order
40 §3 | lines 33-48 | 716 tokens | 3. Frames come from the rules
40 §4 | lines 49-56 | 166 tokens | 4. Palettes, tiles, backgrounds
40 §5 | lines 57-79 | 275 tokens | 5. Sound by maths
40 §6 | lines 80-95 | 174 tokens | 6. Tunes as text
40 §7 | lines 96-116 | 877 tokens | 7. Drawn pixel heroes by data
40 §8 | lines 117-141 | 432 tokens | 8. A blow in layers: one line for a hero
40 §9 | lines 142-163 | 372 tokens | 9. Music that reacts
40 - | lines 164-167 | 76 tokens | Not proven
40 - | lines 168-177 | 164 tokens | Ready prompt (steps 7 and 9)

41 = 41-TESTING-GAMES-WITH-BOTS.md | whole file 2229 tokens | 41. Testing games with bots: play to the end, look at the camera, break it on purpose
41 §1 | lines 5-20 | 186 tokens | 1. One runner for everything
41 §2 | lines 21-31 | 145 tokens | 2. Six kinds of tests, cheap to dear
41 §3 | lines 32-42 | 257 tokens | 3. A bot that plays to the end
41 §4 | lines 43-52 | 148 tokens | 4. The bot must look
41 §5 | lines 53-64 | 169 tokens | 5. Break it on purpose
41 §6 | lines 65-80 | 257 tokens | 6. Pictures by script
41 §7 | lines 81-88 | 108 tokens | 7. Many builders, one repo
41 §8 | lines 89-92 | 52 tokens | 8. What bots can't tell you
41 §9 | lines 93-124 | 680 tokens | 9. Judge motion: film the move
41 - | lines 125-135 | 167 tokens | Ready prompt (any step)

42 = 42-ARCADE-RECIPES.md | whole file 2410 tokens | 42. Arcade recipes: eight games that start from the kits
42 A1 | lines 26-36 | 284 tokens | A1. 3D fighter
42 A2 | lines 37-45 | 213 tokens | A2. 2D fighter
42 A3 | lines 46-53 | 181 tokens | A3. Run-and-gun
42 A4 | lines 54-63 | 184 tokens | A4. Blade action
42 A5 | lines 64-71 | 179 tokens | A5. Castle or run
42 A6 | lines 72-79 | 178 tokens | A6. Monster RPG
42 A7 | lines 80-89 | 238 tokens | A7. 3D sword adventure
42 A8 | lines 90-101 | 204 tokens | A8. Online co-op
42 - | lines 102-105 | 56 tokens | Not proven
42 - | lines 106-115 | 139 tokens | Ready prompt (step 0, any arcade recipe)

43 = 43-HERO-FROM-PICTURES.md | whole file 4180 tokens | 43. A hero from pictures: one picture, cut by Python, moved by the kit
43 §1 | lines 9-21 | 196 tokens | 1. Which way
43 §2 | lines 22-37 | 561 tokens | 2. Way A, step by step
43 §3 | lines 38-49 | 334 tokens | 3. Way B: a picture that is already there
43 §4 | lines 50-63 | 334 tokens | 4. Way C: a picture for each pose
43 §5 | lines 64-77 | 255 tokens | 5. Faults and answers
43 §6 | lines 78-144 | 1036 tokens | 6. Moving the hero in Godot
43 §7 | lines 145-171 | 638 tokens | 7. When he moves and something looks wrong
43 §8 | lines 172-177 | 170 tokens | 8. What was measured
43 §9 | lines 178-190 | 438 tokens | 9. A painted 3D hero from numbers, with bones

44 = 44-GODOT-TOOLS-FOR-AI.md | whole file 1385 tokens | 44. The Godot tools: how an AI sees, plays and checks a game
44 §1 | lines 5-11 | 137 tokens | 1. The way in
44 §2 | lines 12-29 | 300 tokens | 2. Which tool for which moment
44 §3 | lines 30-47 | 315 tokens | 3. The loop
44 §4 | lines 48-56 | 139 tokens | 4. When a person sits in the editor
44 §5 | lines 57-66 | 233 tokens | 5. What not to believe
44 §6 | lines 67-70 | 120 tokens | 6. Safe for the person
44 §7 | lines 71-75 | 79 tokens | 7. Not proven

45 = 45-PAINTED-DUEL-FORMULA.md | whole file 2403 tokens | 45. The painted duel adventure: the formula of a whole game
45 §1 | lines 5-15 | 245 tokens | 1. The formula on one page
45 §2 | lines 16-38 | 578 tokens | 2. The duel
45 §3 | lines 39-47 | 254 tokens | 3. The crowd
45 §4 | lines 48-55 | 177 tokens | 4. Two heroes, two buttons
45 §5 | lines 56-59 | 112 tokens | 5. The first minute
45 §6 | lines 60-67 | 175 tokens | 6. Kind to everybody
45 §7 | lines 68-77 | 342 tokens | 7. How it became good
45 §8 | lines 78-89 | 170 tokens | 8. In this order
45 - | lines 90-95 | 96 tokens | Not proven
45 - | lines 96-103 | 130 tokens | Ready prompt (steps 1 to 4)

47 = 47-PAINT-TO-3D-AND-PIXEL.md | whole file 1559 tokens | 47. Paint, 3D and pixels: one figure, three looks
47 §1 | lines 7-19 | 211 tokens | 1. The secret of the painted look
47 §2 | lines 20-36 | 329 tokens | 2. Paint to 3D: a file with bones and moves
47 §3 | lines 37-57 | 284 tokens | 3. Paint to pixels
47 §4 | lines 58-66 | 96 tokens | 4. Which look for which game
47 §5 | lines 67-88 | 362 tokens | 5. The formula of the bones, in plain words
47 - | lines 89-95 | 79 tokens | Not proven
47 - | lines 96-102 | 93 tokens | Ready prompt

48 = 48-2D-GAME-PLANS.md | whole file 33240 tokens | 2D game plans: 44 kinds
48 §1 | lines 12-48 | 801 tokens | 1. Precision platformer
48 §2 | lines 49-83 | 769 tokens | 2. Metroidvania
48 §3 | lines 84-119 | 762 tokens | 3. Action roguelite
48 §4 | lines 120-155 | 723 tokens | 4. Run-and-gun
48 §5 | lines 156-191 | 723 tokens | 5. Beat-'em-up
48 §6 | lines 192-226 | 719 tokens | 6. Shoot-'em-up (shmup)
48 §7 | lines 227-262 | 765 tokens | 7. Endless runner / auto-runner
48 §8 | lines 263-299 | 763 tokens | 8. Kart or combat racing (2D: top-down or side view)
48 §9 | lines 300-322 | 763 tokens | 9. Puzzle-platformer
48 §10 | lines 323-345 | 760 tokens | 10. Atmospheric horror platformer
48 §11 | lines 346-368 | 781 tokens | 11. Top-down action-adventure
48 §12 | lines 369-391 | 723 tokens | 12. Tower defense
48 §13 | lines 392-414 | 795 tokens | 13. Farming / life sim
48 §14 | lines 415-437 | 702 tokens | 14. Deckbuilder roguelike
48 §15 | lines 438-460 | 806 tokens | 15. Fighting game (2D, 1 vs 1)
48 §16 | lines 461-483 | 710 tokens | 16. Physics puzzle
48 §17 | lines 484-508 | 758 tokens | 17. Survivors-like (bullet heaven)
48 §18 | lines 509-533 | 763 tokens | 18. Twin-stick shooter
48 §19 | lines 534-558 | 725 tokens | 19. Stealth
48 §20 | lines 559-583 | 723 tokens | 20. Tactics RPG (grid, turn-based)
48 §21 | lines 584-608 | 777 tokens | 21. Party RPG (turn-based party battles)
48 §22 | lines 609-633 | 752 tokens | 22. Rhythm action
48 §23 | lines 634-658 | 725 tokens | 23. Tile-matching puzzle (match-3 / falling blocks)
48 §24 | lines 659-683 | 729 tokens | 24. City builder / management
48 §25 | lines 684-708 | 792 tokens | 25. Visual novel / narrative adventure
48 §26 | lines 709-734 | 779 tokens | 26. Arcade sports
48 §27 | lines 735-760 | 804 tokens | 27. Co-op party game
48 §28 | lines 761-786 | 777 tokens | 28. Side-view tactics shooter
48 §29 | lines 787-812 | 751 tokens | 29. Creature-collecting RPG
48 §30 | lines 813-838 | 748 tokens | 30. Studio / business management sim
48 §31 | lines 839-864 | 795 tokens | 31. 2D soulslike
48 §32 | lines 865-890 | 734 tokens | 32. Survival scavenger
48 §33 | lines 891-916 | 738 tokens | 33. Arena bomber (grid maze bombs)
48 §34 | lines 917-942 | 757 tokens | 34. Classic arcade (snake, brick breaker, paddle ball, one-tap flyer)
48 §35 | lines 943-968 | 754 tokens | 35. Idle / clicker
48 §36 | lines 969-994 | 754 tokens | 36. Classic board and card games (chess, checkers, solitaire, memory)
48 §37 | lines 995-1020 | 733 tokens | 37. Quiz and word games
48 §38 | lines 1021-1046 | 694 tokens | 38. Point-and-click adventure (hidden objects, escape room)
48 §39 | lines 1047-1072 | 779 tokens | 39. Digging and building sandbox (side view world of blocks)
48 §40 | lines 1073-1098 | 709 tokens | 40. Cooking / serving against the clock
48 §41 | lines 1099-1125 | 724 tokens | 41. Small real-time strategy
48 §42 | lines 1126-1151 | 691 tokens | 42. Ball and aim games (mini golf, pool, pinball)
48 §43 | lines 1152-1177 | 675 tokens | 43. Virtual pet
48 §44 | lines 1178-1204 | 738 tokens | 44. Side-view hack-and-slash

49 = 49-ELEMENT-HANDS.md | whole file 1948 tokens | 49. Hands that turn into ice, water, fire, earth, wind or light
49 §1 | lines 7-43 | 685 tokens | 1. Use it
49 §2 | lines 44-62 | 495 tokens | 2. What makes it strong
49 §3 | lines 63-70 | 135 tokens | 3. Another ice, or a seventh matter
49 §4 | lines 71-74 | 85 tokens | 4. Pixel heroes
49 §5 | lines 75-81 | 132 tokens | 5. Check it with your eyes
49 §6 | lines 82-94 | 270 tokens | 6. What goes wrong
49 - | lines 95-97 | 29 tokens | Not proven
```
