'use strict';
/* tools/apps: signing, packing and naming of the apps, without Godot, without a download. Whether a whole app comes out is tried by making one. */
const test = require('node:test'), assert = require('node:assert'), crypto = require('node:crypto'), fs = require('node:fs'), os = require('node:os'), path = require('node:path');
const { spawnSync } = require('node:child_process');
const ROOT = path.join(__dirname, '../..'), at = (...p) => path.join(ROOT, 'tools/apps', ...p), load = (...p) => import('file://' + at(...p).split(path.sep).join('/'));
const FILES = [{ name: 'AndroidManifest.xml', bytes: Buffer.from('a manifest'), store: true }, { name: 'res/a.txt', bytes: Buffer.alloc(3000, 'leaf ') }, { name: 'run', bytes: Buffer.from('#!'), mode: 0o755 }];

test('a zip: every file comes out as it went in, stored ones start on whole blocks, a program stays one', async () => {
  const { zip } = await load('games/zip.mjs'), { rows, pick } = await load('games/fetch.mjs'), all = zip(FILES, { align: 4 }), part = (a, b) => all.subarray(a, b);
  const list = rows(part, all.length); assert.deepEqual(list.map((r) => r.name), FILES.map((f) => f.name));
  for (const f of FILES) assert.ok(pick(part, all.length, f.name).equals(f.bytes), f.name);
  const r = list[0]; assert.equal((r.at + 30 + all.readUInt16LE(r.at + 26) + all.readUInt16LE(r.at + 28)) % 4, 0);
  assert.ok(zip(FILES, { align: 4 }).equals(all), 'the same twice');
  const dir = all.lastIndexOf(Buffer.from('run')) - 46; assert.equal((all.readUInt32LE(dir + 38) >>> 16) & 0o777, 0o755);
});

/** Reads the block of signatures as a phone does (APK Signature Scheme v2 and v3) and says whether it holds. Written apart from sign.mjs. */
function verified(apk, id) {
  const end = apk.lastIndexOf(Buffer.from([0x50, 0x4b, 5, 6])), dir = apk.readUInt32LE(end + 16);
  if (apk.toString('latin1', dir - 16, dir) !== 'APK Sig Block 42') return null;
  const size = Number(apk.readBigUInt64LE(dir - 24)), from = dir - size - 8; let block = null;
  for (let i = from + 8; i < dir - 24;) { const n = Number(apk.readBigUInt64LE(i)); if (apk.readUInt32LE(i + 8) === id) block = apk.subarray(i + 12, i + 8 + n); i += 8 + n; }
  if (!block) return null;
  const cut = (b) => { const n = b.readUInt32LE(0); return [b.subarray(4, 4 + n), b.subarray(4 + n)]; };
  const signer = cut(cut(block)[0])[0]; let [signed, rest] = cut(signer);
  if (id === 0xf05368c0) rest = rest.subarray(8);
  const [signatures, keyRest] = cut(rest), key = cut(keyRest)[0], one = cut(signatures)[0], [digests, certRest] = cut(signed), cert = cut(cut(certRest)[0])[0], digest = cut(cut(digests)[0].subarray(4))[0];
  const tail = Buffer.from(apk.subarray(end)); tail.writeUInt32LE(from, 16);
  const pieces = [];
  for (const part of [apk.subarray(0, from), apk.subarray(dir, end), tail]) for (let i = 0; i < part.length; i += 1 << 20) { const p = part.subarray(i, i + (1 << 20)), h = Buffer.alloc(5); h[0] = 0xa5; h.writeUInt32LE(p.length, 1); pieces.push(crypto.createHash('sha256').update(h).update(p).digest()); }
  const top = Buffer.alloc(5); top[0] = 0x5a; top.writeUInt32LE(pieces.length, 1);
  const pub = crypto.createPublicKey({ key, format: 'der', type: 'spki' });
  return one.readUInt32LE(0) === 0x0103 && crypto.createHash('sha256').update(Buffer.concat([top, ...pieces])).digest().equals(digest) && crypto.verify('sha256', signed, pub, cut(one.subarray(4))[0]) && new crypto.X509Certificate(cert).publicKey.equals(pub);
}
test('an APK is signed so that a phone takes it, and one changed byte is noticed', async () => {
  const { read, sign } = await load('games/sign.mjs'), { zip } = await load('games/zip.mjs'), key = read(fs.readFileSync(at('games/test-key.pem'), 'utf8')), apk = sign(zip(FILES, { align: 4 }), key);
  for (const id of [0x7109871a, 0xf05368c0]) {
    assert.equal(verified(apk, id), true);
    const bad = Buffer.from(apk); bad[bad.indexOf('a manifest')] ^= 1; assert.equal(verified(bad, id), false);
  }
  assert.ok(sign(apk, key).equals(apk), 'signing twice changes nothing');
});
test('the key that lies here says itself that it is a test key; an own one is locked by its password', async () => {
  const text = fs.readFileSync(at('games/test-key.pem'), 'utf8'), { read, key } = await load('games/sign.mjs');
  assert.match(new crypto.X509Certificate(text.slice(text.indexOf('-----BEGIN CERTIFICATE'))).subject.replace(/\\/g, ''), /TEST KEY, KNOWN TO EVERYBODY, NOT FOR A STORE/);
  const own = key('a long word', 'Moss'); assert.match(own, /BEGIN ENCRYPTED PRIVATE KEY/); assert.ok(read(own, 'a long word').secret); assert.throws(() => read(own, 'wrong'));
  const strange = spawnSync('git', ['-C', ROOT, 'ls-files', '*.pem', '*.p12', '*.jks', '*.keystore'], { encoding: 'utf8' }).stdout.trim().split('\n').filter((f) => f && f !== 'tools/apps/games/test-key.pem');
  assert.deepEqual(strange, [], 'no other key in the repository');
});
test('ids and version numbers that Android and Apple take', async () => {
  const { idFrom, codeFrom } = await load('games.mjs'), good = /^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*)+$/;
  assert.equal(idFrom('', 'Moss Lantern'), 'com.example.mosslantern'); for (const n of ['3 Foes!', 'Ä', '7', 'a.b']) assert.match(idFrom('', n), good, n); assert.match(idFrom('com.my-studio.2048', 'x'), good);
  assert.equal(codeFrom('1.0'), 10000); assert.ok(codeFrom('1.0.1') > codeFrom('1.0') && codeFrom('1.10') > codeFrom('1.9.9') && codeFrom('2') > codeFrom('1.99')); assert.ok(codeFrom('') >= 1);
});
test('both starters have a preset for each kind of app, and the templates are named with their sums', async () => {
  const { APPS } = await load('games/fetch.mjs'), text = fs.readFileSync(path.join(ROOT, 'starters/side-action/export_presets.cfg'), 'utf8');
  assert.deepEqual(Object.keys(APPS).sort(), ['android', 'ios', 'linux', 'mac', 'web', 'windows']); for (const a of Object.values(APPS)) assert.match(a.sha512, /^[0-9a-f]{128}$/);
  for (const p of ['Web', 'Windows Desktop', 'macOS', 'Linux', 'Android', 'iOS']) assert.ok(text.includes(`platform="${p}"`), p);
});
test('Remi Studio for Android: it asks for no right, and each word between page and app is known on both sides', async () => {
  const manifest = fs.readFileSync(at('android/AndroidManifest.xml'), 'utf8'), java = fs.readFileSync(at('android/Main.java'), 'utf8'), bridge = fs.readFileSync(at('android/bridge.js'), 'utf8');
  assert.ok(!manifest.includes('uses-permission')); assert.ok(!/debuggable|usesCleartext/.test(manifest) && !java.includes('setWebContentsDebuggingEnabled'));
  const called = new Set([...bridge.matchAll(/native\.(\w+)\(/g)].map((m) => m[1])), offered = new Set([...java.matchAll(/@JavascriptInterface public (?:synchronized )?\w+ (\w+)\(/g)].map((m) => m[1]));
  assert.deepEqual([...called].sort(), [...offered].sort());
  const { JARS, pageFiles } = await load('android/make.mjs'); for (const j of Object.values(JARS)) { assert.match(j.url, /^https:\/\/(dl\.google\.com|repo1\.maven\.org)\//); assert.match(j.sha512, /^[0-9a-f]{128}$/); }
  const page = fs.mkdtempSync(path.join(os.tmpdir(), 'page-')); fs.mkdirSync(path.join(page, 'game')); assert.throws(() => pageFiles(page), /not the built page/);
  for (const [f, t] of [['index.html', '<html><head>\n<link rel="manifest" href="manifest.webmanifest">\n</head></html>'], ['game/sizes.js', ''], ['sw.js', ''], ['manifest.webmanifest', '{}']]) fs.writeFileSync(path.join(page, f), t);
  const list = pageFiles(page), index = String(list.find((f) => f.name === 'index.html').bytes); fs.rmSync(page, { recursive: true });
  assert.match(index, /<head>\n<script src="bridge\.js"><\/script>/); assert.ok(!index.includes('manifest')); assert.deepEqual(list.map((f) => f.name).sort(), ['bridge.js', 'game/sizes.js', 'index.html']);
});
test('Remi Studio for Android: in the back every sound stops and the game takes its pause; back again it sounds', () => {
  const vm = require('node:vm'), heard = {}, sent = []; let mode = 'play', playing = true;
  class Sound { constructor() { this.state = 'running'; } suspend() { this.state = 'suspended'; return Promise.resolve(); } resume() { this.state = 'running'; return Promise.resolve(); } }
  const world = { console, URL: class {}, Blob: class {}, RemiNative: {}, AudioContext: Sound, Navigator: class {}, navigator: {}, HTMLAnchorElement: class { click() {} }, Element: class {}, Document: class {},
    document: { hidden: false, addEventListener: (name, f) => { heard[name] = f; }, body: { classList: { contains: (c) => c === 'playing' && playing } } }, Remi: { app: { game: () => ({ mode }) }, game: { send: (w) => sent.push(w.do) } } };
  vm.runInNewContext(fs.readFileSync(at('android/bridge.js'), 'utf8'), world);
  const hide = (on) => { world.document.hidden = on; heard.visibilitychange(); }, one = new world.AudioContext(); assert.ok(one instanceof Sound); assert.equal(one.state, 'running');
  world.remiAway(true); hide(true); assert.equal(one.state, 'suspended'); assert.deepEqual(sent, ['pause'], 'told twice, one pause');
  one.resume(); assert.equal(one.state, 'suspended', 'the engine asks for sound in the back'); const two = new world.AudioContext(); assert.equal(two.state, 'suspended', 'a sound that begins in the back');
  hide(false); world.remiAway(false); assert.deepEqual([one.state, two.state], ['running', 'running']);
  mode = 'pause'; hide(true); hide(false); mode = 'play'; playing = false; hide(true); assert.deepEqual(sent, ['pause'], 'no pause for a game that has one, and none while one builds');
  assert.match(fs.readFileSync(at('android/Main.java'), 'utf8'), /void onPause\(\) \{[^\n]*away\(true\); web\.onPause\(\);/, 'the page is told before the web view sleeps');
});
