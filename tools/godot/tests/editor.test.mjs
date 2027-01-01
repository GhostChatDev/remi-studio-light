// The real editor on a hidden screen, with our link in it and a small plugin that plays the person: it selects, changes and presses Ctrl+Z.
import assert from 'node:assert/strict';
import { cpSync, existsSync, readdirSync, readFileSync, realpathSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { connect } from 'node:net';
import { join } from 'node:path';
import test, { after, before } from 'node:test';
import { pathToFileURL } from 'node:url';
import { HERE, PROJECT, folder, put, read, until } from './helper.mjs';
import { command, godot } from '../lib/godot.mjs';
import { editors, folder as notes } from '../lib/editor.mjs';
import { killTree, start } from '../lib/run.mjs';

const PERSON = `@tool
extends EditorPlugin
var last := ""
func _process(_d: float) -> void:
	var said := FileAccess.get_file_as_string("user://person.txt")
	if said == last or said == "":
		return
	last = said
	var word := said.get_slice(" ", 1)
	var root := EditorInterface.get_edited_scene_root()
	match said.get_slice(" ", 0):
		"undo", "redo":
			var key := InputEventKey.new()
			key.keycode = KEY_Z
			key.physical_keycode = KEY_Z
			key.ctrl_pressed = true
			key.shift_pressed = said.begins_with("redo")
			key.pressed = true
			Input.parse_input_event(key)
		"select":
			EditorInterface.get_selection().clear()
			EditorInterface.get_selection().add_node(root.get_node(word))
		"change":
			var all := get_undo_redo()
			all.create_action("by hand")
			all.add_do_property(root.get_node(word), "visible", false)
			all.add_undo_property(root.get_node(word), "visible", true)
			all.commit_action()
	print("person: ", said)
`;
const files = {
  'project.godot': `${PROJECT}config/use_custom_user_dir=true\nconfig/custom_user_dir_name="person"\n\n[editor_plugins]\n\nenabled=PackedStringArray("res://addons/person/plugin.cfg")\n\n[debug]\n\ngdscript/warnings/untyped_declaration=2\ngdscript/warnings/inferred_declaration=2\ngdscript/warnings/unsafe_method_access=2\n`,            // a strict project, and the link has to live with it
  'addons/person/plugin.cfg': '[plugin]\n\nname="person"\ndescription=""\nauthor=""\nversion="1"\nscript="person.gd"\n',
  'addons/person/person.gd': PERSON,
  'game/hero.gd': 'class_name Hero\nextends Node2D\n\nenum Mode {IDLE, RUN}\n@export var speed: float = 3.0\n@export var mode: Mode\n@export var goal: NodePath\n',
  'game/foe.tscn': '[gd_scene format=3]\n\n[node name="Foe" type="Node2D"]\n\n[node name="Body" type="Sprite2D" parent="."]\n',
  'game/big_room.tscn': '[gd_scene format=3]\n\n[ext_resource type="PackedScene" path="res://game/room.tscn" id="1"]\n\n[node name="Big" instance=ExtResource("1")]\n\n[node name="Lamp" type="Node2D" parent="."]\n',
  'game/room.tscn': `[gd_scene format=3]

[ext_resource type="Script" path="res://game/hero.gd" id="1"]
[ext_resource type="PackedScene" path="res://game/foe.tscn" id="2"]

[node name="Room" type="Node2D"]

[node name="Hero" type="Node2D" parent="."]
script = ExtResource("1")
goal = NodePath("../Gate/Post")

[node name="Gate" type="Node2D" parent="."]

[node name="Post" type="Marker2D" parent="Gate"]
position = Vector2(5, 6)

[node name="Foe" parent="." instance=ExtResource("2")]
`,
};

const game = folder(files);
let call, tools, child, output = '', turn = 0;
const ask = (op, args) => call(tools, 'editor', { op, ...args }, { cwd: game });
const good = async (op, args) => { const r = await ask(op, args); assert.equal(r.code, 0, r.text); return r.text; };
const no = async (says, op, args) => { const r = await ask(op, args); assert.notEqual(r.code, 0, r.text); assert.match(r.text, says); };
const PATH = 'game/room.tscn';
const edit = (...steps) => good('edit', { path: PATH, steps });
const room = () => read(game, PATH);
/** The person does something. */
async function person(what) {
  put(join(process.env.XDG_DATA_HOME, 'person', 'person.txt'), `${what} ${++turn}`);
  await until(() => output.includes(`person: ${what} ${turn}`), 20_000);
  await new Promise((done) => { setTimeout(done, 300); });
}

before(async () => {
  for (const name of readdirSync(HERE)) if (name !== 'tests') cpSync(join(HERE, name), join(game, 'tools', 'godot', name), { recursive: true });
  put(join(game, 'tools', 'godot', '.gdignore'), '');
  const from = (path) => import(pathToFileURL(join(game, 'tools', 'godot', path)).href);
  ({ call } = await from('lib/call.mjs'));
  tools = await (await from('lib/registry.mjs')).load();
});
after(() => { if (child) killTree(child.pid); });
process.on('SIGTERM', () => process.exit(1));                              // run.mjs ends the editor on the way out

test('off at first; on puts the link into project.godot and says what the person has to do', async () => {
  await no(/No editor with the link is open/, 'state');
  assert.match(await good('on'), /Now the person opens the game in Godot/);
  assert.match(read(game, 'project.godot'), /enabled=PackedStringArray\("res:\/\/addons\/person\/plugin\.cfg", "res:\/\/tools\/godot\/editor-link\/plugin\.cfg"\)/);
  const quiet = await godot(['--import'], { project: game });              // an import starts the editor too, without a screen
  assert.deepEqual(quiet.errors, []);
  assert.ok(!existsSync(notes()), 'and nobody listens then');
  const { file, args } = command(['--editor', '--path', game, PATH], { screen: true });
  child = start(file, args, { cwd: game });
  for (const pipe of [child.stdout, child.stderr]) pipe.on('data', (part) => { output += part; });
  await until(() => editors(game).length === 1, 60_000);
  assert.match(await good('open_scene', { path: PATH }), /room\.tscn is in front/);
  assert.match(await good('state'), /^Godot 4\.[\s\S]*in front: game\/room\.tscn \(root Room\)[\s\S]*All is saved/);
});

test('only this user can read the word, and without it nobody is answered', async () => {
  const [it] = editors(game), file = join(notes(), `${it.pid}.json`);
  assert.equal(statSync(file).mode & 0o777, 0o600);
  assert.equal(statSync(notes()).mode & 0o777, 0o700);
  assert.equal(realpathSync(it.project), realpathSync(game));
  const knock = (text) => new Promise((done) => {
    let said = '';
    const socket = connect(it.port, '127.0.0.1', () => socket.write(text));
    socket.on('data', (d) => { said += d; }).on('error', () => {}).on('close', () => done(said));
  });
  for (const text of ['{"op": "state"}\n', `{"op": "state", "word": "${'0'.repeat(48)}"}\n`, `{"op": "state", "word": "${'é'.repeat(48)}"}\n`, `{"op": "state", "word": "${'é'.repeat(24)}"}\n`, 'GET / HTTP/1.1\r\nHost: localhost\r\n\r\n', 'nonsense\n']) assert.equal(await knock(text), '', text);
  assert.match(await knock(`{"op": "nothing", "word": "${it.word}"}\n`), /knows no op/);
});

test('selection: the nodes with their values that are not standard', async () => {
  await person('select Gate/Post');
  assert.match(await good('selection'), /In game\/room\.tscn:\nGate\/Post {3}Marker2D\n {4}position = Vector2\(5, 6\)/);
  await good('open_scene', { path: PATH, node: 'Hero' });
  assert.match(await good('selection'), /Hero {3}Node2D, game\/hero\.gd\n[\s\S]*goal = NodePath\("\.\.\/Gate\/Post"\)/);
});

test('edit: many steps, one Ctrl+Z', async () => {
  const text = await edit(
    { do: 'add', type: 'CollisionShape2D', name: 'Shape', in: 'Hero', set: { shape: { new: 'CircleShape2D', radius: 6 } } },
    { do: 'instance', scene: 'game/foe.tscn', name: 'Foe2', at: 0, set: { position: [80, 40] } },
    { do: 'set', node: 'Hero', set: { speed: 90, mode: 'run', modulate: '#ff8800' } },
    { do: 'move', node: 'Gate/Post', in: 'Hero' },
    { do: 'rename', node: 'Hero/Post', name: 'Pole' },
    { do: 'add', type: 'Hero', name: 'Twin' },
    { do: 'remove', node: 'Foe' },
  );
  assert.match(text, /set Hero: speed = 90\.0, mode = 1, modulate = Color\(1, 0\.53[\s\S]*Note: goal of Hero is Pole now[\s\S]*Not saved yet/);
  assert.match(await good('state'), /Not saved: game\/room\.tscn/);
  assert.equal(room(), files[PATH]);
  await good('save', { path: PATH });
  const saved = room();
  assert.match(saved, /\[node name="Foe2" [^\n]*instance=[\s\S]*position = Vector2\(80, 40\)[\s\S]*name="Hero"[\s\S]*speed = 90\.0\nmode = 1\ngoal = NodePath\("Pole"\)[\s\S]*name="Shape" type="CollisionShape2D" parent="Hero"[\s\S]*name="Pole" type="Marker2D" parent="Hero"[\s\S]*name="Twin"/);
  assert.doesNotMatch(saved, /name="Foe" /);
  await person('undo');
  await good('save', { path: PATH });
  const back = room().replace(/ (unique_id|uid|load_steps)=\S+?(?=[ \]])/g, '').replace(/id="[^"]*"|ExtResource\("[^"]*"\)/g, '');
  assert.equal(back, files[PATH].replace(/id="[^"]*"|ExtResource\("[^"]*"\)/g, ''));
  await person('redo');
  await good('save', { path: PATH });
  assert.equal(room(), saved);
});

test('undo: the last edit, then the one before; not when the person came in between', async () => {
  const start = room();
  await edit({ do: 'set', node: 'Hero', set: { speed: 1 } });
  await edit({ do: 'remove', node: 'Hero' });
  assert.match(await good('undo'), /Taken back: remove Hero/);
  assert.match(await good('undo'), /Taken back: set Hero: speed/);
  await good('save', { path: PATH });
  assert.equal(room(), start);
  await edit({ do: 'set', node: 'Hero', set: { speed: 2 } });
  await person('change Gate');
  await no(/Something was changed after your edit/, 'undo');
  await person('undo');
  assert.match(await good('undo'), /Taken back: set Hero: speed/);
});

test('one wrong step and nothing is changed', async () => {
  const first = { do: 'add', type: 'Node2D', name: 'New' };
  for (const [step, says] of [
    [{ do: 'set', node: 'Hero', set: { sped: 1 } }, /Step 2 \(set\): Hero has no property sped; near: speed[\s\S]*Nothing was changed/],
    [{ do: 'set', node: 'Hero', set: { speed: 'fast' } }, /does not fit speed, a float/],
    [{ do: 'set', node: 'Hero', set: { mode: 'fly' } }, /fly is none of/i],
    [{ do: 'set', node: 'Heroo', set: {} }, /no node Heroo; near: Hero/],
    [{ do: 'set', node: 'Foe2/Body', set: { visible: false } }, /belongs to res:\/\/game\/foe\.tscn; open that scene/],
    [{ do: 'add', type: 'Sprite2' }, /no node that can be made; near: .*Sprite2D/],
    [{ do: 'add', type: 'Node', name: 'New' }, /has a node New already/],
    [{ do: 'instance', scene: PATH }, /can not go into it/],
    [{ do: 'move', node: 'Hero', in: 'Hero/Shape' }, /can not go into itself/],
    [{ do: 'remove', node: '.' }, /root can not be removed/],
    [{ do: 'attach', node: 'Hero', script: 'addons/person/person.gd' }, /is for a EditorPlugin/],
    [{ do: 'fly' }, /no step "fly"/],
    [{ do: 'set', node: 'Hero', set: {}, to: 1 }, /takes no "to"/],
  ]) await no(says, 'edit', { path: PATH, steps: [first, step] });
  await good('save', { path: PATH });
  assert.doesNotMatch(room(), /name="New"/);
  await no(/In front is res:\/\/game\/room\.tscn, not res:\/\/game\/foe\.tscn/, 'edit', { path: 'game/foe.tscn', steps: [first] });
  await no(/no scene/, 'open_scene', { path: 'game/hero.gd' });
});

test('a scene that builds on another: its own nodes and values change, the others stay', async () => {
  const path = 'game/big_room.tscn';
  await good('open_scene', { path });
  await no(/Hero comes from the scene that this one builds on; it can only be removed there/, 'edit', { path, steps: [{ do: 'remove', node: 'Hero' }] });
  const text = await good('edit', { path, steps: [
    { do: 'attach', node: 'Lamp', script: 'game/hero.gd', set: { speed: 4 } }, { do: 'set', node: 'Hero', set: { speed: 5 } },
    { do: 'add', type: 'Timer', name: 'Clock' }, { do: 'move', node: 'Clock', at: 0 }] });
  assert.match(text, /attach hero\.gd to Lamp[\s\S]*move Clock to place 0/);
  await good('undo');
  await good('edit', { path, steps: [{ do: 'attach', node: 'Lamp', script: 'game/hero.gd', set: { speed: 4 } }, { do: 'set', node: 'Hero', set: { speed: 5 } }] });
  await good('save', { path });
  assert.match(read(game, path), /name="Hero" parent="\."[^\n]*\nspeed = 5\.0[\s\S]*name="Lamp"[^\n]*\nscript = ExtResource\("[^"]*"\)\nspeed = 4\.0/);
  assert.doesNotMatch(read(game, path), /Clock/);
  await good('open_scene', { path: PATH });
});

test('reload: newer files are read, but never over what the person has not saved', async () => {
  assert.match(await good('reload'), /No open scene was older/);
  writeFileSync(join(game, 'game/foe.tscn'), files['game/foe.tscn'].replace('type="Sprite2D" parent="."]', 'type="Sprite2D" parent="."]\n\n[node name="Hat" type="Node2D" parent="."]'));
  writeFileSync(join(game, 'game/hero.gd'), `${files['game/hero.gd']}@export var luck: int = 7\n`);
  assert.match(await good('state'), /Newer on disk than in the editor: [^\n]*game\/room\.tscn/);
  assert.match(await good('reload'), /Read again: [^\n]*game\/room\.tscn/);
  await good('open_scene', { path: PATH, node: 'Foe2/Hat' });
  await no(/no node Foe2\/Hut; near: Foe2\/Hat/, 'open_scene', { path: PATH, node: 'Foe2/Hut' });
  await no(/In front is res:\/\/game\/room\.tscn, not res:\/\/game\/foe\.tscn/, 'save', { path: 'game/foe.tscn' });
  await no(/Foe2\/Hat belongs to/, 'edit', { path: PATH, steps: [{ do: 'remove', node: 'Foe2/Hat' }] });
  await edit({ do: 'set', node: 'Hero', set: { luck: 8 } });
  put(join(game, PATH), room().replace('name="Gate"', 'name="Door"').replaceAll('parent="Gate"', 'parent="Door"'));
  const r = await ask('reload');
  assert.match(r.text, /Left alone, for they have changes that are not saved: game\/room\.tscn/);
  assert.equal(r.code, 1);
  await no(/was changed on disk after the editor read it/, 'save', { path: PATH });
  await good('undo');
});

test('shot: the window as a picture', async () => {
  const got = await ask('shot');
  assert.equal(got.code, 0, got.text);
  const png = readFileSync(got.pictures[0]);
  assert.equal(png.subarray(1, 4).toString(), 'PNG');
  assert.ok(png.readUInt32BE(16) >= 1000 && png.length > 50_000, `${png.readUInt32BE(16)} wide, ${png.length} bytes`);
  if (process.env.KEEP_SHOT) writeFileSync(process.env.KEEP_SHOT, png);
});

test('no error in the editor, off takes the link out, and a dead editor leaves nothing behind', async () => {
  const bad = output.split('\n').filter((l, i, all) => /SCRIPT ERROR|^ERROR/.test(l) && !/Vulkan|Condition "err != OK"/.test(l + all[i + 1]));
  assert.deepEqual(bad, []);
  assert.match(await good('off'), /out of project\.godot\. The editor that is open keeps it/);
  assert.match(read(game, 'project.godot'), /enabled=PackedStringArray\("res:\/\/addons\/person\/plugin\.cfg"\)/);
  killTree(child.pid);
  await until(() => editors(game).length === 0, 20_000);
  await no(/No editor with the link is open/, 'state');
  assert.deepEqual(existsSync(notes()) ? readdirSync(notes()) : [], []);
  rmSync(join(game, '.godot'), { recursive: true, force: true });
});
