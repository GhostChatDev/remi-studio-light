# Store page and trailer

How people find the game and decide to try it: pictures, a trailer, words, tags, a demo, a small community. 09 lists what each store **requires** (sizes, forms, fees, the launch-week basics); this chapter is about making those things **good and honest**.

**Rules:**
1. **Sizes and limits change.** 09 has the sizes known when it was written. Before you make any picture or text, check each store's own current page (Steamworks, Google Play Console, App Store Connect).
2. **Real gameplay only.** Every screenshot and trailer shot comes from the real game. No fake art passed off as gameplay, no claims we cannot prove (07 step 16).
3. **Our own words.** Never name another game to sell ours ("like [famous game]"): see 10. Describe the feeling instead.
4. **No numbers we don't have.** This chapter gives no market statistics on purpose. Trust your own data (wishlists, demo players) over numbers from the internet.
5. **Ghost Code prepares, you decide and publish.** Prices, store forms and posts are yours (PROJECT-INSTRUCTIONS rule 8).

---

## 1. Capsules, icons and screenshots

| Picture | What makes it work |
|---|---|
| Capsules / header / feature graphic | The title readable at the **smallest** size it is shown (look at it at about 25%). The hero doing the main action. The genre clear at a glance. Few, big shapes. Made from the game's own art (STYLE-LOCK), at the store's size. |
| Phone app icon | One shape (the hero's head, the key object), no text, no tiny details. Must read at about 48 px. Apple rounds the corners itself (09). |
| Screenshots | The first one shows the **core action**. Each one shows something different: a new place, a boss, a big moment, the map or build screen. The HUD on (it shows it is a game), no menus, no debug text. |
| Library / logo art | The logo on a transparent PNG; the key art without text, so the store can lay it out. |

- Keep store art out of the game: `store/` with an empty `.gdignore` (13 section 1). Name files by store and size (`store/steam/header_920x430.png`) so a size change is easy to spot.
- Pixel art: capture at the base size and scale up by a whole number with nearest-neighbor. Never blurry.

**A screenshot key** (debug and playtest builds only):
```gdscript
# autoload/game.gd (part)
func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event.is_action_pressed("debug_screenshot"):    # F12
		var img := get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute("user://screenshots")
		img.save_png("user://screenshots/shot_%d.png" % int(Time.get_unix_time_from_system()))
```
Add a **hide HUD** key and a **free camera** key (move and zoom the camera while the game is paused) for clean shots.

---

## 2. The first 5 seconds of a trailer

09 section 9 has the trailer basics. The first 5 seconds decide if someone keeps watching:
- **Second 0 is gameplay:** the hero doing the core action. No logo, no studio name, no fade from black.
- **By second 5** the viewer knows: the genre, the main verb, the look, and the one thing that is different about this game (17's "special" line).
- **Sound from frame 1:** the music's strongest part and the game's own sound effects.
- **Test:** show only the first 5 seconds to someone, with the sound off. Ask: "What do you do in this game?" If they can't say, cut a clearer shot.

---

## 3. A 30-60 second trailer: the shot list

| Time (60 s cut) | Shot | Notes |
|---|---|---|
| 0-5 s | The hook: the best 2-3 seconds of play, then the core action again | no title yet |
| 5-15 s | The core loop: what you do, minute to minute | 3-4 shots, 2-4 s each |
| 15-25 s | The special thing (the mechanic that makes it ours) | let it breathe: one longer shot |
| 25-40 s | Variety: new places, enemies, a boss glimpse, the map or build screen | quick cuts on the music's beat |
| 40-50 s | The build-up: the hardest, busiest moments | faster cuts, louder music |
| 50-55 s | Title card: the logo on key art | |
| 55-60 s | Platforms, "Wishlist now" or the release date, the store logo if the store allows | check each store's rules for its logo |

- **30 s cut:** keep 0-15, the special thing, 5 s of build-up, the title and the ending card.
- **15 s vertical cut (9:16)** for phones and social posts (09 section 9): the hero centered, bigger, title at the end.
- **A 5-10 s loop** (a GIF or short video) of the special thing, for posts and the devlog.
- **Capture 3-4 times more footage than you use.** Play the shots on purpose: plan each one in the list, then record it several times.

**Capturing with Godot's Movie Maker mode:** Godot 4 can write a perfect video of the game, every frame at a steady frame rate, even if the computer is slow (Movie Maker mode, in the editor's top bar or with the `--write-movie` command-line option and a file name). It writes an AVI video or a series of PNG pictures with a WAV sound file. It needs a real screen: **you** run it on your computer, not the headless checks. Then edit the clips in any video editor.

---

## 4. Writing the store description

**Short description** (the store's limit: 09 lists the ones known when written):
```
{Genre in plain words} where you {main verb} {the special thing}. {One line of feeling or setting}.
```
Example (an idea from 17): "A precision platformer where you are a candle flame: every hit melts you shorter, so your jumps shrink but new gaps open."

**Long description**, in this order:
1. **The hook** in one or two sentences (the same promise as the trailer's first 5 seconds).
2. **3-6 key features** as short lines that start with a verb: "Melt, shrink and squeeze through 60 handmade rooms."
3. **What is in it, only true numbers** from the game's own data: levels, bosses, hours for a first play (from playtests, 14), modes.
4. **Accessibility options** (15) and **controls**: keyboard, controller, touch, Steam Deck, only what is true and tested.
5. **Languages** (only finished ones).
6. A **closing line** with the feeling, not a superlative.

Never: "best", "revolutionary", "the next [famous game]", fake review quotes, features that are not in the build. Write in plain words; translate only with the game (12 section 8).

---

## 5. Tags

Stores let you pick tags (or categories) from their own list; the current limits are on their pages.
- **Order:** the main genre first, then the sub-genre or flavor, then features (controller, co-op, local multiplayer), then mood and art (pixel art, cozy, dark).
- **Learn the words:** look at the tags of 5-10 small games that are like ours in genre and feeling. Use the words players use.
- **Honest tags only.** A tag that brings the wrong players brings disappointed players and bad reviews.
- Check again after launch: players may add tags too, on some stores.

---

## 6. A press kit

One page (or one folder link) with everything a writer or video maker needs, in `store/press/`:
- [ ] **Fact sheet:** title, developer, release date (or "coming"), platforms, price (when decided), languages, website, press email.
- [ ] Short and long description (section 4).
- [ ] 6-10 screenshots (full size), the trailer (link and download), 2-3 GIFs.
- [ ] Logo (transparent PNG), key art without text, the app icon.
- [ ] A few lines about the team (as much or as little as the owner wants to share).
- [ ] Credits (from CREDITS.md) and a line on AI-made content if any (10 section 2).
- [ ] **Video policy:** may people stream the game and earn money from videos? Say yes or no clearly (and check that the music licence allows it, 05).

---

## 7. A demo and a festival plan

**The demo** is the best 15-30 minutes of the game: usually the start, right after the step 11 stop point in 07.
- It ends on a **high moment** (after the first boss, at a cliffhanger) with an end screen: what the full game adds, and a button to the store page (`OS.shell_open(url)`; check each store's rules for links).
- **One project, two builds:** a `demo` custom feature in its own export preset; the game checks `OS.has_feature("demo")` to lock the rest. Never a separate copy of the code.
- Demo saves can carry over into the full game if the save format allows (08 section 9): players like it.
- The playtest log (14 section 3) stays off in the public demo. Ask players for feedback with a link instead (a simple form or email).

**Festivals and events:** online festivals on the stores (Steam runs Next Fest a few times a year, with sign-up dates well before: check Steamworks), online showcases, game jams, local meetups and game events. Each one wants a demo and a trailer.

**A plan many small teams use** (move the dates to fit your game):

| When | What |
|---|---|
| As soon as the vertical slice is fun (07 step 6) | Store page live as "Coming soon" (09: it must be live a minimum time before release). Start the devlog. |
| A few months before release | The demo out; a festival if one fits; the trailer updated with demo footage. |
| 4-6 weeks before | The release date announced; the press kit ready; keys sent to writers and video makers (through each store's own key tools). |
| Launch week | Section 11. |

---

## 8. Wishlist basics

- A **wishlist** (Steam) or a **pre-registration** (some phone stores) is a player saying "tell me when this is out". Steam tells people who wishlisted a game when it releases and when it goes on sale.
- Wishlists come from people **seeing** the game: the store page, the demo, festivals, the trailer, devlog posts with a GIF, and every post linking to the store page.
- Steamworks shows your own wishlist numbers. Watch which posts and events move them; do more of what works for *your* game.
- **Never** buy wishlists, use fake accounts, or trade wishlists for rewards. It breaks store rules and gives you false numbers.

---

## 9. Price thinking

10 section 6 is the money rule book (no pay-to-win, no loot boxes, real prices). Ghost Code never sets prices: **you** decide (PROJECT-INSTRUCTIONS rule 8).
1. List 5-10 games like ours (genre, length, polish) and their prices. Be honest about where ours fits.
2. Price for the game as it is, not for the hours it took to make.
3. A demo is a better answer to "too expensive?" than a lower price.
4. Use the store's suggested regional prices (09 section 10). Plan sales calmly; don't cut the price right after launch on people who just paid full price.
5. **Phones:** a paid game, or free with **one** purchase that unlocks the full game. Both are fair; ads only by 10's rules.
6. Write the decision and the reasons in LAUNCH.md.

---

## 10. Community: a devlog and a small Discord

**Devlog** (every 2-4 weeks, 15 minutes to write):
- One GIF or short clip, what changed, what is next, one question to readers ("Which of these two bosses would you fight first?").
- Post it where players can follow: the store page's news or events, an itch.io devlog, your own site, and social sites you already use.
- The playtest heatmaps (11) and before-and-after GIFs make good posts.

**A small Discord** (or any forum):
- Few channels: `announcements`, `general`, `bug-reports`, `screenshots`. Rules pinned: kind, no spoilers outside a spoiler channel, no personal data.
- **You** moderate, with a friend if possible. Turn on the platform's safety settings. Discord and similar services have their own minimum ages: follow them.
- Bug reports: thank, ask for the version (shown in the main menu, 09) and the device, then write a test and fix it (07 "After launch").
- Don't collect players' data for marketing without asking (10 section 7).

---

## 11. Launch-week checklist

09 section 10 has the store side (builds approved, prices, a bug-report place, backups). The people side:

**2 weeks before**
- [ ] Store page final: description, tags, screenshots and trailer show the release build.
- [ ] The trailer's end card shows the release date.
- [ ] Press kit updated; keys sent to writers and video makers who cover games like ours.
- [ ] Launch devlog post and community announcement written, not yet posted.

**The day before**
- [ ] Release builds installed from the store on a PC, a Steam Deck and a phone (or "not checked" written down).
- [ ] A hotfix plan: who builds, who tests, how a patch is uploaded (STORE-BUILD.md from 07 step 15).

**Launch day**
- [ ] Press the release button(s). Check the store page shows "available" and the price is right in a few regions.
- [ ] Post the devlog, the Discord announcement and the 15 s vertical clip.
- [ ] Read every bug report; reply to each with thanks. Write each real bug as a line in BUILD-LOG.md.

**Days 2-7**
- [ ] First patch for the worst bugs: one bug = one small pull request with a test (07 "After launch").
- [ ] Answer reviews calmly and briefly, only when there is something useful to say (a fix, a tip).
- [ ] A "thank you" post with what is fixed and what is next.
- [ ] Write down what worked (posts, events, the demo) in LAUNCH.md for the next game.

---

## Ready prompt (step 16, store kit part: before the step 16 prompt in 07)
```
Build it: step 16, store kit part, for {GAME}. Read 16 and 09 sections 6-10.
- Debug and playtest builds only: F12 screenshot key, a hide-HUD key and a free camera key (16 section 1). Pixel art screenshots scaled up by a whole number.
- A "demo" export preset with the custom feature "demo"; the game stops at {DEMO END} with an end screen and a store link (16 section 7).
- store/ with an empty .gdignore, a folder per store, and store/press/ with the fact sheet (16 section 6).
- STORE-PAGE.md: short and long descriptions (16 section 4) using only true numbers counted from the game data (levels, bosses), a tag proposal in order, a 60 s trailer shot list (16 section 3) with which level and moment to record for each shot.
- A list of store picture sizes to check on each store's current page (do not guess sizes).
- Tests: the demo build cannot load content after {DEMO END}; the debug keys do nothing in a release build.
```
