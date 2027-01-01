// node --test --test-concurrency=1 tests/light.test.mjs          about 15 minutes; needs Godot 4.7 (PATH or GODOT).
//   KINDS=castle,duel   only these kinds      PICTURES=<folder>   keeps the pictures there   
// The studio is copied, the copy is made read-only, and nothing in it may change (as root a lock does not hold, so it is also compared).
import assert from 'node:assert/strict';
import { execFile, spawn, spawnSync } from 'node:child_process';
import { chmodSync, copyFileSync, cpSync, existsSync, lstatSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { delimiter, join } from 'node:path';
import { after, before, describe, test } from 'node:test';
import { fileURLToPath } from 'node:url';
import { cache } from '../tools/godot/lib/files.mjs';
import { promisify } from 'node:util';

const HERE = fileURLToPath(new URL('..', import.meta.url));
const KINDS = ['blank', 'platform', 'side-action', 'castle', 'duel', 'endless-run', 'run-shoot', 'jazz', 'adventure', 'sneak-shoot', 'town'];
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
  assert.equal(JSON.parse(r.stdout.trim()).result.tools.length, 13);
});

test('the handbook answers, short', async () => {
  for (const given of [{ words: 'coyote time' }, { what: '36 §2' }, { game: '2D fighter' }, {}, { what: '36 all' }]) {
    const got = await door(work, ['handbook', JSON.stringify(given)]);
    assert.equal(got.ok, true, got.text);
  }
});

const PLANS = readFileSync(join(HERE, 'light', '2D-GAMES.md'), 'utf8').split(/^(?=## \d+\. )/m).slice(1);
const heads = (file) => [...readFileSync(join(HERE, file), 'utf8').matchAll(/^## (\d+)\. (.+)$/gm)].map((m) => `${m[1]}. ${m[2]}`);

test('every kind of 2D game has a plan, and all of it is true', async () => {
  const own = heads('light/2D-GAMES.md');
  assert.deepEqual(own.slice(0, 33), heads('02-GENRES.md'));
  assert.deepEqual(own.map((h) => parseInt(h)), own.map((_, i) => i + 1));
  assert.ok(own.length >= 44, `${own.length} plans`);
  const chapters = Object.fromEntries(readdirSync(HERE).filter((f) => /^\d\d-.*\.md$/.test(f)).map((f) => [f.slice(0, 2), readFileSync(join(HERE, f), 'utf8')]));
  const kits = readdirSync(join(HERE, 'proof', 'arcade', 'kit'));
  const { TOOLS } = await import('../light/tools.mjs');
  const args = TOOLS.find((t) => t.name === 'sprites').args;
  for (const plan of PLANS) {
    const name = plan.split('\n', 1)[0];
    for (const part of ['Also called:', '**In one line:**', '**Start from:**', '**Already built:**', '**First version:**', '**Numbers:**', '**Pictures:**', '**Build order:**', '**Traps:**', '**Ready prompt:**', '**Read more:**']) assert.ok(plan.includes(part), `${name} has no ${part}`);
    assert.ok(plan.length < 4200, `${name}: ${plan.length} letters`);
    for (const [, kind] of plan.matchAll(/start_game`? kind `?([\w-]+)/g)) assert.ok(['blank', 'platform', 'side-action', 'castle', 'duel', 'endless-run', 'run-shoot', 'jazz'].includes(kind), `${name}: ${kind} is no 2D start`);
    for (const [, kit] of plan.matchAll(/\bkit[ /]`?([a-z]+)`/g)) assert.ok(kits.includes(kit), `${name}: there is no kit ${kit}`);
    const prompt = /```\n(.*?)\n```/s.exec(plan)[1];
    for (const word of ['<studio>/studio.mjs', 'start_game', 'sprites', 'check_game', 'look', '{NAME}', '{HERO}', '{WORLD}', 'stays 2D']) assert.ok(prompt.includes(word), `${name}: its prompt says nothing of ${word}`);
    assert.ok(!/2D only|project\.godot|"file":"(?!bodies\/)/.test(plan), name);
    for (const [, json] of plan.matchAll(/start_game '(\{.*?\})'/g)) for (const kit of JSON.parse(json).kits ?? []) assert.ok(kits.includes(kit), `${name}: there is no kit ${kit}`);
    const commands = [...plan.matchAll(/sprites '(\{.*?\})'/g)];
    assert.ok(commands.length, `${name} has no command for its pictures`);
    for (const [, json] of commands) {
      const given = JSON.parse(json);
      for (const [key, value] of Object.entries(given)) {
        assert.ok(args[key], `${name}: sprites has no ${key}`);
        if (args[key].one_of) assert.ok(args[key].one_of.includes(value), `${name}: ${key} ${value}`);
        if (args[key].max) assert.ok(value >= args[key].min && value <= args[key].max, `${name}: ${key} ${value}`);
      }
      assert.ok(given.file && given.name, name);
    }
    for (const [ref, id, section] of plan.matchAll(/\b(\d\d) §(\d+[a-z]?)/g)) assert.match(chapters[id] ?? '', new RegExp(`^## ${section}\\. `, 'm'), `${name}: ${ref}`);
  }
});

test('every start that lies here can be made here, and is tried', () => {
  const there = readdirSync(join(HERE, 'starters'), { withFileTypes: true }).filter((e) => e.isDirectory()).map((e) => e.name);
  assert.deepEqual(there.sort(), [...KINDS].sort());
});

test('the plans name no game of other people', () => {
  // The handbook names them in one line of each kind ("Vibe only"): exactly those words may not be in the plans.
  const names = [...readFileSync(join(HERE, '02-GENRES.md'), 'utf8').matchAll(/^- \*\*Vibe only:\*\* (.+)$/gm)].flatMap((m) => m[1].split(/[,;(]/)).map((n) => n.replace(/[.)*]/g, '').trim()).filter((n) => /^[A-Z0-9]/.test(n) && n.length > 3 && n.split(' ').length < 6);
  assert.ok(names.length > 60, `${names.length} names`);
  const text = PLANS.join('\n');
  for (const n of names) assert.ok(!new RegExp(`(^|[^\\w])${n.replace(/[^\w\s]/g, '.')}($|[^\\w])`).test(text), `"${n}" is in the plans`);
});

test('a plan is found by the words people use', async () => {
  const list = await door(work, ['game_plan']);
  assert.equal((list.text.match(/^\d+\. /gm) ?? []).length, PLANS.length);
  // As people ask, also children and with typing errors.
  const asked = { 1: ['a jumping game', 'jump and run', 'platfromer'], 3: ['rougelike'], 6: ['spaceship game', 'bullethell'], 7: ['autorunner', 'vertical jumper'], 8: ['racing', 'car game'], 10: ['scary game', 'make me a game where you run away from a monster'],
    12: ['tower defense', 'towerdefence', 'defend my castle'], 13: ['a farming game', 'fishing'], 14: ['card game'], 15: ['fighting game', 'figthing game', 'boxing'], 17: ['bullet heaven'], 18: ['a shooting game from above'], 19: ['stealth'], 21: ['rpg'],
    23: ['match 3', 'bubble shooter'], 24: ['build a city'], 26: ['soccer'], 27: ['co op', 'game for two players'], 33: ['33', 'bomb game'], 34: ['snake', 'brick breaker'], 35: ['idle game'], 36: ['chess', 'solitaire'], 37: ['quiz'], 38: ['escape room', 'point and click adventure'],
    39: ['building game', 'dig and build'], 40: ['cooking game'], 41: ['rts'], 42: ['mini golf', 'pinball'], 43: ['virtual pet', 'cat game'], 44: ['hack and slash'] };
  const { findPlans } = await import('../light/tools.mjs');
  for (const [number, ways] of Object.entries(asked)) for (const way of ways) assert.equal(findPlans(way)[0]?.p.number, number, way);
  for (const [said, head] of [['tower defense', '12.'], ['33', '33.'], ['quiz', '37.']]) {
    const got = await door(work, ['game_plan', JSON.stringify({ kind: said })]);
    assert.equal(got.ok, true, got.text);
    assert.ok(got.text.startsWith(`## ${head}`), `"${said}" gives ${got.text.split('\n', 1)[0]}`);
    assert.equal(got.all_in, undefined, `"${said}" is cut`);
    assert.doesNotMatch(got.text, /<studio>/);
    assert.match(got.text, /"[^"]*the refs\/studio\/studio\.mjs" start_game/, 'a path with a space stands in quotes');
  }
  const several = await door(work, ['game_plan', '{"kind":"flying"}']);        // in doubt it asks back, it does not guess
  assert.equal(several.ok, true);
  assert.match(several.text, /^Several plans fit/);
  assert.equal((await door(work, ['game_plan', '{"kind":"zzzz"}'])).ok, false);
});

describe('flat pictures of a 3D body', () => {
  const body = join(studio, 'starters', 'adventure', 'art', 'hero.glb');
  const game = join(work, 'an empty game');
  before(() => {
    mkdirSync(game);
    writeFileSync(join(game, 'project.godot'), 'config_version=5\n\n[application]\n\nconfig/name="Empty"\nconfig/features=PackedStringArray("4.7")\n');
  });
  /** Loads what was made as a game does, and says what is in it. */
  const inGame = (name) => {
    writeFileSync(join(game, 'read.gd'), `extends SceneTree
func _init() -> void:
	var frames: SpriteFrames = load("res://art/${name}.tres")
	var canvas := {}
	var empty := 0
	for move in frames.get_animation_names():
		for i in frames.get_frame_count(move):
			var picture := frames.get_frame_texture(move, i) as AtlasTexture
			canvas[picture.get_size()] = true
			empty += int(picture.atlas == null or picture.atlas.get_image().get_region(picture.region).get_used_rect().size.y < 8)
	print("READ ", JSON.stringify({"moves": frames.get_animation_names(), "canvases": canvas.size(), "even": canvas.keys()[0].y as int % 2 == 0, "empty": empty}))
	quit()
`);
    const r = spawnSync(process.env.GODOT || 'godot', ['--headless', '--path', game, '-s', 'read.gd'], { encoding: 'utf8' });
    return JSON.parse(/^READ (.*)$/m.exec(r.stdout)?.[1] ?? assert.fail(r.stdout + r.stderr));
  };
  for (const [name, more, views] of [['flat', { look: 'pixel', view: 'side', height: 48 }, ['']], ['soft', { look: 'painted', view: 'above', height: 120 }, ['_down', '_right', '_up']]]) {
    test(`${more.look}, ${more.view}: a game can show them, all on one canvas`, async () => {
      const got = await door(game, ['sprites', JSON.stringify({ file: body, name, frames: 4, moves: ['idle', 'run'], ...more })]);
      assert.equal(got.ok, true, got.text);
      assert.equal(got.pictures.length, 1);
      const read = inGame(name);
      assert.deepEqual([...read.moves].sort(), views.flatMap((v) => [`idle${v}`, `run${v}`]).sort());
      assert.deepEqual([read.canvases, read.even, read.empty], [1, true, 0]);
      const json = JSON.parse(readFileSync(join(game, 'art', `${name}.json`), 'utf8'));
      assert.equal(json.clips[`run${views[0]}`].loop.length, 4);
    });
  }
  test('a thing without moves gives one picture for each side', async () => {
    const got = await door(game, ['sprites', JSON.stringify({ file: join(studio, 'starters', 'adventure', 'art', 'barrel.glb'), name: 'barrel', view: 'iso', height: 32 })]);
    assert.equal(got.ok, true, got.text);
    const read = inGame('barrel');
    assert.deepEqual([[...read.moves].sort(), read.canvases, read.empty], [['still_down_right', 'still_up_right'], 1, 0]);
  });
  test('a game wears its own pictures: nothing of it is painted over without a word', async () => {
    writeFileSync(join(game, 'art', 'mine.png'), 'mine');
    const given = { file: join(studio, 'starters', 'adventure', 'art', 'barrel.glb'), name: 'mine', height: 32 };
    const got = await door(game, ['sprites', JSON.stringify(given)]);
    assert.equal(got.ok, false);
    assert.match(got.text, /replace=true/);
    assert.equal(readFileSync(join(game, 'art', 'mine.png'), 'utf8'), 'mine');
    assert.equal((await door(game, ['sprites', JSON.stringify({ ...given, replace: true })])).ok, true);
    assert.equal((await door(game, ['sprites', JSON.stringify(given)])).ok, true, 'its own pictures it makes anew');
  });
  test('far too much at once is refused before the work, not after ten minutes', async () => {
    const before = Date.now();
    const got = await door(game, ['sprites', JSON.stringify({ file: body, name: 'huge', view: 'eight', height: 320, frames: 24 })]);
    assert.equal(got.ok, false);
    assert.match(got.text, /too much at once/);
    assert.ok(Date.now() - before < 60_000);
  });
  test('what goes round goes round, what is done once is done once', () => {
    writeFileSync(join(game, 'words.gd'), `extends SceneTree
func _init() -> void:
	var maker: GDScript = load(OS.get_cmdline_user_args()[0])
	var said := {}
	for move: String in ["idle", "Run", "walk_fast", "wind", "Armature|Run", "stand_up", "flying_kick", "Run_Stop", "strike", "runAttack", "land"]:
		said[move] = maker._goes_round(move)
	print("READ ", JSON.stringify(said))
	quit()
`);
    const room = cache('light-sprites');      // where the tools themselves keep it: on a Linux desktop and on GitHub that is not the temporary folder
    const kit = join(room, readdirSync(room).find((d) => existsSync(join(room, d, 'ready'))));
    const r = spawnSync(process.env.GODOT || 'godot', ['--headless', '--path', kit, '-s', join(game, 'words.gd'), '--', join(studio, 'light', 'sprites.gd')], { encoding: 'utf8' });
    const said = JSON.parse(/^READ (.*)$/m.exec(r.stdout)?.[1] ?? assert.fail(r.stdout + r.stderr));
    assert.deepEqual(Object.keys(said).filter((m) => said[m]).sort(), ['Armature|Run', 'Run', 'idle', 'walk_fast', 'wind']);
  });
  for (const [kind, view] of [['blank', 'above'], ['platform', 'side']]) {
    test(`${kind}: pictures of the name hero are worn at once, and the tests stay green`, async () => {
      const own = join(work, `worn ${kind}`);
      mkdirSync(own);
      assert.equal((await door(own, ['start_game', JSON.stringify({ kind })])).ok, true);
      const got = await door(own, ['sprites', JSON.stringify({ file: body, name: 'hero', view, height: 34, frames: 4, moves: ['idle', 'run', 'jump'] })]);
      assert.equal(got.ok, true, got.text);
      const checked = await door(own, ['check_game', '{"words":"tests/"}']);
      assert.equal(checked.ok, true, bad(checked));
      const looked = await door(own, ['look']);
      assert.equal(looked.ok, true, looked.text);
      if (process.env.PICTURES) copyFileSync(looked.pictures[0], join(process.env.PICTURES, `worn-${kind}.png`));
      const none = await door(own, ['play_test']);
      assert.equal(none.ok, false);
      assert.match(none.text, /write one yourself/);
    });
  }
  test('what can not be made is said in plain words', async () => {
    for (const [given, says] of [[{ file: 'none.glb', name: 'x' }, /no 3D file/], [{ file: body, name: 'My Hero' }, /small letters/], [{ file: body, name: 'x', moves: ['fly_away'] }, /no move "fly_away".*idle/s]]) {
      const got = await door(game, ['sprites', JSON.stringify(given)]);
      assert.equal(got.ok, false);
      assert.match(got.text, says);
    }
  });
});

describe('hands of ice, water, fire, earth, wind and light', () => {
  const game = join(work, 'hands');
  /** The same call through the other door. */
  const mcp = async (given) => {
    const child = spawn(process.execPath, [join(studio, 'mcp.mjs')], { cwd: game });
    let out = '';
    const answered = new Promise((done) => child.stdout.on('data', (d) => { out += d; if (/"id":2[,}].*\n/.test(out)) done(); }));
    child.stdin.write(['{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18"}}', JSON.stringify({ jsonrpc: '2.0', id: 2, method: 'tools/call', params: { name: 'element_hands', arguments: given } })].join('\n') + '\n');
    await answered;                                            // the door goes when nobody stands before it any more, and its work with it
    child.stdin.end();
    return out.trim().split('\n').map(JSON.parse).find((m) => m.id === 2).result;
  };
  before(() => {
    mkdirSync(game);
    writeFileSync(join(game, 'project.godot'), 'config_version=5\n\n[application]\n\nconfig/name="Hands"\nconfig/features=PackedStringArray("4.7")\n');
  });
  test('the list names the six, through both doors, and needs nothing', async () => {
    const plain = await door(work, ['element_hands']);
    assert.equal(plain.ok, true, plain.text);
    const other = await mcp({ element: 'list' });
    for (const said of [plain.text, other.content[0].text]) for (const word of ['ice', 'water', 'fire', 'earth', 'wind', 'light', 'lava']) assert.match(said, new RegExp(`\\b${word}\\b`));
  });
  test('one call puts kit, sheets and a scene into a game and answers with a picture; the other door does the same', async () => {
    const got = await door(game, ['element_hands', '{"element":"ice"}']);
    assert.equal(got.ok, true, got.text);
    assert.equal(got.pictures.length, 1);
    assert.ok(statSync(got.pictures[0]).size > 40_000 && statSync(got.pictures[0]).size < 1_000_000, `${statSync(got.pictures[0]).size} bytes`);
    if (process.env.PICTURES) copyFileSync(got.pictures[0], join(process.env.PICTURES, 'hands-ice.png'));
    for (const file of ['kit/matter/mtr_hand.gd', 'kit/action/act_step.gd', 'kit/matter/sheets/ice.webp', 'element_hands.gd', 'element_hands.tscn']) assert.ok(existsSync(join(game, file)), file);
    assert.match(got.text, /MtrHand\.wear/);
    assert.match(got.text, /"points"/);                              // this game has neither a figure nor a sheet
    const first = readFileSync(join(game, 'element_hands.gd'), 'utf8');
    assert.match(first, /matter = "ice"/);
    writeFileSync(join(game, 'element_hands.gd'), `${readFileSync(join(game, 'element_hands.gd'), 'utf8')}# mine\n`);
    const again = await mcp({ element: 'fire' });
    assert.equal(again.isError ?? false, false, again.content[0].text);
    assert.match(again.content[0].text, /left as it is/);
    assert.match(readFileSync(join(game, 'element_hands.gd'), 'utf8'), /# mine/);
    assert.match(readFileSync(join(game, 'element_hands.gd'), 'utf8'), /matter = "ice"/);
    writeFileSync(join(game, 'element_hands.gd'), first);              // as the tool wrote it: then it shows the matter that is asked for
    const third = await door(game, ['element_hands', '{"element":"earth"}']);
    assert.equal(third.ok, true, third.text);
    assert.match(readFileSync(join(game, 'element_hands.gd'), 'utf8'), /matter = "earth"/);
  });
  test('a matter of its own is painted into the game and is worn', async () => {
    const got = await door(game, ['element_hands', '{"element":"lava","like":"fire","tones":["#2a0a08","#a81c10","#ff5a1e","#ffb04a","#fff0c0"]}']);
    assert.equal(got.ok, true, got.text);
    assert.equal(JSON.parse(readFileSync(join(game, 'art', 'matter', 'lava.json'), 'utf8')).like, 'fire');
    if (process.env.PICTURES) copyFileSync(got.pictures[0], join(process.env.PICTURES, 'hands-lava.png'));
  });
  test('what can not be made is said in plain words', async () => {
    for (const [given, says] of [[{ element: 'cheese' }, /none of the six.*like=/s], [{ element: 'all', seed: 3 }, /one matter at a time/], [{ element: 'mud', like: 'earth', tones: ['brown'] }, /five colours/], [{ element: 'ice', like: 'fire' }, /new name/]]) {
      const got = await door(game, ['element_hands', JSON.stringify(given)]);
      assert.equal(got.ok, false, JSON.stringify(given));
      assert.match(got.text, says);
    }
  });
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

test('the front page of the studio names its newest tools', () => {
  const page = readFileSync(join(HERE, 'AGENTS.md'), 'utf8');
  for (const word of ['game_plan', 'sprites', 'element_hands']) assert.ok(page.includes(word), word);
});

test('what is red stands first in a long answer', async () => {
  const { short } = await import('../light/tools.mjs');
  const long = [...Array.from({ length: 200 }, (_, i) => `ok    a test with a long name ${i}`), 'RED   tests/test_mine.gd (3 checks)', '       FAIL: the door stays shut', ...Array.from({ length: 200 }, (_, i) => `ok    another long test ${i}`), 'CHECK: FAIL, 1 red'].join('\n');
  assert.match(short({ text: long }).text, /^RED   tests\/test_mine\.gd.*\n.*the door stays shut/);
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

describe('the two starts stay whole when somebody changes numbers', () => {
  const change = (kind, from, to, words, more = () => {}) => async () => {
    const game = join(work, `changed ${kind} ${words.replaceAll('/', ' ')}`);
    mkdirSync(game);
    assert.equal((await door(game, ['start_game', JSON.stringify({ kind, title: 'A long name for a small game that somebody loves very much' })])).ok, true);
    const file = join(game, 'game', 'data.gd'), text = readFileSync(file, 'utf8');
    assert.ok(text.includes(from), `${from} is not in data.gd`);
    writeFileSync(file, text.replace(from, to));
    more(game);
    const got = await door(game, ['check_game', JSON.stringify({ words })]);
    assert.equal(got.ok, true, bad(got));
    assert.doesNotMatch(got.text, /NOT CHECKED: kit\/sound\/songs/);
  };
  test('platform: a slower hero', change('platform', '"run_speed": 2.4', '"run_speed": 2.0', 'tests/test_rules'));
  test('platform: a third room without lever and door', change('platform', '#.........L....D...#', '#..................#', 'tests/test_rules tests/test_play', (game) => {
    const file = join(game, 'game', 'data.gd');
    writeFileSync(file, readFileSync(file, 'utf8').replaceAll('#........###...D...#', '#........###.......#').replaceAll('#.P...^..###...D.G.#', '#.P...^..###.....G.#'));
  }));
  test('a game that makes its own song and band, as the studio says, stays green', async () => {
    const game = join(work, 'with songs');
    mkdirSync(game);
    assert.equal((await door(game, ['start_game', '{"kind":"blank","kits":["sound"]}'])).ok, true);
    const made = spawnSync(process.env.GODOT || 'godot', ['--headless', '--path', game, '-s', 'kit/sound/tools/make_sounds.gd', '--', 'fight_1', 'held_moon'], { encoding: 'utf8' });
    assert.ok(existsSync(join(game, 'kit', 'sound', 'songs', 'fight_1.wav')) && existsSync(join(game, 'kit', 'sound', 'bands', 'held_moon.res')), made.stdout + made.stderr);
    const got = await door(game, ['check_game', '{"words":"test_band test_sound"}']);
    assert.equal(got.ok, true, bad(got));
    writeFileSync(join(game, 'kit', 'sound', 'songs', 'menu.txt'), 'changed');
    assert.equal((await door(game, ['check_game', '{"words":"test_rules"}'])).ok, false, 'a changed text of the kit is still seen');
  });
  test('blank: a small board full of stones ends its check', change('blank', 'STONES: int = 9 ', 'STONES: int = 30 ', 'tests/test_rules'));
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


test('nothing was written into the studio', () => { assert.equal(snapshot(), was); });
