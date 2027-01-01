// Is the repository, without .git, still small enough? At most 500 MB (1 MB = 1,000,000 bytes); red names the biggest folders.
// In a git clone it counts what git keeps or would keep (no .godot, no builds), elsewhere every file.
// Run: node --test design/source/size.test.js      What was taken out to get here: CLEANED.md
const { test } = require('node:test');
const assert = require('node:assert');
const { spawnSync } = require('child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');

const ROOT = path.join(__dirname, '..', '..');
const MOST = 500e6;

function files(root) {
  const git = (...args) => spawnSync('git', args, { cwd: root, encoding: 'utf8', maxBuffer: 1e8 });
  const top = git('rev-parse', '--show-toplevel').stdout?.trim();
  if (top && fs.realpathSync(top) === fs.realpathSync(root)) {
    return [...new Set(git('ls-files', '-z', '--cached', '--others', '--exclude-standard').stdout.split('\0'))].filter(Boolean);
  }
  return fs.readdirSync(root, { recursive: true, withFileTypes: true }).filter((e) => e.isFile())
    .map((e) => path.relative(root, path.join(e.parentPath || e.path, e.name)).split(path.sep).join('/')).filter((f) => !f.startsWith('.git/'));
}

// "" when it fits, else what is wrong: the size and the biggest folders, two names deep.
function tooBig(root, most) {
  let all = 0;
  const folders = new Map();
  for (const f of files(root)) {
    const s = fs.lstatSync(path.join(root, f), { throwIfNoEntry: false });      // deleted, but not yet committed: gone
    if (!s) continue;
    all += s.size;
    const folder = f.split('/').slice(0, -1).slice(0, 2).join('/') || '(top)';
    folders.set(folder, (folders.get(folder) || 0) + s.size);
  }
  const mb = (n) => `${(n / 1e6).toFixed(1)} MB`;
  if (all > 0 && all <= most) return '';
  const biggest = [...folders].sort((a, b) => b[1] - a[1]).slice(0, 8).map(([name, size]) => `  ${mb(size)}  ${name}`);
  return `the repository without .git is ${mb(all)}, at most ${mb(most)}. The biggest folders:\n${biggest.join('\n')}`;
}

test('the repository without .git is at most 500 MB', () => {
  assert.strictEqual(tooBig(ROOT, MOST), '');
});

test('one byte too many is red and names the biggest folder first', (t) => {
  const box = fs.mkdtempSync(path.join(os.tmpdir(), 'studio-size-'));
  t.after(() => fs.rmSync(box, { recursive: true, force: true }));
  for (const [name, size] of [['a/small/x', 1000], ['b/large/deep/y', 4000], ['b/large/z', 4000], ['.git/huge', 1e6]]) {
    fs.mkdirSync(path.dirname(path.join(box, name)), { recursive: true });
    fs.writeFileSync(path.join(box, name), Buffer.alloc(size));
  }
  assert.strictEqual(tooBig(box, 9000), '');
  assert.match(tooBig(box, 8999), /folders:\n {2}0\.0 MB {2}b\/large\n {2}0\.0 MB {2}a\/small$/);
});
