#!/usr/bin/env node
/* Connects the tools of Remi Studio Light to an AI app on this computer. Needs only Node 18 or newer: no git, no npm, no package.
     Mac, Linux    curl -fsSL https://remi.ghostchat.tech/connect.js | node - claude-code
     Windows       irm https://remi.ghostchat.tech/connect.js | node - claude-code           (PowerShell)
   What it does, in this order. It says so first, with the places, and goes on when you press Enter (yes: without asking):
     1. Remi Studio Light from GitHub into ~/.remi-studio/studio (about 40 MB)
     2. Godot 4.7, if none is here (tools/setup.mjs: from Godot's own releases, checked by its SHA-512)
     3. one entry "remi" in the settings of the app you named. The old file stays beside it as <name>.before-remi
   More words:  look           says what is there, and whether the studio is older than the one on GitHub; changes nothing
                update         only the newest studio; no app is touched
                off <app>      takes the entry out again
                show <app>     prints the entry, to put it in by hand
                from=<file>    the studio out of this .tar.gz or folder instead of the net
                no-godot       leaves step 2 out
   Your games are never touched: each has its own copy of what it uses. */
'use strict';
const fs = require('fs'), os = require('os'), path = require('path'), { spawnSync } = require('child_process');
const REPO = 'GhostChatDev/remi-studio-light', NET = `https://codeload.github.com/${REPO}/tar.gz/refs/heads/main`, NAME = 'remi', SLOW = 900;      // seconds: a whole check of a game takes minutes

/** Where each app keeps the settings that hold for every folder. at(system, home, env) -> file. */
function appsFor(system, home, env) {
  const p = system === 'win32' ? path.win32 : path.posix, roaming = env.APPDATA || p.join(home, 'AppData', 'Roaming');
  const own = (name) => (system === 'win32' ? p.join(roaming, name) : system === 'darwin' ? p.join(home, 'Library', 'Application Support', name) : p.join(env.XDG_CONFIG_HOME || p.join(home, '.config'), name));
  return {
    'claude-code': { title: 'Claude Code', cli: 'claude', after: 'Start claude in the folder where your game shall live. /mcp shows remi.' },
    'claude-desktop': { title: 'Claude Desktop', file: p.join(own('Claude'), 'claude_desktop_config.json'), under: 'mcpServers', games: true, after: 'Quit Claude completely and open it again.' },
    cursor: { title: 'Cursor', file: p.join(home, '.cursor', 'mcp.json'), under: 'mcpServers', after: 'Open Cursor again, and the folder where your game shall live.' },
    codex: { title: 'Codex', file: p.join(env.CODEX_HOME || p.join(home, '.codex'), 'config.toml'), toml: true, after: 'Start codex in the folder where your game shall live.' },
    gemini: { title: 'Gemini CLI', file: p.join(home, '.gemini', 'settings.json'), under: 'mcpServers', more: { timeout: SLOW * 1000 }, after: 'Start gemini in the folder where your game shall live. /mcp shows remi.' },
    vscode: { title: 'VS Code', file: p.join(own('Code'), 'User', 'mcp.json'), under: 'servers', more: { type: 'stdio' }, after: 'Open VS Code again, and the folder where your game shall live. The tools are there in Agent mode.' },
    windsurf: { title: 'Windsurf', file: p.join(home, '.codeium', 'windsurf', 'mcp_config.json'), under: 'mcpServers', games: true, after: 'Open Windsurf again.' },
  };
}

/** The entry: this very Node with its whole path, because an app with windows does not know the paths of a shell. */
function entryFor(app, { node, server, games }) { return { command: node, args: [server], ...(app.games ? { env: { REMI_GAMES: games } } : {}), ...(app.more || {}) }; }

class Stop extends Error {}
/** Did this script make the entry? Then it starts the studio in .remi-studio: Light's own server (mcp.mjs), or, from before Light, tools/godot/server.mjs,
    which Light still has, so that an entry of before keeps working after `update`. Any other `remi` is somebody's own. */
const ours = (text) => /[\\/]\.remi-studio[\\/]studio[\\/](tools[\\/]godot[\\/]server|mcp)\.mjs/.test(text);
const NOT_OURS = `there is a "${NAME}" already that I did not make, so I leave it alone`;
/** The settings with the entry in it, or (entry null) without it. Whatever else is in the file stays. Not JSON: nothing is written. */
function intoJson(text, under, entry) {
  let all; try { all = text.trim() ? JSON.parse(text.replace(/^\uFEFF/, '')) : {}; } catch { throw new Stop('its settings are no plain JSON (perhaps with comments), so I leave them alone'); }
  if (!all || typeof all !== 'object' || Array.isArray(all) || all[under] !== undefined && (!all[under] || typeof all[under] !== 'object' || Array.isArray(all[under]))) throw new Stop(`its settings look different from what I know ("${under}"), so I leave them alone`);
  const there = all[under] && all[under][NAME]; if (there !== undefined && !ours([].concat(there && there.args || []).join(' '))) throw new Stop(NOT_OURS);
  if (entry) all[under] = { ...all[under], [NAME]: entry }; else if (all[under]) delete all[under][NAME];
  return JSON.stringify(all, null, 2) + '\n';
}
const FROM = '# remi: begin (made by connect.js)', TO = '# remi: end';
function intoToml(text, entry) {
  const line = text.includes('\r\n') ? '\r\n' : '\n', rows = text.split(/\r?\n/), a = rows.indexOf(FROM), b = rows.indexOf(TO);
  if (a >= 0 && b > a) rows.splice(a, b - a + 1);
  if (rows.some((r) => /^\s*\[\s*mcp_servers\s*\.\s*"?remi"?\s*[\].]/.test(r))) throw new Stop(NOT_OURS);
  const rest = rows.join(line).replace(/\s+$/, ''); if (!entry) return rest ? rest + line : '';
  const s = JSON.stringify;      // a JSON string is a TOML string
  return [...(rest ? [rest, ''] : []), FROM, `[mcp_servers.${NAME}]`, `command = ${s(entry.command)}`, `args = [${entry.args.map((x) => s(x)).join(', ')}]`, 'startup_timeout_sec = 30', `tool_timeout_sec = ${SLOW}`, TO, ''].join(line);
}

const say = (t) => console.log(t);
/** Enter, asked at the keyboard itself: when the script comes out of a pipe, stdin is the script. Nobody there to press it: no. */
function enterPressed() {
  let at; try { at = fs.openSync(process.platform === 'win32' ? '\\\\.\\CONIN$' : '/dev/tty', 'r'); } catch { throw new Stop('I can not ask you here. Put the word yes at the end of the line and it goes on by itself'); }
  process.stdout.write('\nEnter: go on.   Ctrl C: leave everything as it is. ');
  try { const b = Buffer.alloc(200), n = fs.readSync(at, b, 0, 200, null); if (!n || b.toString('utf8', 0, n).trim()) throw new Stop('you typed something else, so nothing was changed'); } finally { fs.closeSync(at); }
}
/** The commit that is here, and the one on GitHub ('' when nobody answers). */
const hereNow = (top) => { try { return (/\b[0-9a-f]{40}\b/.exec(fs.readFileSync(path.join(top, 'design/source/copy-of.txt'), 'utf8')) || [''])[0]; } catch { return ''; } };
const newest = () => fetch(`https://api.github.com/repos/${REPO}/commits/main`, { headers: { accept: 'application/vnd.github.sha' }, signal: AbortSignal.timeout(8000) }).then((r) => (r.ok ? r.text() : ''), () => '').then((t) => (/^[0-9a-f]{40}$/.test(t.trim()) ? t.trim() : ''));
function run(cmd, args, how = {}) {
  const win = process.platform === 'win32';      // claude is a .cmd there, and those need a shell
  return spawnSync(win && how.shell ? `"${cmd}"` : cmd, win && how.shell ? args.map((a) => `"${a}"`) : args, { encoding: 'utf8', windowsHide: true, ...how, shell: win && !!how.shell });
}
const has = (cmd) => run(cmd, ['--version'], { shell: true }).status === 0;

/** Written whole or not at all, and the file as it was stays beside it (the first one only: that is the one without us). */
function save(file, text) {
  let real = file; try { real = fs.realpathSync(file); } catch { /* a new one */ }
  fs.mkdirSync(path.dirname(real), { recursive: true }); const there = fs.existsSync(real), kept = real + '.before-remi';
  if (there && !fs.existsSync(kept)) fs.copyFileSync(real, kept);
  const fresh = `${real}.${process.pid}.new`; fs.writeFileSync(fresh, text, { mode: there ? fs.statSync(real).mode : 0o600 }); fs.renameSync(fresh, real);
  return there ? kept : '';
}

async function studio(home, from) {
  const into = path.join(home, 'studio'), mark = path.join(home, 'made-by-connect'), fresh = path.join(home, 'studio.new'), old = path.join(home, 'studio.old');
  if (fs.existsSync(into) && !fs.existsSync(mark)) throw new Stop(`${into} is there, but I did not make it. Move it away first`);
  fs.mkdirSync(home, { recursive: true }); for (const f of [fresh, old]) fs.rmSync(f, { recursive: true, force: true }); fs.mkdirSync(fresh);
  if (from && fs.statSync(from).isDirectory()) fs.cpSync(from, fresh, { recursive: true, filter: (f) => !/[\\/]\.git$/.test(f) });
  else {
    let file = from;
    if (!file) {
      say('   fetching the studio from GitHub ...');
      const got = await fetch(NET).catch((e) => { throw new Stop(`GitHub did not answer (${e.cause && e.cause.code || e.message}). Is the internet there?`); }); if (!got.ok) throw new Stop(`GitHub said ${got.status}`);
      file = path.join(home, 'studio.tar.gz'); fs.writeFileSync(file, Buffer.from(await got.arrayBuffer()));
    }
    const t = run('tar', ['-xzf', path.resolve(file), '-C', fresh]); if (!from) fs.rmSync(file, { force: true });
    if (t.status !== 0) throw new Stop('it could not be unpacked: ' + (t.error ? 'the program tar is missing' : t.stderr.trim().split('\n').pop()));
  }
  let top = fresh; const inside = fs.readdirSync(fresh); if (inside.length === 1) top = path.join(fresh, inside[0]);      // GitHub puts one folder around it
  if (!['mcp.mjs', 'light/tools.mjs', 'tools/godot/server.mjs', 'CONTENTS.md'].every((f) => fs.existsSync(path.join(top, f)))) throw new Stop('that is not Remi Studio Light. Nothing was changed');
  fs.writeFileSync(mark, 'Everything in this folder was put here by connect.js of Remi Studio. Your games are not in it.\n');
  if (fs.existsSync(into)) fs.renameSync(into, old); fs.renameSync(top, into); for (const f of [fresh, old]) fs.rmSync(f, { recursive: true, force: true });
  return into;
}

function enter(id, app, entry) {
  if (app.cli) {
    if (!has(app.cli)) throw new Stop(`I do not find the command ${app.cli} here`);
    const add = (command, args) => run(app.cli, ['mcp', 'add', '--scope', 'user', NAME, '--', command, ...args], { shell: true }), was = run(app.cli, ['mcp', 'get', NAME], { shell: true });
    if (was.status === 0 && !ours(was.stdout)) throw new Stop(NOT_OURS);
    const old = was.status === 0 && [/^\s*Command: (.+?)\s*$/m, /^\s*Args: (.+?)\s*$/m].map((r) => (r.exec(was.stdout) || [])[1]);
    if (was.status === 0) run(app.cli, ['mcp', 'remove', '--scope', 'user', NAME], { shell: true });
    if (entry) { const r = add(entry.command, entry.args); if (r.status !== 0) { if (old && old[0] && old[1]) add(old[0], [old[1]]); throw new Stop((r.stderr || r.stdout || 'it said no').trim()); } }
    return '';
  }
  const was = fs.existsSync(app.file) ? fs.readFileSync(app.file, 'utf8') : ''; if (!entry && !was) return '';
  return save(app.file, app.toml ? intoToml(was, entry) : intoJson(was, app.under, entry));
}
const shown = (app, entry) => (app.toml ? intoToml('', entry) : app.cli ? `${app.cli} mcp add --scope user ${NAME} -- "${entry.command}" "${entry.args[0]}"` : `${app.file}\n${intoJson('', app.under, entry)}`);

async function main(words) {
  if (Number(process.versions.node.split('.')[0]) < 18) throw new Stop(`this Node is ${process.versions.node}; it needs 18 or newer (nodejs.org)`);
  const home = os.homedir(), base = path.join(home, '.remi-studio'), games = path.join(home, 'Remi Games'), apps = appsFor(process.platform, home, process.env), names = Object.keys(apps);
  const from = (words.find((w) => w.startsWith('from=')) || '').slice(5), plain = words.filter((w) => !w.startsWith('from=') && !['no-godot', 'yes', '--yes'].includes(w)), verb = ['look', 'off', 'show', 'update'].includes(plain[0]) ? plain.shift() : 'on';
  const odd = plain.filter((w) => !apps[w]); if (odd.length || !plain.length && !['look', 'update'].includes(verb)) throw new Stop(`${odd.length ? `I do not know "${odd[0]}". ` : ''}Say which app: ${names.join(', ')}`);
  const at = path.join(base, 'studio'), server = path.join(at, 'mcp.mjs'), before = path.join(at, 'tools', 'godot', 'server.mjs'), entry = (app) => entryFor(app, { node: process.execPath, server, games });
  if (verb === 'show') return plain.forEach((id) => say(shown(apps[id], entry(apps[id]))));
  if (verb === 'look') {
    const mine = hereNow(at), theirs = fs.existsSync(before) ? await newest() : ''; say(`studio: ${fs.existsSync(before) ? `${at}${!mine || !theirs ? '' : mine === theirs ? ', the newest' : ', older than the one on GitHub: the word update brings it'}` : 'not here yet'}`);
    for (const id of names) { const a = apps[id], t = a.file && fs.existsSync(a.file) ? fs.readFileSync(a.file, 'utf8') : ''; say(`${id}: ${a.cli ? (has(a.cli) ? 'is here' : 'not found') : !fs.existsSync(path.dirname(a.file)) ? 'not found' : [server, before].some((f) => t.includes(f) || t.includes(JSON.stringify(f).slice(1, -1))) ? 'connected' : 'is here, not connected'}`); }
    return;
  }
  if (verb === 'off') { for (const id of plain) { enter(id, apps[id], null); say(`${apps[id].title}: remi is out of it.`); } return say(`The studio itself stays in ${base}. Delete that folder if you no longer want it.`); }
  say('Remi will put this on your computer:');
  say(`  the studio      ${at}   (${from ? 'from ' + from : 'about 40 MB from github.com/' + REPO}; 60 MB on your disk)${fs.existsSync(at) ? '   instead of the one that is there' : ''}`);
  if (!words.includes('no-godot')) say('  Godot 4.7       only if none is here   (80 to 170 MB from its makers, checked)');
  for (const id of plain) { const a = apps[id]; say(a.cli ? `  ${a.title.padEnd(16)}one entry "${NAME}", by its own command: ${a.cli} mcp add` : `  ${a.title.padEnd(16)}one entry "${NAME}" in ${a.file}${fs.existsSync(a.file) ? `   (a copy of the old one stays beside it)` : '   (new)'}`); }
  if (verb === 'update') say('  No app and no game is touched.');
  if (!words.some((w) => w === 'yes' || w === '--yes')) enterPressed();
  const top = await studio(base, from); say(`1. The studio is in ${top}`); if (verb === 'update') return say('It is the newest now. Start your AI app again. Games you made keep the tools they have.');
  if (!words.includes('no-godot')) { say('2. Godot 4.7 ...'); const g = spawnSync(process.execPath, [path.join(top, 'tools', 'setup.mjs'), 'godot'], { stdio: ['ignore', 'inherit', 'inherit'] }); if (g.status !== 0) say('   Godot did not come. The tools can read and plan without it, but not run a game. Try this line again later.'); }
  let red = 0;
  for (const id of plain) {
    const a = apps[id];
    try { if (a.games) fs.mkdirSync(games, { recursive: true }); const kept = enter(id, a, entry(a)); say(`3. ${a.title} is connected.${kept ? ` Its settings as they were: ${kept}` : ''}\n   ${a.after}`); }
    catch (e) { if (!(e instanceof Stop)) throw e; red++; say(`3. ${a.title} is NOT connected: ${e.message}. Put this in by hand:\n\n${shown(a, entry(a))}`); }
  }
  if (!red) say('\nThen say: "Make me a small game with remi: a knight in a dark castle. Play it once yourself and show me a picture."');
  return red;
}
module.exports = { appsFor, entryFor, intoJson, intoToml, Stop };
if (!module.parent || module.id === '[stdin]' || require.main === module) main(process.argv.slice(2)).then((red) => { process.exitCode = red ? 1 : 0; }, (e) => { console.error(e instanceof Stop ? `Stopped: ${e.message}.` : e); process.exitCode = 1; });
