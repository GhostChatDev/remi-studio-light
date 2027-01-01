// The tool project: one line of project.godot changes and Godot understands it; files, import, export.
import assert from 'node:assert/strict';
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, statSync, symlinkSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { FILE, PROJECT, TEMPLATES, cli, folder, put, read } from './helper.mjs';
import { call } from '../lib/call.mjs';
import { context } from '../lib/context.mjs';
import { godot } from '../lib/godot.mjs';
import { load } from '../lib/registry.mjs';
import { change } from '../lib/settings.mjs';

const tools = await load();
const make = (files = {}) => folder({ 'project.godot': FILE, ...files });
const ask = (project, op, args = {}) => call(tools, 'project', { op, ...args }, { cwd: project });
const good = async (...all) => { const r = await ask(...all); assert.equal(r.code, 0, r.text); return r.text; };
const no = async (code, says, ...all) => { const r = await ask(...all); assert.equal(r.code, code, r.text); assert.match(r.text, says); };

test('get: the value, the standard, the choices', async () => {
  const project = make();
  assert.match(await good(project, 'get', { name: 'display/window/size/viewport_width' }), /= 1280 {3}\(standard 1152\)$/);
  assert.match(await good(project, 'get', { name: 'display/window/stretch/mode' }), /disabled {3}\(standard, not in the file\)\n.*canvas_items/);
  assert.equal((await good(project, 'get', { name: 'display/' })).split('\n').length, 1);
  await no(1, /no setting "display\/window\/size\/width".*viewport_width/, project, 'get', { name: 'display/window/size/width' });
});

test('set: every type, several at once, and Godot reads the same', async () => {
  const project = make();
  await good(project, 'set', { values: {
    'display/window/size/viewport_width': '640', 'display/window/stretch/mode': 'viewport', 'rendering/textures/canvas_textures/default_texture_filter': 'Nearest', 'application/config/version': '1.0',
    'rendering/environment/defaults/default_clear_color': '#ff8000', 'physics/2d/default_gravity_vector': [0, -1], 'physics/2d/default_gravity': 700, 'display/window/size/resizable': false, 'application/config/features': ['4.7', 'GL Compatibility'],
  } });
  put(join(project, 'tell.gd'), 'extends SceneTree\nfunc _initialize() -> void:\n\tvar out := []\n\tfor n in ["display/window/size/viewport_width", "display/window/stretch/mode", "rendering/textures/canvas_textures/default_texture_filter", "application/config/version", "rendering/environment/defaults/default_clear_color", "physics/2d/default_gravity_vector", "physics/2d/default_gravity", "display/window/size/resizable", "application/config/features", "application/config/name"]:\n\t\tout.append(var_to_str(ProjectSettings.get_setting(n)))\n\tprint("GOT ", " | ".join(out))\n\tquit()\n');
  assert.match((await godot(['-s', 'tell.gd'], { project })).out, /GOT 640 \| "viewport" \| 0 \| "1\.0" \| Color\(1, 0\.50\d*, 0, 1\) \| Vector2\(0, -1\) \| 700\.0 \| false \| PackedStringArray\("4\.7", "GL Compatibility"\) \| "Moss \[a=b\] ; no comment"/);
  await good(project, 'set', { name: 'display/window/size/viewport_width', reset: true });
  assert.ok(!read(project, 'project.godot').includes('viewport_width'));
  assert.ok(read(project, 'project.godot').startsWith('; my own words\n'));
});

test('set: what does not fit is refused, and the file stays to the letter', async () => {
  const project = make();
  const width = 'display/window/size/viewport_width';
  await no(1, /type int; "wide" does not fit/, project, 'set', { name: width, value: 'wide' });
  await no(1, /does not fit/, project, 'set', { name: width, value: 1.5 });
  await no(1, /Choices: disabled, canvas_items, viewport/, project, 'set', { name: 'display/window/stretch/mode', value: 'canvas' });
  await no(1, /no setting "display\/window\/size\/viewport_widht"/, project, 'set', { values: { [width]: 1, 'display/window/size/viewport_widht': 2 } });
  await no(1, /does not fit/, project, 'set', { name: 'rendering/environment/defaults/default_clear_color', value: 'Object(Node,"script":null)' });
  await no(2, /ops of their own/, project, 'set', { name: 'autoload/X', value: 1, fresh: true });
  await no(2, /Say name and value/, project, 'set', { name: width });
  assert.equal(read(project, 'project.godot'), FILE);
  await good(project, 'set', { name: 'my/own/thing', value: 5, fresh: true });
  assert.match(read(project, 'project.godot'), /\[my\]\n\nown\/thing=5\n/);
  const broken = folder({ 'project.godot': `${PROJECT}window/size={\n` });
  await no(1, /can not be read/, broken, 'set', { name: width, value: 5 });
  assert.equal(read(broken, 'project.godot'), `${PROJECT}window/size={\n`);
});

test('the last net: a line Godot could not read, or that would change another one, is never written', async () => {
  const project = make();
  const ctx = context({ said: project });
  await assert.rejects(change(ctx, { 'display/window/stretch/mode': '{"a": ' }), /could not be read|also touch/);
  await assert.rejects(change(ctx, { 'display/window/stretch/mode': '"viewport"\nwindow/size/viewport_width=5' }), /also touch display\/window\/size\/viewport_width/);
  assert.equal(read(project, 'project.godot'), FILE);
  assert.equal(await change(ctx, { 'display/window/size/viewport_width': '1280' }), false, 'nothing new, nothing written');
});

test('inputs by plain names, and the game feels them', async () => {
  const project = make({ 'try.gd': `extends SceneTree
func _initialize() -> void:
	var said := []
	for made: Array in [[InputEventKey.new(), {"physical_keycode": KEY_SPACE}], [InputEventKey.new(), {"physical_keycode": KEY_X}], [InputEventJoypadButton.new(), {"button_index": JOY_BUTTON_A, "device": 3}], [InputEventJoypadMotion.new(), {"axis": JOY_AXIS_LEFT_X, "axis_value": -1.0}], [InputEventJoypadMotion.new(), {"axis": JOY_AXIS_LEFT_X, "axis_value": 1.0}], [InputEventMouseButton.new(), {"button_index": MOUSE_BUTTON_LEFT}]]:
		if not made[0] is InputEventJoypadMotion:
			made[0].pressed = true
		for key: String in made[1]:
			made[0].set(key, made[1][key])
		said.append(int(made[0].is_action_pressed("jump")))
	print("FELT ", said, " ", InputMap.action_get_deadzone("jump"))
	quit()
` });
  assert.match(await good(project, 'input_set', { action: 'jump', keys: ['Space', 'pad_a', 'pad_left_x-', 'mouse_left'], dead: 0.3 }), /^jump: space, pad_a, pad_left_x-, mouse_left\n/);
  assert.match((await godot(['-s', 'try.gd'], { project })).out, /FELT \[1, 0, 1, 1, 0, 1\] 0\.3/);
  assert.match(await good(project, 'input_set', { action: 'jump', keys: ['esc', 'space'], add: true }), /^jump: space, pad_a, pad_left_x-, mouse_left, escape\n/, 'added, and none twice');
  assert.equal(await good(project, 'input_remove', { action: 'jump', keys: ['mouse_left'] }), 'jump: space, pad_a, pad_left_x-, escape');
  assert.match(await good(project, 'inputs'), /^left hand: no keys {3}\(dead zone 0\.5\)\njump: .*\(dead zone 0\.3\)$/);
  assert.match(await good(project, 'inputs', { all: true }), /ui_accept: enter, kp_enter, space.*\(built in\)/);
  await no(1, /no key or button "spce"\. Did you mean "space"/, project, 'input_set', { action: 'run', keys: ['spce'] });
  await no(1, /no action "jmp"\. Did you mean "jump"/, project, 'input_remove', { action: 'jmp' });
  await good(project, 'input_remove', { action: 'jump' });
  assert.equal(read(project, 'project.godot'), FILE, 'gone without a trace');
});

test('every plain name goes there and back', async () => {
  const project = make();
  const names = ['a', '1', 'f12', 'kp_5', 'comma', 'shift', 'ctrl+shift+s', 'pageup', 'mouse_wheel_down', 'mouse_middle', 'pad_guide', 'pad_left', 'pad_right_shoulder', 'pad_right_y+', 'pad_left_y-', 'pad_right_trigger', 'pad_left_stick'];
  assert.equal((await good(project, 'input_set', { action: 'all', keys: names })).split('\n')[0], `all: ${names.join(', ')}`);
  assert.equal((await good(project, 'input_set', { action: 'x', keys: ['pad_rt', 'Page Down', 'return', '='] })).split('\n')[0], 'x: pad_right_trigger, pagedown, enter, equal');
});

test('autoloads: there when the game runs, refused when they can not work', async () => {
  const project = make({ 'game/glob.gd': 'extends Node\nvar n: int = 7\n', 'game/plain.gd': 'class_name Plain\nextends RefCounted\n', 'use.gd': 'extends SceneTree\nfunc _initialize() -> void:\n\tprint("GLOB ", root.get_node("Glob").n)\n\tquit()\n#Glob.n\n' });
  await good(project, 'autoload_set', { name: 'Glob', path: 'res://game/glob.gd' });
  assert.match((await godot(['-s', 'use.gd'], { project })).out, /GLOB 7/);
  assert.match(await good(project, 'info'), /autoloads: Glob = res:\/\/game\/glob\.gd/);
  await no(1, /already has class_name Plain/, project, 'autoload_set', { name: 'Plain', path: 'game/glob.gd' });
  await no(1, /must be a Node/, project, 'autoload_set', { name: 'P', path: 'game/plain.gd' });
  await no(1, /no file game\/gone\.gd/, project, 'autoload_set', { name: 'P', path: 'game/gone.gd' });
  await no(2, /can not be a name/, project, 'autoload_set', { name: 'My Glob', path: 'game/glob.gd' });
  await no(1, /Did you mean "Glob"/, project, 'autoload_remove', { name: 'Globe' });
  assert.match(await good(project, 'autoload_remove', { name: 'Glob' }), /Still used in: use\.gd/);
  assert.equal(read(project, 'project.godot'), FILE);
});

test('info, files and search', async () => {
  const project = make({ 'game/main.tscn': '[gd_scene format=3 uid="uid://bmain1"]\n\n[node name="Main" type="Node2D"]\n', 'game/a.gd': 'extends Node\n# Coyote (time)\n', 'tests/test_a.gd': '', 'studio.json': '{"kits":{"action":{"version":"1.0.0"}}}' });
  put(join(project, 'project.godot'), FILE.replace('[display]', 'run/main_scene="uid://bmain1"\n\n[display]'));
  const info = await good(project, 'info');
  for (const part of [/^Moss \[a=b\]/, /main scene: game\/main\.tscn/, /1280 x 648/, /gl_compatibility/, /inputs: left hand/, /kits: action 1\.0\.0/, /tests: 1 files/, /Godot here: 4\./]) assert.match(info, part);
  assert.match(await good(project, 'files', { match: '**/*.gd' }), /^game\/a\.gd {2}\d+\ntests\/test_a\.gd {2}0\n2 files/);
  assert.match(await good(project, 'search', { text: 'coyote (' }), /^game\/a\.gd:2: # Coyote \(time\)\n1 line$/);
  assert.match(await good(project, 'search', { text: '^extends \\w+$', pattern: true, match: 'game/*' }), /a\.gd:1/);
  await no(2, /no right pattern/, project, 'search', { text: '(', pattern: true });
  const shell = cli(['project', 'files', 'match=game/*', '--project', project]);
  assert.deepEqual([shell.code, shell.text], [0, (await good(project, 'files', { match: 'game/*' }))]);
  await no(1, /no Godot project.*op new|no Godot project/, folder(), 'info');
});

test('export for the web with the small template of the studio alone, as in a sandbox without the official ones', async () => {
  const project = make({ 'main.tscn': '[gd_scene format=3]\n\n[node name="Main" type="Node2D"]\n', 'export_presets.cfg': '[preset.0]\n\nname="Web"\nplatform="Web"\nrunnable=true\nexport_filter="all_resources"\ninclude_filter=""\nexclude_filter="tools/*"\nscript_export_mode=2\nexport_path=""\n\n[preset.0.options]\n\ncustom_template/release="res://tools/web/web_2d.zip"\nvariant/thread_support=false\n' });
  put(join(project, 'project.godot'), FILE.replace('[display]', 'run/main_scene="res://main.tscn"\n\n[display]'));
  assert.match(await good(project, 'exports'), /template missing/);
  put(join(project, 'tools', 'web', 'web_2d.zip'), readFileSync(new URL('../../web/web_2d.zip', import.meta.url)));
  put(join(project, 'tools', 'web', '.gdignore'), '');
  assert.doesNotMatch(await good(project, 'exports'), /template missing/);
  await no(1, /debug template for Web is not in/, project, 'export', { preset: 'Web', debug: true });
  assert.match(await good(project, 'export', { preset: 'Web' }), /index\.wasm [\d.]+ MB/);
});

test('import and export: what is broken is red, what is made is really there', async (t) => {
  const project = make({ 'main.tscn': '[gd_scene format=3]\n\n[node name="Main" type="Node2D"]\n', 'export_presets.cfg': '[preset.0]\n\nname="Web"\nplatform="Web"\nrunnable=true\nexport_filter="all_resources"\ninclude_filter=""\nexclude_filter=""\nscript_export_mode=2\nexport_path="../out/index.html"\n\n[preset.0.options]\n\nvariant/thread_support=false\n' });
  put(join(project, 'project.godot'), FILE.replace('[display]', 'run/main_scene="res://main.tscn"\n\n[display]'));
  assert.match(await good(project, 'exports'), /^Web \(Web\) {2}to \.\.\/out\/index\.html {2}\[template missing\]\nTemplates belong in .*export_templates/);
  await no(1, /template for Web is not in/, project, 'export', { preset: 'web' });
  await no(2, /Did you mean "Web"/, project, 'export', { preset: 'Wep' });
  await no(1, /not inside the project/, project, 'export', { preset: 'Web', to: '../x.pck', pack: true });
  assert.match(await good(project, 'export', { preset: 'Web', pack: true }), /^res:\/\/build\/web\.pck is there: web\.pck \d+ KB\n/);
  assert.ok(statSync(join(project, 'build', 'web.pck')).size > 500);
  put(join(project, 'bad.png'), 'no picture');
  await no(1, /Imported, with \d+ errors?:\n[\s\S]*bad\.png/, project, 'import');
  if (!existsSync(TEMPLATES) || !readdirSync(TEMPLATES, { recursive: true }).some((f) => f.endsWith('web_nothreads_release.zip'))) return t.skip(      // Godot itself makes the folder, and leaves it empty
    'no export templates on this machine');
  const mine = join(process.env.XDG_DATA_HOME, 'godot');
  mkdirSync(mine, { recursive: true });
  rmSync(join(mine, 'export_templates'), { recursive: true, force: true });      // the import made an empty one
  symlinkSync(TEMPLATES, join(mine, 'export_templates'));
  rmSync(join(project, 'bad.png'));
  await no(1, /not inside the project/, project, 'export', { preset: 'Web' });
  assert.match(await good(project, 'export', { preset: 'Web', to: 'build/web/index.html' }), /index\.wasm [\d.]+ MB/);
  assert.ok(readdirSync(join(project, 'build', 'web')).includes('index.html'));
});
