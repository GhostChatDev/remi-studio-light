// Routing cases for the game brief (01), PROJECT-INSTRUCTIONS and 00-START-HERE.
// Run: node --test design/source/routing-cases.test.js
// ROUTING_DIR=<folder> runs the same cases on another copy of the three files (for a before/after run).
// These read the handbook text. They show the wording is there, not that Ghost Code follows it.
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');

const dir = process.env.ROUTING_DIR || path.join(__dirname, '..', '..');
const read = (f) => fs.readFileSync(path.join(dir, f), 'utf8');
const brief = read('01-GAME-BRIEF-TEMPLATE.md');
const pi = read('PROJECT-INSTRUCTIONS.md');
const start = read('00-START-HERE.md');
const plain = (t) => t.replace(/\*\*/g, '').replace(/`/g, '');
const QUESTION = 'Do height and depth change how you play?';

test('case 1: old platformer, no 1b, stays 2D tiles with no question', () => {
  assert.match(plain(brief), /no 1b answers means 2D, tiles, flat art/);
  assert.match(pi, /do not ask for live 3D models: 2D tiles, flat art/);
  assert.match(pi, /"3D" in the pitch or the references changes nothing/);
});

test('case 2: sprites baked from 3D models stay 2D tiles', () => {
  assert.match(brief, /Sprites baked from 3D models are flat pictures/);
  assert.match(pi, /Sprites baked from 3D models are 2D art/);
});

test('case 3: grid arena with Rules = Grid board gives cells and no gravity', () => {
  assert.match(start, /`Grid board`, units in cells/);
  assert.match(pi, /Grid board: the board handles movement and hits in code[^\n]*no gravity/);
});

test('case 4: free explorer with Rules = 3D space gives metres', () => {
  assert.match(start, /`3D space`, units in metres/);
  assert.match(pi, /3D space: real height and depth, units in metres/);
});

test('case 5: "3D style" with Rules empty asks ONE question, the same words in all three files', () => {
  for (const t of [brief, pi, start]) assert.ok(t.includes(QUESTION));
  assert.match(pi, /ask ONE question/);
});

test('case 6: live 3D written only in 1b Look or Camera also asks the question', () => {
  assert.match(brief, /1b itself asks for live 3D \(Look/);
  assert.match(brief, /Look or Camera written in 1b asks for live 3D and Rules is empty/);
  assert.match(pi, /Look or Camera written in 1b asks for live 3D/);
  assert.match(start, /your 1b Look or Camera asks for live 3D models/);
});

test('case 7: what yes and no give (yes = 3D space; no = Grid board on cells, else 2D tiles)', () => {
  for (const t of [brief, pi, start]) {
    const p = plain(t);
    assert.match(p, /[Yy]es( gives| =) 3D space/);
    assert.match(p, /[Nn]o( gives| =) Grid board[^.]*if (the|your) brief says the game is played on a grid of cells[^.]*otherwise 2D tiles/);
  }
});

test('case 8: an arena brief with Rules empty is not sent straight to Grid board', () => {
  assert.doesNotMatch(start, /arena bomber\): `Grid board`/);
  assert.match(start, /arena bomber with toy 3D models\)?: Ghost Code asks one question/);
});

test('case 9: contradictions are flagged and never picked silently', () => {
  assert.match(brief, /Do not pick silently/);
  assert.match(pi, /Never pick silently/);
  assert.match(plain(brief), /Grid board with "Do height and depth change how you play\?" answered yes is also a contradiction/);
  assert.match(brief, /no gravity, no free 3D movement/);
});

test('case 10: old numbering 1 to 11 and the empty-Units default follow the brief', () => {
  for (let n = 1; n <= 11; n++) assert.match(brief, new RegExp('^## ' + n + '\\. ', 'm'));
  assert.match(plain(brief), /Units empty: the unit that matches Rules/);
  assert.doesNotMatch(brief, /uses 2D tiles, flat art and tiles/);
});

test('no file names a 3D chapter that does not exist (20 and up)', () => {
  for (const t of [pi, start]) assert.doesNotMatch(t, /\b2[0-9]-[A-Z0-9-]+\.md/);
});

// Hostile cases (kept here so they are on record). Case numbers match the checker's list.
test('hostile 1: toy 3D models + fixed camera + Rules empty: one question, one defined "no" result, said in one line', () => {
  for (const t of [brief, pi, start]) {
    const p = plain(t);
    assert.match(p, /[Nn]o( gives| =) Grid board[^.]*if (the|your) brief says the game is played on a grid of cells[^.]*otherwise 2D tiles/);
    assert.match(p, /(Say the result|tells you the result)/);
  }
});

test('hostile 3: 2D numbers in px, px/s and seconds are kept unchanged, never converted or flagged', () => {
  assert.match(plain(pi), /keeps the handbook's units from 04 and 08: px, px\/s and seconds[^.]*\. Never convert them and never flag them as wrong/);
});

test('hostile 4: Grid board + height/depth yes: both lines shown, asked, no gravity until answered', () => {
  assert.match(plain(brief), /Until the person answers, the board keeps its grid rules: no gravity/);
  assert.match(plain(pi), /Until the person answers, the board keeps its grid rules: no gravity/);
  assert.match(plain(start), /Two lines of your brief disagree: Ghost Code shows both and asks which is right/);
});

test('hostile 5: "help me pick" is not live 3D, but never hides live 3D written elsewhere, and still gets 2 or 3 choices', () => {
  for (const t of [brief, pi]) {
    const p = plain(t);
    assert.match(p, /"help me pick"[^.]*is never read as live 3D|"help me pick"[^.]*never live 3D/);
    assert.match(p, /2 or 3 choices/);
    assert.match(p, /live 3D (written )?(in|on) another line still (asks|counts)|another line[^.]*live 3D[^.]*(asks|counts)/i);
  }
});

// Review round: the section 1 / 1b camera rule and the FEEL units rule.
test('camera: only real opposites are a contradiction; the worked examples route cleanly', () => {
  const p = plain(brief);
  assert.match(p, /Camera in section 1 and the Camera in 1b are opposites/);
  assert.match(p, /Not a contradiction: section 1 is the rough word and 1b is the exact one/);
  assert.match(p, /top-down or fixed screen in section 1 with fixed 3D angle in 1b is fine/);
  assert.match(p, /Section 1 empty or "help me pick" never conflicts/);
  assert.doesNotMatch(p, /Camera in section 1 and the Camera in 1b differ/);
});

test('feel units: a new 2D tiles game keeps px, px/s and seconds; cells and metres are only for Grid board and 3D space', () => {
  const p = plain(pi);
  assert.match(p, /A 2D tiles game \(a new one or an existing one\) keeps the handbook's units from 04 and 08: px, px\/s and seconds/);
  assert.match(p, /Only a Grid board uses cells and only 3D space uses metres/);
  assert.doesNotMatch(p, /with its unit: tiles, cells or metres/);
});
