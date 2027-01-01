// The tool studio, on a tiny made-up studio in a throw-away folder: new, check, kits, the shelf.
import assert from 'node:assert/strict';
import { chmodSync, existsSync, readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { STUDIO, cli, folder, inStudio, put, read, withTools } from './helper.mjs';
import { hash } from '../lib/kits.mjs';

const T = 'extends SceneTree\n\n\nfunc _initialize() -> void:\n\tprint("PASS: ", Low.new().n)\n\tprint("RESULT: PASS (1 checks)")\n\tquit(0)\n';
const KIT = (version, needs, slow = []) => JSON.stringify({ version, godot: '4.7', needs, says: `kit of ${version}.`, slow });
const only = { skip: !inStudio && 'the studio is not here' };
const APPS = ['.mcp.json', '.cursor/mcp.json', '.vscode/mcp.json', '.codex/config.toml', '.gemini/settings.json', 'opencode.json'];

const mine = withTools({});                                   // tools/godot in its own little studio
const home = join(mine, '..', '..');
const files = {
  'CONTENTS.md': '', 'starters/mini/starter.json': '{"says": "one line about it", "kits": ["top"]}', 'starters/mini/project.godot': 'config_version=5\n\n[application]\n\nconfig/name="{{name}}"\n',
  'starters/mini/AGENTS.md': '# {{title}}\nThey are in the studio, `{{studio}}`.\n', 'starters/mini/tests/test_mini.gd': T,
  'proof/arcade/kit/top/kit.json': KIT('1.0.0', ['low']), 'proof/arcade/kit/top/top.gd': 'class_name Top\nextends Low\n',
  'proof/arcade/kit/low/kit.json': KIT('2.1.0', []), 'proof/arcade/kit/low/low.gd': 'class_name Low\nextends RefCounted\r\n\nvar n: int = 7\n', 'proof/arcade/kit/low/.hidden': 'x',
  'proof/arcade/kit/more/kit.json': KIT('1.2.0', ['low', 'side'], ['test_long']), 'proof/arcade/kit/more/more.gd': 'class_name More\nextends Low\n', 'proof/arcade/kit/more/tests/test_more.gd': T.replace('Low', 'More'), 'proof/arcade/kit/more/tests/test_long.gd': T,
  'proof/arcade/kit/side/kit.json': KIT('1.0.0', []), 'proof/arcade/kit/side/data/a.txt': 'a\r\nb\n',
};
if (inStudio) for (const [path, text] of [...Object.entries(files), ['tools/studio.gd', read(STUDIO, 'tools', 'studio.gd')], ...APPS.map((a) => [a, read(STUDIO, a)])]) put(join(home, path), text);
const ask = (words, cwd = home) => cli(['studio', ...words], { cwd, tools: mine });
const game = join(home, '..', `game-${process.pid}`);

test('kinds and a wrong kind', only, () => {
  assert.deepEqual([ask(['kinds']).text, ask(['kinds']).code], ['mini: one line about it', 0]);
  const wrong = ask(['new', 'kind=mni', 'folder=../x']);
  assert.deepEqual([wrong.code, /Did you mean "mini"/.test(wrong.text), existsSync(join(home, '..', 'x'))], [2, true, false]);
});

test('new makes a game that has the tools itself, for every app', only, () => {
  const got = ask(['new', 'mini', `../game-${process.pid}`, "Moss & Iron's"]);
  assert.equal(got.code, 0, got.text);
  assert.match(got.text, /^made .*mini with the kits top, low\nok +import\nok +read all code[\s\S]*can be played, after/);
  assert.match(ask(['check'], game).text, /test_mini[\s\S]*CHECK: PASS/, 'and its tests are green');
  assert.match(read(game, 'project.godot'), /config\/name="Moss & Iron\\?'s"/);
  for (const app of APPS) assert.equal(read(game, app), read(STUDIO, app), app);
  assert.ok(existsSync(join(game, 'tools', 'godot', '.gdignore')) && !existsSync(join(game, 'tools', 'godot', 'tests')));
  const own = cli(['project', 'info'], { cwd: game, tools: join(game, 'tools', 'godot') });
  assert.match(own.text, /^Moss & Iron's[\s\S]*kits: low 2\.1\.0, top 1\.0\.0/, 'its own copy works');
  assert.match(cli(['studio', 'kinds'], { cwd: game, tools: join(game, 'tools', 'godot') }).text, /^mini:/, 'and finds the studio through its AGENTS.md');
  put(join(home, '..', `more-${process.pid}`, 'README.md'), '# Mine\n');
  const more = ask(['new', 'mini', `../more-${process.pid}`, 'title=More', 'kits=side']);
  assert.match(more.text, /^made .*mini with the kits top, side, low\n[\s\S]*can be played/, 'more kits than the kind has, in a repository with a README');
  const again = ask(['new', 'mini', `../game-${process.pid}`]);
  assert.deepEqual([again.code, /not empty/.test(again.text)], [1, true]);
});

test('kits: a kit comes with its needs, and check finds it unchanged', only, () => {
  assert.match(ask(['kits'], game).text, /^low 2\.1\.0: .* {2}\[in this game\]\nmore 1\.2\.0: .* Needs low, side\.\nside/);
  const got = ask(['kit_add', 'more'], game);
  assert.equal(got.code, 0, got.text);
  assert.match(got.text, /In kit\/ now: more 1\.2\.0, side 1\.0\.0\./);
  const facts = JSON.parse(read(game, 'studio.json'));
  assert.deepEqual([Object.keys(facts.kits), facts.slow, facts.kind], [['low', 'top', 'more', 'side'], ['test_long'], 'mini']);
  assert.equal(hash(join(game, 'kit', 'low')), facts.kits.low.sha256, 'our number is the one of studio.gd');
  const check = ask(['check', 'more'], game);
  assert.equal(check.code, 0, check.text);
  assert.match(check.text, /kits unchanged: low 2\.1\.0, top 1\.0\.0, more 1\.2\.0, side 1\.0\.0[\s\S]*test_more[\s\S]*CHECK: PASS/);
  assert.match(cli(['project', 'import'], { cwd: game, tools: mine }).text, /Nothing new since the last import/, 'check has imported it');
  assert.match(ask(['kit_add', 'more'], game).text, /in this game already/);
  assert.equal(ask(['kit_add', 'mroe'], game).code, 2);
});

test('kit_add never writes over a folder, and check is red for a changed kit', only, () => {
  const other = folder({ 'project.godot': 'config_version=5\n', 'kit/side/mine.gd': 'mine' });
  const got = ask(['kit_add', 'more'], other);
  assert.deepEqual([got.code, /kit\/side is there/.test(got.text)], [1, true]);
  assert.deepEqual(readdirSync(join(other, 'kit')), ['side'], 'all or nothing');
  put(join(game, 'kit', 'low', 'low.gd'), 'class_name Low\nextends RefCounted\n\nvar n: int = 8\n');
  const check = ask(['check', 'mini'], game);
  assert.deepEqual([check.code, /RED +kit\/low was changed/.test(check.text)], [1, true]);
});

test('a kit out of a studio that is locked against writing can be changed in the game', only, () => {
  const low = join(home, 'proof', 'arcade', 'kit', 'low'), other = folder({ 'project.godot': 'config_version=5\n' });
  const lock = (write) => { for (const path of [join(low, 'low.gd'), join(low, 'kit.json'), low]) chmodSync(path, (statSync(path).mode & 0o555) | (write ? 0o200 : 0)); };
  lock(false);
  try { assert.equal(ask(['kit_add', 'low'], other).code, 0); } finally { lock(true); }
  for (const path of ['', 'low.gd', 'kit.json']) assert.ok(statSync(join(other, 'kit', 'low', path)).mode & 0o200, `kit/low/${path} is locked`);
});

test('the shelf: empty is said, a thing on it is put in with licence and settings, never from outside', only, () => {
  for (const file of ['shelf.gd', 'addon.gd', 'fetch.gd']) put(join(home, 'tools', file), read(STUDIO, 'tools', file));
  put(join(home, 'shelf', 'shelf.json'), JSON.stringify({ items: [] }));
  assert.match(ask(['shelf'], game).text, /nothing on the shelf/);
  assert.equal(ask(['shelf_add', 'talk'], game).code, 1);
  const thing = { name: 'talk', kind: 'addon', says: 'Speech.', when: 'Always.', not: 'x', ours: 'x', look: 'x', from: 'a/talk', tag: '3.1', commit: 'x', licence: 'MIT', credit: [['Talk by A, MIT', 'LICENSE']], folder: 'Talk', project: { autoload: { Talk: '*res://addons/Talk/talk.gd' } }, plugin: '', plugin_on: false, mind: ['Loud.'], use: ['Talk.say()'], count: 2, size_kb: 1 };
  put(join(home, 'shelf', 'shelf.json'), JSON.stringify({ items: [thing, { ...thing, name: '../evil' }, { ...thing, name: 'out', folder: '../../out' }] }));
  put(join(home, 'shelf', 'addons', 'talk', 'addons', 'Talk', 'talk.gd'), 'extends Node\n');
  put(join(home, 'shelf', 'addons', 'talk', 'addons', 'Talk', 'LICENSE'), 'MIT License\n');
  assert.match(ask(['shelf', 'speech'], game).text, /^talk +addon +1 kB +Speech\./);
  const got = ask(['shelf_add', 'talk'], game);
  assert.equal(got.code, 0, got.text);
  assert.match(got.text, /added talk[\s\S]*Mind: Loud\.[\s\S]*Talk\.say\(\)/);
  assert.match(read(game, 'project.godot'), /\[autoload\]\s+Talk="\*res:\/\/addons\/Talk\/talk\.gd"/);
  assert.ok(existsSync(join(game, 'addons', 'Talk', 'talk.gd')) && /Talk by A, MIT[\s\S]*MIT License/.test(read(game, 'THIRD-PARTY.txt')));
  assert.equal(ask(['shelf_add', 'talk'], game).code, 1, 'not twice');
  assert.match(ask(['shelf_add', 'talks'], game).text, /Did you mean talk/);
  for (const name of ['../evil', 'out']) assert.match(ask(['shelf_add', name], game).text, /not inside/);
});

test('the real shelf is seen through this door, with what is fetched', only, () => {
  assert.match(cli(['studio', 'shelf'], { cwd: STUDIO }).text, /^knight +body [\s\S]*^dialogue_manager +addon [\s\S]*^limboai +fetched /m);
  assert.match(cli(['studio', 'shelf', 'yati'], { cwd: STUDIO }).text, /^yati \(fetched\)[\s\S]*Licence: MIT[\s\S]*Mind: /);
});

test('the real studio lists its kinds and kits', only, () => {
  assert.match(cli(['studio', 'kinds'], { cwd: STUDIO }).text, /^side-action: /m);
  assert.match(cli(['studio', 'kits'], { cwd: STUDIO }).text, /^action \d[\s\S]*^test \d/m);
});
