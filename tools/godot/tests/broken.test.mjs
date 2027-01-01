// project broken: links between files, read as texts and tried in Godot, and files that nothing leads to.
import assert from 'node:assert/strict';
import { readdirSync, renameSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { copyIn, kitsOf, KITS, withNeeds } from '../lib/kits.mjs';
import { STUDIO, cli, folder, inStudio, starter } from './helper.mjs';
import { world } from './world.mjs';

const MAIN = 'extends Node2D\n# load("res://old.png") was here\nconst PIC: Texture2D = preload("sheet.png")\nvar levels: Array = [1, 2]\nfunc _ready() -> void:\n\tvar w := Weapon.new()\n\tload("res://level/%d.tres" % w.damage)\n\tif ResourceLoader.exists("res://maybe.tres"):\n\t\tprint("#", w)\n';
const LEVEL = '[gd_resource type="Resource" format=3 uid="uid://clevel0000001"]\n\n[resource]\n';

async function game() {
  const w = await world({ 'main.gd': MAIN, 'level/1.tres': LEVEL, 'spare.gd': 'extends Node\n', 'tests/test_a.gd': 'extends Node\n' });
  await w.good('scene', 'edit', { path: 'room.tscn', steps: [{ do: 'attach', node: '.', script: 'main.gd' }] });
  await w.good('project', 'set', { name: 'application/run/main_scene', value: 'res://room.tscn' });
  return w;
}

test('a good game: nothing broken, and only what nobody uses is told', async () => {
  const w = await game();
  const said = await w.good('project', 'broken');
  assert.match(said, /^\d+ files, \d+ links, \d+ files loaded: none broken\nnothing leads to these 1, [^\n]*:\n {2}spare\.gd$/);
});

test('files that are gone or do not load, uids that nobody has, and leftovers', async () => {
  const w = await game();
  const put = (path, change) => writeFileSync(join(w.root, path), change(w.read(path)));
  rmSync(join(w.root, 'weapon.gd'));
  renameSync(join(w.root, 'hero.tscn'), join(w.root, 'level/held.tscn'));
  put('game.gd', (t) => `${t}func more() -> void:\n\tget_tree().change_scene_to_file("res://no.tscn")\n\tvar a: String = "res://art/none.png"\n`);
  put('spare.gd', () => 'extends Node\nvar x: int = "text"\n');
  put('main.gd', (t) => `${t}\tload("res://spare.gd")\n\tload("uid://cnobody000001")\n`.replace('\tvar w := Weapon.new()\n', '').replace('w.damage', '1').replace(', w)', ')'));
  put('room.tscn', (t) => t.replace('path="res://hero.tscn"', 'uid="uid://chero0000001" path="res://hero.tscn"').replace('path="res://main.gd"', 'uid="uid://cwrong0000001" path="res://main.gd"'));
  const r = await w.ask('project', 'broken');
  assert.equal(r.code, 1, r.text);
  for (const words of [
    /BROKEN game\.gd:5 {2}res:\/\/no\.tscn is gone/, /BROKEN main\.gd:\d+ {2}uid:\/\/cnobody000001 is gone/, /BROKEN spare\.gd {2}can not be loaded: res:\/\/spare\.gd:2/,
    /look at: game\.gd:6 {2}names res:\/\/art\/none\.png/, /look at: weapon\.gd\.uid {2}is left over/, /look at: room\.tscn:\d+ {2}res:\/\/hero\.tscn is now level\/held\.tscn/,
    /look at: room\.tscn:\d+ {2}nobody has uid:\/\/cwrong0000001/, /BROKEN hero\.gd {2}can not be loaded: [^\n]*Weapon/,
  ]) assert.match(r.text, words);
  assert.ok(!/old\.png|maybe\.tres|level\/%d/.test(r.text), 'no comment, no name that the code looks for itself');
});

test('a file that the code asks for first is no fault; preload needs it at once', async () => {
  const w = await world({
    'asks.gd': 'extends Node\nfunc a() -> void:\n\tif not ResourceLoader.exists("res://free/a.gd"):\n\t\treturn\n\tprint(load("res://free/a.gd"))\nfunc b() -> bool:\n\treturn FileAccess.file_exists("res://free/b.gd")\nfunc c() -> void:\n\tprint(load("res://free/b.gd"))\n\tprint(load("res://free/c.gd"))\n',
    'at_once.gd': 'extends Node\nfunc a() -> void:\n\tif ResourceLoader.exists("res://free/d.gd"):\n\t\tprint(preload("res://free/d.gd"))\n',
  });
  const r = await w.ask('project', 'broken');
  assert.deepEqual([...r.text.matchAll(/BROKEN (\S+)  (\S+) is gone/g)].map((m) => m.slice(1)), [['asks.gd:10', 'res://free/c.gd'], ['at_once.gd:4', 'res://free/d.gd']], r.text);
  assert.match(r.text, /look at: asks\.gd:9 {2}loads res:\/\/free\/b\.gd, and that is not there; line 7 asks whether it is\n/);
  assert.ok(!r.text.includes('free/a.gd'), r.text);
});

test('a kit has only what the game can not do without: a file that is gone; an own script says its own line', async () => {
  const w = await world({
    'kit/low/kit.json': '{}', 'kit/low/low.gd': 'extends Node\nconst STAGES: Array[String] = ["res://low_stage.gd"]\nfunc a() -> void:\n\tprint(load("res://kit/low/lost.gd"))\n', 'kit/own/own.gd': 'extends Node\n',
    'art/cap.gltf': '{"asset": {"version": "2.0"}, "images": [{"uri": "cap.png"}, {"uri": "../sheet.png"}]}',
    'boom.gd': 'extends Node\nvar y: int = 1\nvar x =\n', 'far.gd': 'extends Node\nconst P := preload("res://boom.gd")\n', 'near.gd': 'extends Node\nfunc a() -> void:\n\tprint(load("res://far.gd"))\n',
  });
  await w.good('project', 'autoload_set', { name: 'Boom', path: 'boom.gd' });
  const r = await w.ask('project', 'broken');
  assert.match(r.text, /BROKEN kit\/low\/low\.gd:4 {2}res:\/\/kit\/low\/lost\.gd is gone\n/);
  assert.match(r.text, /BROKEN art\/cap\.gltf {2}res:\/\/art\/cap\.png is gone\n/, 'a model without its picture is white');
  assert.match(r.text, /BROKEN boom\.gd {2}can not be loaded: res:\/\/boom\.gd:3 {2}Parse Error: Expected expression/, 'an autoload is read before we hear anything');
  assert.match(r.text, /\n {2}kit\/own\/own\.gd(\n|$)/, 'no kit.json, so it is a folder like others');
  assert.ok(!/low_stage|\n {2}kit\/low\/low\.gd/.test(r.text), r.text);
  assert.match(await w.no(1, /boom\.gd/, 'scene', 'edit', { path: 'room.tscn', steps: [{ do: 'attach', node: 'Lamp', script: 'boom.gd' }] }), /has a mistake, mend it first: res:\/\/boom\.gd:3 {2}Parse Error/);
});

test('a new game of every kind is not broken', { skip: !inStudio && 'the studio is not here' }, () => {
  for (const kind of readdirSync(join(STUDIO, 'starters'), { withFileTypes: true }).filter((e) => e.isDirectory()).map((e) => e.name)) {
    const root = join(folder(), kind), { kits, whole } = starter(kind, root);
    for (const kit of withNeeds(kitsOf(STUDIO), kits)) copyIn(join(STUDIO, KITS, kit), join(root, 'kit', kit));
    const got = cli(['project', 'broken'], { cwd: root });
    // A whole small project of ours may keep the script that makes its sounds: it is run by hand, so nothing leads to it. Nothing else may be spare.
    assert.match(whole ? got.text.replace(/\nnothing leads to these 1,[^\n]*\n {2}sound\/make_sounds\.gd$/, '') : got.text, /none broken$/, kind);
    assert.equal(got.code, 0);
  }
});
