# Originality and safety

Our games are **ours**. We can be inspired by a style, a genre or a feeling. We never copy another game. This protects the owner from takedowns, store rejections and lawsuits, and it makes better games: copies are always compared to the original and lose.

This is a practical guide, not legal advice. If money or a big release depends on a question here, ask a lawyer.

---

## 1. Style vs copy

| OK: inspired by | NOT OK: a copy |
|---|---|
| A genre (metroidvania, kart racing, survivors-like) | The same map, level layouts or puzzle solutions |
| A mechanic in general (double jump, drift boost, deckbuilding) | A unique, recognizable mechanic copied with its name and look |
| An art style in general (16-bit pixel, 90s cartoon, ink) | Another game's characters, creatures, logos, UI layout and icons redrawn |
| A feeling ("tight and fair", "cozy and warm") | Another game's music, sound effects or melodies, even "re-played" |
| Common words (knight, slime, ghost, racer) | Names of another game's characters, places, items, or its title (or one very close to it) |
| A tribute in a tiny easter egg you invented | Fan games using someone else's characters (even free ones get taken down) |

**Rules for Ghost Code (and for us):**
1. Never put another game's name, character name, studio name or artist name into a picture or sound prompt. Describe the look in our own words (03 has style words for this).
2. Never recreate a known level, map, boss or character "but changed a little". Design from our brief.
3. Never use another game's assets, rips, sprites, fonts, sounds or music, even as a placeholder (placeholders leak into releases).
4. Our characters must pass the **silhouette test**: fill them black. If someone says "that's [famous character]", redesign.
5. Our names must pass the **search test**: search the name with "game" and "trademark", and search the stores. If it is taken by a known game, character or brand, rename (06 section 9).
6. No real brands (car makers, drinks, shops), real people or real logos in the game.
7. "Popular examples for vibe only" in 02 are for playing and feeling the pace. Nothing from them goes into our files.

---

## 2. AI art, sound and text: using them safely
- **Check each tool's terms for commercial use.** Some tools allow selling games with what they make, some only on paid plans, some not at all. Write the tool and the plan you used in CREDITS.md for each asset group.
- **Stores may ask.** Steam asks developers to disclose AI-generated content in the game (in the content survey). Answer honestly: what was made with AI, and that you have the rights to use it.
- **No "in the style of [living artist]" prompts.** Describe the style instead. It is fairer to artists and safer for you.
- **No real people's faces or voices.** No voice clones of real actors or celebrities.
- **Check the output.** AI pictures sometimes include logos, watermarks, signatures or a known character's look. Look at every picture at full size before using it. Reject anything that looks like an existing character or contains text or a logo.
- **Edit and own it.** Clean-up by hand (palette snap, fixing hands, joining tiles) is normal and makes the art more consistent and more yours.
- **Keep the source.** Save the prompts with the assets (`art/prompts.md`) so you can show how they were made.

## 3. Fonts
- Every font has a licence. Use fonts that allow **embedding in games** and **commercial use**: the SIL Open Font License (OFL) is the most common good choice (many on Google Fonts).
- Pixel fonts: many free ones are fine for games, but check each one's licence text.
- Keep the licence file next to the font (`fonts/LICENSE_fontname.txt`) and credit it.
- Never use a font copied from another game or a system font you don't have the rights to ship.
- Pick fonts that cover the languages you will add later (accents, Cyrillic, CJK if planned).

## 4. Open-source licences for plugins and code
| Licence | What it means for a sold game |
|---|---|
| MIT, BSD, zlib, Apache 2.0 | OK. Keep the copyright and licence text (credits or a licences file). Apache also asks you to note changes. |
| MPL 2.0 | OK. Changes to those files must stay open; your game code stays yours. |
| LGPL | Careful. OK if used as a separate library players can replace; hard on phones and consoles. Ask before using. |
| GPL / AGPL | Avoid in a closed, sold game: it can require you to release your whole game's code. |
| CC BY | OK for art/sound, with credit. |
| CC BY-NC (non-commercial) | NOT OK for a game you sell or that has ads or purchases. |
| CC BY-ND (no derivatives) | Only unchanged; usually avoid. |
| CC0 / public domain | OK, no credit needed (credit anyway, it's nice). |
| No licence written | NOT OK. No licence = no permission. |

- Godot itself is MIT: put Godot's licence text in the credits or a licences screen (Godot's docs explain which texts to include, including its third-party parts).
- GodotSteam is MIT. The Steamworks SDK has its own Valve terms: follow them.
- Keep a `LICENSES.md` (or a section in CREDITS.md) listing every plugin, font, sound pack and art pack with its licence and link.

## 5. Age ratings
- **Google Play** uses IARC: answer the questionnaire in the Play Console; you get ratings for many regions at once.
- **App Store** has its own questionnaire in App Store Connect.
- **Steam** has a content survey; some regions may ask for official ratings later.
- Things that raise the rating: realistic violence, blood, fear/horror, crude humor, gambling themes, user chat, purchases. Answer honestly. A wrong answer can get the game removed.
- **Simulated gambling** (slot machines, roulette, card games for chips) raises the rating in many places, even with no real money. Our rule below avoids it.
- If the game targets kids, extra rules apply on every store (ads, data, purchases). Target 13+ unless the game is really made for children.

## 6. Fair money (house rules, always)
1. **No pay-to-win.** Money never buys power, stats, better items, wins or skipping skill checks in competitive modes. Different, not better.
2. **No casino look.** No slot machines, roulette wheels styled like a casino, spinning reels with coins, "jackpot" sounds or flashing "WIN" screens around random rewards. A random item in a race is a spinning item box, not a slot machine.
3. **No loot boxes for money.** No random rewards bought with real money or with a currency that can be bought with real money. (Some countries ban paid loot boxes; Apple and Google require shown odds. We skip the whole thing.)
4. **Show the real price.** If there is a premium currency, show its real money value near prices, or better, sell items for real money directly.
5. **No dark patterns:** no fake countdowns, no "only 2 left!", no guilt messages, no pop-up shop after a loss, no buttons designed to trick.
6. **Ads (phones only, if at all):** never during play, only at natural breaks, never forced more than about once every few minutes, and an option to remove ads with one purchase. Rewarded ads are optional, always.
7. **Kids:** no purchases aimed at kids, no ads to kids without the right settings.
8. **Cosmetics are fine:** skins, colors, trails, sold for a clear price, with no randomness.
9. **Ask the owner before any price, purchase or payment change.** Ghost Code never adds payments on its own.

## 7. Privacy and data
- Collect as little as possible. A single-player game can collect **nothing**: no accounts, no tracking, no analytics. That's the easiest privacy policy there is.
- If analytics or crash reports are added later: tell players, let them say no, and fill the store privacy forms to match.
- Saves stay on the device (and Steam Cloud / platform cloud if used).
- Never put personal data (names, emails, device ids) in URLs or logs.

## 8. Safety checklist (before launch)
- [ ] Every name searched (game title, characters, places). Nothing taken by a known game or brand.
- [ ] No asset from another game, no ripped sprites, fonts or sounds.
- [ ] CREDITS.md / LICENSES.md complete: every font, plugin, sound, music, art pack and AI tool with its licence or terms.
- [ ] No GPL code in a closed game; no NC assets in a sold game.
- [ ] AI-made content disclosed where stores ask.
- [ ] No real brands, logos or real people.
- [ ] Age rating questionnaires answered honestly.
- [ ] Money: no pay-to-win, no casino look, no paid loot boxes, real prices shown.
- [ ] Privacy policy matches what the game really does.
