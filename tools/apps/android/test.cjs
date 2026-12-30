#!/usr/bin/env node
/* The page out of the finished APK, with bridge.js, in Chromium as a phone. The Java side is played by a stand-in with the same names, so this says nothing about Main.java or a real phone.
     node tools/apps/android/test.cjs <Remi-Studio.apk> <folder for pictures>          Needs playwright with chromium. */
'use strict';
const fs = require('fs'), path = require('path'), { chromium } = require('playwright');
const [APK, SHOTS] = process.argv.slice(2).map((a) => path.resolve(a)), HOME = 'https://remi.localhost/', wait = (ms) => new Promise((r) => setTimeout(r, ms));
const TYPES = { html: 'text/html', js: 'text/javascript', css: 'text/css', svg: 'image/svg+xml', png: 'image/png', webp: 'image/webp', jpg: 'image/jpeg', woff2: 'font/woff2', txt: 'text/plain', json: 'application/json', wasm: 'application/wasm' };
let red = 0; const check = (ok, what) => { console.log((ok ? 'PASS: ' : 'FAIL: ') + what); if (!ok) red++; };

(async () => {
  const { rows } = await import('../games/fetch.mjs'), zlib = require('zlib'), apk = fs.readFileSync(APK), inside = new Map();
  for (const r of rows((a, b) => apk.subarray(a, b), apk.length)) if (r.name.startsWith('assets/page/')) inside.set(r.name.slice(12), r);
  const get = (r) => { const from = r.at + 30 + apk.readUInt16LE(r.at + 26) + apk.readUInt16LE(r.at + 28), body = apk.subarray(from, from + r.packed); return r.way ? zlib.inflateRawSync(body) : body; };
  const java = fs.readFileSync(path.join(__dirname, 'Main.java'), 'utf8'), bridge = fs.readFileSync(path.join(__dirname, 'bridge.js'), 'utf8');
  const called = [...new Set([...bridge.matchAll(/native\.(\w+)\(/g)].map((m) => m[1]))].sort(), offered = [...java.matchAll(/@JavascriptInterface public (?:synchronized )?\w+ (\w+)\(/g)].map((m) => m[1]).sort();
  check(called.join() === offered.join(), `both sides know the same words: ${called.join(', ')}`);
  check(!inside.has('sw.js') && inside.has('bridge.js') && inside.has('licences.txt'), `${inside.size} files of the page are in the app`);

  fs.mkdirSync(SHOTS, { recursive: true });
  const browser = await chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] }), errors = [], outside = [], missing = [];
  const open = async (width, height, context) => {
    context = context || await browser.newContext({ viewport: { width, height }, deviceScaleFactor: 2, isMobile: true, hasTouch: true, userAgent: 'Mozilla/5.0 (Linux; Android 14; K; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/137.0.0.0 Mobile Safari/537.36' });
    const page = await context.newPage(); page.on('pageerror', (e) => errors.push(String(e)));
    await page.route('**/*', (route) => {
      const url = new URL(route.request().url()); if (url.origin + '/' !== HOME) { outside.push(url.href); return route.abort(); }
      const name = decodeURIComponent(url.pathname).slice(1) || 'index.html', r = inside.get(name); if (!r) { missing.push(name); return route.fulfill({ status: 404, body: '' }); }
      return route.fulfill({ status: 200, contentType: TYPES[name.split('.').pop()] || 'application/octet-stream', headers: { 'cache-control': 'no-store' }, body: get(r) });
    });
    await page.addInitScript(() => {
      const Real = AudioContext, heard = window.heard = []; window.AudioContext = class extends Real { constructor(...a) { super(...a); heard.push(this); } };
      // How loud is what reaches the speaker? A listener on every way there. A sound whose clock stands still makes nothing.
      const join = AudioNode.prototype.connect, ears = []; AudioNode.prototype.connect = function (to, ...more) { if (to instanceof AudioDestinationNode) { const ear = to.context.createAnalyser(); ear.fftSize = 2048; join.call(this, ear); ears.push(ear); } return join.call(this, to, ...more); };
      window.loudest = async (ms) => { let top = 0; const some = new Float32Array(2048), end = performance.now() + ms, at = new Map(ears.map((e) => [e, e.context.currentTime])); while (performance.now() < end) { await new Promise((r) => setTimeout(r, 40)); for (const e of ears) { const t = e.context.currentTime; if (t === at.get(e)) continue; at.set(e, t); e.getFloatTimeDomainData(some); for (const v of some) top = Math.max(top, Math.abs(v)); } } return top; };
      // The app in the back, as far as a page can see it: hidden, and no picture is asked for any more.
      const frame = window.requestAnimationFrame.bind(window), late = []; let hidden = false; window.requestAnimationFrame = (f) => hidden ? (late.push(f), 0) : frame((t) => hidden ? late.push(f) : f(t));
      Object.defineProperty(Document.prototype, 'hidden', { get: () => hidden }); Object.defineProperty(Document.prototype, 'visibilityState', { get: () => hidden ? 'hidden' : 'visible' });
      window.back = (on, quiet) => { hidden = on; if (!quiet) document.dispatchEvent(new Event('visibilitychange', { bubbles: true })); if (!on) late.splice(0).forEach((f) => frame(f)); };
      const did = window.did = [], files = window.files = {}, parts = {};
      window.RemiNative = { piece(id, name, text, last) { if (window.fullPhone) return 'not saved: full'; (parts[id] = parts[id] || []).push(text); if (last) { files[name] = parts[id]; delete parts[id]; } return ''; }, drop(id) { delete parts[id]; did.push(['drop']); },
        copy(t) { did.push(['copy', t]); return true; }, share(a, b) { did.push(['share', a, b]); return true; }, open(u) { did.push(['open', u]); }, full(on) { did.push(['full', on]); }, turn(w) { did.push(['turn', w]); }, look(c, d) { did.push(['look', c, d]); } };
    });
    await page.goto(HOME + 'index.html'); return page;
  };
  const ready = (page) => page.waitForFunction(() => window.Remi && Remi.app && Remi.game.running() && !document.body.classList.contains('loading'), null, { timeout: 120000 });
  const did = (page, what) => page.evaluate((w) => did.filter((d) => d[0] === w), what), playing = (page) => page.evaluate(() => document.body.classList.contains('playing'));
  const file = async (page, end) => { await page.waitForFunction((e) => Object.keys(files).some((f) => f.endsWith(e)), end, { timeout: 180000 }); const [name, parts] = await page.evaluate((e) => Object.entries(files).find(([f]) => f.endsWith(e)), end); return { name, pieces: parts.length, bytes: Buffer.concat(parts.map((p) => Buffer.from(p, 'base64'))) }; };
  const names = (zip) => rows((a, b) => zip.subarray(a, b), zip.length).map((r) => r.name);
  try {
    console.log('\n--- held upright, 360 wide'); const page = await open(360, 740); await ready(page); await wait(1500); await page.screenshot({ path: path.join(SHOTS, 'app-upright.png') });
    check(await page.evaluate(() => isSecureContext && document.documentElement.scrollWidth <= 360), 'a safe address, nothing sticks out'); check(await page.evaluate(() => document.getElementById('device').hidden), 'no "Put Remi on this device": he is there');
    check((await did(page, 'look')).pop()[1] === '#fff6e4', 'the bars take the colour of the page');
    await page.evaluate(() => Remi.app.set({ name: 'Moss Bell' })); await wait(900);

    console.log('\n--- play and back'); await page.locator('#play').tap(); await wait(1200); check(await playing(page) && (await did(page, 'full')).pop()[1] === true && (await did(page, 'turn')).pop()[1] === 'landscape', 'play fills the glass and turns it sideways');
    await page.setViewportSize({ width: 740, height: 360 }); await wait(1500); await page.screenshot({ path: path.join(SHOTS, 'app-play.png') }); check(await page.evaluate(() => Remi.app.game().mode) === 'play', 'turned while one plays: the game goes on');
    check(await page.evaluate(() => remiBack()) && !await playing(page) && (await did(page, 'full')).pop()[1] === false && (await did(page, 'turn')).pop()[1] === '', 'back leaves the game, and the phone may turn again');
    await wait(500); await page.screenshot({ path: path.join(SHOTS, 'app-sideways.png') }); check(await page.evaluate(() => remiBack()) === false, 'back with nothing open: the app goes to the back');
    await page.setViewportSize({ width: 360, height: 740 }); await wait(500); await page.locator('#menu').tap(); await wait(400); check(await page.evaluate(() => remiBack() && !document.body.classList.contains('menuOpen')), 'back closes the menu');

    check(await page.evaluate(() => heard.some((c) => c.state === 'running')), 'the sound runs');

    console.log('\n--- Home while one plays'); const loud = (ms) => page.evaluate((n) => loudest(n), ms), mode = () => page.evaluate(() => Remi.app.game().mode);
    await page.locator('#play').tap(); await wait(1500); const first = await loud(3000); check(first > 0.01 && await mode() === 'play', `the music plays: ${first.toFixed(3)}`);
    for (const [who, go] of [['the page notices it', (on) => back(on)], ['Main.java says it', (on) => { back(on, true); window.remiAway && remiAway(on); }]]) {
      await page.evaluate(go, true); await wait(400); let l = await loud(6000); check(l === 0, `${who}: silence for 6 s (${l.toFixed(3)})`);
      await page.evaluate(() => heard.forEach((c) => c.resume())); l = await loud(1500); check(l === 0, 'also when the engine asks for sound meanwhile');
      await page.evaluate(go, false); await wait(1200); check(await mode() === 'pause', 'back again: the game stands in its pause'); await page.screenshot({ path: path.join(SHOTS, 'app-again.png') });
      await page.evaluate(() => Remi.game.send({ do: 'play' })); await wait(700); l = await loud(3000); check(l > 0.01 && await mode() === 'play', `and goes on with music: ${l.toFixed(3)}`);
    }
    await page.evaluate(() => { for (const on of [true, false, true, false]) back(on); }); await wait(1500); check(await page.evaluate(() => heard.every((c) => c.state === 'running')) && await mode() === 'pause', 'gone and back twice in a moment: sound runs, one pause');
    await page.evaluate(() => remiBack()); await wait(800); check(!await playing(page), 'out of the game'); await page.evaluate(() => back(true)); await wait(300); const still = await loud(2000); await page.evaluate(() => back(false)); await wait(1000);
    check(still === 0 && await mode() !== 'pause', 'gone while one builds: silence, and no pause menu waits');

    console.log('\n--- files'); await page.evaluate(() => Remi.app.open('keep')); await wait(500); await page.getByText('Save the file', { exact: true }).tap(); let f = await file(page, '.remi.json'); check(f.name === 'moss-bell.remi.json' && JSON.parse(f.bytes).name === 'Moss Bell', 'the file of the game');
    await page.screenshot({ path: path.join(SHOTS, 'app-keep.png') });
    await page.locator('#zipIt').tap(); f = await file(page, 'moss-bell.zip'); check(f.pieces > 3 && names(f.bytes).includes('index.html') && f.bytes.equals(Buffer.from(await page.evaluate(() => { let s = ''; const b = Remi.lastZip; for (let i = 0; i < b.length; i += 30000) s += String.fromCharCode(...b.subarray(i, i + 30000)); return btoa(s); }), 'base64')), `the game as a page: ${(f.bytes.length / 1e6).toFixed(1)} MB in ${f.pieces} pieces, each byte as it was`);
    await page.locator('#projectIt').tap(); f = await file(page, '-godot.zip'); check(names(f.bytes).some((n) => n.endsWith('project.godot')), `the whole project: ${(f.bytes.length / 1e6).toFixed(1)} MB`);
    await page.evaluate(() => { const a = document.createElement('a'); a.download = 'picture.png'; a.href = document.createElement('canvas').toDataURL(); document.body.append(a); a.click(); }); f = await file(page, 'picture.png'); check(f.bytes.subarray(1, 4).toString() === 'PNG', 'a picture from a data address');
    const before = (await did(page, 'drop')).length; await page.evaluate(() => { fullPhone = true; Remi.share.down('no.txt', new Blob(['x'])); }); await wait(500); check((await did(page, 'drop')).length === before + 1 && await page.evaluate(() => !files['no.txt']), 'a full phone: nothing half is left');
    const [pick] = await Promise.all([page.waitForEvent('filechooser'), page.getByText('Open a file', { exact: true }).tap()]); await pick.setFiles({ name: 'a.remi.json', mimeType: 'application/octet-stream', buffer: Buffer.from(await page.evaluate(() => Remi.share.text(Object.assign({}, Remi.app.now(), { name: 'Fern Hill' })))) });
    await page.waitForFunction(() => Remi.app.now().name === 'Fern Hill', null, { timeout: 20000 }); check(true, 'a file can be opened, also when the phone does not know its kind');

    console.log('\n--- words out'); await page.evaluate(() => Remi.app.open('keep')); await wait(300); await page.getByText('Copy the text', { exact: true }).tap(); await wait(400); check(JSON.parse((await did(page, 'copy')).pop()[1]).name === 'Fern Hill', 'copy');
    await page.getByText('Send to a friend', { exact: true }).tap(); await wait(600); const web = await page.evaluate(() => Remi.sizes.web || ''), sent = (await did(page, 'share')).pop();
    check(web ? sent[2].includes(web + '#game=') : !sent && /can make no link/.test(await page.locator('#says').textContent()), web ? 'a link to the website goes to the share sheet' : 'without a website he says that he can make no link');
    await page.evaluate(() => { Remi.sizes.web = 'https://example.com/remi/'; }); await page.getByText('Send to a friend', { exact: true }).tap(); await wait(600); check(/^I made a small game: Fern Hill.*\nhttps:\/\/example\.com\/remi\/#game=/.test((await did(page, 'share')).pop()[2]), 'with one the link leads there, never into the app');
    check(await page.evaluate(() => window.open('https://example.com/a') === null) && (await did(page, 'open')).pop()[1] === 'https://example.com/a', 'a new tab is a thing for the browser of the phone');

    console.log('\n--- closed and opened'); await page.waitForTimeout(700); const other = await open(0, 0, page.context()); await page.close(); await ready(other); check(await other.evaluate(() => Remi.app.now().name) === 'Fern Hill', 'the game is there');
    await other.setViewportSize({ width: 740, height: 360 }); await wait(700); check(await other.evaluate(() => document.documentElement.scrollWidth <= 740), 'opened sideways'); await other.locator('#menu').tap().catch(() => {}); await other.evaluate(() => document.getElementById('theme').click()); await wait(400); check((await did(other, 'look')).pop()[2] === true, 'dark: the bars know it'); await other.screenshot({ path: path.join(SHOTS, 'app-dark.png') });
    check(!outside.length, 'nothing was asked of the internet ' + outside); check(!missing.length, 'nothing was missing ' + missing); check(!errors.length, 'no error ' + errors);
  } catch (e) { check(false, e.stack); } finally { await browser.close(); }
  console.log(red ? `\n${red} RED` : '\nALL GREEN'); process.exitCode = red ? 1 : 0;
})();
