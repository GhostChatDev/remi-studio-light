// A model file (.glb) inside a scene. It is no text, so its nodes, values and animations are asked from Godot.
import assert from 'node:assert/strict';
import test from 'node:test';
import { changed, world } from './world.mjs';

// A body with a hat and an animation "nod", written by Godot itself.
const MAKE = `var rig := Node3D.new()
rig.name = "Rig"
var body := MeshInstance3D.new()
body.name = "Body"
body.mesh = BoxMesh.new()
rig.add_child(body)
var hat := MeshInstance3D.new()
hat.name = "Hat"
hat.mesh = PrismMesh.new()
hat.position.y = 1.0
body.add_child(hat)
var player := AnimationPlayer.new()
player.name = "AnimationPlayer"
rig.add_child(player)
var nod := Animation.new()
nod.length = 0.5
nod.track_set_path(nod.add_track(Animation.TYPE_ROTATION_3D), "Body")
nod.rotation_track_insert_key(0, 0.0, Quaternion.IDENTITY)
nod.rotation_track_insert_key(0, 0.5, Quaternion(Vector3.RIGHT, 0.5))
var all := AnimationLibrary.new()
all.add_animation("nod", nod)
player.add_animation_library("", all)
for n: Node in [body, hat, player]:
	n.owner = rig
var state := GLTFState.new()
var doc := GLTFDocument.new()
doc.append_from_scene(rig, state)
doc.write_to_filesystem(state, "res://rig.glb")
rig.free()
return FileAccess.file_exists("res://rig.glb")`;

test('a model is put into a scene, changed inside, looked at and checked', async () => {
  const w = await world();
  assert.equal(await w.godot(MAKE), true);
  await w.good('scene', 'new', { path: 'yard.tscn', type: 'Node3D', name: 'Yard', steps: [
    { do: 'instance', scene: 'rig.glb', name: 'Knight', set: { position: [1, 0, 0] } },
    { do: 'set', node: 'Knight/Body/Hat', set: { visible: false, position: [0, 1.5, 0] } },
    { do: 'add', type: 'OmniLight3D', name: 'Lamp', in: 'Knight/Body', set: { light_color: '#ffcc88' } },
  ] });
  assert.match(await w.good('scene', 'tree', { path: 'yard.tscn', inside: true }), /^Yard {2}Node3D\n {2}Knight {2}Node3D {2}scene=rig\.glb\n {4}Body {2}MeshInstance3D\n {6}Hat {2}MeshInstance3D {2}\(changed here: transform, visible\)\n {6}Lamp {2}OmniLight3D\n {4}AnimationPlayer {2}AnimationPlayer$/);
  assert.equal(await w.good('scene', 'tree', { path: 'yard.tscn' }), 'Yard  Node3D\n  Knight  Node3D  scene=rig.glb\n    Body/Hat  MeshInstance3D  (changed here: transform, visible)\n    Body/Lamp  OmniLight3D\n[2 nodes inside instances not shown: inside=true]', 'a node below one that is not shown says its way');
  assert.match(await w.good('scene', 'get', { path: 'yard.tscn', node: 'Knight/Body/Hat' }), /MeshInstance3D[\s\S]*position = \(0\.0, 1\.5, 0\.0\)[\s\S]*visible = false\n[\s\S]*mesh = ArrayMesh[^\n]*\(from another scene\)/);
  assert.match(await w.good('scene', 'check', { path: 'yard.tscn' }), /none broken$/);
  assert.deepEqual(await w.godot(`var y: Node = load("res://yard.tscn").instantiate()
var hat: Node3D = y.get_node("Knight/Body/Hat")
return [y.get_node("Knight").position.x, hat.visible, hat.position.y, hat.mesh != null, y.get_node("Knight/Body/Lamp").light_color.to_html(false)]`), [1, false, 1.5, true, 'ffcc88']);
  const before = w.read('yard.tscn');
  await w.good('scene', 'edit', { path: 'yard.tscn', steps: [{ do: 'set', node: 'Knight/Body/Hat', set: { visible: null } }] });
  assert.deepEqual(changed(before, w.read('yard.tscn')), { out: ['visible = false'], in: [] });
  await w.no(1, /MeshInstance3D has no "colour"/, 'scene', 'edit', { path: 'yard.tscn', steps: [{ do: 'set', node: 'Knight/Body', set: { colour: 'red' } }] });
});

test('the animations of a model are listed, moved around and checked', async () => {
  const w = await world({ 'yard.gd': 'extends Node3D\nfunc _ready() -> void:\n\t$Knight/AnimationPlayer.play("nod")\n\t$Knight/AnimationPlayer.play("jump")\n' });
  assert.equal(await w.godot(MAKE), true);
  await w.good('scene', 'new', { path: 'yard.tscn', type: 'Node3D', name: 'Yard', steps: [{ do: 'instance', scene: 'rig.glb', name: 'Knight' }, { do: 'attach', node: '.', script: 'yard.gd' }] });
  assert.match(await w.good('animation', 'list', { path: 'yard.tscn' }), /^Knight\/AnimationPlayer\n {2}nod {2}0\.5 s {2}1 track of the model {3}\(in rig\.glb\)$/);
  await w.no(1, /nod lies in res:\/\/rig\.glb, and that is no text/, 'animation', 'get', { path: 'yard.tscn', name: 'nod' });
  await w.no(1, /lie in res:\/\/rig\.glb, which is no text; add an AnimationPlayer of your own/, 'animation', 'make', { path: 'yard.tscn', player: 'Knight/AnimationPlayer', name: 'rise', tracks: [{ node: 'Knight', prop: 'visible', keys: [[0, true]] }] });
  assert.match(await w.good('animation', 'make', { path: 'yard.tscn', name: 'rise', tracks: [{ node: 'Knight/Body/Hat', prop: 'position:y', keys: [[0, 1], [0.3, 2]] }] }), /got one: AnimationPlayer/);
  const said = await w.good('animation', 'check', { path: 'yard.tscn' });
  assert.match(said, /^1 animation in 1 scene, none broken\n[\s\S]*yard\.gd:4 plays "jump" on Knight\/AnimationPlayer, which has only: nod$/);
});
