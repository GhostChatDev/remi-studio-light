// node --test tools/kit.test.mjs      What holds without the kit; with it (node tools/kit.mjs get) also a real sound.
import assert from 'node:assert/strict'; import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path'; import test from 'node:test';
import { home, main, make, what } from './kit.mjs';
const here = fs.existsSync(path.join(home(), 'audio/render.mjs')), skip = here ? false : 'the kit is not here: node tools/kit.mjs get';
test('it knows what a recipe is for', () => { assert.equal(what({ kind: 'sword' }), 'sound'); assert.equal(what({ parts: [] }), 'thing'); assert.equal(what({}), ''); });
test('the same recipe gives the same bytes, a wrong one a sentence', { skip }, async () => {
  const [[end, a]] = await make({ kind: 'coin', seed: 3 }), [[, b]] = await make({ kind: 'coin', seed: 3 }); assert.equal(end, '.wav'); assert.ok(a.equals(b)); assert.equal(a.toString('latin1', 0, 4), 'RIFF');
  assert.equal((await make({ kind: 'coin', seed: 3, variations: 3 })).length, 3); await assert.rejects(make({ kind: 'sofa' }), /must be one of/); await assert.rejects(make({}), /needs "kind"/);
});
test('only what changed is made again, and a red one makes it end red', { skip }, async () => {
  const d = fs.mkdtempSync(path.join(os.tmpdir(), 'kit-')), out = path.join(d, 'out'); fs.writeFileSync(path.join(d, 'a.json'), '{"kind":"jump","seed":1}'); fs.writeFileSync(path.join(d, 'b.json'), '{');
  assert.equal(await main(['make', path.join(d, 'a.json'), '--out', out]), 0); const t = fs.statSync(path.join(out, 'a.wav')).mtimeMs; assert.equal(await main(['make', path.join(d, 'a.json'), '--out', out]), 0); assert.equal(fs.statSync(path.join(out, 'a.wav')).mtimeMs, t); assert.equal(await main(['make', path.join(d, 'b.json'), '--out', out]), 1);
});
