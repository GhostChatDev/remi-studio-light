// Tests for check-chapters.js: it passes on the real handbook and fails on broken samples.
// Run: node --test design/source/check-chapters.test.js
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { spawnSync } = require('child_process');
const { check } = require('./check-chapters.js');

const ROOT = path.join(__dirname, '..', '..');
const SCRIPT = path.join(__dirname, 'check-chapters.js');
const run = (dir) => spawnSync(process.execPath, [SCRIPT, dir], { encoding: 'utf8' });

// Copies the top-level pages into a temp folder so a sample can be broken without touching the repo.
function copyTop() {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'chapters-'));
  for (const f of fs.readdirSync(ROOT)) {
    if (f.endsWith('.md') || f === 'index.html') fs.copyFileSync(path.join(ROOT, f), path.join(dir, f));
  }
  return dir;
}

test('passes on the real files', () => {
  const r = check(ROOT);
  assert.ok(r.chapters.length >= 19, `found ${r.chapters.length} chapters`);
  assert.deepStrictEqual(r.broken, []);
  assert.deepStrictEqual(r.missing, []);
  assert.strictEqual(run(ROOT).status, 0);
});

test('fails on a broken chapter link', () => {
  const dir = copyTop();
  fs.appendFileSync(path.join(dir, '04-FEEL-AND-MOTION.md'), '\nSee [3D](99-NOT-A-CHAPTER.md).\n');
  const r = check(dir);
  assert.strictEqual(r.broken.length, 1);
  assert.match(r.broken[0], /04-FEEL-AND-MOTION\.md:\d+ -> 99-NOT-A-CHAPTER\.md/);
  const out = run(dir);
  assert.strictEqual(out.status, 1);
  assert.match(out.stdout, /BROKEN: 04-FEEL-AND-MOTION\.md/);
});

test('fails on a chapter missing from each of the four lists', () => {
  const dir = copyTop();
  fs.writeFileSync(path.join(dir, '20-NEW-CHAPTER.md'), '# New chapter\n');
  const r = check(dir);
  assert.deepStrictEqual(r.missing.sort(), [
    '00-START-HERE.md: 20-NEW-CHAPTER.md is not in the list',
    'PROJECT-INSTRUCTIONS.md: 20-NEW-CHAPTER.md is not in the list',
    'README.md: 20-NEW-CHAPTER.md is not in the list',
    'index.html: 20-NEW-CHAPTER.md is not in the list',
  ]);
  assert.strictEqual(run(dir).status, 1);
});

test('a bare number in PROJECT-INSTRUCTIONS does not count as listing the chapter', () => {
  const dir = copyTop();
  fs.writeFileSync(path.join(dir, '29-SAMPLE-ROOMS.md'), '# Sample rooms\n');
  for (const f of ['README.md', '00-START-HERE.md']) fs.appendFileSync(path.join(dir, f), '\n[29-SAMPLE-ROOMS.md](29-SAMPLE-ROOMS.md)\n');
  fs.appendFileSync(path.join(dir, 'index.html'), '\n<a href="29-SAMPLE-ROOMS.md">29</a>\n');
  const pi = path.join(dir, 'PROJECT-INSTRUCTIONS.md');
  fs.appendFileSync(pi, '\nKeep sprites under 29 px, a 29 degree ramp, made in 2029.\n');
  assert.deepStrictEqual(check(dir).missing, ['PROJECT-INSTRUCTIONS.md: 29-SAMPLE-ROOMS.md is not in the list']);
  fs.appendFileSync(pi, 'Also: 29 sample rooms.\n');
  assert.deepStrictEqual(check(dir).missing, []);
});

test('filler words like "and" next to a number do not count as listing the chapter', () => {
  const dir = copyTop();
  for (const c of ['22-3D-ASSETS-AND-LIGHTING.md', '23-3D-TESTS-AND-PERFORMANCE.md']) {
    fs.writeFileSync(path.join(dir, c), '# chapter\n');
    for (const f of ['README.md', '00-START-HERE.md']) fs.appendFileSync(path.join(dir, f), `\n[${c}](${c})\n`);
    fs.appendFileSync(path.join(dir, 'index.html'), `\n<a href="${c}">x</a>\n`);
  }
  const pi = path.join(dir, 'PROJECT-INSTRUCTIONS.md');
  fs.appendFileSync(pi, '\nSee 22 and 23 for 3D.\n');
  assert.deepStrictEqual(check(dir).missing, [
    'PROJECT-INSTRUCTIONS.md: 22-3D-ASSETS-AND-LIGHTING.md is not in the list',
    'PROJECT-INSTRUCTIONS.md: 23-3D-TESTS-AND-PERFORMANCE.md is not in the list',
  ]);
  fs.appendFileSync(pi, 'Also: 22 3D assets, 23 3D tests.\n');
  assert.deepStrictEqual(check(dir).missing, []);
});

test('"04 and 08" alone does not list 04-FEEL-AND-MOTION', () => {
  const dir = copyTop();
  const p = path.join(dir, 'PROJECT-INSTRUCTIONS.md');
  fs.writeFileSync(p, fs.readFileSync(p, 'utf8').replace('04 feel', 'feel') + '\nRead 04 and 08.\n');
  assert.deepStrictEqual(check(dir).missing, ['PROJECT-INSTRUCTIONS.md: 04-FEEL-AND-MOTION.md is not in the list']);
});

test('fails when a chapter is dropped from only the PROJECT-INSTRUCTIONS list', () => {
  const dir = copyTop();
  const p = path.join(dir, 'PROJECT-INSTRUCTIONS.md');
  fs.writeFileSync(p, fs.readFileSync(p, 'utf8').replace('15 accessibility', 'accessibility'));
  assert.deepStrictEqual(check(dir).missing, ['PROJECT-INSTRUCTIONS.md: 15-ACCESSIBILITY.md is not in the list']);
});

test('00 accepts "20 3D foundations" but still fails when chapter 20 is not there at all', () => {
  const dir = copyTop();
  const p = path.join(dir, '00-START-HERE.md');
  const text = fs.readFileSync(p, 'utf8');
  assert.match(text, /\| 20 3D foundations \|/);
  assert.deepStrictEqual(check(dir).missing, []);
  fs.writeFileSync(p, text.split('\n').filter((l) => !l.includes('20 3D foundations')).join('\n'));
  assert.deepStrictEqual(check(dir).missing, ['00-START-HERE.md: 20-3D-FOUNDATIONS.md is not in the list']);
});

test('fails when a chapter is dropped from only the README list', () => {
  const dir = copyTop();
  const p = path.join(dir, 'README.md');
  fs.writeFileSync(p, fs.readFileSync(p, 'utf8').split('\n').filter((l) => !l.includes('](15-ACCESSIBILITY.md)')).join('\n'));
  const r = check(dir);
  assert.deepStrictEqual(r.missing, ['README.md: 15-ACCESSIBILITY.md is not in the list']);
});
