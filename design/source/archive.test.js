// How big is the studio when somebody copies it as one file (GitHub's "Download ZIP", an AI app that opens a repository that way)?
// Ghost Code opens nothing above 60 MB. .gitattributes leaves the pictures and sounds of the handbook and of the example games out of such a copy.
// Run: node --test design/source/archive.test.js      Outside a git clone it is NOT CHECKED (skipped, and it says so).
const { test } = require('node:test');
const assert = require('node:assert');
const { spawn, spawnSync } = require('child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');

const ROOT = path.join(__dirname, '..', '..');
const git = (...args) => spawnSync('git', args, { cwd: ROOT, encoding: 'utf8', maxBuffer: 1e8 });
const top = git('rev-parse', '--show-toplevel').stdout.trim();
const skip = top && fs.realpathSync(top) === fs.realpathSync(ROOT) ? false : 'NOT CHECKED: this is no git clone of the studio';
const MOST = 40e6;

// The files as they stand here, so that a line in .gitattributes counts before it is committed.
const pack = (file) => new Promise((done) => {
  const run = spawn('git', ['archive', '--worktree-attributes', '--format=tar.gz', '-o', file, 'HEAD'], { cwd: ROOT, stdio: 'inherit' });
  run.on('close', done);
});

test('a copy of the studio as one file', { skip }, async (t) => {
  const box = fs.mkdtempSync(path.join(os.tmpdir(), 'studio-copy-'));
  t.after(() => fs.rmSync(box, { recursive: true, force: true }));
  const file = path.join(box, 'copy.tar.gz');
  assert.strictEqual(await pack(file), 0);

  await t.test('is under 40 MB', () => {
    const size = fs.statSync(file).size;
    assert.ok(size < MOST, `${(size / 1e6).toFixed(1)} MB, at most ${MOST / 1e6}: something new and big needs a line in .gitattributes`);
  });

  const copy = path.join(box, 'copy');
  fs.mkdirSync(copy);
  assert.strictEqual(spawnSync('tar', ['-xzf', file, '-C', copy]).status, 0);

  await t.test('lacks only pictures and sounds of the handbook and the example games, and what a command makes anew', () => {
    const gone = git('ls-tree', '-r', '-z', '--name-only', 'HEAD').stdout.split('\0').filter((f) => f && !fs.existsSync(path.join(copy, f)));
    const wrong = gone.filter((f) => !/^((design|proof\/arcade\/games)\/.*\.(png|wav|ogg|res|glb)|design\/.*\.webp|shelf\/demo\/[^/]+\.png)$/.test(f));
    // What a command makes anew: allowed only while the text or code it is made from is in the copy.
    const madeFrom = (f) => {
      const [, place] = f.match(/^((?:(?:proof\/arcade\/kit\/world|showcase\/[^/]+)\/places|tools\/pictures\/tests\/data\/skies)\/[^/]+\/)[^/]+\.webp$/) || [];
      const [, band] = f.match(/^(proof\/arcade\/kit\/sound\/(?:bands|songs)\/[^/]+)\.(?:res|wav|wav\.import)$/) || [];
      const [, figure] = f.match(/^((?:showcase\/[^/]+\/art|proof\/arcade\/kit\/paint\/cast)\/[^/]+\/)(figure\.json|paint\.webp)$/) || [];
      if (f === 'starters/jazz/game/tune.res') return ['starters/jazz/game/tune.txt', 'proof/arcade/kit/sound/tools/make_sounds.gd'];      // tools/studio.gd makes it for a new game
      if (/^starters\/jazz\/art\/boss\.(png|json)$/.test(f)) return ['starters/jazz/game/boss_body.gd', 'starters/jazz/game/boss_moves.gd', 'proof/arcade/kit/draw/tools/draw.gd'];      // tools/studio.gd paints it for a new game
      if (/^starters\/sneak-shoot\/(art\/\w+\.glb|sound\/\w+\.wav)$/.test(f)) return ['make.py', 'clayglb.py', 'people.py', 'things.py', 'sounds.py'].map((n) => 'starters/sneak-shoot/tools/sculpt/' + n).concat('tools/pictures/figure/clay.py');      // tools/studio.gd makes them for a new game
      if (place) return [place + 'place.txt', 'tools/pictures/place.py'];
      if (figure) return [figure + 'figure.txt', 'tools/pictures/pnt_make.py'];
      if (band) return [band + '.txt', 'proof/arcade/kit/sound/tools/make_sounds.gd'];
      if (/^proof\/(relay-yard\/sound\/[^/]+|ember-post\/sound\/music)\.wav$/.test(f)) return ['proof/relay-yard/sound/make_sounds.gd'];
      if (/^proof\/arcade\/kit\/art\/grain_[ab]\.png$/.test(f)) return ['tools/pictures/art_grain.py'];
      if (f === 'web/blade/hero.webp') return ['web/blade/tools/bake.gd', 'web/blade/tools/pack.py', 'proof/arcade/kit/paint/cast/kesra/figure.txt', 'tools/pictures/pnt_make.py'];
      if (f === 'web/blade/cut.webp') return ['web/blade/tools/phone.cjs'];      // a picture of the game for its README
      if (/^web\/remi\/heroes\/\w+\.[\w-]+\.(png|json)$/.test(f)) return ['bake.py', 'sheet.py', 'cast.py'].map((n) => 'tools/pictures/arcade/' + n).concat('web/remi/tools/heroes.py');
      const [, person] = f.match(/^web\/remi\/godot3d\/people\/(\w+)\.glb$/) || [];
      if (person) return [`people/${person}.json`, 'tools/pictures/people.py', 'tools/pictures/figure/lighten.py'];
      if (/^web\/remi\/page\/connect\/film\.(mp4|jpg)$/.test(f)) return ['web/remi/tools/connect_film/make.mjs', 'web/remi/tools/connect_film/film.html'];
      if (/^proof\/arcade\/front\/[^/]+\.jpg$/.test(f)) return ['proof/arcade/tools/make_front.gd'];
      return [];
    };
    const lost = wrong.filter((f) => !madeFrom(f).length || !madeFrom(f).every((from) => fs.existsSync(path.join(copy, from))));
    assert.deepStrictEqual(lost, []);
    // The tests of kit/sound know the same list: they say the command for these, and any other file that is missing is red.
    const sounds = gone.map((f) => (f.match(/^proof\/arcade\/kit\/sound\/(.+\.(?:res|wav))$/) || [])[1]).filter(Boolean).sort();
    const known = [...fs.readFileSync(path.join(copy, 'proof/arcade/kit/sound/tests/snd_there.gd'), 'utf8').match(/LEFT_OUT[^\]]*\] = \[([^\]]*)\]/)[1].matchAll(/"([^"]+)"/g)].map((m) => m[1]).sort();
    assert.deepStrictEqual(sounds, known);
    for (const f of ['AGENTS.md', 'tools/studio.gd', 'starters/side-action/art/hero.png', 'starters/side-action/game/tune.res', 'proof/arcade/kit/sound/kit.json']) {
      assert.ok(fs.existsSync(path.join(copy, f)), f);
    }
  });

  await t.test('knows its commit, and its handbook checks itself without calling the pictures broken', () => {
    const { commit } = require(path.join(copy, 'design', 'source', 'copy.js'));
    assert.strictEqual(commit, require('./copy.js').commit || git('rev-parse', 'HEAD').stdout.trim());      // a copy of a copy keeps the first one
    const links = path.join(copy, 'design', 'source', 'check-links.js');
    const good = spawnSync(process.execPath, [links], { encoding: 'utf8' });
    assert.strictEqual(good.status, 0, good.stdout);
    assert.match(good.stdout, /NOT CHECKED: [1-9]\d* picture links/);
    fs.appendFileSync(path.join(copy, 'README.md'), '\n[page](design/nobody.html) <img src="design/nobody.svg">\n');
    const bad = spawnSync(process.execPath, [links], { encoding: 'utf8' });
    assert.strictEqual(bad.status, 1);
    assert.match(bad.stdout, /BROKEN: README\.md.*nobody\.svg/);
  });
});
