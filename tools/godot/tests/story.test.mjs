// The story of help tool=story, done for real: from an empty project to a room that plays, only with these tools. Then the hero walks
// over the plate, the door opens by its signal, and he goes through.  STORY_PICTURES=<folder> keeps the project and three pictures.
import assert from 'node:assert/strict';
import { mkdirSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { PROJECT, folder, put } from './helper.mjs';
import { png } from './world.mjs';
import { call } from '../lib/call.mjs';
import { MAX } from '../lib/words.mjs';
import { godot } from '../lib/godot.mjs';
import { load } from '../lib/registry.mjs';
import { STORY, told } from '../lib/story.mjs';

const hex = (text) => [1, 3, 5].map((i) => parseInt(text.slice(i, i + 2), 16)).concat(255);
const [NONE, LINE, STONE, LIGHT, DARK, MOSS, COAT, SKIN, HAIR, WOOD, GOLD] = [[0, 0, 0, 0], ...['#151a26', '#4a5670', '#66759a', '#333c52', '#7fb069', '#c8553d', '#f2c79a', '#5b3a29', '#8a5a34', '#e8a33d'].map(hex)];

/** 0 to 15: ground for up 1 + right 2 + down 4 + left 8, with moss on top and a dark line where it ends. 16: a plank. */
function tile(n, x, y) {
  if (n === 16) return y < 5 ? (y === 0 ? GOLD : y === 4 || x % 8 === 7 ? LINE : WOOD) : NONE;
  if (n > 16) return NONE;
  if (!(n & 1) && y < 4) return y === 0 || (y < 3 + (x % 3 ? 0 : 1)) ? MOSS : LINE;
  if ((!(n & 2) && x === 15) || (!(n & 4) && y === 15) || (!(n & 8) && x === 0)) return LINE;
  const row = y >> 3, a = (x + row * 8) % 16, b = y % 8;
  return a === 15 || b === 7 ? DARK : a === 0 || b === 0 ? LIGHT : STONE;
}

/** Six cells of 16 x 24: two that breathe, four that run. The feet stand on the last line. */
function hero(n, x, y) {
  const run = n >= 2, bob = run ? [0, 1, 0, 1][n - 2] : n, k = y - bob;
  const legs = run ? [[4, 11], [6, 9], [11, 4], [9, 6]][n - 2] : [5, 9];
  if (y >= 19) return legs.some((l) => x >= l && x < l + 3) ? (y >= 22 ? LINE : DARK) : NONE;
  if (k >= 2 && k < 10 && x >= 4 && x < 12) return k < 5 || x < 6 ? HAIR : x === 10 && k === 6 ? LINE : SKIN;
  if (k >= 10 && y < 19 && x >= 4 && x < 12) return k === 15 ? GOLD : COAT;
  return NONE;
}

const PICTURES = {
  'art/tiles.png': png(128, 48, (x, y) => tile((x >> 4) + (y >> 4) * 8, x % 16, y % 16)),
  'art/hero.png': png(96, 24, (x, y) => hero(x >> 4, x % 16, y)),
  'art/door.png': png(16, 32, (x, y) => (x < 2 || x > 13 || y === 0 || y === 31 ? LINE : y % 10 === 5 ? GOLD : x % 4 === 1 ? DARK : WOOD)),
};

const PLAY = (pictures) => `extends SceneTree
func _initialize() -> void:
	play.call_deferred()
func shoot(name: String) -> void:
	if ${JSON.stringify(pictures)} != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(${JSON.stringify(pictures)}.path_join(name))
func steps(many: int) -> void:
	for i in many:
		await physics_frame
func play() -> void:
	var room: Node = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(room)
	var hero: RoomHero = room.get_node("Hero")
	var door: RoomDoor = room.get_node("Door")
	await steps(20)
	print("SEEN start ", roundi(hero.position.x), " ", roundi(hero.position.y), " ", hero.is_on_floor(), " ", door.is_open, " ", hero.body.animation)
	await shoot("1_start.png")
	Input.action_press("right")
	await steps(80)
	print("SEEN plate ", door.is_open, " ", hero.body.animation)
	await shoot("2_door.png")
	await steps(80)
	Input.action_release("right")
	await steps(10)
	print("SEEN end ", hero.position.x > 232, " ", hero.is_on_floor())
	await shoot("3_through.png")
	quit()
`;

test('help tells the whole story in one answer', async () => {
  const text = (await call(await load(), 'help', { tool: 'story' })).text;
  assert.equal(text, told());
  assert.ok(text.length < MAX, `${text.length} characters`);
});

test('from an empty project to a room that plays, only with these tools', async () => {
  const tools = await load();
  const root = folder({ 'project.godot': PROJECT, ...STORY.files, ...PICTURES });
  const began = Date.now();
  for (const s of STORY.steps) {
    const got = await call(tools, s.tool, { op: s.op, ...s.args }, { cwd: root });
    assert.equal(got.code, 0, `${s.tool} ${s.op}: ${got.text}`);
    if (s.args.marks) assert.match(got.text, /H {2}cell \[2,9\] {2}middle \[40,152\] {2}feet \[40,160\][\s\S]*P {2}cell \[8,9\][^\n]*feet \[136,160\][\s\S]*D {2}cell \[13,9\][^\n]*feet \[216,160\]/, 'the places in the next step are the ones that this answer gives');
    if (s.op === 'check' || s.op === 'broken') assert.match(got.text, /none broken/);
    if (process.env.STORY_PICTURES) console.log(`# ${((Date.now() - began) / 1000).toFixed(1)} s  ${s.tool} ${s.op}: ${got.text.split('\n')[0]}`);
  }
  const to = process.env.STORY_PICTURES ?? '';
  if (to) mkdirSync(to, { recursive: true });
  put(join(root, 'play.gd'), PLAY(to));
  const said = await godot(['--fixed-fps', '60', '-s', 'play.gd'], { project: root, screen: Boolean(to), limit: 60_000 });
  assert.deepEqual(said.text.match(/^SEEN .*$/gm), ['SEEN start 40 160 true false idle', 'SEEN plate true run', 'SEEN end true true'], said.text);
  assert.deepEqual(said.errors, []);
});
