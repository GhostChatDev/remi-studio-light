// Pictures without a running game: scenes with and without a camera, two pictures compared, a filmed move, a movie.
import assert from 'node:assert/strict';
import { cpSync, existsSync, readFileSync, readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';
import test, { after, before } from 'node:test';
import { STUDIO, app, inStudio, put, running } from './helper.mjs';
import { project, toy } from './toy.mjs';
import { ffmpeg } from '../lib/film.mjs';
import { job } from '../lib/godot.mjs';
import { pictureFile } from '../lib/live_start.mjs';

const THING = `[gd_scene format=3]\n\n[sub_resource type="BoxMesh" id="b"]\nsize = Vector3(2, 1, 1)\n\n[node name="Thing" type="Node3D"]\n\n[node name="B" type="MeshInstance3D" parent="."]\nmesh = SubResource("b")\n`;
const FLAG = '[gd_scene format=3]\n\n[node name="Flag" type="Node2D"]\n\n[node name="A" type="Polygon2D" parent="."]\ncolor = Color(1, 0, 0, 1)\npolygon = PackedVector2Array(-10, -40, 10, -40, 10, 0, -10, 0)\n';
let root, a;
const look = (op, args = {}) => a.call('look', { op, project: root, ...args });
const good = async (op, args) => { const s = await look(op, args); assert.equal(s.red, false, s.text); return s; };
const pathOf = (s) => /picture: (.*)$/m.exec(s.text)[1];
before(async () => {
  root = await toy({ 'shots/.gdignore': '', 'thing.tscn': THING, 'flag.tscn': FLAG, 'bad.tscn': '[gd_scene format=3]\n\n[ext_resource type="Script" path="res://bad.gd" id="1"]\n\n[node name="Bad" type="Node2D"]\nscript = ExtResource("1")\n', 'bad.gd': 'extends Node2D\nfunc _ready() -> void:\n\tpush_error("no lamp")\n' });
  a = await app('old');
});
after(async () => {
  await a.end();
  assert.equal(running(root).length, 0, 'no game is left');
});

test('a scene without a camera gets one, small things are enlarged, and errors are told', async () => {
  const flag = await good('scene', { scene: 'flag.tscn', to: 'shots/flag.png' });
  assert.match(flag.text, /about (19|2[0-2]) x (39|4[0-2]).*shown 3\.0 times/);
  assert.equal(flag.content[1].type, 'image');
  assert.match((await good('scene', { scene: 'thing.tscn', view: 'front', to: 'shots/thing.png' })).text, /Seen from front, with a light of ours.*Vector3\(2, 1, 1\)/);
  const bad = await look('scene', { scene: 'bad.tscn' });
  assert.ok(bad.red);
  assert.match(bad.text, /bad\.gd:3 {2}no lamp/);
  assert.match((await look('scene', { scene: 'fla.tscn' })).text, /no file fla\.tscn/);
});

const DOT = (at) => `[gd_scene format=3]\n\n[node name="Dot" type="Node2D"]\n\n[node name="A" type="Polygon2D" parent="."]\nposition = Vector2(${at})\ncolor = Color(1, 0.8, 0, 1)\npolygon = PackedVector2Array(0, 0, 4, 0, 4, 4, 0, 4)\n`;

test('a thing of a few pixels in a large window is found and enlarged, also far from the middle', async () => {
  const big = await toy({ 'project.godot': project().replace(/window\/.*\n/g, '').replace('[display]\n', '[display]\n\nwindow/size/viewport_width=1280\nwindow/size/viewport_height=720\n'), 'dot.tscn': DOT('101, 77'), 'far.tscn': DOT('-3001, 20').replace('0, 0, 4, 0, 4, 4, 0, 4', '0, 0, 31, 0, 31, 31, 0, 31'), 'none.tscn': '[gd_scene format=3]\n\n[node name="None" type="Node2D"]\n' });
  const see = async (scene) => { const s = await a.call('look', { op: 'scene', project: big, scene }); assert.equal(s.red, false, s.text); return s; };
  const dot = await see('dot.tscn');
  assert.match(dot.text, /^Its drawn part is about 4 x 4, from 101, 77; shown 16\.0 times as large\./);
  const { value } = await job('compare.gd', { a: pathOf(dot), b: pathOf(await see('none.tscn')), to: join(root, 'shots/dot.png') });
  assert.deepEqual(value.box, [608, 328, 64, 64], 'in the middle of the picture');
  assert.match((await see('far.tscn')).text, /^Its drawn part is about 31 x 31, from -3001, 20; shown 16\.0 times/);
  assert.match((await see('none.tscn')).text, /^Nothing is drawn within 1280 x 720 round its middle, and nothing large within 40960 x 23040\./);
});

test('two pictures asked for at once share neither their saves nor their file', async () => {
  const ctx = { project: root };
  assert.equal(new Set(Array.from({ length: 50 }, () => pictureFile(ctx, undefined, 'shot'))).size, 50);
  put(join(root, 'alone.gd'), 'extends Control\nfunc _physics_process(_d: float) -> void:\n\tif Engine.get_physics_frames() % 10 == 0:\n\t\tif FileAccess.file_exists("user://me.txt") and FileAccess.get_file_as_string("user://me.txt") != str(OS.get_process_id()):\n\t\t\tpush_error("not alone")\n\t\tFileAccess.open("user://me.txt", FileAccess.WRITE).store_string(str(OS.get_process_id()))\n');
  put(join(root, 'alone.tscn'), '[gd_scene format=3]\n\n[ext_resource type="Script" path="res://alone.gd" id="1"]\n\n[node name="Alone" type="Control"]\nscript = ExtResource("1")\n');
  await good('scene', { scene: 'alone.tscn' });                              // imported before the race
  await Promise.all([1, 2].map(() => good('scene', { scene: 'alone.tscn', steps: 600 })));
});

test('two pictures are compared: how much, where, and a picture of it', async () => {
  assert.match((await good('compare', { a: 'shots/flag.png', b: 'shots/flag.png' })).text, /No difference/);
  const two = await good('compare', { a: 'shots/flag.png', b: 'shots/thing.png', to: 'shots/both.png' });
  assert.match(two.text, /[\d.]+ % of the picture differs, all within \d+ x \d+ px/);
  const [w] = [readFileSync(join(root, 'shots/both.png')).readUInt32BE(16)];
  assert.ok(w > 1200 && w <= 1560);
  assert.match((await good('compare', { a: pathOf(await good('scene', { scene: 'flag.tscn' })), b: 'shots/flag.png' })).text, /No difference/, 'the same scene twice gives the same picture, and our own notes may be read');
  assert.ok((await look('compare', { a: '/etc/passwd', b: 'shots/flag.png' })).red);
  assert.ok((await look('compare', { a: 'main.gd', b: 'shots/flag.png' })).red);
});

test('without the kit look it says what to do; with it a move is filmed', { skip: !inStudio && 'the kits lie in the studio' }, async () => {
  assert.match((await look('moves')).text, /no kit\/look.*kit_add kit=look/);
  for (const kit of ['look', 'test']) cpSync(join(STUDIO, 'proof/arcade/kit', kit), join(root, 'kit', kit), { recursive: true });
  put(join(root, 'tools/look_stage.gd'), 'extends Node2D\nvar t: int = -1\nvar body := Polygon2D.new()\nfunc _init() -> void:\n\tadd_to_group("look")\n\tposition = Vector2(160, 120)\n\tbody.polygon = PackedVector2Array([Vector2(-8, -40), Vector2(8, -40), Vector2(8, 0), Vector2(-8, 0)])\n\tadd_child(body)\nfunc _physics_process(_d: float) -> void:\n\tif t >= 0:\n\t\tt += 1\n\t\tbody.rotation = sin(t * 0.2) * 0.4\nfunc look_moves() -> Array[String]: return ["wave", "bow"]\nfunc look_play(_move: String) -> void: t = 0\nfunc look_body() -> CanvasItem: return body\nfunc look_points() -> Dictionary: return {}\n');
  assert.match((await good('moves')).text, /^moves: wave bow/);
  const film = await good('move', { move: ['wave'] });
  assert.equal(pathOf(film), join(root, 'look_film/wave/film.png'));
  assert.ok(existsSync(join(root, 'look_film/wave/facts.json')));
  assert.deepEqual(readdirSync(join(root, 'look_film')).filter((f) => /cuts|movie/.test(f)), []);
  const none = await look('move', { move: ['jmp'] });
  assert.ok(none.red);
  assert.match(none.text, /no move 'jmp', only: wave bow/);
});

test('a movie with sound is an mp4', { skip: !ffmpeg() && 'no ffmpeg here' }, async () => {
  const film = await good('movie', { seconds: 0.5, do: ['hold go_right'], to: 'shots/a.mp4' });
  assert.match(film.text, /0\.5 seconds with sound/);
  assert.ok(statSync(join(root, 'shots/a.mp4')).size > 2000);
  assert.equal(readFileSync(join(root, 'shots/a.mp4')).subarray(4, 8).toString(), 'ftyp');
});
