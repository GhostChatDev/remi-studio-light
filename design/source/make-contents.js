// Writes CONTENTS.md: every section of every handbook chapter with its lines and its size, so that an AI opens only what it needs.
// usage: node design/source/make-contents.js          writes the file
//        contents.test.js fails when a chapter changed and the file was not made again.
const fs = require('fs'), path = require('path');
const ROOT = path.join(__dirname, '..', '..');
const DEEP = new Set(['03', '17', '18']);      // long chapters whose parts are listed one level deeper
const NAMED = { '02': 'genre', '03': 'style', '17': 'idea' };      // chapters whose numbers count things, not sections

// "## 3. Combat" -> §3, "## Step 2. ..." -> step 2, "## Recipe 03. ..." -> recipe 3, "## A4. ..." -> A4
function keyOf(title, id) {
  const m = title.match(/^(Step|Recipe|Part|Idea|Style) 0*(\w+)[.:]/i);
  if (m) return `${m[1].toLowerCase()} ${m[2]}`;
  const n = title.match(/^0*(\d+[a-z]?)\. /);
  if (n) return NAMED[id] ? `${NAMED[id]} ${n[1]}` : `§${n[1]}`;
  const a = title.match(/^(A\d+)\. /);
  return a ? a[1] : '';
}

function sections(root = ROOT) {
  const out = [];
  for (const file of fs.readdirSync(root).filter((f) => /^\d\d-[A-Z0-9-]+\.md$/.test(f)).sort()) {
    const id = file.slice(0, 2), lines = fs.readFileSync(path.join(root, file), 'utf8').replace(/\n$/, '').split('\n');
    const heads = [];
    let code = false, inside = '';
    lines.forEach((line, i) => {
      if (/^\s*```/.test(line)) code = !code;
      const m = !code && line.match(/^(##|###) (.+)$/);
      if (!m || (m[1] === '###' && !DEEP.has(id))) return;
      const title = m[2].replace(/[*`]/g, '').trim(), level = m[1].length;
      if (level === 2) inside = keyOf(title, id);
      heads.push({ id, file, level, title, key: level === 2 ? inside : keyOf(title, id), inside, from: i + 1 });
    });
    heads.forEach((h, i) => {
      const next = heads.slice(i + 1).find((n) => n.level <= h.level);
      h.to = next ? next.from - 1 : lines.length;
      h.tokens = Math.round(lines.slice(h.from - 1, h.to).join('\n').length / 4);
    });
    out.push({ id, file, title: lines[0].replace(/^# /, ''), tokens: Math.round(lines.join('\n').length / 4), heads });
  }
  return out;
}

function text(root = ROOT) {
  const all = sections(root);
  const out = ['# Contents: every section, its lines and its size', '',
    '**Do not read this whole file.** Start at AGENTS.md, then ask only for the chapter you need: `grep "^36" CONTENTS.md`. Open those lines and nothing else.',
    `The whole handbook is about ${Math.round(all.reduce((n, c) => n + c.tokens, 0) / 1000)},000 tokens; one job needs a small part of it. Sizes are estimates (4 characters = 1 token).`,
    'Made by `node design/source/make-contents.js`. Do not edit by hand.', '', '```'];
  for (const c of all) {
    out.push(`${c.id} = ${c.file} | whole file ${c.tokens} tokens | ${c.title}`);
    for (const h of c.heads) out.push(`${c.id} ${h.level === 3 ? '  ' : ''}${h.key || '-'} | lines ${h.from}-${h.to} | ${h.tokens} tokens | ${h.title}`);
    out.push('');
  }
  out[out.length - 1] = '```';
  return out.join('\n') + '\n';
}

module.exports = { sections, text, ROOT };
if (require.main === module) { fs.writeFileSync(path.join(ROOT, 'CONTENTS.md'), text()); console.log(`CONTENTS.md: ${text().length} characters`); }
