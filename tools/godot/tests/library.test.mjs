// The tool library, without a network: what lies in our own notes is enough. The proxy of these tests leads nowhere, so nothing here can ask the real one.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, readdirSync, utimesSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { cli, folder, put } from './helper.mjs';
import { lasting } from '../lib/files.mjs';
import { search, take } from '../lib/haven.mjs';
import { sunOf } from '../lib/sky.mjs';
import { png, world } from './world.mjs';

for (const key of ['HTTPS_PROXY', 'https_proxy', 'ALL_PROXY', 'all_proxy']) process.env[key] = 'http://127.0.0.1:9';
for (const key of ['NO_PROXY', 'no_proxy']) delete process.env[key];

const CDN = 'https://dl.polyhaven.org/file/ph-assets/';
const md5 = (bytes) => createHash('md5').update(bytes).digest('hex');
const notes = (...way) => join(lasting('library'), ...way);
/** One file as if it had been fetched before. */
function kept(bytes, name) {
  const sum = md5(bytes);
  put(notes('blobs', sum), bytes);
  return { url: `${CDN}${name}`, md5: sum, size: bytes.length };
}

/** A sky as Poly Haven's are: grey, and one bright spot at that place of the picture. */
function hdr(wide, high, at, sun = [255, 240, 200, 140]) {
  const rows = [Buffer.from(`#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n\n-Y ${high} +X ${wide}\n`, 'latin1')];
  for (let y = 0; y < high; y++) {
    rows.push(Buffer.from([2, 2, wide >> 8, wide & 255]));
    for (let part = 0; part < 4; part++) for (let x = 0; x < wide; x++) rows.push(Buffer.from([1, y === at[1] && x === at[0] ? sun[part] : [100, 110, 128, 128][part]]));
  }
  return Buffer.concat(rows);
}

const picture = (r, g, b) => png(4, 4, () => [r, g, b, 255]);
const thing = (title, kind, tags, more = {}) => ({ title, kind, tags, by: ['A Painter'], says: '', liked: 5, ...more });
const LIST = {
  old_bricks: thing('Old Bricks', 'surface', ['brick', 'wall', 'red'], { size: [2, 2] }),
  wet_road: thing('Wet Road', 'surface', ['asphalt', 'street'], { size: [3, 3], liked: 50 }),
  dry_road: thing('Dry Road', 'surface', ['asphalt', 'street'], { size: [3, 3], liked: 90 }),
  high_noon: thing('High Noon', 'sky', ['sunny', 'clear']),
  street_stool: thing('Street Stool', 'model', ['seat', 'wood'], { size: [0.4, 0.5, 0.4], triangles: 9000 }),
  bad_stool: thing('Bad Stool', 'model', ['seat'], { size: [1, 1, 1], triangles: 10 }),
};

/** Our notes, as they are after somebody used the library. */
function filled() {
  put(notes('assets.json'), JSON.stringify(LIST));
  const set = (kind, colour) => ({ '1k': { jpg: { url: 'https://elsewhere.example/x.jpg', md5: '0'.repeat(32) }, png: kept(picture(...colour), `${kind}.png`) } });
  const only = (one) => ({ '1k': { png: one['1k'].png } });
  put(notes('files', 'old_bricks.json'), JSON.stringify({ Diffuse: only(set('diff', [150, 60, 50])), nor_gl: only(set('nor', [128, 128, 255])), arm: only(set('arm', [255, 200, 0])), Displacement: only(set('disp', [9, 9, 9])) }));
  put(notes('files', 'high_noon.json'), JSON.stringify({ hdri: { '2k': { hdr: kept(hdr(64, 32, [16, 8]), 'high_noon_2k.hdr') } } }));
  const points = Buffer.alloc(36);
  [0, 0, 0, 1, 0, 0, 0, 1, 0].forEach((v, i) => points.writeFloatLE(v, i * 4));
  const gltf = Buffer.from(JSON.stringify({ asset: { version: '2.0' }, scene: 0, scenes: [{ nodes: [0] }], nodes: [{ mesh: 0, name: 'Stool' }], meshes: [{ primitives: [{ attributes: { POSITION: 0 }, material: 0 }] }],
    materials: [{ pbrMetallicRoughness: { baseColorTexture: { index: 0 } } }], textures: [{ source: 0 }], images: [{ uri: 'textures/stool_diff.png' }], buffers: [{ uri: 'stool.bin', byteLength: 36 }], bufferViews: [{ buffer: 0, byteLength: 36 }],
    accessors: [{ bufferView: 0, componentType: 5126, count: 3, type: 'VEC3', min: [0, 0, 0], max: [1, 1, 0] }] }));
  const include = { 'stool.bin': kept(points, 'stool.bin'), 'textures/stool_diff.png': kept(picture(120, 90, 60), 'stool_diff.png') };
  put(notes('files', 'street_stool.json'), JSON.stringify({ gltf: { '1k': { gltf: { ...kept(gltf, 'stool.gltf'), include } } } }));
  put(notes('files', 'bad_stool.json'), JSON.stringify({ gltf: { '1k': { gltf: { ...kept(gltf, 'stool.gltf'), include: { '../../project.godot': include['stool.bin'] } } } } }));
}
filled();

test('find: the best first; when no thing has all the words it says so', () => {
  assert.deepEqual(search(LIST, 'bricks', undefined), { whole: true, names: ['old_bricks'] });
  assert.deepEqual(search(LIST, 'road', 'surface').names, ['dry_road', 'wet_road']);
  assert.deepEqual(search(LIST, 'street', undefined).names, ['street_stool', 'dry_road', 'wet_road']);
  assert.deepEqual(search(LIST, 'wet brick wall', undefined), { whole: false, names: ['old_bricks'] });
  const cwd = folder({ 'project.godot': 'config_version=5\n' });
  const said = cli(['library', 'find', 'road'], { cwd });
  assert.equal(said.text.split('\n')[1], 'dry_road  surface, 3.00 x 3.00 m: asphalt, street');
  assert.match(cli(['library', 'find', 'purple submarine'], { cwd }).text, /Nothing in the library fits/);
  const no = cli(['library', 'get', 'old_brick'], { cwd });
  assert.deepEqual([no.code, /has no "old_brick"\. Did you mean "old_bricks"\?/.test(no.text)], [2, true], no.text);
});

test('an old list still works without a network, a missing one says what to allow', () => {
  const cwd = folder({ 'project.godot': 'config_version=5\n' }), long = new Date(Date.now() - 30 * 86_400_000);
  utimesSync(notes('assets.json'), long, long);
  assert.match(cli(['library', 'find', 'bricks'], { cwd }).text, /old_bricks/);
  const no = cli(['library', 'find', 'bricks'], { cwd, env: { STUDIO_CACHE: folder({ '.keep': '' }) } });
  assert.equal(no.code, 1);
  assert.match(no.text, /could not be reached[\s\S]*must be allowed: api\.polyhaven\.com, dl\.polyhaven\.org/);
  put(notes('assets.json'), JSON.stringify(LIST));
});

test('only files of Poly Haven, and only with the right sum', async () => {
  const ctx = { progress() {} }, sum = md5('other');
  await assert.rejects(take(ctx, { url: 'https://elsewhere.example/a.jpg', md5: sum }), /is not from Poly Haven/);
  await assert.rejects(take(ctx, { url: 'http://dl.polyhaven.org/a.jpg', md5: sum }), /is not from Poly Haven/);
  await assert.rejects(take(ctx, { url: `${CDN}a.jpg` }), /gave no sum/);
  put(notes('blobs', sum), 'something else');                         // a file in our notes that somebody changed is not used
  await assert.rejects(take(ctx, { url: `${CDN}a.jpg`, md5: sum }), /could not be reached/);
  assert.equal(existsSync(notes('blobs', sum)), false);
  assert.deepEqual(readdirSync(notes()).filter((f) => /part|new/.test(f)), []);
});

test('the sun of a sky: its place becomes the direction of the light', () => {
  const near = (a, b) => a.forEach((v, i) => assert.ok(Math.abs(v - b[i]) < 3, `${a} is not ${b}`));
  near(sunOf(hdr(256, 128, [128, 32])).turn, [-45, 0]);               // the middle of the picture is where a camera looks from the start (-Z), so the light goes to +Z
  near(sunOf(hdr(256, 128, [128, 0])).to, [0, 1, 0]);
  assert.ok(sunOf(hdr(64, 32, [16, 8])).strong > 100);
  const low = sunOf(hdr(64, 32, [16, 8], [255, 60, 0, 140])).colour;                 // the photo of a sunset has no blue in its sun, and grey walls would turn orange
  assert.ok(low[0] > 0.99 && low[1] > 0.75 && low[2] > 0.45 && low[2] < 0.55, String(low));
  assert.ok(Math.abs(sunOf(hdr(64, 32, [16, 8], [128, 128, 64, 140])).colour[2] - 0.735) < 0.01, 'half the light is 0.735 in a Color of Godot');
  assert.ok(sunOf(hdr(64, 32, [16, 8], [100, 110, 128, 128])).strong < 2);
  assert.equal(sunOf(Buffer.from('no picture')), null);
  assert.equal(sunOf(hdr(64, 32, [16, 8]).subarray(0, 900)), null);
});

test('get: a material, a light and a model that Godot loads, and their source in CREDITS.md, once', async () => {
  const w = await world();
  const brick = await w.good('library', 'get', { name: 'old_bricks', wrap: true });
  assert.match(brick, /^art\/library\/old_bricks\/old_bricks\.tres is a material with colour, relief, shade, roughness and metal, 1k\./);
  await w.good('library', 'get', { name: 'old_bricks', wrap: true });
  assert.match(await w.good('library', 'get', { name: 'high_noon' }), /The sun stands 42 degrees high/);
  assert.match(await w.good('library', 'get', { name: 'street_stool' }), /9000 triangles[\s\S]*blender op=lighten path=art\/library\/street_stool\/street_stool\.gltf/);
  const seen = await w.godot(`var brick: ORMMaterial3D = load("res://art/library/old_bricks/old_bricks.tres")
var light: Node = (load("res://art/library/high_noon/high_noon_light.tscn") as PackedScene).instantiate()
var sun: DirectionalLight3D = light.get_node("Sun")
var air: Environment = (light.get_node("World") as WorldEnvironment).environment
var stool: Node = (load("res://art/library/street_stool/street_stool.gltf") as PackedScene).instantiate()
var out := {
	"scale": brick.uv1_scale.x, "wrap": brick.uv1_triplanar, "relief": brick.normal_texture != null, "orm": brick.orm_texture != null,
	"down": sun.basis.z.y > 0.6, "sky": (air.sky.sky_material as PanoramaSkyMaterial).panorama != null,
	"skin": ((stool.find_children("*", "MeshInstance3D")[0] as MeshInstance3D).mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture != null,
}
light.free()
stool.free()
return out`);
  assert.deepEqual(seen, { scale: 0.5, wrap: true, relief: true, orm: true, down: true, sky: true, skin: true });
  assert.match(readFileSync(join(w.root, 'art/library/old_bricks/old_bricks_relief.png.import'), 'utf8'), /compress\/mode=2[\s\S]*compress\/normal_map=1/);
  const thanks = readFileSync(join(w.root, 'CREDITS.md'), 'utf8').split('\n').filter((l) => l.startsWith('- '));
  assert.deepEqual(thanks.map((l) => /^- (.*?) \((\w+)\) by A Painter\. From https:\/\/polyhaven\.com\/a\/(\w+), licence CC0/.exec(l)?.slice(1)), [['Old Bricks', 'surface', 'old_bricks'], ['High Noon', 'sky', 'high_noon'], ['Street Stool', 'model', 'street_stool']]);
});

test('get writes nothing when something is wrong', async () => {
  const w = await world();
  await w.no(1, /that is no place for it/, 'library', 'get', { name: 'bad_stool' });
  await w.no(1, /is not there in 4k; there is: 1k/, 'library', 'get', { name: 'old_bricks', size: '4k' });
  await w.no(2, /wrap is for surfaces; high_noon is a sky/, 'library', 'get', { name: 'high_noon', wrap: true });
  assert.deepEqual([existsSync(join(w.root, 'art/library')), existsSync(join(w.root, 'CREDITS.md'))], [false, false]);
});
