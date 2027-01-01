// script rename: first only a look, then everywhere, and Godot itself finds it right; or nothing at all.
import assert from 'node:assert/strict';
import { join } from 'node:path';
import test from 'node:test';
import { cli, folder, put, read, withManual } from './helper.mjs';
import { files } from './speeds.mjs';
import { call } from '../lib/call.mjs';
import { load } from '../lib/registry.mjs';

const tools = await load();
await withManual();
const make = (more) => folder({ ...files, ...more });
const ask = (project, op, args) => call(tools, 'script', { op, ...args }, { cwd: project });
const good = async (...all) => { const r = await ask(...all); assert.equal(r.code, 0, r.text); return r.text; };
const no = async (code, says, ...all) => { const r = await ask(...all); assert.equal(r.code, code, r.text); assert.match(r.text, says); };

test('rename: first only a look, then all of it, and the other speed stays', async () => {
  const project = make(), before = read(project, 'game/hero.gd');
  await no(2, /Which one\?[\s\S]*game\/hero\.gd:6[\s\S]*game\/foe\.gd:4/, project, 'rename', { name: 'speed', to: 'rate' });
  const look = await good(project, 'rename', { name: 'speed', to: 'rate', of: 'Hero' });
  assert.match(look, /Would become rate: 15 places in 4 files\. Nothing is written/);
  assert.match(look, /not changed\. Take one in: also=\["game\/room\.gd:12"\]/);
  assert.equal(read(project, 'game/hero.gd'), before);
  const done = await good(project, 'rename', { name: 'speed', to: 'rate', of: 'Hero', also: ['game/room.gd:12', 'game/hero.gd:29'], write: true });
  assert.match(done, /is rate now: 17 places in [\s\S]*no errors/);
  assert.match(read(project, 'game/hero.gd'), /hit\(speed: float\)[\s\S]*@export var rate: float = 3\.0 {6}# speed in px[\s\S]*dir \* rate\n\trate = move_toward\(rate, 0\.0, 1\.0\)\n\tprint\("speed is", rate\)\n\tvar speed_up := rate \* 2[\s\S]*f\.speed = rate[\s\S]*"rate", 3, 1/);
  assert.match(read(project, 'game/room.tscn'), /\nrate = 9\.0\n\n\[node name="speed"/);
  assert.equal(read(project, 'game/foe.gd'), files['game/foe.gd']);
  assert.equal((await ask(project, 'check', {})).code, 0);
});

test('rename a function in a whole family, a signal with its scene, a class, an enum value, a local name', async () => {
  const project = make();
  await good(project, 'rename', { name: 'run', to: 'walk', of: 'BigHero', write: true });
  assert.match(read(project, 'game/big_hero.gd'), /func walk\(/);
  assert.match(read(project, 'game/hero.gd'), /func walk\([\s\S]*f\.run\(1\.0\)[\s\S]*call\("run"/);
  assert.match(read(project, 'game/room.gd'), /Hero\.new\(\)\.walk\(1\)/);
  await good(project, 'rename', { name: 'hit', to: 'struck', write: true });
  await good(project, 'rename', { name: '_on_hit', to: '_on_struck', write: true });
  assert.match(read(project, 'game/room.tscn'), /signal="struck" from="Hero" to="Hero" method="_on_struck"/);
  await good(project, 'rename', { name: 'Hero', to: 'Knight', write: true });
  assert.match(read(project, 'game/room.gd'), /Knight\.new\(\)[\s\S]*\$Hero as Knight\)[\s\S]*var who = \$Hero/);
  assert.match(read(project, 'game/state.gd'), /var hero: Knight/);
  await good(project, 'rename', { name: 'RUN', to: 'GO', write: true });
  assert.match(read(project, 'game/hero.gd'), /enum Mode \{IDLE, GO\}[\s\S]*mode = Mode\.GO/);
  await good(project, 'rename', { name: 'h', to: 'one', of: 'game/room.gd', write: true });
  assert.match(read(project, 'game/room.gd'), /var one := Knight\.new\(\)\n\tone\.speed = 2/);
  assert.equal((await ask(project, 'check', {})).code, 0);
});

test('what would break something is refused, and nothing is written', async () => {
  const project = make({ 'studio.json': '{"kits": {"k": {}}}', 'kit/k/k.gd': 'class_name Kay\nextends Node\n\nvar grip := 1\n' });
  const from = (args) => ({ of: 'Hero', name: 'speed', to: 'rate', write: true, ...args });
  await no(1, /has mode already/, project, 'rename', from({ to: 'mode' }));
  await no(1, /Node2D has position already/, project, 'rename', from({ to: 'position' }));
  await no(1, /big_hero\.gd:9: the function has a local name pace/, project, 'rename', from({ to: 'pace' }));
  await no(1, /enum has IDLE already/, project, 'rename', from({ name: 'RUN', to: 'IDLE' }));
  await no(1, /word of GDScript/, project, 'rename', from({ to: 'func' }));
  await no(1, /can not be a name/, project, 'rename', from({ to: 'two words' }));
  await no(1, /class Foe already/, project, 'rename', from({ name: 'Hero', of: undefined, to: 'Foe' }));
  await no(1, /Godot has a class Sprite2D/, project, 'rename', from({ name: 'Hero', of: undefined, to: 'Sprite2D' }));
  await no(1, /there for Godot \(Node\._process\)/, project, 'rename', from({ name: '_process' }));
  await no(1, /belongs to Godot/, project, 'rename', from({ name: 'position', of: undefined }));
  await no(1, /is an autoload/, project, 'rename', from({ name: 'Game', of: undefined }));
  await no(1, /is in a kit/, project, 'rename', from({ name: 'grip', of: 'Kay' }));
  await no(2, /none of the open places/, project, 'rename', from({ also: ['game/hero.gd:1'] }));
  for (const file of Object.keys(files)) assert.equal(read(project, file), files[file], file);
});

test('a place that was missed is found by Godot, and everything is put back', async () => {
  const project = make({ 'game/user.gd': 'extends Node\n\n\nfunc _ready() -> void:\n\tvar all := get_children()\n\tvar one: Hero = all[0]\n\tone.grow(1)\n', 'game/grow.gd': 'extends Node\n\n\nfunc _ready() -> void:\n\tvar any = _get_it()\n\tany.grow(1)\n\n\nfunc _get_it() -> Node:\n\treturn null\n' });
  put(join(project, 'game', 'hero.gd'), files['game/hero.gd'].replace('func _process', 'func grow(_by: int) -> void:\n\tpass\n\n\nfunc _process'));
  const before = read(project, 'game/hero.gd');
  await no(1, /Nothing was changed: with the new name Godot finds 1 new error[\s\S]*game\/grow\.gd:6 {2}Node has no method "grow"/, project, 'rename', { name: 'grow', to: 'swell', write: true });
  assert.equal(read(project, 'game/hero.gd'), before);
  assert.match(read(project, 'game/user.gd'), /one\.grow\(1\)/);
  put(join(project, 'game', 'old.gd'), 'extends Node\n\n\nfunc _ready() -> void:\n\tnot_there()\n');
  const typed = cli(['script', 'rename', 'grow', 'swell', '--json', '{"also": ["all"], "write": true}'], { cwd: project });
  assert.equal(typed.code, 0, typed.text + typed.err);
  assert.match(typed.text, /the 1 error from before is still there/);
  assert.match(read(project, 'game/grow.gd'), /any\.swell\(1\)/);
  // An autoload that is broken from before: Godot has read it before we ask, and says so only once.
  put(join(project, 'game', 'early.gd'), 'extends Node\n\n\nfunc _ready() -> void:\n\tnot_there_either()\n');
  put(join(project, 'project.godot'), read(project, 'project.godot').replace('[autoload]\n', '[autoload]\n\nEarly="*res://game/early.gd"'));
  assert.match(await good(project, 'rename', { name: 'swell', to: 'rise', also: ['all'], write: true }), /the 2 errors from before are still there/);
});
