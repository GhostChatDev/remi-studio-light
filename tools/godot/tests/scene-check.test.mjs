// The tool scene: looking (tree, get) reads text only; check finds what is broken and says nothing about what is well.
import assert from 'node:assert/strict';
import { mkdirSync, renameSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { changed, world } from './world.mjs';

test('tree and get: all nodes, what an instance changed, script variables that are not set', async () => {
  const w = await world();
  assert.equal(await w.good('scene', 'tree', { path: 'room.tscn' }), `Room  Node2D
  Hero  CharacterBody2D  scene=hero.tscn  script=hero.gd  groups=heroes
    Body  Sprite2D  (changed here: modulate)
  Lamp  PointLight2D
[4 nodes inside instances not shown: inside=true]`);
  assert.match(await w.good('scene', 'tree', { path: 'room.tscn', inside: true }), /\n {4}Zone {2}Area2D\n {6}Edge {2}CollisionShape2D\n/);
  assert.match(await w.good('scene', 'tree', { path: 'hero.tscn', depth: 0 }), /^Hero .*\n {2}\.\.\. 4 more below\nsignals:\n {2}Zone {2}body_entered -> \. {2}on_hit\(\)$/);
  assert.equal(await w.good('scene', 'tree', { path: 'room.tscn', match: 'collisionshape' }), 'Hero/Shape  CollisionShape2D  %\nHero/Zone/Edge  CollisionShape2D');
  const hero = await w.good('scene', 'get', { path: 'room.tscn', node: 'Hero' });
  assert.match(hero, /position = Vector2\(40, 80\)\n/);
  assert.match(hero, /speed = 120\.0 {3}\(from another scene\)/);
  assert.match(hero, /not set here:\n {2}@export var kind: Kind = Kind\.WOOD\n/);
  assert.ok(!hero.includes('var speed'), 'the other scene sets it');
  assert.match(await w.good('scene', 'get', { path: 'hero.tscn', node: '%Shape' }), /shape = CircleShape2D\{radius = 6\.0\}/);
  assert.match(await w.good('scene', 'get', { path: 'hero.tscn', node: 'Moves', prop: 'libraries/' }), /Vector2\(0, -9\)/);
  await w.no(1, /no node "Hreo"\. Like it: Hero/, 'scene', 'get', { path: 'room.tscn', node: 'Hreo' });
});

test('check: good scenes are good', async () => {
  const w = await world();
  assert.match(await w.good('scene', 'check'), /^2 scenes, none broken$/);
});

test('check finds what is gone: files, scripts, methods, signals, values, nodes, scenes', async () => {
  const w = await world({
    'part.tscn': '[gd_scene format=3]\n\n[node name="Part" type="Node2D"]\n\n[node name="Arm" type="Node2D" parent="."]\n',
    'mistake.gd': 'extends Node2D\nfunc x() -> void:\n\tvar a: int = "text"\n',
    'fine.gd': 'extends Area2D\nsignal opened\n@export var target: Node2D\nfunc on_two(_a: int, _b: int) -> void:\n\tpass\n',
    'bad.tscn': `[gd_scene format=3]

[ext_resource type="Script" path="res://gone.gd" id="1"]
[ext_resource type="Texture2D" path="res://gone.png" id="2"]
[ext_resource type="Script" path="res://mistake.gd" id="3"]
[ext_resource type="Script" path="res://fine.gd" id="4"]
[ext_resource type="PackedScene" path="res://part.tscn" id="5"]
[ext_resource type="PackedScene" path="res://gone.tscn" id="6"]

[node name="Bad" type="Node2D"]

[node name="A" type="Sprite2D" parent="."]
texture = ExtResource("2")
script = ExtResource("1")

[node name="B" type="Node2D" parent="."]
script = ExtResource("3")

[node name="C" type="Area2D" parent="." node_paths=PackedStringArray("target")]
script = ExtResource("4")
old_speed = 5
target = NodePath("../Nobody")

[node name="Lost" type="Node2D" parent="Nowhere"]

[node name="Part" parent="." instance=ExtResource("5")]

[node name="Leg" parent="Part" index="0"]
visible = false

[node name="Ghost" parent="." instance=ExtResource("6")]

[node name="Zone" type="Area2D" parent="."]

[node name="Box" type="CollisionShape2D" parent="Zone"]

[connection signal="opened" from="C" to="C" method="on_gone"]
[connection signal="closed" from="C" to="C" method="on_two"]
[connection signal="body_entered" from="C" to="C" method="on_two"]
[connection signal="opened" from="C" to="Away" method="on_two"]
`,
  }, { fresh: true });
  const said = await w.no(1, /^1 scene, 1 broken\nbad\.tscn\n/, 'scene', 'check', { path: 'bad.tscn' });
  for (const line of [
    /BROKEN res:\/\/gone\.gd is gone \(A\)/, /BROKEN res:\/\/gone\.png is gone \(A\)/, /BROKEN res:\/\/gone\.tscn is gone \(Ghost\)/,
    /BROKEN res:\/\/mistake\.gd has a mistake, mend it first: .*String.*int/, /C has no "old_speed" any more/, /C: target points to \.\.\/Nobody, and nothing is there/,
    /Nowhere\/Lost: its parent Nowhere is gone/, /Part\/Leg was changed here, but the scene it came from has it no more/,
    /signal opened from C to on_gone of C: the method is gone from res:\/\/fine\.gd/, /signal closed from C .*no such signal/, /signal body_entered from C .*gives 1 value, but on_two takes 2/, /to on_two of Away: there is no node Away/,
    /look at: Zone\/Box has no shape/,
  ]) assert.match(said, line);
  assert.equal(said.match(/BROKEN/g).length, 12, said);
  rmSync(join(w.root, 'bad.tscn'));
  assert.match(await w.good('scene', 'check', { match: 'part*' }), /^1 scene, none broken$/);
});

test('check: the animations in the older form of Godot 4.0 to 4.4 are alive, and other old names are not', async () => {
  const w = await world();
  writeFileSync(join(w.root, 'hero.tscn'), w.read('hero.tscn').replace('libraries/ = SubResource("AnimationLibrary_a")', 'libraries = {\n"": SubResource("AnimationLibrary_a")\n}\nplayback_way = 1'));
  assert.deepEqual(await w.godot('var h: Node = load("res://hero.tscn").instantiate()\nreturn Array(h.get_node("Moves").get_animation_list())'), ['walk']);
  const said = await w.no(1, /BROKEN Moves has no "playback_way" any more/, 'scene', 'check', { path: 'hero.tscn' });
  assert.equal(said.match(/BROKEN/g).length, 1, said);
});

test('check: a path that leaves the scene can be right where the scene is put in', async () => {
  const w = await world({ 'eye.tscn': `[gd_scene format=3]

[node name="Eye" type="Node3D"]

[node name="Far" type="RemoteTransform3D" parent="."]
remote_path = NodePath("../../Camera")

[node name="Near" type="RemoteTransform3D" parent="."]
remote_path = NodePath("../Camera")

[node name="Mesh" type="MeshInstance3D" parent="."]
skeleton = NodePath("../..")
` });
  const said = await w.no(1, /BROKEN Near: remote_path points to \.\.\/Camera, and nothing is there\n {2}look at: Far: remote_path points to \.\.\/\.\.\/Camera, outside of this scene/, 'scene', 'check', { path: 'eye.tscn' });
  assert.ok(!/skeleton/.test(said), said);
});

test('a file that was moved is found by its uid, as Godot does; one that is gone is told once', async () => {
  const w = await world();
  await w.good('animation', 'make', { path: 'room.tscn', name: 'wave', tracks: [{ node: 'Hero/Body', prop: 'rotation', keys: [[0, 0], [0.2, 1]] }] });
  writeFileSync(join(w.root, 'room.tscn'), w.read('room.tscn').replace('path="res://hero.tscn"', 'uid="uid://chero0000001" path="res://hero.tscn"'));
  mkdirSync(join(w.root, 'level'));
  renameSync(join(w.root, 'hero.tscn'), join(w.root, 'level/held.tscn'));
  assert.match(await w.good('scene', 'tree', { path: 'room.tscn' }), /\n {2}Hero {2}CharacterBody2D {2}scene=level\/held\.tscn/);
  assert.match(await w.good('animation', 'list', { path: 'room.tscn', player: 'Hero/Moves' }), /walk/);
  assert.match(await w.good('scene', 'check', { path: 'room.tscn' }), /^1 scene, none broken\nroom\.tscn\n {2}look at: res:\/\/hero\.tscn is now res:\/\/level\/held\.tscn[^\n]*$/);
  const before = w.read('room.tscn');
  await w.good('scene', 'edit', { path: 'room.tscn', steps: [{ do: 'set', node: 'Hero', set: { speed: 50 } }, { do: 'instance', scene: 'level/held.tscn', name: 'Twin' }] });
  assert.deepEqual(changed(before, w.read('room.tscn')).in.filter((l) => l && !/^speed = 50\.0$|^\[node name="Twin"/.test(l)), [], 'the twin uses the line that is there');
  rmSync(join(w.root, 'level/held.tscn'));
  const said = await w.no(1, /BROKEN res:\/\/hero\.tscn is gone \(Hero, Twin\)/, 'scene', 'check', { path: 'room.tscn' });
  assert.equal(said.match(/BROKEN/g).length, 1, said);
  await w.good('animation', 'check', { path: 'room.tscn' });
});
