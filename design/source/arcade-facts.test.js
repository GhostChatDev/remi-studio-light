// Holds numbers and paths in the arcade chapters (32 to 42) against the code of proof/arcade, so that a change of a game shows
// which sentence of the handbook became false. Run: node --test design/source/arcade-facts.test.js
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..', '..');
const read = (f) => fs.readFileSync(path.join(ROOT, f), 'utf8');
const ARCADE = path.join(ROOT, 'proof', 'arcade');
const code = (f) => fs.readFileSync(path.join(ARCADE, f), 'utf8');
const chapter = (n) => read(fs.readdirSync(ROOT).find((f) => f.startsWith(`${n}-`) && f.endsWith('.md')));
// These chapters describe the arcade with online fighters, touch and builds. On a branch without all three nothing can be compared.
const parts = ['games/arena/scripts/arn_online.gd', 'games/street/scripts/str_online.gd', 'kit/touch/tch_pad.gd'];
const skip = parts.some((f) => !fs.existsSync(path.join(ARCADE, f))) && 'the other parts of the arcade are not merged here';
const number = (text, name) => Number(text.match(new RegExp(`const ${name}: \\w+ = ([0-9.]+)`))[1]);

test('every path in the arcade chapters leads somewhere', { skip }, () => {
  const pages = fs.readdirSync(ROOT).filter((f) => /^(3[2-9]|4[0-2])-.*\.md$/.test(f)).concat('README.md');
  const lost = [];
  for (const page of pages) {
    for (const [, name] of read(page).matchAll(/`((?:proof|games|kit)\/[\w./-]*)/g)) {
      const at = name.startsWith('proof/') ? path.join(ROOT, name) : path.join(ARCADE, name);
      if (!fs.existsSync(at)) lost.push(`${page}: ${name}`);
    }
    for (const [, name] of read(page).matchAll(/`((?:arn|str|war|cas|mur|nd|nh|rig|act|spr|snd|net|tch)_\w+\.gd)`/g)) {
      if (!fs.readdirSync(ARCADE, { recursive: true }).some((f) => path.basename(f) === name)) lost.push(`${page}: ${name}`);
    }
    if (/see (the game's|each game's|its) folder/.test(read(page))) lost.push(`${page}: sends the reader to a folder without saying what is there`);
  }
  assert.deepStrictEqual(lost, []);
});

test('40: frames, their rule and the size of the art are those of Lantern Row', { skip }, (t) => {
  const text = chapter(40);
  const counts = ['suna', 'bram', 'juno', 'vesna'].map((id) => Object.values(JSON.parse(code(`games/street/art/${id}.json`)).clips)
    .reduce((sum, clip) => sum + Object.values(clip).reduce((n, frames) => n + frames.length, 0), 0));
  assert.ok(text.includes(`| ${Math.min(...counts)} to ${Math.max(...counts)} |`), `frames are ${counts}`);
  const bake = code('games/street/tools/bake.gd');
  const rule = ['startup', 'active', 'recovery'].map((part) => {
    const [, by, low, high] = bake.match(new RegExp(`m\\.${part} / ([0-9.]+)\\), (\\d+), (\\d+)`));
    return `${part} / ${Number(by)} (${low} to ${high})`;
  }).join(', ');
  assert.ok(text.includes(rule), rule);
  if (require('./copy.js').commit) return t.diagnostic('NOT CHECKED: the size of the art, this copy of the studio came without the pictures of the games');
  const art = path.join(ARCADE, 'games/street/art');
  const bytes = fs.readdirSync(art).filter((f) => f.endsWith('.png')).reduce((n, f) => n + fs.statSync(path.join(art, f)).size, 0);
  const said = Number(text.match(/All pictures of \*Lantern Row\*.* are ([0-9.]+) MB/)[1]);
  assert.ok(Math.abs(said - bytes / 1e6) < 0.1, `${bytes / 1e6} MB, the chapter says ${said}`);
});

test('33: camera, room between bodies and the light of a blow are those of Last Lantern', { skip }, () => {
  const text = chapter(33);
  const camera = code('games/arena/scripts/arn_camera.gd');
  const fx = code('games/arena/scripts/arn_fx.gd');
  const sparks = code('games/arena/tests/test_arena_sparks.gd');
  const facts = [
    `${number(camera, 'NEAREST')} to ${number(camera, 'FARTHEST')} m`,
    `${number(camera, 'LAST_EDGE').toFixed(2)} m inside the picture`,
    `by up to ${number(code('games/arena/scripts/arn_room.gd'), 'MOST')} m`,
    `only ${fx.match(/\(([0-9.]+) if counter else 1\.0\)/)[1]} times as big`,
    `| of a fighter | ${number(sparks, 'MOST_COVER') * 100} % |`,
    `| of a face | ${number(sparks, 'MOST_FACE') * 100} % |`,
    `longer than ${number(sparks, 'LONGEST')} steps`,
  ];
  for (const fact of facts) assert.ok(text.includes(fact), `33 does not say: ${fact}`);
});

test('35: the match answers on after its end as long as the chapter says', { skip }, () => {
  assert.ok(chapter(35).includes(`answers ${number(code('games/arena/scripts/arn_online.gd'), 'LINGER')} steps longer`));
});
