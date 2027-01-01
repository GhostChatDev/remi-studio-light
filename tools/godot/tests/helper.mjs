// What the tests share: throw-away folders, both real doors, and a client that speaks both eras of MCP.
import { spawn, spawnSync } from 'node:child_process';
import { cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, renameSync, rmSync, writeFileSync } from 'node:fs';
import { homedir, tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { after } from 'node:test';
import { fileURLToPath } from 'node:url';

export const HERE = fileURLToPath(new URL('..', import.meta.url)).replace(/[\\/]$/, '');
export const STUDIO = join(HERE, '..', '..');
export const inStudio = existsSync(join(STUDIO, 'CONTENTS.md'));          // a game has a copy of these tools, but no handbook

const base = mkdtempSync(join(tmpdir(), 'godot-tools-'));
// Our notes and Godot's own folder of the user lie in the throw-away folder too. The templates for an export stay reachable.
const old = process.env.XDG_DATA_HOME || join(process.env.HOME ?? '', '.local', 'share');
const lasting = join(process.env.XDG_CACHE_HOME || join(homedir(), '.cache'), 'godot-studio', 'tests');
process.env.STUDIO_CACHE = join(base, 'cache');
process.env.XDG_DATA_HOME = join(base, 'data');
process.env.XDG_CONFIG_HOME = join(base, 'config');
process.env.XDG_CACHE_HOME = join(base, 'godot-cache');
for (const key of ['GODOT_PROJECT', 'STUDIO']) delete process.env[key];
export const TEMPLATES = join(old, 'godot', 'export_templates');

// Two things cost seconds and are always the same, so they wait in a folder that stays: the list of all classes that Godot writes at its first
// import (here), and our own copy of the manual (withManual). Whoever makes one leaves it there for the next file of tests.
const lists = join(base, 'godot-cache', 'godot');
function hand(from, to) {
  try {
    mkdirSync(to, { recursive: true });
    for (const name of readdirSync(from).filter((f) => f.startsWith('editor_doc_cache') && !existsSync(join(to, f)))) {
      cpSync(join(from, name), join(to, `${process.pid}.part`));
      renameSync(join(to, `${process.pid}.part`), join(to, name));
    }
  } catch { /* not there yet, or another system: then Godot makes it */ }
}
hand(join(lasting, 'godot'), lists);
const apps = new Set();                                        // servers that a test started
after(async () => {
  await Promise.all([...apps].map((a) => a.kill()));           // a test that failed half way did not end its own
  hand(lists, join(lasting, 'godot'));
  rmSync(base, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 });
});
/** For the test that must see how it is made. */
export const withoutLists = () => rmSync(lists, { recursive: true, force: true });

let n = 0;
/** A folder with these files: { 'a/b.gd': 'text' }. */
export function folder(files = {}, name = `f${++n}`) {
  const root = join(base, name);
  mkdirSync(root, { recursive: true });
  for (const [path, text] of Object.entries(files)) put(join(root, path), text);
  return root;
}

export function put(path, text) {
  mkdirSync(dirname(path), { recursive: true });
  writeFileSync(path, text);
}

/** A start laid as tools/studio.gd lays it, without its kits: first the files of the kind it is made `from`, less those in `without`, then its own over them. */
export function starter(kind, root) {
  const home = (k) => join(STUDIO, 'starters', k), about = JSON.parse(readFileSync(join(home(kind), 'starter.json'), 'utf8')), without = (about.without ?? []).map((w) => join(home(about.from ?? kind), w));
  const files = (path) => !/[\\/]\.godot$/.test(path);
  if (about.game) cpSync(join(STUDIO, 'proof', 'arcade', 'games', about.game), join(root, 'games', about.game), { recursive: true, filter: files });      // a template: its game
  if (about.whole) cpSync(join(STUDIO, about.whole), root, { recursive: true, filter: (path) => files(path) && !/[\\/](gallery|shots)([\\/]|$)/.test(path) });      // as tools/studio.gd
  if (about.from) cpSync(home(about.from), root, { recursive: true, filter: (path) => files(path) && !without.some((w) => path.startsWith(w)) });
  cpSync(home(kind), root, { recursive: true, filter: files });
  return about;
}

export const read = (...parts) => readFileSync(join(...parts), 'utf8');
export const PROJECT = 'config_version=5\n\n[application]\n\nconfig/name="Try"\n';

/** A project.godot with everything that is easy to break. */
export const FILE = `; my own words
config_version=5

[application]

config/name="Moss [a=b] ; no comment"
config/description="two
lines = here"

[display]

window/size/viewport_width=1280

[input]

"left hand"={
"deadzone": 0.5,
"events": []
}

[rendering]

renderer/rendering_method="gl_compatibility"
`;

/** For tests that need the manual of Godot and do not test how it is made. */
export async function withManual() {
  const { cache, mark } = await import('../lib/files.mjs');
  const { manual } = await import('../lib/manual.mjs');
  const own = cache('manual');
  try {
    process.env.STUDIO_CACHE = join(lasting, mark(read(HERE, 'lib', 'manual.mjs')));
    await manual();
    cpSync(cache('manual'), own, { recursive: true });
  } finally { process.env.STUDIO_CACHE = dirname(own); }
}

/** A copy of our own folder with some more tools in it, for tools that only a test wants. */
export function withTools(extra) {
  const root = folder({}, `tools${++n}`);
  for (const name of readdirSync(HERE)) if (name !== 'tests') cpSync(join(HERE, name), join(root, 'tools', 'godot', name), { recursive: true });
  for (const [name, text] of Object.entries(extra)) put(join(root, 'tools', 'godot', 'tools', `${name}.mjs`), text);
  return join(root, 'tools', 'godot');
}

/** The shell door. */
export function cli(words, { cwd = base, tools = HERE, env, input } = {}) {
  const got = spawnSync(process.execPath, [join(tools, 'cli.mjs'), ...words], { cwd, env: { ...process.env, ...env }, input, encoding: 'utf8', timeout: 110_000 });
  return { code: got.status, text: got.stdout.trimEnd(), err: got.stderr };
}

const META = 'io.modelcontextprotocol/';
const PATIENCE = 100_000;                                      // ms for one answer: a server that says nothing is a red test, not one that waits for ever

/** An app that speaks MCP. era 'old' says hello first, era 'new' says its version with every request, era '' says nothing by itself. */
export class App {
  constructor(era = 'old', { cwd = base, tools = HERE, env, version } = {}) {
    this.era = era;
    this.version = version ?? (era === 'new' ? '2026-07-28' : '2025-11-25');
    this.child = spawn(process.execPath, [join(tools, 'server.mjs')], { cwd, env: { ...process.env, ...env } });
    this.lines = [];                                            // everything it ever said
    this.waiting = new Map();
    this.err = '';
    apps.add(this);
    this.ended = new Promise((done) => this.child.on('exit', (code) => {
      apps.delete(this);
      for (const said of this.waiting.values()) said(new Error('the server ended without an answer'));
      done(code);
    }));
    let rest = '';
    this.child.stdout.setEncoding('utf8');
    this.child.stdout.on('data', (part) => {
      const lines = (rest + part).split('\n');
      rest = lines.pop();
      for (const line of lines) this.#take(JSON.parse(line));      // a line that is no JSON is a failed test
    });
    this.child.stderr.on('data', (part) => { this.err += part; });
  }

  #take(message) {
    this.lines.push(message);
    for (const one of Array.isArray(message) ? message : [message]) {
      this.waiting.get(one.id)?.(one);
      this.waiting.delete(one.id);
    }
  }

  raw(text) { this.child.stdin.write(`${text}\n`); }
  tell(method, params) { this.raw(JSON.stringify({ jsonrpc: '2.0', method, params })); }

  /** Sends a request; gives the whole answer. */
  send(method, params = {}, id = ++n) {
    const meta = this.era === 'new' ? { _meta: { [`${META}protocolVersion`]: this.version, [`${META}clientInfo`]: { name: 'test', version: '1' }, [`${META}clientCapabilities`]: {}, ...params._meta } } : {};
    const answer = new Promise((done, stop) => {
      const clock = setTimeout(() => stop(new Error(`no answer to ${method} in ${PATIENCE / 1000} s`)), PATIENCE);
      this.waiting.set(id, (said) => { clearTimeout(clock); if (said instanceof Error) stop(said); else done(said); });
    });
    answer.catch(() => {});                                     // only who waits for it hears of it
    this.raw(JSON.stringify({ jsonrpc: '2.0', id, method, params: { ...params, ...meta } }));
    return answer;
  }

  async hello() {
    if (this.era !== 'old') return this;
    this.greeting = await this.send('initialize', { protocolVersion: this.version, capabilities: {}, clientInfo: { name: 'test', version: '1' } });
    this.tell('notifications/initialized');
    return this;
  }

  /** Calls a tool; gives { text, red, content }. */
  async call(name, args = {}, more = {}) {
    const { result, error } = await this.send('tools/call', { name, arguments: args, ...more });
    if (error) throw new Error(`${error.code} ${error.message}`);
    return { text: result.content[0].text, red: result.isError, content: result.content };
  }

  async end() {
    this.child.stdin.end();
    return this.ended;
  }

  /** For a server that may be broken: asked to go, then made to. */
  async kill() {
    this.child.kill();
    const clock = setTimeout(() => this.child.kill('SIGKILL'), 3000);
    await this.ended;
    clearTimeout(clock);
  }
}

export const app = (era, how) => new App(era, how).hello();

/** The programs that have this word in their command line, but not ourselves. */
export function running(word) {
  if (!existsSync('/proc/self')) return spawnSync('ps', ['-A', '-o', 'command='], { encoding: 'utf8' }).stdout.split('\n').filter((l) => l.includes(word) && !l.includes('cli.mjs'));
  return readdirSync('/proc').filter((p) => /^\d+$/.test(p) && Number(p) !== process.pid).map((p) => {
    try { return readFileSync(`/proc/${p}/stat`, 'utf8').includes(') Z ') ? '' : readFileSync(`/proc/${p}/cmdline`, 'utf8').replaceAll('\0', ' '); } catch { return ''; }
  }).filter((line) => line.includes(word));
}

export async function until(what, ms = 5000) {
  for (const stop = Date.now() + ms; Date.now() < stop; await new Promise((r) => setTimeout(r, 25))) if (await what()) return true;
  return false;
}
