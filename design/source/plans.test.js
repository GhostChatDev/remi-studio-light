// The 44 plans of chapter 48: whole, true to the files, small, without the names of other people's games.
// Run: node --test design/source/plans.test.js
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..', '..');
const read = (f) => fs.readFileSync(path.join(ROOT, f), 'utf8');
const heads = (file) => [...read(file).matchAll(/^## (\d+)\. (.+)$/gm)].map((m) => `${m[1]}. ${m[2]}`);
const PLANS = read('48-2D-GAME-PLANS.md').split(/^(?=## \d+\. )/m).slice(1);
const PARTS = ['Also called:', '**In one line:**', '**Start from:**', '**Already built:**', '**First version:**', '**Numbers:**', '**Pictures:**', '**Build order:**', '**Traps:**', '**Ready prompt:**', '**Read more:**'];
const load = (file) => import(`file://${path.join(ROOT, file)}`);

test('a plan for every kind of 2D game: the 33 of chapter 02 with the same numbers, and those that people ask for beside them', () => {
  const own = heads('48-2D-GAME-PLANS.md');
  assert.deepStrictEqual(own.slice(0, 33), heads('02-GENRES.md'));
  assert.deepStrictEqual(own.map((h) => parseInt(h, 10)), own.map((_, i) => i + 1));
  assert.ok(own.length >= 44, `${own.length} plans`);
});

test('every plan is whole and short, and what it names is there', async () => {
  const { ARGS } = await load('tools/pictures/sprites.mjs');
  const { fromWord, understand } = await load('tools/godot/lib/args.mjs');
  const dirs = (folder) => fs.readdirSync(path.join(ROOT, folder), { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => d.name);
  const kits = dirs('proof/arcade/kit'), flat = dirs('starters').filter((k) => !['adventure', 'sneak-shoot', 'town'].includes(k));
  const chapters = Object.fromEntries(fs.readdirSync(ROOT).filter((f) => /^\d\d-.*\.md$/.test(f)).map((f) => [f.slice(0, 2), read(f)]));
  const words = (line) => Object.fromEntries([...line.matchAll(/([a-z]+)=("[^"]*"|[^\s`"]+)/g)].map(([, k, v]) => [k, v.replaceAll('"', '').replace(/[.,]+$/, '')]));
  for (const plan of PLANS) {
    const name = plan.split('\n', 1)[0];
    for (const part of PARTS) assert.ok(plan.includes(part), `${name} has no ${part}`);
    assert.ok(plan.length < 4200, `${name}: ${plan.length} characters`);
    const prompt = /```\n(.*?)\n```/s.exec(plan)[1];
    for (const word of ['tools/godot/cli.mjs studio new kind=', 'cli.mjs studio check', 'cli.mjs game strip', 'sprites', 'frog.py', '{NAME}', '{HERO}', '{WORLD}', 'stays 2D']) assert.ok(prompt.includes(word), `${name}: its prompt says nothing of ${word}`);
    for (const [, kind] of plan.matchAll(/`studio new` kind `([\w-]+)/g)) assert.ok(flat.includes(kind), `${name}: ${kind} is no 2D start`);
    for (const [, line] of plan.matchAll(/studio new (kind=[^\n]*)/g)) {
      const given = words(line);
      assert.ok(flat.includes(given.kind), `${name}: ${given.kind}`);
      for (const kit of given.kits?.split(',') ?? []) assert.ok(kits.includes(kit), `${name}: there is no kit ${kit}`);
    }
    for (const [, kit] of plan.matchAll(/\bkit[ /]`?([a-z]+)`/g)) assert.ok(kits.includes(kit), `${name}: there is no kit ${kit}`);
    const pictures = [...plan.matchAll(/`node tools\/pictures\/sprites\.mjs ([^`]+)`/g)];
    assert.ok(pictures.length, `${name} has no command for its pictures`);
    for (const [, line] of pictures) understand(ARGS, Object.fromEntries(Object.entries(words(line)).map(([k, v]) => [k, ARGS[k] ? fromWord(ARGS[k], v) ?? v : v])));
    for (const [ref, id, section] of plan.matchAll(/\b(\d\d) §(\d+[a-z]?)/g)) assert.match(chapters[id] ?? '', new RegExp(`^## ${section}\\. `, 'm'), `${name}: ${ref}`);
  }
});

test('no plan names a game of other people', () => {
  // Chapter 02 names them in one line of each kind ("Vibe only"): exactly those words may not stand here.
  const names = [...read('02-GENRES.md').matchAll(/^- \*\*Vibe only:\*\* (.+)$/gm)].flatMap((m) => m[1].split(/[,;(]/)).map((n) => n.replace(/[.)*]/g, '').trim()).filter((n) => /^[A-Z0-9]/.test(n) && n.length > 3 && n.split(' ').length < 6);
  assert.ok(names.length > 60, `${names.length} names`);
  const text = PLANS.join('\n');
  for (const n of names) assert.ok(!new RegExp(`(^|[^\\w])${n.replace(/[^\w\s]/g, '.')}($|[^\\w])`).test(text), `"${n}" is in the plans`);
});

test('a plan is found by the words people use, also children, also with typing errors; in doubt it asks back', async () => {
  const { findPlans, planFor, plans } = await load('tools/godot/lib/plans.mjs');
  const all = plans(ROOT);
  const asked = { 1: ['a jumping game', 'jump and run', 'platfromer'], 3: ['rougelike'], 6: ['spaceship game', 'bullethell'], 7: ['autorunner'], 8: ['racing', 'car game'], 10: ['scary game', 'make me a game where you run away from a monster'],
    12: ['tower defense', 'towerdefence', 'defend my castle'], 13: ['a farming game', 'fishing'], 14: ['card game'], 15: ['fighting game', 'figthing game', 'boxing'], 17: ['bullet heaven'], 18: ['a shooting game from above'], 19: ['stealth'], 21: ['rpg'],
    23: ['match 3', 'bubble shooter'], 24: ['build a city'], 26: ['soccer'], 27: ['co op', 'game for two players'], 33: ['33', 'bomb game'], 34: ['snake', 'brick breaker'], 35: ['idle game'], 36: ['chess'], 37: ['quiz'], 38: ['escape room'],
    39: ['building game'], 40: ['cooking game'], 41: ['rts'], 42: ['mini golf', 'pinball'], 43: ['virtual pet', 'cat game'], 44: ['hack and slash'] };
  for (const [number, ways] of Object.entries(asked)) for (const way of ways) assert.strictEqual(findPlans(way, all)[0]?.p.number, number, way);
  assert.strictEqual(planFor(ROOT, 'tower defense').plan.number, '12');
  assert.ok(planFor(ROOT, 'flying').several.length > 1);
  assert.deepStrictEqual(planFor(ROOT, 'zzzz'), {});
});
