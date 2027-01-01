// The Python tool that cuts a hero out of pictures: tools/pictures/hero.py (chapter 43). No Godot needed.
// Run: node --test design/source/pictures.test.js      or without node: python3 -m unittest discover -s tools/pictures/tests
// Without Python 3.9, Pillow and numpy its tests are NOT CHECKED (skipped, and it says so).
const { test } = require('node:test');
const assert = require('node:assert');
const { spawn, spawnSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const TOOL = path.join(__dirname, '..', '..', 'tools', 'pictures');
const TESTS = path.join(TOOL, 'tests');
const PYTHON = process.env.PYTHON || 'python3';
const can = spawnSync(PYTHON, ['-c', 'import sys, PIL, numpy; sys.exit(sys.version_info < (3, 9))'], { encoding: 'utf8' });
const skip = can.status === 0 ? false : 'NOT CHECKED: needs python3 (3.9 or newer) with Pillow and numpy';

test('every file of the tool is short, and Godot leaves the folder alone', () => {
  assert.ok(fs.existsSync(path.join(TOOL, '.gdignore')));
  for (const f of fs.readdirSync(TOOL).filter((n) => n.endsWith('.py'))) {
    const lines = fs.readFileSync(path.join(TOOL, f), 'utf8').split('\n').length;
    assert.ok(lines <= 400, `${f} has ${lines} lines, at most 400`);
  }
});

// Two at a time: each one works on big pictures.
test('the tests of the tool', { concurrency: 2, skip }, async (t) => {
  const files = fs.readdirSync(TESTS).filter((n) => /^test_.*\.py$/.test(n));
  assert.ok(files.length >= 10, 'the Python tests are missing');
  await Promise.all(files.map((file) => t.test(file, async () => {
    const run = spawn(PYTHON, ['-m', 'unittest', file.slice(0, -3)], { cwd: TESTS });
    let said = '';
    for (const s of [run.stdout, run.stderr]) s.on('data', (d) => { said += d; });
    const code = await new Promise((done) => { run.on('close', done); });
    assert.strictEqual(code, 0, said);
    assert.match(said, /Ran [1-9]\d* tests?/);
    assert.doesNotMatch(said, /skipped/);
  })));
});
