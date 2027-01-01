// The tools of Remi Studio Light, the same for both doors (studio.mjs and mcp.mjs). Each one hands its work to a tool of the studio
// (tools/godot/tools); nothing is done anew here. A game has the full list of those for itself: node tools/godot/cli.mjs list
import { existsSync, lstatSync, mkdirSync, readFileSync, readdirSync, readlinkSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { dirname, extname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { understand } from '../tools/godot/lib/args.mjs';
import { context } from '../tools/godot/lib/context.mjs';
import { cache, locked, mark, store } from '../tools/godot/lib/files.mjs';
import { blank, hasScreen, onPath, program } from '../tools/godot/lib/godot.mjs';
import { Kept } from '../tools/godot/lib/kept.mjs';
import { load } from '../tools/godot/lib/registry.mjs';
import { killAll } from '../tools/godot/lib/run.mjs';
import { Refusal, cut } from '../tools/godot/lib/words.mjs';
import { figureText, placeText, presets, python, walkScene } from './paint.mjs';

export const HOME = fileURLToPath(new URL('..', import.meta.url)).replace(/[\\/]$/, '');
const PYTHON = process.env.PYTHON || (process.platform === 'win32' ? 'python' : 'python3');
const SHEET = join(HOME, 'light', 'sheet.gd');
const DYE = join(HOME, 'light', 'dye.gd');
const SPRITES = join(HOME, 'light', 'sprites.gd');
const PLANS = join(HOME, 'light', '2D-GAMES.md');
const HUES = { red: 0, orange: 0.07, yellow: 0.14, green: 0.33, teal: 0.48, blue: 0.62, purple: 0.77, pink: 0.91 };
const BIG = 1_000_000;                       // bytes a picture may have (Ghost Code looks at nothing bigger)
const COMMIT = 'Made files stay only after they are committed: in Ghost Code commit_made_files, else git add -A && git commit (in a folder without git: git init first).';
const PROJECT = { type: 'string', says: 'the folder of the game; the one you stand in if not said' };
const PAINT_TOO = 'A painted look? paint_place paints a place from words, paint_figure a person or a frog; both put it into the game, with a picture.';
process.env.PYTHONDONTWRITEBYTECODE = '1';   // nothing is ever written beside the studio's own files

let studio;
/** A path as it really is, links followed, also a link to what is not there yet. */
function real(path, hops = 0) {
  const at = resolve(path);
  if (dirname(at) === at) return at;
  const here = join(real(dirname(at), hops), at.slice(dirname(at).length).replace(/^[\\/]/, ''));
  let link;
  try { link = lstatSync(here).isSymbolicLink(); } catch { return here; }
  return link && hops < 40 ? real(resolve(dirname(here), readlinkSync(here)), hops + 1) : here;
}

/** Nothing is ever written into the studio. Folders are compared as the disk knows them, so neither a link nor other letters get around it. */
function outside(folder) {
  const home = statSync(HOME);
  for (let at = real(folder); ; at = dirname(at)) {
    let s;
    try { s = statSync(at); } catch { s = undefined; }
    if (s && s.ino === home.ino && s.dev === home.dev) throw new Refusal(`${folder} is inside the studio. Nothing is written there: take a folder of your own for the game.`);
    if (dirname(at) === at) return folder;
  }
}

/** One who writes into a game at a time, also between two commands: else one of two new foes would be lost. */
const alone = (ctx, folder, work) => locked(`light-${mark(real(folder))}`, work, ctx.signal);

/** A path as it stands in a command of a shell. */
export const quoted = (path) => (/^[\w./:~+@-]+$/.test(path) ? path : `"${process.platform === 'win32' ? path : path.replace(/["$`\\]/g, '\\$&')}"`);

/** A tool of the studio, run as it is: its own answer, with nothing cut. */
async function theirs(ctx, name, op, args = {}) {
  studio ??= await load();
  const tool = studio.get(name);
  const got = await (op ? tool.ops[op] : tool).run(ctx, args);
  return typeof got === 'string' ? { text: got, red: false, pictures: [] } : { red: false, pictures: [], ...got };
}

/** The sentence a program says when it is not there; Ghost Code installs Godot when it reads it. */
export function needGodot() {
  try { program(); } catch (error) { throw new Refusal(`godot: command not found\n${error.message}`, 127); }
}

const canDraw = () => hasScreen() || Boolean(onPath('xvfb-run'));
const NO_SCREEN = 'There is no screen here (and no xvfb-run), so Godot can not draw the running game. To see it run: export it for the web, or in Ghost Code show_game.';

/** Makes one sheet of several pictures, smaller until it is under 1 MB. Needs no screen. */
async function sheet(ctx, inputs, name) {
  const to = join(cache('light-pictures'), `${name}-${process.pid}-${Date.now().toString(36)}.png`);
  const said = await ctx.godot(['-s', SHEET, '--', to, String(BIG), ...inputs], { project: blank(), limit: 120_000 });
  if (said.code !== 0 || !existsSync(to)) throw new Refusal(`The pictures could not be put on one sheet.\n${said.text.trim().split('\n').slice(-5).join('\n')}`);
  return to;
}
const small = async (ctx, picture, name) => (statSync(picture).size < BIG ? picture : sheet(ctx, [picture], name));

/** The game's AGENTS.md is what an agent reads by itself: the light studio's commands are written there. It stays under 3000 letters. */
function sign(folder) {
  const page = join(folder, 'AGENTS.md');
  if (!existsSync(page)) return;
  const door = `node ${quoted(relative(folder, join(HOME, 'studio.mjs')).replaceAll('\\', '/'))}`;
  const plays = existsSync(join(folder, 'tests', 'bot.gd')) && kindOf(folder) !== 'platform';
  const block = `Studio (run here): \`${door}\` lists its tools; then \`${door} check_game\`, \`look\`, ${plays ? '\`play_test\`, ' : '\`sprites\`, '}\`handbook '{"words":"jump"}'\`. Commit made files.`;
  const [title, ...rest] = readFileSync(page, 'utf8').split('\n');
  let text = [title, '', block, ...rest].join('\n');
  if (text.length > 3000) text = text.replace(/\n## Next jobs[\s\S]*?(?=\n## |$)/, '\n## Next jobs\nRead only what the job needs: tool `handbook`.\n');
  writeFileSync(page, text);
}

async function startGame(ctx, { kind, folder = '.', title, kits }) {
  if (!kind) {
    const list = await theirs(ctx, 'studio', 'kinds');
    return { text: `Say kind= (and folder=, title=). Kinds of game:\n${list.text}\n${PAINT_TOO}` };
  }
  needGodot();
  const home = outside(resolve(ctx.cwd, folder));
  const got = await alone(ctx, home, async () => {
    const made = await theirs(ctx, 'studio', 'new', { kind, folder: home, title: title ?? '', kits: kits ?? [] });
    if (!made.red) sign(home);
    return made;
  });
  if (got.red) return got;
  const lines = got.text.split('\n').filter((l) => !/^(ok |NEW:| {2})/.test(l));
  return { text: `${lines.join('\n').trim()}\nThe game is in ${home} and can be played. Its AGENTS.md says what to change where.\nNext: check_game, then look.\n${PAINT_TOO}\n${COMMIT}` };
}

async function checkGame(ctx, { words }) {
  needGodot();
  outside(ctx.project);                                            // ctx.project refuses with its own words when this is no game
  const got = await theirs(ctx, 'studio', 'check', words ? { words } : {});
  // Songs that the studio does not carry along: a new game never asked for them.
  let songs = 0;
  const text = got.text.split('\n').filter((l) => !(/^\s*NOT CHECKED: kit\/sound\/(songs|bands)\/\S+ is not in a copy/.test(l) && ++songs)).join('\n');
  return songs ? { ...got, text: text.replace(/\n(?=CHECK: )/, `\n      ${songs} songs of kit sound are not in this studio and were not checked. Nothing to do, unless the game shall play one (SndBox, SndBand): then kit/sound/tools/make_sounds.gd makes it.\n`) } : got;
}

/** A few presses that start the game and move in it: most kinds start with jump; some have other keys. */
const PLAY = ['tap jump at 10', 'hold right at 40 for 90', 'tap jump at 100'];
const OTHER = { platform: ['tap jump at 10', 'hold right at 30 for 125', 'hold jump at 72 for 24', 'hold jump at 118 for 24'], blank: ['tap enter at 10', 'hold right at 30 for 40', 'hold down at 80 for 30', 'hold right at 115 for 40'], town: ['tap jump at 30', 'hold right at 50 for 80', 'tap jump at 120'], adventure: ['tap jump at 30', 'hold right at 50 for 80', 'tap jump at 120'], 'sneak-shoot': ['tap enter at 10', 'hold up at 30 for 60', 'hold right at 90 for 60'] };
function playOf(project) {
  try { return OTHER[JSON.parse(readFileSync(join(project, 'studio.json'), 'utf8')).kind] ?? PLAY; } catch { return PLAY; }
}

/** How large the game's window is: where to click is said in its px, and the pictures of a sheet are smaller. */
function windowOf(project) {
  const text = readFileSync(join(project, 'project.godot'), 'utf8');
  const [w, h] = ['width', 'height'].map((side) => new RegExp(`^window/size/window_${side}_override=(\\d+)`, 'm').exec(text)?.[1] ?? new RegExp(`^window/size/viewport_${side}=(\\d+)`, 'm').exec(text)?.[1]);
  return w && h ? ` Places for click and touch: the window is ${w} x ${h} px, the pictures here are smaller.` : '';
}

async function look(ctx, { do: hands, count = 8, every = 20 }) {
  needGodot();
  const project = outside(ctx.project);
  if (!canDraw()) {
    const art = join(project, 'art');
    const files = existsSync(art) ? readdirSync(art).filter((f) => f.endsWith('.png') && !f.startsWith('place')).sort().slice(0, 12) : [];
    if (!files.length) return { text: `${NO_SCREEN}\nThis game has no drawn art to show instead.`, red: true };
    const picture = await sheet(ctx, files.map((f) => join(art, f)), 'art');
    return { text: `${NO_SCREEN}\nThis is NOT the running game. It is the drawn people and things of the game, left to right and row by row (of a large sheet the top left corner): ${files.join(', ')}. The place behind is painted while the game runs, so it is not shown.`, pictures: [picture] };
  }
  let presses = hands?.length ? hands : playOf(project);
  ctx.kept = new Kept().for(project);
  try {
    const began = await theirs(ctx, 'game', 'start', { seed: 1, saves: 'new' });
    let got;
    try { got = await theirs(ctx, 'game', 'strip', { count, every, do: presses }); } catch (error) {
      if (hands?.length || !(error instanceof Refusal) || !/There is no action or key "jump"/.test(error.message)) throw error;
      presses = ['tap enter at 10', 'hold right at 40 for 60'];    // a game without a jump: keys that every keyboard has
      got = await theirs(ctx, 'game', 'strip', { count, every, do: presses });
    }
    const picture = await small(ctx, got.pictures[0], 'look');
    const red = began.red || got.red;
    const why = red ? await theirs(ctx, 'game', 'errors', {}).then((r) => `RED, whatever the picture shows:\n${r.text}\n`, () => '') : '';
    return { text: `${why}The running game, ${count} pictures, one every ${every} steps (60 steps are a second), with: ${presses.join(', ')}.\n${got.text}\nLOOK at the picture.${windowOf(project)}`, red, pictures: [picture] };
  } finally { await ctx.kept.end('game'); }
}

async function film(ctx, { move }) {
  needGodot();
  outside(ctx.project);
  if (!canDraw()) return { text: `${NO_SCREEN}\nA move can not be filmed here.`, red: true };
  const got = await theirs(ctx, 'look', 'move', { move });
  const pictures = [];
  for (const p of got.pictures) pictures.push(await small(ctx, p, 'film'));
  return { ...got, pictures };
}

async function playTest(ctx, { times = 20, skill }) {
  needGodot();
  outside(ctx.project);
  if (!existsSync(join(ctx.project, 'tests', 'bot.gd')) || !existsSync(join(ctx.project, 'kit', 'action', 'act_input.gd')) || kindOf(ctx.project) === 'platform') throw new Refusal('play_test needs the test player that comes with side-action, castle, duel, endless-run, run-shoot and jazz. In this game write one yourself: a test in tests/ that plays the rules many times and counts who wins (handbook what="41 §3"), then check_game.');
  const got = await theirs(ctx, 'test', 'playtest', { times, ...(skill ? { skill } : {}) });
  return /TOO EASY/.test(got.text) ? { ...got, text: `${got.text}\nA start is easy on purpose. In your game make it harder in game/data.gd until a usual player loses now and then.` } : got;
}

const kindOf = (project) => { try { return JSON.parse(readFileSync(join(project, 'studio.json'), 'utf8')).kind; } catch { return ''; } };

/** Where an added foe stands, in words. */
function placeOf(project, name) {
  const [x, y] = JSON.parse(readFileSync(join(project, 'game', 'cast.json'), 'utf8')).foes[name].at;
  const rows = /const ROOM: Array\[String\] = \[([\s\S]*?)\n\]/.exec(readFileSync(join(project, 'game', 'data.gd'), 'utf8'))?.[1].match(/"[^"]*"/g) ?? [];
  const start = rows.map((r) => r.indexOf('P') - 1).find((i) => i >= 0);
  return `${name} stands at tile [${x}, ${y}] of ROOM in game/data.gd${start === undefined ? '' : `, ${x - start} tiles right of where the hero begins`}. To move it, change "at" in game/cast.json.`;
}

/** The new one in the colour asked for: light/dye.gd paints what the studio had painted in a colour of its own. */
async function dye(ctx, project, what, name, colour) {
  const said = await ctx.godot(['-s', DYE, '--', project, what, name, String(HUES[colour])], { project: blank(), limit: 120_000 });
  const found = /^COLOURS (.*)$/m.exec(said.text);
  if (said.code !== 0 || !found) throw new Refusal(`${name} was added, but could not be painted ${colour}.\n${said.text.trim().split('\n').slice(-5).join('\n')}`);
  const file = join(project, 'game', 'cast.json');
  const cast = JSON.parse(readFileSync(file, 'utf8'));
  cast[`${what === 'foe' ? 'foes' : 'heroes'}`][name].palette = JSON.parse(found[1]);
  store(file, `${JSON.stringify(cast, null, '\t')}\n`);
  await ctx.godot(['--import'], { project, limit: 300_000 });
}

async function add(ctx, { what, name, like, colour }) {
  if (!name) {
    if (what !== 'kit') throw new Refusal('Say name= too. what=kit without a name lists the kits.', 2);
    return theirs(ctx, 'studio', 'kits');
  }
  if (colour && what === 'kit') throw new Refusal('colour= is for a foe or a hero.', 2);
  needGodot();
  const project = outside(ctx.project);
  // The other kinds of game are made from side-action and take its list along, but their rooms are built in their own way: an added one breaks their check.
  if (what !== 'kit' && kindOf(project) !== 'side-action') throw new Refusal(`One more ${what} works only in a side-action game. In this one, write it into game/ (its AGENTS.md says where).`);
  return alone(ctx, project, async () => {
    const got = what === 'kit' ? await theirs(ctx, 'studio', 'kit_add', { kit: name }) : await theirs(ctx, 'studio', 'add', { what, name, like });
    if (got.red) return got;
    if (colour) await dye(ctx, project, what, name, colour);
    const more = what === 'kit' ? [] : [...(what === 'foe' ? [placeOf(project, name)] : []), `Its look is art/${name}.png. The "palette" in cast.json only lists its colours: changing it paints nothing.`];
    return { ...got, text: [got.text, ...more, 'Next: check_game.', COMMIT].join('\n') };
  });
}

/** A small project of its own with the kit that makes pictures of 3D bodies: so it works for every game, and none has to carry the kit. */
async function pictureRoom(ctx) {
  const kits = join(HOME, 'proof', 'arcade', 'kit');
  const files = ['sprite', 'test'].flatMap((kit) => readdirSync(join(kits, kit), { withFileTypes: true }).filter((e) => e.isFile()).map((e) => `${kit}/${e.name}`));
  const room = join(cache('light-sprites'), mark(files.map((f) => readFileSync(join(kits, f), 'utf8')).join('\n')));
  return locked(`light-sprites-${mark(room)}`, async () => {
    if (existsSync(join(room, 'ready'))) return room;
    for (const f of files) { mkdirSync(dirname(join(room, 'kit', f)), { recursive: true }); writeFileSync(join(room, 'kit', f), readFileSync(join(kits, f))); }
    writeFileSync(join(room, 'project.godot'), 'config_version=5\n[application]\nconfig/name="pictures"\nconfig/features=PackedStringArray("4.7")\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n');
    const said = await ctx.godot(['--import'], { project: room, limit: 300_000 });
    if (said.code !== 0) throw new Refusal(`The room for the pictures could not be made.\n${said.text.trim().split('\n').slice(-5).join('\n')}`);
    writeFileSync(join(room, 'ready'), '');
    return room;
  }, ctx.signal);
}

/** 3D is the helper, the game stays 2D: a body with bones becomes flat pictures of one light, one size and one line, from every side the game needs. */
async function sprites(ctx, { file, name, look: style = 'pixel', view = 'side', height = style === 'painted' ? 200 : 64, frames = 8, moves = [], turn, bright, line = 1, replace = false }) {
  needGodot();
  const project = outside(ctx.project);
  const body = resolve(ctx.cwd, file);
  if (!['.glb', '.gltf'].includes(extname(body).toLowerCase()) || !existsSync(body)) throw new Refusal(`${file} is no 3D file (.glb, .gltf) that is there. No 3D body yet? python3 -B ${quoted(join(HOME, 'tools/painted/frog.py'))} bodies/hero.glb makes one from numbers with eight moves (needs numpy and Pillow; the word bare at the end: without his sword); how to make your own from it: handbook what="43 §9".`, 2);
  if (!/^[a-z][a-z0-9_]*$/.test(name)) throw new Refusal('name= is small letters, numbers and _: hero, foe_bat.', 2);
  const taken = ['.png', '.json', '.tres'].filter((e) => existsSync(join(project, 'art', name + e)));
  if (taken.length && !taken.includes('.tres') && !replace) throw new Refusal(`art/${name}${taken[0]} is there already and was not made by this tool: the game may need it as it is. Take another name (${name}_new), or say replace=true.`);
  // Two of the studio's own games hold their bodies in another way: one looks along +X, the other away from us and is darker.
  const own = relative(HOME, body).replaceAll('\\', '/');
  turn ??= /^starters\/adventure\/art\/(hero|foe)\.glb$/.test(own) ? -90 : own === 'starters/sneak-shoot/art/ranger.glb' ? 180 : 0;
  bright ??= own.startsWith('starters/sneak-shoot/') ? 160 : 100;
  if (dirname(body) === join(resolve(project), 'bodies') && !existsSync(join(project, 'bodies', '.gdignore'))) writeFileSync(join(project, 'bodies', '.gdignore'), '');    // the game needs only the pictures
  if (!canDraw()) return { text: `${NO_SCREEN}\nPictures of a 3D body can not be taken here.`, red: true };
  return alone(ctx, project, async () => {
    const room = await pictureRoom(ctx);
    const out = join(project, 'art', name);
    const began = `${process.pid}-${Date.now().toString(36)}`;
    const preview = join(cache('light-pictures'), `sprites-${began}.png`), job = join(cache('light-pictures'), `sprites-${began}.json`);
    mkdirSync(dirname(out), { recursive: true });
    writeFileSync(job, JSON.stringify({ file: body, out, res: `res://art/${name}`, preview, look: style, view, height, frames, moves: [...new Set(moves)], turn, bright, line }));
    const said = await ctx.godot(['-s', SPRITES, '--', job], { project: room, screen: true, limit: 600_000 });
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
      `LOOK at the picture${shown.length < names.length ? ` (${shown.length} of ${names.length} moves are on it)` : ''}: ${view === 'side' ? 'he must look to the right' : view === 'front' ? 'he must look at us' : view === 'iso' ? 'the first row looks down to the right' : 'the first row looks down, at us'}. If not, make him once with view=front: he shows his back there: turn=180; he looks to the right: turn=-90; to the left: turn=90.${dark ? ' It is very DARK: make it again with bright=160.' : ''}`, COMMIT].join('\n'), pictures: [await small(ctx, preview, 'sprites')] };
  });
}

/** A kit that the painting needs goes into the game, once. */
async function needKit(ctx, project, kit) {
  if (existsSync(join(project, 'kit', kit))) return;
  const got = await theirs(ctx, 'studio', 'kit_add', { kit });
  if (got.red) throw new Refusal(got.text);
}

const idOf = (name, words, otherwise) => {
  const id = name ?? otherwise;
  if (!/^[a-z][a-z0-9_]*$/.test(id)) throw new Refusal('name= is small letters, numbers and _: forest, ranger.', 2);
  return id;
};

async function paintPlace(ctx, { what, name, text, level }) {
  needGodot();
  const project = outside(ctx.project);
  const id = idOf(name, what ?? '', placeText(what ?? '', presets(HOME)).scene);
  const folder = join(project, 'art', 'places', id);
  const there = existsSync(join(folder, 'place.txt'));
  if (!what && !text && !there) throw new Refusal('Say what= in words ("a deep forest at golden hour with fireflies"), or text= (a whole place.txt).', 2);
  return alone(ctx, project, async () => {
    await needKit(ctx, project, 'world');
    const made = placeText(what ?? '', presets(HOME));
    mkdirSync(folder, { recursive: true });
    if (text || what) writeFileSync(join(folder, 'place.txt'), text ?? made.place);
    if (level) writeFileSync(join(folder, 'level.txt'), level);
    else if (!existsSync(join(folder, 'level.txt'))) writeFileSync(join(folder, 'level.txt'), made.level);
    const said = await python(ctx, HOME, 'place.py', ['paint', folder], 600_000);
    const notes = said.split('\n').filter((l) => /^\s+- /.test(l)).slice(0, 4);
    const res = `res://art/places/${id}`;
    const scene = walkScene(HOME, project, id);
    await ctx.godot(['--import'], { project, limit: 300_000 });
    let picture, seen = 'The picture shows the place as the game shows it, at three spots.';
    if (canDraw()) {
      const out = join(cache('light-pictures'), `place-${process.pid}-${Date.now().toString(36)}`);
      await ctx.godot(['--fixed-fps', '60', scene, '--', `shots=${out}`], { project, screen: true, limit: 600_000 });
      const shots = existsSync(out) ? readdirSync(out).filter((f) => f.endsWith('.png')).sort() : [];
      if (shots.length) picture = await sheet(ctx, ['--fit', ...shots.map((f) => join(out, f))], 'place');
    }
    if (!picture) {      // no screen: the painted parts, one under the other
      await python(ctx, HOME, 'place.py', ['sheet', folder], 300_000);
      picture = await sheet(ctx, [join(folder, 'sheet.jpg')], 'place');
      rmSync(join(folder, 'sheet.jpg'), { force: true });
      seen = 'There is no screen here: the picture shows the painted parts, not the place put together.';
    }
    return { text: [`A painted place is in art/places/${id}: sky, layers, ground, things and weather, ready for Godot.`,
      `See it move: ${scene} is a scene in which one runs and jumps in it (arrows, space). In your own code: place = WldPlace.open(view.world, "${res}"), with view = ActPixelView.new(Vector2i(1920, 1080)); the ground is place.ground.`,
      `Change it: a word in art/places/${id}/place.txt or level.txt, then paint_place name="${id}" again (every word it knows: ${PYTHON} tools/pictures/place.py words, in the studio).`,
      ...(made.lost.length && what && !text ? [`Words I did not use: ${made.lost.join(', ')}. Write them into place.txt if they matter.`] : []),
      ...notes, seen, 'LOOK at the picture.', COMMIT].join('\n'), pictures: [picture] };
  });
}

/** A painted figure is posed from a 3D body, which the small 2D web engine lacks: a game on it takes the small 3D one. */
async function webFor3d(ctx, project) {
  const preset = join(project, 'export_presets.cfg');
  if (!existsSync(preset) || !readFileSync(preset, 'utf8').includes('web_2d.zip')) return [];
  const own = join(project, 'tools', 'studio.gd');
  await ctx.godot(['-s', existsSync(own) ? own : join(HOME, 'tools', 'studio.gd'), '--', 'web', '3d'], { project, limit: 300_000 });
  return readFileSync(preset, 'utf8').includes('web_2d.zip') ? ['For the web, this game still takes the small 2D engine, which can not show this figure: run `godot --headless -s tools/studio.gd -- web full` in it.']
    : ['For the web, this game now takes the small 3D engine (about 1 MB more): a painted figure needs it.'];
}

async function paintFigure(ctx, { what, name, text }) {
  needGodot();
  const project = outside(ctx.project);
  const id = idOf(name, '', 'hero');
  const folder = join(project, 'art', 'figures', id);
  const file = join(folder, 'figure.txt');
  if (!what && !text && !existsSync(file)) throw new Refusal('Say what= in words ("a young woman ranger with a green coat and a red braid"), or text= (a whole figure.txt).', 2);
  return alone(ctx, project, async () => {
    await needKit(ctx, project, 'paint');
    const made = figureText(what ?? '');
    mkdirSync(folder, { recursive: true });
    if (text || what) writeFileSync(file, text ?? made.text);
    const picture = join(cache('light-pictures'), `figure-${process.pid}-${Date.now().toString(36)}.png`);
    await python(ctx, HOME, 'pnt_make.py', [file, '--sheet', picture], 600_000);
    await ctx.godot(['--import'], { project, limit: 300_000 });
    const web = await webFor3d(ctx, project);
    const res = `res://art/figures/${id}`;
    return { text: [`A painted figure is in art/figures/${id}, ready for Godot.`,
      `A hero, foe or villager of kit action wears it in one line, and it moves: PntSkin.wear(hero, "${res}"). The walk scene of paint_place wears it by itself.`,
      `Change it: a line in art/figures/${id}/figure.txt, then paint_figure name="${id}" again (every word: ${PYTHON} tools/pictures/pnt_make.py words, in the studio).`,
      ...web,
      ...(made.lost.length && what && !text ? [`Words I did not use: ${made.lost.join(', ')}. Write them into figure.txt if they matter.`] : []),
      'LOOK at the picture: four sides, the face, the paint.', COMMIT].join('\n'), pictures: [await small(ctx, picture, 'figure')] };
  });
}

const MATTERS = { ice: 'long hewn crystal; snaps into shards that turn and lie down', water: 'smooth swollen tongue, two bows of it beside it; a skin that bulges, then a crown and drops', fire: 'torn tongues that lick back; a black crust that bursts along its glowing cracks', earth: 'broad blunt rock with moss; clods that fall short',
  wind: 'strands wound round nothing, curls that peel off; torn arcs draw in and let a whirl go, with leaves', light: 'slim straight lance with rays beside it; a pane that flies apart in slivers' };

/** The lines a game needs, for the hero it has: in a painted figure, in a baked sheet (side-action and what is built on it), or in pictures of its own. */
function handLines(project, id, person) {
  const wear = (more) => `hand = MtrHand.wear(self, "${id}"${more})`;
  const hero = join(project, 'game', 'hero.gd');
  const code = existsSync(hero) ? readFileSync(hero, 'utf8') : '';
  if (/SprSkin\.wear\(self/.test(code)) {
    const limbs = ['GameCombos', 'GameArts'].filter((c) => new RegExp(`\\b${c}\\.LIMB`).test(code)).map((c) => `not ${c}.LIMB.has(move)`).join(' and ');
    return ['In game/hero.gd:',
      '  var hand: MtrHand                                  with the other variables',
      `  ${wear(`, {"stays": 50, "breaks": 3${limbs ? `, "with": func(move: String) -> bool: return ${limbs}` : ''}}`)}      at the end of _init()`,
      `  hand.turns(1.0)${/\barm\b/.test(code) ? '\n  arm.drawn = true                                   and his own weapon is not seen any more' : ''}`,
      ...(/func look_points/.test(code) ? ['  if hand != null and hand.blade > 0.0: p.tip = hand.tip()      in look_points(), after its first line: the light of the blow follows the new blade'] : []),
      'stays: the blade shoots out in a blow and is gone 50 steps later. breaks: a blow of weight 3 or 4 breaks by itself on the foe. His own hit stop holds both, harm stays what it was.',
      `The white star of a hit covers the breaking: make it small, "star": 0.35 in the "amount" of FEEL in game/data.gd ("amount": {"star": 0.35}, if there is none)${/GameImpact\.burst\(/.test(code) ? ', and  if hand == null:  before GameImpact.burst(...) in _row_done()' : ''}.`];
  }
  return [`In your fight: var hand := MtrHand.wear(hero, "${id}"${person ? '' : ', {"points": where, "tall": 220.0}'}) and hand.turns(1.0); in the step in which the blow lands hand.breaks_on(foe).`,
    person ? 'hero wears the painted figure: nothing more to say.' : 'where: a function that gives elbow, wrist and fist in px of the sprite, as kit/matter/demo/mtr_show.gd does. A hero in a painted figure (paint_figure) needs no points. A pixel hero: handbook what="49 §4".',
    'Your foe says how large he is: func box() -> Rect2. What the blow costs him is yours: MtrRules.harm(plain) is twice a plain one, if you want that.'];
}

/** Hands that turn into a matter: the kit, its sheets (painted anew when tones, seed or a new name ask for it), a scene to play, and a picture of the hand and of the breaking. */
async function elementHands(ctx, { element = 'list', like, tones, seed }) {
  if (element === 'list') return { text: `Say element=, one of the six or all. Each is another matter, not another colour:\n${Object.entries(MATTERS).map(([n, t]) => `${n}: ${t}`).join('\n')}\nYour own colours: tones= (five, dark to white). One of your own: a new name and like=, for example element="lava", like="fire", tones=["#2a0a08","#a81c10","#ff5a1e","#ffb04a","#fff0c0"].\nHow it is made and what goes wrong: handbook what="49".` };
  const six = Object.keys(MATTERS);
  needGodot();
  const project = outside(ctx.project);
  const id = idOf(element, '', 'ice');
  const paints = Boolean(tones?.length || seed !== undefined || like);
  const there = existsSync(join(project, 'art', 'matter', `${id}.json`));
  if (id !== 'all' && !six.includes(id) && !there && !like) throw new Refusal(`"${id}" is none of the six (${six.join(', ')}). One of your own: say like= too, which of them it moves and breaks like, and tones=.`, 2);
  if (id === 'all' && paints) throw new Refusal('tones=, seed= and like= are for one matter at a time.', 2);
  if (like && six.includes(id) && like !== id) throw new Refusal(`${id} is painted like ${id}. Take a new name for one that is like ${like}.`, 2);
  if (tones?.length && (tones.length !== 5 || tones.some((t) => !/^#[0-9a-f]{6}$/i.test(t)))) throw new Refusal('tones= wants five colours from the darkest to white, as #123a6b.', 2);
  return alone(ctx, project, async () => {
    await needKit(ctx, project, 'matter');
    if (paints) await python(ctx, HOME, 'mtr_make.py', [id, '--out', join(project, 'art', 'matter'), ...(like ? ['--like', like] : []), ...(tones?.length ? ['--tones', tones.join(' ')] : []), ...(seed !== undefined ? ['--seed', String(seed)] : [])], 900_000);
    const figures = join(project, 'art', 'figures');
    const person = (existsSync(figures) ? readdirSync(figures).sort() : []).find((f) => { try { return JSON.parse(readFileSync(join(figures, f, 'figure.json'), 'utf8')).is === 'person'; } catch { return false; } });
    const figure = person && existsSync(join(project, 'kit', 'paint')) ? `res://art/figures/${person}` : '';
    const folder = existsSync(join(project, 'game')) ? 'game' : '.', res = `res://${folder === '.' ? '' : 'game/'}element_hands`;
    const script = join(project, folder, 'element_hands.gd');
    const scene = readFileSync(join(HOME, 'light', 'hands.gd'), 'utf8');
    const bare = (text) => text.replace(/^(\t(?:matter|figure) = )".*?"/gm, '$1');        // what we write into it ourselves
    const fresh = !existsSync(script) || bare(readFileSync(script, 'utf8')) === bare(scene);      // nobody changed it: it may show what was asked for now
    if (fresh) {
      mkdirSync(join(project, folder), { recursive: true });
      writeFileSync(script, scene.replace('{{MATTER}}', id === 'all' ? 'ice' : id).replace('{{FIGURE}}', figure));
      writeFileSync(join(project, folder, 'element_hands.tscn'), `[gd_scene load_steps=2 format=3]\n\n[ext_resource type="Script" path="${res}.gd" id="1"]\n\n[node name="ElementHands" type="Node2D"]\nscript = ExtResource("1")\n`);
    }
    const poses = figure && join(figures, person, 'poses.txt');
    const blows = figure && !(existsSync(poses) && /^pose reed_[123]\./m.test(readFileSync(poses, 'utf8')));
    if (blows) writeFileSync(poses, `${existsSync(poses) ? `${readFileSync(poses, 'utf8').trimEnd()}\n\n` : ''}${readFileSync(join(project, 'kit', 'matter', 'demo', 'blows.txt'), 'utf8')}`);
    await ctx.godot(['--import'], { project, limit: 300_000 });
    let picture, seen = `LOOK at the picture: ${id === 'all' ? 'each row' : 'above'} the hand, ${id === 'all' ? 'then' : 'below'} the breaking in five moments (it grew, it cracks, it breaks, it flies, it falls). Is the blade one piece with the arm? Is it told from the others without its colour?`;
    if (canDraw()) {
      const out = join(cache('light-pictures'), `hands-${process.pid}-${Date.now().toString(36)}.png`);
      const said = await ctx.godot(['--fixed-fps', '60', `${res}.tscn`, '--', `matter=${id}`, `out=${out}`, ...(figure ? [`figure=${figure}`] : [])], { project, screen: true, limit: 600_000 });
      if (!existsSync(out)) throw new Refusal(`The kit is in the game, but its scene did not run.\n${said.text.trim().split('\n').slice(-6).join('\n')}`);
      picture = await small(ctx, out, 'hands');
    } else {
      const from = existsSync(join(project, 'art', 'matter', `${id}.webp`)) ? join(project, 'art', 'matter') : join(project, 'kit', 'matter', 'sheets');
      picture = await sheet(ctx, (id === 'all' ? six : [id]).map((n) => join(from, `${n}.webp`)), 'hands');
      seen = 'There is no screen here: the picture shows the painted sheets, not the running scene.';
    }
    return { text: [`Hands of ${id === 'all' ? 'all six' : id} are in the game: the kit matter${paints ? `, and art/matter/${id}, painted for this game` : ''}.`,
      `Play ${res}.tscn: 1 to 6 another matter, space or a touch strikes, N night.${fresh ? '' : ' (You changed that scene, so it was left as it is.)'}`,
      ...handLines(project, id === 'all' ? 'ice' : id, person),
      ...(figure ? [`It is shown on your figure ${person}.${blows ? ` He has three new blows for a hand alone, sword_1 to sword_3 (art/figures/${person}/poses.txt): with those of a weapon the arm goes behind him.` : ''}`] : []),
      seen, COMMIT].join('\n'), pictures: [picture] };
  });
}

/** The plans for all kinds of 2D games: light/2D-GAMES.md, one section each. */
const plans = () => readFileSync(PLANS, 'utf8').split(/^(?=## \d+\. )/m).slice(1).map((text) => {
  const [, number, title] = /^## (\d+)\. (.+)$/m.exec(text);
  const real = text.trimEnd().replace(/<studio>\/([\w./-]*\w)/g, (_, path) => quoted(join(HOME, path))).replaceAll('<studio>', () => quoted(HOME));
  return { number, title, also: /^Also called: (.+)$/m.exec(text)?.[1] ?? '', line: /^\*\*In one line:\*\* (.+)$/m.exec(text)?.[1] ?? '', text: real };
});

const FILLER = new Set('a an the of in on at to for from with and or is it its that this which where you your we i me my our he she they can could want wanna would like make makes making build create new some any all one lots many very really please game games gaem gmae kind type style about have has do does get go goes be are'.split(' '));
const bare = (text) => text.toLowerCase().replace(/['’]/g, '').replace(/[^a-z0-9]+/g, ' ').trim();
const root = (word) => (word === 'boxing' ? word : word.length > 4 ? word.replace(/(ings?|ers?|ed|es|s)$/, '') : word.replace(/(?<=\w{3})s$/, ''));
/** One typing error in a word of five letters, two in one of nine: a letter wrong, missing, too many, or two in the wrong order. */
function near(a, b) {
  const most = Math.min(a.length, b.length) >= 9 ? 2 : Math.min(a.length, b.length) >= 5 ? 1 : 0;
  if (a === b) return true;
  if (!most || a[0] !== b[0] || Math.abs(a.length - b.length) > most) return false;
  const rows = [Array.from({ length: b.length + 1 }, (_, i) => i)];
  for (let y = 1; y <= a.length; y++) {
    rows[y] = [y];
    for (let x = 1; x <= b.length; x++) {
      rows[y][x] = Math.min(rows[y - 1][x] + 1, rows[y][x - 1] + 1, rows[y - 1][x - 1] + (a[y - 1] === b[x - 1] ? 0 : 1));
      if (y > 1 && x > 1 && a[y - 1] === b[x - 2] && a[y - 2] === b[x - 1]) rows[y][x] = Math.min(rows[y][x], rows[y - 2][x - 2] + 1);
    }
  }
  return rows[a.length][b.length] <= most;
}

/** The plans for what somebody asked for, the best first, with points. 100: it is called just so. */
export function findPlans(kind, all = plans()) {
  const asked = bare(kind.slice(0, 200)), tight = asked.split(' ').filter((w) => !FILLER.has(w)).join('');
  const words = [...new Set(asked.split(' ').filter((w) => !FILLER.has(w)).map(root))].filter((w) => w.length > 1);
  const known = all.map((p) => {
    const called = [p.title, ...p.also.split(',')].map(bare);
    return { p, called, phrases: called.map((c) => c.split(' ').filter((w) => !FILLER.has(w)).map(root)) };
  });
  const rare = (w) => 1 / Math.sqrt(known.filter((k) => k.phrases.some((f) => f.some((x) => near(w, x)))).length || 1);
  const weight = new Map(words.map((w) => [w, rare(w)]));
  const total = words.reduce((sum, w) => sum + weight.get(w), 0) || 1;
  return known.map(({ p, called, phrases }) => {
    if (asked === p.number || called.includes(asked) || (tight.length > 3 && called.some((c) => c.replaceAll(' ', '') === asked.replaceAll(' ', '') || c.split(' ').filter((w) => !FILLER.has(w)).join('') === tight))) return { p, n: 100, sure: true };
    let best = 0, sure = false;
    for (const phrase of phrases) {
      const hit = words.filter((w) => phrase.some((x) => near(w, x)));
      const left = phrase.filter((x) => !words.some((w) => near(w, x))).length;
      sure ||= hit.length === words.length && left <= (words.length > 1 ? 1 : 0);
      best = Math.max(best, (hit.reduce((sum, w) => sum + weight.get(w), 0) / total) * (left === 0 ? 1 : 0.8 ** left) * 90);
    }
    const joined = tight.length > 6 && called.some((c) => near(tight, c.split(' ').filter((w) => !FILLER.has(w)).join(''))) ? 85 : 0;
    const anywhere = words.filter((w) => phrases.some((f) => f.some((x) => near(w, x)))).reduce((sum, w) => sum + weight.get(w), 0) / total;
    return { p, n: Math.max(best, joined) + anywhere * 9, sure: sure || joined > 0 };
  }).filter((b) => b.n > 12).sort((a, b) => b.n - a.n);
}

function gamePlan(ctx, { kind }) {
  const all = plans();
  const names = all.map((p) => `${p.number}. ${p.title}`).join('\n');
  if (!kind) return { text: `Say kind=, by name or number. A plan for each kind of 2D game, ready to build from:\n${names}\n${PAINT_TOO}` };
  const found = findPlans(kind, all);
  if (!found.length) return { text: `No plan has the words "${kind.slice(0, 80)}". Take the nearest by its number; if none is near, start_game kind blank is an empty 2D game to begin with. There is:\n${names}`, red: true };
  const [best, next] = found;
  const others = found.slice(1, 5).filter((b) => b.n > 30).map((b) => `${b.p.number}. ${b.p.title}`);
  if (best.sure && best.n >= 60 && (!next || best.n === 100 || best.n - next.n > 4)) return { text: `${best.p.text}${others.length ? `\n\nAlso near: ${others.join('; ')}.` : ''}\n\n${PAINT_TOO}` };
  return { text: `Several plans fit "${kind.slice(0, 80)}". Take the one that fits best and ask again with its number:\n${found.slice(0, 5).map((b) => `${b.p.number}. ${b.p.title}: ${b.p.line}`).join('\n')}` };
}

async function handbook(ctx, { words: asked, what, game, job, from }) {
  const words = asked?.slice(0, 200);                              // a search of more words finds nothing and takes minutes
  const got = what ? await theirs(ctx, 'handbook', 'read', { what }) : words ? await theirs(ctx, 'handbook', 'find', { words }) : await theirs(ctx, 'handbook', 'routes', { ...(game ? { game } : {}), ...(job ? { job } : {}) });
  return { ...got, text: cut(got.text.trimEnd().replace(/<studio>\/([\w./-]*\w)/g, (_, path) => quoted(join(HOME, path))), { from, max: 4500 }) };
}

function help(ctx, { tool }) {
  const some = tool ? TOOLS.filter((t) => t.name === tool) : TOOLS;
  if (!some.length) throw new Refusal(`There is no tool "${tool}". Tools: ${TOOLS.map((t) => t.name).join(', ')}.`, 2);
  if (!tool) return { text: list() };
  const t = some[0];
  const keys = Object.entries(t.args).map(([k, r]) => `  ${k} (${r.type}${r.required ? ', needed' : ''}): ${r.says}${r.one_of ? `; one of ${r.one_of.join(', ')}` : ''}`);
  return { text: [`${t.name}: ${t.says}`, ...keys, `For example: ${t.name} '${JSON.stringify(t.example)}'`].join('\n') };
}

const words = (says) => ({ type: 'string', says });
export const TOOLS = [
  { name: 'start_game', says: 'Makes a small whole game that plays, in an empty folder. Without kind: the kinds there are. Painted look: paint_place, paint_figure.', long: true, run: startGame,
    args: { kind: words('blank (empty, for any kind of game_plan), platform (run and jump, no fight), side-action, castle, duel, endless-run, run-shoot, jazz, adventure (3D), sneak-shoot (3D), town (3D)'), folder: words('empty, or with only README, licence, .gitignore; this one if not said'), title: words('name of the game'), kits: { type: 'array', items: 'string', says: 'more kits than the kind has' } },
    example: { kind: 'side-action', folder: '.', title: 'My Game' } },
  { name: 'check_game', says: 'Imports the game, reads all its code and runs all its tests. After every change.', long: true, run: checkGame, args: { project: PROJECT, words: words('only tests with one of these words in their path') }, example: {} },
  { name: 'look', says: 'Plays the game for a few seconds and gives one picture of it. After every change one can see.', long: true, run: look,
    args: { project: PROJECT, do: { type: 'array', items: 'string', says: 'what the hands do: "hold right at 10 for 60", "tap jump at 20", "click 480 300 at 30", "touch 200 500 at 40", "drag 100 100 to 300 200 for 20"; places are px of the whole game window, not of the small pictures' }, count: { type: 'integer', says: 'pictures on the sheet, 8', min: 2, max: 16 }, every: { type: 'integer', says: 'steps between two, 20', min: 1, max: 600 } },
    example: { do: ['tap jump at 10', 'hold right at 40 for 90'] } },
  { name: 'film', says: 'Films one move step by step and names its faults. For the 2D games, with the kit look; needs a screen.', long: true, run: film,
    args: { project: PROJECT, move: { type: 'array', items: 'string', says: 'names of moves, ["moves"] lists them', required: true } }, example: { move: ['combo'] } },
  { name: 'play_test', says: 'A test player plays many rounds: is the game too hard, too easy, where is it stuck? For the 2D games.', long: true, run: playTest,
    args: { project: PROJECT, times: { type: 'integer', says: 'rounds, 20', min: 1, max: 1000 }, skill: words('new, usual, good or all') }, example: { times: 20 } },
  { name: 'add', says: 'One more foe, hero or kit (tested building block) for a game.', long: true, run: add,
    args: { project: PROJECT, what: { type: 'string', says: 'foe, hero or kit (foe and hero: side-action)', one_of: ['foe', 'hero', 'kit'], required: true }, name: words('the new one; kit without it lists them'), like: words('foe: walker, shooter, flyer, charger, shield, jumper; hero: a weapon'), colour: { type: 'string', says: 'foe or hero: its main colour', one_of: Object.keys(HUES) } },
    example: { what: 'foe', name: 'bat', like: 'flyer', colour: 'purple' } },
  { name: 'sprites', says: 'Turns a 3D body with its moves, or a still thing (tower, crate, tree), into flat pictures for a 2D game: pixel or painted, from the side, above, in eight directions or iso.', long: true, run: sprites,
    args: { project: PROJECT, file: { type: 'string', says: 'the 3D file, seen from where you are. None yet: python3 -B <studio>/tools/painted/frog.py bodies/hero.glb makes one (bare at the end: without his sword)', required: true }, name: { type: 'string', says: 'of the pictures: art/<name>.png, .json and .tres', required: true },
      look: { type: 'string', says: 'pixel (few colours, a line around) or painted (soft, two tones)', one_of: ['pixel', 'painted'] },
      view: { type: 'string', says: 'side; front; above (down, right, up); eight (all directions, five drawn); iso (two drawn)', one_of: ['side', 'front', 'above', 'eight', 'iso'] },
      height: { type: 'integer', says: 'px from feet to head (a still thing: its longest side): pixel 64, painted 200 if not said', min: 16, max: 320 }, frames: { type: 'integer', says: 'pictures of each move, 8', min: 2, max: 24 },
      moves: { type: 'array', items: 'string', says: 'only these moves; all if not said' }, turn: { type: 'integer', says: 'degrees, if he looks the wrong way: 180 when he shows his back in view front, -90 when he looks right there, 90 when left', min: -180, max: 180 }, bright: { type: 'integer', says: 'percent, 100; 160 for a 3D file that comes out too dark', min: 40, max: 250 },
      line: { type: 'number', says: 'painted: how thick the line around is, 1; 0 for none', min: 0, max: 4 }, replace: { type: 'boolean', says: 'true: over pictures of this name that another tool made' } },
    example: { file: 'bodies/hero.glb', name: 'hero', look: 'pixel', view: 'side', height: 64 } },
  { name: 'paint_place', says: 'Paints a place for a 2D game from words (scene, hour, weather): sky, layers, ground and things, ready for Godot, with a picture. About 2 minutes.', long: true, run: paintPlace,
    args: { project: PROJECT, what: words('the place in words: "a deep forest at golden hour with fireflies"'), name: words('its folder under art/places; from what= if not said'), text: words('a whole place.txt instead of words'), level: words('a whole level.txt: where the ground goes and what stands on it') },
    example: { what: 'a misty forest at dawn' } },
  { name: 'paint_figure', says: 'Paints a person or a frog from words as a figure that moves in Godot, with a picture of it. Under a minute.', long: true, run: paintFigure,
    args: { project: PROJECT, what: words('who in words: "a young woman ranger with a green coat and a red braid"'), name: words('its folder under art/figures; from what= if not said'), text: words('a whole figure.txt instead of words') },
    example: { what: 'an old man with a blue cape, a hat and a spear' } },
  { name: 'element_hands', says: 'A hero whose hand and forearm turn into ice, water, fire, earth, wind or light, a blade of it that grows out of the fist, and the matter breaking on the foe: kit, painted sheets, a scene to play, a picture. Without element: the list.', long: true, run: elementHands,
    args: { project: PROJECT, element: words('ice, water, fire, earth, wind, light, all, list, or a new name (with like=)'), tones: { type: 'array', items: 'string', says: 'five colours from the darkest to white, as #123a6b: its sheets are painted anew for this game (needs Python, about 2 minutes)' }, like: { type: 'string', says: 'for a new name: which of the six it is painted, moves and breaks like', one_of: Object.keys(MATTERS) }, seed: { type: 'integer', says: 'another one of the same kind', min: 0, max: 99999 } },
    example: { element: 'ice' } },
  { name: 'game_plan', says: 'For every kind of 2D game a plan to build from: what to start with, rules, numbers, pictures, a ready prompt. Without kind: the list. Painted pictures: paint_place, paint_figure.', run: gamePlan,
    args: { kind: words('tower defense, farming, shooter ... or its number') }, example: { kind: 'tower defense' } },
  { name: 'handbook', says: 'How to make it well: words= finds, what= reads ("36 §2"), game= or job= says what to read.', run: handbook,
    args: { project: PROJECT, words: words('find sections with these words'), what: words('sections to read: "36 §2"'), game: words('a kind of game'), job: words('a job: camera, saves, sound ...'), from: { type: 'integer', says: 'go on at this line', min: 1 } },
    example: { words: 'coyote time' } },
  { name: 'help', says: 'The keys of one tool, with an example.', run: help, args: { tool: words('name of a tool') }, example: { tool: 'look' } },
];

export const list = () => TOOLS.map((t) => `${t.name}: ${t.says}`).join('\n');

/** The studio's own answers name its own tools; here they have the names of this door. */
const ours = (text) => text.replaceAll('Read them with op read; what= takes the list as it stands here.', 'Read them with handbook what=; it takes the list as it stands here.').replace('Say one: scene=game/main.tscn, or set', 'Set').replace(/(tool handbook, )?op read[,;] what=/g, 'handbook what=').replaceAll('the tool studio, op new', 'the tool start_game')
  .replace(/studio op=kit_add kit=(\w+)\. Without it: game op=strip[^.]*\./g, 'add \'{"what":"kit","name":"$1"}\'. Without it: look.').replace(/godot --headless -s tools\/studio\.gd -- check( \w+)?|studio op=check words=\S+/g, 'check_game')
  .replace(/studio op=kit_add kit=(\w+)/g, 'add \'{"what":"kit","name":"$1"}\'');

/** One call: { ok, code, text, pictures }. */
export async function use(name, given = {}, { cwd = process.cwd(), signal, progress = () => {}, door = 'shell' } = {}) {
  try {
    const tool = TOOLS.find((t) => t.name === name);
    if (!tool) throw new Refusal(`There is no tool "${name}". Tools: ${TOOLS.map((t) => t.name).join(', ')}.`, 2);
    const args = understand(tool.args, given);
    const ctx = context({ said: args.project && resolve(cwd, args.project), cwd, signal, progress, door });
    delete args.project;
    const got = await tool.run(ctx, args);
    return { ok: !got.red, code: got.red ? 1 : 0, text: ours(got.text).trimEnd(), pictures: got.pictures ?? [] };
  } catch (error) {
    if (signal?.aborted) throw signal.reason;
    if (!(error instanceof Refusal)) console.error(error);
    return { ok: false, code: error instanceof Refusal ? error.code : 1, text: error instanceof Refusal ? ours(error.message) : `The tool itself broke: ${error?.message ?? error}`, pictures: [] };
  }
}

/** A long answer goes to a file; what is said stays short. Its end is kept too: there a check says how it went. */
export function short(answer, max = 4000) {
  if (answer.text.length <= max) return answer;
  const red = answer.text.split('\n').flatMap((l, i, all) => (/^(RED|CHECK)\b/.test(l) ? [l, ...(l.startsWith('RED') ? all.slice(i + 1, i + 4).filter((m) => /^\s+\S/.test(m)) : [])] : [])).join('\n').slice(0, max * 0.4);    // what is red stands first, wherever it was
  if (red) { answer = { ...answer, text: `${red}\n\n${answer.text}` }; }
  const file = join(cache('light-answers'), `answer-${process.pid}-${Date.now().toString(36)}.txt`);
  writeFileSync(file, `${answer.text}\n`);
  return { ...answer, text: `${answer.text.slice(0, max * 0.6)}\n[...]\n${answer.text.slice(-max * 0.4)}`, all_in: file };
}
export { killAll };
