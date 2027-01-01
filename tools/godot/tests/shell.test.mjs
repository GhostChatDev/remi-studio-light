// The second real door: cli.mjs, and the keeper behind it that holds a started game between two commands.
import assert from 'node:assert/strict';
import { spawn, spawnSync } from 'node:child_process';
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { connect } from 'node:net';
import { join, relative } from 'node:path';
import test from 'node:test';
import { PROJECT, STUDIO, cli, folder, inStudio, put, running, until, withTools } from './helper.mjs';
import { cache } from '../lib/files.mjs';

const WORK = `kept-game-${process.pid}`;
const T = new URL('../', import.meta.url).href;
// A pretended game: a program that stays, and a number that only its own process knows.
const EXTRA = withTools({
  pet: `import { start, killTree, run } from '${T}lib/run.mjs';
const no = { args: {}, example: {}, keeps: true };
export default { name: 'pet', says: 'Something that stays.', ops: {
  start: { ...no, says: 'starts', run: async (ctx) => { const c = start(process.execPath, ['-e', 'setInterval(() => {}, 1000) // ${WORK}']); const pet = { n: 0, c };
    c.on('exit', () => ctx.kept.gone('pet', pet)); await ctx.kept.set('pet', pet, () => killTree(c.pid)); return 'started'; } },
  feed: { ...no, says: 'feeds', args: { n: { type: 'integer', says: 'how much' } }, run: (ctx, { n = 1 }) => { const p = ctx.kept.get('pet'); if (!p) return { text: 'no pet; start one', red: true }; p.n += n; return 'ate ' + p.n; } },
  stop: { ...no, says: 'stops', run: async (ctx) => { await ctx.kept.end('pet'); return 'stopped'; } },
  late: { ...no, says: 'breaks when nobody looks any more', run: () => { setTimeout(() => { throw new Error('late'); }, 20); Promise.reject(new Error('later')); return 'went'; } },
  sleep: { ...no, says: 'takes long', run: async (ctx) => { ctx.progress('zzz'); await run(process.execPath, ['-e', 'setInterval(() => {}, 1000) // ${WORK}-sleep'], { signal: ctx.signal, limit: 60000 }); return 'x'; } } } };`,
});
const game = () => folder({ 'project.godot': PROJECT });
const address = () => { const at = join(cache('keepers')); return readdirSync(at).filter((f) => f.endsWith('.json')).map((f) => join(at, f)); };

test('list, help and the exit codes', () => {
  const list = cli(['list']);
  assert.equal(list.code, 0);
  assert.match(list.text, /^ {2}read\(what, from\?\)/m);
  assert.equal(cli([]).code, 2);
  assert.match(cli(['--help']).text, /<tool> <op>/);
  assert.match(cli(['help', 'handbook', 'read']).text, /typed: node tools\/godot\/cli\.mjs handbook read what="36 §2"/);
  for (const words of [['handbok'], ['handbook'], ['handbook', 'raed'], ['handbook', 'read'], ['handbook', 'read', 'wat=36'], ['handbook', 'read', 'x', '3', 'y'], ['help', '--json', '{bad'], ['help', '--json', '[1]'], ['help', '--project']]) {
    const got = cli(words);
    assert.equal(got.code, 2, words.join(' '));
    assert.ok(got.text && !/\n\s+at /.test(got.text) && !got.err, `one clear answer: ${words.join(' ')}`);
  }
  assert.match(cli(['handbook', 'raed']).text, /Did you mean "read"/);
});

test('the same answer through both spellings', { skip: !inStudio && 'no handbook here' }, () => {
  const wanted = cli(['handbook', 'read', 'what=36 §2']).text;
  assert.match(wanted, /^\[36 §2: /);
  assert.equal(cli(['handbook', 'read', '36 §2']).text, wanted, 'a word without = goes to the next key');
  assert.equal(cli(['handbook', '--json', '{"op":"read","what":"36 §2"}']).text, wanted);
  assert.equal(cli(['handbook', 'read', '--json', '-'], { input: '{"what":"36 §2"}' }).text, wanted);
  const file = join(folder({ 'a.json': '{"what":"36 §2"}' }), 'a.json');
  assert.equal(cli(['handbook', 'read', '--json', `@${file}`]).text, wanted);
});

test('in a game the handbook is found through its AGENTS.md or STUDIO, or it says how', { skip: !inStudio && 'no handbook here' }, () => {
  const copy = withTools({});                                             // the tools as they lie in a game
  const root = join(copy, '..', '..');
  put(join(root, 'project.godot'), PROJECT);
  const look = (env) => cli(['handbook', 'read', '36 §2'], { cwd: root, tools: copy, env });
  const none = look();
  assert.deepEqual([none.code, /Set STUDIO to its folder/.test(none.text)], [1, true]);
  assert.match(look({ STUDIO }).text, /## 2\. Blows/);
  assert.match(look({ STUDIO: root }).text, /STUDIO is set to .*no studio/);
  put(join(root, 'AGENTS.md'), `Not \`game/data.gd\` and not \`../nothing\`. They are in the studio, \`${relative(root, STUDIO)}\`.\n`);
  assert.match(look().text, /## 2\. Blows/);
});

test('what an op started lives on in the next command, one for each project', async () => {
  const one = game(), two = game();
  const pet = (project, ...words) => cli(['pet', ...words], { cwd: project, tools: EXTRA });
  assert.deepEqual(pet(one, 'feed'), { code: 1, text: 'no pet; start one', err: '' });
  assert.equal(pet(one, 'start').text, 'started');
  assert.equal(pet(one, 'feed', 'n=2').text, 'ate 2');
  assert.equal(cli(['pet', 'feed', '--project', one], { tools: EXTRA }).text, 'ate 3', 'also from another folder');
  assert.equal(pet(two, 'feed').code, 1, 'the other project has its own');
  assert.equal(pet(one, 'feed', 'n=x').code, 2);
  assert.equal(running(WORK).length, 1);
  const [file] = address();
  if (process.platform !== 'win32') assert.equal(statSync(file).mode & 0o777, 0o600);
  assert.ok(!running('keeper.mjs').some((line) => line.includes(JSON.parse(readFileSync(file)).token)), 'the token is not on a command line');
  assert.deepEqual(readdirSync(one), ['project.godot'], 'nothing is written into the project');
  assert.equal(pet(one, 'stop').text, 'stopped');
  assert.ok(await until(() => running(EXTRA).length === 0 && running(WORK).length === 0), 'the keeper and the game are gone');
  assert.equal(address().length, 0);
});

test('two first commands at once get one keeper', async () => {
  const project = game();
  const run = (op) => new Promise((done) => { const c = spawn(process.execPath, [join(EXTRA, 'cli.mjs'), 'pet', op], { cwd: project }); c.on('exit', done); });
  assert.deepEqual(await Promise.all([run('start'), run('start'), run('start')]), [0, 0, 0]);
  assert.equal(running(join(EXTRA, 'keeper.mjs')).length, 1);
  assert.ok(await until(() => running(WORK).length === 1), 'and one game: the last start wins');
  assert.deepEqual(await Promise.all([run('feed'), run('feed'), run('feed')]), [0, 0, 0]);
  assert.equal(cli(['pet', 'feed'], { cwd: project, tools: EXTRA }).text, 'ate 4');
  cli(['pet', 'stop'], { cwd: project, tools: EXTRA });
});

test('without the token the line is closed', async () => {
  const project = game();
  cli(['pet', 'start'], { cwd: project, tools: EXTRA });
  const { port, token } = JSON.parse(readFileSync(address()[0]));
  const say = (line) => new Promise((done) => {
    let got = '';
    const s = connect(port, '127.0.0.1', () => s.write(line));
    s.on('data', (d) => { got += d; });
    s.on('error', () => {});
    s.on('close', () => done(got));
  });
  const asked = (word) => `{"token":${JSON.stringify(word)},"tool":"pet","given":{"op":"feed"}}\n`;
  // The letters é are two bytes each: a word can be as long as ours in letters and not in bytes, and the other way round.
  const wrong = [undefined, null, 7, [token], '', '0'.repeat(token.length), 'é'.repeat(token.length), 'é'.repeat(token.length / 2), '\u{1f47b}'.repeat(token.length / 2), `${token}0`, token.slice(1)];
  for (const line of [...wrong.map(asked), 'GET / HTTP/1.1\n\n', 'null\n']) assert.equal(await say(line), '', line);
  assert.match(await say(asked(token)), /ate 1/, 'after all these the keeper and its game are still there');
  cli(['pet', 'stop'], { cwd: project, tools: EXTRA });
});

test('the keeper ends when its game ends, after a rest, and a dead one is replaced', async () => {
  const project = game();
  const pet = (...words) => cli(['pet', ...words], { cwd: project, tools: EXTRA, env: { KEEPER_IDLE: '700' } });
  pet('start');
  assert.ok(await until(() => running(WORK).length === 0 && running(join(EXTRA, 'keeper.mjs')).length === 0, 4000), 'after a rest');
  pet('start');
  process.kill(JSON.parse(readFileSync(address()[0])).pid, 'SIGKILL');
  spawnSync('pkill', ['-9', '-f', `// ${WORK}$`]);                          // a real game goes when its line closes; this one can not
  assert.equal(pet('feed').text, 'no pet; start one', 'a new keeper answers');
});

test('a mistake of a tool that comes after its answer does not end the game', async () => {
  const project = game();
  const pet = (...words) => cli(['pet', ...words], { cwd: project, tools: EXTRA }).text;
  pet('start');
  assert.equal(pet('late'), 'went');
  await new Promise((r) => setTimeout(r, 200));
  assert.equal(pet('feed'), 'ate 1');
  pet('stop');
});

test('stopping the command stops its work in the keeper', async () => {
  const project = game();
  cli(['pet', 'start'], { cwd: project, tools: EXTRA });
  const child = spawn(process.execPath, [join(EXTRA, 'cli.mjs'), 'pet', 'sleep'], { cwd: project });
  assert.ok(await until(() => running(`${WORK}-sleep`).length === 1));
  child.kill('SIGTERM');
  assert.ok(await until(() => running(`${WORK}-sleep`).length === 0, 3000));
  assert.equal(cli(['pet', 'feed'], { cwd: project, tools: EXTRA }).text, 'ate 1', 'the rest lives on');
  cli(['pet', 'stop'], { cwd: project, tools: EXTRA });
  assert.ok(await until(() => running(EXTRA).length === 0));

});
