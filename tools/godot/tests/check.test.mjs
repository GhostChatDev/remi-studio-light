// script check: every error and warning of all scripts and shaders in one start of Godot, and a name that nothing has.
import assert from 'node:assert/strict';
import { cpSync, mkdirSync, readdirSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { PROJECT, STUDIO, cli, folder, inStudio, put, read, starter } from './helper.mjs';
import { call } from '../lib/call.mjs';
import { load } from '../lib/registry.mjs';

const tools = await load();
const ask = (project, args = {}) => call(tools, 'script', { op: 'check', ...args }, { cwd: project });

const files = {
  'project.godot': `${PROJECT}\n[autoload]\n\nGame="*res://game/state.gd"\n`,
  'game/state.gd': 'extends Node\n\nvar score: int = 0\n',
  'game/good.gd': 'class_name Good\nextends RefCounted\n\n\nfunc add(a: int, b: int) -> int:\n\tGame.score += 1\n\treturn a + b\n',
  'game/bad.gd': 'extends Node\n\n\nfunc _ready() -> void:\n\tvar x: int = "text"\n\tundefined_thing(x)\n\tGood.new().add(1, 2, 3)\n',
  'game/colon.gd': 'extends Node\n\n\nfunc _ready() -> void\n\tprint(1)\n',
  'game/warn.gd': 'extends Node\n\n\nfunc half(a: int, unused: int) -> float:\n\treturn a / 2\n',
  'game/lost.gd': 'extends Node2D\n\n@onready var picture: Sprite2D = $Picture\n\n\nfunc _ready() -> void:\n\tpicture.set_flip(true)\n\tpicture.flipp_h = true\n\tvar other := get_node("Other")\n\tother.score += 1\n\tother.move_and_slide()\n\tother.fly_away()\n\tvar any: Variant = other\n\tany.whatever()\n\tif other.has_method("dance"):\n\t\tother.dance()\n\tany = JavaScriptBridge.get_interface("window").location\n',
  'art/red.gdshader': 'shader_type canvas_item;\n\nvoid fragment() {\n\tCOLOR = vec4(1.0, 0.0, 0.0);\n}\n',
  'art/deep.gdshader': 'shader_type spatial;\n#include "part.gdshaderinc"\n\nvoid fragment() {\n\tALBEDO = tint();\n\tROUGHNES = 1.0;\n}\n',
  'art/part.gdshaderinc': 'vec3 tint() {\n\treturn vec3(1.0);\n}\n',
  'art/dust.gdshader': 'shader_type particles;\n\nvoid process() {\n\tVELOCITY = 1.0;\n}\n',
  'art/sky.gdshader': 'shader_type sky;\n\nvoid sky() {\n\tCOLOR = vec3(0.0);\n}\n',
};
const project = folder(files);
const lines = (text) => text.split('\n').filter((l) => /^(game|art|kit)\//.test(l));

test('all files at once: errors with file, line and text, then warnings', async () => {
  const got = await ask(project);
  assert.equal(got.code, 1, got.text);
  assert.match(got.text, /^\d+ errors, 2 warnings in 6 scripts and 4 shaders/);
  const has = (line) => assert.ok(got.text.includes(`\n${line}`), `${line}\n is not in\n${got.text}`);
  has('game/bad.gd:5  Cannot assign a value of type "String" as "int".');
  has('game/bad.gd:6  Function "undefined_thing()" not found in base self.');
  has('game/bad.gd:7  Too many arguments for "add()" call.');
  has('game/colon.gd:5  Unexpected "Indent" in class body.');
  assert.match(got.text, /the line above.*":"/i, 'the usual reason is said');
  has('art/red.gdshader:4  Invalid arguments for the built-in function: "vec4(float,float,float)".');
  assert.match(got.text, /\nart\/deep\.gdshader:6 .*ROUGHNES/);
  assert.match(got.text, /\nart\/dust\.gdshader:4 /);
  assert.ok(!got.text.includes('art/sky.gdshader') && !got.text.includes('game/good.gd'));
  has('game/warn.gd:4  warning: The parameter "unused" is never used');
  has('game/warn.gd:5  warning: Integer division.');
  assert.match(got.text, /\| {2}return a \/ 2/, 'with the line itself');
});

test('a name that no class can have is an error, one that could be there is not', async () => {
  const got = await ask(project, { match: 'game/lost.gd' });
  assert.deepEqual(lines(got.text).map((l) => l.split('  |')[0].trim()), [
    'game/lost.gd:7  Sprite2D has no method "set_flip", and nothing in the project adds one. Did you mean "set_flip_h"?',
    'game/lost.gd:8  Sprite2D has no property "flipp_h", and nothing in the project adds one. Did you mean "flip_h"?',
    'game/lost.gd:12  Node has no method "fly_away", and nothing in the project adds one.',
  ]);
});

test('some files, no warnings, nothing red: exit code 0; an error in a file it needs is said', async () => {
  const good = cli(['script', 'check', 'game/{good,warn,state}.gd', 'warnings=false'], { cwd: project });
  assert.deepEqual([good.code, good.text.split('\n')[0].replace(/, [\d.]+ s$/, '')], [0, 'No errors in 3 scripts']);
  assert.equal((await ask(project, { match: 'game/warn.gd' })).code, 0, 'a warning is not red');
  assert.equal((await ask(project, { match: 'nothing/*.gd' })).code, 2);
  put(join(project, 'game', 'user.gd'), 'extends "bad.gd"\n');
  const needs = await ask(project, { match: 'game/user.gd' });
  assert.equal(needs.code, 1);
  assert.match(needs.text, /game\/(bad|user)\.gd/);
});

test('what the project does not want to hear is not said, and warnings of a kit are only counted', async () => {
  const quiet = folder({ ...files, 'project.godot': `${files['project.godot']}\n[debug]\n\ngdscript/warnings/integer_division=0\ngdscript/warnings/unused_parameter=2\n`, 'studio.json': '{"kits": {"k": {}}}', 'kit/k/k.gd': 'extends Node\n\n\nfunc a(b: int) -> void:\n\tpass\n\n\nfunc c() -> int:\n\tvar d := 1\n\treturn 2\n' });
  const got = await ask(quiet, { match: '{game/warn.gd,kit/k/k.gd}' });
  assert.ok(!got.text.includes('Integer division'), got.text);
  assert.match(got.text, /game\/warn\.gd:4 {2}The parameter "unused" is never used.*treated as error/);
  assert.match(got.text, /1 warning in kit\/ not shown/);
  assert.match((await ask(quiet, { match: 'kit/**' })).text, /kit\/k\/k\.gd:9 {2}warning: The local variable "d"/, 'asked for by name they are');
});

test('a project without any script', async () => {
  const empty = folder({ 'project.godot': PROJECT });
  mkdirSync(join(empty, 'x'));
  assert.match((await ask(empty)).text, /no scripts/);
});

test('a name out of a part that this game does not have is no error, a mistake beside it is one', async () => {
  const part = (path, name) => `extends Node\n\n\nfunc _ready() -> void:\n\tif ResourceLoader.exists("${path}"):\n\t\tvar tool: GDScript = load("${path}")\n\t\ttool.${name}()\n`;
  const own = folder({ 'project.godot': PROJECT, 'game/brush.gd': 'extends RefCounted\n\n\nstatic func paint() -> void:\n\tpass\n', 'game/far.gd': part('res://kit/art/brush.gd', 'paint_all'), 'game/near.gd': part('res://game/brush.gd', 'paint_all') });
  const got = await ask(own);
  assert.deepEqual(lines(got.text).map((l) => l.split('  |')[0].trim()), ['game/near.gd:7  GDScript has no method "paint_all", and nothing in the project adds one.']);
});

test('an autoload is read before everything else: its mistakes, and those in what it uses, are heard too', async () => {
  const own = folder({
    'project.godot': `${PROJECT}\n[autoload]\n\nBoom="*res://game/boom.gd"\nState="*res://game/state.gd"\nHud="*res://game/hud.tscn"\nPlain="*res://game/plain.gd"\n`,
    'game/boom.gd': 'extends Node\n\nvar x =\n',
    'game/state.gd': 'extends Node\n\nvar helper := Helper.new()\n\n\nfunc _ready() -> void:\n\tpush_error("only said while it runs")\n\tpush_warning("this too")\n\tvar none: Variant = null\n\tnone.fly()\n',
    'game/helper.gd': 'class_name Helper\nextends RefCounted\n\nvar life: int = "three"\n\n\nfunc go() -> void:\n\tnot_there()\n',
    'game/hud.tscn': '[gd_scene format=3]\n\n[ext_resource type="Script" path="res://game/hud.gd" id="1"]\n\n[node name="Hud" type="Node"]\nscript = ExtResource("1")\n',
    'game/hud.gd': 'extends Node\n\n\nfunc _ready() -> void:\n\tnobody_has_this()\n',
    'game/plain.gd': 'extends RefCounted\n',
    'game/good.gd': 'extends Node\n',
  });
  const helper = ['game/helper.gd:4  Cannot assign a value of type "String" as "int".', 'game/helper.gd:8  Function "not_there()" not found in base self.'];
  const heads = (text) => lines(text).map((l) => l.split('  |')[0].trim());
  const all = await ask(own);
  assert.equal(all.code, 1, all.text);
  assert.deepEqual([...new Set(heads(all.text).map((l) => l.split('  ')[0]))], ['game/boom.gd:3', 'game/helper.gd:4', 'game/helper.gd:8', 'game/hud.gd:5', 'game/plain.gd', 'game/state.gd'], all.text);
  assert.match(all.text, /game\/plain\.gd {2}Failed to \w+ an autoload.*does not inherit from 'Node'/);
  assert.ok(!/only said|this too|null/.test(all.text), 'what the game says while it runs is no fault of its code');
  for (const l of helper) assert.ok(all.text.includes(l), all.text);
  const one = await ask(own, { match: 'game/helper.gd', warnings: false });
  assert.equal(one.code, 1, one.text);
  for (const l of helper) assert.ok(one.text.includes(l), one.text);
  // A file that is fine, in a game that breaks at its start: green would send the reader on.
  const fine = await ask(own, { match: 'game/good.gd' });
  assert.equal(fine.code, 1, fine.text);
  assert.match(fine.text, /\n\(game\/boom\.gd, game\/helper\.gd, .*you did not ask for them, but the autoloads of the game need them/);
});

test('warnings=false leaves out warnings, never an error', async () => {
  const got = await ask(project, { match: 'game/{lost,warn}.gd', warnings: false });
  assert.equal(got.code, 1, got.text);
  assert.match(got.text, /^3 errors in 2 scripts/);
  assert.match(got.text, /game\/lost\.gd:7 {2}Sprite2D has no method "set_flip"/);
  assert.ok(!got.text.includes('warning'), got.text);
});

test('every new game begins without an error', { skip: !inStudio && 'the starters lie in the studio' }, async () => {
  const kit = (name) => join(STUDIO, 'proof', 'arcade', 'kit', name);
  for (const kind of readdirSync(join(STUDIO, 'starters'), { withFileTypes: true }).filter((d) => d.isDirectory())) {
    const game = folder({ 'studio.json': '{"kits": {}}' });
    const open = [...starter(kind.name, game).kits];
    for (const name of open) {
      cpSync(kit(name), join(game, 'kit', name), { recursive: true });
      open.push(...JSON.parse(read(kit(name), 'kit.json')).needs.filter((n) => !open.includes(n)));
    }
    const got = await ask(game);
    assert.equal(got.code, 0, `${kind.name}: ${got.text}`);
  }
});
