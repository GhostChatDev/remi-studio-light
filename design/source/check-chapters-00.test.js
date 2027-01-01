// 00-START-HERE must list chapters 01-19 by file name; only 20 and up may be listed by number and name.
// Run: node --test design/source/check-chapters-00.test.js
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { check } = require('./check-chapters.js');

const ROOT = path.join(__dirname, '..', '..');

function copyTop() {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'chapters00-'));
  for (const f of fs.readdirSync(ROOT)) {
    if (f.endsWith('.md') || f === 'index.html') fs.copyFileSync(path.join(ROOT, f), path.join(dir, f));
  }
  return dir;
}

test('a chapter under 20 named only by number in 00 is reported missing', () => {
  const dir = copyTop();
  const p = path.join(dir, '00-START-HERE.md');
  fs.writeFileSync(p, fs.readFileSync(p, 'utf8').replaceAll('07-BUILD-PLAN.md', '07 build plan'));
  assert.deepStrictEqual(check(dir).missing, ['00-START-HERE.md: 07-BUILD-PLAN.md is not in the list']);
});
