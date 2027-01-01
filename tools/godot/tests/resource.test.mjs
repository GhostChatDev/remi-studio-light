// The tool resource: any class with its values, the helpers for what is long by hand, and one value is one line.
import assert from 'node:assert/strict';
import { existsSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { changed, world } from './world.mjs';

const uid = (text) => /uid="([^"]+)"/.exec(text)[1];

test('new, get and set: any class, resources inside each other, one value is one line', async () => {
  const w = await world();
  await w.good('resource', 'new', { path: 'art/axe.tres', type: 'Weapon', set: { damage: 4, pic: { new: 'AtlasTexture', atlas: 'sheet.png', region: [0, 0, 16, 16] } } });
  assert.ok(!existsSync(join(w.root, 'ran.txt')), 'no code of the game ran');
  assert.deepEqual(await w.godot('var a: Weapon = load("res://art/axe.tres")\nreturn [a.damage, a.pic.get_width(), a.pic.atlas.resource_path]'), [4, 16, 'res://sheet.png']);
  assert.match(w.read('art/axe.tres'), /^\[gd_resource type="Resource" script_class="Weapon" format=3 uid="uid:\/\/\w+"\]\n\n\[ext_resource/);
  assert.match(await w.good('resource', 'get', { path: 'art/axe.tres' }), /^Weapon\n {2}script = res:\/\/weapon\.gd\n {2}damage = 4\n {2}pic = AtlasTexture\{atlas = res:\/\/sheet\.png, region = Rect2\(0, 0, 16, 16\)\}/);
  const before = w.read('art/axe.tres');
  await w.good('resource', 'set', { path: 'art/axe.tres', set: { damage: 5, 'pic:region': [16, 0, 16, 16] } });
  assert.deepEqual(changed(before, w.read('art/axe.tres')), { out: ['region = Rect2(0, 0, 16, 16)', 'damage = 4'], in: ['region = Rect2(16, 0, 16, 16)', 'damage = 5'] });
  await w.good('resource', 'set', { path: 'art/axe.tres', set: { pic: null } });
  assert.ok(!/AtlasTexture|sheet\.png/.test(w.read('art/axe.tres')), 'what nobody uses any more goes too');
});

test('over keeps the uid, and without it nothing is replaced', async () => {
  const w = await world();
  await w.good('resource', 'curve', { path: 'fx/a.tres', points: [[0, 0], [1, 2]] });
  const first = w.read('fx/a.tres');
  await w.no(1, /already there/, 'resource', 'curve', { path: 'fx/a.tres', points: [[0, 1], [1, 0]] });
  assert.equal(w.read('fx/a.tres'), first);
  await w.good('resource', 'curve', { path: 'fx/a.tres', points: [[0, 1], [1, 0]], over: true });
  assert.equal(uid(w.read('fx/a.tres')), uid(first));
  assert.deepEqual(await w.godot('var c: Curve = load("res://fx/a.tres")\nreturn [c.point_count, c.sample(0.0), c.sample(1.0)]'), [2, 1, 0]);
});

test('frames from a sheet: cells, length, loop, and an empty cell is told', async () => {
  const w = await world();
  await w.good('resource', 'frames', { path: 'art/hero.tres', sheet: 'sheet.png', size: [16, 16], moves: { idle: '0', run: { cells: [0, [1, 2]], fps: 12 }, hit: { cells: '1-0', loop: false } } });
  assert.deepEqual(await w.godot(`var f: SpriteFrames = load("res://art/hero.tres")
return [Array(f.get_animation_names()), f.get_animation_speed("run"), f.get_frame_duration("run", 1), f.get_animation_loop("hit"), f.get_frame_texture("hit", 0).region.position.x, f.get_frame_count("run")]`), [['hit', 'idle', 'run'], 12, 2, false, 16, 2]);
  assert.equal((w.read('art/hero.tres').match(/type="AtlasTexture"/g) ?? []).length, 2, 'a cell is cut out once');
  assert.match(await w.good('resource', 'frames', { path: 'art/tiny.tres', sheet: 'sheet.png', size: [1, 1], moves: { a: '0,16' } }), /Note: a: cell 16 is empty/);
  await w.no(1, /32 x 16, so cells of 10 x 16 do not fill it/, 'resource', 'frames', { path: 'art/x.tres', sheet: 'sheet.png', size: [10, 16], moves: { a: '0' } });
  const same = w.read('art/hero.tres');
  await w.good('resource', 'frames', { path: 'art/hero.tres', over: true, sheet: 'sheet.png', size: [16, 16], moves: { idle: '0', run: { cells: [0, [1, 2]], fps: '12', loop: 'yes' }, hit: { cells: '1-0', loop: 'no' } } });
  assert.equal(w.read('art/hero.tres').replace(/_\w{5}"/g, '"'), same.replace(/_\w{5}"/g, '"'), 'yes and no as in the tool animation');
  for (const [move, says] of [[{ cells: '0', loop: 'pingpong' }, /run: loop is true or false, not "pingpong"/], [{ cells: '0', fps: 'fast' }, /run: fps is a number above 0, not "fast"/], ['first', /run has no cells; say "0-5" or \[0, 1, 2\]/]]) {
    await w.no(1, says, 'resource', 'frames', { path: 'art/x.tres', sheet: 'sheet.png', size: [16, 16], moves: { run: move } });
  }
  await w.no(1, /run: there is no cell 2; the sheet has 0 to 1, 2 in a row/, 'resource', 'frames', { path: 'art/x.tres', sheet: 'sheet.png', size: [16, 16], moves: { run: '0-2' } });
});

test('theme, gradient, noise, material and shader_material', async () => {
  const w = await world({ 'look/glow.gdshader': 'shader_type canvas_item;\nuniform float much : hint_range(0, 1) = 0.5;\nuniform vec4 tint : source_color = vec4(1.0);\n', 'look/bad.gdshader': 'shader_type canvas_item;\nuniform floet much;\n' });
  await w.good('resource', 'theme', { path: 'look/menu.tres', set: { default_font_size: 8, Button: { font_color: '#ff0000', normal: { new: 'StyleBoxFlat', bg_color: '#223344', corner_radius_top_left: 3 } }, Big: { base: 'Button', font_size: 16 } } });
  await w.good('resource', 'gradient', { path: 'fx/glow.tres', colors: ['#ffffffff', '#ffffff00'], size: [64, 32], kind: 'radial' });
  await w.good('resource', 'noise', { path: 'fx/fog.tres', kind: 'cellular', seed: 7, size: [32, 32], set: { frequency: 0.05 } });
  assert.match(await w.good('resource', 'material', { path: 'look/lamp.tres', set: { albedo_color: '#ff8800', emission: 'red' } }), /Note: emission_enabled is on now/);
  await w.good('resource', 'shader_material', { path: 'look/glow.tres', shader: 'look/glow.gdshader', set: { much: 0.75, tint: '#00ff00' } });
  assert.deepEqual(await w.godot(`var t: Theme = load("res://look/menu.tres")
var g: GradientTexture2D = load("res://fx/glow.tres")
var n: NoiseTexture2D = load("res://fx/fog.tres")
var m: StandardMaterial3D = load("res://look/lamp.tres")
var s: ShaderMaterial = load("res://look/glow.tres")
return [t.default_font_size, t.get_color("font_color", "Button").to_html(), t.get_stylebox("normal", "Button").corner_radius_top_left, t.get_type_variation_base("Big"), t.get_font_size("font_size", "Big"), g.width, g.fill, n.noise.seed, n.noise.noise_type, n.seamless, m.emission_enabled, m.albedo_color.to_html(), s.get_shader_parameter("much"), s.get_shader_parameter("tint").to_html()]`),
  [8, 'ff0000ff', 3, 'Button', 16, 64, 1, 7, 2, true, true, 'ff8800ff', 0.75, '00ff00ff']);
  await w.no(1, /Button has nothing called "font_colour"\. Like it: font_color/, 'resource', 'theme', { path: 'look/x.tres', set: { Button: { font_colour: 'red' } } });
  await w.no(1, /"Big" is no class; a look of your own says what it builds on/, 'resource', 'theme', { path: 'look/x.tres', set: { Big: { font_size: 3 } } });
  await w.no(1, /the shader has no uniform "mch"; it has much, tint/, 'resource', 'shader_material', { path: 'look/x.tres', shader: 'look/glow.gdshader', set: { mch: 1 } });
  await w.no(1, /bad\.gdshader has a mistake/, 'resource', 'shader_material', { path: 'look/x.tres', shader: 'look/bad.gdshader' });
  assert.ok(!existsSync(join(w.root, 'look/x.tres')));
});

test('kinds, and mistakes that name what is right', async () => {
  const w = await world();
  assert.match(await w.good('resource', 'kinds', { match: 'circle' }), /CircleShape2D/);
  assert.match(await w.good('resource', 'kinds', { match: 'weap' }), /^Weapon \(res:\/\/weapon\.gd\)$/);
  assert.match(await w.good('resource', 'kinds', { type: 'Weapon' }), /^damage: int, like 3 {3}\(standard 1\)\npic: Texture2D: a file/);
  assert.match(await w.good('resource', 'kinds', { type: 'StyleBoxFlat', match: 'corner_radius' }), /corner_radius_top_left: int/);
  await w.no(1, /there is no class "Wepon"\. Like it: Weapon/, 'resource', 'new', { path: 'a.tres', type: 'Wepon' });
  await w.no(1, /Weapon has no "dmg"/, 'resource', 'new', { path: 'a.tres', type: 'Weapon', set: { dmg: 1 } });
  await w.no(1, /Sprite2D is a node; it goes into a scene/, 'resource', 'new', { path: 'a.tres', type: 'Sprite2D' });
  await w.no(2, /a\.res is no \.tres file/, 'resource', 'new', { path: 'a.res', type: 'Weapon' });
  await w.no(1, /There is no file axe\.tres/, 'resource', 'set', { path: 'axe.tres', set: { damage: 1 } });
});
