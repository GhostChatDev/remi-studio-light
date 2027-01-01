// script uses: whose a name is, and what is only a text or not sure.
import assert from 'node:assert/strict';
import test from 'node:test';
import { folder, withManual } from './helper.mjs';
import { files } from './speeds.mjs';
import { call } from '../lib/call.mjs';
import { load } from '../lib/registry.mjs';

const tools = await load();
await withManual();
const make = (more) => folder({ ...files, ...more });
const ask = (project, op, args) => call(tools, 'script', { op, ...args }, { cwd: project });
const good = async (...all) => { const r = await ask(...all); assert.equal(r.code, 0, r.text); return r.text; };
const no = async (code, says, ...all) => { const r = await ask(...all); assert.equal(r.code, code, r.text); assert.match(r.text, says); };

test('uses: every thing of that name for itself, with its places', async () => {
  const text = await good(make(), 'uses', { name: 'speed' });
  const part = (title) => { const lines = text.split('\n'); const from = lines.findIndex((l) => l.startsWith(title)); const to = lines.findIndex((l, i) => i > from && !l.startsWith(' ')); return lines.slice(from + 1, to < 0 ? undefined : to).map((l) => l.trim().split('  ')[0]); };
  assert.deepEqual(part('Hero: @export var speed'), ['game/big_hero.gd:7', 'game/big_hero.gd:9', 'game/hero.gd:6', 'game/hero.gd:12', 'game/hero.gd:13', 'game/hero.gd:13', 'game/hero.gd:14', 'game/hero.gd:15', 'game/hero.gd:18', 'game/room.gd:8', 'game/room.gd:9', 'game/room.gd:10', 'game/room.gd:15', 'game/room.gd:19', 'game/room.tscn:12']);
  assert.deepEqual(part('Foe: var speed'), ['game/foe.gd:4', 'game/foe.gd:8', 'game/foe.gd:9', 'game/hero.gd:18']);
  assert.deepEqual(part('Not sure whose'), ['game/room.gd:12']);
  assert.deepEqual(part('In quotes'), ['game/foe.gd:9', 'game/hero.gd:29']);
  assert.match(text, /a local name {3}game\/room\.gd:16 {3}2 places/);
  assert.match(text, /Also in 1 comment: game\/hero\.gd:6/);
  assert.match(await good(make(), 'uses', { name: 'position' }), /^Godot's own Node2D\.position {3}1 place$/m);
  await no(2, /named "speeed"\. Did you mean "speed"/, make(), 'uses', { name: 'speeed' });
});
