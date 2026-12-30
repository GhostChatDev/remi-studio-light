# Ship checklist

What you need to release on Steam, Google Play and the App Store, plus what players expect in every game. **Store rules, sizes and fees change often: always check the store's own current pages before you submit.** The numbers below were right when written; treat them as a starting list.

Ghost Code can prepare builds, icons, text and files. **You** must create store accounts, pay fees, sign builds, fill in rating and privacy forms, and press submit.

---

## 1. Every platform: the game itself
- [ ] Plays start to finish with no crash: every level loaded by the smoke test and played by a human.
- [ ] 60 fps on the weakest target (mid-range phone, Steam Deck); no long freezes when loading.
- [ ] Pause works everywhere; the game pauses when it loses focus or goes to the background.
- [ ] Saves work; a broken save does not crash; quitting mid-level loses at most a checkpoint.
- [ ] Version number shown in the main menu.
- [ ] Credits screen: team, tools, fonts, sounds, music, plugins with their licences (CREDITS.md).
- [ ] No placeholder art, text or sound left (search for "TODO", "placeholder", "test").
- [ ] No debug overlay or cheat keys open in release builds.
- [ ] No secrets in the build or repo (keys, keystores, passwords).

## 2. Settings players expect
- [ ] **Controls:** remap keyboard and controller; reset to default.
- [ ] **Audio:** Master, Music, SFX sliders (0% truly mutes).
- [ ] **Video (PC):** fullscreen / windowed / borderless, V-Sync, resolution or scale (pixel art: integer scale), frame cap.
- [ ] **Screen shake** slider and **flashes** on/off.
- [ ] **Vibration** on/off.
- [ ] **Language** (even if only English now).
- [ ] Settings save and load.

## 3. Accessibility (cheap, players love it)
- [ ] Text size option, or text at least about 24 px at 1080p (bigger on phones).
- [ ] Subtitles for any voice, with speaker names.
- [ ] Never color alone to tell things apart (shapes, icons, patterns too).
- [ ] Hold-to-press actions can be toggles; mashing can be holds.
- [ ] An assist option if it fits the game: slower game speed (70-90%), extra health, skip a hard section. Free, no shame message.
- [ ] Reduce motion: less shake, no flashes, no camera rotation.
- [ ] Flashing lights: no full-screen flashes faster than 3 per second; a warning at start if there are strong flashes.
- [ ] Menus fully usable with only a controller, only a keyboard, only touch.

## 4. Controllers and glyphs
- [ ] Xbox, PlayStation and Switch Pro pads tested (or "not checked" written down).
- [ ] Button prompts show the right picture for the device in use and switch when the player changes device.
- [ ] Menus navigable with d-pad and stick; a visible focus outline; Back/B always goes back.
- [ ] Unplugging a controller pauses the game.
- [ ] Steam Deck: everything works with built-in controls; text readable at 1280x800; the on-screen keyboard appears for text entry.

## 5. Crash-free test (before every store build)
- [ ] Smoke test passes on the release export settings.
- [ ] Every level loaded and finished at least once (human or playtest tool).
- [ ] 30-minute session with no rising memory (watch the debug monitor) and no slowdown.
- [ ] Quit and resume at every kind of moment: mid-jump, mid-cutscene, in a menu, during a save.
- [ ] Fresh install with no save; an old save from the last version.
- [ ] Phone: rotate, background, phone call or alarm, low battery mode, airplane mode.
- [ ] All three input types, mashing all buttons at once.

---

## 6. Steam
- [ ] Steamworks partner account and the Steam Direct fee per game (USD 100 when written, returned after some sales). There is a waiting time (30 days when written) between paying and being allowed to release: pay early.
- [ ] Tax and bank info done in Steamworks (you do this, never Ghost Code).
- [ ] **Store page** live as "Coming Soon" early (at least 2 weeks before release is required; months is better to collect wishlists).
- [ ] **Capsule art** (check current sizes in Steamworks; when written): header 920x430, small 462x174, main 1232x706, vertical 748x896, library capsule 600x900, library hero 3840x1240, library logo (transparent PNG), page background optional. The game's name must be readable on small capsules.
- [ ] **Screenshots:** at least 5, 1920x1080, real gameplay (no fake art), no text-heavy menus.
- [ ] **Trailer** (see section 9).
- [ ] **Description:** short (about 300 characters) and long; tags (choose them carefully: they decide who sees you); supported languages; controller support level ("full controller support" only if it is true).
- [ ] **Content survey** (mature content questions) filled honestly.
- [ ] **System requirements** (minimum and recommended).
- [ ] Builds uploaded per platform (Windows, macOS, Linux) through Steamworks tools; a test branch first.
- [ ] Achievements, Steam Cloud (Auto-Cloud on the save folder), Steam Input default config.
- [ ] Review: Valve checks the store page and the build before launch; plan for a few days.
- [ ] Optional: a free demo (great for wishlists), Steam Next Fest.

## 7. Google Play (Android)
- [ ] Google Play developer account (one-time fee, USD 25 when written). New personal accounts may have to run a closed test with a group of testers for some days before production: check the current rule.
- [ ] An `.apk` from `games.mjs android` is for phones, itch.io and testers, not for the Play Store. The store wants an `.aab`: Godot, Project, Install Android Build Template, then an export with Gradle. That needs the Android SDK, whose terms you accept yourself. Our tool does not make it yet.
- [ ] Build: signed `.aab`; target API level meets Google's current requirement; 64-bit (arm64-v8a).
- [ ] **Store listing:** app icon 512x512 PNG, feature graphic 1024x500, 2-8 screenshots per device type (phone, tablet), short description (80 characters), full description (up to 4,000 characters).
- [ ] **Content rating:** the IARC questionnaire in the Play Console (answer honestly: violence, fear, in-app purchases).
- [ ] **Data safety form:** what data the game collects (if no ads, no analytics, no accounts: say so).
- [ ] **Privacy policy** URL, even if you collect nothing (a simple page saying so).
- [ ] **Ads:** declare if the game has ads. Ads never in the middle of play, never for kids' audiences without the right settings.
- [ ] **Target audience:** if kids are part of the audience, extra "Families" rules apply. Easiest: target 13+ unless the game is made for kids.
- [ ] In-app purchases only through Google Play Billing.

## 8. App Store (iPhone and iPad)
- [ ] Apple Developer Program (USD 99 per year when written), and a Mac with Xcode to build and upload. `node tools/apps/games.mjs ios` makes the Xcode project, on any computer.
- [ ] **App icon** 1024x1024 (no transparency, no rounded corners: Apple rounds them).
- [ ] **Screenshots** for the largest iPhone size Apple asks for now (and iPad if the game runs on iPad). Check the current required sizes in App Store Connect.
- [ ] **Age rating** questionnaire in App Store Connect.
- [ ] **App Privacy** ("nutrition label"): what data is collected. Privacy policy URL.
- [ ] **In-app purchases** only through Apple's system; a "Restore Purchases" button for non-consumable unlocks.
- [ ] **Loot boxes:** if any random paid item exists, the odds must be shown before buying. Better: don't have them (see 10).
- [ ] TestFlight beta first. App Review takes from a day to a week; reasons for rejection are written in the reply.
- [ ] Controllers: iOS supports Xbox, PlayStation and MFi pads; touch must still work for players without one.

## 9. Trailer tips
- **Length:** 30-90 seconds. The first 5 seconds show gameplay, not logos.
- **Order:** hook (the best moment), the core loop (what you do), variety (places, enemies, a boss), the feeling, the title and "Wishlist now" / platforms.
- **Real gameplay only**, captured at 1080p 60 fps (or 4K for Steam), with UI clean. Say "in-game footage" if any part is staged.
- Use the game's own music and sounds (licensed for the trailer too).
- Show controller-only play for Steam Deck viewers.
- Make a 15-second vertical cut for phones and social media.
- Thumbnail/first frame: the hero in action, readable at small size.

## 10. Launch week
- [ ] Builds approved on every store you launch on.
- [ ] Prices set per region (stores suggest regional prices). Launch discount on Steam: 10-20% is common.
- [ ] A press kit page: description, screenshots, trailer, logo, contact.
- [ ] A place for bug reports (a simple email or a community page).
- [ ] A day-one patch plan: who fixes what, how fast.
- [ ] Back up the repo, the keystore (Android) and the signing certificates (Apple) in a safe place. **A lost Android upload key is a big problem.**
