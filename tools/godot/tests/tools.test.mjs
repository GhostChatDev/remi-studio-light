// What holds for every tool, also for one that is added tomorrow: it describes itself fully, and all together stay small.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readdirSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { HERE, app, cli, read, withTools } from './helper.mjs';
import { exampleOf } from '../lib/call.mjs';
import { HINTS, entry, faults, load, opsOf } from '../lib/registry.mjs';
import { FROM } from '../lib/words.mjs';

const MOST = 14_000;                        // characters of the whole answer to tools/list: every talk of an app begins with it
// What a tool takes there that this branch does not have yet, measured with all of them together: without it no branch sees that the sum is too much.
const REST = { scene: 988, resource: 1386, animation: 1100, tiles: 1132, asset: 754, game: 1807, look: 1056 };
const tools = await load();

test('every tool describes itself: names, keys, types, examples that pass its own check', () => {
  for (const [name, tool] of tools) assert.deepEqual(faults(name, tool), []);
});

test('a bad description is noticed', () => {
  const op = { says: 'x', run: () => '', args: { a: { type: 'string', says: 'a', required: true } }, example: { a: 'b' } };
  assert.deepEqual(faults('t', { name: 't', says: 'x', ops: { op } }), []);
  const bad = (change) => faults('t', { name: 't', says: 'x', ops: { op: { ...op, ...change } } }).length;
  assert.ok(bad({ example: {} }) && bad({ run: null }) && bad({ says: '' }) && bad({ args: { a: { type: 'text', says: 'a' } } }) && bad({ args: { a: { type: 'array', says: 'a' } } }) && bad({ args: { project: { type: 'string', says: 'a' } } }));
  assert.ok(faults('t', { name: 't', says: 'x', ops: { op, two: { ...op, args: { a: { type: 'integer', says: 'a' } }, example: { a: 1 } } } }).length, 'one key, two meanings');
  assert.ok(faults('t', { name: 'other', says: 'x', ops: {} }).length);
});

test(`the answer to tools/list has at most ${MOST} characters, in both eras`, async (t) => {
  for (const era of ['old', 'new']) {
    const a = await app(era);
    const { result } = await a.send('tools/list');
    await a.end();
    const size = JSON.stringify(result).length;
    t.diagnostic(`${era}: ${size} characters for ${result.tools.length} tools; ${result.tools.map((x) => `${x.name} ${JSON.stringify(x).length}`).join(', ')}`);
    const rest = Object.entries(REST).filter(([name]) => !tools.has(name)).reduce((sum, [, n]) => sum + n, 0);
    assert.ok(size + rest <= MOST, `${size} characters${rest ? ` and ${rest} for the tools that are not here yet` : ''}`);
  }
});

test('an example for the shell can be typed as it stands: every word arrives as it was meant', { skip: process.platform === 'win32' && 'needs sh' }, () => {
  const op = (example) => ({ says: 'x', run: () => '', args: {}, example });
  const odd = { name: 'odd', ops: {
    dollar: op({ code: '$hero.position.x > 300 or $hero.hp < 1', n: 3, on: true }), quotes: op({ a: 'say "no"', b: "it's `date`", c: '$x and it\'s "y"', d: '\\d+ !x', e: '' }),
    stars: op({ match: '*.gd', all: 'game/**', home: '~/x', tax: '§1; #2 & more' }), list: op({ steps: [{ do: "it's $x" }], to: '`"' }),
  } };
  const all = [...tools.values(), odd].flatMap((tool) => (tool.ops ? opsOf(tool) : [['', tool]]).map(([name, about]) => ({ line: exampleOf(tool, name), args: about.example, lead: [tool.name, name].filter(Boolean) })));
  // The shell itself takes the lines apart; "node" only says what it was given.
  const got = spawnSync('sh', ['-c', `node() { printf '%s\\0' "$@"; printf '\\1'; }\n${all.map((a) => a.line).join('\n')}`], { cwd: HERE, encoding: 'utf8' });
  assert.equal(got.stderr, '');
  const lines = got.stdout.split('\u0001').slice(0, -1).map((l) => l.split('\0').slice(1, -1));
  assert.equal(lines.length, all.length);
  for (const [i, { line, args, lead }] of all.entries()) {
    assert.deepEqual(lines[i].slice(0, lead.length), lead);
    const rest = lines[i].slice(lead.length);
    if (rest[0] === '--json') assert.deepEqual(JSON.parse(rest[1]), args, line);
    else assert.deepEqual(rest, Object.entries(args).map(([k, v]) => `${k}=${v}`), line);
  }
});

test('the list says of an op what it needs; how to go on in a long answer is said there, and in help', () => {
  const op = { says: 'x', run: () => '' }, key = (required) => ({ type: 'string', says: 'k', required });
  const { description, inputSchema } = entry({ name: 't', says: 'T.', ops: { info: { ...op, args: {} }, get: { ...op, args: { a: key(true), b: key(false), from: FROM } } } });
  assert.equal(description, 'T. Ops: info, get(a, b?)');
  assert.deepEqual(inputSchema.properties.from, { type: 'integer' }, 'the app still knows the key');
});

test('the schemas are plain enough for every app', () => {
  for (const tool of tools.values()) {
    const { inputSchema, annotations: said } = entry(tool), annotations = { ...HINTS, ...said };       // an app takes what is not said as the protocol says
    assert.equal(inputSchema.type, 'object');
    for (const [key, rule] of Object.entries(inputSchema.properties)) {
      assert.ok(rule.type || rule.description, `${tool.name}.${key}`);
      if (rule.type === 'array') assert.ok(rule.items, `${tool.name}.${key}: some apps refuse a list without items`);
    }
    if (tool.ops) assert.deepEqual(inputSchema.properties.op.enum, Object.keys(tool.ops));
    assert.ok(!(annotations.readOnlyHint && annotations.destructiveHint));
    if (opsOf(tool).some(([, op]) => op.runs)) assert.deepEqual([annotations.readOnlyHint, annotations.openWorldHint], [false, true], 'code of the project may do anything');
    if (opsOf(tool).some(([, op]) => !op.reads)) assert.equal(annotations.readOnlyHint, false);
  }
});

test('a hint is only left out where the protocol takes it for just that', () => {
  assert.deepEqual(HINTS, { readOnlyHint: false, destructiveHint: true, openWorldHint: true }, 'the defaults of ToolAnnotations in the protocol');
  const op = { says: 'x', run: () => '' }, hints = (more) => entry({ name: 't', says: 'T.', ops: { a: { ...op, ...more } } }).annotations;
  assert.deepEqual(hints({ reads: true }), { readOnlyHint: true, destructiveHint: false, openWorldHint: false });
  assert.deepEqual(hints({}), { destructiveHint: false, openWorldHint: false });
  assert.deepEqual(hints({ net: true }), { destructiveHint: false });
  assert.equal(hints({ runs: true }), undefined);
});

test('a new tool is one new file: both doors have it, and the order stays the same', async () => {
  const more = withTools({ zoo: "export default { name: 'zoo', says: 'Animals.', anywhere: true, ops: { look: { says: 'looks', args: { who: { type: 'string', says: 'who', required: true } }, example: { who: 'owl' }, reads: true, run: (ctx, { who }) => `${who} looks back` } } };" });
  assert.equal(cli(['zoo', 'look', 'owl'], { tools: more }).text, 'owl looks back');
  const a = await app('new', { tools: more });
  const names = async () => (await a.send('tools/list')).result.tools.map((t) => t.name);
  assert.deepEqual(await names(), [...tools.keys(), 'zoo']);
  assert.deepEqual(await names(), await names());
  assert.equal((await a.call('zoo', { op: 'look', who: 'cat' })).text, 'cat looks back');
  await a.end();
});

test('the files stay small, say at the top what they are for, and use nothing but node', () => {
  for (const folder of ['.', 'lib', 'tools', 'gd', 'editor-link', 'tests', 'blender']) {
    for (const file of readdirSync(join(HERE, folder)).filter((f) => /\.(mjs|gd|py)$/.test(f))) {
      const text = read(HERE, folder, file);
      assert.ok(text.split('\n').length <= 400, `${file} is too long`);
      assert.match(text.split('\n').slice(0, 3).join('\n'), /^(\/\/|##?) .{30}/m, `${file} does not say what it is for`);
      for (const [, from] of text.matchAll(/^import .* from '([^']+)'/gm)) assert.match(from, /^(node:|\.)/, `${file} needs ${from}`);
    }
  }
});
