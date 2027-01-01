// connect.js: node --test tools/connect.test.mjs      The last test makes a stranger's computer: an empty home, a copy of the studio as GitHub packs it, and starts what
// stands in each app's settings, word for word, as that app would. Needs git, tar and Godot 4.7; about a minute. Nothing outside the throw-away folder is written.
import assert from 'node:assert/strict';
import { spawn, spawnSync } from 'node:child_process';
import { chmodSync, existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { tmpdir } from 'node:os';
import { delimiter, dirname, join } from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url)), STUDIO = dirname(HERE), CONNECT = join(HERE, 'connect.js'), C = createRequire(import.meta.url)(CONNECT);
const entry = { command: 'C:\\Program Files\\nodejs\\node.exe', args: ['C:\\Users\\Zoë\\.remi-studio\\studio\\tools\\godot\\server.mjs'] };

test('where each app keeps its settings on Mac, Windows and Linux', () => {
  const mac = C.appsFor('darwin', '/Users/z', {}), win = C.appsFor('win32', 'C:\\Users\\z', { APPDATA: 'C:\\Users\\z\\AppData\\Roaming' }), lin = C.appsFor('linux', '/home/z', {});
  assert.deepEqual([mac, win, lin].map((a) => a['claude-desktop'].file), ['/Users/z/Library/Application Support/Claude/claude_desktop_config.json', 'C:\\Users\\z\\AppData\\Roaming\\Claude\\claude_desktop_config.json', '/home/z/.config/Claude/claude_desktop_config.json']);
  assert.deepEqual([mac, win, lin].map((a) => a.vscode.file), ['/Users/z/Library/Application Support/Code/User/mcp.json', 'C:\\Users\\z\\AppData\\Roaming\\Code\\User\\mcp.json', '/home/z/.config/Code/User/mcp.json']);
  assert.equal(win.cursor.file, 'C:\\Users\\z\\.cursor\\mcp.json'); assert.equal(lin.codex.file, '/home/z/.codex/config.toml'); assert.equal(C.appsFor('linux', '/home/z', { CODEX_HOME: '/x' }).codex.file, '/x/config.toml');
});

test('plain letters only: the PowerShell of Windows sends nothing else through a pipe whole', () => assert.ok(/^[\x00-\x7f]*$/.test(readFileSync(CONNECT, 'utf8'))));

test('JSON: ours goes in and out, and nothing else moves', () => {
  const was = { theme: 'dark', mcpServers: { other: { command: 'x' } } }, a = C.intoJson(JSON.stringify(was), 'mcpServers', entry), b = JSON.parse(a);
  assert.deepEqual(b.mcpServers, { other: { command: 'x' }, remi: entry }); assert.equal(b.theme, 'dark'); assert.equal(C.intoJson(a, 'mcpServers', entry), a);
  assert.deepEqual(JSON.parse(C.intoJson(a, 'mcpServers', null)), was); assert.deepEqual(JSON.parse(C.intoJson('', 'servers', entry)), { servers: { remi: entry } });
  for (const odd of ['{ // mine\n}', '[]', '7', '{"mcpServers":[]}', '{"mcpServers":null}', '{"a":']) assert.throws(() => C.intoJson(odd, 'mcpServers', entry), C.Stop, odd);
});

test('an entry of before Light is ours too: connecting again renews it', () => {
  const before = C.intoJson('', 'mcpServers', entry), light = { command: 'node', args: ['/home/z/.remi-studio/studio/mcp.mjs'] };
  assert.deepEqual(JSON.parse(C.intoJson(before, 'mcpServers', light)).mcpServers.remi, light); assert.deepEqual(JSON.parse(C.intoJson(C.intoJson('', 'mcpServers', light), 'mcpServers', null)), { mcpServers: {} });
});

test('a remi that somebody made himself is left alone, in and out', () => {
  const mine = '{"mcpServers":{"remi":{"command":"mine"}}}'; for (const e of [entry, null]) assert.throws(() => C.intoJson(mine, 'mcpServers', e), /did not make/); assert.throws(() => C.intoJson('{"mcpServers":{"remi":{"command":"node","args":["/x/server.mjs"]}}}', 'mcpServers', entry), C.Stop);
  const old = { ...entry, command: 'old-node' }; assert.equal(JSON.parse(C.intoJson(C.intoJson('', 'mcpServers', old), 'mcpServers', entry)).mcpServers.remi.command, entry.command);
});

test('two others and comments in the file: TOML keeps every letter, JSON with comments is left alone', () => {
  const was = '# mine\n[mcp_servers.a]\ncommand = "a" # why\n\n[mcp_servers.b]\nargs = ["x"]\n'; assert.ok(C.intoToml(was, entry).startsWith(was)); assert.equal(C.intoToml(C.intoToml(was, entry), null), was);
  assert.throws(() => C.intoJson('{ "mcpServers": { "a": {}, /* why */ "b": {} } }', 'mcpServers', entry), C.Stop); assert.deepEqual(Object.keys(JSON.parse(C.intoJson('{"mcpServers":{"a":{"x":1},"b":{"env":{"K":"v"}}}}', 'mcpServers', entry)).mcpServers), ['a', 'b', 'remi']);
});

test('TOML: our lines between two marks, whatever stands around them', () => {
  const was = 'model = "x"\n\n[mcp_servers.other]\ncommand = "y"\n', a = C.intoToml(was, entry);
  assert.ok(a.startsWith(was)); assert.match(a, /^command = "C:\\\\Program Files\\\\nodejs\\\\node\.exe"$/m); assert.equal(C.intoToml(a, entry), a); assert.equal(C.intoToml(a, null), was);
  const more = a + '\n[tui]\nx = 1\n'; assert.match(C.intoToml(more, entry), /\[tui\]\nx = 1\n[\s\S]*\[mcp_servers\.remi\]/); assert.throws(() => C.intoToml('[mcp_servers.remi]\ncommand = "own"\n', entry), C.Stop);
  assert.ok(!/[^\r]\n/.test(C.intoToml('a = 1\r\n', entry)), 'a file of Windows stays one');
});

/** Speaks to a server that was started just as the settings say. */
function talk(t, { command, args, env = {} }, cwd, base) {
  const p = spawn(command, args, { cwd, env: { ...base, ...env }, stdio: ['pipe', 'pipe', 'inherit'] }), waiting = new Map(); let rest = '', n = 0; t.after(() => p.kill());
  p.stdout.on('data', (d) => { rest += d; const lines = rest.split('\n'); rest = lines.pop(); for (const l of lines) { const m = JSON.parse(l); waiting.get(m.id)?.(m); } });
  const ask = (method, params = {}) => new Promise((done, bad) => { const id = ++n, late = setTimeout(() => bad(new Error(`${method}: no answer in 100 s`)), 100_000); waiting.set(id, (m) => { clearTimeout(late); done(m); }); p.stdin.write(JSON.stringify({ jsonrpc: '2.0', id, method, params }) + '\n'); });
  return {
    async hello() { const a = await ask('initialize', { protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 'test', version: '1' } }); p.stdin.write('{"jsonrpc":"2.0","method":"notifications/initialized"}\n'); return a.result; },
    ask, call: async (name, a) => (await ask('tools/call', { name, arguments: a })).result, end: () => new Promise((done) => { p.on('close', done); p.stdin.end(); }),
  };
}

const noGit = spawnSync('git', ['rev-parse', '--show-toplevel'], { cwd: STUDIO, encoding: 'utf8' }).status !== 0 && 'NOT CHECKED: this is no git clone';
test('a stranger: one line, and every app has tools that make and play a game', { skip: noGit || (process.platform === 'win32' && 'NOT CHECKED on Windows') }, async (t) => {
  const box = mkdtempSync(join(tmpdir(), 'remi stranger ')), home = join(box, 'home'), bin = join(box, 'bin'), pack = join(box, 'studio.tar.gz'); t.after(() => rmSync(box, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 }));
  mkdirSync(home); mkdirSync(bin); assert.equal(spawnSync('git', ['archive', '--format=tar.gz', '--prefix=remi-main/', '-o', pack, 'HEAD'], { cwd: STUDIO }).status, 0);
  // No real Claude Code here: this one only writes down what it is told.
  writeFileSync(join(bin, 'claude'), '#!/bin/sh\n[ "$1" = --version ] && exit 0\nif [ "$2" = get ]; then cat "$HOME/claude-has.txt" 2>/dev/null; exit; fi\nfor a in "$@"; do printf "%s\\n" "$a"; done > "$HOME/claude-$2.txt"\n'); chmodSync(join(bin, 'claude'), 0o755);
  const env = Object.fromEntries(Object.entries(process.env).filter(([k]) => !/^(XDG_|CODEX_HOME|STUDIO|GODOT_PROJECT|REMI_)/.test(k))); Object.assign(env, { HOME: home, PATH: bin + delimiter + env.PATH });
  const go = (...words) => spawnSync('sh', ['-c', 'node - "$@" < "$0"', CONNECT, ...words], { cwd: box, env, encoding: 'utf8' });      // as the line on the page does: out of a pipe
  const files = ['claude-desktop', 'cursor', 'codex', 'gemini', 'vscode', 'windsurf'], apps = C.appsFor(process.platform, home, {});
  mkdirSync(join(home, '.cursor')); writeFileSync(join(home, '.cursor/mcp.json'), '{"mcpServers":{"mine":{"command":"x"}}}'); mkdirSync(join(home, '.gemini')); writeFileSync(join(home, '.gemini/settings.json'), '{ // my own\n}');

  // Nobody at a keyboard (setsid: no terminal belongs to it) and no `yes`: it says what it would do, and does nothing.
  const asked = spawnSync('setsid', ['sh', '-c', 'node - "$@" < "$0"', CONNECT, `from=${pack}`, 'cursor'], { cwd: box, env, encoding: 'utf8' });
  if (!asked.error) { assert.equal(asked.status, 1); assert.match(asked.stdout, /the studio +.*\.remi-studio[\s\S]*Godot 4\.7[\s\S]*Cursor +one entry "remi" in .*mcp\.json +\(a copy of the old one/); assert.match(asked.stderr, /word yes/); assert.ok(!existsSync(join(home, '.remi-studio'))); }
  const first = go(`from=${pack}`, 'yes', 'claude-code', ...files); assert.equal(first.status, 1, first.stdout + first.stderr); assert.match(first.stdout, /Gemini CLI is NOT connected: its settings are no plain JSON/);
  assert.equal(readFileSync(join(home, '.gemini/settings.json'), 'utf8'), '{ // my own\n}', 'what it does not understand it does not touch');
  rmSync(join(home, '.gemini/settings.json')); const again = go(`from=${pack}`, '--yes', 'claude-code', ...files); assert.equal(again.status, 0, again.stdout + again.stderr);
  assert.deepEqual(JSON.parse(readFileSync(join(home, '.cursor/mcp.json.before-remi'), 'utf8')), { mcpServers: { mine: { command: 'x' } } });

  // Claude Code: somebody's own remi stays, ours of before is renewed.
  const own = join(home, 'claude-has.txt'), told = readFileSync(join(home, 'claude-add.txt'), 'utf8').trim().split('\n'); rmSync(join(home, 'claude-add.txt')); writeFileSync(own, 'remi:\n  Command: mine\n  Args: x\n');
  const no = go(`from=${pack}`, 'yes', 'claude-code'); assert.equal(no.status, 1); assert.match(no.stdout, /Claude Code is NOT connected: there is a "remi" already that I did not make/); assert.ok(!existsSync(join(home, 'claude-remove.txt')) && !existsSync(join(home, 'claude-add.txt')));
  writeFileSync(own, `remi:\n  Command: ${told[6]}\n  Args: ${told[7]}\n`); assert.equal(go(`from=${pack}`, 'yes', 'claude-code').status, 0); assert.ok(existsSync(join(home, 'claude-remove.txt')) && existsSync(join(home, 'claude-add.txt')));

  const written = Object.fromEntries(files.map((id) => { const a = apps[id], text = readFileSync(a.file, 'utf8'); return [id, a.toml ? { command: JSON.parse(/^command = (.*)$/m.exec(text)[1]), args: JSON.parse(/^args = (.*)$/m.exec(text)[1]) } : JSON.parse(text)[a.under].remi]; }));
  assert.deepEqual(told.slice(0, 6), ['mcp', 'add', '--scope', 'user', 'remi', '--']); written['claude-code'] = { command: told[6], args: told.slice(7) };
  for (const [id, e] of Object.entries(written)) {
    assert.match(e.args[0], /[\\/]\.remi-studio[\\/]studio[\\/]mcp\.mjs$/, id);
    const a = talk(t, e, '/', env), hello = await a.hello(); assert.equal(hello.serverInfo.name, 'remi-studio-light', id); const { tools } = (await a.ask('tools/list')).result;
    for (const name of ['start_game', 'check_game', 'look', 'paint_place', 'handbook']) assert.ok(tools.some((x) => x.name === name), `${id}: no ${name}`); await a.end();
  }
  // Claude Desktop starts it in no folder at all. A game is made, played and seen.
  const a = talk(t, written['claude-desktop'], '/', env); await a.hello(); const made = await a.call('start_game', { kind: 'side-action', folder: 'dark-castle', title: 'Dark Castle' });
  assert.ok(!made.isError, made.content[0].text); const game = join(home, 'Remi Games/dark-castle'); assert.ok(existsSync(join(game, 'project.godot')), 'it lies in the folder for games');
  const seen = await a.call('look', { project: game }); assert.ok(!seen.isError, seen.content[0].text); const pic = seen.content.find((c) => c.type === 'image'); assert.ok(pic, JSON.stringify(seen.content).slice(0, 300)); assert.ok(pic.data.length > 2000);
  if (process.env.SHOT) writeFileSync(process.env.SHOT, Buffer.from(pic.data, 'base64')); await a.end();

  // A newer studio: the old one goes, apps and games stay as they are.
  const cursor = readFileSync(join(home, '.cursor/mcp.json'), 'utf8'), rules = readFileSync(join(game, 'game/data.gd'), 'utf8'), stale = join(home, '.remi-studio/studio/stale.txt'); writeFileSync(stale, 'old');
  const fresh = go('update', `from=${pack}`, 'yes'); assert.equal(fresh.status, 0, fresh.stderr); assert.ok(!existsSync(stale)); assert.equal(readFileSync(join(home, '.cursor/mcp.json'), 'utf8'), cursor); assert.equal(readFileSync(join(game, 'game/data.gd'), 'utf8'), rules);
  assert.match(readFileSync(join(home, '.remi-studio/studio/design/source/copy-of.txt'), 'utf8'), /[0-9a-f]{40}/, 'it knows which one it is');

  // An entry of before Light starts tools/godot/server.mjs: after `update` it still answers, with the full set of tools.
  const old = talk(t, { command: process.execPath, args: [join(home, '.remi-studio/studio/tools/godot/server.mjs')] }, '/', env); await old.hello(); assert.ok((await old.ask('tools/list')).result.tools.length >= 16); await old.end();

  const off = go('off', ...files); assert.equal(off.status, 0, off.stderr); assert.deepEqual(JSON.parse(readFileSync(join(home, '.cursor/mcp.json'), 'utf8')), { mcpServers: { mine: { command: 'x' } } }); assert.ok(existsSync(join(game, 'project.godot')), 'games stay');
  assert.ok(!readdirSync(join(home, '.remi-studio')).some((f) => /new|old|tar/.test(f)), 'nothing half done is left');
});
