// The running game with pictures: what is in them, where the mouse lands, buttons on the screen, and that skipped drawing changes nothing.
import assert from 'node:assert/strict';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import test, { after, before } from 'node:test';
import { app, until } from './helper.mjs';
import { project, standing, toy } from './toy.mjs';
import { job } from '../lib/godot.mjs';

let root, a;
const game = (op, args = {}) => a.call('game', { op, project: root, ...args });
const good = async (op, args) => { const s = await game(op, args); assert.equal(s.red, false, s.text); return s; };
const pathOf = (s) => /picture: (.*)$/m.exec(s.text)[1];
before(async () => {
  root = await toy({ 'shots/.gdignore': '' });               // a picture there starts no import

  a = await app('new');
});
after(() => a.end());

/** The colours at some places of a picture, as Godot reads them. */
async function colours(path, places) {
  const script = join(root, '..', `colours-${process.pid}.gd`);
  writeFileSync(script, `extends "${new URL('../gd/job.gd', import.meta.url).pathname}"\nfunc work(data: Dictionary) -> Variant:\n\tvar image := Image.load_from_file(data.path)\n\treturn {"size": [image.get_width(), image.get_height()], "at": data.places.map(func(p: Array) -> String: return image.get_pixel(int(p[0]), int(p[1])).to_html(false))}\n`);
  return (await job(script, { path, places })).value;
}

test('a small picture is enlarged by a whole number, and the mouse counts in its pixels', async () => {
  await good('start');                                             // 320 x 180 in a window of 960 x 600, with black bars
  await good('step', { n: 2 });
  const shot = await good('shot');
  assert.match(shot.text, /^1280 x 720; the game draws 320 x 180/);
  assert.equal(shot.content[1].type, 'image');
  const seen = await colours(pathOf(shot), [[290 * 4, 155 * 4], [278 * 4, 155 * 4], [2, 718]]);
  assert.deepEqual(seen, { size: [1280, 720], at: ['ff0000', '203040', '203040'] });
  await good('step', { do: ['mouse 1160 620'] });
  assert.match((await good('get', { what: ['scene.get_global_mouse_position()', 'hero.seen'] })).text, /Vector2\(290, 155\)[\s\S]*\["moved", Vector2\(290, 155\)/);
  await good('step', { n: 3, do: ['touch 400 400'] });
  assert.match((await good('get', { what: ['hero.seen'] })).text, /\["InputEventScreenTouch", 0, Vector2\(100, 100\)\]/);
});

test('buttons are listed and clicked by their words; a covered or a disabled one is not', async () => {
  const ui = await good('ui');
  assert.match(ui.text, /Button "Start" at 160 102\n/);
  assert.match(ui.text, /Button "Later" at 920 102 {2}\(disabled\)/);
  assert.match(ui.text, /Button "Covered" at \d+ \d+ {2}\(covered\)/);
  assert.match(ui.text, /LineEdit "Your name" at 1000 262/);
  assert.match((await good('click', { text: 'start', show: ['scene.clicked'] })).text, /Clicked Button "Start"[\s\S]*clicked = \["Start"\]/);
  await good('input', { do: ['click 160 102'], show: ['scene.clicked'] }).then((s) => assert.match(s.text, /\["Start", "Start"\]/));
  assert.match((await game('click', { text: 'Covered' })).text, /covered by .*Over/);
  assert.match((await game('click', { text: 'Later' })).text, /disabled/);
  assert.match((await game('click', { text: 'Buy' })).text, /no "Buy"[\s\S]*Button "Start"/);
  assert.match((await good('eval', { code: 'scene.clicked.size()' })).text, /^2\n/);
  await good('eval', { code: 'var twin = Button.new()\ntwin.text = "Covered"\ntwin.position = Vector2(20, 60)\ntwin.pressed.connect(func(): scene.clicked.append("Twin"))\nscene.get_node("Hud").add_child(twin)' });
  assert.match((await good('click', { text: 'Covered', show: ['scene.clicked[-1]'] })).text, /= "Twin"/, 'of two with one word the one that can be reached');
  await good('click', { text: 'Your name' });
  await good('input', { do: ['text Åsa, 7'] });
  assert.match((await good('get', { what: ['Hud/Name.text'] })).text, /"Åsa, 7"/);
});

test('the real pointer goes along, and what the window system says late about it never comes into a click', async () => {
  await good('eval', { code: 'scene.clicked.clear()' });
  for (let i = 0; i < 40; i++) {                                         // each time from another corner; one click in five was lost before
    await good('step', { do: [`mouse ${i % 2 ? 940 : 10} ${100 + i}`] });
    await good('click', { text: 'Start' });
  }
  assert.match((await good('get', { what: ['scene.clicked.size()'] })).text, /= 40\n/);
});

test('a strip has one picture for each moment, and around takes the part round a node', async () => {
  const strip = await good('strip', { count: 4, every: 10, do: ['hold go_right'], to: 'shots/run.png' });
  assert.match(strip.text, /^Steps (\d+), \d+, \d+, \d+\./);
  assert.ok(existsSync(join(root, 'shots/run.png')));
  const { size } = await colours(join(root, 'shots/run.png'), [[0, 0]]);
  assert.ok(size[0] <= 1560 && size[0] > 1000, `${size}`);
  const near = await good('shot', { around: 'hero' });
  assert.match(near.text, /^hero, \d+ x \d+/);
  const [w, h] = readSize(pathOf(near));
  assert.deepEqual((await colours(pathOf(near), [[w / 2, h / 2]])).at, ['00ff00'], 'the hero is in the middle');
  assert.match((await game('shot', { to: '../x.png' })).text, /not inside/);
  await good('step', { do: ['release all'] });
});

const readSize = (path) => { const b = readFileSync(path); return [b.readUInt32BE(16), b.readUInt32BE(20)]; };

test('steps that were not drawn change neither the game nor the picture', async () => {
  const walk = async (pictures) => {
    await good('start', { pictures });
    const s = await good('step', { n: 60, do: ['hold go_right for 50', 'tap jump at 20'], show: ['hero.position', 'RenderingServer.render_loop_enabled'] });
    return [s.text.split('\n').slice(0, 2), readFileSync(pathOf(await good('shot'))).toString('base64')];
  };
  const [few, fewPicture] = await walk('few');
  const [all, allPicture] = await walk('all');
  const [none] = await good('start', { pictures: 'none' }).then(async () => [(await good('step', { n: 60, do: ['hold go_right for 50', 'tap jump at 20'], show: ['hero.position'] })).text.split('\n')[0]]);
  assert.match(few[1], /false/);
  assert.match(all[1], /true/);
  assert.equal(few[0], all[0]);
  assert.equal(few[0], none);
  assert.ok(fewPicture === allPicture, 'the same picture, byte by byte');
  assert.match((await game('shot')).text, /without pictures/);
});

test('a game that asks what is on the screen, or waits for a picture, is drawn all the time', async () => {
  const mine = await toy({ 'foe.gd': 'extends Node2D\nvar hp: int = 4\nvar out: int = 0\nfunc _init() -> void:\n\tadd_to_group("foes")\nfunc _ready() -> void:\n\tvar eye := VisibleOnScreenNotifier2D.new()\n\teye.screen_exited.connect(func() -> void: out = Engine.get_physics_frames())\n\tadd_child(eye)\nfunc _physics_process(_d: float) -> void:\n\tposition.x += 3\n' });
  const out = async (pictures) => {
    await a.call('game', { op: 'start', project: mine, pictures });
    return (await a.call('game', { op: 'step', project: mine, n: 90, show: ['foe#1.out'] })).text.split('\n')[0];
  };
  const few = await out('few');
  assert.match(few, /= [1-9]\d$/);
  assert.equal(few, await out('all'));
  await a.call('game', { op: 'stop', project: mine });
});

test('when the server is killed hard, the game goes and its screen too, also out of an endless loop', async () => {
  for (const wish of ['', 'loop']) {
    const mine = await toy();
    const b = await app('new');
    await b.call('game', { op: 'start', project: mine, patience: 60 });
    await b.call('game', { op: 'set', project: mine, name: 'Save.wish', value: wish });
    if (wish) b.send('tools/call', { name: 'game', arguments: { op: 'step', project: mine } });
    await new Promise((r) => setTimeout(r, 300));
    assert.ok(standing(mine) >= 1);
    b.child.kill('SIGKILL');
    assert.ok(await until(() => standing(mine) === 0, 8000), `with "${wish}" ${standing(mine)} programs are left`);
  }
});

test('a large picture is shrunk, a scaled window still gets the mouse right, and perf gives numbers', async () => {
  put_project();
  await good('start', { size: '1600x900' });
  const shot = await good('shot');
  assert.match(shot.text, /^1280 x 720; the game draws 1600 x 900/);
  await good('step', { do: ['mouse 640 360'] });
  assert.match((await good('eval', { code: 'scene.get_global_mouse_position()' })).text, /^Vector2\((160|159\.99\d+), (90|89\.99\d+)\)/);
  const perf = await good('perf', { n: 30 });
  assert.match(perf.text, /physics: \d+\.\d\d ms[\s\S]*picture: \d+\.\d\d ms[\s\S]*nodes, 0 without a parent/);
});
const put_project = () => writeFileSync(join(root, 'project.godot'), project().replace('mode="viewport"', 'mode="canvas_items"'));
