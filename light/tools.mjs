// The tools of Remi Studio Light, the same for both doors (studio.mjs and mcp.mjs). Each one hands its work to a tool of the studio
// (tools/godot/tools); nothing is done anew here. A game has the full list of those for itself: node tools/godot/cli.mjs list
import { existsSync, lstatSync, readFileSync, readdirSync, readlinkSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { understand } from '../tools/godot/lib/args.mjs';
import { context } from '../tools/godot/lib/context.mjs';
import { cache, locked, mark, store } from '../tools/godot/lib/files.mjs';
import { blank, hasScreen, onPath, program } from '../tools/godot/lib/godot.mjs';
import { Kept } from '../tools/godot/lib/kept.mjs';
import { load } from '../tools/godot/lib/registry.mjs';
import { killAll } from '../tools/godot/lib/run.mjs';
import { Refusal, cut } from '../tools/godot/lib/words.mjs';

export const HOME = fileURLToPath(new URL('..', import.meta.url)).replace(/[\\/]$/, '');
const SHEET = join(HOME, 'light', 'sheet.gd');
const DYE = join(HOME, 'light', 'dye.gd');
const HUES = { red: 0, orange: 0.07, yellow: 0.14, green: 0.33, teal: 0.48, blue: 0.62, purple: 0.77, pink: 0.91 };
const BIG = 1_000_000;                       // bytes a picture may have (Ghost Code looks at nothing bigger)
const COMMIT = 'Made files stay only after they are committed: in Ghost Code commit_made_files, else git add -A && git commit.';
const PROJECT = { type: 'string', says: 'the folder of the game; the one you stand in if not said' };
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
  const block = `Studio (run here): \`${door}\` lists its tools; then \`${door} check_game\`, \`look\`, \`play_test\`, \`handbook '{"words":"jump"}'\`. Commit made files.`;
  const [title, ...rest] = readFileSync(page, 'utf8').split('\n');
  let text = [title, '', block, ...rest].join('\n');
  if (text.length > 3000) text = text.replace(/\n## Next jobs[\s\S]*?(?=\n## |$)/, '\n## Next jobs\nRead only what the job needs: tool `handbook`.\n');
  writeFileSync(page, text);
}

async function startGame(ctx, { kind, folder = '.', title, kits }) {
  if (!kind) {
    const list = await theirs(ctx, 'studio', 'kinds');
    return { text: `Say kind= (and folder=, title=). Kinds of game:\n${list.text}` };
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
  return { text: `${lines.join('\n').trim()}\nThe game is in ${home} and can be played. Its AGENTS.md says what to change where.\nNext: check_game, then look.\n${COMMIT}` };
}

async function checkGame(ctx, { words }) {
  needGodot();
  outside(ctx.project);                                            // ctx.project refuses with its own words when this is no game
  return theirs(ctx, 'studio', 'check', words ? { words } : {});
}

/** A few presses that start the game and move in it: most kinds start with jump; some have other keys. */
const PLAY = ['tap jump at 10', 'hold right at 40 for 90', 'tap jump at 100'];
const OTHER = { town: ['tap jump at 30', 'hold right at 50 for 80', 'tap jump at 120'], adventure: ['tap jump at 30', 'hold right at 50 for 80', 'tap jump at 120'], 'sneak-shoot': ['tap enter at 10', 'hold up at 30 for 60', 'hold right at 90 for 60'] };
function playOf(project) {
  try { return OTHER[JSON.parse(readFileSync(join(project, 'studio.json'), 'utf8')).kind] ?? PLAY; } catch { return PLAY; }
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
  const presses = hands?.length ? hands : playOf(project);
  ctx.kept = new Kept().for(project);
  try {
    const began = await theirs(ctx, 'game', 'start', { seed: 1, saves: 'new' });
    const got = await theirs(ctx, 'game', 'strip', { count, every, do: presses });
    const picture = await small(ctx, got.pictures[0], 'look');
    return { text: `The running game, ${count} pictures, one every ${every} steps (60 steps are a second), with: ${presses.join(', ')}.\n${got.text}\nLOOK at the picture.`, red: began.red || got.red, pictures: [picture] };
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
  return theirs(ctx, 'test', 'playtest', { times, ...(skill ? { skill } : {}) });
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

async function handbook(ctx, { words: asked, what, game, job, from }) {
  const words = asked?.slice(0, 200);                              // a search of more words finds nothing and takes minutes
  const got = what ? await theirs(ctx, 'handbook', 'read', { what }) : words ? await theirs(ctx, 'handbook', 'find', { words }) : await theirs(ctx, 'handbook', 'routes', { ...(game ? { game } : {}), ...(job ? { job } : {}) });
  return { ...got, text: cut(got.text.trimEnd(), { from, max: 4500 }) };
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
  { name: 'start_game', says: 'Makes a small whole game that plays, in an empty folder. Without kind: the kinds there are.', long: true, run: startGame,
    args: { kind: words('side-action, castle, duel, endless-run, run-shoot, jazz, adventure (3D), sneak-shoot (3D)'), folder: words('empty, or with only README, licence, .gitignore; this one if not said'), title: words('name of the game'), kits: { type: 'array', items: 'string', says: 'more kits than the kind has' } },
    example: { kind: 'side-action', folder: '.', title: 'My Game' } },
  { name: 'check_game', says: 'Imports the game, reads all its code and runs all its tests. After every change.', long: true, run: checkGame, args: { project: PROJECT, words: words('only tests with one of these words in their path') }, example: {} },
  { name: 'look', says: 'Plays the game for a few seconds and gives one picture of it. After every change one can see.', long: true, run: look,
    args: { project: PROJECT, do: { type: 'array', items: 'string', says: 'what the hands do: "hold right for 60", "tap jump at 20"' }, count: { type: 'integer', says: 'pictures on the sheet, 8', min: 2, max: 16 }, every: { type: 'integer', says: 'steps between two, 20', min: 1, max: 600 } },
    example: { do: ['tap jump at 10', 'hold right at 40 for 90'] } },
  { name: 'film', says: 'Films one move step by step and names its faults. For the 2D games, with the kit look; needs a screen.', long: true, run: film,
    args: { project: PROJECT, move: { type: 'array', items: 'string', says: 'names of moves, ["moves"] lists them', required: true } }, example: { move: ['combo'] } },
  { name: 'play_test', says: 'A test player plays many rounds: is the game too hard, too easy, where is it stuck? For the 2D games.', long: true, run: playTest,
    args: { project: PROJECT, times: { type: 'integer', says: 'rounds, 20', min: 1, max: 1000 }, skill: words('new, usual, good or all') }, example: { times: 20 } },
  { name: 'add', says: 'One more foe, hero or kit (tested building block) for a game.', long: true, run: add,
    args: { project: PROJECT, what: { type: 'string', says: 'foe, hero or kit (foe and hero: side-action)', one_of: ['foe', 'hero', 'kit'], required: true }, name: words('the new one; kit without it lists them'), like: words('foe: walker, shooter, flyer, charger, shield, jumper; hero: a weapon'), colour: { type: 'string', says: 'foe or hero: its main colour', one_of: Object.keys(HUES) } },
    example: { what: 'foe', name: 'bat', like: 'flyer', colour: 'purple' } },
  { name: 'handbook', says: 'How to make it well: words= finds, what= reads ("36 §2"), game= or job= says what to read.', run: handbook,
    args: { project: PROJECT, words: words('find sections with these words'), what: words('sections to read: "36 §2"'), game: words('a kind of game'), job: words('a job: camera, saves, sound ...'), from: { type: 'integer', says: 'go on at this line', min: 1 } },
    example: { words: 'coyote time' } },
  { name: 'help', says: 'The keys of one tool, with an example.', run: help, args: { tool: words('name of a tool') }, example: { tool: 'look' } },
];

export const list = () => TOOLS.map((t) => `${t.name}: ${t.says}`).join('\n');

/** The studio's own answers name its own tools; here they have the names of this door. */
const ours = (text) => text.replace(/(tool handbook, )?op read[,;] what=/g, 'handbook what=').replaceAll('the tool studio, op new', 'the tool start_game')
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
  const file = join(cache('light-answers'), `answer-${process.pid}-${Date.now().toString(36)}.txt`);
  writeFileSync(file, `${answer.text}\n`);
  return { ...answer, text: `${answer.text.slice(0, max * 0.6)}\n[...]\n${answer.text.slice(-max * 0.4)}`, all_in: file };
}
export { killAll };
