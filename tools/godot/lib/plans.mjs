// The plans for 44 kinds of 2D games (chapter 48): which one is meant by the words somebody uses, also a child, also with typing errors.
//   plans(studio)               [{ number, title, also, line, text }]
//   findPlans(words, all)       the best first: { p, n (points, 100: called just so), sure (all words fit one of its names) }
//   planFor(studio, words)      { plan } when it is clear, { several } when it is not, {} when nothing fits
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

export const PLANS = '48-2D-GAME-PLANS.md';

export function plans(studio) {
  const file = join(studio, PLANS);
  if (!existsSync(file)) return [];
  return readFileSync(file, 'utf8').replaceAll('\r', '').split(/^(?=## \d+\. )/m).slice(1).map((text) => {
    const [, number, title] = /^## (\d+)\. (.+)$/m.exec(text);
    return { number, title, also: /^Also called: (.+)$/m.exec(text)?.[1] ?? '', line: /^\*\*In one line:\*\* (.+)$/m.exec(text)?.[1] ?? '', text: text.trimEnd() };
  });
}

const FILLER = new Set('a an the 2d of in on at to for from with and or is it its that this which where you your we i me my our he she they can could want wanna would like make makes making build create new some any all one lots many very really please game games gaem gmae kind type style about have has do does get go goes be are'.split(' '));
const bare = (text) => text.toLowerCase().replace(/['’]/g, '').replace(/[^a-z0-9]+/g, ' ').trim();
const root = (word) => (word === 'boxing' ? word : word.length > 4 ? word.replace(/(ings?|ers?|ed|es|s)$/, '') : word.replace(/(?<=\w{3})s$/, ''));
/** One typing error in a word of five letters, two in one of nine: a letter wrong, missing, too many, or two in the wrong order. */
function near(a, b) {
  const most = Math.min(a.length, b.length) >= 9 ? 2 : Math.min(a.length, b.length) >= 5 ? 1 : 0;
  if (a === b) return true;
  if (!most || a[0] !== b[0] || Math.abs(a.length - b.length) > most) return false;
  const rows = [Array.from({ length: b.length + 1 }, (_, i) => i)];
  for (let y = 1; y <= a.length; y++) {
    rows[y] = [y];
    for (let x = 1; x <= b.length; x++) {
      rows[y][x] = Math.min(rows[y - 1][x] + 1, rows[y][x - 1] + 1, rows[y - 1][x - 1] + (a[y - 1] === b[x - 1] ? 0 : 1));
      if (y > 1 && x > 1 && a[y - 1] === b[x - 2] && a[y - 2] === b[x - 1]) rows[y][x] = Math.min(rows[y][x], rows[y - 2][x - 2] + 1);
    }
  }
  return rows[a.length][b.length] <= most;
}

/** The plans for what somebody asked for, the best first, with points. 100: it is called just so. */
export function findPlans(kind, all) {
  const asked = bare(kind.slice(0, 200)), tight = asked.split(' ').filter((w) => !FILLER.has(w)).join('');
  const words = [...new Set(asked.split(' ').filter((w) => !FILLER.has(w)).map(root))].filter((w) => w.length > 1);
  const known = all.map((p) => {
    const called = [p.title, ...p.also.split(',')].map(bare);
    return { p, called, phrases: called.map((c) => c.split(' ').filter((w) => !FILLER.has(w)).map(root)) };
  });
  const rare = (w) => 1 / Math.sqrt(known.filter((k) => k.phrases.some((f) => f.some((x) => near(w, x)))).length || 1);
  const weight = new Map(words.map((w) => [w, rare(w)]));
  const total = words.reduce((sum, w) => sum + weight.get(w), 0) || 1;
  return known.map(({ p, called, phrases }) => {
    if (asked === p.number || called.includes(asked) || (tight.length > 3 && called.some((c) => c.replaceAll(' ', '') === asked.replaceAll(' ', '') || c.split(' ').filter((w) => !FILLER.has(w)).join('') === tight))) return { p, n: 100, sure: true };
    let best = 0, sure = false;
    for (const phrase of phrases) {
      const hit = words.filter((w) => phrase.some((x) => near(w, x)));
      const left = phrase.filter((x) => !words.some((w) => near(w, x))).length;
      sure ||= hit.length === words.length && left <= (words.length > 1 ? 1 : 0);
      best = Math.max(best, (hit.reduce((sum, w) => sum + weight.get(w), 0) / total) * (left === 0 ? 1 : 0.8 ** left) * 90);
    }
    const joined = tight.length > 6 && called.some((c) => near(tight, c.split(' ').filter((w) => !FILLER.has(w)).join(''))) ? 85 : 0;
    const anywhere = words.filter((w) => phrases.some((f) => f.some((x) => near(w, x)))).reduce((sum, w) => sum + weight.get(w), 0) / total;
    return { p, n: Math.max(best, joined) + anywhere * 9, sure: sure || joined > 0 };
  }).filter((b) => b.n > 12).sort((a, b) => b.n - a.n);
}

export function planFor(studio, words) {
  const found = findPlans(words, plans(studio));
  if (!found.length) return {};
  const [best, next] = found;
  if (best.sure && best.n >= 60 && (!next || best.n === 100 || best.n - next.n > 4)) return { plan: best.p, near: found.slice(1, 5).filter((b) => b.n > 30).map((b) => b.p) };
  return { several: found.slice(0, 5).map((b) => b.p) };
}
