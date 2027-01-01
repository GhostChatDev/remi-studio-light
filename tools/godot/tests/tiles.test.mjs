// The tool tiles: a TileSet from a sheet, a room from rows of signs and back, walls that join, and marks for what is no tile.
import assert from 'node:assert/strict';
import test from 'node:test';
import { changed, png, world } from './world.mjs';

// 8 x 3 tiles of 16 px; each has a colour of its own, the last row is empty. Tiles 0 to 15 are the ground.
const SHEET = png(128, 48, (x, y) => (y >= 32 ? [0, 0, 0, 0] : [(x >> 4) * 30, (y >> 4) * 100, 80, 255]));
const SIGNS = { '#': { cells: '0-15', terrain: 'ground', solid: true } };
const YARD = '[gd_scene format=3 uid="uid://cyard0000001"]\n\n[node name="Yard" type="Node2D" unique_id=5]\n';

test('a room of rows comes back as it was, and walls join', async () => {
  const w = await world({ 'tiles.png': SHEET, 'yard.tscn': YARD }, { fresh: true });
  assert.match(await w.good('tiles', 'set_make', { path: 'tiles.tres', sheet: 'tiles.png', signs: SIGNS, layer: 'world' }), /^tiles\.tres is new: 16 tiles, signs #$/);
  const rows = ['########', '#......#', '#.##.###', '########'];
  assert.match(await w.good('tiles', 'paint', { path: 'yard.tscn', tileset: 'tiles.tres', rows, joined: true }), /yard\.tscn is saved\. Ground: 24 tiles, 8 x 4 cells from \[0,0\]\nNote: Ground is a new TileMapLayer/);
  assert.equal((await w.good('tiles', 'read', { path: 'yard.tscn' })).split('\n').slice(1).join('\n'), rows.join('\n'));
  const cells = `var l: TileMapLayer = load("res://yard.tscn").instantiate().get_node("Ground")
var c := func(x: int, y: int) -> int: return l.get_cell_atlas_coords(Vector2i(x, y)).x + l.get_cell_atlas_coords(Vector2i(x, y)).y * 8
return [c.call(0, 0), c.call(3, 0), c.call(3, 2), l.tile_set.get_physics_layer_collision_layer(0), l.get_cell_tile_data(Vector2i(0, 0)).get_collision_polygons_count(0)]`;
  assert.deepEqual(await w.godot(cells), [15, 1 + 2 + 8, 4 + 8, 1, 1], 'number = up 1 + right 2 + down 4 + left 8; outside of the rows the wall goes on');
  const before = w.read('yard.tscn');
  await w.good('tiles', 'paint', { path: 'yard.tscn', rows: ['.'], at: [3, 0] });
  assert.equal(changed(before, w.read('yard.tscn')).in.length, 1, 'only the line of the tiles changed');
  assert.match(await w.good('tiles', 'read', { path: 'yard.tscn' }), /\n###\.####\n/);
  assert.match(await w.good('tiles', 'autotile', { path: 'yard.tscn' }), /is saved/);
  assert.deepEqual((await w.godot(cells)).slice(0, 1), [6], 'without the outside the corner has two neighbours');
  assert.match(await w.good('tiles', 'autotile', { path: 'yard.tscn' }), /was right already/);
});

test('one-way tiles, slopes, own data, marks, and a second layer', async () => {
  const w = await world({ 'tiles.png': SHEET, 'yard.tscn': YARD }, { fresh: true });
  await w.good('tiles', 'set_make', { path: 'tiles.tres', sheet: 'tiles.png', signs: { '#': { cells: [1, 0], solid: true }, '-': { cells: 2, oneway: true }, '/': { cells: 3, solid: [[0, 16], [16, 0], [16, 16]] }, '^': { cells: 4, data: { hurts: 2, kind: 'spikes' } } } });
  const said = await w.good('tiles', 'paint', { path: 'yard.tscn', tileset: 'tiles.tres', node: 'Walls', rows: ['.H.--.', '#^/###'], at: [2, 1], marks: 'HD' });
  assert.match(said, /H {2}cell \[3,1\] {2}middle \[56,24\] {2}feet \[56,32\]\nNote: there is no "D" in the rows/);
  assert.deepEqual(await w.godot(`var l: TileMapLayer = load("res://yard.tscn").instantiate().get_node("Walls")
var t := func(x: int, y: int) -> TileData: return l.get_cell_tile_data(Vector2i(x, y))
return [t.call(5, 1).is_collision_polygon_one_way(0, 0), t.call(2, 2).is_collision_polygon_one_way(0, 0), t.call(4, 2).get_collision_polygon_points(0, 0).size(), t.call(3, 2).get_custom_data("hurts"), t.call(3, 2).get_custom_data("kind"), t.call(3, 2).get_collision_polygons_count(0)]`), [true, false, 3, 2, 'spikes', 0]);
  await w.good('scene', 'edit', { path: 'yard.tscn', steps: [{ do: 'add', type: 'TileMapLayer', name: 'Back', set: { tile_set: 'tiles.tres' } }] });
  await w.no(1, /say which TileMapLayer \(node\); there is: Walls, Back/, 'tiles', 'read', { path: 'yard.tscn' });
  await w.good('tiles', 'paint', { path: 'yard.tscn', node: 'Back', rows: ['ab'], legend: { a: 9, b: [2, 1] } });
  const back = await w.good('tiles', 'read', { path: 'yard.tscn', node: 'Back' });
  assert.match(back, /legend for tiles without a sign[^\n]*: \{"a":\[1,1,0,0\],"b":\[2,1,0,0\]\}\nab$/);
});

test('a block of nine tiles does for ground of any shape', async () => {
  const w = await world({ 'tiles.png': SHEET, 'yard.tscn': YARD }, { fresh: true });
  await w.good('tiles', 'set_make', { path: 'tiles.tres', sheet: 'tiles.png', signs: { '#': { cells: '0-8', terrain: 'grass' } } });
  const rows = ['###.#', '###.#', '###.#', '....#', '##...'];
  await w.good('tiles', 'paint', { path: 'yard.tscn', tileset: 'tiles.tres', rows });
  assert.equal((await w.good('tiles', 'read', { path: 'yard.tscn' })).split('\n').slice(1).join('\n'), rows.join('\n'), 'no place stays empty because no tile fits');
  assert.deepEqual(await w.godot('var l: TileMapLayer = load("res://yard.tscn").instantiate().get_node("Ground")\nreturn [0, 1, 2].map(func(y: int) -> Array: return [0, 1, 2].map(func(x: int) -> int: return l.get_cell_atlas_coords(Vector2i(x, y)).x + l.get_cell_atlas_coords(Vector2i(x, y)).y * 8))'), [[0, 1, 2], [3, 4, 5], [6, 7, 8]]);
});

test('mistakes change nothing', async () => {
  const w = await world({ 'tiles.png': SHEET, 'yard.tscn': YARD }, { fresh: true });
  const make = (says, signs, more = {}) => w.no(1, says, 'tiles', 'set_make', { path: 'tiles.tres', sheet: 'tiles.png', signs, ...more });
  await make(/tiles of 10 x 16 do not fill it/, { '#': 0 }, { size: [10, 16] });
  await make(/"#": cells are a number, \[column, row\] or "0-15"; the sheet has 8 x 3, 0 to 23/, { '#': 24 });
  await make(/a terrain has 16 cells[^\n]*; these are 3/, { '#': { cells: '0-2', terrain: 'a' } });
  await make(/cell 1 is "#" and "-"/, { '#': { cells: '0-3' }, '-': 1 });
  await make(/there is no "solids"; a sign has cells, solid/, { '#': { cells: 1, solids: true } });
  await w.good('tiles', 'set_make', { path: 'tiles.tres', sheet: 'tiles.png', signs: { '#': 0 } });
  await w.no(1, /the scene has no TileMapLayer; say a tileset/, 'tiles', 'paint', { path: 'yard.tscn', rows: ['#'] });
  await w.no(1, /row 2, sign 3: there is no tile for "x"; there is: #\. What is no tile \(a door, the hero\) goes into marks/, 'tiles', 'paint', { path: 'yard.tscn', tileset: 'tiles.tres', rows: ['###', '##x'] });
  assert.equal(w.read('yard.tscn'), YARD);
});
