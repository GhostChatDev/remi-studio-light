// The four routing examples in 01 (the table in section 1b): each row must give the asked result.
// Run: node --test design/source/brief-examples.test.js
// These read the handbook text. They show the wording is there, not that Ghost Code follows it.
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');

const dir = process.env.ROUTING_DIR || path.join(__dirname, '..', '..');
const src = fs.readFileSync(path.join(dir, '01-GAME-BRIEF-TEMPLATE.md'), 'utf8');
const plain = (t) => t.replace(/\*\*/g, '').replace(/`/g, '');

// Rows of the table that starts with "| Brief says |": [brief, rules, look, camera, units]
const rows = (() => {
  const m = src.match(/^\| Brief says \|[^\n]*\n\|[-| ]+\|\n((?:\|[^\n]*\n)+)/m);
  assert.ok(m, 'the examples table must be in 01');
  return m[1].trim().split('\n').map((l) => plain(l).split('|').slice(1, -1).map((c) => c.trim()));
})();
const row = (re) => {
  const r = rows.find((x) => re.test(x[0]));
  assert.ok(r, 'no example row for ' + re);
  return r;
};

test('the table has exactly four examples, five columns each', () => {
  assert.equal(rows.length, 4);
  for (const r of rows) assert.equal(r.length, 5);
});

test('example 1: old platformer, nothing in 1b -> 2D tiles, flat art, side camera, tiles, no question', () => {
  const r = row(/Side-scrolling platformer/);
  assert.deepEqual(r.slice(1), ['2D tiles (default)', 'flat 2D art', 'side', 'tiles']);
  assert.match(r[0], /nothing in 1b/);
  assert.match(r[0], /no question/);
});

test('example 2: baked sprites -> 2D tiles (flat pictures), no question', () => {
  const r = row(/baked from 3D models/);
  assert.equal(r[1], '2D tiles (default)');
  assert.equal(r[2], 'sprites baked from 3D models');
  assert.equal(r[4], 'tiles');
  assert.match(r[0], /no question/);
});

test('example 3: grid arena -> Grid board in cells, 3D models, fixed 3D angle camera', () => {
  const r = row(/Arena bomber/);
  assert.deepEqual(r.slice(1), ['Grid board', '3D models seen by a fixed camera', 'fixed 3D angle', 'cells']);
});

test('example 4: free explorer -> 3D space in metres, free camera, orbit camera', () => {
  const r = row(/Explorer who climbs a ramp/);
  assert.deepEqual(r.slice(1), ['3D space', '3D models with a free camera', 'behind the player (orbit)', 'metres']);
});

test('every example uses only values that 1b lists, and units match Rules', () => {
  const unitFor = { '2D tiles (default)': 'tiles', 'Grid board': 'cells', '3D space': 'metres' };
  for (const r of rows) assert.equal(r[4], unitFor[r[1]], r[1]);
  const b1b = plain(src.match(/^## 1b\.[\s\S]*?^## 2\. /m)[0]);
  for (const r of rows) {
    assert.ok(b1b.includes(r[2]), 'Look not listed: ' + r[2]);
    assert.ok(b1b.includes(r[3].replace(/ \(orbit\)$/, '')), 'Camera not listed: ' + r[3]);
  }
});

test('the "3D style" case is outside the table and asks the one question', () => {
  assert.match(plain(src), /Not in the table: Art style "3D style" and Rules empty\. Ghost Code asks the one question from rule 2 and waits/);
});
