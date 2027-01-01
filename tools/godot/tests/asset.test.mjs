// The tool asset: facts about pictures, sounds and models that are measured, and import settings that Godot really takes.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { HERE, folder } from './helper.mjs';
import { job } from '../lib/godot.mjs';
import * as imports from '../lib/imports.mjs';
import { modelOf } from '../lib/model.mjs';
import { measure, wavOf } from '../lib/sound.mjs';
import { png, wav, world } from './world.mjs';

// 4 x 2 cells of 16 x 24 px: a body with a margin, in cell 5 it stands two px higher; cells 6 and 7 are empty.
const HERO = png(64, 48, (x, y) => {
  const cell = (x >> 4) + (y >= 24 ? 4 : 0), [a, b] = [x % 16, y % 24];
  return cell < 6 && a >= 4 && a < 12 && b >= 6 && b < (cell === 5 ? 21 : 23) ? (b < 10 ? [255, 136, 0, 255] : [34, 51, 68, 255]) : [0, 0, 0, 0];
});
const WALLS = png(64, 32, (x, y) => [((x >> 4) * 90 + (y >> 4) * 40) % 256, ((x >> 4) * 50) % 256, 90 + ((x * 3 + y) % 4), 255]);
const sine = (loud, tone = 440) => (t) => loud * Math.sin(2 * Math.PI * tone * t);

function glb() {
  const g = {
    asset: { version: '2.0' }, scenes: [{ nodes: [0] }], scene: 0, nodes: [{ name: 'Rig', children: [1, 2], scale: [2, 2, 2] }, { name: 'Body', mesh: 0, translation: [0, 1, 0] }, { name: 'Hip' }],
    meshes: [{ primitives: [{ attributes: { POSITION: 0 }, indices: 1, material: 0 }] }], materials: [{ name: 'Skin' }], skins: [{ joints: [2] }], animations: [{ name: 'run', samplers: [{ input: 2 }], channels: [] }],
    accessors: [{ count: 8, min: [-1, -1, -1], max: [1, 1, 1], type: 'VEC3' }, { count: 36, type: 'SCALAR' }, { count: 5, max: [0.75], type: 'SCALAR' }],
  };
  const text = Buffer.from(JSON.stringify(g).padEnd(Math.ceil(JSON.stringify(g).length / 4) * 4)), head = Buffer.alloc(20);
  head.write('glTF', 0); head.writeUInt32LE(2, 4); head.writeUInt32LE(20 + text.length, 8); head.writeUInt32LE(text.length, 12); head.write('JSON', 16);
  return Buffer.concat([head, text]);
}

test('the loudness is that of the standard: a tone of 997 Hz at 0 dB is -3.01 LUFS', () => {
  for (const rate of [48000, 44100, 22050]) {
    const m = measure(wavOf(wav(2, sine(0.99997, 997), rate)));
    assert.ok(Math.abs(m.loudness + 3.01) < 0.05 && Math.abs(m.peak) < 0.01, `${rate}: ${m.loudness}`);
  }
  assert.equal(measure(wavOf(wav(1, () => 0))).loudness, -Infinity);
  assert.equal(wavOf(Buffer.from('no sound')), null);
});

test('a model is read from its own list', () => {
  const m = modelOf(glb());
  assert.deepEqual([m.triangles, m.nodes, m.bones, m.moves, m.size], [12, ['Rig', 'Body', 'Hip'], ['Hip'], [{ name: 'run', seconds: 0.75 }], [4, 4, 4]]);
  assert.equal(modelOf(Buffer.from('nothing')), null);
  assert.deepEqual(modelOf(Buffer.from(JSON.stringify({ asset: {}, images: [{ uri: 'skin%20a.png' }, { uri: '50%.png' }, { uri: 'data:image/png;base64,AA' }, { bufferView: 0 }], buffers: [{ uri: 'rig.bin' }] }))).beside, ['skin a.png', '50%.png', 'rig.bin']);
});

test('info of sounds and models', async () => {
  const w = await world({ 'cut.wav': wav(0.5, sine(3)), 'late.wav': wav(0.5, (t) => (t < 0.1 ? 0 : sine(0.5)(t))), 'rig.glb': glb() });
  assert.match(await w.good('asset', 'info', { path: 'cut.wav' }), /^cut\.wav, [\d.]+ KB\nsound 0\.50 s, 22050 Hz, mono, 16 bit\npeak 0\.0 dB, loudness -?\d+\.\d LUFS\nCLIPPED in 4\d\d places/);
  assert.match(await w.good('asset', 'info', { path: 'late.wav' }), /peak -6\.0 dB[\s\S]*nothing clipped\nsilent: 0\.100 s before, 0\.00\d s after; it will feel late/);
  assert.match(await w.good('asset', 'info', { path: 'rig.glb' }), /model: 12 triangles, 1 mesh, 0 pictures, size 4\.00 x 4\.00 x 4\.00 m\nnodes 3: Rig, Body, Hip\nbones 1: Hip\nmaterials 1: Skin\nanimations 1: run 0\.75 s/);
  writeFileSync(join(w.root, 'cap.gltf'), JSON.stringify({ asset: {}, images: [{ uri: 'cap.png' }, { uri: 'sheet.png' }] }));
  assert.match(await w.good('asset', 'info', { path: 'cap.gltf' }), /\nneeds these files beside it: cap\.png \(NOT THERE\), sheet\.png$/);
  await w.no(2, /hero\.gd is no picture, sound or model/, 'asset', 'info', { path: 'hero.gd' });
});

test('info, palette and slice of pictures', async () => {
  const w = await world({ 'hero.png': HERO, 'walls.png': WALLS, 'big.png': png(64, 64, (x, y) => [(((x >> 2) * 7 + (y >> 2) * 5) % 13) * 19, 0, 0, 255]) });
  assert.match(await w.good('asset', 'info', { path: 'big.png' }), /every pixel of the drawing is 4 x 4 px here/);
  const said = await w.good('asset', 'info', { path: 'hero.png' });
  assert.match(said, /picture 64 x 48, 2 colours: #223344 7\d\.\d%, #ff8800 2\d\.\d%\nsee-through \d\d\.\d%; empty border: left 4, top 6, right 4, bottom 1\nno half see-through pixels\nlooks like a sheet of cells 16 x 24/);
  const cells = await w.good('asset', 'slice', { path: 'hero.png' });
  assert.match(cells, /^cells 16 x 24 \(found by the empty lines between them\), 4 in a row, 2 rows/);
  assert.match(cells, /\n {2}0-3 {2}\(4\) {2}drawn in \[4, 6, 8, 17\], feet at 23\n {2}4-5 {2}\(2\) {2}drawn in \[4, 6, 8, 17\], feet between 21 and 23\n/);
  assert.match(await w.good('asset', 'slice', { path: 'walls.png' }), /^cells 16 x 16 \(a guess by the colours, look at it\)/);
  assert.match(await w.good('asset', 'palette', { path: 'hero.png', most: 1 }), /^2 colours, the first 1;[^\n]*\n#223344 7\d\.\d%$/);
  await w.no(1, /The picture is 64 x 48, so cells of 10 x 24 do not fill it/, 'asset', 'slice', { path: 'hero.png', size: [10, 24] });
});

test('the size of the cells is found whatever it is, and a guess is told as one', async () => {
  const drawn = (on) => (x, y) => (on(x, y) ? [255, 200, 0, 255] : [0, 0, 0, 0]), within = (v, a, b) => v >= a && v <= b;
  const painted = (size, hole = () => false) => (x, y) => { const [a, b] = [x / size | 0, y / size | 0]; return hole(a, b) ? [0, 0, 0, 0] : [(a * 90 + b * 40) % 256, (a * 50) % 256, 90 + ((x * 3 + y) % 4), 255]; };
  const sheets = {
    coins: [40, 10, drawn((x, y) => within(x % 10, 1, 8) && within(y, 1, 8)), '10 x 10 empty lines'],
    turning: [84, 28, drawn((x, y) => within(x % 14, 1 + (x / 14 | 0) % 3, 12 - (x / 14 | 0) % 3) && within(y % 14, 2, 11)), '14 x 14 empty lines'],
    tall: [64, 32, drawn((x, y) => within(x % 16, 4, 11) && within(y, 2, 30)), '16 x 32 empty lines'],
    thin: [192, 48, drawn((x, y) => within(x % 48, 17, 23) && within(y, 10, 40)), '48 x 48 empty lines'],
    boots: [64, 16, drawn((x, y) => (within(x % 16, 2, 6) || within(x % 16, 9, 13)) && y > 8), '8 x 16 smallest'],
    eyes: [32, 32, drawn((x, y) => (within(x, 4, 10) || within(x, 20, 26)) && within(y, 8, 20)), '16 x 32 smallest'],
    begun: [64, 64, drawn((x, y) => within(x % 16, 2, 13) && within(y, 2, 14)), '16 x 16 smallest'],
    floor: [56, 42, painted(14), '14 x 14 colours'],
    blocks: [176, 96, painted(16, (a, b) => a === 5 || b === 3 || (a > 8 && b > 3)), '16 x 16 colours'],      // tiles in blocks with empty ones between them
    stars: [64, 64, drawn((x, y) => x % 7 === 0 && y % 5 === 0), 'no'], ball: [32, 32, drawn((x, y) => (x - 16) ** 2 + (y - 16) ** 2 < 100), 'no'],
  };
  const root = folder(Object.fromEntries(Object.entries(sheets).map(([name, [wide, high, colour]]) => [`${name}.png`, png(wide, high, colour)])));
  const all = folder({ 'all.gd': `extends "${HERE.replaceAll('\\', '/')}/gd/picture.gd"\nfunc work(data: Dictionary) -> Variant:\n\tvar out := []\n\tfor path: String in data.paths:\n\t\tout.append(super({"do": "slice", "path": path, "size": null, "gap": 0}))\n\treturn out\n` });
  const { value } = await job(join(all, 'all.gd'), { paths: Object.keys(sheets).map((name) => join(root, `${name}.png`)) });
  Object.entries(sheets).forEach(([name, [, , , words]], i) => assert.equal(value[i].size ? `${value[i].size.join(' x ')} ${value[i].how}` : 'no', words, name));
  const w = await world({ 'boots.png': png(...sheets.boots.slice(0, 3)) });
  assert.match(await w.good('asset', 'slice', { path: 'boots.png' }), /^cells 8 x 16 \(a guess: the smallest cells that cut nothing, look at it\), 8 in a row, 1 row/);
});

test('a new .import never has the second of the old one, else Godot does not look into it', () => {
  const full = join(folder({ 'a.png.import': '[remap]\n\n[params]\n\na=1\n' }), 'a.png'), second = () => Math.floor(statSync(`${full}.import`).mtimeMs / 1000);
  for (let i = 0; i < 3; i++) {
    const old = second();
    imports.write(full, `[remap]\n\n[params]\n\na=${i}\n`);
    assert.notEqual(second(), old);
  }
  assert.equal(imports.read(full).params.get('a'), '2');
});

test('import settings: Godot takes them, and a wrong one changes nothing', async () => {
  const w = await world({ 'wind.wav': wav(0.2, sine(0.5)) }, { fresh: true });
  assert.match(await w.good('asset', 'import_get', { path: 'wind.wav' }), /^wind\.wav, importer wav\n[\s\S]*edit\/loop_mode=0/);
  assert.match(await w.good('asset', 'import_set', { path: 'wind.wav', preset: 'loop' }), /^wind\.wav is imported anew: edit\/loop_mode=2$/);
  assert.equal(await w.godot('return (load("res://wind.wav") as AudioStreamWAV).loop_mode'), 1);
  assert.match(await w.good('asset', 'info', { path: 'wind.wav' }), /loops in the game: yes/);
  assert.match(await w.good('asset', 'import_set', { path: 'sheet.png', preset: 'pixel', set: { 'process/size_limit': 16 } }), /Note: textures of this project are drawn smooth/);
  assert.equal(await w.godot('return (load("res://sheet.png") as Texture2D).get_width()'), 16);
  await w.good('project', 'set', { name: 'rendering/textures/canvas_textures/default_texture_filter', value: 'Nearest' });
  assert.match(await w.good('asset', 'import_set', { path: 'sheet.png', preset: 'pixel' }), /^sheet\.png was already so\.$/);
  const before = w.read('sheet.png.import');
  await w.no(1, /The importer "texture" has no "mipmaps\/generat"\. Did you mean "mipmaps\/generate"/, 'asset', 'import_set', { path: 'sheet.png', set: { 'mipmaps/generat': true } });
  await w.no(1, /mipmaps\/generate is false now; "yes" does not fit/, 'asset', 'import_set', { path: 'sheet.png', set: { 'mipmaps/generate': 'yes' } });
  await w.no(1, /"loop" is not for the importer "texture"/, 'asset', 'import_set', { path: 'sheet.png', preset: 'loop' });
  assert.equal(w.read('sheet.png.import'), before);
});

const FFMPEG = spawnSync('ffmpeg', ['-version']).status === 0;
test('an ogg and an mp3 are as loud as the wav they were made from', { skip: !FFMPEG && 'ffmpeg is not here to make them' }, async () => {
  const w = await world({ 'tone.wav': wav(1.5, sine(0.5)) });
  const loud = async (path) => { const m = /sound ([\d.]+) s[\s\S]*peak (-[\d.]+) dB, loudness (-[\d.]+) LUFS/.exec(await w.good('asset', 'info', { path })); return m.slice(1).map(Number); };
  const [seconds, peak, lufs] = await loud('tone.wav');
  for (const end of ['ogg', 'mp3']) {
    assert.equal(spawnSync('ffmpeg', ['-v', 'error', '-i', join(w.root, 'tone.wav'), '-ar', '44100', join(w.root, `tone.${end}`)]).status, 0);
    const got = await loud(`tone.${end}`);
    assert.ok(Math.abs(got[0] - seconds) < 0.1 && Math.abs(got[1] - peak) < 0.6 && Math.abs(got[2] - lufs) < 0.6, `${end}: ${got} and not ${[seconds, peak, lufs]}`);
  }
});
