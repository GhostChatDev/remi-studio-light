// Checks the chapter links and the chapter lists of the handbook.
// usage (from the repository root): node design/source/check-chapters.js [folder]
// A chapter is a top-level file named like 07-BUILD-PLAN.md (00 is the start page, not a chapter).
// Fails when:
//  - a top-level .md file or index.html names a chapter file that does not exist (link or plain name);
//  - a chapter is missing from a list: README.md (a [..](NN-NAME.md) link), 00-START-HERE.md
//    (its file name), index.html (href="NN-NAME.md") or PROJECT-INSTRUCTIONS.md (its number, as it
//    lists chapters by number, like "02 genres").
const fs = require('fs'), path = require('path');

const CHAPTER = /^\d\d-[A-Z0-9-]+\.md$/;
const NAME_IN_TEXT = /\b\d\d-[A-Z0-9][A-Z0-9-]*\.md\b/g;

// PROJECT-INSTRUCTIONS lists chapters by number next to a word from the chapter's name:
// "04 feel", "17 ideas", "brief (01)", "template: 01" or "07-BUILD-PLAN". A bare number
// ("20 px", "15 degree") does not count, so a chapter left out of the list is caught.
function listedByNumber(text, chapter) {
  const num = chapter.slice(0, 2);
  // Filler words ("and", "the") and the shared 2d/3d tag never identify a chapter on their own.
  const FILLER = new Set(['and', 'the', 'of', 'to', 'for', 'a', 'in', 'on', 'with', '2d', '3d']);
  const parts = chapter.slice(3, -3).toLowerCase().split('-').filter((p) => p && !FILLER.has(p));
  const fits = (w) => !!w && !FILLER.has(w) &&
    parts.some((p) => w === p || (w.length >= 4 && p.length >= 4 && (w.startsWith(p) || p.startsWith(w))));
  const re = new RegExp(`(?<![0-9A-Za-z])${num}(?![0-9])`, 'g');
  for (const m of text.matchAll(re)) {
    const after = text.slice(m.index + 2);
    if (after.startsWith('-') && after.slice(1).toUpperCase().startsWith(chapter.slice(3, -3).split('-')[0])) return true;
    const next = (after.match(/^ +(?:[23]D +)?([A-Za-z0-9]+)/i) || [])[1];
    const prev = (text.slice(0, m.index).match(/([A-Za-z0-9]+)(?: \(|: | )$/) || [])[1];
    if (fits(next && next.toLowerCase()) || fits(prev && prev.toLowerCase())) return true;
  }
  return false;
}

function check(root) {
  const top = fs.readdirSync(root);
  const chapters = top.filter((f) => CHAPTER.test(f) && !f.startsWith('00-')).sort();
  const pages = top.filter((f) => f.toLowerCase().endsWith('.md') || f === 'index.html');
  const broken = [];
  for (const page of pages) {
    fs.readFileSync(path.join(root, page), 'utf8').split('\n').forEach((line, i) => {
      for (const m of line.matchAll(NAME_IN_TEXT)) {
        if (!fs.existsSync(path.join(root, m[0]))) broken.push(`${page}:${i + 1} -> ${m[0]}`);
      }
    });
  }
  const read = (f) => (fs.existsSync(path.join(root, f)) ? fs.readFileSync(path.join(root, f), 'utf8') : null);
  const lists = {
    'README.md': (t, c) => t.includes(`](${c})`),
    // 00 lists chapters by file name, or by number and name ("20 3D foundations") for chapters
    // that routing-cases.test.js does not yet allow by file name (20 and up, until step K).
    '00-START-HERE.md': (t, c) => t.includes(c) || (Number(c.slice(0, 2)) >= 20 && listedByNumber(t, c)),
    'index.html': (t, c) => t.includes(`href="${c}"`),
    'PROJECT-INSTRUCTIONS.md': listedByNumber,
  };
  const missing = [];
  for (const [file, has] of Object.entries(lists)) {
    const text = read(file);
    if (text === null) { missing.push(`${file}: file not found`); continue; }
    for (const c of chapters) if (!has(text, c)) missing.push(`${file}: ${c} is not in the list`);
  }
  return { chapters, broken, missing };
}

module.exports = { check };

if (require.main === module) {
  const root = path.resolve(process.argv[2] || path.join(__dirname, '..', '..'));
  const { chapters, broken, missing } = check(root);
  console.log(`Chapters found: ${chapters.length}`);
  console.log(`Broken chapter links: ${broken.length}`);
  for (const b of broken) console.log('BROKEN: ' + b);
  console.log(`Missing from a list: ${missing.length}`);
  for (const m of missing) console.log('MISSING: ' + m);
  process.exit(broken.length || missing.length ? 1 : 0);
}
