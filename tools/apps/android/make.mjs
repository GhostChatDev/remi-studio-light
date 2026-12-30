#!/usr/bin/env node
/* Makes Remi Studio as an Android app:   node tools/apps/android/make.mjs [--page <built page>] [--out <Remi-Studio.apk>] [--key <my-key.pem>] [--version 1.0]
   Needs node, curl and Java (a JDK, 17 or newer). No Android Studio and none of its licences: aapt2, d8 and apksig come from Google's Maven (Apache and BSD licences), the
   list of what Android can do from Robolectric's android-all (Apache licence, only to build against). Each is kept only when its sum is the one below.
   --page: the folder that web/remi/tools/build.js made. Without it that is run first, which needs Godot 4.7.
   Without --key it is signed with the test key that everybody knows: good for your own phone, never for a store. An own key: node tools/apps/games.mjs key. */
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { checked, curl, godot, pick, rows, TOOLS } from '../games/fetch.mjs';
import { codeFrom, TEST_KEY } from '../games.mjs';
import { read, sign } from '../games/sign.mjs';
import { zip } from '../games/zip.mjs';

const HERE = path.dirname(fileURLToPath(import.meta.url)), STUDIO = path.resolve(HERE, '../../..'), GOOGLE = 'https://dl.google.com/dl/android/maven2/com/android/tools/';
export const LEAST = 26, TARGET = 35;                                       // Android 8 to 15. From 36 on Android no longer tells an app of the back button in the way Main.java listens
const AAPT = { linux: ['linux', '8f62645ddb9825cc11dfeb7f8939e43ab41d9991e70089e8e4e5e740048c13104d59c2e55457c6f61acca6cc6a4604edefc38b15c87177d9de405a6739c9c0d7'],
  darwin: ['osx', 'd6de84aac969aed028a7bf2b8efabf47a9d6904c3483db32b989c06a697bce7b732b3ae7fabfba665a8c1d87b002af9961d279854007c606dbd7f405b8b1bc59'],
  win32: ['windows', '29c98f271d8ab67451690db2f489596980036e4f87f3598aa1f2421e15990d19259a2c5d61d0ba7a9b32e3083fd0c29c866acade3e706a8fbd1a2938c26de0db'] }[process.platform] || ['', ''];
export const JARS = {
  aapt2: { url: `${GOOGLE}build/aapt2/9.5.3-16666295/aapt2-9.5.3-16666295-${AAPT[0]}.jar`, sha512: AAPT[1] },
  r8: { url: GOOGLE + 'r8/9.6.3/r8-9.6.3.jar', sha512: '6c3450e2e21407e510d92387f73018ec26c9371e023dfe737b3594f6beafcedf2181a824aa2c32139fc7282543fc87713b2021c2870766b9cecf2356fc42dbe7' },
  apksig: { url: GOOGLE + 'build/apksig/9.5.3/apksig-9.5.3.jar', sha512: 'e685175c347914156ea8edd2c1eb47acf74c4f689600aaa91c54c022f37fe8e0bc8ac2acf05e9eeda47db8029d52874a123d8466cb4d46259ec1f7109203e90e' },
  android: { url: 'https://repo1.maven.org/maven2/org/robolectric/android-all/14-robolectric-10818077/android-all-14-robolectric-10818077.jar', sha512: '0b3666f10aff38ad9e1d08e72fdf83042fc8b5224e3e5765f168a1dae134c5926cce5c9470b1d3397243b2d1d944c6a98be59be03b890c1d27bb75d299be1991' },
};
const KEPT = path.join(TOOLS, 'android-app');

/** The path of one of them; fetched the first time. */
function jar(name, say) {
  const { url, sha512 } = JARS[name], file = path.join(KEPT, path.basename(url));
  if (!fs.existsSync(file)) {
    say(`fetching ${path.basename(url)}`);
    fs.mkdirSync(KEPT, { recursive: true });
    fs.writeFileSync(file + '.new', checked(curl(url), sha512, path.basename(url)));
    fs.renameSync(file + '.new', file);
  } else checked(fs.readFileSync(file), sha512, file);
  return file;
}
function run(program, args, what) {
  const r = spawnSync(program, args, { encoding: 'utf8', maxBuffer: 1 << 26 });
  if (r.error) throw new Error(`${path.basename(program)} is missing. Java is needed (a JDK, 17 or newer), for example Temurin from adoptium.net`);
  if (r.status !== 0) throw new Error(`${what}:\n${(r.stdout + r.stderr).slice(-6000)}`);
  return r.stdout;
}
const inside = (file, name) => { const all = Buffer.isBuffer(file) ? file : fs.readFileSync(file); return pick((a, b) => all.subarray(a, b), all.length, name); };
const listOf = (all) => rows((a, b) => all.subarray(a, b), all.length).map((r) => r.name);
const files = (folder) => fs.readdirSync(folder, { recursive: true, withFileTypes: true }).filter((f) => f.isFile()).map((f) => path.relative(folder, path.join(f.parentPath || f.path, f.name)).split(path.sep).join('/')).sort();

/** The page as it goes into the app: bridge.js first of all, and nothing that only a website needs. */
export function pageFiles(page) {
  const list = files(page).filter((f) => !['sw.js', 'manifest.webmanifest', 'card.jpg'].includes(f)).map((name) => ({ name, bytes: fs.readFileSync(path.join(page, name)) }));
  const index = list.find((f) => f.name === 'index.html');
  if (!index || !list.some((f) => f.name === 'game/sizes.js')) throw new Error(`${page} is not the built page of Remi Studio`);
  const text = index.bytes.toString('utf8');
  if (text.split('<head>').length !== 2) throw new Error('index.html has no plain <head>');
  index.bytes = Buffer.from(text.replace('<head>', '<head>\n<script src="bridge.js"></script>').replace(/<link rel="manifest"[^>]*>\n?/, ''));
  list.push({ name: 'bridge.js', bytes: fs.readFileSync(path.join(HERE, 'bridge.js')) });
  return list;
}

export function make({ page, out, key = TEST_KEY, password = process.env.APP_KEY_PASSWORD || '', version = '1.0', say = console.log }) {
  const work = fs.mkdtempSync(path.join(os.tmpdir(), 'remi-android-')), at = (...p) => path.join(work, ...p);
  try {
    if (!page) {
      page = at('page');
      const engine = godot(); if (!engine) throw new Error('Godot 4.7 is needed to build the page: node tools/setup.mjs. Or say where a built page lies: --page');
      say('building the page');
      const r = spawnSync(process.execPath, [path.join(STUDIO, 'web/remi/tools/build.js'), '--out', page, '--work', at('page-work')], { stdio: 'inherit', env: { ...process.env, GODOT: engine } });
      if (r.status !== 0) throw new Error('the page could not be built');
    }
    const inPage = pageFiles(page), secret = read(fs.readFileSync(key, 'utf8'), password);
    const [aapt, r8, apksig, android] = ['aapt2', 'r8', 'apksig', 'android'].map((n) => jar(n, say));
    const tool = at(process.platform === 'win32' ? 'aapt2.exe' : 'aapt2');
    fs.writeFileSync(tool, inside(aapt, path.basename(tool)), { mode: 0o755 });

    say('pictures, names and rights');
    fs.cpSync(path.join(HERE, 'res'), at('res'), { recursive: true });
    fs.mkdirSync(at('res/drawable-nodpi')); fs.copyFileSync(path.join(STUDIO, 'web/remi/page/icon_mask.png'), at('res/drawable-nodpi/remi.png'));
    run(tool, ['compile', '--dir', at('res'), '-o', at('res.zip')], 'aapt2 compile');
    fs.mkdirSync(at('gen')); fs.mkdirSync(at('classes')); fs.mkdirSync(at('dex'));
    run(tool, ['link', '-o', at('base.apk'), '--manifest', path.join(HERE, 'AndroidManifest.xml'), '-I', android, '--java', at('gen'), '--min-sdk-version', `${LEAST}`, '--target-sdk-version', `${TARGET}`,
      '--version-code', `${codeFrom(version)}`, '--version-name', version, at('res.zip')], 'aapt2 link');

    say('the program');
    run('javac', ['-proc:none', '-encoding', 'UTF-8', '--release', '11', '-Xlint:-options', '-cp', android, '-d', at('classes'), path.join(HERE, 'Main.java'), ...files(at('gen')).map((f) => at('gen', f))], 'javac');
    run('java', ['-cp', r8, 'com.android.tools.r8.D8', '--release', '--min-api', `${LEAST}`, '--lib', android, '--output', at('dex'), ...files(at('classes')).map((f) => at('classes', f))], 'd8');

    say('packing and signing');
    const base = fs.readFileSync(at('base.apk')), names = listOf(base);
    const all = [...names.map((name) => ({ name, bytes: inside(base, name), store: /\.(arsc|png)$/.test(name) })), { name: 'classes.dex', bytes: fs.readFileSync(at('dex/classes.dex')) },
      ...inPage.map((f) => ({ name: 'assets/page/' + f.name, bytes: f.bytes, store: /\.(bin|zip|png|jpg|webp|woff2)$/.test(f.name) }))];
    const apk = sign(zip(all, { align: 4 }), secret, LEAST);
    fs.mkdirSync(path.dirname(path.resolve(out)), { recursive: true });
    fs.writeFileSync(out + '.new', apk);
    const said = run('java', ['-cp', apksig, path.join(HERE, 'Check.java'), out + '.new'], 'apksig does not like it');
    fs.renameSync(out + '.new', out);
    say(said.trim());
    say(`made  ${path.resolve(out)}, ${(apk.length / 1e6).toFixed(1)} MB, for Android 8 and newer`);
    if (path.resolve(key) === path.resolve(TEST_KEY)) say('NOTE  signed with the test key: for your own phone. A store wants a key of your own (--key), and a phone takes an update only with the same key');
  } finally { fs.rmSync(work, { recursive: true, force: true }); }
}

if (process.argv[1] && fs.realpathSync(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const word = (name, otherwise) => { const i = process.argv.indexOf('--' + name); return i < 0 ? otherwise : process.argv[i + 1]; };
  try { make({ page: word('page'), out: word('out', path.join(STUDIO, 'build/Remi-Studio.apk')), key: word('key', TEST_KEY), version: word('version', '1.0') }); }
  catch (e) { console.error('RED  ' + e.message); process.exitCode = 1; }
}
