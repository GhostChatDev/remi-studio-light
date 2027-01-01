// The tool blender. First what holds without it: where it is looked for, what is refused, what is said. Then, where Blender is, real models; else "not checked".
import assert from 'node:assert/strict';
import { chmodSync, cpSync, existsSync, mkdirSync, readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { HERE, STUDIO, cli, folder, inStudio, put } from './helper.mjs';
import { NEEDS, VERSION, find, job, ours } from '../lib/blender.mjs';
import { modelOf } from '../lib/model.mjs';
import { world } from './world.mjs';

const posix = { skip: process.platform === 'win32' && 'needs sh' };
const empty = () => folder({ '.keep': '' });
const bare = { BLENDER: '', PYTHONPATH: '', PATH: empty() };                       // a machine without Blender and without Python
const game = (more = {}) => folder({ 'project.godot': 'config_version=5\n', 'a.glb': 'x', 'a.txt': 'x', ...more });

/** A program that says it is Blender and gives the same answer to every job; what it was asked lies in asked.json. */
function pretended(value, { version = '5.0.1' } = {}) {
  const home = folder({ 'answer.json': JSON.stringify(value) });
  put(join(home, 'blender'), `#!/bin/sh\nif [ "$1" = "--version" ]; then echo "Blender ${version}"; exit 0; fi\nfor last; do :; done\n/bin/cp "$last/in.json" "${home}/asked.json"\n/bin/cp "${home}/answer.json" "$last/out.json"\necho "00:00.828  render           | Saved: x"\n`);
  chmodSync(join(home, 'blender'), 0o755);
  return { env: { ...bare, PATH: home }, asked: () => JSON.parse(readFileSync(join(home, 'asked.json'), 'utf8')) };
}

test('without Blender every op says how to get it, and info is not red', () => {
  const cwd = game();
  const info = cli(['blender', 'info'], { cwd, env: bare });
  assert.equal(info.code, 0, info.text);
  assert.match(info.text, /There is no Blender here[\s\S]*setup\.mjs blender[\s\S]*blender\.org[\s\S]*Python 3\.13/);
  const look = cli(['blender', 'look', 'a.glb'], { cwd, env: bare });
  assert.equal(look.code, 1);
  assert.match(look.text, /^There is no Blender here\. Get it \(free/);
  assert.match(cli(['blender', 'info'], { cwd, env: { ...bare, BLENDER: '/no/such' } }).text, /BLENDER is set to \/no\/such, but that is no Blender/);
});

test('paths stay inside, and nothing takes the place of the model itself', () => {
  const cwd = game({ 'b.gltf': JSON.stringify({ asset: {}, images: [{ uri: '../../secret.png' }] }) }), no = (words, says) => { const r = cli(['blender', ...words], { cwd, env: bare }); assert.notEqual(r.code, 0); assert.match(r.text, says); };
  put(join(cwd, '..', '..', 'secret.png'), 'x');
  no(['look', '../a.glb'], /not inside the project/);
  no(['look', 'a.txt'], /is no model that Blender opens here/);
  no(['look', 'b.gltf'], /not inside the project/);
  no(['convert', 'a.glb', 'to=../b.glb'], /not inside the project/);
  no(['convert', 'a.glb', 'to=a.glb'], /is the model itself/);
  no(['convert', 'a.glb', 'to=b.fbx'], /ends with \.glb/);
  no(['sheet', 'a.glb', 'to=.godot/a.png', 'size=16,16'], /belongs to Godot/);
  no(['sheet', 'a.glb', 'to=a.png', 'size=1024,1024', 'move=walk', 'frames=64'], /larger than 8192 px/);
  no(['bake', 'a.glb', 'what=relief'], /needs fine=/);
  no(['lighten', 'a.glb', 'triangles=100', 'far=200'], /has fewer triangles than 100/);
  no(['run', 'a.txt'], /is no Python script/);
});

test('looking for Blender runs nothing that lies in the game', () => {
  const cwd = game({ 'json.py': 'open("ran", "w")\n', 'importlib/__init__.py': 'open("ran", "w")\n' });
  cli(['blender', 'info'], { cwd, env: { BLENDER: '' } });
  assert.equal(existsSync(join(cwd, 'ran')), false);
});

test('a Blender on the PATH is taken; the answer names what is wrong for a game', posix, () => {
  const facts = { notes: [], bodies: [{ name: 'Car', triangles: 90000, keys: 0 }], materials: [{ name: 'Paint', pictures: ['paint 4096x4096'] }], side: 4096, picture_mb: 89.5, draws: 12, size: [2, 150, 4], ground: -40, middle: [0, 30], rigs: [], moves: [], bare: ['Car'] };
  const fake = pretended({ value: facts }), cwd = game();
  const r = cli(['blender', 'look', 'a.glb'], { cwd, env: fake.env });
  assert.equal(r.code, 0, r.text);
  for (const says of [/90000 triangles in 1 body, 12 draw calls/, /op=lighten/, /texture=2048/, /count in cm/, /lowest point is at -40\.00 m/, /30\.00 m beside the zero point/, /No layout for pictures \(UV\): Car/, /\npicture: /]) assert.match(r.text, says);
  assert.deepEqual([fake.asked().do, fake.asked().path], ['look', join(cwd, 'a.glb')]);
  const refused = pretended({ no: 'There is no body with faces in it.' });
  const n = cli(['blender', 'look', 'a.glb'], { cwd, env: refused.env });
  assert.deepEqual([n.code, n.text], [1, 'There is no body with faces in it.']);
});

test('a machine whose python3 has no Blender, but a blender-python has (Ghost Code): that one is taken', posix, () => {
  const cwd = game(), home = folder({ 'answer.json': JSON.stringify({ no: 'asked' }) }), py = join(home, 'blender-python');
  put(join(home, 'python3'), `#!/bin/sh\necho '["3.12", "${join(home, 'python3')}", ""]'\n`);
  put(py, `#!/bin/sh\nif [ "$1" = "-c" ]; then echo '["3.13", "${py}", "5.3.0"]'; exit 0; fi\nfor last; do :; done\n/bin/cp "${home}/answer.json" "$last/out.json"\n`);
  for (const p of ['python3', 'blender-python']) chmodSync(join(home, p), 0o755);
  const env = { ...bare, PATH: home };
  assert.equal(cli(['blender', 'look', 'a.glb'], { cwd, env }).text, 'asked', 'it gets the work');
});

test('lighten and sheet ask Blender for what was meant, and say how to go on', posix, () => {
  const cwd = game();
  put(join(cwd, 'a_light.glb'), 'x'.repeat(2048)); put(join(cwd, 'a_light_far.glb'), 'x');
  const thin = pretended({ value: { before: 9000, notes: [], made: [{ to: join(cwd, 'a_light.glb'), triangles: 900, off: 0.2, draws: 1 }, { to: join(cwd, 'a_light_far.glb'), triangles: 180, off: 0.05, draws: 1 }] } });
  const l = cli(['blender', 'lighten', 'a.glb', '900'], { cwd, env: thin.env });
  assert.match(l.text, /a\.glb had 9000 triangles\.\na_light\.glb: 900 triangles, 2 KB; its outline is off by 20\.0 %\. That is seen[^\n]*\na_light_far\.glb: 180 triangles, 0 KB; its outline is off by 5\.0 %\n/);
  assert.deepEqual([thin.asked().steps.map(([n]) => n), thin.asked().mend], [[900, 180], true]);
  const drawn = pretended({ value: { notes: [], grid: [6, 8], clips: [{ name: 'Walk', seconds: 0.6, loop: true }, { name: 'Hit.R', seconds: 0.3, loop: false }], feet: [[16, 30]], per: 20, touch: [3], moves: ['Walk', 'Hit.R'] } });
  const s = cli(['blender', 'sheet', 'a.glb', 'to=art/a.png', 'size=32,32', 'move=Walk, Hit.R', 'frames=6', 'view=four'], { cwd, env: drawn.env });
  assert.equal(s.code, 0, s.text);
  const call = JSON.parse(/resource op=frames (\{.*\})/.exec(s.text)[1]);
  assert.deepEqual(call.moves.walk_down, { cells: '0-5', fps: 10, loop: true });
  assert.deepEqual([Object.keys(call.moves).length, call.moves.hit_r_left], [8, { cells: '42-47', fps: 20, loop: false }]);
  assert.match(s.text, /Look at cell 3/);
  const a = drawn.asked();
  assert.deepEqual([a.moves, a.sides, a.view, a.pixels, a.to], [['Walk', 'Hit.R'], 4, 'quarter', true, join(cwd, 'art', 'a.png')]);
});

test('the module is pinned: every file by its sum, and the version is the one the tool names', { skip: !inStudio && 'the sums lie in the studio' }, () => {
  const rows = readFileSync(join(STUDIO, 'tools', 'blender', 'requirements.txt'), 'utf8').split('\n').filter((l) => l && !l.startsWith('#'));
  assert.equal(rows[0], `bpy==${VERSION} \\`);
  assert.ok(rows.every((l) => /^[\w-]+==[\d.]+ \\$|^ {4}--hash=sha256:[0-9a-f]{64}(?: \\)?$/.test(l)), rows.find((l) => !/==|hash/.test(l)));
  assert.equal(rows.filter((l) => l.includes('==')).length, 12);
  assert.ok(ours().endsWith(`blender-${VERSION}`) && NEEDS === '3.13');
});

// From here on with the real one.
const there = find(), real = { skip: !there && 'not checked: Blender is not here (node tools/setup.mjs blender)' };
let models;
/** A game with the three models of model.py in it. */
async function made() {
  models ??= (async () => {
    const root = folder({ 'project.godot': 'config_version=5\n' });
    cpSync(join(HERE, 'tests', 'model.py'), join(root, 'model.py'));
    const { value } = await job({ do: 'own', script: join(root, 'model.py'), words: [], home: root });
    assert.deepEqual(value, { code: 0, said: '' });
    return root;
  })();
  const from = await models;
  const w = await world();
  for (const f of ['man.glb', 'ball.glb', 'plain.obj', 'model.py']) cpSync(join(from, f), join(w.root, f));
  return w;
}

test('look and convert: the facts of a model with bones, and a size in metres', real, async () => {
  const w = await made();
  assert.match(await w.good('blender', 'info'), /^Blender \d+\.\d+\.\d+, /);
  const said = await w.good('blender', 'look', { path: 'man.glb', move: 'walk' });
  assert.match(said, /^man\.glb, in the middle of walk\n84 triangles in 1 body, 2 draw calls, 0\.\d\d wide x 1\.7\d high x 0\.\d\d m deep\nbodies: Body 84\nmaterials: Coat, Skin\nbones of Rig, 5: hip, arm_l, arm_r, leg_l, leg_r\nmoves: walk 0\.67 s\n/);
  assert.ok(statSync(/picture: (.*)$/.exec(said)[1]).size > 20_000);
  assert.match(await w.good('blender', 'look', { path: 'plain.obj' }), /100\.00 high[\s\S]*count in cm[\s\S]*No layout for pictures/);
  assert.match(await w.good('blender', 'convert', { path: 'plain.obj', to: 'art/plain.glb', height: 1 }), /^art\/plain\.glb is there, \d+ KB\. Made 0\.0100 times as large\.\n12 triangles in 1 body, 1 draw call, 1\.00 wide x 1\.00 high x 1\.00 m deep/);
  assert.deepEqual(modelOf(readFileSync(join(w.root, 'art/plain.glb'))).size.map((x) => +x.toFixed(3)), [1, 1, 1]);
  await w.no(1, /There is no move "swim"\. There is: walk\./, 'blender', 'look', { path: 'man.glb', move: 'swim' });
});

test('lighten: fewer triangles, still the same shape; the bones stay; Godot takes both', real, async () => {
  const w = await made();
  const said = await w.good('blender', 'lighten', { path: 'ball.glb', triangles: 700 });
  const [, near, off, far] = /ball_light\.glb: (\d+) triangles, \d+ KB; its outline is off by ([\d.]+) %[\s\S]*ball_light_far\.glb: (\d+) triangles/.exec(said);
  assert.ok(near <= 720 && near >= 600 && off < 3 && far < near / 2, said);
  await w.good('blender', 'lighten', { path: 'man.glb', triangles: 60, far: 0 });
  const m = modelOf(readFileSync(join(w.root, 'man_light.glb')));
  assert.ok(m.triangles <= 74 && m.bones.length === 5 && m.moves[0].name === 'walk', JSON.stringify(m));
  assert.equal(existsSync(join(w.root, 'man_light_far.glb')), false);
  await w.good('project', 'import');
  assert.equal(await w.godot('var n: Node = (load("res://man_light.glb") as PackedScene).instantiate()\nvar bones: int = (n.find_children("*", "Skeleton3D")[0] as Skeleton3D).get_bone_count()\nn.free()\nreturn bones'), 5);
});

test('bake: Godot sees the shade in the corners, and the relief of the fine model on the light one', real, async () => {
  const w = await made();
  await w.good('blender', 'bake', { path: 'man.glb' });
  await w.good('blender', 'lighten', { path: 'ball.glb', triangles: 400, far: 0 });
  await w.good('blender', 'bake', { path: 'ball_light.glb', what: 'both', fine: 'ball.glb', texture: 128 });
  assert.match(await w.good('blender', 'convert', { path: 'ball_light_both.glb', to: 'small.glb', texture: 32 }), /materials: (?=.* 32x32)(?!.* 128x128)/, 'said is what is in the new file');
  await w.no(1, /do not lie on each other/, 'blender', 'bake', { path: 'ball_light.glb', what: 'relief', fine: 'plain.obj', texture: 64 });
  await w.good('project', 'import');
  const seen = await w.godot(`var out := {}
var man: Node = (load("res://man_corners.glb") as PackedScene).instantiate()
var body: MeshInstance3D = man.find_children("*", "MeshInstance3D")[0]
var greys: Array = Array(body.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]).map(func(c: Color) -> float: return c.g)
out.dark = greys.min()
out.light = greys.max()
out.used = (body.mesh.surface_get_material(0) as BaseMaterial3D).vertex_color_use_as_albedo
var ball: Node = (load("res://ball_light_both.glb") as PackedScene).instantiate()
var skin: BaseMaterial3D = (ball.find_children("*", "MeshInstance3D")[0] as MeshInstance3D).mesh.surface_get_material(0)
out.relief = skin.normal_enabled and skin.normal_texture != null
out.shade = skin.ao_enabled and skin.ao_texture != null
man.free()
ball.free()
return out`);
  assert.ok(seen.dark < 0.8 && seen.light > 0.95 && seen.used && seen.relief && seen.shade, JSON.stringify(seen));
});

test('sheet: a move becomes cells with the feet on one line, and SpriteFrames by the call it names', real, async () => {
  const w = await made();
  mkdirSync(join(w.root, 'art'), { recursive: true });
  const said = await w.good('blender', 'sheet', { path: 'man.glb', to: 'art/man.png', size: [32, 48], move: 'walk', frames: 4, colors: 8 });
  assert.match(said, /^art\/man\.png: 4 x 1 cells of 32 x 48 px, [\d.]+ px for one metre, view side\.\nwalk: 0\.67 s, goes round/);
  const cells = await w.good('asset', 'slice', { path: 'art/man.png', size: [32, 48] });
  assert.match(cells, /0-3 {2}\(4\)/);
  assert.match(await w.good('asset', 'info', { path: 'art/man.png' }), /picture 128 x 48, [2-8] colours[\s\S]*no half see-through pixels/);
  await w.good('resource', 'frames', JSON.parse(/resource op=frames (\{.*\})/.exec(said)[1]));
  assert.equal(await w.godot('return (load("res://art/man.tres") as SpriteFrames).get_frame_count("walk")'), 4);
});

test('run: an own script, and its mistake is told with its line', real, async () => {
  const w = await made();
  put(join(w.root, 'bad.py'), 'import bpy\nprint("begin", len(bpy.data.objects))\nraise ValueError("too wide")\n');
  await w.no(1, /^begin 0\nValueError: too wide\n {2}bad\.py:3 raise ValueError\("too wide"\)\nIt ended with code 1\.$/, 'blender', 'run', { script: 'bad.py' });
});
