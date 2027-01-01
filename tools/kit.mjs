// Sounds, music and simple solid things from our own sprite kit (GhostChatDev/ghost-budget-sprite-kit, MIT): it makes them from numbers, so they are not made a second time here.
//   node tools/kit.mjs get                                  fetches the kit once, one fixed state of it, beside your other tools; never into this repository or a game
//   node tools/kit.mjs make sounds/*.json --out ../my-game/sounds      recipe -> .wav (sound, music) or .glb (a thing); only what changed is made again
//   node tools/kit.mjs list                                 all kinds of sound with their numbers, and the ready recipes
// A recipe is a small JSON text:  {"kind":"sword","weight":"heavy","seed":7}   {"kind":"music","mood":"neon","tempo":96,"length":32,"loop":true,"seed":3}
// or a thing as in the kit's RECIPES.md. "variations": 3 makes name_1.wav, name_2.wav, name_3.wav. The same recipe gives the same bytes.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { createHash } from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { fileURLToPath, pathToFileURL } from 'node:url';

export const FROM = 'https://github.com/GhostChatDev/ghost-budget-sprite-kit', STATE = '07e9f3a';
const FULL = process.env.REMI_KIT_STATE || '07e9f3a4daf0c69b918eac399ba9ec658047d28958ea7434772a58aaae6b47c9';      // the whole name of it: whatever is new there comes only when it is tried here
export const home = () => process.env.REMI_KIT || path.join(process.env.XDG_DATA_HOME || path.join(os.homedir(), '.local/share'), 'remi-tools', 'sprite-kit-' + STATE);
const say = (t) => console.log(t);
class No extends Error {}

export function get(to = home()) {
  if (fs.existsSync(path.join(to, 'audio/render.mjs'))) return to;
  fs.mkdirSync(path.dirname(to), { recursive: true });
  const git = (...a) => execFileSync('git', a, { stdio: ['ignore', 'pipe', 'pipe'], env: { ...process.env, GIT_LFS_SKIP_SMUDGE: '1' } }).toString().trim();
  const part = path.join(fs.mkdtempSync(path.join(path.dirname(to), 'kit-new-')), 'kit');        // whole or not at all
  git('clone', '-q', '--depth', '1', '--no-checkout', FROM, part); git('-C', part, 'fetch', '-q', '--depth', '1', 'origin', FULL);      // a clone knows by itself how the other side counts its sums
  const got = git('-C', part, 'rev-parse', 'FETCH_HEAD');
  if (got !== FULL) throw new No(`The kit gave ${got.slice(0, 7)}, not ${FULL.slice(0, 7)}.`);
  git('-C', part, 'checkout', '-q', 'FETCH_HEAD'); fs.renameSync(part, to); return to;
}

const load = async (file) => import(pathToFileURL(path.join(home(), file)).href);
export const what = (r) => (r && r.parts ? 'thing' : r && typeof r.kind === 'string' ? 'sound' : '');

/** One recipe -> [[ending, bytes]]. Says No with the kit's own words. */
export async function make(recipe) {
  if (what(recipe) === 'sound') {
    const { render } = await load('audio/render.mjs'), a = render(recipe); if (!a.ok) throw new No(a.error);
    return a.variations ? a.variations.map((v, i) => [`_${i + 1}.wav`, Buffer.from(v.wav || v)]) : [['.wav', Buffer.from(a.wav)]];
  }
  if (what(recipe) !== 'thing') throw new No('A recipe needs "kind" (a sound, or music) or "parts" (a thing).');
  const { findProblems3d } = await load('mcp/validate.mjs'), wrong = findProblems3d(recipe); if (wrong && wrong.length) throw new No([].concat(wrong)[0].message || String([].concat(wrong)[0]));
  const { buildModel } = await load('cad/model.mjs'), { toGlb } = await load('cad/glb.mjs'), parts = await buildModel(recipe);
  return [['.glb', Buffer.from(toGlb(parts.parts || parts, { palette: recipe.palette, heightCm: Number(recipe.cm) || 100 }))]];
}

export async function main(words) {
  const [op, ...rest] = words;
  if (op === 'get') { say('KIT: ' + get()); return 0; }
  if (!['make', 'list'].includes(op)) { say('node tools/kit.mjs get | list | make <recipe.json ...> --out <folder>'); return 2; }
  get();
  if (op === 'list') {
    const { SPECS } = await load('audio/sfx.mjs'), show = (r) => (r.type === 'enum' ? r.values.join('|') : `${r.min}..${r.max}`);
    for (const [k, s] of Object.entries(SPECS)) say(`${k}: ` + Object.entries(s.p).map(([n, r]) => `${n} ${show(r)}`).join(', '));
    say('music: mood dark|neon|melancholy|driving, style synthwave|outrun|dreamwave, tempo 80..118, length 4..120, loop'); say('ready recipes: ' + path.join(home(), 'templates')); return 0;
  }
  const at = rest.indexOf('--out'), out = at >= 0 ? rest.splice(at, 2)[1] : null, files = rest; let red = 0;
  if (!files.length || !out) { say('Say which recipes, and --out where.'); return 2; }
  fs.mkdirSync(out, { recursive: true }); const book = path.join(out, 'made.json'), known = fs.existsSync(book) ? JSON.parse(fs.readFileSync(book, 'utf8')) : {};
  for (const f of files) {
    const name = path.basename(f).replace(/(\.sound|\.thing)?\.json$/, ''), text = fs.readFileSync(f), sum = createHash('sha256').update(STATE).update(text).digest('hex').slice(0, 16);
    if (known[name]?.sum === sum && known[name].files.every((x) => fs.existsSync(path.join(out, x)))) { say(`same  ${name}`); continue; }
    try {
      let recipe; try { recipe = JSON.parse(text); } catch { throw new No('That is no JSON.'); }
      const made = await make(recipe); for (const [end, bytes] of made) fs.writeFileSync(path.join(out, name + end), bytes);
      known[name] = { sum, files: made.map(([end]) => name + end) }; say(`made  ${known[name].files.join(', ')}  ${Math.round(made.reduce((n, m) => n + m[1].length, 0) / 1024)} KB`);
    } catch (e) { if (!(e instanceof No)) throw e; red = 1; say(`NO    ${name}: ${e.message}`); }
  }
  fs.writeFileSync(book, JSON.stringify(known, null, 1) + '\n'); return red;
}
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) main(process.argv.slice(2)).then((n) => { process.exitCode = n; }, (e) => { say('NO    ' + e.message); process.exitCode = 1; });
