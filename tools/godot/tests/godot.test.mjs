// Running Godot: the limits, the whole tree, the queue, jobs and the import.
import assert from 'node:assert/strict';
import { existsSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { HERE, PROJECT, folder, put, running, until } from './helper.mjs';
import { command, godot, imported, job, quietly } from '../lib/godot.mjs';
import { killTree, run, start } from '../lib/run.mjs';

const node = process.execPath;
// A program with a child that has left its group, as Godot's own children do.
const TREE = (word) => `const {spawn}=require('child_process'); spawn(process.execPath,['-e','setInterval(()=>{},1000)//${word}'],{detached:true,stdio:'ignore'}); setInterval(()=>{},1000)//${word}`;

test('what a program says and its code come back', async () => {
  const r = await run(node, ['-e', 'console.log("a b"); console.error("c"); process.exit(3)']);
  assert.deepEqual([r.code, r.out, r.err, r.late], [3, 'a b\n', 'c\n', false]);
  await assert.rejects(run('/no/such/program', []), /Can not start/);
});

test('nothing of an argument is read by a shell', async () => {
  const word = '$(echo no) `x` "q" ; & | %PATH% *';
  assert.equal((await run(node, ['-e', 'process.stdout.write(process.argv[1])', word])).out, word);
});

test('a program that hangs is stopped with all its children', async () => {
  const r = await run(node, ['-e', TREE(`tree-late-${process.pid}`)], { limit: 600 });
  assert.equal(r.late, true);
  assert.ok(await until(() => running(`tree-late-${process.pid}`).length === 0, 2000), 'none is left');
});

test('stopping the work ends the program, and a waiting one never starts', async () => {
  const stop = new AbortController();
  const all = Promise.allSettled([1, 2, 3].map(() => run(node, ['-e', TREE(`tree-stop-${process.pid}`)], { signal: stop.signal })));
  assert.ok(await until(() => running(`tree-stop-${process.pid}`).length >= 4), 'two run, with a child each');
  assert.equal(running(`tree-stop-${process.pid}`).length, 4, 'the third one waits');
  stop.abort(new Error('enough'));
  assert.deepEqual((await all).map((r) => r.reason?.message), ['enough', 'enough', 'enough']);
  assert.ok(await until(() => running(`tree-stop-${process.pid}`).length === 0, 2000));
  assert.equal((await run(node, ['-e', ''])).code, 0, 'the queue still works');
});

test('one that stays is ended as a tree', async () => {
  const child = start(node, ['-e', TREE(`tree-stay-${process.pid}`)]);
  assert.ok(await until(() => running(`tree-stay-${process.pid}`).length === 2));
  killTree(child.pid);
  assert.ok(await until(() => running(`tree-stay-${process.pid}`).length === 0, 2000));
});

test('a job gets data as JSON and gives a value back, without the code of the game', async () => {
  const root = folder({
    'echo.gd': `extends "${new URL('../gd/job.gd', import.meta.url).pathname}"\nfunc work(d: Dictionary) -> Variant:\n\tif d.has("why"):\n\t\treturn no(d.why)\n\tif d.has("fall"):\n\t\tvar x: Variant = null\n\t\tx.fall()\n\tprint("noise")\n\tawait process_frame\n\treturn {"got": d.text, "name": ProjectSettings.get_setting("application/config/name")}\n`,
    'project.godot': `${PROJECT}\n[autoload]\n\nLoud="*res://loud.gd"\n`, 'loud.gd': 'extends Node\nfunc _ready() -> void:\n\tpush_error("autoload ran")\n',
  });
  const script = join(root, 'echo.gd');
  const { value, errors } = await job(script, { text: 'Grüße "§"\n' });
  assert.deepEqual([value.got, value.name, errors], ['Grüße "§"\n', '', []]);
  const inside = await job(script, { text: 'x' }, { project: root });
  assert.deepEqual([inside.value.name, inside.errors[0].text, inside.errors[0].file], ['Try', 'autoload ran', 'res://loud.gd']);
  await assert.rejects(job(script, { why: 'not today' }), /not today/);
  await assert.rejects(job(script, { fall: 1 }), /Nonexistent function 'fall'/, 'a job that broke is never a good one');
  await assert.rejects(job(script, { fall: 1 }, { project: root }), /Nonexistent function 'fall'/, 'nor in a game, where these tools lie inside of the project');
});

test('a job runs in a game with strict rules, and a file of the same name in the folder is not it', async (t) => {
  const strict = `${PROJECT}\n[debug]\n\n${['untyped_declaration', 'inferred_declaration', 'unsafe_method_access', 'unsafe_call_argument'].map((w) => `gdscript/warnings/${w}=2`).join('\n')}\n`;
  const root = folder({
    'project.godot': strict, 'loose.gd': 'extends Node\nvar a = 1\n', 'settings.gd': 'extends SceneTree\nfunc _initialize() -> void:\n\tFileAccess.open("res://ran.txt", FileAccess.WRITE).store_string("x")\n\tquit()\n',
    'job/loose_job.gd': `extends "${HERE.replaceAll('\\', '/')}/gd/inside.gd"\nfunc work(data):\n\tvar loose = load("res://loose.gd")\n\treturn [data.a, loose == null or not loose.can_instantiate(), ears.take()]\n`,
  });
  const { value } = await job(join(root, 'job/loose_job.gd'), { a: 5 }, { project: root });
  assert.deepEqual(value.slice(0, 2), [5, true], 'the rules still count for the code of the game');
  assert.match(value[2].join(), /has no static type|untyped/i);
  const before = process.cwd();
  t.after(() => process.chdir(before));
  process.chdir(root);
  assert.match(JSON.stringify((await job('settings.gd', { do: 'read', file: join(root, 'project.godot'), names: ['application/config/name'] })).value), /application\/config\/name/);
  assert.ok(!existsSync(join(root, 'ran.txt')));
});

test('a job tells apart what went wrong before it began: the autoloads are loaded first', async () => {
  const root = folder({
    'job/say.gd': `extends "${new URL('../gd/job.gd', import.meta.url).pathname}"\nfunc work(_d: Dictionary) -> Variant:\n\tpush_error("from the job")\n\treturn 1\n`,
    'project.godot': `${PROJECT}\n[autoload]\n\nTorn="*res://torn.gd"\n`, 'torn.gd': 'extends Node\n\nvar x =\n',
  });
  const { errors, early } = await job(join(root, 'job/say.gd'), {}, { project: root });
  assert.ok(early.some((e) => e.file === 'res://torn.gd' && e.line === 3 && e.text.startsWith('Parse Error: ')), JSON.stringify(early));
  assert.ok(errors.some((e) => e.text === 'from the job') && !early.some((e) => e.text === 'from the job'));
  assert.deepEqual((await job(join(root, 'job/say.gd'), {})).early, []);
});

test('the import runs once, and again only for something new', async () => {
  const root = folder({ 'project.godot': PROJECT, 'low.gd': 'class_name Low\nextends RefCounted\nvar n: int = 7\n', 'top.gd': 'extends SceneTree\nfunc _initialize() -> void:\n\tprint("n is ", Low.new().n)\n\tquit()\n' });
  assert.deepEqual(await imported(root), [], 'the first time, without errors');
  assert.equal(await imported(root), null, 'nothing new');
  assert.match((await godot(['-s', 'top.gd'], { project: root })).out, /n is 7/);
  put(join(root, 'low.gd'), 'class_name Low\nextends RefCounted\nvar n: int = 8\n');
  assert.equal(await imported(root), null, 'a changed line needs no import');
  put(join(root, 'played.json'), '{}');
  assert.equal(await imported(root), null, 'nor does plain data');
  put(join(root, 'new.gd'), 'class_name Fresh\nextends RefCounted\n');
  assert.notEqual(await imported(root), null, 'a new class does');
  const scene = (name) => put(join(root, name), '[gd_scene format=3]\n\n[node name="A" type="Node"]\n');
  quietly(root, () => scene('ours.tscn'));
  assert.equal(await imported(root), null, 'a scene that we wrote ourselves needs none');
  scene('theirs.tscn');
  quietly(root, () => scene('more.tscn'));
  assert.notEqual(await imported(root), null, 'but it does not hide what others wrote');
});

test('with pictures it takes a driver that works without a screen', () => {
  const { file, args } = command(['x'], { screen: true });
  assert.ok(args.includes('opengl3') && args.includes('Dummy') && !args.includes('--headless'));
  if (process.platform === 'linux' && !process.env.DISPLAY && !process.env.WAYLAND_DISPLAY) assert.match(file, /xvfb-run$/);
  assert.ok(command(['x']).args.includes('--headless'));
});
