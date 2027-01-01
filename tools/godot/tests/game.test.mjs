// The running game, without a screen: exact steps, input, questions, and every way in which a game can end.
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { connect } from 'node:net';
import { join } from 'node:path';
import test, { after, before } from 'node:test';
import { app, cli, put, running, until } from './helper.mjs';
import { project, toy } from './toy.mjs';
import { mark } from '../lib/files.mjs';

let root, a;
const files = (at) => readdirSync(at, { recursive: true }).filter((f) => !f.startsWith('.godot') && statSync(join(at, f)).isFile()).sort().map((f) => `${f} ${mark(readFileSync(join(at, f)))}`);
const game = (op, args = {}) => a.call('game', { op, project: root, ...args });
const start = async (args = {}) => { const s = await game('start', { pictures: 'none', ...args }); assert.equal(s.red, false, s.text); return s; };
const good = async (op, args) => { const s = await game(op, args); assert.equal(s.red, false, s.text); return s.text; };
before(async () => {
  root = await toy();
  a = await app('old');
});
after(() => a.end());

test('the same inputs give the same places, to the last digit; another seed does not', async () => {
  const walk = async (seed) => {
    await start({ seed });
    await good('step', { n: 7 });
    await good('input', { do: ['hold go_right for 40', 'tap jump at 11'] });
    return (await good('step', { n: 25, show: ['hero.position', 'hero.velocity'] })).split('\n').slice(0, 2).join(' ');
  };
  const one = await walk(1);
  assert.match(one, /hero\.position = Vector2\(\d+\.\d{3,}, \d+/);
  assert.equal(await walk(1), one);
  assert.notEqual(await walk(2), one);
});

test('the game waits: no step passes and no core is used', async () => {
  await start();
  const pid = Number(await good('eval', { code: 'OS.get_process_id()' }).then((t) => t.split('\n')[0]));
  const used = () => { const f = readFileSync(`/proc/${pid}/stat`, 'utf8').split(') ')[1].split(' '); return Number(f[11]) + Number(f[12]); };
  const before_ = process.platform === 'linux' ? used() : 0;
  await new Promise((r) => setTimeout(r, 1500));
  if (process.platform === 'linux') assert.ok(used() - before_ <= 3, `${used() - before_} hundredths of a second in 1.5 s`);
  assert.match(await good('eval', { code: '1' }), /\[step 1;/);
});

test('a key that is still held is let go before it is pressed anew, or the answer says that it was no new press', async () => {
  await start();
  await good('step', { n: 1, do: ['hold jump for 40'] });
  const again = await good('step', { n: 8, do: ['hold jump at 3 for 20'], show: ['hero.seen.filter(func(s): return s[0] == "Space")', 'Input.is_action_pressed("jump")', 'hero.seen.size()'] });
  assert.match(again, /pressed\("jump"\) = true[\s\S]*held: jump \(15 more\)/);
  assert.doesNotMatch(again, /still down/);
  assert.match(await good('step', { n: 2, do: ['tap jump'] }), /jump was still down[\s\S]*at 1/);
  assert.match(await good('step', { n: 30, show: ['Input.is_action_pressed("jump")'] }), /= false/, 'the old end does not come twice');
});

test('is_action_just_pressed, _process and _input see a key in the named step, once', async () => {
  await start();                                                       // the first step is over
  await good('step', { n: 20, do: ['tap jump at 17'], show: ['hero.seen'] }).then((t) => assert.match(t, /seen = \[\["InputEventKey", "Space"\], \["jump", 19\], \["jump in _process", 19\]\]/));
  assert.match(await good('step', { do: ['press a'], show: ['Input.is_key_pressed(KEY_A)'] }), /= true[\s\S]*held: a\]/);
  assert.match(await good('input', { do: ['release all'], show: ['Input.is_key_pressed(KEY_A)'] }), /= false\n\[[^\]]*main\.tscn\]/);
  assert.match(await good('step', { n: 5, do: ['hold go_right for 20'] }), /held: go_right \(15 more\)/);
  await good('step', { do: ['stick left -0.5 0.25 for 4'] });
  assert.match(await good('eval', { code: 'Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") if false else [Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)]' }), /\[-0\.5, 0\.25\]/);
  assert.match(await good('state'), /Picture 1280 x 720[\s\S]*Actions: go_left \(left\), go_right \(right\), jump \(space\)\n\d+ nodes; groups: people 1, foes 2\nBeside the scene: Save\n> up/);
  const no = await game('input', { do: ['tap jmp'] });
  assert.ok(no.red);
  assert.match(no.text, /Did you mean "jump"/);
});

test('until stops in the first true step, and is red when it never comes', async () => {
  await start();
  assert.match(await good('until', { code: '$hero.position.x > 90', do: ['hold go_right'], show: ['hero.position.x'] }), /^True after 1\d steps\.\nhero\.position\.x = 9[0-2]\./);
  await good('step', { n: 60 });
  assert.match(await good('until', { code: '$hero.is_on_floor()' }), /^True after 0 steps/);
  assert.match(await good('until', { code: '$hero.is_on_floor()', do: ['tap jump at 3'] }), /^True after (3|4)\d steps/, 'with moves it must become true anew');
  assert.match(await good('until', { code: '$hero.hp == 10', do: ['tap jump at 3'] }), /^True all the time, 13 steps\./);
  const no = await game('until', { code: '$hero.hp > 50', n: 30 });
  assert.ok(no.red);
  assert.match(no.text, /Not true in 30 steps/);
  const broken = await game('until', { code: '$hero.wings', n: 30 });
  assert.match(broken.text, /The code broke[\s\S]*your code:1  .*wings/);
});

test('nodes are found as a reader calls them; get, set, call, eval, tree', async () => {
  await start();
  assert.match(await good('tree', { depth: 1 }), /^Main {2}main\.gd, Node2D {2}at Vector2\(0, 0\)\n {2}Hero {2}ToyHero, CharacterBody2D .*\[people\]/);
  assert.match(await good('tree', { match: 'foes' }), /^foe#1 .*at Vector2\(200, 90\).*\nfoe#2 .*at Vector2\(230, 90\)/);
  assert.match(await good('get', { what: ['toyhero'] }), /Hero {2}ToyHero.*hero\.gd[\s\S]*hp = 10\n[\s\S]*and _own/);
  assert.match(await good('get', { what: ['hero.bag.coins', 'hero.bag.keys.1', 'Save.wish', 'foe#2.position.x', '$hero.hp * 2'] }), /coins = 3\n.*keys\.1 = 2\n.*wish = ""\n.* = 230\.0\n.* = 20/);
  assert.match((await game('get', { what: ['foe.hp'] })).text, /fits 2 nodes: foe#1, foe#2/);
  assert.match((await game('get', { what: ['hero.velocty'] })).text, /has no "velocty".*velocity/);
  assert.match((await game('get', { what: ['heroo'] })).text, /Did you mean "Hero"/);
  assert.match(await good('set', { name: 'hero.position.x', value: 33 }), /60\.\d+ -> 33\.0/);
  assert.match(await good('set', { name: 'hero.position', value: [44, 50] }), /-> Vector2\(44, 50\)/);
  assert.match(await good('set', { name: 'hero.bag.keys.0', value: 9 }), /1 -> 9/);
  assert.match(await good('set', { name: 'hero.modulate', value: '#ff0000' }), /-> Color\(1, 0, 0, 1\)/);
  assert.match((await game('set', { name: 'hero.hp', value: 'many' })).text, /does not fit/);
  assert.match(await good('call', { name: 'hero.take_hit', with: [3] }), /^7\n/);
  assert.match(await good('call', { name: 'hero.take_hit', with: [1, '$foe#2'] }), /^-1\n/);
  assert.match((await game('call', { name: 'hero.take_hit' })).text, /takes \(damage: int, from: Object\), not 0/);
  assert.match((await game('call', { name: 'hero.tke' })).text, /It has: take_hit/);
  assert.match(await good('eval', { code: 'var n = 0\nfor f in tree.get_nodes_in_group("foes"):\n    n += f.hp\nn' }), /^8\n/);
  assert.match(await good('get', { what: ['hero.position.x > 20 and Hero.hp == 6', 'hero.bag["hero"] if false else "hero"'] }), /= true\n.*= "hero"/, 'the $ may be forgotten');
  assert.match((await game('eval', { code: 'var n = 0\nn +' })).text, /line 2: /);
  await good('eval', { code: '$foe#1.free()' });
  assert.match(await good('get', { what: ['foe#2.position.x'] }), /= 230\.0/, 'a number stays with its node');
  assert.match((await game('get', { what: ['foe#1'] })).text, /foe#1 is gone\. There is: foe#2/);
});

test('an error is told once with file, line and the way there, and is red', async () => {
  await start();
  const bad = await game('call', { name: 'hero.bad' });
  assert.ok(bad.red);
  assert.match(bad.text, /1 new error.*hero\.gd:\d+ {2}Cannot call method 'get_parent' on a null value/);
  await good('set', { name: 'Save.wish', value: 'errors' });
  const lamp = await game('step', { n: 50 });
  assert.ok(lamp.red);
  assert.match(lamp.text, /1 new error\. The first: main\.gd:\d+ {2}the lamp is out {2}\(50 times/);
  assert.match(await good('step', { n: 10 }), /told before came 10 times again/);
  const all = await game('errors');
  assert.match(all.text, /hero\.gd:\d+ .*\n {4}hero\.gd:\d+ in deeper\n {4}hero\.gd:\d+ in bad\n[\s\S]*the lamp is out {2}\(60 times[\s\S]*Printed:\n[\s\S]*up/);
  assert.equal((all.text.match(/the lamp/g) ?? []).length, 1, all.text);
  assert.doesNotMatch(all.text, /bridge/);
  await good('set', { name: 'Save.wish', value: '' });
  assert.match(await good('errors'), /^No errors/);
});

test('very many errors: the count is true, the first ones are kept, and from= reads on in the same list', async () => {
  await start();
  await good('errors');
  const many = await game('eval', { code: 'push_warning("a draft")\nfor i in 455:\n    push_error("lamp %d" % (i if i < 450 else 3))\n    print("line %d" % i)' });
  assert.match(many.text, /451 new errors/);
  const first = (await game('errors')).text;
  assert.match(first, /^200 errors and 1 warning since last asked; 250 others came after them and were not kept:\n/);
  assert.match(first, /lamp 3 {2}\(6 times/);
  const from = Number(/The rest: from=(\d+)/.exec(first)?.[1]);
  assert.ok(from > 10, first.slice(-200));
  const second = await game('errors', { from });
  const last = Number(first.match(/lamp (\d+)/g).at(-1).slice(5));
  assert.equal(Number(/lamp (\d+)/.exec(second.text)[1]), last + 1, 'it goes on where the first part ended');
  assert.ok(second.red);
  let all = second.text;
  for (let next; (next = /The rest: from=(\d+)/.exec(all.slice(-60)));) all += `\n${(await game('errors', { from: Number(next[1]) })).text}`;
  assert.match(all, /lamp 199 [\s\S]*Printed, the last 40 of 45\d lines:\n[\s\S]*line 454/);
  assert.doesNotMatch(all, /lamp 200 /);
  assert.match(await good('errors'), /^No errors since last asked/);
});

test('a game that quits, crashes, hangs or changes its scene says so in plain words', async () => {
  for (const [wish, words] of [['quit', /quit by itself in step 2\./], ['quit 3', /quit by itself in step 2, with exit code 3/], ['crash', /crashed in step 2 [\s\S]*main\.gd:\d+/], ['loop', /hung in step 2: no sign of life for 2 s/]]) {
    await start({ patience: 2 });
    await good('set', { name: 'Save.wish', value: wish });
    const end = await game('step', { n: 30 });
    assert.ok(end.red);
    assert.match(end.text, words, wish);
    assert.match((await game('step')).text, /No game is running/);
  }
  await start();
  await good('set', { name: 'Save.wish', value: 'other' });
  assert.match(await good('step', { n: 3 }), /The scene changed: main\.tscn -> other\.tscn/);
  await good('set', { name: 'Save.wish', value: '' });
  assert.match(await good('scene', { scene: 'main.tscn' }), /other\.tscn -> main\.tscn/);
  assert.match((await game('scene', { scene: 'none.tscn' })).text, /no .*none\.tscn/);
  assert.ok(await until(() => running(`--path ${root} -s`).length === 1), 'of this project only the last one is left');
});

test('an endless loop is told with its line; when Godot could not say it, the same again hangs in the same step', async () => {
  let text = '';
  for (let i = 0; i < 3 && !/main\.gd:15 in _physics_process/.test(text); i++) {           // one time in ten Godot's report stands still
    if (text) assert.match(text, /Start again with the same seed/);
    await start({ patience: 2 });
    await good('set', { name: 'Save.wish', value: 'loop' });
    text = (await game('step', { n: 30 })).text;
    assert.match(text, /hung in step 2/);
  }
  assert.match(text, /main\.gd:15 in _physics_process/);
});

test('watched it runs by itself, and the hands still work', async () => {
  await start({ watch: true });
  const at = async () => Number(/\[step (\d+)/.exec(await good('state'))[1]);
  const one = await at();
  await new Promise((r) => setTimeout(r, 500));
  const two = await at();
  assert.ok(two - one >= 15 && two - one <= 45, `${two - one} steps in half a second`);
  assert.match(await good('step', { n: 20, do: ['hold go_right for 20'], show: ['hero.position.x > 80'] }), /= true/);
});

test('a paused tree still walks, and the answer says that it is paused', async () => {
  await start();
  await good('eval', { code: 'tree.paused = true' });
  assert.match(await good('step', { n: 9, do: ['hold go_right for 9'], show: ['hero.position.x'] }), /= 60\.0[\s\S]*step 10, 9 steps later.*paused/);
});

test('a recording comes to the same places; a changed game does not', async () => {
  await start();
  await good('step', { n: 20, do: ['hold go_right for 15', 'tap jump at 4'] });
  await good('set', { name: 'hero.hp', value: 3 });
  await good('until', { code: '$hero.position.x < 70', do: ['hold go_left'] });
  await good('record', { file: 'played/a.json' });
  assert.match(await good('replay', { file: 'played/a.json', pictures: 'none' }), /^The same: after each of 3 orders/);
  assert.match(await good('get', { what: ['hero.hp'] }), /= 3/);
  put(join(root, 'played/a.json'), readFileSync(join(root, 'played/a.json'), 'utf8').replace('"len":15', '"len":14'));
  const other = await game('replay', { file: 'played/a.json', pictures: 'none' });
  assert.ok(other.red);
  assert.match(other.text, /another way: after order 1 of 3/);
  assert.match((await game('record', { file: '../a.json' })).text, /not inside the project/);
});

test('a scene that does not load, a missing one, a game without a main scene', async () => {
  const other = await toy({ 'broken.tscn': '[gd_scene format=3]\n\n[node name="A" type="Node2D"]\nscript = ExtResource("9")\n', 'project.godot': project().replace(/run\/main_scene.*\n/, '') });
  const at = (scene) => a.call('game', { op: 'start', project: other, pictures: 'none', ...(scene ? { scene } : {}) });
  assert.match((await at('')).text, /no main scene/);
  assert.match((await at('gone.tscn')).text, /no .*gone\.tscn/);
  const broken = await at('broken.tscn');
  assert.ok(broken.red);
  assert.match(broken.text, /broken\.tscn/);
  await a.call('game', { op: 'stop', project: other });
});

test('nothing is written into the project, and the saves of the person stay as they are', async () => {
  const clean = await toy();
  const before_ = files(clean);
  const play = (op, args) => a.call('game', { op, project: clean, ...args });
  await play('start', { pictures: 'none' });
  const user = (await play('eval', { code: 'FileAccess.open("user://save.txt", FileAccess.WRITE).store_string("x")\nOS.get_user_data_dir()' })).text;
  assert.match(user, /cache.saves/, user);
  const there = async () => (await play('eval', { code: 'FileAccess.file_exists("user://save.txt")' })).text.split('\n')[0];
  await play('start', { pictures: 'none', saves: 'keep' });
  assert.equal(await there(), 'true');
  await play('start', { pictures: 'none' });
  assert.equal(await there(), 'false');
  await play('stop');
  assert.deepEqual(files(clean), before_);
});

test('two apps on one project: neither empties the saves of the other, and keep finds the own ones again', async (t) => {
  const mine = await toy();
  const have = 'FileAccess.file_exists("user://save.txt")', write = 'FileAccess.open("user://save.txt", FileAccess.WRITE).store_string("x")';
  const open = async () => { const one = await app('new'); t.after(() => one.end()); return { one, play: async (op, args) => (await one.call('game', { op, project: mine, ...args })).text.split('\n') }; };
  const [b, c] = [await open(), await open()];
  await b.play('start', { pictures: 'none' });
  await b.play('eval', { code: write });
  await c.play('start', { pictures: 'none' });
  assert.equal((await c.play('eval', { code: have }))[0], 'false');
  assert.equal((await b.play('eval', { code: have }))[0], 'true', 'the other start left it alone');
  await b.play('stop');
  await c.play('start', { pictures: 'none' });
  await b.play('start', { pictures: 'none', saves: 'keep' });
  assert.equal((await b.play('eval', { code: have }))[0], 'true', 'also while no game of the first one ran');
  assert.match((await c.play('start', { pictures: 'none', saves: 'keep' }))[0], /another app .*its own user:\/\//i);
  b.one.child.kill('SIGKILL');
  await b.one.ended;
  const d = await open();
  await d.play('start', { pictures: 'none', saves: 'keep' });
  assert.equal((await d.play('eval', { code: have }))[0], 'true', 'an app that was started again finds them, however the old one ended');
});

test('strict warnings of a project do not stop the bridge', async () => {
  const all = ['untyped_declaration', 'unsafe_method_access', 'unsafe_property_access', 'unsafe_call_argument', 'unsafe_cast', 'inferred_declaration', 'return_value_discarded', 'integer_division', 'narrowing_conversion', 'unused_parameter', 'shadowed_variable_base_class', 'shadowed_variable', 'shadowed_global_identifier', 'missing_await', 'redundant_await', 'static_called_on_instance', 'unused_private_class_variable', 'unused_signal', 'confusable_local_declaration', 'confusable_local_usage', 'enum_variable_without_default'];
  const strict = await toy({ 'project.godot': project(`\n[debug]\n\n${all.map((w) => `gdscript/warnings/${w}=2`).join('\n')}\n`), 'main.gd': 'extends Node2D\n', 'save.gd': 'extends Node\n', 'hero.gd': 'extends CharacterBody2D\n', 'foe.gd': 'extends Node2D\n' });
  const s = await a.call('game', { op: 'start', project: strict, pictures: 'none' });
  assert.equal(s.red, false, s.text);
  assert.match((await a.call('game', { op: 'eval', project: strict, code: 'var x = 3\nx / 2' })).text, /^1\n/);
  await a.call('game', { op: 'stop', project: strict });
});

test('the shell holds the game between two commands; a call that is stopped leaves it standing', async () => {
  const mine = await toy();
  const sh = (...words) => cli(['game', ...words], { cwd: mine });
  assert.equal(sh('start', 'pictures=none').code, 0);
  assert.match(sh('step', '30', 'hold go_right for 10, tap jump at 17', 'show=hero.seen').text, /\["jump", 19\][\s\S]*step 31, 30 steps later/);
  await a.call('game', { op: 'start', project: mine, pictures: 'none' });
  assert.equal(running(`--path ${mine} -s`).length, 2, 'one for the shell, one for the app');
  const long = a.send('tools/call', { name: 'game', arguments: { op: 'step', n: 36000, project: mine } }, 'long');
  await new Promise((r) => setTimeout(r, 1000));
  a.tell('notifications/cancelled', { requestId: 'long' });
  const at = Number(/\[step (\d+)/.exec((await a.call('game', { op: 'get', what: ['hero.hp'], project: mine })).text)[1]);
  assert.ok(at > 1 && at < 36001, `${at}`);
  void long;
  assert.match(sh('step').text, /\[step 32, 1 step later/, 'the game of the shell is another one');
  assert.match(sh('stop').text, /was stopped/);
  assert.equal(sh('step').code, 1);
  await a.call('game', { op: 'stop', project: mine });
});

test('a caller without the word is thrown out, and the word is not in the game', async () => {
  const { Live } = await import('../lib/live.mjs');
  const ctx = { project: await toy(), door: 'test', signal: undefined };
  let first;
  const knock = (port, word) => new Promise((done) => { const s = connect(port, '127.0.0.1', () => s.write(`{"hello":"${word}"}\n`)); s.on('close', () => done('closed')); s.on('error', () => {}); setTimeout(() => { done('still open'); s.destroy(); }, 4000).unref(); });
  const opening = Live.open(ctx, { scene: 'res://main.tscn', seed: 1, pictures: 'none', window: [960, 600], patience: 20, args: ['--a=b'], onPort: (port) => { first = Promise.all([knock(port, 'no'), knock(port, 'a'.repeat(48)), knock(port, 'é'.repeat(48))]); } });
  const live = await opening;
  assert.deepEqual(await first, ['closed', 'closed', 'closed'], 'also a word as long in letters but not in bytes');
  assert.equal((await live.ask({ op: 'eval', code: '[OS.get_environment("STUDIO_GAME"), OS.get_cmdline_user_args()]' })).text, '["", ["--a=b"]]');
  await live.stop();
  assert.match(live.over, /was stopped/);
});

test('when the server is killed hard, a waiting game and one in an endless loop both end', async () => {
  for (const wish of ['', 'loop']) {
    const mine = await toy();
    const b = await app('new');
    await b.call('game', { op: 'start', project: mine, pictures: 'none', patience: 60 });
    await b.call('game', { op: 'set', project: mine, name: 'Save.wish', value: wish });
    if (wish) b.send('tools/call', { name: 'game', arguments: { op: 'step', project: mine } });
    await new Promise((r) => setTimeout(r, 300));
    assert.equal(running(mine).length, 1);
    b.child.kill('SIGKILL');
    assert.ok(await until(() => running(mine).length === 0, 6000), `the game with "${wish}" is gone`);
  }
});
