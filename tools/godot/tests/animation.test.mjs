// The tool animation: tracks with checked nodes, types and methods; what get says, make takes; and what the scene lost is found.
import assert from 'node:assert/strict';
import test from 'node:test';
import { changed, wav, world } from './world.mjs';

const DOOR = [
  { node: 'Hero/Body', prop: 'position', keys: [[0, [0, -8]], [0.2, [0, -12], 'out'], [0.4, [0, -8]]] },
  { node: 'Hero/Body', prop: 'modulate:a', keys: [[0, 1], [0.4, 0.5]], smooth: true },
  { node: 'Hero/Body', prop: 'frame', keys: [[0, 0], [0.2, 1]] },
  { node: 'Hero', prop: 'kind', keys: [[0, 'iron']] },
  { node: 'Hero', call: [[0.1, 'on_more', [null, 2]], [0.4, 'show']] },
  { node: 'Snd', sound: [[0.1, 'res://step.wav']] },
  { node: 'Lamp', prop: 'energy', bezier: [[0, 1, [0, 0], [0.1, 0]], [0.4, 2, [-0.1, 0], [0, 0]]] },
  { node: 'Hero/Moves', play: [[0, 'walk']] },
];
const STEP = { 'step.wav': wav(0.05, (t) => Math.sin(t * 3000) / 2) };

test('list and get: what the player has, in words of the scene', async () => {
  const w = await world();
  assert.match(await w.good('animation', 'list', { path: 'room.tscn' }), /^Hero\/Moves\n {2}walk {2}0\.4 s {2}Hero\/Body:position {3}\(in hero\.tscn\)$/);
  assert.deepEqual(JSON.parse(await w.good('animation', 'get', { path: 'hero.tscn', name: 'walk' })), { name: 'walk', length: 0.4, loop: 'no', tracks: [{ node: 'Body', prop: 'position', keys: [[0, [0, -8]], [0.2, [0, -9]]] }] });
  await w.no(1, /Moves has no animation "wlk"; it has: walk/, 'animation', 'get', { path: 'hero.tscn', name: 'wlk' });
});

test('make: a player where there is none, every kind of track, and get says the same again', async () => {
  const w = await world(STEP, { fresh: true });
  await w.good('scene', 'edit', { path: 'room.tscn', steps: [{ do: 'add', type: 'AudioStreamPlayer', name: 'Snd' }] });
  const before = w.read('room.tscn');
  assert.match(await w.good('animation', 'make', { path: 'room.tscn', name: 'show', loop: 'pingpong', tracks: DOOR }), /"show" is in room\.tscn, AnimationPlayer\.\nNote: the scene had no AnimationPlayer of its own/);
  assert.deepEqual(changed(before, w.read('room.tscn')).out, []);
  const said = JSON.parse(await w.good('animation', 'get', { path: 'room.tscn', name: 'show' }));
  assert.deepEqual([said.length, said.loop], [0.4, 'pingpong']);
  assert.deepEqual(said.tracks.map((t) => ({ ...t, ...(t.prop === 'kind' ? { keys: [[0, 'iron']] } : {}) })), DOOR);
  assert.deepEqual(await w.godot(`var room: Node = load("res://room.tscn").instantiate()
root.add_child(room)
var p: AnimationPlayer = room.get_node("AnimationPlayer")
var a := p.get_animation("show")
p.play("show")
p.seek(0.2, true)
return [a.get_track_count(), room.get_node("Hero/Body").position.y, room.get_node("Hero/Body").frame, room.get_node("Hero").kind, a.track_get_key_value(5, 0).stream.get_length() > 0, a.value_track_get_update_mode(2), a.track_get_path(0)]`), [8, -12, 1, 1, true, 1, 'Hero/Body:position']);
  const again = w.read('room.tscn');
  assert.match(await w.good('animation', 'set', { path: 'room.tscn', name: 'show', tracks: said.tracks }), /was already so/);
  assert.equal(w.read('room.tscn'), again);
});

test('set, remove: only what is said changes', async () => {
  const w = await world({ 'say.gd': 'extends Node\nfunc go() -> void:\n\t$Hero/Moves.play("walk")\n' });
  const before = w.read('hero.tscn');
  await w.good('animation', 'set', { path: 'hero.tscn', name: 'walk', loop: 'yes' });
  assert.deepEqual(changed(before, w.read('hero.tscn')), { out: [], in: ['loop_mode = 1'] });
  assert.match(await w.good('animation', 'set', { path: 'hero.tscn', name: 'walk', loop: true }), /was already so/, 'true is yes, as in resource frames');
  await w.good('animation', 'set', { path: 'hero.tscn', name: 'walk', loop: false });
  assert.equal(w.read('hero.tscn'), before);
  await w.good('animation', 'set', { path: 'hero.tscn', name: 'walk', loop: 'no', tracks: [{ node: 'Body', prop: 'position', keys: [[0, [0, -8]], [0.3, [0, -9]]] }, { node: 'Body', prop: 'visible', keys: [[0, true]] }] });
  assert.match(w.read('hero.tscn'), /"times": PackedFloat32Array\(0, 0\.3\)[\s\S]*tracks\/1\/path = NodePath\("Body:visible"\)[\s\S]*"update": 1/);
  await w.good('animation', 'remove', { path: 'hero.tscn', name: 'walk', track: 'Body:visible' });
  await w.good('animation', 'set', { path: 'hero.tscn', name: 'walk', tracks: [{ node: 'Body', prop: 'position', keys: [[0, [0, -8]], [0.2, [0, -9]]] }] });
  assert.equal(w.read('hero.tscn'), before, 'there and back again is the same file');
  await w.good('animation', 'make', { path: 'hero.tscn', name: 'hit', length: 0.1, tracks: [] });
  await w.good('animation', 'set', { path: 'hero.tscn', name: 'walk', to: 'go' });
  assert.match(w.read('hero.tscn'), /_data = \{\n&"go": SubResource\("Animation_walk"\),\n&"hit": SubResource\("Animation_\w+"\)\n\}/);
  assert.match(await w.good('animation', 'list', { path: 'hero.tscn' }), /^Moves\n {2}go {2}0\.4 s {2}Body:position\n {2}hit {2}0\.1 s {2}no tracks$/);
  await w.good('animation', 'remove', { path: 'hero.tscn', name: 'hit' });
  assert.ok(!/&"hit"/.test(w.read('hero.tscn')));
  assert.match(await w.good('animation', 'list', { path: 'room.tscn' }), /^Hero\/Moves\n {2}go {2}0\.4 s {2}Hero\/Body:position {3}\(in hero\.tscn\)$/);
});

test('a library in a file of its own, for many scenes', async () => {
  const w = await world();
  const jump = { path: 'moves.tres', name: 'jump', scene: 'hero.tscn', tracks: [{ node: 'Body', prop: 'scale', keys: [[0, [1, 1]], [0.1, [0.8, 1.2]]] }] };
  await w.good('animation', 'make', jump);
  await w.good('scene', 'edit', { path: 'hero.tscn', steps: [{ do: 'set', node: 'Moves', set: { 'libraries/more': 'moves.tres' } }] });
  assert.match(await w.good('animation', 'list', { path: 'hero.tscn' }), /walk[^\n]*\n {2}more\/jump {2}0\.1 s {2}Body:scale {3}\(in moves\.tres\)/);
  assert.deepEqual(await w.godot('var h: Node = load("res://hero.tscn").instantiate()\nreturn Array(h.get_node("Moves").get_animation_list())'), ['more/jump', 'walk']);
  await w.no(1, /more\/jump lies in res:\/\/moves\.tres, change it there: path=moves\.tres scene=hero\.tscn/, 'animation', 'set', { path: 'hero.tscn', name: 'more/jump', loop: 'yes' });
  await w.no(1, /walk lies in res:\/\/hero\.tscn, change it there: path=hero\.tscn/, 'animation', 'set', { path: 'room.tscn', name: 'walk', loop: 'yes' });
  await w.no(1, /there is an animation "jump" already/, 'animation', 'make', jump);
  await w.good('animation', 'make', { ...jump, over: true, loop: 'yes' });
  await w.no(1, /Body has no "scael"\. Like it: scale/, 'animation', 'make', { ...jump, name: 'b', tracks: [{ node: 'Body', prop: 'scael', keys: [[0, [1, 1]]] }] });
});

test('mistakes are told before anything is written', async () => {
  const w = await world();
  const before = w.read('room.tscn');
  const no = (says, track, more = {}) => w.no(1, says, 'animation', 'make', { path: 'room.tscn', player: '', name: 'x', tracks: [track], ...more });
  const pos = (keys) => ({ node: 'Lamp', prop: 'position', keys });
  await w.no(1, /the animations of Hero\/Moves lie in another file, make it there: res:\/\/hero\.tscn/, 'animation', 'make', { path: 'room.tscn', player: 'Hero/Moves', name: 'x', tracks: [pos([[0, [0, 0]]])] });
  await w.good('scene', 'edit', { path: 'room.tscn', steps: [{ do: 'add', type: 'AnimationPlayer', name: 'Show' }] });
  const player = { player: 'Show' };
  await no(/track 1 \(Lmp\): there is no node "Lmp"\. Like it: Lamp/, { node: 'Lmp', prop: 'position', keys: [[0, [0, 0]]] }, player);
  await no(/track 1 \(Lamp:position\): at 0: 5 does not fit; it is Vector2, like \[1, 2\]/, pos([[0, 5]]), player);
  await no(/a key at 2 lies outside of the length 1/, pos([[0, [0, 0]], [2, [0, 0]]]), { ...player, length: 1 });
  await no(/there is no ease "fast"; one of: linear, in, out/, pos([[0, [0, 0], 'fast']]), player);
  await no(/keys is a list of keys, each \[time, value\]/, pos([[0]]), player);
  await no(/Hero has no method "on_hut"\. Like it: on_hit/, { node: 'Hero', call: [[0, 'on_hut']] }, player);
  await no(/the key at 0 gives 0 values, but on_hit takes 1/, { node: 'Hero', call: [[0, 'on_hit']] }, player);
  await no(/Lamp is a PointLight2D; a sound needs an AudioStreamPlayer/, { node: 'Lamp', sound: [[0, 'res://step.wav']] }, player);
  await w.no(1, /Show has no animation "walk"; other players: Hero\/Moves/, 'animation', 'get', { path: 'room.tscn', name: 'walk' });
  assert.equal(w.read('room.tscn').replace(/\n\[node name="Show"[^\n]*\n/, ''), before);
});

test('check: tracks that lost their node, property, method or type, and names nobody has', async () => {
  const w = await world({ 'say.gd': 'extends Node2D\n@onready var moves: AnimationPlayer = $Hero/Moves\nfunc go() -> void:\n\tmoves.play("wlk")\n\t$Hero/Moves.play("walk")\n' });
  assert.match(await w.good('animation', 'check', {}), /^1 animation in 2 scenes, none broken$/);
  await w.good('scene', 'edit', { path: 'room.tscn', steps: [{ do: 'attach', node: '.', script: 'say.gd' }] });
  assert.match(await w.good('animation', 'check', {}), /look at: res:\/\/say\.gd:4 plays "wlk" on Hero\/Moves, which has only: walk/);
  await w.good('animation', 'make', { path: 'hero.tscn', name: 'hit', length: 1, tracks: [{ node: '.', prop: 'speed', keys: [[0, 5]] }, { node: '.', call: [[0.5, 'body']] }] });
  const { writeFileSync } = await import('node:fs');
  const put = (path, from, to) => { const text = w.read(path); assert.ok(text.includes(from), from); writeFileSync(`${w.root}/${path}`, text.replace(from, to)); };
  put('hero.tscn', 'NodePath("Body:position")', 'NodePath("Boddy:position")');
  put('hero.tscn', 'NodePath(".:speed")', 'NodePath(".:sped")');
  put('hero.gd', 'func body()', 'func bdy()');
  put('hero.tscn', 'libraries/ =', 'autoplay = &"run"\nlibraries/ =');
  const r = await w.ask('animation', 'check', {});
  assert.equal(r.code, 1);
  for (const words of [/3 animations?|2 animations? in 2 scenes, 4 faults/, /Moves: autoplay is "run", and there is no such animation/, /Moves, walk, track Boddy:position: there is no such node/, /Moves, hit, track \.:sped: Hero has no "sped"\. Like it: speed/, /Moves, hit, track \.: Hero has no method "body"\. Like it: bdy/]) assert.match(r.text, words);
});
