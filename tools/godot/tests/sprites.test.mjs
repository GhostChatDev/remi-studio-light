// tools/pictures/sprites.mjs: a 3D body becomes flat pictures that a 2D game really shows. With real Godot and, where there is none, a pretended screen.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { copyFileSync, existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { PROJECT, STUDIO, folder, inStudio } from './helper.mjs';
import { hasScreen, onPath, program } from '../lib/godot.mjs';
import { hash } from '../lib/kits.mjs';

const canDraw = hasScreen() || Boolean(onPath('xvfb-run'));
const only = { skip: !inStudio ? 'the bodies lie in the studio' : !canDraw && 'NOT CHECKED: no screen and no xvfb-run' };
const art = join(STUDIO, 'starters', 'adventure', 'art');
const game = folder({ 'project.godot': PROJECT }, 'a game with a space');
const run = (given) => {
  const words = Object.entries(given).map(([k, v]) => `${k}=${v}`);
  const r = spawnSync(process.execPath, [join(STUDIO, 'tools', 'pictures', 'sprites.mjs'), ...words], { cwd: game, encoding: 'utf8' });
  return { code: r.status, text: r.stdout + r.stderr };
};
const godot = (script, ...words) => {
  const file = join(game, `job${Math.random().toString(36).slice(2)}.gd`);
  writeFileSync(file, script);
  const r = spawnSync(program(), ['--headless', '--path', game, '-s', file, '--', ...words], { encoding: 'utf8' });
  return JSON.parse(/^READ (.*)$/m.exec(r.stdout)?.[1] ?? assert.fail(r.stdout + r.stderr));
};
/** Loads what was made as a game does, and says what is in it. */
const inGame = (name) => godot(`extends SceneTree
func _init() -> void:
	var frames: SpriteFrames = load("res://art/${name}.tres")
	var canvas := {}
	var empty := 0
	for move in frames.get_animation_names():
		for i in frames.get_frame_count(move):
			var picture := frames.get_frame_texture(move, i) as AtlasTexture
			canvas[picture.get_size()] = true
			empty += int(picture.atlas == null or picture.atlas.get_image().get_region(picture.region).get_used_rect().size.y < 8)
	print("READ ", JSON.stringify({"moves": frames.get_animation_names(), "canvases": canvas.size(), "even": int(canvas.keys()[0].y) % 2 == 0, "empty": empty, "feet": frames.get_meta("feet")}))
	quit()
`);

for (const [name, given, views] of [['flat', { look: 'pixel', view: 'side', height: 48 }, ['']], ['soft', { look: 'painted', view: 'above', height: 120 }, ['_down', '_right', '_up']]]) {
  test(`${given.look}, ${given.view}: a game can show them, all on one canvas with the feet on one point`, only, () => {
    const got = run({ file: join(art, 'hero.glb'), name, frames: 4, moves: 'idle,run', ...given });
    assert.equal(got.code, 0, got.text);
    assert.ok(existsSync(/^picture: (.+)$/m.exec(got.text)[1]));
    const read = inGame(name);
    assert.deepEqual([...read.moves].sort(), views.flatMap((v) => [`idle${v}`, `run${v}`]).sort());
    assert.deepEqual([read.canvases, read.even, read.empty], [1, true, 0]);
    assert.ok(read.feet < 0);
    assert.equal(JSON.parse(readFileSync(join(game, 'art', `${name}.json`), 'utf8')).clips[`run${views[0]}`].loop.length, 4);
  });
}

test('a thing without moves gives one picture for each side', only, () => {
  const got = run({ file: join(art, 'barrel.glb'), name: 'barrel', view: 'iso', height: 32 });
  assert.equal(got.code, 0, got.text);
  const read = inGame('barrel');
  assert.deepEqual([[...read.moves].sort(), read.canvases, read.empty], [['still_down_right', 'still_up_right'], 1, 0]);
});

test('what the game has already is not painted over without a word', only, () => {
  mkdirSync(join(game, 'art'), { recursive: true });
  writeFileSync(join(game, 'art', 'mine.png'), 'mine');
  const given = { file: join(art, 'barrel.glb'), name: 'mine', height: 32 };
  const got = run(given);
  assert.notEqual(got.code, 0);
  assert.match(got.text, /replace=true/);
  assert.equal(readFileSync(join(game, 'art', 'mine.png'), 'utf8'), 'mine');
  assert.equal(run({ ...given, replace: true }).code, 0);
  assert.equal(run(given).code, 0, 'its own pictures it makes anew');
});

test('what can not be made is said in plain words, and far too much before the work', only, () => {
  mkdirSync(join(game, 'bodies'), { recursive: true });
  copyFileSync(join(art, 'hero.glb'), join(game, 'bodies', 'hero.glb'));
  for (const [given, says] of [[{ file: 'none.glb', name: 'x' }, /no 3D file[\s\S]*frog\.py/], [{ file: 'bodies/hero.glb', name: 'My Hero' }, /small letters/], [{ file: 'bodies/hero.glb', name: 'x', moves: 'fly_away' }, /no move "fly_away".*idle/s],
    [{ file: 'bodies/hero.glb', name: 'x', view: 'under' }, /view[\s\S]*eight/], [{ file: 'bodies/hero.glb', name: 'x', view: 'eight', height: 320, frames: 24 }, /too much at once/]]) {
    const got = run(given);
    assert.notEqual(got.code, 0);
    assert.match(got.text, says);
  }
  assert.ok(existsSync(join(game, 'bodies', '.gdignore')), 'a body is no part of the game: Godot does not import it');
});

test('what goes round goes round, what is done once is done once', { skip: !inStudio && 'needs kit sprite' }, () => {
  for (const kit of ['sprite', 'test']) {
    mkdirSync(join(game, 'kit', kit), { recursive: true });
    for (const f of kit === 'test' ? ['test_kit.gd'] : ['spr_bake.gd', 'spr_ink.gd', 'spr_palette.gd', 'spr_sheet.gd']) copyFileSync(join(STUDIO, 'proof', 'arcade', 'kit', kit, f), join(game, 'kit', kit, f));
  }
  spawnSync(program(), ['--headless', '--path', game, '--import'], { encoding: 'utf8' });
  const said = godot(`extends SceneTree
func _init() -> void:
	var maker: GDScript = load(OS.get_cmdline_user_args()[0])
	var said := {}
	for move: String in ["idle", "Run", "walk_fast", "wind", "Armature|Run", "stand_up", "flying_kick", "Run_Stop", "strike", "runAttack", "land"]:
		said[move] = maker._goes_round(move)
	print("READ ", JSON.stringify(said))
	quit()
`, join(STUDIO, 'tools', 'pictures', 'sprites.gd'));
  assert.deepEqual(Object.keys(said).filter((m) => said[m]).sort(), ['Armature|Run', 'Run', 'idle', 'walk_fast', 'wind']);
});

test('a song that a game makes from the text of the kit is no change of the kit; a changed text is one', () => {
  const kit = folder({ 'songs/night.txt': 'c d e', 'songs/own.wav': 'x', 'bands/moon.txt': 'a', 'snd.gd': 'extends Node\n' });
  const was = hash(kit);
  writeFileSync(join(kit, 'songs', 'night.wav'), 'sound');
  writeFileSync(join(kit, 'bands', 'moon.res'), 'sound');
  assert.equal(hash(kit), was);
  writeFileSync(join(kit, 'songs', 'other.wav'), 'without a text');
  assert.notEqual(hash(kit), was);
  writeFileSync(join(kit, 'songs', 'other.txt'), 'now with one');
  assert.notEqual(hash(kit), was, 'a new text');
});
