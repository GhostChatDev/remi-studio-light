// Cases for brief 1b items 5 to 9 (Camera, Units, Fallback, the one question, old briefs keep working).
// Run: node --test design/source/brief-1b-items.test.js
// These read the handbook text. They show the wording is there, not that Ghost Code follows it.
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');

const dir = process.env.ROUTING_DIR || path.join(__dirname, '..', '..');
const read = (f) => fs.readFileSync(path.join(dir, f), 'utf8');
const plain = (t) => t.replace(/\*\*/g, '').replace(/`/g, '');
const brief = plain(read('01-GAME-BRIEF-TEMPLATE.md'));
const pi = plain(read('PROJECT-INSTRUCTIONS.md'));
const start = plain(read('00-START-HERE.md'));
const QUESTION = 'Do height and depth change how you play?';

// Only the 1b block of the brief (from its heading to section 2).
const b1b = (() => {
  const m = read('01-GAME-BRIEF-TEMPLATE.md').match(/^## 1b\. Rules, look and units \(optional\)[\s\S]*?^## 2\. /m);
  assert.ok(m, 'the 1b section must be there');
  return plain(m[0]);
})();

test('item 5: Camera lists side, top-down, fixed 3D angle and behind the player (orbit)', () => {
  assert.match(b1b, /Camera: side \/ top-down \/ fixed 3D angle \/ behind the player \(orbit\)/);
});

test('item 6: Units lists tiles, cells and metres, each tied to a Rules value', () => {
  assert.match(b1b, /Units: tiles \(2D tiles\), cells \(grid board\) or metres \(3D space\)/);
});

test('item 7: every 1b line has a fallback, and the Camera fallback also covers section 1 being empty', () => {
  assert.match(b1b, /If I leave a line empty/);
  for (const w of ['Rules empty', 'Units empty', 'Look empty', 'Camera empty']) assert.ok(b1b.includes(w), w);
  assert.match(b1b, /Camera empty in 1b and in section 1: 2D tiles uses the camera the genre in 02 names/);
  assert.match(b1b, /Grid board uses fixed 3D angle/);
  assert.match(b1b, /3D space uses behind the player \(orbit\)/);
  assert.match(b1b, /states each default it chose in one line per field/);
});

test('review: the Camera fallback follows Rules only, never Look (art never changes the camera)', () => {
  const m = b1b.match(/Camera empty in 1b and in section 1:[^\n]*/);
  assert.ok(m, 'the Camera fallback line must be there');
  assert.doesNotMatch(m[0], /when Look|Look is|if Look/);
  assert.match(b1b, /Camera follows the rules/);
});

test('review: the blank-Camera rule says the same thing in 01, PROJECT-INSTRUCTIONS and 00-START-HERE', () => {
  for (const [name, t] of [['01', brief], ['PROJECT-INSTRUCTIONS', pi], ['00-START-HERE', start]]) {
    assert.match(t, /2D tiles uses the camera the genre in 02 names; Grid board uses fixed 3D angle \(a tilted fixed view of the board, as the arena example in 01 does; for a flat view write top-down in section 1 or here\); 3D space uses behind the player \(orbit\)/, name);
    assert.doesNotMatch(t, /Grid board uses top-down/, name);
  }
});

test('item 8: "3D style" alone asks the one question, in the same words in all three files', () => {
  for (const t of [brief, pi, start]) assert.ok(t.includes(QUESTION));
  assert.match(b1b, /The Art style or Camera in section 1 asks for live 3D models \(for example "3D style"\) and "Rules" is empty: ask ONE question/);
  assert.match(pi, /ask ONE question/);
  assert.equal(b1b.split(QUESTION).length > 1, true);
});

test('item 9: sections 1 to 11 keep their numbers, 1b sits between 1 and 2, old briefs stay 2D', () => {
  const raw = read('01-GAME-BRIEF-TEMPLATE.md');
  const heads = [...raw.matchAll(/^## (\d+b?)\. /gm)].map((m) => m[1]);
  const order = ['1', '1b', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11'];
  assert.deepEqual(heads.slice(0, 12), order);
  assert.match(b1b, /no 1b answers means 2D, tiles, flat art/);
  assert.match(b1b, /Art never changes the rules/);
  assert.match(b1b, /does not count and never changes the rules/);
});

test('item 9: the filled example (an old 2D brief) leaves 1b empty and stays 2D tiles', () => {
  assert.match(brief, /Not filled in: this is a normal 2D game, so it is 2D tiles, flat 2D art, side camera, tiles/);
});

test('the section 1 Camera line still has its old three words', () => {
  assert.match(brief, /Camera: side view \/ top-down \/ fixed screen/);
});
