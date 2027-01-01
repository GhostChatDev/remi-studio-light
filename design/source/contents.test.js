// The way in for an AI: AGENTS.md (which sections for which job) and CONTENTS.md (their lines and sizes).
// Run: node --test design/source/contents.test.js
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');
const { sections, text, ROOT } = require('./make-contents.js');

const agents = fs.readFileSync(path.join(ROOT, 'AGENTS.md'), 'utf8');
const all = sections();
const rows = agents.split('\n').filter((l) => /^\| (?!Game \||Job \|)/.test(l)).map((l) => l.split('|').slice(1, -1).map((c) => c.trim()));
const MOST = 6000;      // tokens one row may cost; a whole read is about 150,000

// "04 §1-2", "01 §1b", "37 part B", "07 step 14", "42 A4", "18 recipe 3" -> the sections it names
function named(cell) {
  const out = [];
  for (const [ref, id, range, from, to, word, n] of cell.matchAll(/\b(\d\d) (?:(§(\d+[a-z]?)(?:-(\d+))?)|((?:part|step|recipe|genre|style) )(\w+)|(A\d+))/g)) {
    const chapter = all.find((c) => c.id === id);
    assert.ok(chapter, `${ref}: no such chapter`);
    const a = ref.split(' ')[1];
    const keys = range ? (to ? Array.from({ length: to - parseInt(from) + 1 }, (_, i) => `§${parseInt(from) + i}`) : [`§${from}`]) : [word ? word + n : a];
    for (const key of keys) {
      const head = chapter.heads.find((h) => h.key === key);
      assert.ok(head, `${ref}: chapter ${id} has no ${key}`);
      out.push(head);
    }
  }
  return out;
}

test('CONTENTS.md fits the chapters of today (if not: node design/source/make-contents.js)', () => {
  assert.ok(fs.readFileSync(path.join(ROOT, 'CONTENTS.md'), 'utf8') === text(), 'run make-contents.js again');
});

test('the lines in CONTENTS.md really start with their heading and leave nothing out', () => {
  for (const c of all) {
    const lines = fs.readFileSync(path.join(ROOT, c.file), 'utf8').replace(/\n$/, '').split('\n');
    for (const h of c.heads) assert.match(lines[h.from - 1], /^###? /, `${c.file}:${h.from}`);
    const top = c.heads.filter((h) => h.level === 2);
    top.forEach((h, i) => assert.equal(h.to, top[i + 1] ? top[i + 1].from - 1 : lines.length, `${c.file}: ${h.title}`));
  }
});

test('every row of AGENTS.md names real sections and stays small', () => {
  assert.ok(rows.length > 25, `${rows.length} rows`);
  let named_ = 0;
  for (const row of rows) {
    const heads = named(row.slice(1, 3).join(', '));
    const cost = heads.reduce((n, h) => n + h.tokens, 0);
    named_ += heads.length;
    assert.ok(cost <= MOST, `"${row[0]}" costs ${cost} tokens`);
    if (!/one genre|one recipe/.test(row.join())) assert.ok(heads.length > 0, `"${row[0]}" names nothing`);
  }
  assert.ok(named_ > 90, `${named_} sections named`);
});

// The example games stay in the full studio, so table A has no column for them here.
test('the kits in table A exist', () => {
  const arcade = path.join(ROOT, 'proof', 'arcade');
  const first = agents.split(/^(?=## )/m).find((p) => p.startsWith('## A.'));
  const games = first.split('\n').filter((l) => /^\| (?!Game \|)/.test(l)).map((l) => l.split('|').slice(1, -1).map((c) => c.trim()));
  assert.equal(games.length, 12);
  for (const [game, , kits] of games) {
    for (const kit of kits.split(' ')) assert.ok(fs.existsSync(path.join(arcade, 'kit', kit)), `${game}: kit ${kit}`);
  }
});

test('AGENTS.md is short enough for tools that read only its first 6,000 characters, and Claude Code finds it too', () => {
  assert.ok(agents.length <= 6000, `${agents.length} characters`);
  assert.equal(fs.readFileSync(path.join(ROOT, 'CLAUDE.md'), 'utf8').trim(), '@AGENTS.md');
});

test('a new project is one command: AGENTS.md begins with it, and every page that names a kind names one that exists', () => {
  const kinds = fs.readdirSync(path.join(ROOT, 'starters'), { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => d.name);
  assert.match(agents.split('\n')[2], /^\*\*New project: one command\.\*\*.*tools\/studio\.gd -- new /);
  for (const page of fs.readdirSync(ROOT).filter((f) => f.endsWith('.md'))) {
    for (const [, kind] of fs.readFileSync(path.join(ROOT, page), 'utf8').matchAll(/studio\.gd -- new ([\w-]+)/g)) assert.ok(kinds.includes(kind), `${page}: ${kind}`);
  }
});

test('the AGENTS.md that a new game gets is short, and the sections it sends to exist', () => {
  for (const kind of fs.readdirSync(path.join(ROOT, 'starters'), { withFileTypes: true }).filter((d) => d.isDirectory())) {
    // A template may take the page of the start it is made `from`, filled with its own words, as tools/studio.gd does.
    const about = JSON.parse(fs.readFileSync(path.join(ROOT, 'starters', kind.name, 'starter.json'), 'utf8'));
    const own = path.join(ROOT, 'starters', kind.name, 'AGENTS.md');
    const page = fs.readFileSync(fs.existsSync(own) ? own : path.join(ROOT, 'starters', about.from, 'AGENTS.md'), 'utf8').replace('{{read}}', about.read).replace('{{says}}', about.says)
      .replace('{{where}}', (about.where ?? []).map((row) => `| ${row.join(' | ')} |`).join('\n'));
    assert.ok(page.length <= 2950, `${kind.name}: ${page.length} characters, and the name of the game comes on top`);
    const jobs = page.slice(page.indexOf('## Next jobs')).split('\n').filter((l) => /^\| (?!Job \|)\w/.test(l));
    assert.ok(jobs.length >= 4, `${kind.name}: ${jobs.length} jobs`);
    for (const job of jobs) {
      const heads = named(job);
      assert.ok(heads.length > 0 && heads.reduce((n, h) => n + h.tokens, 0) <= MOST, `${kind.name}: ${job}`);
    }
  }
});
