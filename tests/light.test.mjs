// node --test --test-concurrency=1 tests/light.test.mjs          about 15 minutes; needs Godot 4.7 (PATH or GODOT).
//   KINDS=castle,duel   only these kinds      PICTURES=<folder>   keeps the pictures there      FULL=<full studio>   also tries make_light
// The studio is copied, the copy is made read-only, and nothing in it may change (as root a lock does not hold, so it is also compared).
import assert from 'node:assert/strict';
import { execFile, spawn, spawnSync } from 'node:child_process';
import { chmodSync, copyFileSync, cpSync, existsSync, lstatSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { delimiter, join } from 'node:path';
import { after, before, describe, test } from 'node:test';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';

const HERE = fileURLToPath(new URL('..', import.meta.url));
const KINDS = ['side-action', 'castle', 'duel', 'endless-run', 'run-shoot', 'jazz', 'adventure', 'sneak-shoot', 'town'];
const work = mkdtempSync(join(tmpdir(), 'remi-light-test-'));
const studio = join(work, 'the refs', 'studio');        // a space in the way, as on many a computer
const run = promisify(execFile);

function all(folder, below = '') {
  return readdirSync(join(folder, below), { withFileTypes: true }).flatMap((e) => {
    const path = join(below, e.name);
    return e.isDirectory() ? [path, ...all(folder, path)] : [path];
  }).filter((p) => !/^\.git($|\/)/.test(p)).sort();
}
const snapshot = () => all(studio).map((p) => { const s = lstatSync(join(studio, p)); return `${p} ${s.isDirectory() ? '' : s.size} ${s.mtimeMs}`; }).join('\n');
const lock = (write) => { for (const p of ['', ...all(studio)]) { const full = join(studio, p); const mode = statSync(full).mode & 0o777; chmodSync(full, write ? mode | 0o200 : mode & ~0o222); } };

let was = '';
before(() => {
  cpSync(HERE, studio, { recursive: true, filter: (p) => !p.endsWith('/.git') });
  lock(false);
  was = snapshot();
});
after(() => { lock(true); rmSync(work, { recursive: true, force: true }); });

/** The plain command, as Ghost Code runs it: from the game's folder, one line of JSON, long work asked for again. */
async function door(cwd, args, env = {}) {
  const go = async (words) => {
    try { const r = await run(process.execPath, [join(studio, 'studio.mjs'), ...words], { cwd, env: { ...process.env, ...env }, timeout: 115_000 }); return { code: 0, out: r.stdout }; }
    catch (e) { return { code: e.code, out: e.stdout }; }
  };
  let got = await go(args);
  for (;;) {
    assert.ok(got.out.length < 6000, `the answer has ${got.out.length} letters`);
    const answer = JSON.parse(got.out);
    if (!answer.running) return { ...answer, code: got.code };
    got = await go(['--wait', answer.running]);
  }
}

test('both doors list the same tools', async () => {
  const child = spawn(process.execPath, [join(studio, 'mcp.mjs')], { cwd: work });
  let out = '';
  child.stdout.on('data', (d) => { out += d; });
  child.stdin.end(['{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18"}}', '{"jsonrpc":"2.0","id":2,"method":"tools/list"}',
    '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"handbook","arguments":{"words":"coyote time"}}}'].join('\n') + '\n');
  await new Promise((done) => child.on('close', done));
  const said = out.trim().split('\n').map(JSON.parse);
  const mcp = said.find((m) => m.id === 2).result.tools;
  const plain = (await door(work, [])).text.split('\n').filter((l) => /^[a-z_]+: /.test(l)).map((l) => l.split(':')[0]);
  assert.deepEqual(plain, mcp.map((t) => t.name));
  assert.match(said.find((m) => m.id === 3).result.content[0].text, /04|36/);
});

test('every app that opens this folder starts the light door, and a new game keeps its own', () => {
  for (const file of ['.mcp.json', '.cursor/mcp.json', '.vscode/mcp.json', '.codex/config.toml', '.gemini/settings.json', 'opencode.json']) {
    const here = readFileSync(join(HERE, file), 'utf8'), game = readFileSync(join(HERE, 'light', 'game', file), 'utf8');
    assert.match(here, /["/]mcp\.mjs"/, file);
    assert.doesNotMatch(here, /server\.mjs/, file);
    assert.match(game, /tools\/godot\/server\.mjs/, file);
  }
  const { command, args } = JSON.parse(readFileSync(join(HERE, '.mcp.json'), 'utf8')).mcpServers.remi;
  const r = spawnSync(command, args, { cwd: HERE, encoding: 'utf8', input: '{"jsonrpc":"2.0","id":1,"method":"tools/list"}\n' });
  assert.equal(JSON.parse(r.stdout.trim()).result.tools.length, 8);
});

test('the handbook answers, short', async () => {
  for (const given of [{ words: 'coyote time' }, { what: '36 §2' }, { game: '2D fighter' }, {}, { what: '36 all' }]) {
    const got = await door(work, ['handbook', JSON.stringify(given)]);
    assert.equal(got.ok, true, got.text);
  }
});

test('without Godot it says the sentence that installs it', async () => {
  const bare = join(work, 'bare');
  mkdirSync(bare);
  const node = join(process.execPath, '..');
  const got = await door(bare, ['start_game', '{"kind":"castle"}'], { GODOT: '', PATH: [node, '/bin'].filter((f) => !existsSync(join(f, 'godot'))).join(delimiter) });
  assert.equal(got.code, 127);
  assert.match(got.text, /godot: command not found/);
  assert.deepEqual(readdirSync(bare), []);
});

test('wrong words are refused in plain words', async () => {
  assert.equal((await door(work, ['start_gmae'])).code, 2);
  assert.equal((await door(work, ['look', '{"colour":1}'])).code, 2);
  assert.equal((await door(work, ['check_game'])).ok, false);
  assert.match((await door(work, ['start_game'])).text, /side-action.*castle|castle.*side-action/s);
});

const whole = (got) => (got.all_in ? readFileSync(got.all_in, 'utf8') : got.text);
const bad = (got) => whole(got).split('\n').filter((l) => !/^ok /.test(l)).join('\n');

test('odd input is refused at once', async () => {
  const big = join(work, 'big.json');
  writeFileSync(big, JSON.stringify({ words: 'x'.repeat(2_000_000) }));
  for (const word of [`@${big}`, '@/dev/zero', `@${work}`]) {
    if (word === '@/dev/zero' && !existsSync('/dev/zero')) continue;
    const got = await door(work, ['handbook', word]);
    assert.equal(got.code, 2, got.text);
    assert.match(got.text, /file/);
  }
  const long = join(work, 'long.json');
  writeFileSync(long, JSON.stringify({ words: 'jump land hit '.repeat(60_000) }));
  const before = Date.now();
  await door(work, ['handbook', `@${long}`]);
  assert.ok(Date.now() - before < 15_000, `${Date.now() - before} ms`);
});

test('answers name only the tools that are here', async () => {
  const none = await door(work, ['look', '{"project":"nope"}']);
  assert.match(none.text, /start_game/);
  const read = await door(work, ['handbook', '{"game":"2D fighter","job":"saves"}']);
  for (const got of [none, read]) assert.doesNotMatch(got.text, /\bop[ =](read|new)\b|tool studio/);
  assert.match(read.text, /handbook what=/);
});

test('no tool writes into the studio, also through a link', async () => {
  const link = join(work, 'into-studio');
  symlinkSync(join(studio, 'things'), link, 'junction');
  symlinkSync(join(studio, 'not-yet'), join(work, 'dangling'), 'junction');
  for (const folder of [join(studio, 'newgame'), join(link, 'g2'), join(work, 'dangling'), studio]) {
    const got = await door(work, ['start_game', JSON.stringify({ kind: 'castle', folder })]);
    assert.equal(got.ok, false, `${folder}: ${got.text}`);
    assert.match(got.text, /inside the studio/);
  }
  for (const tool of ['check_game', 'look', 'play_test']) {
    const got = await door(work, [tool, JSON.stringify({ project: join(studio, 'starters', 'side-action') })]);
    assert.match(got.text, /inside the studio/, `${tool}: ${got.text}`);
  }
});

describe('one more foe', () => {
  const clean = join(work, 'foes', 'clean');
  const fresh = (name) => { const to = join(work, 'foes', name); cpSync(clean, to, { recursive: true }); return to; };
  before(async () => {
    mkdirSync(clean, { recursive: true });
    const made = await door(clean, ['start_game', '{"kind":"side-action","title":"Foes"}']);
    assert.equal(made.ok, true, made.text);
  });

  test('the game\'s own command runs, with a space in the way to the studio', () => {
    const page = readFileSync(join(clean, 'AGENTS.md'), 'utf8');
    assert.ok(page.length <= 3000, `${page.length} letters`);
    const command = /Studio \(run here\): `([^`]+)`/.exec(page)[1];
    const r = spawnSync(command, { cwd: clean, shell: true, encoding: 'utf8' });
    assert.equal(r.status, 0, `${command}\n${r.stdout}${r.stderr}`);
  });

  test('two at once are both kept, in the colour asked for, and the whole check stays green', async () => {
    const game = fresh('two');
    const [a, b] = await Promise.all([
      door(game, ['add', '{"what":"foe","name":"bat","like":"flyer","colour":"green"}']),
      door(game, ['add', '{"what":"foe","name":"imp","like":"shooter"}']),
    ]);
    assert.equal(a.ok, true, a.text);
    assert.equal(b.ok, true, b.text);
    const cast = JSON.parse(readFileSync(join(game, 'game', 'cast.json'), 'utf8'));
    assert.deepEqual(Object.keys(cast.foes).sort(), ['bat', 'imp']);
    assert.match(a.text, new RegExp(`tile \\[${cast.foes.bat.at.join(', ')}\\]`));
    const greens = cast.foes.bat.palette.filter((hex) => { const [r, g, bl] = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16)); return g > r * 1.3 && g > bl * 1.15; });
    assert.ok(greens.length >= 4, `green: ${cast.foes.bat.palette.join(' ')}`);
    const checked = await door(game, ['check_game']);                  // test_cast also looks for colours that are not on the list
    assert.equal(checked.ok, true, bad(checked));
  });

  for (const like of ['walker', 'charger', 'shield', 'jumper']) {
    test(`a ${like}: the game\'s tests stay green`, async () => {
      const game = fresh(like);
      const got = await door(game, ['add', JSON.stringify({ what: 'foe', name: 'wick', like })]);
      assert.equal(got.ok, true, got.text);
      const checked = await door(game, ['check_game', '{"words":"test_play test_cast test_rules test_base test_combos test_smooth test_arts test_magic test_signs test_armory test_comfort test_thumbs"}']);
      assert.equal(checked.ok, true, bad(checked));
    });
  }

  test('other kinds of game say that they can not', async () => {
    const game = join(work, 'foes', 'duel');
    mkdirSync(game, { recursive: true });
    await door(game, ['start_game', '{"kind":"duel"}']);
    const cast = () => (existsSync(join(game, 'game', 'cast.json')) ? readFileSync(join(game, 'game', 'cast.json'), 'utf8') : '');
    const was = cast();
    const got = await door(game, ['add', '{"what":"foe","name":"wick","like":"flyer"}']);
    assert.equal(got.ok, false, got.text);
    assert.match(got.text, /side-action/);
    assert.equal(cast(), was);
  });
});

describe('a new game of every kind, from the read-only studio', () => {
  const kinds = process.env.KINDS ? process.env.KINDS.split(',') : KINDS;
  for (const kind of kinds) {
    test(kind, async () => {
      const game = join(work, 'games', kind);
      mkdirSync(game, { recursive: true });
      const made = await door(game, ['start_game', JSON.stringify({ kind, title: `Try ${kind}` })]);
      assert.equal(made.ok, true, made.text);
      assert.ok(readFileSync(join(game, 'AGENTS.md'), 'utf8').length <= 3000, 'the game\'s AGENTS.md is too long');
      assert.match(readFileSync(join(game, 'AGENTS.md'), 'utf8'), /studio\.mjs/);
      const checked = await door(game, ['check_game']);
      const whole = checked.all_in ? readFileSync(checked.all_in, 'utf8') : checked.text;
      assert.equal(checked.ok, true, whole.split('\n').filter((l) => !/^ok /.test(l)).join('\n'));
      assert.doesNotMatch(whole, /SCRIPT ERROR|Parse Error/);
      const seen = await door(game, ['look']);
      assert.equal(seen.ok, true, seen.text);
      const [picture] = seen.pictures;
      assert.ok(statSync(picture).size < 1_000_000 && statSync(picture).size > 20_000, `${statSync(picture).size} bytes`);
      if (process.env.PICTURES) { mkdirSync(process.env.PICTURES, { recursive: true }); copyFileSync(picture, join(process.env.PICTURES, `${kind}.png`)); }
    });
  }
});

test('the full studio makes this one anew', { skip: !process.env.FULL }, () => {
  const to = join(work, 'anew');
  const r = spawnSync(process.execPath, [join(HERE, 'tools', 'make_light.mjs'), '--from', process.env.FULL, '--to', to], { encoding: 'utf8' });
  assert.equal(r.status, 0, r.stderr);
  const stamp = (folder) => JSON.parse(readFileSync(join(folder, 'made-from.json'), 'utf8'));
  assert.deepEqual(stamp(to).files, stamp(HERE).files);
  for (const file of stamp(HERE).files) assert.ok(readFileSync(join(to, file)).equals(readFileSync(join(HERE, file))), `${file} is not what make_light writes`);
  assert.ok(stamp(to).bytes < 60_000_000, `${stamp(to).bytes} bytes`);
});

test('nothing was written into the studio', () => { assert.equal(snapshot(), was); });
