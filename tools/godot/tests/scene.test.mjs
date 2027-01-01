// The tool scene: what it writes is what Godot would write, one value changes one line, and a mistake changes nothing.
import assert from 'node:assert/strict';
import { existsSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { put } from './helper.mjs';
import { changed, world } from './world.mjs';

/** Godot loads a scene as the editor does and saves it itself; the names of resources are its own, so they are numbered here. */
const RESAVE = (path) => `var s: PackedScene = load("res://${path}")
var n := s.instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
s.pack(n)
ResourceSaver.save(s, "res://again.tscn")
n.free()
return FileAccess.get_file_as_string("res://again.tscn")`;
const plain = (text) => {
  const names = [];
  return text.replace(/^;.*\n/gm, '').replace(/ (uid)="uid:[^"]*"/g, '').replace(/(?<=(id=|Resource\()")[^"]+(?=")/g, (id) => { if (!names.includes(id)) names.push(id); return names.indexOf(id); }).replace(/format=\d/, '');
};

test('new and add: Godot saves the same, and no code of the game ran', async () => {
  const w = await world();
  await w.good('scene', 'new', { path: 'level/yard.tscn', name: 'Yard', steps: [
    { do: 'add', type: 'CharacterBody2D', name: 'Foe', groups: ['foes'], set: { position: [40, 80], collision_layer: ['foes', 1], motion_mode: 'floating', rotation_degrees: 90 } },
    { do: 'add', type: 'CollisionShape2D', in: 'Foe', name: 'Shape', set: { shape: { new: 'RectangleShape2D', size: [10, 20] }, unique_name_in_owner: true } },
    { do: 'add', type: 'Sprite2D', in: 'Foe', name: 'Body', at: 0, set: { frame: 1, hframes: 2, texture: 'sheet.png', modulate: '#ff8800' } },
    { do: 'instance', scene: 'hero.tscn', set: { position: [1, 2], speed: 50 } },
    { do: 'set', node: 'Hero/Body', set: { visible: false } },
    { do: 'add', type: 'Hero', name: 'Twin', set: {
      kind: 'iron', goal: 'Foe/Body', friends: ['Foe', 'Hero'], way: 'Foe/Body', bag: { sword: 2 }, words: 'two\n"lines"', arms: [{ new: 'Weapon', damage: 4, pic: 'res://sheet.png' }] } },
    { do: 'add', type: 'Control', name: 'Hud', set: { anchors_preset: 'full_rect' } },
    { do: 'add', type: 'Label', in: 'Hud', name: 'Points', set: { text: '0', 'theme_override_colors/font_color': 'red', position: [4, 5] } },
    { do: 'connect', node: 'Hero/Zone', signal: 'body_exited', to: 'Twin', method: 'on_more', binds: [3, 'x'], deferred: true, once: true },
  ] });
  assert.ok(!existsSync(join(w.root, 'ran.txt')), 'neither the autoload nor the hero ran');
  const ours = w.read('level/yard.tscn');
  assert.equal(plain(ours), plain(await w.godot(RESAVE('level/yard.tscn'))));
  assert.match(ours, /method="on_more" flags=7 binds= \[3, "x"\]\]/);
  const seen = await w.godot(`var y: Node = load("res://level/yard.tscn").instantiate()
var t: Hero = y.get_node("Twin")
return [t.goal.name, t.friends.size(), t.arms[0].damage, t.arms[0].pic.get_width(), t.bag, y.get_node("Hero").speed, y.get_node("Hero/Body").texture != null, y.get_node("Foe/Body").frame, y.get_node("Foe").collision_layer, y.get_node("Hero/Zone").get_signal_connection_list("body_exited").size()]`);
  assert.deepEqual(seen, ['Body', 2, 4, 32, { sword: 2 }, 50, true, 1, 5, 1]);
});

test('one value is one line, also in an instance; back to the standard is no line', async () => {
  const w = await world();
  const before = w.read('hero.tscn');
  await w.good('scene', 'edit', { path: 'hero.tscn', steps: [{ do: 'set', node: '.', set: { speed: 130 } }] });
  assert.deepEqual(changed(before, w.read('hero.tscn')), { out: ['speed = 120.0'], in: ['speed = 130.0'] });
  await w.good('scene', 'edit', { path: 'hero.tscn', steps: [{ do: 'set', node: 'Hero', set: { speed: null } }, { do: 'set', node: 'Body', set: { hframes: 1 } }, { do: 'set', node: 'Shape', set: { 'shape:radius': 7 } }] });
  assert.deepEqual(changed(before, w.read('hero.tscn')), { out: ['radius = 6.0', 'speed = 120.0', 'hframes = 2'], in: ['radius = 7.0'] });
  assert.match(w.read('hero.tscn'), /; the body is drawn from its feet\n/);
});

test('the line ends of Windows stay, and what we write ourselves starts no import', async () => {
  const w = await world();
  const win = (path) => { put(join(w.root, path), w.read(path).replaceAll('\n', '\r\n')); return w.read(path); };
  const before = win('hero.tscn');
  await w.good('scene', 'edit', { path: 'hero.tscn', steps: [{ do: 'set', node: '.', set: { speed: 130, words: 'one\ntwo' } }, { do: 'add', type: 'Node2D', name: 'More' }] });
  const now = w.read('hero.tscn');
  assert.equal(now.match(/\n/g).length, now.match(/\r\n/g).length);
  assert.deepEqual(changed(before, now.replace(/(name="More".* unique_id=)\d+/, '$10')), { out: ['speed = 120.0\r'], in: ['speed = 130.0\r', 'words = "one\\ntwo"\r', '[node name="More" type="Node2D" parent="." unique_id=0]\r', '\r'] });
  assert.equal(await w.godot('var h: Hero = load("res://hero.tscn").instantiate()\nreturn h.words'), 'one\ntwo');
  const mixed = w.read('room.tscn').replace('position = ', 'metadata/note = "a\r\nb"\nposition = ');
  put(join(w.root, 'room.tscn'), mixed);
  await w.good('scene', 'edit', { path: 'room.tscn', steps: [{ do: 'set', node: 'Hero', set: { position: [1, 2] } }] });
  assert.equal(w.read('room.tscn'), mixed.replace('position = Vector2(40, 80)', 'position = Vector2(1, 2)'), 'one break inside of a text makes no Windows file');
  await w.good('scene', 'new', { path: 'level/one.tscn' });
  await w.good('resource', 'new', { path: 'level/round.tres', type: 'CircleShape2D' });
  assert.match(await w.good('project', 'import'), /Nothing new since the last import/, 'a new file of ours is known already');
});

test('an instance keeps its own values, and the scene of the hero stays', async () => {
  const w = await world();
  const [room, hero] = [w.read('room.tscn'), w.read('hero.tscn')];
  await w.good('scene', 'edit', { path: 'room.tscn', steps: [{ do: 'set', node: 'Hero', set: { speed: 90 } }, { do: 'set', node: 'Hero/Shape', set: { disabled: true } }] });
  assert.deepEqual(changed(room, w.read('room.tscn')), { out: [], in: ['speed = 90.0', '[node name="Shape" parent="Hero" index="1" unique_id=13]', 'disabled = true', ''] });
  assert.equal(plain(w.read('room.tscn')), plain(await w.godot(RESAVE('room.tscn'))), 'the standard of the script stays, because the scene of the hero says another value');
  await w.good('scene', 'edit', { path: 'room.tscn', steps: [{ do: 'set', node: 'Hero', set: { speed: null } }, { do: 'set', node: 'Hero/Shape', set: { disabled: null } }] });
  assert.deepEqual([w.read('room.tscn'), w.read('hero.tscn')], [room, hero]);
});

test('all or nothing, and the answer says what would be right', async () => {
  const w = await world();
  const before = w.read('room.tscn');
  const no = (says, ...steps) => w.no(1, says, 'scene', 'edit', { path: 'room.tscn', steps: [{ do: 'add', type: 'Node2D', name: 'Fine' }, ...steps] });
  await no(/Step 2 \(set Lamp\): Lamp: position: "up" does not fit; it is Vector2, like \[1, 2\]\nNothing was saved/, { do: 'set', node: 'Lamp', set: { position: 'up' } });
  await no(/PointLight2D has no "colour"\. Like it: color/, { do: 'set', node: 'Lamp', set: { colour: 'red' } });
  await no(/there is no node "Hero\/Bodi"\. Like it: Hero\/Body/, { do: 'set', node: 'Hero/Bodi', set: { visible: true } });
  await no(/no class "CharakterBody2D"\. Like it: CharacterBody2D/, { do: 'add', type: 'CharakterBody2D' });
  await no(/RectangleShape2D|no class "RectShape2D"/, { do: 'add', type: 'CollisionShape2D', set: { shape: { new: 'RectShape2D' } } });
  await no(/Gradient does not fit; this wants Shape2D/, { do: 'add', type: 'CollisionShape2D', set: { shape: { new: 'Gradient' } } });
  await no(/no file res:\/\/sheat\.png; like it: res:\/\/sheet\.png/, { do: 'add', type: 'Sprite2D', set: { texture: 'res://sheat.png' } });
  await no(/hero\.tscn is a PackedScene, but this wants Texture2D/, { do: 'add', type: 'Sprite2D', set: { texture: 'res://hero.tscn' } });
  await no(/kind: "gold" does not fit; it is int, one of: Wood, Iron/, { do: 'set', node: 'Hero', set: { kind: 'gold' } });
  await no(/no layer "wrold"; there is: world, foes/, { do: 'set', node: 'Hero', set: { collision_mask: ['wrold'] } });
  await no(/secret is a variable of Hero without @export/, { do: 'set', node: 'Hero', set: { secret: 1 } });
  await no(/goal wants a Node2D, and Moves is|goal wants a Node2D, and Hero\/Moves is a AnimationPlayer/, { do: 'set', node: 'Hero', set: { goal: 'Hero/Moves' } });
  await no(/Godot does not take frame = 9/, { do: 'set', node: 'Hero/Body', set: { frame: 9 } });
  await no(/Hero\/Body can not be removed here: it was made in another scene/, { do: 'remove', node: 'Hero/Body' });
  await no(/shape of its own, it comes from another scene; give it one/, { do: 'set', node: 'Hero/Shape', set: { 'shape:radius': 3 } });
  await no(/no step "delete"\. A step begins with "do": add, instance/, { do: 'delete', node: 'Lamp' });
  await no(/set takes no "values"; it takes node, set/, { do: 'set', node: 'Lamp', values: {} });
  await no(/room\.tscn has this scene inside|has this scene inside|there is no scene/, { do: 'instance', scene: 'room.tscn' });
  assert.equal(w.read('room.tscn'), before);
  await w.no(1, /There is no file rom\.tscn\. There is: room\.tscn/, 'scene', 'edit', { path: 'rom.tscn', steps: [] });
  await w.no(1, /already there/, 'scene', 'new', { path: 'room.tscn' });
  await w.no(1, /not inside the project/, 'scene', 'new', { path: '../out.tscn' });
});

test('rename, move, copy and remove: paths, tracks and signals go along', async () => {
  const w = await world();
  const said = await w.good('scene', 'edit', { path: 'hero.tscn', steps: [
    { do: 'add', type: 'Node2D', name: 'Look', at: 0 }, { do: 'move', node: 'Body', in: 'Look' }, { do: 'rename', node: 'Look/Body', name: 'Skin' }, { do: 'rename', node: 'Zone', name: 'Reach' },
    { do: 'duplicate', node: 'Reach', name: 'Reach2', set: { position: [9, 0] } },
  ] });
  assert.match(said, /hero\.gd:\d+ still says Body: return \$Body/);
  const text = w.read('hero.tscn');
  assert.match(text, /tracks\/0\/path = NodePath\("Look\/Skin:position"\)/);
  assert.match(text, /\ngoal = NodePath\("Look\/Skin"\)\nway = NodePath\("Look\/Skin"\)/);
  assert.match(text, /from="Reach" to="." method="on_hit"\]\n\[connection signal="body_entered" from="Reach2" to="\."/);
  assert.equal(plain(text), plain(await w.godot(RESAVE('hero.tscn'))));
  assert.match(await w.good('scene', 'edit', { path: 'hero.tscn', steps: [{ do: 'remove', node: 'Look' }] }), /: goal pointed to Look/);
  assert.match(await w.good('scene', 'edit', { path: 'hero.tscn', steps: [{ do: 'remove', node: 'Reach' }, { do: 'remove', node: 'Reach2' }, { do: 'remove', node: 'Shape' }] }), /removed Shape/);
  assert.ok(!/connection|CircleShape2D|sheet\.png/.test(w.read('hero.tscn')), 'what nobody uses any more goes too');
});

test('a scene that builds on another; scripts, groups and signals on and off', async () => {
  const w = await world();
  await w.good('scene', 'new', { path: 'big.tscn', name: 'BigHero', inherits: 'hero.tscn', steps: [
    { do: 'set', node: '.', set: { speed: 60 } }, { do: 'set', node: 'Body', set: { scale: [2, 2] } }, { do: 'add', type: 'Marker2D', name: 'Hat', in: 'Body' }, { do: 'group', node: '.', groups: ['big'] },
  ] });
  assert.match(w.read('big.tscn'), /\[node name="BigHero" unique_id=\d+ groups=\["big"\] instance=ExtResource\("[^"]+"\)\]\nspeed = 60\.0\n\n\[node name="Body" parent="\." index="0" unique_id=12\]\nscale = Vector2\(2, 2\)\n\n\[node name="Hat" type="Marker2D" parent="Body" index="0" unique_id=\d+\]\n$/);
  assert.deepEqual(await w.godot('var b: Node = load("res://big.tscn").instantiate()\nreturn [b.name, b.speed, b.get_groups().size(), b.get_node("Body").texture != null, b.get_node("Body/Hat").get_class(), b.goal.name]'), ['BigHero', 60, 2, true, 'Marker2D', 'Body']);
  put(join(w.root, 'lamp.gd'), 'extends PointLight2D\n@export var flicker: bool = false\nfunc off(_a: Node2D) -> void:\n\tpass\n');
  const before = w.read('room.tscn');
  const lamp = (...steps) => w.good('scene', 'edit', { path: 'room.tscn', steps });
  await lamp({ do: 'attach', node: 'Lamp', script: 'lamp.gd', set: { flicker: true } }, { do: 'connect', node: 'Hero/Zone', signal: 'body_entered', to: 'Lamp', method: 'off' }, { do: 'group', node: 'Lamp', groups: 'lamps' });
  assert.match(w.read('room.tscn'), /groups=\["lamps"\]\]\nscript = .*\nflicker = true\n/);
  await lamp({ do: 'disconnect', node: 'Hero/Zone', signal: 'body_entered' }, { do: 'detach', node: 'Lamp' }, { do: 'ungroup', node: 'Lamp', groups: ['lamps'] });
  assert.equal(w.read('room.tscn'), before);
  const no = (says, step) => w.no(1, says, 'scene', 'edit', { path: 'room.tscn', steps: [step] });
  await no(/Lamp has no method "on_in"\. It has no script yet.*\nfunc on_in\(body: Node2D\) -> void:/, { do: 'connect', node: 'Hero/Zone', signal: 'body_entered', to: 'Lamp', method: 'on_in' });
  await no(/hurt gives 2 values, but on_hit takes 1/, { do: 'connect', node: 'Hero', signal: 'hurt', to: 'Hero', method: 'on_hit' });
  await no(/no signal "body_enterd"\. Like it: body_entered/, { do: 'connect', node: 'Hero/Zone', signal: 'body_enterd', to: 'Hero', method: 'on_hit' });
  await no(/already goes to on_hit of Hero/, { do: 'connect', node: 'Hero/Zone', signal: 'body_entered', to: 'Hero', method: 'on_hit' });
  await no(/lamp\.gd extends PointLight2D, but Hero is a CharacterBody2D/, { do: 'attach', node: 'Hero', script: 'lamp.gd' });
});

test('a broken script loses nothing: other values can be changed, its own lines stay', async () => {
  const w = await world({ 'hero.gd': 'class_name Hero\nextends CharacterBody2D\nfunc (:\n' });
  const before = w.read('hero.tscn');
  await w.good('scene', 'edit', { path: 'hero.tscn', steps: [{ do: 'set', node: 'Body', set: { position: [0, -9] } }] });
  assert.deepEqual(changed(before, w.read('hero.tscn')), { out: ['position = Vector2(0, -8)'], in: ['position = Vector2(0, -9)'] });
  await w.no(1, /hero\.gd has a mistake, mend it first/, 'scene', 'edit', { path: 'hero.tscn', steps: [{ do: 'set', node: '.', set: { speed: 1 } }] });
});
