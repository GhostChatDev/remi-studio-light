// The small parts everything stands on: words, arguments, the fence, files, the log.
import assert from 'node:assert/strict';
import { chmodSync, existsSync, linkSync, mkdirSync, readdirSync, statSync, symlinkSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { folder, put, read } from './helper.mjs';
import { fromWord, understand } from '../lib/args.mjs';
import { cache, glob, locked, store, walk } from '../lib/files.mjs';
import { errorsIn } from '../lib/log.mjs';
import { inside, res, toRead, toWrite } from '../lib/paths.mjs';
import { Misread, cut, nearest } from '../lib/words.mjs';

test('the nearest right name, and none when nothing is near', () => {
  assert.equal(nearest('finf', ['read', 'find', 'routes']), 'find');
  assert.equal(nearest('raed', ['read', 'find']), 'read');
  assert.equal(nearest('handboook', ['help', 'handbook']), 'handbook');
  assert.equal(nearest('input', ['input_set', 'get']), 'input_set');
  assert.equal(nearest('zebra', ['read', 'find']), '');
  assert.equal(nearest('move_slide', ['slide', 'move_and_collide', 'move_and_slide', 'is_on_wall']), 'move_and_slide', 'a word left out');
  assert.equal(nearest('set_input', ['info', 'inputs', 'input_set', 'set']), 'input_set', 'the words turned round');
  assert.equal(nearest('set_flip', ['set_text', 'set_flip_h']), 'set_flip_h');
});

test('a long answer is cut at a line and says how to go on', () => {
  const text = Array.from({ length: 1000 }, (_, i) => `line ${i + 1}`).join('\n');
  const first = cut(text);
  assert.ok(first.length < 6200);
  const next = Number(/from=(\d+)/.exec(first)[1]);
  assert.ok(first.includes(`line ${next - 1}\n`));
  assert.ok(cut(text, { from: next }).startsWith(`line ${next}\n`), 'nothing is lost between two parts');
  assert.equal(cut('short'), 'short');
  assert.ok(cut('x'.repeat(9000)).length < 6200, 'one endless line is cut too');
  assert.match(cut(text, { from: 5000 }), /only 1000 lines/);
});

const SPEC = {
  name: { type: 'string', says: 'a name', required: true }, steps: { type: 'integer', says: 'how many', min: 1, max: 9 }, on: { type: 'boolean', says: 'on' },
  list: { type: 'array', items: 'string', says: 'words' }, how: { type: 'string', says: 'how', one_of: ['fast', 'slow'] }, value: { type: 'any', says: 'anything' },
};
const said = (given) => { try { understand(SPEC, given); } catch (error) { assert.ok(error instanceof Misread); return error.message; } return ''; };

test('arguments: right types pass, text that means one is turned into it', () => {
  assert.deepEqual(understand(SPEC, { name: 'a', steps: '3', on: 'true', list: '["x","y"]', value: '7' }), { name: 'a', steps: 3, on: true, list: ['x', 'y'], value: '7' });
  assert.deepEqual(understand(SPEC, { name: 5, list: 'x' }), { name: '5', list: ['x'] });
  assert.deepEqual(understand(SPEC, { name: 'a', steps: null }), { name: 'a' });
});

test('arguments: every mistake is named, with the nearest right word', () => {
  assert.match(said({ name: 'a', stepz: 1 }), /no key "stepz".* Did you mean "steps"/);
  assert.match(said({}), /"name" \(a name\) is missing/);
  assert.match(said({ name: 'a', steps: 'many' }), /"steps" must be of type integer, not "many"/);
  assert.match(said({ name: 'a', steps: 1.5 }), /integer/);
  assert.match(said({ name: 'a', steps: 10 }), /at most 9/);
  assert.match(said({ name: 'a', how: 'fats' }), /Did you mean "fast"/);
  assert.match(said({ name: 'a', list: [1] }), /number 1 is 1/);
  assert.match(said({ name: 'a', toString: 1 }), /no key "toString"/);
});

test('a word of the shell gets the type of its key', () => {
  assert.equal(fromWord({ type: 'integer' }, '-3'), -3);
  assert.equal(fromWord({ type: 'integer' }, '3.5'), undefined);
  assert.equal(fromWord({ type: 'boolean' }, 'no'), false);
  assert.deepEqual(fromWord({ type: 'array', items: 'string' }, 'space, pad_a'), ['space', 'pad_a']);
  assert.deepEqual(fromWord({ type: 'array', items: 'integer' }, '1,2'), [1, 2]);
  assert.deepEqual(fromWord({ type: 'any' }, '[1,2]'), [1, 2]);
  assert.equal(fromWord({ type: 'any' }, 'canvas_items'), 'canvas_items');
  assert.deepEqual(['1.5', '1.0'].map((w) => fromWord({ type: 'any' }, w)), [1.5, '1.0'], 'a version keeps its zero');
});

test('the fence: nothing outside of the project, also not through a link', () => {
  const root = folder({ 'game/a.gd': '' }), out = folder({ 'secret.txt': 's' });
  symlinkSync(out, join(root, 'door'));
  symlinkSync(join(out, 'not-there-yet'), join(root, 'game', 'nowhere'));
  symlinkSync(join(root, 'game'), join(root, 'same'));
  assert.equal(res(root, inside(root, 'res://game/a.gd')), 'res://game/a.gd');
  assert.equal(res(root, inside(root, 'new/deep/b.gd')), 'res://new/deep/b.gd');
  assert.equal(res(root, inside(root, 'same/b.gd')), 'res://game/b.gd', 'a link that stays inside is fine');
  assert.equal(res(root, inside(root, 'game\\a.gd')), 'res://game/a.gd');
  for (const bad of ['../x', 'game/../../x', 'res://../x', '/etc/passwd', join(out, 'secret.txt'), 'door/secret.txt', 'door/new.txt', 'game/nowhere', '..\\x', 'C:\\Windows\\x', 'C:x', 'user://save', 'a\0b', `${root}-other/x`]) {
    assert.throws(() => inside(root, bad), /not inside the project|link to nowhere/, bad);
  }
  for (const bad of ['.git/hooks/pre-commit', '.godot/x', '.GIT/config', '.', 'res://']) assert.throws(() => toWrite(root, bad), /do not write there|project itself/, bad);
});

test('reading may go to the studio, and nowhere else', () => {
  const root = folder({ 'a.txt': '' }), studio = folder({ '36.md': '' }), other = folder({ 'x.txt': '' });
  assert.ok(toRead([root, studio], '36.md').endsWith('36.md'));
  assert.ok(toRead([root, studio], join(studio, '36.md')).endsWith('36.md'));
  assert.throws(() => toRead([root, studio], join(other, 'x.txt')), /not inside/);
  assert.throws(() => toRead([root, studio], 'gone.txt'), /gone\.txt/);
});

test('a file is there whole or not at all, and keeps its rights', () => {
  const root = folder({ 'run.sh': 'old' });
  chmodSync(join(root, 'run.sh'), 0o755);
  store(join(root, 'run.sh'), 'new');
  store(join(root, 'deep', 'er', 'a.txt'), 'x');
  assert.equal(read(root, 'run.sh'), 'new');
  if (process.platform !== 'win32') assert.equal(statSync(join(root, 'run.sh')).mode & 0o777, 0o755);
  mkdirSync(join(root, 'folder'));
  assert.throws(() => store(join(root, 'folder'), 'x'), /Can not write/);
  // A second name for the old file shows what was done: written over, it would change too. Swapped, it keeps the old text whole.
  linkSync(join(root, 'run.sh'), join(root, 'old.sh'));
  store(join(root, 'run.sh'), 'newer');
  assert.deepEqual([read(root, 'run.sh'), read(root, 'old.sh')], ['newer', 'new'], 'the old file is never written into');
  assert.deepEqual(readdirSync(root).sort(), ['deep', 'folder', 'old.sh', 'run.sh'], 'no half file stays behind');
});

test('files of a project: without .git, .godot and what Godot ignores', () => {
  const root = folder({ 'a.gd': '', 'b/c.gd': '', '.git/x': '', '.godot/y': '', 'build/.gdignore': '', 'build/z.png': '' });
  assert.deepEqual(walk(root), ['a.gd', 'b/c.gd']);
  assert.ok(walk(root, { ignored: true }).includes('build/z.png'));
  const some = (pattern) => ['a.gd', 'b/c.gd', 'b/d/e.tscn', 'b/f(1).png'].filter(glob(pattern));
  assert.deepEqual(some('*.gd'), ['a.gd', 'b/c.gd']);
  assert.deepEqual(some('b/*'), ['b/c.gd', 'b/f(1).png']);
  assert.deepEqual(some('res://b/**'), ['b/c.gd', 'b/d/e.tscn', 'b/f(1).png']);
  assert.deepEqual(some('**/*.{gd,tscn}'), ['a.gd', 'b/c.gd', 'b/d/e.tscn']);
  assert.deepEqual(some('b/f(?).png'), ['b/f(1).png']);
});

test('one at a time, and the lock of a dead program is taken over', async () => {
  let inIt = 0, most = 0;
  const work = async () => { most = Math.max(most, ++inIt); await new Promise((r) => setTimeout(r, 20)); inIt--; };
  await Promise.all([1, 2, 3].map(() => locked('try', work)));
  assert.equal(most, 1);
  await assert.rejects(locked('try', () => { throw new Error('no'); }), /no/);
  put(join(cache('locks'), 'try', 'pid'), '999999999');
  assert.equal(await locked('try', () => 5), 5);
  assert.ok(!existsSync(join(cache('locks'), 'try')));
  if (process.platform !== 'win32') assert.equal(statSync(join(cache('locks'), '..')).mode & 0o777, 0o700);
});

test("Godot's own words become file, line and text", () => {
  const log = `Godot Engine v4.7.2
SCRIPT ERROR: Parse Error: Cannot assign a value of type "String" as "int".
          at: GDScript::reload (res://bad.gd:2)
hello
ERROR: Failed to load script "res://game/x.gd" with error "Parse error".
   at: load (modules/gdscript/gdscript_resource_format.cpp:46)
ERROR: mine
   at: push_error (core/variant/variant_utility.cpp:1023)
   GDScript backtrace (most recent call first):
       [0] hurt (res://hero.gd:41)
       [1] _process (res://main.gd:3)
WARNING: careful
     at: push_warning (core/variant/variant_utility.cpp:1033)
ERROR: mine
   at: push_error (core/variant/variant_utility.cpp:1023)
   GDScript backtrace (most recent call first):
       [0] hurt (res://hero.gd:41)`;
  assert.deepEqual(errorsIn(log).map((e) => [e.kind, e.file, e.line, e.text.slice(0, 20)]), [
    ['error', 'res://bad.gd', 2, 'Parse Error: Cannot '],
    ['error', 'res://game/x.gd', 0, 'Failed to load scrip'],
    ['error', 'res://hero.gd', 41, 'mine'],
    ['warning', 'core/variant/variant_utility.cpp', 1033, 'careful'],
  ]);
});
