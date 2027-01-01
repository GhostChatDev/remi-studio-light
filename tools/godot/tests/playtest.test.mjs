// test op=playtest: the words of the report from rounds we write ourselves, and a few real rounds in a new game.
import assert from 'node:assert/strict';
import { rmSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { FAIR, report } from '../lib/playtest.mjs';
import { STUDIO, cli, folder, inStudio, starter } from './helper.mjs';
import { KITS, copyIn, kitsOf, withNeeds } from '../lib/kits.mjs';

const round = (who, end, more = {}) => ({ who, seed: 1, end, s: 40, hp: 6, full: 12, at: [30, 9], hurt: [], stuck: [], pressed: { jump: 3, attack: 9 }, duel: false, ...more });
const many = (n, ...a) => Array.from({ length: n }, () => round(...a));

test('too hard, fair, too easy: by how often the usual player wins', () => {
  assert.match(report([...many(9, 'usual', 'won'), ...many(1, 'usual', 'lost')]).text, /^FAIR: a usual player wins 90 of 100\.\n {2}Fair for a road is 60 to 95/);
  assert.match(report(many(10, 'usual', 'won')).text, /^TOO EASY/); assert.match(report([...many(5, 'usual', 'won'), ...many(5, 'usual', 'lost')]).text, /^TOO HARD: a usual player wins 50 of 100/);
  assert.match(report([...many(5, 'usual', 'won'), ...many(5, 'usual', 'lost')], 'boss').text, /^FAIR/); assert.match(report(many(10, 'usual', 'won', { duel: true })).text, /^TOO EASY[^\n]*\n {2}Fair for a boss/);
  assert.ok(FAIR.boss[1] < FAIR.road[1]); assert.ok(!report(many(10, 'usual', 'won')).red, 'too easy is said, it is no fault');
});

test('where it dies and by what, where it does not get on, and which buttons nobody pressed', () => {
  const by = (what, x) => ({ hurt: [{ by: what, at: [x, 21], n: 2, s: 9 }] }), { text } = report([...many(4, 'usual', 'lost', by('walker', 41)), ...many(1, 'usual', 'lost', by('spikes', 9)), ...many(2, 'usual', 'time', { stuck: [[58, 17]] }), ...many(3, 'usual', 'won')]);
  assert.match(text, /a usual player: won 3 of 10, in 40 s \(40 to 40\), with 50 of 100 health left/); assert.match(text, /died 4 times, by walker near sign 40, row 20\n {2}died once, by spikes near sign 8, row 20/);
  assert.match(report([1, 12, 24, 36, 48].map((x) => round('new', 'lost', by('walker', x)))).text, /died 2 times elsewhere/);
  assert.match(text, /2 times the time was over: sign 30, row 9 \(2\)/); assert.match(text, /does not get on near sign 60, row 16: 2 times/); assert.match(text, /never pressed by the test player: shoot, dash, special, up, down/);
});

test('standing still and mashing never win: that is red', () => {
  assert.ok(!report([...many(9, 'usual', 'won'), ...many(1, 'still', 'time'), ...many(10, 'masher', 'lost')]).red); assert.ok(report([...many(9, 'usual', 'won'), ...many(1, 'still', 'won')]).red);
  const luck = report([...many(9, 'usual', 'won'), ...many(1, 'masher', 'won'), ...many(9, 'masher', 'lost')]); assert.ok(!luck.red); assert.match(luck.text, /wins 1 of 10/);
  const mash = report([...many(9, 'usual', 'won'), ...many(5, 'masher', 'won'), ...many(5, 'masher', 'lost')]); assert.ok(mash.red); assert.match(mash.text, /RED: who presses anything without looking wins 5 of 10/);
});

test('dull stretches, one button for everything, and which seeds to watch', () => {
  const { text } = report([round('usual', 'won', { dull: 14, dull_at: [20, 9], seed: 4, pressed: { attack: 96, dash: 2, special: 2 } }), round('usual', 'lost', { seed: 7 })]);
  assert.match(text, /longest time in which nothing happens: 14 s near sign 20, row 9 \(seed 4\)/); assert.match(text, /96 of 100 presses in the rounds he won are attack: one button is enough/); assert.match(text, /to watch: seed 7/); assert.match(text, /our own guess, not measured on people/);
  assert.doesNotMatch(report([round('usual', 'won', { dull: 3, dull_at: [1, 1], pressed: { attack: 8, dash: 2 } })]).text, /nothing happens|one button/);
});

test('a new game is played, the same seeds are the same rounds, and another project is told what is missing', { skip: !inStudio && 'needs the starters of the studio' }, () => {
  const root = join(folder(), 'g'), { kits } = starter('side-action', root); for (const kit of withNeeds(kitsOf(STUDIO), kits)) copyIn(join(STUDIO, KITS, kit), join(root, 'kit', kit));
  const go = () => cli(['--project', root, 'test', 'playtest', 'times=4', 'skill=usual', 'limit=60']), one = go(), bare = (t) => t.replace(/ in \d+ s\. The same/, '');
  assert.equal(one.code, 0, one.text); assert.match(one.text, /a usual player: won [34] of 4/); assert.match(one.text, /who only stands there does not win/); assert.match(one.text, /6 rounds, seeds 1 to 4/); assert.equal(bare(go().text), bare(one.text));
  const who = cli(['--project', root, 'test', 'playtest', 'skill=best']); assert.equal(who.code, 2, who.text); assert.match(who.text, /There is: new, usual, good, all/);
  rmSync(join(root, 'tests/bot.gd')); const no = go(); assert.equal(no.code, 1); assert.match(no.text, /Here is no tests\/bot\.gd/);
});

test('a runner has no end: it is said how far, never too hard, and mashing that keeps running is red', () => {
  const run = (who, end, far, more = {}) => round(who, end, { far, s: end === 'time' ? 180 : 30, ...more });
  const good = report([run('usual', 'time', 900), run('usual', 'time', 950), run('usual', 'lost', 200, { seed: 7, hurt: [{ by: 'walker', at: [800, 16], n: 12, s: 29 }] }), run('masher', 'lost', 60), run('still', 'lost', 40)]);
  assert.match(good.text, /^NO END: a runner is never won\. A usual player gets 900 m and is still running after the time in 67 of 100\./); assert.doesNotMatch(good.text, /TOO HARD|TOO EASY|wins|near sign/);
  assert.match(good.text, /a usual player: 900 m \(200 to 950\), still running 2 of 3\n {2}died once, by walker/); assert.match(good.text, /to watch: seed 7/); assert.match(good.text, /who presses anything without looking gets 60 m, still running 0 of 1/); assert.ok(!good.red);
  assert.ok(report([run('usual', 'time', 900), run('masher', 'time', 900)]).red);
});

test('run-and-shoot is played too: its test player takes marks where another takes a number', { skip: !inStudio && 'needs the starters of the studio' }, () => {
  const root = join(folder(), 'g'), { kits } = starter('run-shoot', root); for (const kit of withNeeds(kitsOf(STUDIO), kits)) copyIn(join(STUDIO, KITS, kit), join(root, 'kit', kit));
  const one = cli(['--project', root, 'test', 'playtest', 'times=2', 'skill=good', 'limit=90']); assert.equal(one.code, 0, one.text); assert.match(one.text, /a good player: won [12] of 2/);
  assert.doesNotMatch(one.text, /does not get on/, 'who shoots the big one from far off is not stuck');
});
