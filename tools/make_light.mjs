#!/usr/bin/env node
// Makes Remi Studio Light out of a checkout of the full studio. What is taken stands in the lists below; nothing else comes along.
//   node tools/make_light.mjs --from <full studio folder> [--to <folder>]     (--to: this light studio, if not said)
// The light studio's own files (OWN) are kept, and copied along when --to is another folder. made-from.json says from which commit.
import { execFileSync } from 'node:child_process';
import { copyFileSync, existsSync, lstatSync, mkdirSync, readFileSync, rmSync, rmdirSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const STAMP = 'made-from.json';

// The files of the light studio itself. They are written here, not taken from the full one.
export const OWN = [
  'tools/make_light.mjs', 'studio.mjs', 'mcp.mjs', 'light/tools.mjs', 'light/sheet.gd', 'light/dye.gd', 'light/sprites.gd', 'light/2D-GAMES.md', 'light/AGENTS.head.md',
  'SKILL.md', 'README.md', 'tests/light.test.mjs',
  'starters/platform/.gitignore', 'starters/platform/AGENTS.md', 'starters/platform/CLAUDE.md', 'starters/platform/build/.gdignore',
  'starters/platform/export_presets.cfg', 'starters/platform/game/data.gd', 'starters/platform/game/main.gd', 'starters/platform/game/main.tscn',
  'starters/platform/game/room.gd', 'starters/platform/icon.svg', 'starters/platform/project.godot', 'starters/platform/shots/.gdignore',
  'starters/platform/starter.json', 'starters/platform/tests/bot.gd', 'starters/platform/tests/test_play.gd', 'starters/platform/tests/test_rooms.gd',
  'starters/blank/.gitignore', 'starters/blank/AGENTS.md', 'starters/blank/CLAUDE.md', 'starters/blank/build/.gdignore',
  'starters/blank/export_presets.cfg', 'starters/blank/game/data.gd', 'starters/blank/game/main.gd', 'starters/blank/game/main.tscn',
  'starters/blank/game/rules.gd', 'starters/blank/icon.svg', 'starters/blank/project.godot', 'starters/blank/shots/.gdignore',
  'starters/blank/starter.json', 'starters/blank/tests/test_play.gd', 'starters/blank/tests/test_rules.gd',
];

// What is taken from the full studio. `**` is any depth, `*` is one name.
export const TAKE = [
  'starters/**', 'proof/arcade/kit/**', 'proof/arcade/CONTRACT.md',
  'tools/studio.gd', 'tools/studio.gd.uid', 'tools/cast.gd', 'tools/cast.gd.uid', 'tools/comet.gd', 'tools/comet.gd.uid', 'tools/level.gd', 'tools/level.gd.uid', 'tools/setup.mjs', 'tools/.gdignore',
  'tools/godot/**', 'tools/pictures/**', 'tools/painted/**', 'tools/apps/**', 'tools/web/**', 'tools/blender/**',
  '[0-9][0-9]-*.md', 'CONTENTS.md', 'CLAUDE.md', 'people/**', 'things/**',
  '.mcp.json', '.cursor/mcp.json', '.vscode/mcp.json', '.codex/config.toml', '.gemini/settings.json', 'opencode.json', '.gitignore',
  'LICENSE*', 'NOTICE*',                                    // the full studio has none of its own today
];

// Not taken: tests of the tools, and sounds and pictures that Godot alone makes again. The painted figures and places of the kits paint and world
// are taken although a command makes them too: that command needs Python with numpy and scipy, and the kits' own tests are red without them.
export const LEAVE = [
  'tools/godot/tests/**', 'tools/pictures/tests/**',
  // tools/studio.gd makes these by itself when a new game lacks them
  'starters/*/game/tune.res', 'starters/jazz/art/boss.png', 'starters/jazz/art/boss.json',
  // godot --headless -s kit/sound/tools/make_sounds.gd -- <name>
  'proof/arcade/kit/sound/bands/*.res',
  ...['menu', 'fight_1', 'fight_2', 'run_gun', 'blade', 'castle', 'boss'].flatMap((s) => [`proof/arcade/kit/sound/songs/${s}.wav`, `proof/arcade/kit/sound/songs/${s}.wav.import`]),
];

// An app that opens this folder starts the light door (mcp.mjs, ten tools). A new game gets the files as the full studio has them, out of light/game:
// they start the game's own copy of the Godot tools.
export const APPS = ['.mcp.json', '.cursor/mcp.json', '.vscode/mcp.json', '.codex/config.toml', '.gemini/settings.json', 'opencode.json'];
const FULL_DOOR = 'tools/godot/server.mjs', FOR_GAMES = 'light/game';
function lightDoor(file, text) {
  if (!text.includes(FULL_DOOR) || !/"godot"|mcp_servers\.godot/.test(text)) throw new Error(`${file} of the full studio has changed: it does not start ${FULL_DOOR} as "godot". See APPS in tools/make_light.mjs.`);
  return text.replaceAll(FULL_DOOR, 'mcp.mjs').replace('"godot"', '"remi"').replace('mcp_servers.godot', 'mcp_servers.remi');
}

// Lines that name what the light studio does not have (the shelf of other people's add-ons).
const DROP_LINES = [{ files: 'starters/*/AGENTS.md', has: '-- shelf' }];

// Faults of the full studio that are mended here until it mends them itself. Each `find` must still be there: if not, make() stops, and somebody
// looks whether the full studio has mended it (then the line goes away).
//   One more foe turned the game's own check red: tests that set up a scene of their own, and the stage of the films, now keep added foes out.
//   test_cast and test_play still play with them.
const STAGED = ['armory', 'arts', 'base', 'combos', 'comfort', 'magic', 'rules', 'signs', 'smooth', 'thumbs'];
const ALONE = 'GameCast.alone = true';
export const MEND = [
  { file: 'starters/side-action/game/cast.gd', find: 'static var playing: String = first()', put: 'static var alone: bool = false                       # a test or a film that sets up its own scene: no added foe comes into it\nstatic var playing: String = first()' },
  { file: 'starters/side-action/game/cast.gd', find: '\treturn all.get(list, {}) if all is Dictionary else {}', put: '\tif alone and list == "foes":\n\t\treturn {}\n\treturn all.get(list, {}) if all is Dictionary else {}' },
  ...STAGED.map((t) => ({ file: `starters/side-action/tests/test_${t}.gd`, find: 'func run() -> void:\n', put: `func run() -> void:\n\t${ALONE}\n` })),
  { file: 'starters/side-action/tools/look_stage.gd', find: 'func _ready() -> void:\n', put: `func _ready() -> void:\n\t${ALONE}\n` },
  // test_cast struck every foe from the front: a shield turns that away, so it "could not be beaten". It is struck from behind, as a player does it.
  { file: 'starters/side-action/tests/test_cast.gd', find: 'foe.take({"damage": 999, "dir": 1, "weight": 3})', put: 'foe.take({"damage": 999, "dir": foe.facing, "weight": 3})' },
  { file: 'starters/side-action/AGENTS.md', find: 'LOOK, change, again.', put: 'LOOK, change, again. That sheet shows no blade: judge blows with `look move cut_1` (below).' },
];

// Lines that send the reader to what is only in the full studio, or not to the light one's own way.
MEND.push({ file: '43-HERO-FROM-PICTURES.md', find: '`python3 tools/painted/frog.py art/frog.glb` makes a whole hero', put: '**For a 2D game:** `python3 -B <studio>/tools/painted/frog.py bodies/hero.glb`, then the tool `sprites` makes flat pictures of him: `{"file":"bodies/hero.glb","name":"hero","look":"pixel","view":"side","height":64}`. They lie in `art/hero.png` and `.tres` for an AnimatedSprite2D. The script makes a whole hero' });
// This studio carries the songs of kit sound as text only. A game that makes one (kit/sound/tools/make_sounds.gd) has not changed the kit: a tune
// whose text lies beside it is not counted in the kit's number.
MEND.push({ file: 'tools/studio.gd', find: '\t\tif file.get_extension() in BESIDE:\n\t\t\tcontinue\n\t\tvar bytes', put: '\t\tif file.get_extension() in BESIDE:\n\t\t\tcontinue\n\t\tif file.get_base_dir() in ["songs", "bands"] and file.get_extension() in ["wav", "res"] and FileAccess.file_exists(folder.path_join(file.get_basename() + ".txt")):\n\t\t\tcontinue                                         # a tune made from the text beside it\n\t\tvar bytes' });
MEND.push({ file: 'tools/godot/lib/kits.mjs', find: "    let bytes = readFileSync(join(folder, file));", put: "    if (/^(songs|bands)\\/.+\\.(wav|res)$/.test(file) && existsSync(join(folder, file.replace(/\\.\\w+$/, '.txt')))) continue;      // a tune made from the text beside it\n    let bytes = readFileSync(join(folder, file));" });
// The band's test wants any other tune; this studio carries only town along.
MEND.push({ file: 'proof/arcade/kit/sound/tests/test_band.gd', find: 'SndBox.music("menu")', put: 'SndBox.music("town")' });
// A farmer or a teacher needs no sword: `frog.py bodies/hero.glb bare`.
for (const [find, put] of [['import bones, glb\n', "import bones, glb\nif any(word.startswith('-') for word in sys.argv[1:]):\n    sys.exit(__doc__)\nBARE = 'bare' in sys.argv                                    # without the sword: for games where nobody fights\n"], ["    b.tube('grip',", "    if BARE:\n        return b\n    b.tube('grip',"],
  ["s.lay(c['grip'], BROWN, strokes=40); s.lay(c['guard'], GOLD, strokes=60)", "BARE or (s.lay(c['grip'], BROWN, strokes=40), s.lay(c['guard'], GOLD, strokes=60))"], ["    s.lay(c['blade'], STEEL, (150, 168, 190), strokes=160, lean=.1); s.save(to)", "    BARE or s.lay(c['blade'], STEEL, (150, 168, 190), strokes=160, lean=.1)\n    s.save(to)"]]) MEND.push({ file: 'tools/painted/frog.py', find, put });
MEND.push({ file: 'proof/arcade/kit/sprite/spr_font.gd', find: 'extends RefCounted\n', put: 'extends RefCounted\n## Sharp letters: texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST on the node that draws them, else they get soft edges.\n' });
MEND.push({ file: 'tools/godot/README.md', find: 'from a clone', put: 'from a clone of the full studio' });
MEND.push({ file: 'tools/studio.gd',
  find: '\t\tif FileAccess.file_exists(home.path_join(file)) and not FileAccess.file_exists(folder.path_join(file)):\n\t\t\t_copy(home.path_join(file), folder.path_join(file))',
  put: `\t\tif FileAccess.file_exists(home.path_join("${FOR_GAMES}").path_join(file)) and not FileAccess.file_exists(folder.path_join(file)):\n\t\t\t_copy(home.path_join("${FOR_GAMES}").path_join(file), folder.path_join(file))` });

/** The text of one file of the full studio, mended. */
function mend(file, text) {
  let out = text.replaceAll('\r\n', '\n');
  for (const m of MEND.filter((one) => one.file === file)) {
    if (!out.includes(m.find)) throw new Error(`${file} of the full studio has changed: "${m.find.trim()}" is not in it. See MEND in tools/make_light.mjs.`);
    out = out.replace(m.find, () => m.put);
  }
  return out;
}

export function shape(pattern) {
  const out = pattern.replace(/\*\*\/|\*\*|\*|\[0-9\]|[.+^$(){}|?\\[\]]/g, (m) => ({ '**/': '(?:.*/)?', '**': '.*', '*': '[^/]*', '[0-9]': '[0-9]' })[m] ?? `\\${m}`);
  return new RegExp(`^${out}$`);
}
const any = (patterns) => { const all = patterns.map(shape); return (path) => all.some((s) => s.test(path)); };

/** The two tables of the full AGENTS.md (the handbook tool reads them), without the column of examples that are not here. */
function tables(full) {
  const out = [];
  let part = null, drop = -1;
  for (const line of full.split(/\r?\n/)) {
    if (/^## [AB]\. /.test(line)) { part = line; out.push('', line, ''); drop = -1; continue; }
    if (line.startsWith('## ')) part = null;
    if (!part || !line.startsWith('|')) continue;
    const cells = line.replace(/^\||\|\s*$/g, '').split('|');
    if (drop < 0) drop = cells.findIndex((c) => c.includes('Example in'));
    if (drop >= 0) cells.splice(drop, 1);
    out.push(`|${cells.join('|')}|`);
  }
  if (out.filter((l) => l.startsWith('|')).length < 20) throw new Error('The two tables of AGENTS.md were not found in the full studio. Has its shape changed?');
  return out.join('\n');
}

export function make(from, to = HERE) {
  from = resolve(from);
  to = resolve(to);
  if (to === from || to.startsWith(from + sep) || from.startsWith(to + sep)) throw new Error('--to must lie outside of the full studio, and not hold it.');
  const git = (...words) => execFileSync('git', ['-c', 'core.quotepath=off', '-C', from, ...words], { encoding: 'utf8', maxBuffer: 64 << 20 });
  if (!existsSync(join(from, 'CONTENTS.md')) || !existsSync(join(from, 'tools', 'studio.gd'))) throw new Error(`${from} is not the full studio (no CONTENTS.md or tools/studio.gd).`);
  const commit = git('rev-parse', 'HEAD').trim();
  const changed = git('status', '--porcelain', '--untracked-files=no').trim() !== '';
  const taken = any(TAKE), left = any(LEAVE);
  const files = git('ls-files', '-z').split('\0').filter((f) => f && taken(f) && !left(f) && lstatSync(join(from, f)).isFile()).sort();

  const gone = MEND.find((m) => !files.includes(m.file));
  if (gone) throw new Error(`${gone.file} is not in the full studio any more. See MEND in tools/make_light.mjs.`);
  const stamp = join(to, STAMP);
  const before = existsSync(stamp) ? JSON.parse(readFileSync(stamp, 'utf8')).files : [];
  const forGames = files.filter((f) => APPS.includes(f)).map((f) => `${FOR_GAMES}/${f}`);
  const wanted = new Set([...files, ...forGames, 'AGENTS.md', ...OWN]);
  for (const old of before) {
    if (wanted.has(old)) continue;
    rmSync(join(to, old), { force: true });
    for (let folder = dirname(join(to, old)); folder !== to; folder = dirname(folder)) try { rmdirSync(folder); } catch { break; }
  }
  const write = (file, data) => { mkdirSync(dirname(join(to, file)), { recursive: true }); writeFileSync(join(to, file), data); };
  const drops = DROP_LINES.map((d) => ({ ...d, is: shape(d.files) }));
  for (const file of files) {
    if (APPS.includes(file)) {
      const text = readFileSync(join(from, file), 'utf8');
      write(`${FOR_GAMES}/${file}`, text);
      write(file, lightDoor(file, text));
      continue;
    }
    mkdirSync(dirname(join(to, file)), { recursive: true });
    const drop = drops.find((d) => d.is.test(file));
    if (drop || MEND.some((m) => m.file === file)) {
      const text = readFileSync(join(from, file), 'utf8');
      write(file, mend(file, drop ? text.split('\n').filter((l) => !l.includes(drop.has)).join('\n') : text));
    } else copyFileSync(join(from, file), join(to, file));
  }
  if (to !== HERE) for (const file of OWN) if (existsSync(join(HERE, file))) { mkdirSync(dirname(join(to, file)), { recursive: true }); copyFileSync(join(HERE, file), join(to, file)); }
  write('AGENTS.md', `${readFileSync(join(HERE, 'light', 'AGENTS.head.md'), 'utf8').trimEnd()}\n${tables(readFileSync(join(from, 'AGENTS.md'), 'utf8'))}\n`);
  const bytes = [...files, ...forGames, 'AGENTS.md', ...OWN].reduce((sum, f) => sum + (existsSync(join(to, f)) ? statSync(join(to, f)).size : 0), 0);
  write(STAMP, `${JSON.stringify({ studio: 'Remi 2D and 3D Studio', commit, uncommitted_changes: changed, bytes, files: [...files, ...forGames, 'AGENTS.md'] }, null, 1)}\n`);
  return { commit, changed, files: files.length, bytes };
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const word = (name) => { const i = process.argv.indexOf(name); return i > 0 ? process.argv[i + 1] : undefined; };
  if (!word('--from')) { console.error('node tools/make_light.mjs --from <full studio folder> [--to <folder>]'); process.exit(2); }
  try {
    const made = make(word('--from'), word('--to'));
    console.log(`made from ${made.commit.slice(0, 7)}${made.changed ? ' (with changes that are not committed)' : ''}: ${made.files} files taken, ${(made.bytes / 1e6).toFixed(1)} MB in all`);
  } catch (error) { console.error(error.message); process.exit(1); }
}
