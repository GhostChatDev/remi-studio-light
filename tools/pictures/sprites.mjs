#!/usr/bin/env node
// 3D as the helper of a 2D game: a 3D body with bones and moves (.glb), or a still thing, becomes flat pictures, pixel or painted, from the side,
// from above, in eight directions or iso. One size, one light, one line for all of them; a new move costs no drawing. In the folder of the game:
//   node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero view=side height=64
//   node tools/pictures/sprites.mjs                                                       all keys
// Written: art/<name>.png, .json (SprSheet of kit/sprite) and .tres (SpriteFrames for an AnimatedSprite2D, needs no kit). It needs Godot, and a screen or xvfb-run.
import { existsSync, mkdirSync, readFileSync, readdirSync, realpathSync, writeFileSync } from 'node:fs';
import { dirname, extname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { fromWord, understand } from '../godot/lib/args.mjs';
import { context } from '../godot/lib/context.mjs';
import { cache, locked, mark } from '../godot/lib/files.mjs';
import { hasScreen, onPath, program } from '../godot/lib/godot.mjs';
import { Misread, Refusal } from '../godot/lib/words.mjs';

const SPRITES = join(dirname(fileURLToPath(import.meta.url)), 'sprites.gd');
/** A path as it stands in a command of a shell. */
const quoted = (path) => (/^[\w./:~+@-]+$/.test(path) ? path : `"${process.platform === 'win32' ? path : path.replace(/["$`\\]/g, '\\$&')}"`);

export const ARGS = {
  file: { type: 'string', says: 'the 3D file, seen from where you are. None yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes one (bare at the end: without his sword)', required: true }, name: { type: 'string', says: 'of the pictures: art/<name>.png, .json and .tres', required: true },
  look: { type: 'string', says: 'pixel (few colours, a line around) or painted (soft, two tones)', one_of: ['pixel', 'painted'] },
  view: { type: 'string', says: 'side; front; above (down, right, up); eight (all directions, five drawn); iso (two drawn)', one_of: ['side', 'front', 'above', 'eight', 'iso'] },
  height: { type: 'integer', says: 'px from feet to head (a still thing: its longest side): pixel 64, painted 200 if not said', min: 16, max: 320 }, frames: { type: 'integer', says: 'pictures of each move, 8', min: 2, max: 24 },
  moves: { type: 'array', items: 'string', says: 'only these moves; all if not said' }, turn: { type: 'integer', says: 'degrees, if he looks the wrong way: 180 when he shows his back in view front, -90 when he looks right there, 90 when left', min: -180, max: 180 }, bright: { type: 'integer', says: 'percent, 100; 160 for a 3D file that comes out too dark', min: 40, max: 250 },
  line: { type: 'number', says: 'painted: how thick the line around is, 1; 0 for none', min: 0, max: 4 }, replace: { type: 'boolean', says: 'true: over pictures of this name that another tool made' },
};

/** A small project of its own with the kit that makes pictures of 3D bodies: so it works for every game, and none has to carry the kit. */
async function room(ctx) {
  const own = join(ctx.project, 'kit');
  const kits = existsSync(join(own, 'sprite', 'spr_bake.gd')) && existsSync(join(own, 'test')) ? own : join(ctx.studio, 'proof', 'arcade', 'kit');
  const files = ['sprite', 'test'].flatMap((kit) => readdirSync(join(kits, kit), { withFileTypes: true }).filter((e) => e.isFile()).map((e) => `${kit}/${e.name}`));
  const place = join(cache('sprites'), mark(files.map((f) => readFileSync(join(kits, f), 'utf8')).join('\n')));
  return locked(`sprites-${mark(place)}`, async () => {
    if (existsSync(join(place, 'ready'))) return place;
    for (const f of files) { mkdirSync(dirname(join(place, 'kit', f)), { recursive: true }); writeFileSync(join(place, 'kit', f), readFileSync(join(kits, f))); }
    writeFileSync(join(place, 'project.godot'), 'config_version=5\n[application]\nconfig/name="pictures"\nconfig/features=PackedStringArray("4.7")\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n');
    const said = await ctx.godot(['--import'], { project: place, limit: 300_000 });
    if (said.code !== 0) throw new Refusal(`The room for the pictures could not be made.\n${said.text.trim().split('\n').slice(-5).join('\n')}`);
    writeFileSync(join(place, 'ready'), '');
    return place;
  }, ctx.signal);
}

/** 3D is the helper, the game stays 2D: a body with bones becomes flat pictures of one light, one size and one line, from every side the game needs. */
export async function sprites(ctx, { file, name, look: style = 'pixel', view = 'side', height = style === 'painted' ? 200 : 64, frames = 8, moves = [], turn, bright, line = 1, replace = false }) {
  program();
  const { project } = ctx, studio = ctx.maybeStudio;
  const body = resolve(ctx.cwd, file);
  if (!['.glb', '.gltf'].includes(extname(body).toLowerCase()) || !existsSync(body)) throw new Refusal(`${file} is no 3D file (.glb, .gltf) that is there. No 3D body yet? python3 -B ${studio ? quoted(join(studio, 'tools/painted/frog.py')) : 'tools/painted/frog.py of the studio'} bodies/hero.glb makes one from numbers with eight moves (needs numpy and Pillow; the word bare at the end: without his sword); how to make your own from it: handbook what="43 §9".`, 2);
  if (!/^[a-z][a-z0-9_]*$/.test(name)) throw new Refusal('name= is small letters, numbers and _: hero, foe_bat.', 2);
  const taken = ['.png', '.json', '.tres'].filter((e) => existsSync(join(project, 'art', name + e)));
  if (taken.length && !taken.includes('.tres') && !replace) throw new Refusal(`art/${name}${taken[0]} is there already and was not made by this tool: the game may need it as it is. Take another name (${name}_new), or say replace=true.`);
  // Two of the studio's own games hold their bodies in another way: one looks along +X, the other away from us and is darker.
  const own = !studio ? '' : relative(studio, body).replaceAll('\\', '/');
  turn ??= /^starters\/adventure\/art\/(hero|foe)\.glb$/.test(own) ? -90 : own === 'starters/sneak-shoot/art/ranger.glb' ? 180 : 0;
  bright ??= own.startsWith('starters/sneak-shoot/') ? 160 : 100;
  if (dirname(body) === join(resolve(project), 'bodies') && !existsSync(join(project, 'bodies', '.gdignore'))) writeFileSync(join(project, 'bodies', '.gdignore'), '');    // the game needs only the pictures
  if (!hasScreen() && !onPath('xvfb-run')) return { text: 'There is no screen here (and no xvfb-run), so Godot can not draw. Pictures of a 3D body can not be taken here.', red: true, pictures: [] };
  return locked(`sprites-in-${mark(project)}`, async () => {
    const place = await room(ctx);
    const out = join(project, 'art', name);
    const began = `${process.pid}-${Date.now().toString(36)}`;
    const preview = join(cache('pictures'), `sprites-${began}.png`), job = join(cache('pictures'), `sprites-${began}.json`);
    mkdirSync(dirname(out), { recursive: true });
    writeFileSync(job, JSON.stringify({ file: body, out, res: `res://art/${name}`, preview, look: style, view, height, frames, moves: [...new Set(moves)], turn, bright, line }));
    const said = await ctx.godot(['-s', SPRITES, '--', job], { project: place, screen: true, limit: 600_000 });
    const made = /^SPRITES (.*)$/m.exec(said.text), wrong = /^WRONG (.*)$/m.exec(said.text);
    if (!made) throw new Refusal(wrong ? `No pictures: ${wrong[1]}.` : said.late ? 'No pictures: it took longer than 10 minutes. Take fewer moves, fewer frames or a smaller height.' : `The pictures could not be made.\n${said.text.trim().split('\n').slice(-5).join('\n')}`);
    const { pictures, width, height: tall, moves: names, shown, dark, still, feet } = JSON.parse(made[1]);
    await ctx.godot(['--import'], { project, limit: 300_000 });
    const some = names.length > 24 ? `${names.slice(0, 24).join(', ')} and ${names.length - 24} more` : names.join(', ');
    return { text: [`${pictures} pictures of ${body} are in art/${name}.png (${width} x ${tall} px). Moves: ${some}.`,
      `Any 2D game: an AnimatedSprite2D with sprite_frames = art/${name}.tres and offset = Vector2(0, ${feet}); then its position is the feet. ${style === 'pixel' ? 'Pixels stay sharp with texture_filter = 1 (nearest).' : 'Painted pictures want texture_filter = 2 (linear).'}`,
      `In code: load("res://art/${name}.tres"), its get_meta("feet") is that offset. On a hero of kit/action: hero.set_skin(sprite), not add_child. With kit/sprite: SprSheet.open("res://art/${name}").`,
      ...(still ? ['It has no moves, so there is one picture for each side ("still").'] : []),
      ...(view === 'front' ? [] : ['Looking left is the same picture with flip_h = true.']),
      `LOOK at the picture${shown.length < names.length ? ` (${shown.length} of ${names.length} moves are on it)` : ''}: ${view === 'side' ? 'he must look to the right' : view === 'front' ? 'he must look at us' : view === 'iso' ? 'the first row looks down to the right' : 'the first row looks down, at us'}. If not, make him once with view=front: he shows his back there: turn=180; he looks to the right: turn=-90; to the left: turn=90.${dark ? ' It is very DARK: make it again with bright=160.' : ''}`].join('\n'), red: false, pictures: [preview] };
  }, ctx.signal);
}

async function main(words) {
  if (!words.length) {
    console.log(`node tools/pictures/sprites.mjs file=bodies/hero.glb name=hero view=side height=64      in the folder of the game\n${Object.entries(ARGS).map(([k, r]) => `  ${k}${r.required ? ' (needed)' : ''}: ${r.says}${r.one_of ? `; one of ${r.one_of.join(', ')}` : ''}`).join('\n')}`);
    return 0;
  }
  const given = {};
  for (const word of words) {
    const pair = /^([a-z]+)=([\s\S]*)$/.exec(word);
    if (!pair) throw new Misread(`"${word}": write key=value. Without a word this command lists its keys.`);
    given[pair[1]] = ARGS[pair[1]] ? fromWord(ARGS[pair[1]], pair[2]) ?? pair[2] : pair[2];
  }
  const stop = new AbortController();
  for (const signal of ['SIGINT', 'SIGTERM']) process.once(signal, () => stop.abort(new Refusal('Stopped.')));
  const got = await sprites(context({ signal: stop.signal }), understand(ARGS, given));
  console.log([got.text, ...got.pictures.map((p) => `picture: ${p}`)].join('\n'));
  return got.red ? 1 : 0;
}

if (process.argv[1] && realpathSync(process.argv[1]) === realpathSync(fileURLToPath(import.meta.url))) {
  try { process.exitCode = await main(process.argv.slice(2)); } catch (error) {
    console.error(error instanceof Refusal ? error.message : error);
    process.exitCode = error.code === 2 ? 2 : 1;
  }
}
