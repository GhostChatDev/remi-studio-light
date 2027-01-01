// The kits of the studio, and how they come into a game. The shelf with the work of others is tools/shelf.gd of the studio.
//   kitsOf(studio)                    { action: { version, needs, says, slow } }
//   withNeeds(kits, ['look'])         the kit and all that it needs, in order
//   hash(folder)                      the number that studio.json keeps, the same as tools/studio.gd counts (_hash there)
//   copyIn(from, to)                  a whole folder or nothing
import { createHash } from 'node:crypto';
import { chmodSync, cpSync, existsSync, mkdirSync, readFileSync, readdirSync, renameSync, rmSync, statSync } from 'node:fs';
import { basename, dirname, join } from 'node:path';
import { walk } from './files.mjs';
import { Refusal } from './words.mjs';

const TEXT = ['gd', 'md', 'json', 'txt', 'cfg', 'godot', 'gdshader', 'tscn'];
const json = (path) => JSON.parse(readFileSync(path, 'utf8'));
export const KITS = 'proof/arcade/kit';

export function kitsOf(studio) {
  const home = join(studio, KITS), out = {};
  for (const name of readdirSync(home).sort()) if (existsSync(join(home, name, 'kit.json'))) out[name] = json(join(home, name, 'kit.json'));
  return out;
}

export function withNeeds(kits, wanted) {
  const out = [], open = [...wanted];
  while (open.length) {
    const name = open.shift();
    if (out.includes(name)) continue;
    if (!kits[name]) throw new Refusal(`The kit "${name}" is needed, but it is not in the studio.`);
    out.push(name);
    open.push(...(kits[name].needs ?? []));
  }
  return out;
}

export function hash(folder) {
  const sum = createHash('sha256');
  for (const file of walk(folder, { ignored: true })) {
    if (/\.(import|uid)$/.test(file) || basename(file) === '.DS_Store') continue;                     // Godot writes them again when it likes
    if (/^(songs|bands)\/.+\.(wav|res)$/.test(file) && existsSync(join(folder, file.replace(/\.\w+$/, '.txt')))) continue;      // a tune made from the text beside it
    let bytes = readFileSync(join(folder, file));
    if (TEXT.includes(file.split('.').at(-1))) bytes = Buffer.from(bytes.toString('utf8').replaceAll('\r\n', '\n'));
    sum.update(`${file}\n${bytes.length}\n`).update(bytes);
  }
  return sum.digest('hex');
}

/** A copy is the game's own: a studio that is locked against writing does not hand its lock on. */
function unlock(path) {
  const about = statSync(path);
  if (!(about.mode & 0o200)) chmodSync(path, (about.mode & 0o777) | 0o200);
  if (about.isDirectory()) for (const name of readdirSync(path)) unlock(join(path, name));
}

export function copyIn(from, to) {
  const beside = join(dirname(to), `.new-${basename(to)}`);
  mkdirSync(dirname(to), { recursive: true });
  rmSync(beside, { recursive: true, force: true });
  try {
    cpSync(from, beside, { recursive: true, filter: (path) => ![...['.godot', '.git'], '.DS_Store'].includes(basename(path)) });
    unlock(beside);
    renameSync(beside, to);
  } catch (error) {
    rmSync(beside, { recursive: true, force: true });
    throw new Refusal(`Can not copy to ${to}: ${error.code ?? error.message}`);
  }
}
