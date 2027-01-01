// The tool test: green only when everything is, whatever the exit code says.
import assert from 'node:assert/strict';
import test from 'node:test';
import { PROJECT, cli, folder } from './helper.mjs';
import { call } from '../lib/call.mjs';
import { load } from '../lib/registry.mjs';

const tools = await load();
const T = (body) => `extends SceneTree\n\n\nfunc _initialize() -> void:\n\t${body.join('\n\t')}\n\tquit(0)\n`;
const PASS = 'print("PASS: one")', END = 'print("RESULT: PASS (1 checks)")';
// Stand-ins that print what the real add-ons print; the real ones are not in this repo.
const GUT = `extends SceneTree\nfunc _initialize() -> void:\n\tvar said := " ".join(OS.get_cmdline_args())\n\tvar bad := "test_gut_bad" in said\n\tif bad:\n\t\tprint("    [Failed]:  [1] expected to equal [2]\\n      at line 8")\n\tif not "test_gut_mute" in said:\n\t\tprint("Totals\\nScripts   1\\nTests     3\\n  Passing  ", 2 if bad else 3)\n\tquit(1 if bad else 0)\n`;

const project = folder({
  'project.godot': PROJECT, 'studio.json': '{"slow": ["test_hours"]}', 'low.gd': 'class_name Low\nextends RefCounted\nstatic func n() -> int:\n\treturn 7\n',
  'tests/test_good.gd': T([PASS, 'print("PASS: ", Low.n())', 'print("NOT CHECKED: the sound")', END]),
  'tests/test_bad.gd': T([PASS, 'print("FAIL: the jump is 3 px too low")', 'print("RESULT: FAIL")']),
  'tests/test_quiet.gd': `extends SceneTree\n\n\nfunc _initialize() -> void:\n\tlater.call_deferred()\n\tvar no: Variant = null\n\tno.fall()\n\n\nfunc later() -> void:\n\t${PASS}\n\t${END}\n\tquit(0)\n`,
  'tests/test_mute.gd': T(['pass']), 'tests/test_code.gd': T([PASS, END, 'quit(3)', 'return']),
  'tests/test_hang.gd': 'extends SceneTree\n', 'tests/test_hours.gd': T([PASS, END]), 'kit/test/test_kit.gd': 'class_name TestKit\nextends SceneTree\n',
  'addons/gut/gut_cmdln.gd': GUT, 'addons/gut/test_own.gd': '', 'tests/test_gut_good.gd': 'extends GutTest\n', 'tests/test_gut_bad.gd': 'extends GutTest\n', 'tests/test_gut_mute.gd': 'extends GutTest\n', 'tests/hero_test.gd': 'extends GdUnitTestSuite\n',
});
const ask = (op, args = {}) => call(tools, 'test', { op, ...args }, { cwd: project });

test('list: each kind, the slow ones, nothing of an add-on', async () => {
  const { text } = await ask('list');
  assert.match(text, /^plain tests.*:\n {2}tests\/test_bad\.gd/);
  assert.match(text, /test_hours\.gd {2}\(slow/);
  assert.match(text, /GUT:\n {2}tests\/test_gut_bad\.gd\n.*\n.*\ngdUnit4:\n {2}tests\/hero_test\.gd$/);
  assert.ok(!text.includes('test_kit') && !text.includes('test_own'));
});

test('green is green, with checks and time', async () => {
  const got = cli(['test', 'run', 'good', '--project', project]);
  assert.equal(got.code, 0, got.text);
  assert.match(got.text, /^All green: 2, 5 checks, \d+ s\n/);
  assert.match(got.text, /ok {3}tests\/test_good\.gd {2}2 checks, \d+\.\d s\n {5}NOT CHECKED: the sound/);
  assert.match(got.text, /ok {3}GUT, 1 file {2}3 checks/);
});

test('red is red: a FAIL, an engine error, silence, a code, a hang, an add-on', async () => {
  const got = await ask('run', { words: 'bad quiet mute test_code hang hero', limit: 8 });
  assert.equal(got.code, 1);
  assert.match(got.text, /^RED: 7 of 7/);
  for (const part of [/RED {2}tests\/test_bad\.gd .*\n {5}FAIL: the jump is 3 px too low\nRED/, /test_quiet\.gd .*\n {5}res:\/\/tests\/test_quiet\.gd:7 {2}Invalid call\. Nonexistent function 'fall'/, /test_mute\.gd .*\n {5}never said RESULT: PASS/, /test_code\.gd .*\n {5}ended with exit code 3/, /test_hang\.gd .*\n {5}stopped after 8 s/, /GUT, 2 files .*\n {5}\[Failed\]: {2}\[1\] expected to equal \[2\] {2}at line 8/, /gdUnit4, 1 file .*\n {5}addons\/gdUnit4 is missing/]) assert.match(got.text, part);
});

test('an add-on without a total proves nothing', async () => {
  const got = await ask('run', { words: 'gut_mute' });
  assert.deepEqual([got.code, /printed no total/.test(got.text)], [1, true]);
});

test('a word that fits nothing is not a green run', async () => {
  assert.equal((await ask('run', { words: 'zebra' })).code, 2);
  const empty = await call(tools, 'test', { op: 'run' }, { cwd: folder({ 'project.godot': PROJECT }) });
  assert.deepEqual([empty.code, /There are no tests/.test(empty.text)], [1, true]);
});
