// The tools help and handbook: exact lines, never a whole chapter by accident, and every place that AGENTS.md sends a reader to.
import assert from 'node:assert/strict';
import { readdirSync } from 'node:fs';
import test from 'node:test';
import { STUDIO, inStudio, read } from './helper.mjs';
import { call } from '../lib/call.mjs';
import { chapters, nameOf, tables, wanted } from '../lib/handbook.mjs';
import { load, opsOf } from '../lib/registry.mjs';

const tools = await load();
const ask = (op, args, how = {}) => call(tools, 'handbook', { op, ...args }, { cwd: STUDIO, ...how });
const only = { skip: !inStudio && 'no handbook here' };

test('read gives exactly the lines of CONTENTS.md, for every section there is', only, async () => {
  const contents = read(STUDIO, 'CONTENTS.md').split('\n');
  const file = Object.fromEntries(readdirSync(STUDIO).filter((f) => /^\d\d-/.test(f)).map((f) => [f.slice(0, 2), read(STUDIO, f).split('\n')]));
  let seen = 0;
  for (const [, no, label, from, to] of contents.map((l) => /^(\d\d) +(\S.*?) \| lines (\d+)-(\d+) /.exec(l)).filter(Boolean)) {
    if (label === '-') continue;
    seen++;
    const { found } = wanted(chapters(STUDIO), `${no} ${label}`);
    assert.ok(found.some((f) => f.section.from === Number(from) && f.section.to === Number(to)), `${no} ${label}`);
  }
  assert.ok(seen > 400);
  const one = await ask('read', { what: '36 §2' });
  const [, from, to] = /^36 §2 \| lines (\d+)-(\d+)/m.exec(contents.join('\n'));
  assert.equal(one.text, `[36 §2: 36-2D-ACTION-KIT.md lines ${from}-${to}]\n${file['36'].slice(from - 1, to).join('\n').trimEnd()}`);
});

test('every heading without a number is found by the name we print for it', only, () => {
  const all = chapters(STUDIO);
  for (const chapter of all) for (const section of chapter.sections) assert.ok(wanted(all, nameOf(chapter, section)).found.some((f) => f.section === section), nameOf(chapter, section));
});

test('read understands every cell of the tables in AGENTS.md', only, () => {
  const { games, jobs } = tables(STUDIO);
  assert.ok(games.length > 8 && jobs.length > 15);
  for (const cell of [...games.map((r) => r.Read), ...jobs.flatMap((r) => Object.values(r).slice(1))]) {
    const { found, lists, problems } = wanted(chapters(STUDIO), cell);
    assert.deepEqual(problems, [], cell);
    assert.ok(cell === '' || found.length + lists.length > 0, cell);
  }
});

test('several at once, spans, letters, headings; the same one only once', only, async () => {
  const names = (what) => wanted(chapters(STUDIO), what).found.map((f) => `${f.chapter.no} ${f.section?.label}`);
  assert.deepEqual(names('36 §1-3; 42 A5, 07 step 1'), ['36 §1', '36 §2', '36 §3', '42 A5', '07 step 1']);
  assert.deepEqual(names('37 part A-B, 36 §1, §4 and 36 §1'), ['37 part A', '37 part B', '36 §1', '36 §4']);
  assert.deepEqual(names('36 2'), ['36 §2']);
  assert.match((await ask('read', { what: '36 not proven' })).text, /^\[36 "Not proven": .*\n## Not proven/);
});

test('a chapter as a whole only for the one who asks for it', only, async () => {
  const parts = await ask('read', { what: '36' });
  assert.equal(parts.code, 0);
  assert.match(parts.text, /36 §1 \| lines .*\n +36 §2 \| lines/);
  assert.ok(!parts.text.includes('## 2. Blows'));
  const whole = await ask('read', { what: '36 all' });
  assert.match(whole.text, /# 36\. .*[\s\S]*## 2\. Blows/);
  assert.match(whole.text, /from=\d+\]$/, 'and even then in parts');
  assert.equal((await ask('read', { what: '36-2D-ACTION-KIT.md' })).text, whole.text);
});

test('what is not there is said, with what there is', only, async () => {
  for (const [what, says] of [['99 §1', /no chapter 99; they go from 00/], ['36 §77', /has no "§77"[\s\S]*36 §1 \|/], ['blows', /names no chapter/], [', ;', /Say which/]]) {
    const got = await ask('read', { what });
    assert.equal(got.code, 2, what);
    assert.match(got.text, says);
  }
  const half = await ask('read', { what: '36 §2, 36 §77' });
  assert.deepEqual([half.code, /Blows/.test(half.text) && /§77/.test(half.text)], [1, true], 'the good part comes, the rest is said');
});

test('find: all words, the rare one counts most, with the line', only, async () => {
  const got = await ask('find', { words: 'coyote time' });
  assert.match(got.text.split('\n')[0], /^04 §2 \| lines \d+-\d+ \| \d+ tokens \| 2\. Jumping/);
  const [, line, text] = /\n {4}(\d+): (.*)\n/.exec(got.text);
  assert.ok(read(STUDIO, '04-FEEL-AND-MOTION.md').split('\n')[line - 1].trim().startsWith(text) && /coyote time/i.test(text), 'the line number is right');
  assert.match((await ask('find', { words: 'xylophone' })).text, /Nothing has all of/);
  assert.ok((await ask('find', { words: 'the' })).text.length < 7000);
});

test('routes: the row of a game or a job', only, async () => {
  assert.match((await ask('routes', { game: 'metroidvania' })).text, /Read: 42 A5, 38 §1-4, 36 §1\n.*action draw feel sprite rig sound test/);
  assert.match((await ask('routes', { job: 'camera' })).text, /2D: 04 §4, 36 §6\n.*3D: 21 §5/);
  assert.match((await ask('routes', { game: 'rougelite' })).text, /^Roguelite/, 'also with a slip');
  assert.match((await ask('routes', {})).text, /2D fighter; 3D fighter[\s\S]*Camera/);
  assert.equal((await ask('routes', { game: 'zzzz' })).code, 2);
});

test('routes: a kind or a job without a row of its own leads to its sections, never to a dead end', only, async () => {
  const jump = await ask('routes', { game: 'platformer' });
  assert.equal(jump.code, 0, jump.text);
  assert.match(jump.text, /^No row of its own for "platformer"[^\n]*\n02 genre 1 \| lines \d+-\d+ \| \d+ tokens \| 1\. Precision platformer\n/);
  assert.match(jump.text, /read, what="02 genre 1"\n[\s\S]*\nOther 2D game\n  Read: /);
  assert.ok(jump.text.length < 2500, `${jump.text.length} characters`);
  for (const [game, section] of Object.entries({ 'farming game': '02 genre 13', 'tower defense': '02 genre 12', 'puzzle': '02 genre 16', 'card game': '02 genre 14', 'stealth': '02 genre 19' })) {
    const got = await ask('routes', { game });
    assert.deepEqual([got.code, got.text.includes(`${section} |`)], [0, true], `${game}: ${got.text}`);
  }
  for (const [game, row] of Object.entries({ fighting: '2D fighter', metroidvana: 'Castle to explore', 'the co-op game': 'Online or co-op' })) assert.ok((await ask('routes', { game })).text.startsWith(row), game);
  const job = await ask('routes', { job: 'coyote' });
  assert.equal(job.code, 0, job.text);
  assert.ok(!job.text.includes('Other 2D game') && /\| lines /.test(job.text), job.text);
});

test('help: every tool, every op, every key', async () => {
  const help = async (args) => (await call(tools, 'help', args)).text;
  const all = await help({});
  for (const tool of tools.values()) {
    assert.ok(all.includes(`${tool.name}: `));
    const page = await help({ tool: tool.name });
    for (const [name, op] of opsOf(tool)) {
      assert.ok(page.includes(`${name}(`));
      const text = await help({ tool: tool.name, op: name });
      for (const key of Object.keys(op.args ?? {})) assert.match(text, new RegExp(`^ {2}${key} \\(`, 'm'));
      assert.match(text, /sent: {2}.*\n.*typed: node tools\/godot\/cli\.mjs /);
    }
  }
  assert.equal((await call(tools, 'help', { tool: 'handbok' })).code, 2);
  assert.match(await help({ op: 'find' }), /handbook/);
});
