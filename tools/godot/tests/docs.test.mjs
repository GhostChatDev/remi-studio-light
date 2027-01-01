// The tool docs: Godot's own manual, asked for one class, one member or some words. The first question makes the copy, the others read it.
import assert from 'node:assert/strict';
import { readdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { cli, withoutLists } from './helper.mjs';
import { call } from '../lib/call.mjs';
import { plain } from '../lib/manual.mjs';
import { load } from '../lib/registry.mjs';

const tools = await load();
const ask = (op, args) => call(tools, 'docs', { op, ...args }, {});
const good = async (op, args) => { const r = await ask(op, args); assert.equal(r.code, 0, r.text); return r.text; };
const no = async (says, op, args) => { const r = await ask(op, args); assert.equal(r.code, 2, r.text); assert.match(r.text, says); };

test('the signs of Godot\'s texts become plain words', () => {
  assert.equal(plain('\n\t\t\tIf [code]true[/code], see [member Node2D.position], [method Node._ready] and [Sprite2D]; [b]Note:[/b] [param x] [lb]1[rb].\n\t\t'),
    'If true, see Node2D.position, Node._ready() and Sprite2D; Note: x [1].');
  assert.equal(plain('\n\t\tA:\n\t\t[codeblocks]\n\t\t[gdscript]\n\t\tvar a = [1]\n\t\t\tb[i] = 2\n\t\t[/gdscript]\n\t\t[csharp]\n\t\tvar c;\n\t\t[/csharp]\n\t\t[/codeblocks]\n\t\tEnd.\n\t'), 'A:\n    var a = [1]\n    \tb[i] = 2\nEnd.');
});

test('the first question makes the copy, later ones start no Godot', async (t) => {
  withoutLists();
  const first = cli(['docs', 'member', 'CharacterBody2D.move_and_slide']);
  assert.equal(first.code, 0, first.text + first.err);
  assert.match(first.text, /^CharacterBody2D\.move_and_slide\(\) -> bool\n[\s\S]*Moves the body based on velocity[\s\S]*Returns true if the body collided/);
  assert.ok(!/\[(member|method|code)/.test(first.text), 'no signs are left');
  const began = Date.now();
  const again = cli(['docs', 'member', 'CharacterBody2D.move_and_slide'], { env: { GODOT: process.execPath } });      // a program that is no Godot at all
  assert.notEqual(again.code, 0, 'another program has another manual');
  const second = cli(['docs', 'member', 'CharacterBody2D.move_and_slide']);
  t.diagnostic(`later questions: ${Date.now() - began} ms for two`);
  assert.equal(second.text, first.text);
});

test('class: what it is, what it inherits, one line for each member', async () => {
  const text = await good('class', { name: 'Sprite2D' });
  assert.match(text, /^Sprite2D < Node2D < CanvasItem < Node < Object\n/);
  assert.match(text, /^ {2}flip_h: bool = false {3}If true, texture is flipped horizontally\.$/m);
  assert.match(text, /^ {2}get_rect\(\) -> Rect2 {3}Returns a Rect2/m);
  assert.match(text, /^ {2}Node2D: .*position/m, 'the names it inherits');
  assert.match(await good('class', { name: 'Tween', match: 'trans' }), /TransitionType: .*TRANS_BACK = 10/);
  assert.match(await good('class', { name: 'Button', match: 'color' }), /^ {2}font_color: Color = /m);
  assert.match(await good('class', { name: 'AnimatedTexture' }), /DEPRECATED: This class does not work/);
  assert.match(await good('class', { name: '@GDScript', match: 'export_range' }), /^ {2}@export_range\(min: float, max: float/m);
  await no(/no class "Sprit2D".*"Sprite2D"/, 'class', { name: 'Sprit2D' });
  await no(/no class "HeroBlade"[\s\S]*class of your game/, 'class', { name: 'HeroBlade' });
});

test('member: found through what a class inherits; near names are said', async () => {
  assert.match(await good('member', { name: 'Sprite2D.position' }), /^Node2D\.position: Vector2 = Vector2\(0, 0\)[\s\S]*Sprite2D has it from Node2D/);
  assert.match(await good('member', { name: 'Sprite2D.set_flip_h' }), /^Sprite2D\.flip_h: bool[\s\S]*set_flip_h/);
  await no(/There is no Sprite2D\.set_flip\. Did you mean flip_h/, 'member', { name: 'Sprite2D.set_flip' });
  await no(/There is no CharacterBody2D\.move_slide\. Did you mean move_and_slide\? move_and_slide\(\) -> bool/, 'member', { name: 'CharacterBody2D.move_slide' });
  await no(/There is no Node2D\.set_position_global\. Did you mean global_position\?/, 'member', { name: 'Node2D.set_position_global' });
  await no(/There is no CharacterBody2D\.is_on_ground\. .*Also like it: .*is_on_floor/, 'member', { name: 'CharacterBody2D.is_on_ground' });
  await no(/There is no CharacterBody2D\.is_grounded\. .*Words instead of a name: op search/, 'member', { name: 'CharacterBody2D.is_grounded' });
  await no(/named "move_slid"\. Did you mean move_and_slide\?/, 'member', { name: 'move_slid' });
  await no(/named "Sprit2D"\. Did you mean the class Sprite2D\?/, 'member', { name: 'Sprit2D' });
  assert.match(await good('member', { name: 'lerp' }), /^@GlobalScope\.lerp\(from: Variant, to: Variant, weight: Variant\) -> Variant\n/);
  assert.match(await good('member', { name: '@export_range' }), /extra_hints/);
  assert.match(await good('member', { name: 'Control.MouseFilter' }), /MOUSE_FILTER_IGNORE = 2/);
  assert.match(await good('member', { name: 'Tween.TRANS_BACK' }), /TRANS_BACK = 10/);
  assert.match(await good('member', { name: 'Color' }), /^Color[\s\S]*A color/, 'a class alone is answered too');
  assert.match(await good('member', { name: 'body_entered' }), /Area2D\.body_entered[\s\S]*RigidBody2D\.body_entered/, 'several classes have it');
  assert.match(await good('member', { name: 'application/config/name' }), /ProjectSettings\.application\/config\/name/);
});

test('search: names before texts, and Godot\'s own words for a thing', async () => {
  assert.match((await good('search', { words: 'move slide' })).split('\n')[0], /move_and_slide/);
  assert.match(await good('search', { words: 'one way collision' }), /one_way_collision/);
  assert.match(await good('search', { words: 'music' }), /AudioStreamPlayer/);
  assert.match(await good('search', { words: 'camera shake' }), /^Camera2D\.offset/, 'by what the text says');
  assert.match(await good('search', { words: 'camera xqzzy' }), /^Nothing has "camera" and "xqzzy" together\. With one of the words:\n(.+\n){9}/);
  assert.match(await good('search', { words: 'xqzzy' }), /^Nothing in the manual/);
});

test('a copy that is broken is made anew', async () => {
  const folder = join(process.env.STUDIO_CACHE, 'manual');
  const [file] = readdirSync(folder);
  writeFileSync(join(folder, file), '{"half');
  const got = cli(['docs', 'member', 'Timer.start']);
  assert.match(got.text, /^Timer\.start\(time_sec: float = -1\) -> void/, got.err);
});
